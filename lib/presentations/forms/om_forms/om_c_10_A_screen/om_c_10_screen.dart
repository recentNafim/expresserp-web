//
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'package:http/http.dart' as http;
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/healper_functions.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_25_screen/opm_c_25_screen.dart';
//
// import '../../../../app_data/models/depot_model.dart';
// import 'bloc/shipment_item_bloc.dart';
//
// class OmC10AScreen extends StatelessWidget {
//   const OmC10AScreen({super.key, required this.fromName});
//   static const String routeName = "OM-C-10-SCREEN";
//   static const String routePath = "/OM-C-10-SCREEN";
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (context) => ItemQrCubit()),
//         BlocProvider(create: (context) => ShipmentItemBloc(getService())),
//       ],
//       child: OmC10ScreenBody(fromName: fromName),
//     );
//   }
// }
//
// class OmC10ScreenBody extends StatefulWidget {
//   const OmC10ScreenBody({super.key, required this.fromName});
//   final String fromName;
//
//   @override
//   State<OmC10ScreenBody> createState() => _OmC10ScreenBodyState();
// }
//
// class _OmC10ScreenBodyState extends State<OmC10ScreenBody> {
//   final TextEditingController _goodQtyController = TextEditingController();
//   late UserInfoModel loggedUser;
//   UserBatchQrData? itemQrData;
//
//   String? _selectedFromData;
//   String? _selectedToData;
//   List<DepotModel> _depotList = [];
//   DepotModel? _selectedFromDepot;
//   DepotModel? _selectedToDepot;
//   bool _isLoadingDepot = false;
//
//   late Box _chalanBox; // Hive box
//   bool _isBoxReady = false; // box open hoyeche naki
//
//   /// 🔐 Helper: box ready & at least one item ache?
//   bool get _hasChalanItems => _isBoxReady && _chalanBox.isNotEmpty;
//
//   @override
//   void initState() {
//     super.initState();
//
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//     print("++++++++++++++${loggedUser.userId}+++++++++++++++++++++++++");
//     _fetchDepotList();
//     _initChalanBox(); // Option B: ekhanei openBox
//   }
//
//   Future<void> _initChalanBox() async {
//     _chalanBox = await Hive.openBox('shipment_items');
//     if (mounted) {
//       setState(() {
//         _isBoxReady = true;
//       });
//     }
//   }
//
//
//
//
//   String? _depotError;
//
//   Future<void> _fetchDepotList() async {
//     if (!mounted) return;
//
//     setState(() {
//       _isLoadingDepot = true;
//       _depotError = null;
//     });
//
//     try {
//       final res = await http.get(
//         Uri.parse('https://ego.rflgroupbd.com:8077/ords/rpro/invtran/Depot_List'),
//         headers: const {'Accept': 'application/json'},
//       );
//
//       final body = utf8.decode(res.bodyBytes).trim();
//       debugPrint("Depot status=${res.statusCode}");
//       debugPrint("Depot raw head=${body.substring(0, body.length > 200 ? 200 : body.length)}");
//
//       if (res.statusCode != 200) {
//         throw Exception("Depot API failed: HTTP ${res.statusCode}");
//       }
//
//       final decoded = _safeJsonDecode(body);
//
//       // ✅ response হতে List বের করা
//       List<dynamic> rawList = [];
//       if (decoded is List) {
//         rawList = decoded;
//       } else if (decoded is Map<String, dynamic>) {
//         final items = decoded['items'] ?? decoded['ITEMS'] ?? decoded['Items'];
//         if (items is List) rawList = items;
//       }
//
//       if (rawList.isEmpty) {
//         throw const FormatException("Depot list not found in response");
//       }
//
//       final depots = rawList
//           .whereType<Map>()
//           .map((e) => DepotModel.fromJson(Map<String, dynamic>.from(e)))
//           .where((d) => d.organizationName.trim().isNotEmpty)
//           .toList()
//         ..sort((a, b) => a.organizationName.compareTo(b.organizationName));
//
//       if (!mounted) return;
//       setState(() {
//         _depotList = depots;
//       });
//     } catch (e) {
//       if (!mounted) return;
//       setState(() {
//         _depotList = [];
//         _depotError = e.toString();
//       });
//       debugPrint("Depot error: $e");
//     } finally {
//       if (!mounted) return;
//       setState(() => _isLoadingDepot = false);
//     }
//   }
//
//   /// ✅ handles: normal JSON, { [ ... ] } wrapper, HTML error page
//   dynamic _safeJsonDecode(String body) {
//     final trimmed = body.trim();
//     if (trimmed.isEmpty) throw const FormatException("Empty response");
//
//     final lower = trimmed.toLowerCase();
//     if (lower.startsWith('<!doctype') || lower.startsWith('<html') || lower.contains('<html')) {
//       throw const FormatException("Server returned HTML instead of JSON");
//     }
//
//     // 1) normal json decode
//     try {
//       return jsonDecode(trimmed);
//     } catch (_) {}
//
//     // 2) extract array part: { [ ... ] } বা garbage prefix/suffix
//     final startArr = trimmed.indexOf('[');
//     final endArr = trimmed.lastIndexOf(']');
//     if (startArr != -1 && endArr != -1 && endArr > startArr) {
//       final arrText = trimmed.substring(startArr, endArr + 1);
//       return jsonDecode(arrText);
//     }
//
//     throw FormatException("Invalid JSON: ${trimmed.substring(0, trimmed.length > 120 ? 120 : trimmed.length)}");
//   }
//
//
//
//
//
//
//
//
//   @override
//   void dispose() {
//     _goodQtyController.dispose();
//     super.dispose();
//   }
//
//   /// back press handle: Hive er data er upor based
//   Future<bool> _handleWillPop() async {
//     // box ekhono ready na hole -> simply back
//     if (!_isBoxReady) return true;
//
//     if (_chalanBox.isEmpty) {
//       return true;
//     }
//
//     final shouldLeave = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text("Confirmation"),
//         content:
//         const Text("Do you want to go back without submitting???"),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(ctx).pop(false),
//             child: const Text("No"),
//           ),
//           TextButton(
//             onPressed: () async {
//               await _chalanBox.clear();
//               if (mounted) {
//                 setState(() {}); // 🔁 dropdown abar enable hobe
//               }
//               Navigator.of(ctx).pop(true);
//             },
//             child: const Text("Yes"),
//           ),
//         ],
//       ),
//     );
//
//     return shouldLeave ?? false;
//   }
//
//   Future<void> sendTransec() async {
//     var request = http.MultipartRequest(
//       'POST',
//       Uri.parse(
//         'https://ego.rflgroupbd.com:8077/ords/rpro/invtran/Depot_Prod_Transfer?P_T_ORGANIZATION_ID=7162&P_F_ORGANIZATION_ID=7172&P_INVENTORY_ITEM_ID=5058048&p_itemlotno=PB025070269369&P_FLOCATOR_ID=21914&P_QTY=1&p_userid=506618&P_SHIPMENT_NUMBER=316021',
//       ),
//     );
//
//     http.StreamedResponse response = await request.send();
//
//     if (response.statusCode == 200) {
//       print(await response.stream.bytesToString());
//     } else {
//       print(response.reasonPhrase);
//     }
//   }
//
//   /// 🔢 Helper: kono qty value ke double e convert korar generic helper
//   double _parseQty(dynamic value) {
//     if (value == null) return 0.0;
//     if (value is num) return value.toDouble();
//     return double.tryParse(value.toString()) ?? 0.0;
//   }
//
//
//
//
//
//   Future<void> _submitTransfer() async {
//     if (_selectedFromDepot == null || _selectedToDepot == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please select From & To Depot first."),
//         ),
//       );
//       return;
//     }
//
//     if (_chalanBox.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("No items to submit"),
//         ),
//       );
//       return;
//     }
//
//     final items = _chalanBox.values.toList().cast<Map>();
//
//     // 🔢 Depot ID gula *sure* kore number banacchi
//     final int fromDepotId = int.tryParse(
//       '${_selectedFromDepot!.organizationId}',
//     ) ??
//         0;
//
//     final int toDepotId = int.tryParse(
//       '${_selectedToDepot!.organizationId}',
//     ) ??
//         0;
//
//     // 🔢 userId keo number e convert
//     final int userId = int.tryParse(
//       '${loggedUser.userId}',
//     ) ??
//         0;
//
//     const String shipmentNumber = "316021"; // ba jekhane input naw, sekhan theke nao
//
//     // 🔽 items array তৈরি করছি
//     final List<Map<String, dynamic>> itemsJson = items.map((data) {
//       final String? lotNo = data['lotno']?.toString();
//       final String? itemName = data['itemname']?.toString();
//       final double goodQty = _parseQty(data['goodQty']);
//
//       final int? inventoryItemId =
//       int.tryParse('${data['inventoryItemId']}');
//       final int? locatorId = int.tryParse('${data['locatorId']}');
//
//       return {
//         "lotNo": lotNo,
//         "itemName": itemName,
//         "goodQty": goodQty,
//         "inventoryItemId": inventoryItemId,
//         "locatorId": locatorId,
//       };
//     }).toList();
//
//     final body = {
//       "fromDepotId": fromDepotId,
//       "toDepotId": toDepotId,
//       "userId": userId,
//       "shipmentNumber": shipmentNumber,
//       "items": itemsJson,
//     };
//
//     debugPrint("🚀 TRANSFER BODY SENDING: ${jsonEncode(body)}");
//
//     try {
//       final response = await http.post(
//         Uri.parse(
//           'https://ego.rflgroupbd.com:8077/ords/rpro/invtran/Depot_Prod_Transfer',
//         ),
//         headers: {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: jsonEncode(body),
//       );
//
//       debugPrint("RAW RESPONSE: ${response.body}");
//
//       // server jodi nijer moddhei status_code/pathay, oita check kori
//       Map<String, dynamic> resJson = {};
//       try {
//         resJson = jsonDecode(response.body) as Map<String, dynamic>;
//       } catch (_) {}
//
//       final int? apiStatus = resJson['status_code'] is int
//           ? resJson['status_code'] as int
//           : null;
//
//       final String? apiMessage =
//           resJson['error_message']?.toString() ??
//               resJson['message']?.toString();
//
//       if (response.statusCode == 200 && apiStatus == 200) {
//         // ✅ Pure success
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text("Transfer submitted successfully"),
//             backgroundColor: Colors.green,
//           ),
//         );
//
//         await _chalanBox.clear();
//         if (mounted) setState(() {});
//       } else {
//         // ❌ Backend error (jemon tumi paiso: status_code = 500)
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(
//               "Transfer failed: ${apiMessage ?? 'Unknown error'}",
//             ),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } catch (e) {
//       debugPrint("Transfer error: $e");
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Error: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }
//
//
//
//
//
//
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: _handleWillPop,
//       child: Scaffold(
//         resizeToAvoidBottomInset: false,
//         appBar: CommonAppBar(appBartitle: "om10A"+widget.fromName),
//         body: !_isBoxReady
//             ? const Center(child: CircularProgressIndicator())
//             : BlocListener<ItemQrCubit, ItemQrState>(
//           listener: (context, state) {
//             if (state is ItemQrDataError) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(
//                   content: Text("Unable to Get Item QR Data"),
//                   backgroundColor: Colors.red,
//                 ),
//               );
//             }
//           },
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 15),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 const SizedBox(height: 10),
//
//                 /// FROM DEPOT
//                 DropdownButtonFormField<DepotModel>(
//                   value: _selectedFromDepot,
//                   decoration: const InputDecoration(
//                     labelText: 'Select Customer PO',
//                     border: OutlineInputBorder(),
//                     isDense: true,
//                   ),
//                   isExpanded: true,
//                   items: _depotList
//                   // 🔐 To Depot এ যেটা selected আছে, সেটা list থেকে বাদ
//                       .where((d) => d != _selectedToDepot)
//                       .map(
//                         (d) => DropdownMenuItem<DepotModel>(
//                       value: d,
//                       child: Text(d.organizationName),
//                     ),
//                   )
//                       .toList(),
//                   // 🔐 Jodi list empty hoy or already items add kora thake -> disabled
//                   onChanged: _depotList.isEmpty || _hasChalanItems
//                       ? null
//                       : (value) {
//                     setState(() {
//                       _selectedFromDepot = value;
//
//                       // 🔁 jodi same value To Depot-e already thake, oita clear kore dibo
//                       if (_selectedToDepot == _selectedFromDepot) {
//                         _selectedToDepot = null;
//                       }
//                     });
//                   },
//                 ),
//
//                 const SizedBox(height: 20),
//
//                 /// TO DEPOT
//                 DropdownButtonFormField<DepotModel>(
//                   value: _selectedToDepot,
//                   decoration: const InputDecoration(
//                     labelText: 'Select Organization',
//                     border: OutlineInputBorder(),
//                     isDense: true,
//                   ),
//                   isExpanded: true,
//                   items: _depotList
//                   // 🔐 From Depot এ যেটা selected আছে, সেটা list থেকে বাদ
//                       .where((d) => d != _selectedFromDepot)
//                       .map(
//                         (d) => DropdownMenuItem<DepotModel>(
//                       value: d,
//                       child: Text(d.organizationName),
//                     ),
//                   )
//                       .toList(),
//                   onChanged: _depotList.isEmpty || _hasChalanItems
//                       ? null
//                       : (value) {
//                     setState(() {
//                       _selectedToDepot = value;
//
//                       // 🔁 jodi same value From Depot-e already thake, oita clear kore dibo
//                       if (_selectedFromDepot == _selectedToDepot) {
//                         _selectedFromDepot = null;
//                       }
//                     });
//                   },
//                 ),
//
//                 if (_isLoadingDepot)
//                   const Padding(
//                     padding: EdgeInsets.only(top: 6.0),
//                     child: Text(
//                       "Loading depot list...",
//                       style: TextStyle(fontSize: 12, color: Colors.grey),
//                     ),
//                   ),
//
//                 Row(
//                   children: [
//                     Expanded(
//                       child: ReadQrWidget(
//                         qrType: "Item QR",
//                         onPressed: () async {
//                           // 🔐 DEPOT select na kore QR scan kora jabe na
//                           if (_selectedFromDepot == null ||
//                               _selectedToDepot == null) {
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               const SnackBar(
//                                 content: Text(
//                                   "Please select both From & To Depot before scanning QR.",
//                                 ),
//                               ),
//                             );
//                             return;
//                           }
//
//                           var data =
//                           await buildScanner(context, controller);
//                           if (context.mounted) {
//                             context
//                                 .read<ItemQrCubit>()
//                                 .setItemData(itemQrData: data);
//
//                             print(
//                                 '+++++++++++++++++$data++++++++++++++++++++++');
//                           }
//                         },
//
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 10),
//
//                 /// ========= QR DATA & QTY EDIT =========
//                 BlocConsumer<ItemQrCubit, ItemQrState>(
//                   listener: (context, state) {},
//                   builder: (context, state) {
//                     if (state is ItemQrInitial) {
//                       itemQrData = null;
//                     }
//                     if (state is ItemQrDataLoaded) {
//                       itemQrData = state.userBatchQrData;
//
//                       _goodQtyController.text =
//                           itemQrData?.goodQty?.toString() ?? "";
//
//                       return Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 10,
//                           vertical: 10,
//                         ),
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(8),
//                           color: appTheme.primary.withOpacity(0.2),
//                         ),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               itemQrData?.itemname ?? "",
//                               style: textTheme.bodyMedium,
//                             ),
//                             Row(
//                               mainAxisAlignment:
//                               MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text(
//                                   itemQrData?.custname ?? "",
//                                   style: textTheme.bodyMedium,
//                                 ),
//                               ],
//                             ),
//                             Row(
//                               crossAxisAlignment:
//                               CrossAxisAlignment.start,
//                               mainAxisAlignment:
//                               MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Flexible(
//                                   flex: 2,
//                                   child: Row(
//                                     crossAxisAlignment:
//                                     CrossAxisAlignment.start,
//                                     children: [
//                                       Text("Lot: ",
//                                           style:
//                                           textTheme.bodyMedium),
//                                       const SizedBox(width: 5),
//                                       Expanded(
//                                         child: Text(
//                                           itemQrData?.lotno ?? "",
//                                           style:
//                                           textTheme.bodyMedium,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 Flexible(
//                                   child: Row(
//                                     crossAxisAlignment:
//                                     CrossAxisAlignment.start,
//                                     children: [
//                                       Text("Qty: ",
//                                           style:
//                                           textTheme.bodyMedium),
//                                       const SizedBox(width: 5),
//                                       Expanded(
//                                         child: TextField(
//                                           controller:
//                                           _goodQtyController,
//                                           keyboardType:
//                                           TextInputType.number,
//                                           textAlign: TextAlign.right,
//                                           style:
//                                           textTheme.bodyMedium,
//                                           decoration:
//                                           const InputDecoration(
//                                             isDense: true,
//                                             border: InputBorder.none,
//                                             enabledBorder:
//                                             InputBorder.none,
//                                             focusedBorder:
//                                             InputBorder.none,
//                                             disabledBorder:
//                                             InputBorder.none,
//                                             contentPadding:
//                                             EdgeInsets.zero,
//                                             hintText: "Qty",
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       );
//                     }
//                     return Container();
//                   },
//                 ),
//                 const SizedBox(height: 15),
//
//                 /// ========= ADD BUTTON (Hive e save) =========
//                 BlocBuilder<ItemQrCubit, ItemQrState>(
//                   builder: (context, state) {
//                     if (state is ItemQrDataLoaded) {
//                       itemQrData = state.userBatchQrData;
//                       return Align(
//                         alignment: Alignment.centerRight,
//                         child: ElevatedButton(
//                           onPressed: () {
//                             if (itemQrData != null) {
//                               // 🔢 original qty as double
//                               final double originalQty =
//                               _parseQty(itemQrData?.goodQty);
//
//                               // 🔢 edited qty as double
//                               final double? editedQty =
//                               double.tryParse(
//                                 _goodQtyController.text.trim(),
//                               );
//
//                               if (editedQty == null) {
//                                 ScaffoldMessenger.of(context)
//                                     .showSnackBar(
//                                   const SnackBar(
//                                     content: Text(
//                                         "Please enter a valid quantity"),
//                                   ),
//                                 );
//                                 return;
//                               }
//
//                               if (editedQty > originalQty) {
//                                 _goodQtyController.text =
//                                     originalQty.toString();
//
//                                 ScaffoldMessenger.of(context)
//                                     .showSnackBar(
//                                   SnackBar(
//                                     content: Text(
//                                       "Qty cannot be greater than scanned qty ($originalQty).",
//                                     ),
//                                   ),
//                                 );
//                                 return;
//                               }
//
//                               if (editedQty <= 0.0) {
//                                 _goodQtyController.text =
//                                     originalQty.toString();
//
//                                 ScaffoldMessenger.of(context)
//                                     .showSnackBar(
//                                   const SnackBar(
//                                     content: Text(
//                                       "Qty cannot be less or equal than 0.",
//                                     ),
//                                   ),
//                                 );
//                                 return;
//                               }
//
//                               final currentLotNo =
//                                   itemQrData?.lotno;
//
//                               // Hive e Map store korbo
//                               final mapToStore = {
//                                 'itemname':
//                                 itemQrData?.itemname,
//                                 'custname':
//                                 itemQrData?.custname,
//                                 'lotno': currentLotNo,
//                                 'goodQty': editedQty, // 🔢 double
//                               };
//
//                               // ✅ Jodi same lotNo already thake, qty add korbo
//                               if (currentLotNo != null &&
//                                   currentLotNo.isNotEmpty) {
//                                 final items =
//                                 _chalanBox.values
//                                     .toList()
//                                     .cast<Map>();
//
//                                 // ekhane sudhu lotno diye khujchi
//                                 final existingIndex =
//                                 items.indexWhere(
//                                       (m) =>
//                                   m['lotno'] ==
//                                       currentLotNo,
//                                 );
//
//                                 if (existingIndex != -1) {
//                                   // same lotNo already ache -> qty add
//                                   final existingKey =
//                                   _chalanBox
//                                       .keyAt(
//                                       existingIndex);
//                                   final existingMap =
//                                   Map<String, dynamic>.from(
//                                       items[existingIndex]);
//
//                                   final existingQtyRaw =
//                                   existingMap['goodQty'];
//
//                                   final double existingQty =
//                                   _parseQty(
//                                       existingQtyRaw);
//
//                                   final double updatedQty =
//                                       existingQty +
//                                           editedQty;
//
//                                   existingMap['goodQty'] =
//                                       updatedQty;
//
//                                   _chalanBox.put(
//                                       existingKey,
//                                       existingMap);
//
//                                   ScaffoldMessenger.of(
//                                       context)
//                                       .showSnackBar(
//                                     SnackBar(
//                                       content: Text(
//                                         "Qty updated for lot $currentLotNo: $existingQty → $updatedQty",
//                                       ),
//                                     ),
//                                   );
//                                 } else {
//                                   // kono same lotNo nai -> notun entry add
//                                   _chalanBox.add(
//                                       mapToStore);
//                                 }
//                               } else {
//                                 // lotNo na pele, normal behaviour: direct add
//                                 _chalanBox.add(mapToStore);
//                               }
//
//                               // 🔁 dropdown lock/unlock er jonno rebuild
//                               setState(() {});
//
//                               _goodQtyController.clear();
//                               context
//                                   .read<ItemQrCubit>()
//                                   .resetItemData();
//                             }
//                           },
//                           child: Text(
//                             "Add",
//                             style: textTheme.bodyMedium!
//                                 .copyWith(
//                               color: appTheme.white,
//                             ),
//                           ),
//                         ),
//                       );
//                     }
//                     return Container();
//                   },
//                 ),
//
//                 const SizedBox(height: 15),
//
//                 /// ========= LIST + SUBMIT : Hive theke =========
//                 Expanded(
//                   child: ValueListenableBuilder<Box>(
//                     valueListenable:
//                     _chalanBox.listenable(),
//                     builder: (context, box, _) {
//                       if (box.isEmpty) {
//                         return const Center(
//                             child:
//                             Text("No items added"));
//                       }
//
//                       final items = box.values
//                           .toList()
//                           .cast<Map>();
//
//                       return Column(
//                         children: [
//                           Expanded(
//                             child: ListView.separated(
//                               padding:
//                               const EdgeInsets.all(
//                                   12),
//                               itemCount: items.length,
//                               separatorBuilder:
//                                   (context, index) =>
//                               const SizedBox(
//                                   height: 12),
//                               itemBuilder:
//                                   (context, index) {
//                                 final data =
//                                 items[index];
//                                 final key =
//                                 box.keyAt(index);
//                                 final itemName =
//                                     (data['itemname']
//                                     as String?) ??
//                                         "-";
//                                 final lotNo =
//                                 data['lotno']
//                                 as String?;
//                                 final goodQty = data[
//                                 'goodQty']
//                                     ?.toString(); // double o hole toString()
//
//                                 return Dismissible(
//                                   key: ValueKey(
//                                       '$lotNo-$itemName-$index'),
//                                   direction:
//                                   DismissDirection
//                                       .startToEnd,
//                                   background:
//                                   Container(
//                                     alignment: Alignment
//                                         .centerLeft,
//                                     padding: const EdgeInsets
//                                         .symmetric(
//                                         horizontal:
//                                         20),
//                                     color: Colors.red,
//                                     child:
//                                     const Icon(
//                                       Icons.delete,
//                                       color: Colors
//                                           .white,
//                                     ),
//                                   ),
//                                   confirmDismiss:
//                                       (direction) async {
//                                     final result =
//                                     await showDialog<
//                                         bool>(
//                                       context:
//                                       context,
//                                       builder:
//                                           (ctx) {
//                                         return AlertDialog(
//                                           title:
//                                           const Text(
//                                             "Delete item",
//                                           ),
//                                           content:
//                                           const Text(
//                                             "Do you want to delete this item?",
//                                           ),
//                                           actions: [
//                                             TextButton(
//                                               onPressed: () => Navigator.of(
//                                                   ctx)
//                                                   .pop(
//                                                   false),
//                                               child:
//                                               const Text(
//                                                 "No",
//                                               ),
//                                             ),
//                                             TextButton(
//                                               onPressed: () => Navigator.of(
//                                                   ctx)
//                                                   .pop(
//                                                   true),
//                                               child:
//                                               const Text(
//                                                 "Yes",
//                                               ),
//                                             ),
//                                           ],
//                                         );
//                                       },
//                                     );
//
//                                     if (result ==
//                                         true) {
//                                       await box
//                                           .delete(
//                                           key);
//
//                                       // 🔁 jodi last item tao delete hoy, dropdown abar enable hobe
//                                       setState(
//                                               () {});
//
//                                       ScaffoldMessenger
//                                           .of(
//                                           context)
//                                           .showSnackBar(
//                                         const SnackBar(
//                                           content: Text(
//                                               "Item removed"),
//                                         ),
//                                       );
//                                     }
//
//                                     return false;
//                                   },
//                                   child: Padding(
//                                     padding:
//                                     const EdgeInsets
//                                         .all(
//                                         16.0),
//                                     child: Column(
//                                       crossAxisAlignment:
//                                       CrossAxisAlignment
//                                           .start,
//                                       children: [
//                                         Row(
//                                           mainAxisAlignment:
//                                           MainAxisAlignment
//                                               .spaceBetween,
//                                           children: [
//                                             Expanded(
//                                               child:
//                                               Text(
//                                                 itemName,
//                                                 style:
//                                                 const TextStyle(
//                                                   fontSize:
//                                                   16,
//                                                   fontWeight:
//                                                   FontWeight.bold,
//                                                 ),
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                         const SizedBox(
//                                             height:
//                                             8),
//                                         Row(
//                                           children: [
//                                             Expanded(
//                                               child:
//                                               _buildInfoTile(
//                                                 "Lot No",
//                                                 lotNo,
//                                               ),
//                                             ),
//                                             Expanded(
//                                               child:
//                                               _buildInfoTile(
//                                                 "Good Qty",
//                                                 goodQty,
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 );
//                               },
//                             ),
//                           ),
//
//                           const SizedBox(height: 12),
//
//                           SizedBox(
//                             width:
//                             double.infinity,
//                             child:
//                             ElevatedButton(
//                               style:
//                               ElevatedButton
//                                   .styleFrom(
//                                 backgroundColor:
//                                 Colors
//                                     .green,
//                               ),
//                               onPressed:() async {
//
//                                 await _submitTransfer();
//
//                               },
//                               child:
//                               const Text(
//                                 'Transect',
//                                 style: TextStyle(
//                                     color: Colors
//                                         .white),
//                               ),
//                             ),
//                           ),
//                         ],
//                       );
//                     },
//                   ),
//                 ),
//
//                 const SizedBox(height: 45),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildInfoTile(String label, String? value) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(label,
//             style: const TextStyle(
//                 fontSize: 12, color: Colors.grey)),
//         const SizedBox(height: 2),
//         Text(
//           value ?? "-",
//           style: const TextStyle(
//               fontSize: 14, fontWeight: FontWeight.w500),
//         ),
//       ],
//     );
//   }
// }



















