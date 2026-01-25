//
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'package:http/http.dart' as http;
// import 'package:mobile_scanner/mobile_scanner.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/healper_functions.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/om_forms/om_c_9_screen/bloc/out_chalan_item_bloc.dart';
//
// import '../../../../app_data/models/depot_model.dart';
//
// class OmC10Screen extends StatelessWidget {
//   const OmC10Screen({super.key, required this.fromName});
//   static const String routeName = "OM-C-9-SCREEN";
//   static const String routePath = "/OM-C-9-SCREEN";
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (context) => ItemQrCubit()),
//         BlocProvider(create: (context) => OutChalanItemBloc(getService())),
//       ],
//       child: OmC9ScreenBody(fromName: fromName),
//     );
//   }
// }
//
// class OmC9ScreenBody extends StatefulWidget {
//   const OmC9ScreenBody({super.key, required this.fromName});
//   final String fromName;
//
//   @override
//   State<OmC9ScreenBody> createState() => _OmC8ScreenBodyState();
// }
//
// class _OmC8ScreenBodyState extends State<OmC9ScreenBody> {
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
//     _chalanBox = await Hive.openBox('out_chalan_items');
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
//     // 0) basic guards
//     if (!_isBoxReady) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please wait, box is not ready yet.")),
//       );
//       return;
//     }
//
//     if (_selectedFromDepot == null || _selectedToDepot == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please select From & To Depot first.")),
//       );
//       return;
//     }
//
//     if (_chalanBox.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("No items to submit")),
//       );
//       return;
//     }
//
//     // 1) ids build
//     final int fromDepotId =
//         int.tryParse('${_selectedFromDepot!.organizationId}') ?? 0;
//     final int toDepotId =
//         int.tryParse('${_selectedToDepot!.organizationId}') ?? 0;
//     final int userId = int.tryParse('${loggedUser.userId}') ?? 0;
//
//     // তোমার মতো constant রাখতে চাইলে:
//     const String shipmentNumber = "328102"; // <-- এখানে তোমার shipment number বসাও
//
//     if (fromDepotId <= 0 || toDepotId <= 0 || userId <= 0) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Invalid depot/user id. Please re-check.")),
//       );
//       return;
//     }
//
//     // helper: qty int হলে int পাঠাবে, না হলে double
//     num _qtyToNum(double q) =>
//         (q == q.roundToDouble()) ? q.toInt() : q;
//
//     // 2) read items from hive
//     final List<Map> items = _chalanBox.values.toList().cast<Map>();
//
//     // 3) build itemsJson exactly like API expects
//     final List<Map<String, dynamic>> itemsJson = items.map((raw) {
//       final m = Map<String, dynamic>.from(raw);
//
//       final int? inventoryItemId = int.tryParse('${m['inventoryItemId']}');
//       final int? locatorId = int.tryParse('${m['locatorId']}');
//       final String lotNo = (m['lotno'] ?? '').toString().trim();
//
//       final double goodQtyD = _parseQty(m['goodQty']);
//       final num goodQty = _qtyToNum(goodQtyD);
//
//       return {
//         "inventoryItemId": inventoryItemId,
//         "lotNo": lotNo,
//         "locatorId": locatorId,
//         "goodQty": goodQty,
//       };
//     }).toList();
//
//     // 4) validation: missing হলে submit আটকাবে
//     final hasInvalid = itemsJson.any((e) =>
//     e["inventoryItemId"] == null ||
//         e["locatorId"] == null ||
//         (e["lotNo"] as String).isEmpty ||
//         (e["goodQty"] as num) <= 0);
//
//     if (hasInvalid) {
//       // কোনটা invalid সেটা debug এ দেখাও
//       debugPrint("❌ INVALID ITEMS: ${jsonEncode(itemsJson)}");
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text(
//             "Some items missing inventoryItemId/locatorId/lotNo or invalid qty.",
//           ),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     // 5) final body
//     final Map<String, dynamic> body = {
//       "fromDepotId": fromDepotId,
//       "toDepotId": toDepotId,
//       "userId": userId,
//       "shipmentNumber": shipmentNumber,
//       "items": itemsJson,
//     };
//
//     debugPrint("🚀 TRANSFER BODY: ${jsonEncode(body)}");
//
//     try {
//       final response = await http.post(
//         Uri.parse('https://ego.rflgroupbd.com:8077/ords/rpro/invtran/Depot_Prod_Transfer'),
//         headers: const {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: jsonEncode(body),
//       );
//
//       final respBody = utf8.decode(response.bodyBytes).trim();
//       debugPrint("RAW HTTP ${response.statusCode}: $respBody");
//
//       // response json parse (safe)
//       dynamic decoded;
//       try {
//         decoded = _safeJsonDecode(respBody); // তোমার আগের method reuse
//       } catch (_) {
//         decoded = null;
//       }
//
//       Map<String, dynamic> resJson = {};
//       if (decoded is Map<String, dynamic>) resJson = decoded;
//
//       final int? apiStatus = (resJson['status_code'] is int)
//           ? resJson['status_code'] as int
//           : int.tryParse('${resJson['status_code']}');
//
//       final String? apiMessage =
//           resJson['error_message']?.toString() ??
//               resJson['message']?.toString();
//
//       // ✅ Success condition
//       final bool isSuccess =
//           (response.statusCode == 200) && (apiStatus == null || apiStatus == 200);
//
//       if (isSuccess) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text("Transfer submitted successfully"),
//             backgroundColor: Colors.green,
//           ),
//         );
//
//         await _chalanBox.clear();
//         if (mounted) setState(() {}); // dropdown unlock, list clear
//         return;
//       }
//
//       // ❌ Failure
//       final msg = apiMessage ??
//           "HTTP ${response.statusCode} (status_code=${apiStatus ?? 'n/a'})";
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Transfer failed: $msg"),
//           backgroundColor: Colors.red,
//         ),
//       );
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
//   ////////////////////////////////////////////////////////
//
//
//   int? _scanInventoryItemId;
//   int? _scanLocatorId;
//
//   int? _extractInventoryItemIdFromScan(String scan) {
//     final lines = scan.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
//     if (lines.isEmpty) return null;
//
//     // প্রথম লাইনে সাধারণত item name থাকে: "837793-Refrigerator Box..."
//     final firstLine = lines.first;
//
//     final firstPart = firstLine.split('-').first.trim(); // "837793"
//     final digits = RegExp(r'^\d+').firstMatch(firstPart)?.group(0) ?? firstPart;
//
//     return int.tryParse(digits);
//   }
//
//   int? _extractLocatorIdFromScan(String scan) {
//     // JSON style: "locatorId":21914
//     final m1 = RegExp(r'"locatorId"\s*:\s*(\d+)', caseSensitive: false).firstMatch(scan);
//     if (m1 != null) return int.tryParse(m1.group(1)!);
//
//     // Text style: Locator: 21914 / locator_id=21914 / flocator=21914
//     final m2 = RegExp(r'(locatorId|locator_id|locator|flocator)\s*[:=]\s*(\d+)', caseSensitive: false)
//         .firstMatch(scan);
//     if (m2 != null) return int.tryParse(m2.group(2)!);
//
//     return null;
//   }
//
//   int? _fallbackInvIdFromItemName(String? itemName) {
//     if (itemName == null) return null;
//     final s = itemName.trim();
//     if (s.isEmpty) return null;
//
//     final firstPart = s.split('-').first.trim();
//     final digits = RegExp(r'^\d+').firstMatch(firstPart)?.group(0) ?? firstPart;
//     return int.tryParse(digits);
//   }
//
//
//
//
//
//
//
//
//
//
//
// /////////////////////////////////////////////////////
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
//         appBar: CommonAppBar(appBartitle: "om10"+widget.fromName),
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
//                     labelText: 'Select from Depot',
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
//                     labelText: 'Select to Depot',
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
//                           MobileScannerController? controller = MobileScannerController();
//
//                           var data = await buildScanner(context, controller);
//
//
//                           debugPrint("++++++++++++Transfer qr data ${data}++++++++++++++++++++++");
//
//                           _scanInventoryItemId = _extractInventoryItemIdFromScan(data);
//                           _scanLocatorId = _extractLocatorIdFromScan(data);
//
//
//                           if (context.mounted) {
//                             context
//                                 .read<ItemQrCubit>()
//                                 .setItemData(itemQrData: data);
//
//                             print(
//                                 '+++++++++++++++++$data++++++++++++++++++++++');
//                           }
//
//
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
//
//
//
//
//
//
//
//                 /// ========= ADD BUTTON (Hive e save) =========
//                 BlocBuilder<ItemQrCubit, ItemQrState>(
//                   builder: (context, state) {
//                     if (state is ItemQrDataLoaded) {
//                       itemQrData = state.userBatchQrData;
//
//                       return Align(
//                         alignment: Alignment.centerRight,
//                         child: ElevatedButton(
//                           onPressed: () async {
//                             if (itemQrData == null) return;
//
//                             // 🔢 original qty as double
//                             final double originalQty = _parseQty(itemQrData?.goodQty);
//
//                             // 🔢 edited qty as double
//                             final double? editedQty =
//                             double.tryParse(_goodQtyController.text.trim());
//
//                             if (editedQty == null) {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 const SnackBar(content: Text("Please enter a valid quantity")),
//                               );
//                               return;
//                             }
//
//                             if (editedQty > originalQty) {
//                               _goodQtyController.text = originalQty.toString();
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 SnackBar(
//                                   content: Text(
//                                     "Qty cannot be greater than scanned qty ($originalQty).",
//                                   ),
//                                 ),
//                               );
//                               return;
//                             }
//
//                             if (editedQty <= 0.0) {
//                               _goodQtyController.text = originalQty.toString();
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 const SnackBar(content: Text("Qty cannot be less or equal than 0.")),
//                               );
//                               return;
//                             }
//
//                             final currentLotNo = itemQrData?.lotno?.toString().trim();
//
//                             if (currentLotNo == null || currentLotNo.isEmpty) {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 const SnackBar(content: Text("Lot No not found.")),
//                               );
//                               return;
//                             }
//
//                             // ✅ inventoryItemId fallback:
//                             // 1) scan থেকে পাওয়া (_scanInventoryItemId)
//                             // 2) itemname এর প্রথম অংশ (hyphen এর আগে) থেকে parse
//                             final int? invId = _scanInventoryItemId ??
//                                 _fallbackInvIdFromItemName(itemQrData?.itemname);
//
//                             // ✅ locatorId: scan থেকে পাওয়া (যদি থাকে)
//                             final int? locId = _scanLocatorId;
//
//                             if (invId == null) {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 SnackBar(
//                                   content: Text(
//                                     "inventoryItemId not found. ItemName: ${itemQrData?.itemname ?? '-'}",
//                                   ),
//                                   backgroundColor: Colors.red,
//                                 ),
//                               );
//                               return;
//                             }
//
//                             if (locId == null) {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 const SnackBar(
//                                   content: Text("locatorId not found from QR scan."),
//                                   backgroundColor: Colors.red,
//                                 ),
//                               );
//                               return;
//                             }
//
//                             // Hive e Map store korbo
//                             final mapToStore = {
//                               'itemname': itemQrData?.itemname,
//                               'custname': itemQrData?.custname,
//                               'lotno': currentLotNo,
//                               'goodQty': editedQty, // 🔢 double/num
//                               'inventoryItemId': invId, // ✅
//                               'locatorId': locId,       // ✅
//                             };
//
//                             // ✅ Jodi same lotNo already thake, qty add korbo
//                             final items = _chalanBox.values.toList().cast<Map>();
//
//                             final existingIndex =
//                             items.indexWhere((m) => m['lotno'] == currentLotNo);
//
//                             if (existingIndex != -1) {
//                               // same lotNo already ache -> qty add
//                               final existingKey = _chalanBox.keyAt(existingIndex);
//                               final existingMap =
//                               Map<String, dynamic>.from(items[existingIndex]);
//
//                               final double existingQty = _parseQty(existingMap['goodQty']);
//                               final double updatedQty = existingQty + editedQty;
//
//                               existingMap['goodQty'] = updatedQty;
//
//                               // ✅ ensure inv/loc not lost
//                               existingMap['inventoryItemId'] ??= invId;
//                               existingMap['locatorId'] ??= locId;
//
//                               await _chalanBox.put(existingKey, existingMap);
//
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 SnackBar(
//                                   content: Text(
//                                     "Qty updated for lot $currentLotNo: $existingQty → $updatedQty",
//                                   ),
//                                 ),
//                               );
//                             } else {
//                               // notun entry add
//                               await _chalanBox.add(mapToStore);
//                             }
//
//                             // 🔁 dropdown lock/unlock er jonno rebuild
//                             if (mounted) setState(() {});
//
//                             // reset UI + state
//                             _goodQtyController.clear();
//                             _scanInventoryItemId = null;
//                             _scanLocatorId = null;
//
//                             context.read<ItemQrCubit>().resetItemData();
//                           },
//                           child: Text(
//                             "Add",
//                             style: textTheme.bodyMedium!.copyWith(
//                               color: appTheme.white,
//                             ),
//                           ),
//                         ),
//                       );
//                     }
//
//                     return Container();
//                   },
//                 ),
//
//
//
//
//
//
//
//
//
//
//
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
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/healper_functions.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/om_forms/om_c_9_screen/bloc/out_chalan_item_bloc.dart';
import '../../../../app_data/models/depot_model.dart';

// ✅ AppConfig import (তোমার path অনুযায়ী ঠিক করো)
// import 'package:pran_rfl_erp/core/config/app_config.dart';

import '../../../../app_data/models/user_qr_print_response.dart';
import '../../../../config/app_config.dart';

class OmC10Screen extends StatelessWidget {
  const OmC10Screen({super.key, required this.fromName});
  static const String routeName = "OM-C-9-SCREEN";
  static const String routePath = "/OM-C-9-SCREEN";
  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ItemQrCubit()),
        BlocProvider(create: (context) => OutChalanItemBloc(getService())),
      ],
      child: OmC9ScreenBody(fromName: fromName),
    );
  }
}

