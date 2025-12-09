
// import 'dart:convert';
//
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
//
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
//   late Box _chalanBox;          // Hive box
//   bool _isBoxReady = false;     // box open hoyeche naki
//
//   /// 🔐 Helper: box ready & at least one item ache?
//   bool get _hasChalanItems => _isBoxReady && _chalanBox.isNotEmpty;
//
//
//
//   @override
//   void initState() {
//     super.initState();
//
//
//
//
//
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//     print("++++++++++++++${loggedUser.userId}+++++++++++++++++++++++++");
//     _fetchDepotList();
//     _initChalanBox();           // Option B: ekhanei openBox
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
//   Future<void> _fetchDepotList() async {
//     try {
//       setState(() {
//         _isLoadingDepot = true;
//       });
//
//       final res = await http.get(
//         Uri.parse(
//             'https://ego.rflgroupbd.com:8077/ords/rpro/invtran/Depot_List'),
//       );
//
//       print("RAW DEPOT RESPONSE: ${res.body}");
//
//       if (res.statusCode == 200) {
//         final body = res.body;
//
//         final start = body.indexOf('[');
//         final end = body.lastIndexOf(']');
//
//         if (start == -1 || end == -1 || end <= start) {
//           debugPrint('Depot list error: Could not find JSON array in response');
//           return;
//         }
//
//         final listJson = body.substring(start, end + 1);
//
//         final List<dynamic> data = jsonDecode(listJson);
//
//         final depots = data
//             .map((e) => DepotModel.fromJson(e as Map<String, dynamic>))
//             .where((d) => d.organizationName.trim().isNotEmpty)
//             .toList();
//
//         print("Depot loaded: ${depots.length}");
//
//         if (!mounted) return;
//
//         setState(() {
//           _depotList = depots;
//         });
//       } else {
//         debugPrint('Depot list load failed: ${res.statusCode}');
//       }
//     } catch (e) {
//       debugPrint('Depot list error: $e');
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoadingDepot = false;
//         });
//       }
//     }
//   }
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
//   Future<void> sendTransec() async {
//
//     var request = http.MultipartRequest('POST', Uri.parse('https://ego.rflgroupbd.com:8077/ords/rpro/invtran/Depot_Prod_Transfer?P_T_ORGANIZATION_ID=7162&P_F_ORGANIZATION_ID=7172&P_INVENTORY_ITEM_ID=5058048&p_itemlotno=PB025070269369&P_FLOCATOR_ID=21914&P_QTY=1&p_userid=506618&P_SHIPMENT_NUMBER=316021'));
//
//
//     http.StreamedResponse response = await request.send();
//
//     if (response.statusCode == 200) {
//       print(await response.stream.bytesToString());
//     }
//     else {
//       print(response.reasonPhrase);
//     }
//
//
//   }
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
//         appBar: CommonAppBar(appBartitle: "New_Out_Challan"),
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
//
//
//
//
//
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
//                                           style: textTheme.bodyMedium),
//                                       const SizedBox(width: 5),
//                                       Expanded(
//                                         child: Text(
//                                           itemQrData?.lotno ?? "",
//                                           style: textTheme.bodyMedium,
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
//                                           style: textTheme.bodyMedium),
//                                       const SizedBox(width: 5),
//                                       Expanded(
//                                         child: TextField(
//                                           controller:
//                                           _goodQtyController,
//                                           keyboardType:
//                                           TextInputType.number,
//                                           textAlign: TextAlign.right,
//                                           style: textTheme.bodyMedium,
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
//                               final originalQty = itemQrData!.goodQty ?? 0;
//                               final editedQty =
//                               int.tryParse(_goodQtyController.text.trim());
//
//                               if (editedQty == null) {
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   const SnackBar(
//                                     content: Text("Please enter a valid quantity"),
//                                   ),
//                                 );
//                                 return;
//                               }
//
//                               if (editedQty > originalQty) {
//                                 _goodQtyController.text = originalQty.toString();
//
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   SnackBar(
//                                     content: Text(
//                                       "Qty cannot be greater than scanned qty ($originalQty).",
//                                     ),
//                                   ),
//                                 );
//                                 return;
//                               }
//
//                               if (editedQty <= 0) {
//                                 _goodQtyController.text = originalQty.toString();
//
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   const SnackBar(
//                                     content: Text(
//                                       "Qty cannot be less or equal than 0.",
//                                     ),
//                                   ),
//                                 );
//                                 return;
//                               }
//
//                               final currentLotNo = itemQrData?.lotno;
//
//                               // Hive e Map store korbo
//                               final mapToStore = {
//                                 'itemname': itemQrData?.itemname,
//                                 'custname': itemQrData?.custname,
//                                 'lotno': currentLotNo,
//                                 'goodQty': editedQty,
//                               };
//
//                               // ✅ Jodi same lotNo already thake, qty add korbo
//                               if (currentLotNo != null && currentLotNo.isNotEmpty) {
//                                 final items = _chalanBox.values.toList().cast<Map>();
//
//                                 // ekhane sudhu lotno diye khujchi
//                                 final existingIndex = items.indexWhere(
//                                       (m) => m['lotno'] == currentLotNo,
//                                 );
//
//                                 if (existingIndex != -1) {
//                                   // same lotNo already ache -> qty add
//                                   final existingKey = _chalanBox.keyAt(existingIndex);
//                                   final existingMap =
//                                   Map<String, dynamic>.from(items[existingIndex]);
//
//                                   final existingQtyRaw = existingMap['goodQty'];
//                                   final existingQty = existingQtyRaw is int
//                                       ? existingQtyRaw
//                                       : int.tryParse(existingQtyRaw.toString()) ?? 0;
//
//                                   final updatedQty = existingQty + editedQty;
//
//                                   existingMap['goodQty'] = updatedQty;
//
//                                   _chalanBox.put(existingKey, existingMap);
//
//                                   ScaffoldMessenger.of(context).showSnackBar(
//                                     SnackBar(
//                                       content: Text(
//                                         "Qty updated for lot $currentLotNo: $existingQty → $updatedQty",
//                                       ),
//                                     ),
//                                   );
//                                 } else {
//                                   // kono same lotNo nai -> notun entry add
//                                   _chalanBox.add(mapToStore);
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
//                               context.read<ItemQrCubit>().resetItemData();
//                             }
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
//                     return Container();
//                   },
//                 ),
//
//                 const SizedBox(height: 15),
//
//                 /// ========= LIST + SUBMIT : Hive theke =========
//                 Expanded(
//                   child: ValueListenableBuilder<Box>(
//                     valueListenable: _chalanBox.listenable(),
//                     builder: (context, box, _) {
//                       if (box.isEmpty) {
//                         return const Center(
//                             child: Text("No items added"));
//                       }
//
//                       final items =
//                       box.values.toList().cast<Map>();
//
//                       return Column(
//                         children: [
//                           Expanded(
//                             child: ListView.separated(
//                               padding: const EdgeInsets.all(12),
//                               itemCount: items.length,
//                               separatorBuilder: (context, index) =>
//                               const SizedBox(height: 12),
//                               itemBuilder: (context, index) {
//                                 final data = items[index];
//                                 final key = box.keyAt(index);
//                                 final itemName =
//                                     (data['itemname'] as String?) ??
//                                         "-";
//                                 final lotNo =
//                                 data['lotno'] as String?;
//                                 final goodQty =
//                                 data['goodQty']?.toString();
//
//                                 return Dismissible(
//                                   key: ValueKey('$lotNo-$itemName-$index'),
//                                   direction:
//                                   DismissDirection.startToEnd,
//                                   background: Container(
//                                     alignment:
//                                     Alignment.centerLeft,
//                                     padding: const EdgeInsets
//                                         .symmetric(
//                                         horizontal: 20),
//                                     color: Colors.red,
//                                     child: const Icon(
//                                       Icons.delete,
//                                       color: Colors.white,
//                                     ),
//                                   ),
//                                   confirmDismiss:
//                                       (direction) async {
//                                     final result =
//                                     await showDialog<bool>(
//                                       context: context,
//                                       builder: (ctx) {
//                                         return AlertDialog(
//                                           title: const Text(
//                                               "Delete item"),
//                                           content: const Text(
//                                               "Do you want to delete this item?"),
//                                           actions: [
//                                             TextButton(
//                                               onPressed: () =>
//                                                   Navigator.of(
//                                                       ctx)
//                                                       .pop(false),
//                                               child:
//                                               const Text("No"),
//                                             ),
//                                             TextButton(
//                                               onPressed: () =>
//                                                   Navigator.of(
//                                                       ctx)
//                                                       .pop(true),
//                                               child:
//                                               const Text("Yes"),
//                                             ),
//                                           ],
//                                         );
//                                       },
//                                     );
//
//                                     if (result == true) {
//                                       await box.delete(key);
//
//                                       // 🔁 jodi last item tao delete hoy, dropdown abar enable hobe
//                                       setState(() {});
//
//                                       ScaffoldMessenger.of(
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
//                                     const EdgeInsets.all(16.0),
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
//                                               child: Text(
//                                                 itemName,
//                                                 style:
//                                                 const TextStyle(
//                                                   fontSize: 16,
//                                                   fontWeight:
//                                                   FontWeight
//                                                       .bold,
//                                                 ),
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                         const SizedBox(height: 8),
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
//                             width: double.infinity,
//                             child: ElevatedButton(
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: Colors.green,
//                               ),
//
//                               onPressed: () async {
//
//
//
//                                 final itemsToSubmit =
//                                 _chalanBox.values
//                                     .toList()
//                                     .cast<Map>();
//
//                                 if (itemsToSubmit.isEmpty) {
//                                   ScaffoldMessenger.of(context)
//                                       .showSnackBar(
//                                     const SnackBar(
//                                       content: Text(
//                                           "No items to submit"),
//                                     ),
//                                   );
//                                   return;
//                                 }
//
//
//                                 sendTransec();
//
//                                 // TODO: ekhane API / Bloc diye submit korba
//                                 // itemsToSubmit e sob Map data ache
//
//                                 await _chalanBox.clear();
//                                 if (mounted) {
//                                   setState(() {}); // 🔁 dropdown abar enable
//                                 }
//
//                                 if (!mounted) return;
//                                 // Navigator.of(context).pop();
//                               },
//                               child: const Text(
//                                 'Transect',
//                                 style: TextStyle(
//                                     color: Colors.white),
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
//             style:
//             const TextStyle(fontSize: 12, color: Colors.grey)),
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
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/healper_functions.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_1_screen/bloc/lot_trn_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/om_forms/om_c_9_screen/bloc/out_chalan_item_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_25_screen/opm_c_25_screen.dart';
import 'package:sqflite/sqflite.dart';
import '../../../../app_data/models/depot_model.dart';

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
  bool _isBoxReady = false; // box open hoyeche naki

  /// 🔐 Helper: box ready & at least one item ache?
  bool get _hasChalanItems => _isBoxReady && _chalanBox.isNotEmpty;

  @override
  void initState() {
    super.initState();

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    print("++++++++++++++${loggedUser.userId}+++++++++++++++++++++++++");
    _fetchDepotList();
    _initChalanBox(); // Option B: ekhanei openBox
  }

  Future<void> _initChalanBox() async {
    _chalanBox = await Hive.openBox('out_chalan_items');
    if (mounted) {
      setState(() {
        _isBoxReady = true;
      });
    }
  }

  Future<void> _fetchDepotList() async {
    try {
      setState(() {
        _isLoadingDepot = true;
      });

      final res = await http.get(
        Uri.parse(
            'https://ego.rflgroupbd.com:8077/ords/rpro/invtran/Depot_List'),
      );

      print("RAW DEPOT RESPONSE: ${res.body}");

      if (res.statusCode == 200) {
        final body = res.body;

        final start = body.indexOf('[');
        final end = body.lastIndexOf(']');

        if (start == -1 || end == -1 || end <= start) {
          debugPrint('Depot list error: Could not find JSON array in response');
          return;
        }

        final listJson = body.substring(start, end + 1);

        final List<dynamic> data = jsonDecode(listJson);

        final depots = data
            .map((e) => DepotModel.fromJson(e as Map<String, dynamic>))
            .where((d) => d.organizationName.trim().isNotEmpty)
            .toList();

        print("Depot loaded: ${depots.length}");

        if (!mounted) return;

        setState(() {
          _depotList = depots;
        });
      } else {
        debugPrint('Depot list load failed: ${res.statusCode}');
      }
    } catch (e) {
      debugPrint('Depot list error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingDepot = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _goodQtyController.dispose();
    super.dispose();
  }

  /// back press handle: Hive er data er upor based
  Future<bool> _handleWillPop() async {
    // box ekhono ready na hole -> simply back
    if (!_isBoxReady) return true;

    if (_chalanBox.isEmpty) {
      return true;
    }

    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirmation"),
        content:
        const Text("Do you want to go back without submitting???"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text("No"),
          ),
          TextButton(
            onPressed: () async {
              await _chalanBox.clear();
              if (mounted) {
                setState(() {}); // 🔁 dropdown abar enable hobe
              }
              Navigator.of(ctx).pop(true);
            },
            child: const Text("Yes"),
          ),
        ],
      ),
    );

    return shouldLeave ?? false;
  }

  Future<void> sendTransec() async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse(
        'https://ego.rflgroupbd.com:8077/ords/rpro/invtran/Depot_Prod_Transfer?P_T_ORGANIZATION_ID=7162&P_F_ORGANIZATION_ID=7172&P_INVENTORY_ITEM_ID=5058048&p_itemlotno=PB025070269369&P_FLOCATOR_ID=21914&P_QTY=1&p_userid=506618&P_SHIPMENT_NUMBER=316021',
      ),
    );

    http.StreamedResponse response = await request.send();

    if (response.statusCode == 200) {
      print(await response.stream.bytesToString());
    } else {
      print(response.reasonPhrase);
    }
  }

  /// 🔢 Helper: kono qty value ke double e convert korar generic helper
  double _parseQty(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _handleWillPop,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: CommonAppBar(appBartitle: "New_Out_Challan"),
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
                  // 🔐 To Depot এ যেটা selected আছে, সেটা list থেকে বাদ
                      .where((d) => d != _selectedToDepot)
                      .map(
                        (d) => DropdownMenuItem<DepotModel>(
                      value: d,
                      child: Text(d.organizationName),
                    ),
                  )
                      .toList(),
                  // 🔐 Jodi list empty hoy or already items add kora thake -> disabled
                  onChanged: _depotList.isEmpty || _hasChalanItems
                      ? null
                      : (value) {
                    setState(() {
                      _selectedFromDepot = value;

                      // 🔁 jodi same value To Depot-e already thake, oita clear kore dibo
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
                  // 🔐 From Depot এ যেটা selected আছে, সেটা list থেকে বাদ
                      .where((d) => d != _selectedFromDepot)
                      .map(
                        (d) => DropdownMenuItem<DepotModel>(
                      value: d,
                      child: Text(d.organizationName),
                    ),
                  )
                      .toList(),
                  onChanged: _depotList.isEmpty || _hasChalanItems
                      ? null
                      : (value) {
                    setState(() {
                      _selectedToDepot = value;

                      // 🔁 jodi same value From Depot-e already thake, oita clear kore dibo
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
                          // 🔐 DEPOT select na kore QR scan kora jabe na
                          if (_selectedFromDepot == null ||
                              _selectedToDepot == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Please select both From & To Depot before scanning QR.",
                                ),
                              ),
                            );
                            return;
                          }

                          var data =
                          await buildScanner(context, controller);
                          if (context.mounted) {
                            context
                                .read<ItemQrCubit>()
                                .setItemData(itemQrData: data);

                            print(
                                '+++++++++++++++++$data++++++++++++++++++++++');
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                /// ========= QR DATA & QTY EDIT =========
                BlocConsumer<ItemQrCubit, ItemQrState>(
                  listener: (context, state) {},
                  builder: (context, state) {
                    if (state is ItemQrInitial) {
                      itemQrData = null;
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
                            Text(
                              itemQrData?.itemname ?? "",
                              style: textTheme.bodyMedium,
                            ),
                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  itemQrData?.custname ?? "",
                                  style: textTheme.bodyMedium,
                                ),
                              ],
                            ),
                            Row(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  flex: 2,
                                  child: Row(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text("Lot: ",
                                          style:
                                          textTheme.bodyMedium),
                                      const SizedBox(width: 5),
                                      Expanded(
                                        child: Text(
                                          itemQrData?.lotno ?? "",
                                          style:
                                          textTheme.bodyMedium,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Flexible(
                                  child: Row(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text("Qty: ",
                                          style:
                                          textTheme.bodyMedium),
                                      const SizedBox(width: 5),
                                      Expanded(
                                        child: TextField(
                                          controller:
                                          _goodQtyController,
                                          keyboardType:
                                          TextInputType.number,
                                          textAlign: TextAlign.right,
                                          style:
                                          textTheme.bodyMedium,
                                          decoration:
                                          const InputDecoration(
                                            isDense: true,
                                            border: InputBorder.none,
                                            enabledBorder:
                                            InputBorder.none,
                                            focusedBorder:
                                            InputBorder.none,
                                            disabledBorder:
                                            InputBorder.none,
                                            contentPadding:
                                            EdgeInsets.zero,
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

                /// ========= ADD BUTTON (Hive e save) =========
                BlocBuilder<ItemQrCubit, ItemQrState>(
                  builder: (context, state) {
                    if (state is ItemQrDataLoaded) {
                      itemQrData = state.userBatchQrData;
                      return Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton(
                          onPressed: () {
                            if (itemQrData != null) {
                              // 🔢 original qty as double
                              final double originalQty =
                              _parseQty(itemQrData?.goodQty);

                              // 🔢 edited qty as double
                              final double? editedQty =
                              double.tryParse(
                                _goodQtyController.text.trim(),
                              );

                              if (editedQty == null) {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        "Please enter a valid quantity"),
                                  ),
                                );
                                return;
                              }

                              if (editedQty > originalQty) {
                                _goodQtyController.text =
                                    originalQty.toString();

                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      "Qty cannot be greater than scanned qty ($originalQty).",
                                    ),
                                  ),
                                );
                                return;
                              }

                              if (editedQty <= 0.0) {
                                _goodQtyController.text =
                                    originalQty.toString();

                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Qty cannot be less or equal than 0.",
                                    ),
                                  ),
                                );
                                return;
                              }

                              final currentLotNo =
                                  itemQrData?.lotno;

                              // Hive e Map store korbo
                              final mapToStore = {
                                'itemname':
                                itemQrData?.itemname,
                                'custname':
                                itemQrData?.custname,
                                'lotno': currentLotNo,
                                'goodQty': editedQty, // 🔢 double
                              };

                              // ✅ Jodi same lotNo already thake, qty add korbo
                              if (currentLotNo != null &&
                                  currentLotNo.isNotEmpty) {
                                final items =
                                _chalanBox.values
                                    .toList()
                                    .cast<Map>();

                                // ekhane sudhu lotno diye khujchi
                                final existingIndex =
                                items.indexWhere(
                                      (m) =>
                                  m['lotno'] ==
                                      currentLotNo,
                                );

                                if (existingIndex != -1) {
                                  // same lotNo already ache -> qty add
                                  final existingKey =
                                  _chalanBox
                                      .keyAt(
                                      existingIndex);
                                  final existingMap =
                                  Map<String, dynamic>.from(
                                      items[existingIndex]);

                                  final existingQtyRaw =
                                  existingMap['goodQty'];

                                  final double existingQty =
                                  _parseQty(
                                      existingQtyRaw);

                                  final double updatedQty =
                                      existingQty +
                                          editedQty;

                                  existingMap['goodQty'] =
                                      updatedQty;

                                  _chalanBox.put(
                                      existingKey,
                                      existingMap);

                                  ScaffoldMessenger.of(
                                      context)
                                      .showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        "Qty updated for lot $currentLotNo: $existingQty → $updatedQty",
                                      ),
                                    ),
                                  );
                                } else {
                                  // kono same lotNo nai -> notun entry add
                                  _chalanBox.add(
                                      mapToStore);
                                }
                              } else {
                                // lotNo na pele, normal behaviour: direct add
                                _chalanBox.add(mapToStore);
                              }

                              // 🔁 dropdown lock/unlock er jonno rebuild
                              setState(() {});

                              _goodQtyController.clear();
                              context
                                  .read<ItemQrCubit>()
                                  .resetItemData();
                            }
                          },
                          child: Text(
                            "Add",
                            style: textTheme.bodyMedium!
                                .copyWith(
                              color: appTheme.white,
                            ),
                          ),
                        ),
                      );
                    }
                    return Container();
                  },
                ),

                const SizedBox(height: 15),

                /// ========= LIST + SUBMIT : Hive theke =========
                Expanded(
                  child: ValueListenableBuilder<Box>(
                    valueListenable:
                    _chalanBox.listenable(),
                    builder: (context, box, _) {
                      if (box.isEmpty) {
                        return const Center(
                            child:
                            Text("No items added"));
                      }

                      final items = box.values
                          .toList()
                          .cast<Map>();

                      return Column(
                        children: [
                          Expanded(
                            child: ListView.separated(
                              padding:
                              const EdgeInsets.all(
                                  12),
                              itemCount: items.length,
                              separatorBuilder:
                                  (context, index) =>
                              const SizedBox(
                                  height: 12),
                              itemBuilder:
                                  (context, index) {
                                final data =
                                items[index];
                                final key =
                                box.keyAt(index);
                                final itemName =
                                    (data['itemname']
                                    as String?) ??
                                        "-";
                                final lotNo =
                                data['lotno']
                                as String?;
                                final goodQty = data[
                                'goodQty']
                                    ?.toString(); // double o hole toString()

                                return Dismissible(
                                  key: ValueKey(
                                      '$lotNo-$itemName-$index'),
                                  direction:
                                  DismissDirection
                                      .startToEnd,
                                  background:
                                  Container(
                                    alignment: Alignment
                                        .centerLeft,
                                    padding: const EdgeInsets
                                        .symmetric(
                                        horizontal:
                                        20),
                                    color: Colors.red,
                                    child:
                                    const Icon(
                                      Icons.delete,
                                      color: Colors
                                          .white,
                                    ),
                                  ),
                                  confirmDismiss:
                                      (direction) async {
                                    final result =
                                    await showDialog<
                                        bool>(
                                      context:
                                      context,
                                      builder:
                                          (ctx) {
                                        return AlertDialog(
                                          title:
                                          const Text(
                                            "Delete item",
                                          ),
                                          content:
                                          const Text(
                                            "Do you want to delete this item?",
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.of(
                                                  ctx)
                                                  .pop(
                                                  false),
                                              child:
                                              const Text(
                                                "No",
                                              ),
                                            ),
                                            TextButton(
                                              onPressed: () => Navigator.of(
                                                  ctx)
                                                  .pop(
                                                  true),
                                              child:
                                              const Text(
                                                "Yes",
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    );

                                    if (result ==
                                        true) {
                                      await box
                                          .delete(
                                          key);

                                      // 🔁 jodi last item tao delete hoy, dropdown abar enable hobe
                                      setState(
                                              () {});

                                      ScaffoldMessenger
                                          .of(
                                          context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                              "Item removed"),
                                        ),
                                      );
                                    }

                                    return false;
                                  },
                                  child: Padding(
                                    padding:
                                    const EdgeInsets
                                        .all(
                                        16.0),
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment
                                              .spaceBetween,
                                          children: [
                                            Expanded(
                                              child:
                                              Text(
                                                itemName,
                                                style:
                                                const TextStyle(
                                                  fontSize:
                                                  16,
                                                  fontWeight:
                                                  FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(
                                            height:
                                            8),
                                        Row(
                                          children: [
                                            Expanded(
                                              child:
                                              _buildInfoTile(
                                                "Lot No",
                                                lotNo,
                                              ),
                                            ),
                                            Expanded(
                                              child:
                                              _buildInfoTile(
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
                            width:
                            double.infinity,
                            child:
                            ElevatedButton(
                              style:
                              ElevatedButton
                                  .styleFrom(
                                backgroundColor:
                                Colors
                                    .green,
                              ),
                              onPressed:
                                  () async {
                                final itemsToSubmit =
                                _chalanBox
                                    .values
                                    .toList()
                                    .cast<
                                    Map>();

                                if (itemsToSubmit
                                    .isEmpty) {
                                  ScaffoldMessenger
                                      .of(
                                      context)
                                      .showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "No items to submit",
                                      ),
                                    ),
                                  );
                                  return;
                                }

                                sendTransec();

                                // TODO: ekhane API / Bloc diye submit korba
                                // itemsToSubmit e sob Map data ache

                                await _chalanBox
                                    .clear();
                                if (mounted) {
                                  setState(
                                          () {}); // 🔁 dropdown abar enable
                                }

                                if (!mounted)
                                  return;
                                // Navigator.of(context).pop();
                              },
                              child:
                              const Text(
                                'Transect',
                                style: TextStyle(
                                    color: Colors
                                        .white),
                              ),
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
        Text(label,
            style: const TextStyle(
                fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(
          value ?? "-",
          style: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