import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/healper_functions.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_25_screen/opm_c_25_screen.dart';

import '../../../../app_data/models/depot_model.dart';
import '../../../../config/app_config.dart';
import 'bloc/shipment_item_bloc.dart';

class OmC10AScreen extends StatelessWidget {
  const OmC10AScreen({super.key, required this.fromName});
  static const String routeName = "OM-C-10-SCREEN";
  static const String routePath = "/OM-C-10-SCREEN";
  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ItemQrCubit()),
        BlocProvider(create: (context) => ShipmentItemBloc(getService())),
      ],
      child: OmC10ScreenBody(fromName: fromName),
    );
  }
}

class OmC10ScreenBody extends StatefulWidget {
  const OmC10ScreenBody({super.key, required this.fromName});
  final String fromName;

  @override
  State<OmC10ScreenBody> createState() => _OmC10ScreenBodyState();
}

class _OmC10ScreenBodyState extends State<OmC10ScreenBody> {
  final TextEditingController _goodQtyController = TextEditingController();

  late UserInfoModel loggedUser;
  UserBatchQrData? itemQrData;

  List<DepotModel> _depotList = [];
  DepotModel? _selectedFromDepot;
  DepotModel? _selectedToDepot;
  bool _isLoadingDepot = false;

  late Box _chalanBox; // Hive box
  bool _isBoxReady = false;