class OmC9ScreenBody extends StatefulWidget {
  const OmC9ScreenBody({super.key, required this.fromName});
  final String fromName;

  @override
  State<OmC9ScreenBody> createState() => _OmC8ScreenBodyState();
}

class _OmC8ScreenBodyState extends State<OmC9ScreenBody> {
  final TextEditingController _goodQtyController = TextEditingController();

  late UserInfoModel loggedUser;
  UserBatchQrData? itemQrData;

  String? _selectedFromData;
  String? _selectedToData;
  List<DepotModel> _depotList = [];
  DepotModel? _selectedFromDepot;
  DepotModel? _selectedToDepot;
  bool _isLoadingDepot = false;

  late Box _chalanBox; // Hive box
  bool _isBoxReady = false;

  /// 🔐 Helper: box ready & at least one item ache?
  bool get _hasChalanItems => _isBoxReady && _chalanBox.isNotEmpty;

  // =========================
  // ✅ DI AppConfig + baseUrl
  // =========================
  late final AppConfig _config;
  late final String _baseUrl;

  Uri _u(String path, {Map<String, dynamic>? query}) {
    // path should start with "/"
    final safePath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse("$_baseUrl$safePath");

    if (query == null) return uri;
    return uri.replace(
      queryParameters: query.map((k, v) => MapEntry(k, v.toString())),
    );
  }

