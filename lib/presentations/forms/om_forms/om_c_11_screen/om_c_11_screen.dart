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
// import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_1_screen/bloc/lot_trn_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/om_forms/om_c_9_screen/bloc/out_chalan_item_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_25_screen/opm_c_25_screen.dart';
// import 'package:sqflite/sqflite.dart';
// import '../../../../app_data/models/depot_model.dart';
//
// class OmC11Screen extends StatelessWidget {
//   const OmC11Screen({super.key, required this.fromName});
//   static const String routeName = "OM-C-11-SCREEN";
//   static const String routePath = "/OM-C-11-SCREEN";
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (context) => ItemQrCubit()),
//         BlocProvider(create: (context) => OutChalanItemBloc(getService())),
//       ],
//       child: OmC11ScreenBody(fromName: fromName),
//     );
//   }
// }
//
// class OmC11ScreenBody extends StatefulWidget {
//   const OmC11ScreenBody({super.key, required this.fromName});
//   final String fromName;
//
//   @override
//   State<OmC11ScreenBody> createState() => _OmC8ScreenBodyState();
// }
//
// class _OmC8ScreenBodyState extends State<OmC11ScreenBody> {
//   final TextEditingController _goodQtyController = TextEditingController();
//   late UserInfoModel loggedUser;
//   UserBatchQrData? itemQrData;
//
//   String? _selectedFromData;
//   String? _selectedToData;
//   List<DepotModel> _depotList = [];
//   DepotModel? _selectedFromDepot;
//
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
//     _chalanBox = await Hive.openBox(widget.fromName);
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
//     if (_selectedFromDepot == null) {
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
//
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
//         appBar: CommonAppBar(appBartitle: "om11"+widget.fromName),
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
//                     labelText: 'Select Receiver Organization',
//                     border: OutlineInputBorder(),
//                     isDense: true,
//                   ),
//                   isExpanded: true,
//
//                   // ✅ FIX HERE
//                   items: _depotList.map((d) {
//                     return DropdownMenuItem<DepotModel>(
//                       value: d,
//                       child: Text(
//                         d.organizationName,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     );
//                   }).toList(),
//
//                   onChanged: _depotList.isEmpty || _hasChalanItems
//                       ? null
//                       : (value) {
//                     setState(() {
//                       _selectedFromDepot = value;
//                     });
//                   },
//                 ),
//
//
//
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
//                           if (_selectedFromDepot == null) {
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
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/healper_functions.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/om_forms/om_c_9_screen/bloc/out_chalan_item_bloc.dart';

import '../../../../app_data/models/depot_model.dart';
import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';

class OmC11Screen extends StatelessWidget {
  const OmC11Screen({super.key, required this.fromName});
  static const String routeName = "OM-C-11-SCREEN";
  static const String routePath = "/OM-C-11-SCREEN";
  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ItemQrCubit()),
        BlocProvider(create: (_) => OutChalanItemBloc(getService())),
      ],
      child: OmC11ScreenBody(fromName: fromName),
    );
  }
}

class OmC11ScreenBody extends StatefulWidget {
  const OmC11ScreenBody({super.key, required this.fromName});
  final String fromName;

  @override
  State<OmC11ScreenBody> createState() => _OmC11ScreenBodyState();
}

class _OmC11ScreenBodyState extends State<OmC11ScreenBody> {
  final TextEditingController _goodQtyController = TextEditingController();

  // QR scanner controller
  final MobileScannerController controller = MobileScannerController();

  late UserInfoModel loggedUser;
  UserBatchQrData? itemQrData;

  // DEPOT
  List<DepotModel> _depotList = [];
  DepotModel? _selectedFromDepot;
  bool _isLoadingDepot = false;
  String? _depotError;

  // ✅ Static Transfer IDs (API নাই তাই static)
  final List<String> _transferIds = [
    "316021",
    "316022",
    "316023",
    "316024",
    "316025",
    "316026",
    "316027",
  ];
  String? _selectedTransferId;
  final TextEditingController _transferSearchCtrl = TextEditingController();

  // ✅ Hive বাদ — items memory তে রাখবো
  final List<Map<String, dynamic>> _items = [];
  bool get _hasItems => _items.isNotEmpty;

  @override
  void initState() {
    super.initState();
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    _fetchDepotList();
  }

  @override
  void dispose() {
    _goodQtyController.dispose();
    _transferSearchCtrl.dispose();
    controller.dispose();
    super.dispose();
  }