  bool get _hasChalanItems => _isBoxReady && _chalanBox.isNotEmpty;

  String? _depotError;

  // =========================
  // ✅ DI AppConfig + baseUrl
  // =========================
  late final AppConfig _config;
  late final String _baseUrl;

  Uri _u(String path, {Map<String, dynamic>? query}) {
    final safePath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse("$_baseUrl$safePath");

    if (query == null) return uri;
    return uri.replace(
      queryParameters: query.map((k, v) => MapEntry(k, v.toString())),
    );
  }

  // =========================
  // ✅ QR Extract helpers
  // =========================
  int? _scanInventoryItemId;
  int? _scanLocatorId;







  // int? _extractInventoryItemIdFromScan(String scan) {
  //   final lines = scan.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  //   if (lines.isEmpty) return null;
  //
  //   // first line example: "837793-Refrigerator Box..."
  //   final firstLine = lines.first;
  //   final firstPart = firstLine.split('-').first.trim();
  //   final digits = RegExp(r'^\d+').firstMatch(firstPart)?.group(0) ?? firstPart;
  //
  //   return int.tryParse(digits);
  // }



















  List<String> _scanLines(String scan) {
    return scan
        .split(RegExp(r'[\r\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  bool _isDigits(String s) => RegExp(r'^\d+$').hasMatch(s);

  int? _extractInventoryItemIdFromScan(String scan) {
    // 1) JSON style: "inventoryItemId":1653141
    final mJson = RegExp(r'"inventoryItemId"\s*:\s*(\d+)', caseSensitive: false).firstMatch(scan);
    if (mJson != null) return int.tryParse(mJson.group(1)!);

    // 2) Text style: inventoryItemId: 1653141
    final mText = RegExp(r'(inventoryItemId|inventory_item_id)\s*[:=]\s*(\d+)', caseSensitive: false).firstMatch(scan);
    if (mText != null) return int.tryParse(mText.group(2)!);

    // 3) ✅ Your QR (newline) style:
    // line[3] is inventory item id, line[4] is itemno-name
    final lines = _scanLines(scan);
    if (lines.length >= 5 && _isDigits(lines[3]) && lines[4].contains('-')) {
      return int.tryParse(lines[3]);
    }

    // 4) fallback: find a digits-only line that is followed by an item line containing '-'
    for (int i = 0; i < lines.length - 1; i++) {
      if (_isDigits(lines[i]) && lines[i + 1].contains('-')) {
        return int.tryParse(lines[i]);
      }
    }

    return null;
  }

  int? _extractLocatorIdFromScan(String scan) {
    // 1) JSON style: "locatorId":6311
    final mJson = RegExp(r'"locatorId"\s*:\s*(\d+)', caseSensitive: false).firstMatch(scan);
    if (mJson != null) return int.tryParse(mJson.group(1)!);

    // 2) Text style: locatorId: 6311 / locator_id=6311 / flocator=6311
    final mText = RegExp(r'(locatorId|locator_id|locator|flocator)\s*[:=]\s*(\d+)', caseSensitive: false).firstMatch(scan);
    if (mText != null) return int.tryParse(mText.group(2)!);

    // 3) ✅ Your QR (newline) style:
    // locator name line contains "locator", next digits-only line is locatorId
    final lines = _scanLines(scan);

    final idx = lines.lastIndexWhere((l) => l.toLowerCase().contains('locator'));
    if (idx != -1) {
      for (int i = idx + 1; i < lines.length; i++) {
        if (_isDigits(lines[i])) return int.tryParse(lines[i]);
      }
    }

    // 4) fallback: last digits-only line (avoids qty/org most of the time)
    final digitLines = lines.where(_isDigits).toList();
    if (digitLines.isNotEmpty) return int.tryParse(digitLines.last);

    return null;
  }




















  // int? _extractLocatorIdFromScan(String scan) {
  //   // JSON style: "locatorId":21914
  //   final m1 = RegExp(r'"locatorId"\s*:\s*(\d+)', caseSensitive: false).firstMatch(scan);
  //   if (m1 != null) return int.tryParse(m1.group(1)!);
  //
  //   // Text style: Locator: 21914 / locator_id=21914 / flocator=21914
  //   final m2 = RegExp(r'(locatorId|locator_id|locator|flocator)\s*[:=]\s*(\d+)', caseSensitive: false)
  //       .firstMatch(scan);
  //   if (m2 != null) return int.tryParse(m2.group(2)!);
  //
  //   return null;
  // }






  int? _fallbackInvIdFromItemName(String? itemName) {
    if (itemName == null) return null;
    final s = itemName.trim();
    if (s.isEmpty) return null;

    final firstPart = s.split('-').first.trim();
    final digits = RegExp(r'^\d+').firstMatch(firstPart)?.group(0) ?? firstPart;
    return int.tryParse(digits);
  }

  @override
  void initState() {
    super.initState();

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    debugPrint("++++++++++++++${loggedUser.userId}+++++++++++++++++++++++++");

    // ✅ get AppConfig from DI
    try {
      _config = getService<AppConfig>();
    } catch (e) {
      debugPrint("⚠️ AppConfig DI missing, fallback RFL. Error: $e");
      _config = AppConfigImplRfl.instance;
    }

    _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');

    _fetchDepotList();
    _initChalanBox();
  }

  Future<void> _initChalanBox() async {
    _chalanBox = await Hive.openBox('shipment_items');
    if (mounted) setState(() => _isBoxReady = true);
  }

  Future<void> _fetchDepotList() async {
    if (!mounted) return;

    setState(() {
      _isLoadingDepot = true;
      _depotError = null;
    });

    try {
      final res = await http.get(
        _u('/ords/rpro/invtran/Depot_List'),
        headers: const {'Accept': 'application/json'},
      );

      final body = utf8.decode(res.bodyBytes).trim();

      if (res.statusCode != 200) {
        throw Exception("Depot API failed: HTTP ${res.statusCode}");
      }

      final responseModel = DepotListResponse.fromRawJson(body);

      final depots = responseModel.items
          .where((d) => d.organizationName.trim().isNotEmpty)
          .toList()
        ..sort((a, b) => a.organizationName.compareTo(b.organizationName));

      if (!mounted) return;
      setState(() => _depotList = depots);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _depotList = [];
        _depotError = e.toString();
      });
      debugPrint("Depot error: $e");
    } finally {
      if (!mounted) return;
      setState(() => _isLoadingDepot = false);
    }
  }

  dynamic _safeJsonDecode(String body) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) throw const FormatException("Empty response");