  @override
  void initState() {
    super.initState();

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    debugPrint("++++++++++++++${loggedUser.userId}+++++++++++++++++++++++++");

    // ✅ get AppConfig from DI (Option B)
    try {
      _config = getService<AppConfig>();
    } catch (e) {
      // fallback (যদি DI miss হয়)
      debugPrint("⚠️ AppConfig not registered in DI. Fallback to RFL. Error: $e");
      _config = AppConfigImplRfl.instance;
    }

    // normalize (শেষে / থাকলে remove)
    _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');

    _fetchDepotList();
    _initChalanBox();
  }

  Future<void> _initChalanBox() async {
    _chalanBox = await Hive.openBox('out_chalan_items');
    if (mounted) {
      setState(() => _isBoxReady = true);
    }
  }

  String? _depotError;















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
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text("No"),
          ),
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

  // ✅ Example call (query param safe)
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

  double _parseQty(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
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

    const String shipmentNumber = "328102";

    if (fromDepotId <= 0 || toDepotId <= 0 || userId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid depot/user id. Please re-check.")),
      );
      return;
    }

    num _qtyToNum(double q) => (q == q.roundToDouble()) ? q.toInt() : q;

    final List<Map> items = _chalanBox.values.toList().cast<Map>();

    final List<Map<String, dynamic>> itemsJson = items.map((raw) {
      final m = Map<String, dynamic>.from(raw);

      final int? inventoryItemId = int.tryParse('${m['inventoryItemId']}');
      final int? locatorId = int.tryParse('${m['locatorId']}');
      final String lotNo = (m['lotno'] ?? '').toString().trim();

      final double goodQtyD = _parseQty(m['goodQty']);
      final num goodQty = _qtyToNum(goodQtyD);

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

    final Map<String, dynamic> body = {
      "fromDepotId": fromDepotId,
      "toDepotId": toDepotId,
      "userId": userId,
      "shipmentNumber": shipmentNumber,
      "items": itemsJson,
    };

    debugPrint("🚀 TRANSFER BODY: ${jsonEncode(body)}");

    try {
      final response = await http.post(
        // ✅ baseUrl used here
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
        return;
      }

      final msg = apiMessage ?? "HTTP ${response.statusCode} (status_code=${apiStatus ?? 'n/a'})";

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Transfer failed: $msg"),
          backgroundColor: Colors.red,
        ),
      );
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

  // ===============================
  // ✅ QR helper (unchanged)
  // ===============================
  int? _scanInventoryItemId;
  int? _scanLocatorId;

  int? _extractInventoryItemIdFromScan(String scan) {
    final lines = scan.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    if (lines.isEmpty) return null;

    final firstLine = lines.first;
    final firstPart = firstLine.split('-').first.trim();
    final digits = RegExp(r'^\d+').firstMatch(firstPart)?.group(0) ?? firstPart;

    return int.tryParse(digits);
  }

  int? _extractLocatorIdFromScan(String scan) {
    final m1 = RegExp(r'"locatorId"\s*:\s*(\d+)', caseSensitive: false).firstMatch(scan);
    if (m1 != null) return int.tryParse(m1.group(1)!);

    final m2 = RegExp(r'(locatorId|locator_id|locator|flocator)\s*[:=]\s*(\d+)', caseSensitive: false)
        .firstMatch(scan);
    if (m2 != null) return int.tryParse(m2.group(2)!);

    return null;
  }

  int? _fallbackInvIdFromItemName(String? itemName) {
    if (itemName == null) return null;
    final s = itemName.trim();
    if (s.isEmpty) return null;

    final firstPart = s.split('-').first.trim();
    final digits = RegExp(r'^\d+').firstMatch(firstPart)?.group(0) ?? firstPart;
    return int.tryParse(digits);
  }

  // ===============================
  // UI (mostly unchanged)
  // ===============================
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _handleWillPop,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: CommonAppBar(appBartitle: "om10${widget.fromName}"),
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
                    labelText: 'Select from Depot',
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
                    labelText: 'Select to Depot',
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

                          MobileScannerController? controller = MobileScannerController();
                          var data = await buildScanner(context, controller);

                          debugPrint("++++++++++++Transfer qr data $data++++++++++++++++++++++");

                          _scanInventoryItemId = _extractInventoryItemIdFromScan(data);
                          _scanLocatorId = _extractLocatorIdFromScan(data);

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
                    if (state is ItemQrInitial) {
                      itemQrData = null;
                    }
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
                                      Expanded(
                                        child: Text(itemQrData?.lotno ?? "", style: textTheme.bodyMedium),
                                      ),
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
                    return Container();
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
                    return Container();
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
                                          TextButton(
                                            onPressed: () => Navigator.of(ctx).pop(false),
                                            child: const Text("No"),
                                          ),
                                          TextButton(
                                            onPressed: () => Navigator.of(ctx).pop(true),
                                            child: const Text("Yes"),
                                          ),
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