  /// ✅ handles: normal JSON, {items:[...]} wrapper, HTML error page
  dynamic _safeJsonDecode(String body) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) throw const FormatException("Empty response");

    final lower = trimmed.toLowerCase();
    if (lower.startsWith('<!doctype') ||
        lower.startsWith('<html') ||
        lower.contains('<html')) {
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

    throw FormatException(
      "Invalid JSON: ${trimmed.substring(0, trimmed.length > 120 ? 120 : trimmed.length)}",
    );
  }

  Future<void> _fetchDepotList() async {
    if (!mounted) return;

    setState(() {
      _isLoadingDepot = true;
      _depotError = null;
    });

    try {
      final res = await http.get(
        Uri.parse('https://ego.rflgroupbd.com:8077/ords/rpro/invtran/Depot_List'),
        headers: const {'Accept': 'application/json'},
      );

      final body = utf8.decode(res.bodyBytes).trim();

      if (res.statusCode != 200) {
        throw Exception("Depot API failed: HTTP ${res.statusCode}");
      }

      final decoded = _safeJsonDecode(body);

      List<dynamic> rawList = [];
      if (decoded is List) {
        rawList = decoded;
      } else if (decoded is Map<String, dynamic>) {
        final items = decoded['items'] ?? decoded['ITEMS'] ?? decoded['Items'];
        if (items is List) rawList = items;
      }

      if (rawList.isEmpty) {
        throw const FormatException("Depot list not found in response");
      }

      final depots = rawList
          .whereType<Map>()
          .map((e) => DepotModel.fromJson(Map<String, dynamic>.from(e)))
          .where((d) => d.organizationName.trim().isNotEmpty)
          .toList()
        ..sort((a, b) => a.organizationName.compareTo(b.organizationName));

      if (!mounted) return;
      setState(() {
        _depotList = depots;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _depotList = [];
        _depotError = e.toString();
      });
    } finally {
      if (!mounted) return;
      setState(() => _isLoadingDepot = false);
    }
  }

  /// 🔢 Helper: qty convert to double
  double _parseQty(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  void _openTransferPicker() {
    final all = List<String>.from(_transferIds);
    _transferSearchCtrl.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        List<String> filtered = all;

        return StatefulBuilder(
          builder: (ctx, setModalState) {
            void doFilter(String q) {
              final query = q.toLowerCase().trim();
              setModalState(() {
                filtered =
                    all.where((x) => x.toLowerCase().contains(query)).toList();
              });
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 12,
              ),
              child: SizedBox(
                height: MediaQuery.of(ctx).size.height * 0.60,
                child: Column(
                  children: [
                    Container(
                      height: 4,
                      width: 48,
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey.shade400,
                      ),
                    ),
                    TextField(
                      controller: _transferSearchCtrl,
                      onChanged: doFilter,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search transfer id...',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: filtered.isEmpty
                          ? const Center(child: Text("No transfer id found"))
                          : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) =>
                        const Divider(height: 1),
                        itemBuilder: (ctx, i) {
                          final id = filtered[i];
                          return ListTile(
                            title: Text(id),
                            trailing: _selectedTransferId == id
                                ? const Icon(Icons.check_circle,
                                color: Colors.green)
                                : null,
                            onTap: () {
                              setState(() => _selectedTransferId = id);
                              Navigator.pop(ctx);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _submitTransfer() async {
    if (_selectedFromDepot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select Receiver Organization.")),
      );
      return;
    }

    final String shipmentNumber = (_selectedTransferId ?? "").trim();
    if (shipmentNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a Transfer ID first.")),
      );
      return;
    }

    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No items to submit")),
      );
      return;
    }

    final int fromDepotId =
        int.tryParse('${_selectedFromDepot!.organizationId}') ?? 0;

    final int userId = int.tryParse('${loggedUser.userId}') ?? 0;

    // items array
    final List<Map<String, dynamic>> itemsJson = _items.map((data) {
      final String? lotNo = data['lotno']?.toString();
      final String? itemName = data['itemname']?.toString();
      final double goodQty = _parseQty(data['goodQty']);

      final int? inventoryItemId = int.tryParse('${data['inventoryItemId']}');
      final int? locatorId = int.tryParse('${data['locatorId']}');

      return {
        "lotNo": lotNo,
        "itemName": itemName,
        "goodQty": goodQty,
        "inventoryItemId": inventoryItemId,
        "locatorId": locatorId,
      };
    }).toList();

    final body = {
      "fromDepotId": fromDepotId,
      "userId": userId,
      "shipmentNumber": shipmentNumber,
      "items": itemsJson,
    };

    debugPrint("🚀 TRANSFER BODY SENDING: ${jsonEncode(body)}");

    try {
      final response = await http.post(
        Uri.parse('https://ego.rflgroupbd.com:8077/ords/rpro/invtran/Depot_Prod_Transfer'),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      );

      debugPrint("RAW RESPONSE: ${response.body}");

      Map<String, dynamic> resJson = {};
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) resJson = decoded;
      } catch (_) {}

      final int? apiStatus =
      resJson['status_code'] is int ? resJson['status_code'] as int : null;

      final String? apiMessage = resJson['error_message']?.toString() ??
          resJson['message']?.toString();

      if (response.statusCode == 200 && apiStatus == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Transfer submitted successfully"),
            backgroundColor: Colors.green,
          ),
        );

        setState(() {
          _items.clear();
          itemQrData = null;
        });

        context.read<ItemQrCubit>().resetItemData();
        _goodQtyController.clear();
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
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => true,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: CommonAppBar(appBartitle: "om11${widget.fromName}"),
        body: BlocListener<ItemQrCubit, ItemQrState>(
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 10),

                /// RECEIVER ORGANIZATION
                DropdownButtonFormField<DepotModel>(
                  value: _selectedFromDepot,
                  decoration: const InputDecoration(
                    labelText: 'Select Receiver Organization',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  isExpanded: true,
                  items: _depotList.map((d) {
                    return DropdownMenuItem<DepotModel>(
                      value: d,
                      child: Text(
                        d.organizationName,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: _depotList.isEmpty || _hasItems
                      ? null
                      : (value) {
                    setState(() {
                      _selectedFromDepot = value;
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

                if (_depotError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6.0),
                    child: Text(
                      _depotError!,
                      style: const TextStyle(fontSize: 12, color: Colors.red),
                    ),
                  ),

                const SizedBox(height: 10),

                /// ✅ TRANSFER ID (Static + Search)
                GestureDetector(
                  onTap: _hasItems ? null : _openTransferPicker,
                  child: AbsorbPointer(
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Select Transfer ID',
                        border: OutlineInputBorder(),
                        isDense: true,
                        suffixIcon: Icon(Icons.arrow_drop_down),
                      ),
                      child: Text(
                        _selectedTransferId ?? "Tap to search & select",
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                /// QR BUTTON
                Row(
                  children: [
                    Expanded(
                      child: ReadQrWidget(
                        qrType: "Item QR",
                        onPressed: () async {
                          if (_selectedFromDepot == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Please select Receiver Organization first.",
                                ),
                              ),
                            );
                            return;
                          }
                          if ((_selectedTransferId ?? "").trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Please select Transfer ID first.",
                                ),
                              ),
                            );
                            return;
                          }

                          final data = await buildScanner(context, controller);
                          if (!context.mounted) return;

                          context
                              .read<ItemQrCubit>()
                              .setItemData(itemQrData: data);

                          debugPrint("✅ QR DATA: $data");
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                /// QR DATA + QTY EDIT
                BlocConsumer<ItemQrCubit, ItemQrState>(
                  listener: (context, state) {},
                  builder: (context, state) {
                    if (state is ItemQrInitial) {
                      itemQrData = null;
                      return const SizedBox.shrink();
                    }

                    if (state is ItemQrDataLoaded) {
                      itemQrData = state.userBatchQrData;
                      _goodQtyController.text =
                          itemQrData?.goodQty?.toString() ?? "";

                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: appTheme.primary.withOpacity(0.2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(itemQrData?.itemname ?? "",
                                style: textTheme.bodyMedium),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(itemQrData?.custname ?? "",
                                    style: textTheme.bodyMedium),
                              ],
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  flex: 2,
                                  child: Row(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text("Lot: ", style: textTheme.bodyMedium),
                                      const SizedBox(width: 5),
                                      Expanded(
                                        child: Text(itemQrData?.lotno ?? "",
                                            style: textTheme.bodyMedium),
                                      ),
                                    ],
                                  ),
                                ),
                                Flexible(
                                  child: Row(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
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

                const SizedBox(height: 12),

                /// ADD BUTTON (Memory list)
                BlocBuilder<ItemQrCubit, ItemQrState>(
                  builder: (context, state) {
                    if (state is! ItemQrDataLoaded) return const SizedBox.shrink();

                    itemQrData = state.userBatchQrData;

                    return Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        onPressed: () {
                          if (itemQrData == null) return;

                          final double originalQty =
                          _parseQty(itemQrData?.goodQty);

                          final double? editedQty =
                          double.tryParse(_goodQtyController.text.trim());

                          if (editedQty == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Please enter a valid quantity"),
                              ),
                            );
                            return;
                          }

                          if (editedQty > originalQty) {
                            _goodQtyController.text = originalQty.toString();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  "Qty cannot be greater than scanned qty ($originalQty).",
                                ),
                              ),
                            );
                            return;
                          }

                          if (editedQty <= 0.0) {
                            _goodQtyController.text = originalQty.toString();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Qty cannot be less or equal than 0."),
                              ),
                            );
                            return;
                          }

                          final currentLotNo = itemQrData?.lotno;

                          // ✅ dynamic দিয়ে inventoryItemId/locatorId safe access
                          final dynamic dyn = itemQrData as dynamic;
                          final invId = dyn.inventoryItemId;
                          final locId = dyn.locatorId;

                          final mapToStore = <String, dynamic>{
                            'itemname': itemQrData?.itemname,
                            'custname': itemQrData?.custname,
                            'lotno': currentLotNo,
                            'goodQty': editedQty,
                            'inventoryItemId': invId,
                            'locatorId': locId,
                          };

                          if (currentLotNo != null && currentLotNo.isNotEmpty) {
                            final existingIndex = _items.indexWhere(
                                  (m) => m['lotno'] == currentLotNo,
                            );

                            if (existingIndex != -1) {
                              final existingQty =
                              _parseQty(_items[existingIndex]['goodQty']);
                              final updatedQty = existingQty + editedQty;

                              setState(() {
                                _items[existingIndex]['goodQty'] = updatedQty;
                              });

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    "Qty updated for lot $currentLotNo: $existingQty → $updatedQty",
                                  ),
                                ),
                              );
                            } else {
                              setState(() => _items.add(mapToStore));
                            }
                          } else {
                            setState(() => _items.add(mapToStore));
                          }

                          _goodQtyController.clear();
                          context.read<ItemQrCubit>().resetItemData();
                        },
                        child: Text(
                          "Add",
                          style: textTheme.bodyMedium!.copyWith(
                            color: appTheme.white,
                          ),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 10),

                /// LIST + SUBMIT
                Expanded(
                  child: _items.isEmpty
                      ? const Center(child: Text("No items added"))
                      : Column(
                    children: [
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.all(12),
                          itemCount: _items.length,
                          separatorBuilder: (_, __) =>
                          const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final data = _items[index];
                            final itemName =
                                (data['itemname'] as String?) ?? "-";
                            final lotNo = data['lotno'] as String?;
                            final goodQty = data['goodQty']?.toString();

                            return Dismissible(
                              key: ValueKey("$index-${lotNo ?? ''}"),
                              direction: DismissDirection.startToEnd,
                              background: Container(
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20),
                                color: Colors.red,
                                child: const Icon(Icons.delete,
                                    color: Colors.white),
                              ),
                              confirmDismiss: (_) async {
                                final result = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text("Delete item"),
                                    content: const Text(
                                        "Do you want to delete this item?"),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(ctx).pop(false),
                                        child: const Text("No"),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(ctx).pop(true),
                                        child: const Text("Yes"),
                                      ),
                                    ],
                                  ),
                                );

                                if (result == true) {
                                  setState(() => _items.removeAt(index));
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(
                                    const SnackBar(
                                      content: Text("Item removed"),
                                    ),
                                  );
                                }
                                return result ?? false;
                              },
                              child: Container(
                                padding: const EdgeInsets.all(16.0),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.06),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      itemName,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildInfoTile(
                                            "Lot No",
                                            lotNo,
                                          ),
                                        ),
                                        Expanded(
                                          child: _buildInfoTile(
                                            "Good Qty",
                                            goodQty,
                                          ),
                                        ),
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
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                          ),
                          onPressed: _submitTransfer,
                          child: const Text(
                            'Transect',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),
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
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 2),
        Text(
          value ?? "-",
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