    final lower = trimmed.toLowerCase();
    if (lower.startsWith('<!doctype') || lower.startsWith('<html') || lower.contains('<html')) {
      throw const FormatException("Server returned HTML instead of JSON");
    }

    try {
      return jsonDecode(trimmed);
    } catch (_) {}

    final startArr = trimmed.indexOf('[');
    final endArr = trimmed.lastIndexOf(']');
    if (startArr != -1 && endArr != -1 && endArr > startArr) {
      final arrText = trimmed.substring(startArr, endArr + 1);
      return jsonDecode(arrText);
    }

    throw FormatException("Invalid JSON: ${trimmed.substring(0, trimmed.length > 120 ? 120 : trimmed.length)}");
  }

  @override
  void dispose() {
    _goodQtyController.dispose();
    super.dispose();
  }

  Future<bool> _handleWillPop() async {
    if (!_isBoxReady) return true;
    if (_chalanBox.isEmpty) return true;

    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirmation"),
        content: const Text("Do you want to go back without submitting???"),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text("No")),
          TextButton(
            onPressed: () async {
              await _chalanBox.clear();
              if (mounted) setState(() {});
              Navigator.of(ctx).pop(true);
            },
            child: const Text("Yes"),
          ),
        ],
      ),
    );

    return shouldLeave ?? false;
  }

  double _parseQty(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  Future<void> sendTransec() async {
    final uri = _u(
      '/ords/rpro/invtran/Depot_Prod_Transfer',
      query: {
        "P_T_ORGANIZATION_ID": 7162,
        "P_F_ORGANIZATION_ID": 7172,
        "P_INVENTORY_ITEM_ID": 5058048,
        "p_itemlotno": "PB025070269369",
        "P_FLOCATOR_ID": 21914,
        "P_QTY": 1,
        "p_userid": 506618,
        "P_SHIPMENT_NUMBER": 316021,
      },
    );

    final request = http.MultipartRequest('POST', uri);
    final response = await request.send();

    if (response.statusCode == 200) {
      print(await response.stream.bytesToString());
    } else {
      print(response.reasonPhrase);
    }
  }

  Future<void> _submitTransfer() async {
    if (!_isBoxReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please wait, box is not ready yet.")),
      );
      return;
    }

    if (_selectedFromDepot == null || _selectedToDepot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select From & To Depot first.")),
      );
      return;
    }

    if (_chalanBox.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No items to submit")),
      );
      return;
    }

    final int fromDepotId = int.tryParse('${_selectedFromDepot!.organizationId}') ?? 0;
    final int toDepotId = int.tryParse('${_selectedToDepot!.organizationId}') ?? 0;
    final int userId = int.tryParse('${loggedUser.userId}') ?? 0;

    const String shipmentNumber = "316021";

    final items = _chalanBox.values.toList().cast<Map>();

    // ✅ API-safe items payload (match previous page)
    final List<Map<String, dynamic>> itemsJson = items.map((raw) {
      final data = Map<String, dynamic>.from(raw);

      final String lotNo = (data['lotno'] ?? '').toString().trim();
      final double goodQtyD = _parseQty(data['goodQty']);
      final num goodQty = (goodQtyD == goodQtyD.roundToDouble()) ? goodQtyD.toInt() : goodQtyD;

      final int? inventoryItemId = int.tryParse('${data['inventoryItemId']}');
      final int? locatorId = int.tryParse('${data['locatorId']}');

      return {
        "inventoryItemId": inventoryItemId,
        "lotNo": lotNo,
        "locatorId": locatorId,
        "goodQty": goodQty,
      };
    }).toList();

    final hasInvalid = itemsJson.any((e) =>
    e["inventoryItemId"] == null ||
        e["locatorId"] == null ||
        (e["lotNo"] as String).isEmpty ||
        (e["goodQty"] as num) <= 0);

    if (hasInvalid) {
      debugPrint("❌ INVALID ITEMS: ${jsonEncode(itemsJson)}");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Some items missing inventoryItemId/locatorId/lotNo or invalid qty."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final body = {
      "fromDepotId": fromDepotId,
      "toDepotId": toDepotId,
      "userId": userId,
      "shipmentNumber": shipmentNumber,
      "items": itemsJson,
    };

    debugPrint("🚀 TRANSFER BODY SENDING: ${jsonEncode(body)}");

    try {
      final response = await http.post(
        _u('/ords/rpro/invtran/Depot_Prod_Transfer'),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      );

      final respBody = utf8.decode(response.bodyBytes).trim();
      debugPrint("RAW HTTP ${response.statusCode}: $respBody");

      dynamic decoded;
      try {
        decoded = _safeJsonDecode(respBody);
      } catch (_) {
        decoded = null;
      }

      Map<String, dynamic> resJson = {};
      if (decoded is Map<String, dynamic>) resJson = decoded;

      final int? apiStatus = (resJson['status_code'] is int)
          ? resJson['status_code'] as int
          : int.tryParse('${resJson['status_code']}');

      final String? apiMessage = resJson['error_message']?.toString() ?? resJson['message']?.toString();

      final bool isSuccess = (response.statusCode == 200) && (apiStatus == null || apiStatus == 200);

      if (isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Transfer submitted successfully"),
            backgroundColor: Colors.green,
          ),
        );

        await _chalanBox.clear();
        if (mounted) setState(() {});
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Transfer failed: ${apiMessage ?? 'Unknown error'}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      debugPrint("Transfer error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _handleWillPop,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: CommonAppBar(appBartitle: "om10A${widget.fromName}"),
        body: !_isBoxReady
            ? const Center(child: CircularProgressIndicator())
            : BlocListener<ItemQrCubit, ItemQrState>(
          listener: (context, state) {
            if (state is ItemQrDataError) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Unable to Get Item QR Data"),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 10),

                /// FROM DEPOT
                DropdownButtonFormField<DepotModel>(
                  value: _selectedFromDepot,
                  decoration: const InputDecoration(
                    labelText: 'Select Customer PO',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  isExpanded: true,
                  items: _depotList
                      .where((d) => d != _selectedToDepot)
                      .map((d) => DropdownMenuItem<DepotModel>(
                    value: d,
                    child: Text(d.organizationName),
                  ))
                      .toList(),
                  onChanged: _depotList.isEmpty || _hasChalanItems
                      ? null
                      : (value) {
                    setState(() {
                      _selectedFromDepot = value;
                      if (_selectedToDepot == _selectedFromDepot) {
                        _selectedToDepot = null;
                      }
                    });
                  },
                ),

                const SizedBox(height: 20),

                /// TO DEPOT
                DropdownButtonFormField<DepotModel>(
                  value: _selectedToDepot,
                  decoration: const InputDecoration(
                    labelText: 'Select Organization',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  isExpanded: true,
                  items: _depotList
                      .where((d) => d != _selectedFromDepot)
                      .map((d) => DropdownMenuItem<DepotModel>(
                    value: d,
                    child: Text(d.organizationName),
                  ))
                      .toList(),
                  onChanged: _depotList.isEmpty || _hasChalanItems
                      ? null
                      : (value) {
                    setState(() {
                      _selectedToDepot = value;
                      if (_selectedFromDepot == _selectedToDepot) {
                        _selectedFromDepot = null;
                      }
                    });
                  },
                ),

                if (_isLoadingDepot)
                  const Padding(
                    padding: EdgeInsets.only(top: 6.0),
                    child: Text(
                      "Loading depot list...",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),

                Row(
                  children: [
                    Expanded(
                      child: ReadQrWidget(
                        qrType: "Item QR",
                        onPressed: () async {
                          if (_selectedFromDepot == null || _selectedToDepot == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Please select both From & To Depot before scanning QR."),
                              ),
                            );
                            return;
                          }

                          final controller = MobileScannerController();
                          final data = await buildScanner(context, controller);
                          controller.dispose();

                          debugPrint("++++++++++++Transfer qr data $data++++++++++++++++++++++");









                          // ✅ capture inv & locator for submit payload
                          // _scanInventoryItemId = _extractInventoryItemIdFromScan(data);
                          // _scanLocatorId = _extractLocatorIdFromScan(data);



                          final lines = _scanLines(data);
                          debugPrint("🧾 QR LINES => ${lines.join(" | ")}");

                          _scanInventoryItemId = _extractInventoryItemIdFromScan(data);
                          _scanLocatorId = _extractLocatorIdFromScan(data);

                          debugPrint("✅ invId=$_scanInventoryItemId, locId=$_scanLocatorId");









                          if (context.mounted) {
                            context.read<ItemQrCubit>().setItemData(itemQrData: data);
                          }
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                /// QR DATA & QTY EDIT
                BlocConsumer<ItemQrCubit, ItemQrState>(
                  listener: (context, state) {},
                  builder: (context, state) {
                    if (state is ItemQrInitial) itemQrData = null;

                    if (state is ItemQrDataLoaded) {
                      itemQrData = state.userBatchQrData;
                      _goodQtyController.text = itemQrData?.goodQty?.toString() ?? "";

                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: appTheme.primary.withOpacity(0.2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(itemQrData?.itemname ?? "", style: textTheme.bodyMedium),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(itemQrData?.custname ?? "", style: textTheme.bodyMedium),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  flex: 2,
                                  child: Row(
                                    children: [
                                      Text("Lot: ", style: textTheme.bodyMedium),
                                      const SizedBox(width: 5),
                                      Expanded(child: Text(itemQrData?.lotno ?? "", style: textTheme.bodyMedium)),
                                    ],
                                  ),
                                ),
                                Flexible(
                                  child: Row(
                                    children: [
                                      Text("Qty: ", style: textTheme.bodyMedium),
                                      const SizedBox(width: 5),
                                      Expanded(
                                        child: TextField(
                                          controller: _goodQtyController,
                                          keyboardType: TextInputType.number,
                                          textAlign: TextAlign.right,
                                          style: textTheme.bodyMedium,
                                          decoration: const InputDecoration(
                                            isDense: true,
                                            border: InputBorder.none,
                                            enabledBorder: InputBorder.none,
                                            focusedBorder: InputBorder.none,
                                            disabledBorder: InputBorder.none,
                                            contentPadding: EdgeInsets.zero,
                                            hintText: "Qty",
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),

                const SizedBox(height: 15),

                /// ADD BUTTON (Hive save)
                BlocBuilder<ItemQrCubit, ItemQrState>(
                  builder: (context, state) {
                    if (state is ItemQrDataLoaded) {
                      itemQrData = state.userBatchQrData;

                      return Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (itemQrData == null) return;

                            final double originalQty = _parseQty(itemQrData?.goodQty);
                            final double? editedQty = double.tryParse(_goodQtyController.text.trim());

                            if (editedQty == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Please enter a valid quantity")),
                              );
                              return;
                            }

                            if (editedQty > originalQty) {
                              _goodQtyController.text = originalQty.toString();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Qty cannot be greater than scanned qty ($originalQty).")),
                              );
                              return;
                            }

                            if (editedQty <= 0.0) {
                              _goodQtyController.text = originalQty.toString();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Qty cannot be less or equal than 0.")),
                              );
                              return;
                            }

                            final currentLotNo = itemQrData?.lotno?.toString().trim();
                            if (currentLotNo == null || currentLotNo.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Lot No not found.")),
                              );
                              return;
                            }

                            // ✅ inv/loc must exist for submit
                            final int? invId = _scanInventoryItemId ?? _fallbackInvIdFromItemName(itemQrData?.itemname);
                            final int? locId = _scanLocatorId;

                            if (invId == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("inventoryItemId not found. ItemName: ${itemQrData?.itemname ?? '-'}"),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }

                            if (locId == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("locatorId not found from QR scan."),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }

                            final mapToStore = {
                              'itemname': itemQrData?.itemname,
                              'custname': itemQrData?.custname,
                              'lotno': currentLotNo,
                              'goodQty': editedQty,
                              'inventoryItemId': invId,
                              'locatorId': locId,
                            };

                            final items = _chalanBox.values.toList().cast<Map>();
                            final existingIndex = items.indexWhere((m) => m['lotno'] == currentLotNo);

                            if (existingIndex != -1) {
                              final existingKey = _chalanBox.keyAt(existingIndex);
                              final existingMap = Map<String, dynamic>.from(items[existingIndex]);

                              final double existingQty = _parseQty(existingMap['goodQty']);
                              final double updatedQty = existingQty + editedQty;

                              existingMap['goodQty'] = updatedQty;
                              existingMap['inventoryItemId'] ??= invId;
                              existingMap['locatorId'] ??= locId;

                              await _chalanBox.put(existingKey, existingMap);

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Qty updated for lot $currentLotNo: $existingQty → $updatedQty")),
                              );
                            } else {
                              await _chalanBox.add(mapToStore);
                            }

                            if (mounted) setState(() {});
                            _goodQtyController.clear();
                            _scanInventoryItemId = null;
                            _scanLocatorId = null;
                            context.read<ItemQrCubit>().resetItemData();
                          },
                          child: Text(
                            "Add",
                            style: textTheme.bodyMedium!.copyWith(color: appTheme.white),
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),

                const SizedBox(height: 15),

                /// LIST + SUBMIT
                Expanded(
                  child: ValueListenableBuilder<Box>(
                    valueListenable: _chalanBox.listenable(),
                    builder: (context, box, _) {
                      if (box.isEmpty) {
                        return const Center(child: Text("No items added"));
                      }

                      final items = box.values.toList().cast<Map>();

                      return Column(
                        children: [
                          Expanded(
                            child: ListView.separated(
                              padding: const EdgeInsets.all(12),
                              itemCount: items.length,
                              separatorBuilder: (context, index) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final data = items[index];
                                final key = box.keyAt(index);

                                final itemName = (data['itemname'] as String?) ?? "-";
                                final lotNo = data['lotno'] as String?;
                                final goodQty = data['goodQty']?.toString();

                                return Dismissible(
                                  key: ValueKey('$lotNo-$itemName-$index'),
                                  direction: DismissDirection.startToEnd,
                                  background: Container(
                                    alignment: Alignment.centerLeft,
                                    padding: const EdgeInsets.symmetric(horizontal: 20),
                                    color: Colors.red,
                                    child: const Icon(Icons.delete, color: Colors.white),
                                  ),
                                  confirmDismiss: (direction) async {
                                    final result = await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: const Text("Delete item"),
                                        content: const Text("Do you want to delete this item?"),
                                        actions: [
                                          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text("No")),
                                          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text("Yes")),
                                        ],
                                      ),
                                    );

                                    if (result == true) {
                                      await box.delete(key);
                                      setState(() {});
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text("Item removed")),
                                      );
                                    }
                                    return false;
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          itemName,
                                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Expanded(child: _buildInfoTile("Lot No", lotNo)),
                                            Expanded(child: _buildInfoTile("Good Qty", goodQty)),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                              onPressed: () async => _submitTransfer(),
                              child: const Text('Transect', style: TextStyle(color: Colors.white)),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                const SizedBox(height: 45),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTile(String label, String? value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(value ?? "-", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }
}







