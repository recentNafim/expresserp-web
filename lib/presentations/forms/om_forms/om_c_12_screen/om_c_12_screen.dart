//
//
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
// import 'package:mobile_scanner/mobile_scanner.dart';
//
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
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
// import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
//
// class OmC12Screen extends StatelessWidget {
//   const OmC12Screen({super.key, required this.fromName});
//   static const String routeName = "OM-C-12-SCREEN";
//   static const String routePath = "/OM-C-12-SCREEN";
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (_) => ItemQrCubit()),
//         BlocProvider(create: (_) => OutChalanItemBloc(getService())),
//       ],
//       child: OmC12ScreenBody(fromName: fromName),
//     );
//   }
// }
//
// class OmC12ScreenBody extends StatefulWidget {
//   const OmC12ScreenBody({super.key, required this.fromName});
//   final String fromName;
//
//   @override
//   State<OmC12ScreenBody> createState() => _OmC12ScreenBodyState();
// }
//
// class _OmC12ScreenBodyState extends State<OmC12ScreenBody> {
//   final TextEditingController _goodQtyController = TextEditingController();
//
//   // QR scanner controller
//   final MobileScannerController controller = MobileScannerController();
//
//   late UserInfoModel loggedUser;
//   UserBatchQrData? itemQrData;
//
//   // DEPOT
//   List<DepotModel> _depotList = [];
//   DepotModel? _selectedFromDepot;
//   bool _isLoadingDepot = false;
//   String? _depotError;
//
//   // ✅ Static Transfer IDs (API নাই তাই static)
//   final List<String> _transferIds = [
//     "316021",
//     "316022",
//     "316023",
//     "316024",
//     "316025",
//     "316026",
//     "316027",
//   ];
//   String? _selectedTransferId;
//   final TextEditingController _transferSearchCtrl = TextEditingController();
//
//   // ✅ Hive বাদ — items memory তে রাখবো
//   final List<Map<String, dynamic>> _items = [];
//   bool get _hasItems => _items.isNotEmpty;
//
//   @override
//   void initState() {
//     super.initState();
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//     _fetchDepotList();
//   }
//
//   @override
//   void dispose() {
//     _goodQtyController.dispose();
//     _transferSearchCtrl.dispose();
//     controller.dispose();
//     super.dispose();
//   }
//
//   /// ✅ handles: normal JSON, {items:[...]} wrapper, HTML error page
//   dynamic _safeJsonDecode(String body) {
//     final trimmed = body.trim();
//     if (trimmed.isEmpty) throw const FormatException("Empty response");
//
//     final lower = trimmed.toLowerCase();
//     if (lower.startsWith('<!doctype') ||
//         lower.startsWith('<html') ||
//         lower.contains('<html')) {
//       throw const FormatException("Server returned HTML instead of JSON");
//     }
//
//     try {
//       return jsonDecode(trimmed);
//     } catch (_) {}
//
//     final startArr = trimmed.indexOf('[');
//     final endArr = trimmed.lastIndexOf(']');
//     if (startArr != -1 && endArr != -1 && endArr > startArr) {
//       final arrText = trimmed.substring(startArr, endArr + 1);
//       return jsonDecode(arrText);
//     }
//
//     throw FormatException(
//       "Invalid JSON: ${trimmed.substring(0, trimmed.length > 120 ? 120 : trimmed.length)}",
//     );
//   }




  // Future<void> _fetchDepotList() async {
  //   if (!mounted) return;
  //
  //   setState(() {
  //     _isLoadingDepot = true;
  //     _depotError = null;
  //   });
  //
  //   try {
  //     final res = await http.get(
  //       Uri.parse('https://ego.rflgroupbd.com:8077/ords/rpro/invtran/Depot_List'),
  //       headers: const {'Accept': 'application/json'},
  //     );
  //
  //     final body = utf8.decode(res.bodyBytes).trim();
  //
  //     if (res.statusCode != 200) {
  //       throw Exception("Depot API failed: HTTP ${res.statusCode}");
  //     }
  //
  //     final decoded = _safeJsonDecode(body);
  //
  //     List<dynamic> rawList = [];
  //     if (decoded is List) {
  //       rawList = decoded;
  //     } else if (decoded is Map<String, dynamic>) {
  //       final items = decoded['items'] ?? decoded['ITEMS'] ?? decoded['Items'];
  //       if (items is List) rawList = items;
  //     }
  //
  //     if (rawList.isEmpty) {
  //       throw const FormatException("Depot list not found in response");
  //     }
  //
  //     final depots = rawList
  //         .whereType<Map>()
  //         .map((e) => DepotModel.fromJson(Map<String, dynamic>.from(e)))
  //         .where((d) => d.organizationName.trim().isNotEmpty)
  //         .toList()
  //       ..sort((a, b) => a.organizationName.compareTo(b.organizationName));
  //
  //     if (!mounted) return;
  //     setState(() {
  //       _depotList = depots;
  //     });
  //   } catch (e) {
  //     if (!mounted) return;
  //     setState(() {
  //       _depotList = [];
  //       _depotError = e.toString();
  //     });
  //   } finally {
  //     if (!mounted) return;
  //     setState(() => _isLoadingDepot = false);
  //   }
  // }




//
//   /// 🔢 Helper: qty convert to double
//   double _parseQty(dynamic value) {
//     if (value == null) return 0.0;
//     if (value is num) return value.toDouble();
//     return double.tryParse(value.toString()) ?? 0.0;
//   }
//
//   void _openTransferPicker() {
//     final all = List<String>.from(_transferIds);
//     _transferSearchCtrl.clear();
//
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//       ),
//       builder: (ctx) {
//         List<String> filtered = all;
//
//         return StatefulBuilder(
//           builder: (ctx, setModalState) {
//             void doFilter(String q) {
//               final query = q.toLowerCase().trim();
//               setModalState(() {
//                 filtered =
//                     all.where((x) => x.toLowerCase().contains(query)).toList();
//               });
//             }
//
//             return Padding(
//               padding: EdgeInsets.only(
//                 bottom: MediaQuery.of(ctx).viewInsets.bottom,
//                 left: 16,
//                 right: 16,
//                 top: 12,
//               ),
//               child: SizedBox(
//                 height: MediaQuery.of(ctx).size.height * 0.60,
//                 child: Column(
//                   children: [
//                     Container(
//                       height: 4,
//                       width: 48,
//                       margin: const EdgeInsets.only(bottom: 10),
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(8),
//                         color: Colors.grey.shade400,
//                       ),
//                     ),
//                     TextField(
//                       controller: _transferSearchCtrl,
//                       onChanged: doFilter,
//                       decoration: const InputDecoration(
//                         prefixIcon: Icon(Icons.search),
//                         hintText: 'Search transfer id...',
//                         border: OutlineInputBorder(),
//                         isDense: true,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     Expanded(
//                       child: filtered.isEmpty
//                           ? const Center(child: Text("No transfer id found"))
//                           : ListView.separated(
//                         itemCount: filtered.length,
//                         separatorBuilder: (_, __) =>
//                         const Divider(height: 1),
//                         itemBuilder: (ctx, i) {
//                           final id = filtered[i];
//                           return ListTile(
//                             title: Text(id),
//                             trailing: _selectedTransferId == id
//                                 ? const Icon(Icons.check_circle,
//                                 color: Colors.green)
//                                 : null,
//                             onTap: () {
//                               setState(() => _selectedTransferId = id);
//                               Navigator.pop(ctx);
//                             },
//                           );
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//
//   Future<void> _submitTransfer() async {
//     if (_selectedFromDepot == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please select Receiver Organization.")),
//       );
//       return;
//     }
//
//     final String shipmentNumber = (_selectedTransferId ?? "").trim();
//     if (shipmentNumber.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please select a Transfer ID first.")),
//       );
//       return;
//     }
//
//     if (_items.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("No items to submit")),
//       );
//       return;
//     }
//
//     final int fromDepotId =
//         int.tryParse('${_selectedFromDepot!.organizationId}') ?? 0;
//
//     final int userId = int.tryParse('${loggedUser.userId}') ?? 0;
//
//     // items array
//     final List<Map<String, dynamic>> itemsJson = _items.map((data) {
//       final String? lotNo = data['lotno']?.toString();
//       final String? itemName = data['itemname']?.toString();
//       final double goodQty = _parseQty(data['goodQty']);
//
//       final int? inventoryItemId = int.tryParse('${data['inventoryItemId']}');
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
//         Uri.parse('https://ego.rflgroupbd.com:8077/ords/rpro/invtran/Depot_Prod_Transfer'),
//         headers: const {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: jsonEncode(body),
//       );
//
//       debugPrint("RAW RESPONSE: ${response.body}");
//
//       Map<String, dynamic> resJson = {};
//       try {
//         final decoded = jsonDecode(response.body);
//         if (decoded is Map<String, dynamic>) resJson = decoded;
//       } catch (_) {}
//
//       final int? apiStatus =
//       resJson['status_code'] is int ? resJson['status_code'] as int : null;
//
//       final String? apiMessage = resJson['error_message']?.toString() ??
//           resJson['message']?.toString();
//
//       if (response.statusCode == 200 && apiStatus == 200) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text("Transfer submitted successfully"),
//             backgroundColor: Colors.green,
//           ),
//         );
//
//         setState(() {
//           _items.clear();
//           itemQrData = null;
//         });
//
//         context.read<ItemQrCubit>().resetItemData();
//         _goodQtyController.clear();
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text("Transfer failed: ${apiMessage ?? 'Unknown error'}"),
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
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async => true,
//       child: Scaffold(
//         resizeToAvoidBottomInset: false,
//         appBar: CommonAppBar(appBartitle: "om11${widget.fromName}"),
//         body: BlocListener<ItemQrCubit, ItemQrState>(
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
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 15),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 const SizedBox(height: 10),
//
//                 /// RECEIVER ORGANIZATION
//                 DropdownButtonFormField<DepotModel>(
//                   value: _selectedFromDepot,
//                   decoration: const InputDecoration(
//                     labelText: 'Select Receiver Organization',
//                     border: OutlineInputBorder(),
//                     isDense: true,
//                   ),
//                   isExpanded: true,
//                   items: _depotList.map((d) {
//                     return DropdownMenuItem<DepotModel>(
//                       value: d,
//                       child: Text(
//                         d.organizationName,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     );
//                   }).toList(),
//                   onChanged: _depotList.isEmpty || _hasItems
//                       ? null
//                       : (value) {
//                     setState(() {
//                       _selectedFromDepot = value;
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
//                 if (_depotError != null)
//                   Padding(
//                     padding: const EdgeInsets.only(top: 6.0),
//                     child: Text(
//                       _depotError!,
//                       style: const TextStyle(fontSize: 12, color: Colors.red),
//                     ),
//                   ),
//
//                 const SizedBox(height: 10),
//
//                 /// ✅ TRANSFER ID (Static + Search)
//                 GestureDetector(
//                   onTap: _hasItems ? null : _openTransferPicker,
//                   child: AbsorbPointer(
//                     child: InputDecorator(
//                       decoration: const InputDecoration(
//                         labelText: 'Select Transfer ID',
//                         border: OutlineInputBorder(),
//                         isDense: true,
//                         suffixIcon: Icon(Icons.arrow_drop_down),
//                       ),
//                       child: Text(
//                         _selectedTransferId ?? "Tap to search & select",
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ),
//                   ),
//                 ),
//
//                 const SizedBox(height: 10),
//
//                 /// QR BUTTON
//                 Row(
//                   children: [
//                     Expanded(
//                       child: ReadQrWidget(
//                         qrType: "Item QR",
//                         onPressed: () async {
//                           if (_selectedFromDepot == null) {
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               const SnackBar(
//                                 content: Text(
//                                   "Please select Receiver Organization first.",
//                                 ),
//                               ),
//                             );
//                             return;
//                           }
//                           if ((_selectedTransferId ?? "").trim().isEmpty) {
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               const SnackBar(
//                                 content: Text(
//                                   "Please select Transfer ID first.",
//                                 ),
//                               ),
//                             );
//                             return;
//                           }
//
//                           final data = await buildScanner(context, controller);
//                           if (!context.mounted) return;
//
//                           context
//                               .read<ItemQrCubit>()
//                               .setItemData(itemQrData: data);
//
//                           debugPrint("✅ QR DATA: $data");
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//
//                 const SizedBox(height: 10),
//
//                 /// QR DATA + QTY EDIT
//                 BlocConsumer<ItemQrCubit, ItemQrState>(
//                   listener: (context, state) {},
//                   builder: (context, state) {
//                     if (state is ItemQrInitial) {
//                       itemQrData = null;
//                       return const SizedBox.shrink();
//                     }
//
//                     if (state is ItemQrDataLoaded) {
//                       itemQrData = state.userBatchQrData;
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
//                             Text(itemQrData?.itemname ?? "",
//                                 style: textTheme.bodyMedium),
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text(itemQrData?.custname ?? "",
//                                     style: textTheme.bodyMedium),
//                               ],
//                             ),
//                             Row(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Flexible(
//                                   flex: 2,
//                                   child: Row(
//                                     crossAxisAlignment:
//                                     CrossAxisAlignment.start,
//                                     children: [
//                                       Text("Lot: ", style: textTheme.bodyMedium),
//                                       const SizedBox(width: 5),
//                                       Expanded(
//                                         child: Text(itemQrData?.lotno ?? "",
//                                             style: textTheme.bodyMedium),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 Flexible(
//                                   child: Row(
//                                     crossAxisAlignment:
//                                     CrossAxisAlignment.start,
//                                     children: [
//                                       Text("Qty: ", style: textTheme.bodyMedium),
//                                       const SizedBox(width: 5),
//                                       Expanded(
//                                         child: TextField(
//                                           controller: _goodQtyController,
//                                           keyboardType: TextInputType.number,
//                                           textAlign: TextAlign.right,
//                                           style: textTheme.bodyMedium,
//                                           decoration: const InputDecoration(
//                                             isDense: true,
//                                             border: InputBorder.none,
//                                             enabledBorder: InputBorder.none,
//                                             focusedBorder: InputBorder.none,
//                                             disabledBorder: InputBorder.none,
//                                             contentPadding: EdgeInsets.zero,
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
//
//                     return const SizedBox.shrink();
//                   },
//                 ),
//
//                 const SizedBox(height: 12),
//
//                 /// ADD BUTTON (Memory list)
//                 BlocBuilder<ItemQrCubit, ItemQrState>(
//                   builder: (context, state) {
//                     if (state is! ItemQrDataLoaded) return const SizedBox.shrink();
//
//                     itemQrData = state.userBatchQrData;
//
//                     return Align(
//                       alignment: Alignment.centerRight,
//                       child: ElevatedButton(
//                         onPressed: () {
//                           if (itemQrData == null) return;
//
//                           final double originalQty =
//                           _parseQty(itemQrData?.goodQty);
//
//                           final double? editedQty =
//                           double.tryParse(_goodQtyController.text.trim());
//
//                           if (editedQty == null) {
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               const SnackBar(
//                                 content: Text("Please enter a valid quantity"),
//                               ),
//                             );
//                             return;
//                           }
//
//                           if (editedQty > originalQty) {
//                             _goodQtyController.text = originalQty.toString();
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               SnackBar(
//                                 content: Text(
//                                   "Qty cannot be greater than scanned qty ($originalQty).",
//                                 ),
//                               ),
//                             );
//                             return;
//                           }
//
//                           if (editedQty <= 0.0) {
//                             _goodQtyController.text = originalQty.toString();
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               const SnackBar(
//                                 content: Text("Qty cannot be less or equal than 0."),
//                               ),
//                             );
//                             return;
//                           }
//
//                           final currentLotNo = itemQrData?.lotno;
//
//                           // ✅ dynamic দিয়ে inventoryItemId/locatorId safe access
//                           final dynamic dyn = itemQrData as dynamic;
//                           final invId = dyn.inventoryItemId;
//                           final locId = dyn.locatorId;
//
//                           final mapToStore = <String, dynamic>{
//                             'itemname': itemQrData?.itemname,
//                             'custname': itemQrData?.custname,
//                             'lotno': currentLotNo,
//                             'goodQty': editedQty,
//                             'inventoryItemId': invId,
//                             'locatorId': locId,
//                           };
//
//                           if (currentLotNo != null && currentLotNo.isNotEmpty) {
//                             final existingIndex = _items.indexWhere(
//                                   (m) => m['lotno'] == currentLotNo,
//                             );
//
//                             if (existingIndex != -1) {
//                               final existingQty =
//                               _parseQty(_items[existingIndex]['goodQty']);
//                               final updatedQty = existingQty + editedQty;
//
//                               setState(() {
//                                 _items[existingIndex]['goodQty'] = updatedQty;
//                               });
//
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 SnackBar(
//                                   content: Text(
//                                     "Qty updated for lot $currentLotNo: $existingQty → $updatedQty",
//                                   ),
//                                 ),
//                               );
//                             } else {
//                               setState(() => _items.add(mapToStore));
//                             }
//                           } else {
//                             setState(() => _items.add(mapToStore));
//                           }
//
//                           _goodQtyController.clear();
//                           context.read<ItemQrCubit>().resetItemData();
//                         },
//                         child: Text(
//                           "Add",
//                           style: textTheme.bodyMedium!.copyWith(
//                             color: appTheme.white,
//                           ),
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//
//                 const SizedBox(height: 10),
//
//                 /// LIST + SUBMIT
//                 Expanded(
//                   child: _items.isEmpty
//                       ? const Center(child: Text("No items added"))
//                       : Column(
//                     children: [
//                       Expanded(
//                         child: ListView.separated(
//                           padding: const EdgeInsets.all(12),
//                           itemCount: _items.length,
//                           separatorBuilder: (_, __) =>
//                           const SizedBox(height: 12),
//                           itemBuilder: (context, index) {
//                             final data = _items[index];
//                             final itemName =
//                                 (data['itemname'] as String?) ?? "-";
//                             final lotNo = data['lotno'] as String?;
//                             final goodQty = data['goodQty']?.toString();
//
//                             return Dismissible(
//                               key: ValueKey("$index-${lotNo ?? ''}"),
//                               direction: DismissDirection.startToEnd,
//                               background: Container(
//                                 alignment: Alignment.centerLeft,
//                                 padding: const EdgeInsets.symmetric(
//                                     horizontal: 20),
//                                 color: Colors.red,
//                                 child: const Icon(Icons.delete,
//                                     color: Colors.white),
//                               ),
//                               confirmDismiss: (_) async {
//                                 final result = await showDialog<bool>(
//                                   context: context,
//                                   builder: (ctx) => AlertDialog(
//                                     title: const Text("Delete item"),
//                                     content: const Text(
//                                         "Do you want to delete this item?"),
//                                     actions: [
//                                       TextButton(
//                                         onPressed: () =>
//                                             Navigator.of(ctx).pop(false),
//                                         child: const Text("No"),
//                                       ),
//                                       TextButton(
//                                         onPressed: () =>
//                                             Navigator.of(ctx).pop(true),
//                                         child: const Text("Yes"),
//                                       ),
//                                     ],
//                                   ),
//                                 );
//
//                                 if (result == true) {
//                                   setState(() => _items.removeAt(index));
//                                   ScaffoldMessenger.of(context)
//                                       .showSnackBar(
//                                     const SnackBar(
//                                       content: Text("Item removed"),
//                                     ),
//                                   );
//                                 }
//                                 return result ?? false;
//                               },
//                               child: Container(
//                                 padding: const EdgeInsets.all(16.0),
//                                 decoration: BoxDecoration(
//                                   color: Colors.white,
//                                   borderRadius: BorderRadius.circular(12),
//                                   boxShadow: [
//                                     BoxShadow(
//                                       color: Colors.black.withOpacity(0.06),
//                                       blurRadius: 10,
//                                       offset: const Offset(0, 4),
//                                     ),
//                                   ],
//                                 ),
//                                 child: Column(
//                                   crossAxisAlignment:
//                                   CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       itemName,
//                                       style: const TextStyle(
//                                         fontSize: 16,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                     const SizedBox(height: 10),
//                                     Row(
//                                       children: [
//                                         Expanded(
//                                           child: _buildInfoTile(
//                                             "Lot No",
//                                             lotNo,
//                                           ),
//                                         ),
//                                         Expanded(
//                                           child: _buildInfoTile(
//                                             "Good Qty",
//                                             goodQty,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             );
//                           },
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       SizedBox(
//                         width: double.infinity,
//                         child: ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.green,
//                           ),
//                           onPressed: _submitTransfer,
//                           child: const Text(
//                             'Transect',
//                             style: TextStyle(color: Colors.white),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 const SizedBox(height: 18),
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
//         Text(
//           label,
//           style: const TextStyle(fontSize: 12, color: Colors.grey),
//         ),
//         const SizedBox(height: 2),
//         Text(
//           value ?? "-",
//           style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
//         ),
//       ],
//     );
//   }
// }













import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../../app_data/models/depot_model.dart';

class OmC12Screen extends StatelessWidget {
  const OmC12Screen({super.key, required this.fromName});

  static const String routeName = "OM-C-12-SCREEN";
  static const String routePath = "/OM-C-12-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return const OmC12TripFormBody();
  }
}

class OmC12TripFormBody extends StatefulWidget {
  const OmC12TripFormBody({super.key});

  @override
  State<OmC12TripFormBody> createState() => _OmC12TripFormBodyState();
}

class _OmC12TripFormBodyState extends State<OmC12TripFormBody> {



  // ORG (Depot List from API)
  List<DepotModel> _depotList = [];
  DepotModel? _selectedOrg;
  bool _isLoadingDepot = false;
  String? _depotError;

  final TextEditingController _orgSearchCtrl = TextEditingController();
  bool _thirdEyeEnabled = true;




  @override
  void initState() {
    super.initState();
    _fetchDepotList();
  }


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




  Future<DepotModel?> _openOrgPicker() async {
    if (_isLoadingDepot) return null;

    final all = List<DepotModel>.from(_depotList);
    _orgSearchCtrl.clear();

    return showModalBottomSheet<DepotModel>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        List<DepotModel> filtered = all;

        return StatefulBuilder(
          builder: (ctx, setModalState) {
            void doFilter(String q) {
              final query = q.toLowerCase().trim();
              setModalState(() {
                filtered = all.where((d) {
                  final name = d.organizationName.toLowerCase();
                  final code = d.organizationCode.toLowerCase();
                  final id = "${d.organizationId}".toLowerCase();
                  return name.contains(query) || id.contains(query)||code.contains(query);
                }).toList();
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
                height: MediaQuery.of(ctx).size.height * 0.65,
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
                      controller: _orgSearchCtrl,
                      onChanged: doFilter,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search org name / org id...',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 10),

                    Expanded(
                      child: filtered.isEmpty
                          ? const Center(child: Text("No organization found"))
                          : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) =>
                        const Divider(height: 1),
                        itemBuilder: (ctx, i) {
                          final d = filtered[i];
                          final title =
                              "${d.organizationCode} ${d.organizationName} (${d.organizationId})";
                          return ListTile(
                            title: Text(title),
                            trailing: (_selectedOrg?.organizationId ==
                                d.organizationId)
                                ? const Icon(Icons.check_circle,
                                color: Colors.green)
                                : null,
                            onTap: () => Navigator.pop(ctx, d),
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










  final _formKey = GlobalKey<FormState>();

  // Left side (like image)
  final _orgCodeCtrl = TextEditingController();
  final _thirdEyeReqNoCtrl = TextEditingController();
  final _vehicleIdCtrl = TextEditingController();
  final _vehicleNameCtrl = TextEditingController();

  final _lKplCtrl = TextEditingController();
  final _eKplCtrl = TextEditingController();
  final _mKplCtrl = TextEditingController();

  final _dManIdCtrl = TextEditingController();
  final _dManNameCtrl = TextEditingController();
  final _driverIdCtrl = TextEditingController();
  final _hiredDrvNameCtrl = TextEditingController();
  final _shippingAidCtrl = TextEditingController();

  // Right side (like image)
  final _gpTripNoCtrl = TextEditingController();
  final _gpTripTypeCtrl = TextEditingController();
  final _mobNoCtrl = TextEditingController();
  DateTime? _tripDate;

  final _tripDescCtrl = TextEditingController();
  final _kplExtraCtrl = TextEditingController(text: "0");
  bool _isPaid = false;

  final _tripFairCtrl = TextEditingController();
  final _advanceCtrl = TextEditingController();

  final _tripVlstCtrl = TextEditingController();
  DateTime? _tripVlstDate;

  final _tripVltCtrl = TextEditingController();
  DateTime? _tripVltDate;

  @override
  void dispose() {
    _orgCodeCtrl.dispose();
    _thirdEyeReqNoCtrl.dispose();
    _vehicleIdCtrl.dispose();
    _vehicleNameCtrl.dispose();

    _lKplCtrl.dispose();
    _eKplCtrl.dispose();
    _mKplCtrl.dispose();

    _dManIdCtrl.dispose();
    _dManNameCtrl.dispose();
    _driverIdCtrl.dispose();
    _hiredDrvNameCtrl.dispose();
    _shippingAidCtrl.dispose();

    _gpTripNoCtrl.dispose();
    _gpTripTypeCtrl.dispose();
    _mobNoCtrl.dispose();
    _tripDescCtrl.dispose();
    _kplExtraCtrl.dispose();
    _tripFairCtrl.dispose();
    _advanceCtrl.dispose();
    _tripVlstCtrl.dispose();
    _tripVltCtrl.dispose();

    super.dispose();
  }

  // ---------- helpers ----------
  Future<void> _pickDate({
    required DateTime? current,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final now = DateTime.now();
    final initial = current ?? now;

    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDate: initial,
    );
    if (picked != null) onPicked(picked);
  }

  String _fmtDate(DateTime? d) {
    if (d == null) return "";
    const months = [
      "JAN","FEB","MAR","APR","MAY","JUN",
      "JUL","AUG","SEP","OCT","NOV","DEC"
    ];
    final dd = d.day.toString().padLeft(2, '0');
    final mm = months[d.month - 1];
    final yyyy = d.year.toString();
    return "$dd-$mm-$yyyy";
  }

  InputDecoration _dec(String label, {Widget? suffixIcon, String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      isDense: true,
      border: const OutlineInputBorder(),
      suffixIcon: suffixIcon,
    );
  }

  TextFormField _textField({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
    Widget? suffixIcon,
    bool enabled = true,
    String? hint,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      enabled: enabled,
      validator: validator,
      decoration: _dec(label, suffixIcon: suffixIcon, hint: hint),
    );
  }

  Widget _dateField({
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      readOnly: true,
      controller: TextEditingController(text: _fmtDate(value)),
      onTap: onTap,
      validator: (_) => validator?.call(value == null ? "" : _fmtDate(value)),
      decoration: _dec(
        label,
        suffixIcon: const Icon(Icons.calendar_month),
        hint: "Select date",
      ),
    );
  }

  Widget _cardSection({
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 0.8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                )),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  void _resetForm() {
    _formKey.currentState?.reset();

    _orgCodeCtrl.clear();
    _thirdEyeReqNoCtrl.clear();
    _vehicleIdCtrl.clear();
    _vehicleNameCtrl.clear();

    _lKplCtrl.clear();
    _eKplCtrl.clear();
    _mKplCtrl.clear();

    _dManIdCtrl.clear();
    _dManNameCtrl.clear();
    _driverIdCtrl.clear();
    _hiredDrvNameCtrl.clear();
    _shippingAidCtrl.clear();

    _gpTripNoCtrl.clear();
    _gpTripTypeCtrl.clear();
    _mobNoCtrl.clear();
    _tripDescCtrl.clear();
    _kplExtraCtrl.text = "0";
    _tripFairCtrl.clear();
    _advanceCtrl.clear();
    _tripVlstCtrl.clear();
    _tripVltCtrl.clear();

    setState(() {
      _tripDate = null;
      _tripVlstDate = null;
      _tripVltDate = null;
      _isPaid = false;
    });
  }

  Map<String, dynamic> _buildPayload() {
    return {
      "orgCode": _orgCodeCtrl.text.trim(),
      "thirdEyeReqNo": _thirdEyeReqNoCtrl.text.trim(),
      "vehicleId": _vehicleIdCtrl.text.trim(),
      "vehicleName": _vehicleNameCtrl.text.trim(),
      "lKpl": _lKplCtrl.text.trim(),
      "eKpl": _eKplCtrl.text.trim(),
      "mKpl": _mKplCtrl.text.trim(),
      "dManId": _dManIdCtrl.text.trim(),
      "dManName": _dManNameCtrl.text.trim(),
      "driverId": _driverIdCtrl.text.trim(),
      "hiredDriverName": _hiredDrvNameCtrl.text.trim(),
      "shippingAid": _shippingAidCtrl.text.trim(),
      "gpTripNo": _gpTripNoCtrl.text.trim(),
      "gpTripType": _gpTripTypeCtrl.text.trim(),
      "mobNo": _mobNoCtrl.text.trim(),
      "tripDate": _fmtDate(_tripDate),
      "tripDesc": _tripDescCtrl.text.trim(),
      "kplExtra": _kplExtraCtrl.text.trim(),
      "paid": _isPaid ? "Y" : "N",
      "tripFair": _tripFairCtrl.text.trim(),
      "advance": _advanceCtrl.text.trim(),
      "tripVlst": _tripVlstCtrl.text.trim(),
      "tripVlstDate": _fmtDate(_tripVlstDate),
      "tripVlt": _tripVltCtrl.text.trim(),
      "tripVltDate": _fmtDate(_tripVltDate),
    };
  }

  void _submit() {
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return;

    final payload = _buildPayload();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Form Data"),
        content: SingleChildScrollView(
          child: Text(payload.toString()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Challan Trip with Req"),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) {
            final isWide = c.maxWidth >= 900;

            final left = _cardSection(
              title: "Create GP/Trip",
              children: [



                // _textField(
                //   controller: _orgCodeCtrl,
                //   label: "Org Code",
                //   validator: (v) =>
                //   (v == null || v.trim().isEmpty) ? "Required" : null,
                //   suffixIcon: IconButton(
                //     icon: const Icon(Icons.search),
                //     onPressed: () {
                //       // TODO: Org code lookup
                //       ScaffoldMessenger.of(context).showSnackBar(
                //         const SnackBar(content: Text("Org Code search clicked")),
                //       );
                //     },
                //   ),
                // ),


                FormField<DepotModel>(
                  validator: (v) => v == null ? "Required" : null,
                  builder: (state) {
                    final displayText = _selectedOrg == null
                        ? "Tap to select organization"
                        : "${_selectedOrg!.organizationCode} ${_selectedOrg!.organizationName} (${_selectedOrg!.organizationId})";

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: (_depotList.isEmpty && _depotError != null)
                              ? null
                              : () async {
                            final picked = await _openOrgPicker();
                            if (picked != null) {
                              setState(() {
                                _selectedOrg = picked;
                                // ✅ if you still want to keep org code in controller:
                                _orgCodeCtrl.text = "${picked.organizationId}";
                              });
                              state.didChange(picked);
                            }
                          },
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: "Org Code",
                              isDense: true,
                              border: const OutlineInputBorder(),
                              errorText: state.errorText,
                              suffixIcon: _isLoadingDepot
                                  ? const Padding(
                                padding: EdgeInsets.all(12.0),
                                child: SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              )
                                  : const Icon(Icons.arrow_drop_down),
                            ),
                            child: Text(
                              displayText,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),

                        if (_depotError != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            _depotError!,
                            style: const TextStyle(fontSize: 12, color: Colors.red),
                          ),
                          const SizedBox(height: 6),
                          TextButton.icon(
                            onPressed: _fetchDepotList,
                            icon: const Icon(Icons.refresh),
                            label: const Text("Retry"),
                          ),
                        ],
                      ],
                    );
                  },
                ),




                const SizedBox(height: 12),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _textField(
                        controller: _thirdEyeReqNoCtrl,
                        label: "3rd EyE Req No",
                        enabled: _thirdEyeEnabled,
                      ),
                    ),
                    const SizedBox(width: 10),

                    const SizedBox(height: 6),
                    Switch(
                      value: _thirdEyeEnabled,
                      thumbColor: const WidgetStatePropertyAll<Color>(Colors.black),
                      onChanged: (bool value) {
                        setState(() {
                          _thirdEyeEnabled = value;

                          // optional: off করলে field clear
                          if (!_thirdEyeEnabled) {
                            _thirdEyeReqNoCtrl.clear();
                          }
                        });
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                _textField(
                  controller: _vehicleIdCtrl,
                  label: "Vehicle ID",
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: () {
                      // TODO: Vehicle lookup
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Vehicle search clicked")),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),

                _textField(
                  controller: _vehicleNameCtrl,
                  label: "Vehicle Name",
                ),
                const SizedBox(height: 12),

                // KPL row
                Row(
                  children: [
                    Expanded(
                      child: _textField(
                        controller: _lKplCtrl,
                        label: "L KPL",
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _textField(
                        controller: _eKplCtrl,
                        label: "E KPL",
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _textField(
                        controller: _mKplCtrl,
                        label: "M KPL",
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                _textField(
                  controller: _dManIdCtrl,
                  label: "D Man ID",
                ),
                const SizedBox(height: 12),

                _textField(
                  controller: _dManNameCtrl,
                  label: "DMAN Name",
                ),
                const SizedBox(height: 12),

                _textField(
                  controller: _driverIdCtrl,
                  label: "Driver ID",
                ),
                const SizedBox(height: 12),

                _textField(
                  controller: _hiredDrvNameCtrl,
                  label: "Hired Drv Name",
                ),
                const SizedBox(height: 12),

                _textField(
                  controller: _shippingAidCtrl,
                  label: "Shipping A.ID",
                ),
              ],
            );

            final right = _cardSection(
              title: "Trip Details",
              children: [
                _textField(
                  controller: _gpTripNoCtrl,
                  label: "GP/Trip NO",
                  validator: (v) =>
                  (v == null || v.trim().isEmpty) ? "Required" : null,
                ),
                const SizedBox(height: 12),

                _textField(
                  controller: _gpTripTypeCtrl,
                  label: "GP/TRIP TYPE",
                  hint: "e.g. Local/Export/...",
                ),
                const SizedBox(height: 12),

                _textField(
                  controller: _mobNoCtrl,
                  label: "Mob No",
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),

                _dateField(
                  label: "Trip Date",
                  value: _tripDate,
                  validator: (v) => (v == null || v.isEmpty) ? "Required" : null,
                  onTap: () => _pickDate(
                    current: _tripDate,
                    onPicked: (d) => setState(() => _tripDate = d),
                  ),
                ),
                const SizedBox(height: 12),

                _textField(
                  controller: _tripDescCtrl,
                  label: "Trip Desc",
                  maxLines: 3,
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _textField(
                        controller: _kplExtraCtrl,
                        label: "KPL Extra",
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CheckboxListTile(
                        value: _isPaid,
                        onChanged: (v) => setState(() => _isPaid = v ?? false),
                        title: const Text("PAID (Y/N)"),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                Row(
                  children: [
                    Expanded(
                      child: _textField(
                        controller: _tripFairCtrl,
                        label: "Trip Fair",
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _textField(
                        controller: _advanceCtrl,
                        label: "Advance",
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Trip Vlst + Date
                Row(
                  children: [
                    Expanded(
                      child: _textField(
                        controller: _tripVlstCtrl,
                        label: "Trip Vlst",
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _dateField(
                        label: "Date",
                        value: _tripVlstDate,
                        onTap: () => _pickDate(
                          current: _tripVlstDate,
                          onPicked: (d) => setState(() => _tripVlstDate = d),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Trip Vlt + Date
                Row(
                  children: [
                    Expanded(
                      child: _textField(
                        controller: _tripVltCtrl,
                        label: "Trip Vlt",
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _dateField(
                        label: "Date",
                        value: _tripVltDate,
                        onTap: () => _pickDate(
                          current: _tripVltDate,
                          onPicked: (d) => setState(() => _tripVltDate = d),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );

            return Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: left),
                          const SizedBox(width: 12),
                          Expanded(child: right),
                        ],
                      )
                    else ...[
                      left,
                      const SizedBox(height: 12),
                      right,
                    ],
                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _resetForm,
                            icon: const Icon(Icons.refresh),
                            label: const Text("Reset"),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _submit,
                            icon: const Icon(Icons.check),
                            label: const Text("Submit"),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
