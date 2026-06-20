//
//
//
//
//
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:pran_rfl_erp/app_data/models/grn_jo_list_response.dart';
// import 'package:pran_rfl_erp/app_data/models/grn_po_list_response.dart';
// import 'package:pran_rfl_erp/app_data/models/grn_purchase_req_list_response.dart';
// import 'package:pran_rfl_erp/app_data/models/operation_unit_list_response.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/global_blocs/bloc/operation_unit_bloc.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_10_screen/bloc/grn_qr_list_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_10_screen/bloc/grn_qr_save_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/po_forms/po_c_2_screen/bloc/grn_job_order_list_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/po_forms/po_c_2_screen/bloc/grn_org_list_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/po_forms/po_c_2_screen/bloc/grn_po_list_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/po_forms/po_c_2_screen/bloc/grn_purchase_req_list_bloc.dart';
// import 'package:pran_rfl_erp/presentations/print_grn_qr_screen/print_grn_qr_screen.dart';
//
// class PoC7Screen extends StatelessWidget {
//   const PoC7Screen({super.key, required this.fromName});
//
//   static const String routeName = "PO-C-7-SCREEN";
//   static const String routePath = "/PO-C-7-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (context) => OperationUnitBloc(getService())),
//         BlocProvider(create: (context) => GrnOrgListBloc(getService())),
//         BlocProvider(create: (context) => GrnPurchaseReqListBloc(getService())),
//         BlocProvider(create: (context) => GrnJobOrderListBloc(getService())),
//         BlocProvider(create: (context) => GrnPOListBloc(getService())),
//         BlocProvider(create: (context) => GrnQrListBloc(getService())),
//         BlocProvider(create: (context) => GrnQrSaveBloc(getService())),
//         BlocProvider(
//           create: (context) => VariableStateHandlerCubit<OperationUnit>(),
//         ),
//         BlocProvider(
//           create: (context) => VariableStateHandlerCubit<UserOrg>(),
//         ),
//         BlocProvider(
//           create: (context) =>
//               VariableStateHandlerCubit<GrnPurchaseReqNumber>(),
//         ),
//         BlocProvider(create: (context) => VariableStateHandlerCubit<GrnJO>()),
//         BlocProvider(create: (context) => VariableStateHandlerCubit<GrnPO>()),
//       ],
//       child: POC7ScreenBody(fromName: fromName),
//     );
//   }
// }
//
// class _PendingGrnQrItem {
//   _PendingGrnQrItem({
//     required this.sourceKey,
//     required this.localId,
//     required this.userId,
//     required this.orgId,
//     required this.itemId,
//     required this.poHeaderId,
//     required this.maxQty,
//     required this.itemLabel,
//     required this.poLabel,
//     required this.orgLabel,
//     required int initialGoodQty,
//     required int initialBadQty,
//   }) {
//     goodQtyController.text = initialGoodQty.toString();
//     badQtyController.text = initialBadQty.toString();
//     totalQtyController.text = (initialGoodQty + initialBadQty).toString();
//   }
//
//   final String sourceKey;
//   final String localId;
//   final dynamic userId;
//   final int orgId;
//   final String itemId;
//   final int poHeaderId;
//   final int maxQty;
//
//   final String itemLabel;
//   final String poLabel;
//   final String orgLabel;
//
//   bool isSelected = false;
//
//   final TextEditingController goodQtyController = TextEditingController();
//   final TextEditingController badQtyController = TextEditingController();
//   final TextEditingController totalQtyController = TextEditingController();
//
//   int get goodQty {
//     return num.tryParse(goodQtyController.text.trim())?.toInt() ?? 0;
//   }
//
//   int get badQty {
//     return num.tryParse(badQtyController.text.trim())?.toInt() ?? 0;
//   }
//
//   int get totalQty => goodQty + badQty;
//
//   int get saveQty => goodQty;
//
//   void updateTotalQty() {
//     totalQtyController.text = totalQty.toString();
//   }
//
//   void dispose() {
//     goodQtyController.dispose();
//     badQtyController.dispose();
//     totalQtyController.dispose();
//   }
// }
//
// class POC7ScreenBody extends StatefulWidget {
//   const POC7ScreenBody({super.key, required this.fromName});
//
//   final String fromName;
//
//   @override
//   State<POC7ScreenBody> createState() => _POC7ScreenBodyState();
// }
//
// class _POC7ScreenBodyState extends State<POC7ScreenBody> {
//   final GlobalKey<FormState> _fromKey = GlobalKey<FormState>();
//
//   late UserInfoModel loggedUser;
//
//   final List<_PendingGrnQrItem> _pendingItems = [];
//   final List<_PendingGrnQrItem> _saveQueue = [];
//
//   _PendingGrnQrItem? _currentSavingItem;
//
//   bool _isSavingPendingList = false;
//   int _savedCount = 0;
//   int _totalSaveCount = 0;
//
//   int P_org = 0;
//   int selectedOrg = 0;
//
//   int get _selectedPendingCount {
//     return _pendingItems.where((item) => item.isSelected).length;
//   }
//
//   int _wholeNumber(dynamic value) {
//     if (value == null) return 0;
//     if (value is num) return value.toInt();
//     return num.tryParse(value.toString())?.toInt() ?? 0;
//   }
//
//   void _showMessage(String message, {Color? color}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: color ?? appTheme.primary,
//       ),
//     );
//   }
//
//   String _dynamicGrnPoText(GrnPO po, String fieldName) {
//     final dynamic data = po;
//
//     try {
//       switch (fieldName) {
//         case "poNo":
//           final value = data.poNo;
//           return value?.toString().trim() ?? "";
//         case "poNO":
//           final value = data.poNO;
//           return value?.toString().trim() ?? "";
//         case "pono":
//           final value = data.pono;
//           return value?.toString().trim() ?? "";
//         case "poNumber":
//           final value = data.poNumber;
//           return value?.toString().trim() ?? "";
//         case "poNum":
//           final value = data.poNum;
//           return value?.toString().trim() ?? "";
//         case "itemName":
//           final value = data.itemName;
//           return value?.toString().trim() ?? "";
//         case "itemDescription":
//           final value = data.itemDescription;
//           return value?.toString().trim() ?? "";
//         default:
//           return "";
//       }
//     } catch (_) {
//       return "";
//     }
//   }
//
//   String _extractPoNoFromText(String text) {
//     final patterns = [
//       RegExp(r'PoNo\s*[:=]\s*([0-9]+)', caseSensitive: false),
//       RegExp(r'PO\s*No\s*[:=]\s*([0-9]+)', caseSensitive: false),
//       RegExp(r'PONo\s*[:=]\s*([0-9]+)', caseSensitive: false),
//       RegExp(r'po_no\s*[:=]\s*([0-9]+)', caseSensitive: false),
//       RegExp(r'poNumber\s*[:=]\s*([0-9]+)', caseSensitive: false),
//       RegExp(r'poNum\s*[:=]\s*([0-9]+)', caseSensitive: false),
//     ];
//
//     for (final pattern in patterns) {
//       final match = pattern.firstMatch(text);
//
//       if (match != null) {
//         final value = match.group(1)?.trim() ?? "";
//
//         if (value.isNotEmpty) {
//           return value;
//         }
//       }
//     }
//
//     return "";
//   }
//
//   String _poNoOnly(GrnPO po) {
//     final possiblePoNo = [
//       _dynamicGrnPoText(po, "poNo"),
//       _dynamicGrnPoText(po, "poNO"),
//       _dynamicGrnPoText(po, "pono"),
//       _dynamicGrnPoText(po, "poNumber"),
//       _dynamicGrnPoText(po, "poNum"),
//     ];
//
//     for (final value in possiblePoNo) {
//       if (value.trim().isNotEmpty) {
//         return value.trim();
//       }
//     }
//
//     final fromObjectText = _extractPoNoFromText(po.toString());
//
//     if (fromObjectText.isNotEmpty) {
//       return fromObjectText;
//     }
//
//     return "";
//   }
//
//   bool _isSamePoNo({
//     required GrnPO po,
//     required String selectedPoNo,
//   }) {
//     final poNo = _poNoOnly(po);
//
//     if (poNo == selectedPoNo) {
//       return true;
//     }
//
//     return po.toString().contains(selectedPoNo);
//   }
//
//   String _poLabel(GrnPO po, {String? forcePoNo}) {
//     final poNo = forcePoNo ?? _poNoOnly(po);
//
//     if (poNo.isNotEmpty) {
//       return "PO No: $poNo";
//     }
//
//     return "PO Header ID: ${po.poHeaderId ?? 0}";
//   }
//
//   String _itemLabel(GrnPO po) {
//     final itemName = _dynamicGrnPoText(po, "itemName");
//     final itemDescription = _dynamicGrnPoText(po, "itemDescription");
//
//     if (itemName.isNotEmpty) {
//       return itemName;
//     }
//
//     if (itemDescription.isNotEmpty) {
//       return itemDescription;
//     }
//
//     final itemCode = po.itemId?.toString() ?? "-";
//     final inventoryItemId = po.inventoryItemId?.toString() ?? "-";
//
//     return "Item: $itemCode | Inventory Item ID: $inventoryItemId";
//   }
//
//   void _disposePendingItem(_PendingGrnQrItem item) {
//     item.dispose();
//   }
//
//   void _disposeAllPendingControllers() {
//     final allItems = <_PendingGrnQrItem>{
//       ..._pendingItems,
//       ..._saveQueue,
//       if (_currentSavingItem != null) _currentSavingItem!,
//     };
//
//     for (final item in allItems) {
//       item.dispose();
//     }
//   }
//
//   void _clearSelectedPoOnly() {
//     context.read<VariableStateHandlerCubit<GrnPO>>().reset();
//   }
//
//   List<GrnPO> _getCurrentLoadedPoList() {
//     final state = context.read<GrnPOListBloc>().state;
//
//     if (state is GrnPOListSuccess) {
//       return state.grnPOList;
//     }
//
//     return [];
//   }
//
//   void _addSamePoNoItemsToPendingList() {
//     if (!_fromKey.currentState!.validate()) return;
//
//     final selectedOu = context
//         .read<VariableStateHandlerCubit<OperationUnit>>()
//         .state;
//
//     final selectedOrgData = context
//         .read<VariableStateHandlerCubit<UserOrg>>()
//         .state;
//
//     final selectedPo = context
//         .read<VariableStateHandlerCubit<GrnPO>>()
//         .state;
//
//     if (selectedOu == null || selectedOrgData == null || selectedPo == null) {
//       _showMessage(
//         "Please select OU, Org and PO",
//         color: Colors.red,
//       );
//       return;
//     }
//
//     final loadedPoList = _getCurrentLoadedPoList();
//
//     if (loadedPoList.isEmpty) {
//       _showMessage(
//         "PO list not loaded",
//         color: Colors.red,
//       );
//       return;
//     }
//
//     final selectedPoNo = _poNoOnly(selectedPo);
//
//     if (selectedPoNo.trim().isEmpty) {
//       _showMessage(
//         "Selected PO No not found",
//         color: Colors.red,
//       );
//
//       debugPrint("========== SELECTED PO DEBUG ==========");
//       debugPrint(selectedPo.toString());
//       debugPrint("=======================================");
//
//       return;
//     }
//
//     final samePoItems = <MapEntry<int, GrnPO>>[];
//
//     for (int i = 0; i < loadedPoList.length; i++) {
//       final po = loadedPoList[i];
//
//       if (_isSamePoNo(po: po, selectedPoNo: selectedPoNo)) {
//         samePoItems.add(MapEntry(i, po));
//       }
//     }
//
//     debugPrint("========== SAME PO SEARCH DEBUG ==========");
//     debugPrint("Loaded PO List Count : ${loadedPoList.length}");
//     debugPrint("Selected PO No       : $selectedPoNo");
//     debugPrint("Same PO Items Count  : ${samePoItems.length}");
//     debugPrint("==========================================");
//
//     if (samePoItems.isEmpty) {
//       _showMessage(
//         "No item found for this PO No",
//         color: Colors.red,
//       );
//       return;
//     }
//
//     final itemsToAdd = <_PendingGrnQrItem>[];
//
//     for (final entry in samePoItems) {
//       final originalIndex = entry.key;
//       final po = entry.value;
//
//       final saveOrgId = selectedOrgData.organizationId ??
//           po.inventoryOrgId ??
//           0;
//
//       final saveItemId = ((po.inventoryItemId ?? '').trim().isNotEmpty)
//           ? po.inventoryItemId!
//           : (po.itemId?.toString() ?? "0");
//
//       final poHeaderId = po.poHeaderId ?? 0;
//       final maxQty = _wholeNumber(po.quantity);
//
//       final sourceKey =
//           "PO_NO_${selectedPoNo}_ROW_${originalIndex}_${poHeaderId}_${saveItemId}";
//
//       final item = _PendingGrnQrItem(
//         sourceKey: sourceKey,
//         localId: "${DateTime.now().microsecondsSinceEpoch}_$originalIndex",
//         userId: loggedUser.userId,
//         orgId: saveOrgId,
//         itemId: saveItemId,
//         poHeaderId: poHeaderId,
//         maxQty: maxQty,
//         initialGoodQty: maxQty,
//         initialBadQty: 0,
//         itemLabel: _itemLabel(po),
//         poLabel: _poLabel(po, forcePoNo: selectedPoNo),
//         orgLabel: "Org ID: $saveOrgId",
//       );
//
//       itemsToAdd.add(item);
//     }
//
//     debugPrint("========== SAME PO ADD RESULT ==========");
//     debugPrint("Pending Items To Add : ${itemsToAdd.length}");
//     debugPrint("========================================");
//
//     for (final oldItem in _pendingItems) {
//       oldItem.dispose();
//     }
//
//     setState(() {
//       _pendingItems
//         ..clear()
//         ..addAll(itemsToAdd);
//
//       _saveQueue.clear();
//       _currentSavingItem = null;
//     });
//
//     _clearSelectedPoOnly();
//
//     _showMessage("${itemsToAdd.length} item added successfully");
//   }
//
//   String? _validatePendingItemsBeforeSave() {
//     if (_pendingItems.isEmpty) {
//       return "Please add at least one item";
//     }
//
//     final selectedItems = _pendingItems.where((item) => item.isSelected).toList();
//
//     if (selectedItems.isEmpty) {
//       return "Please select at least one pending item";
//     }
//
//     for (final item in selectedItems) {
//       final goodQty = item.goodQty;
//       final badQty = item.badQty;
//       final totalQty = item.totalQty;
//
//       if (goodQty <= 0) {
//         return "${item.itemLabel}: Good Qty must be greater than 0";
//       }
//
//       if (badQty < 0) {
//         return "${item.itemLabel}: Bad Qty cannot be negative";
//       }
//
//       if (totalQty <= 0) {
//         return "${item.itemLabel}: Total Qty must be greater than 0";
//       }
//
//       if (item.maxQty > 0 && totalQty > item.maxQty) {
//         return "${item.itemLabel}: Good Qty + Bad Qty cannot be greater than ${item.maxQty}";
//       }
//     }
//
//     return null;
//   }
//
//   void _startSaveAllPendingItems() {
//     final validationError = _validatePendingItemsBeforeSave();
//
//     if (validationError != null) {
//       _showMessage(
//         validationError,
//         color: Colors.red,
//       );
//       return;
//     }
//
//     final selectedItems = _pendingItems.where((item) => item.isSelected).toList();
//
//     setState(() {
//       _isSavingPendingList = true;
//       _savedCount = 0;
//       _totalSaveCount = selectedItems.length;
//       _saveQueue
//         ..clear()
//         ..addAll(selectedItems);
//       _currentSavingItem = null;
//     });
//
//     _saveNextItem();
//   }
//
//   void _saveNextItem() {
//     if (_saveQueue.isEmpty) {
//       if (!mounted) return;
//
//       setState(() {
//         _isSavingPendingList = false;
//         _currentSavingItem = null;
//         _savedCount = 0;
//         _totalSaveCount = 0;
//       });
//
//       _showMessage("Selected items saved successfully");
//
//       context.read<GrnQrListBloc>().add(
//         GrnQrListGet(
//           userId: loggedUser.userId.toString(),
//           qrType: "GRN_QR",
//         ),
//       );
//
//       return;
//     }
//
//     final item = _saveQueue.removeAt(0);
//
//     setState(() {
//       _currentSavingItem = item;
//     });
//
//     debugPrint("========== LOOP GRN QR SAVE DATA ==========");
//     debugPrint("Save orgId      : ${item.orgId}");
//     debugPrint("Save itemId     : ${item.itemId}");
//     debugPrint("PO header ID    : ${item.poHeaderId}");
//     debugPrint("Good Qty        : ${item.goodQty}");
//     debugPrint("Bad Qty         : ${item.badQty}");
//     debugPrint("Total Qty       : ${item.totalQty}");
//     debugPrint("API Save Qty    : ${item.saveQty}");
//     debugPrint("===========================================");
//
//     context.read<GrnQrSaveBloc>().add(
//       GrnQrSave(
//         userId: item.userId,
//         orgId: item.orgId,
//         itemId: item.itemId,
//         poHeaderId: item.poHeaderId,
//         qty: item.saveQty,
//       ),
//     );
//   }
//
//   @override
//   void initState() {
//     super.initState();
//
//     context.read<OperationUnitBloc>().add(OperationUnitGet());
//
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//
//     context.read<GrnQrListBloc>().add(
//       GrnQrListGet(
//         userId: loggedUser.userId.toString(),
//         qrType: "GRN_QR",
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _disposeAllPendingControllers();
//     super.dispose();
//   }
//
//   BoxDecoration _cardDecoration({
//     Color? color,
//     Color? borderColor,
//     double radius = 16,
//   }) {
//     return BoxDecoration(
//       color: color ?? Colors.white,
//       borderRadius: BorderRadius.circular(radius),
//       border: Border.all(
//         color: borderColor ?? Colors.blueGrey.withOpacity(0.12),
//       ),
//       boxShadow: [
//         BoxShadow(
//           color: Colors.black.withOpacity(0.06),
//           blurRadius: 12,
//           offset: const Offset(0, 5),
//         ),
//       ],
//     );
//   }
//
//   Widget _sectionHeader({
//     required IconData icon,
//     required String title,
//     String? count,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 8),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: appTheme.primary.withOpacity(0.10),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Icon(
//               icon,
//               color: appTheme.primary,
//               size: 20,
//             ),
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Text(
//               title,
//               style: textTheme.bodyMedium!.copyWith(
//                 color: appTheme.primary,
//                 fontWeight: FontWeight.w800,
//                 fontSize: 16,
//               ),
//             ),
//           ),
//           if (count != null)
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
//               decoration: BoxDecoration(
//                 color: appTheme.primary,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Text(
//                 count,
//                 style: textTheme.bodySmall!.copyWith(
//                   color: appTheme.white,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
//
//   Widget _infoChip({
//     required IconData icon,
//     required String text,
//     Color? color,
//   }) {
//     final chipColor = color ?? appTheme.primary;
//
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
//       decoration: BoxDecoration(
//         color: chipColor.withOpacity(0.10),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(
//           color: chipColor.withOpacity(0.22),
//         ),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(
//             icon,
//             size: 14,
//             color: chipColor,
//           ),
//           const SizedBox(width: 4),
//           Flexible(
//             child: Text(
//               text,
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//               style: textTheme.bodySmall!.copyWith(
//                 color: chipColor,
//                 fontWeight: FontWeight.w700,
//                 fontSize: 11,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _qtyTextField({
//     required String label,
//     required TextEditingController controller,
//     required void Function(String value) onChanged,
//     bool readOnly = false,
//   }) {
//     return TextField(
//       controller: controller,
//       readOnly: readOnly,
//       keyboardType: TextInputType.number,
//       scrollPadding: const EdgeInsets.only(
//         bottom: 180,
//         top: 80,
//       ),
//       inputFormatters: [
//         FilteringTextInputFormatter.digitsOnly,
//       ],
//       decoration: InputDecoration(
//         labelText: label,
//         isDense: true,
//         filled: true,
//         fillColor: readOnly ? Colors.grey.withOpacity(0.10) : Colors.white,
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 10,
//           vertical: 9,
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide(
//             color: appTheme.primary.withOpacity(0.45),
//           ),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide(
//             color: appTheme.primary,
//             width: 1.5,
//           ),
//         ),
//       ),
//       style: textTheme.bodyMedium!.copyWith(
//         color: appTheme.primary,
//         fontWeight: FontWeight.bold,
//       ),
//       onChanged: onChanged,
//     );
//   }
//
//   Widget _pendingItemList() {
//     final bool keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
//     final selectedCount = _selectedPendingCount;
//
//     if (_pendingItems.isEmpty) {
//       return Container(
//         width: double.infinity,
//         padding: const EdgeInsets.all(18),
//         decoration: _cardDecoration(
//           color: const Color(0xffF7FAFF),
//           borderColor: appTheme.primary.withOpacity(0.12),
//         ),
//         child: Column(
//           children: [
//             Icon(
//               Icons.playlist_add_circle_outlined,
//               color: appTheme.primary.withOpacity(0.55),
//               size: 38,
//             ),
//             const SizedBox(height: 8),
//             Text(
//               "No pending item added yet",
//               style: textTheme.bodyMedium!.copyWith(
//                 color: appTheme.primary,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Text(
//               "Select a PO item and tap Add",
//               style: textTheme.bodySmall!.copyWith(
//                 color: Colors.black54,
//               ),
//             ),
//           ],
//         ),
//       );
//     }
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _sectionHeader(
//           icon: Icons.pending_actions,
//           title: "Pending Receive Items",
//           count: "$selectedCount/${_pendingItems.length}",
//         ),
//         ConstrainedBox(
//           constraints: BoxConstraints(
//             maxHeight: keyboardOpen ? 430 : 260,
//           ),
//           child: ListView.separated(
//             shrinkWrap: true,
//             keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
//             itemCount: _pendingItems.length,
//             separatorBuilder: (_, __) => const SizedBox(height: 10),
//             itemBuilder: (context, index) {
//               final item = _pendingItems[index];
//
//               return Dismissible(
//                 key: ValueKey(item.localId),
//                 direction: _isSavingPendingList
//                     ? DismissDirection.none
//                     : DismissDirection.startToEnd,
//                 background: Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 18),
//                   alignment: Alignment.centerLeft,
//                   decoration: BoxDecoration(
//                     color: Colors.red,
//                     borderRadius: BorderRadius.circular(18),
//                   ),
//                   child: Row(
//                     children: [
//                       const Icon(
//                         Icons.delete_forever,
//                         color: Colors.white,
//                       ),
//                       const SizedBox(width: 8),
//                       Text(
//                         "Delete",
//                         style: textTheme.bodyMedium!.copyWith(
//                           color: Colors.white,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 onDismissed: (_) {
//                   setState(() {
//                     _pendingItems.removeWhere((e) => e.localId == item.localId);
//                   });
//
//                   _disposePendingItem(item);
//
//                   _showMessage(
//                     "Item deleted from list",
//                     color: Colors.red,
//                   );
//                 },
//                 child: GestureDetector(
//                   onTap: _isSavingPendingList
//                       ? null
//                       : () {
//                     setState(() {
//                       item.isSelected = !item.isSelected;
//                     });
//                   },
//                   child: Container(
//                     padding: const EdgeInsets.all(14),
//                     decoration: _cardDecoration(
//                       color: item.isSelected
//                           ? const Color(0xffE7F0FF)
//                           : const Color(0xffF2F7FF),
//                       borderColor: item.isSelected
//                           ? appTheme.primary.withOpacity(0.45)
//                           : appTheme.primary.withOpacity(0.16),
//                       radius: 18,
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Checkbox(
//                               value: item.isSelected,
//                               activeColor: appTheme.primary,
//                               onChanged: _isSavingPendingList
//                                   ? null
//                                   : (value) {
//                                 setState(() {
//                                   item.isSelected = value ?? false;
//                                 });
//                               },
//                             ),
//                             Container(
//                               width: 34,
//                               height: 34,
//                               alignment: Alignment.center,
//                               decoration: BoxDecoration(
//                                 color: item.isSelected
//                                     ? appTheme.primary
//                                     : appTheme.primary.withOpacity(0.35),
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               child: Text(
//                                 "${index + 1}",
//                                 style: textTheme.bodySmall!.copyWith(
//                                   color: appTheme.white,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ),
//                             const SizedBox(width: 10),
//                             Expanded(
//                               child: Text(
//                                 item.itemLabel,
//                                 maxLines: 2,
//                                 overflow: TextOverflow.ellipsis,
//                                 style: textTheme.bodyMedium!.copyWith(
//                                   color: appTheme.primary,
//                                   fontWeight: FontWeight.w900,
//                                   fontSize: 15,
//                                   height: 1.25,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 10),
//                         Wrap(
//                           spacing: 8,
//                           runSpacing: 6,
//                           children: [
//                             _infoChip(
//                               icon: Icons.receipt_long,
//                               text: item.poLabel,
//                             ),
//                             _infoChip(
//                               icon: Icons.inventory_2_outlined,
//                               text: "Max Qty: ${item.maxQty}",
//                               color: Colors.deepOrange,
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 12),
//                         Row(
//                           children: [
//                             Expanded(
//                               child: _qtyTextField(
//                                 label: "Good Qty",
//                                 controller: item.goodQtyController,
//                                 onChanged: (_) {
//                                   item.updateTotalQty();
//                                   setState(() {});
//                                 },
//                               ),
//                             ),
//                             const SizedBox(width: 8),
//                             Expanded(
//                               child: _qtyTextField(
//                                 label: "Bad Qty",
//                                 controller: item.badQtyController,
//                                 onChanged: (_) {
//                                   item.updateTotalQty();
//                                   setState(() {});
//                                 },
//                               ),
//                             ),
//                             const SizedBox(width: 8),
//                             Expanded(
//                               child: _qtyTextField(
//                                 label: "Total",
//                                 controller: item.totalQtyController,
//                                 readOnly: true,
//                                 onChanged: (_) {},
//                               ),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 8),
//                         Align(
//                           alignment: Alignment.centerRight,
//                           child: Text(
//                             item.isSelected
//                                 ? "Selected for save"
//                                 : "Tap to select • Swipe right to delete",
//                             style: textTheme.bodySmall!.copyWith(
//                               color: item.isSelected
//                                   ? appTheme.primary
//                                   : Colors.black45,
//                               fontSize: 11,
//                               fontWeight: item.isSelected
//                                   ? FontWeight.bold
//                                   : FontWeight.normal,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _savedQrList() {
//     return Container(
//       decoration: _cardDecoration(
//         color: const Color(0xffF7FAFF),
//         borderColor: appTheme.primary.withOpacity(0.12),
//         radius: 18,
//       ),
//       padding: const EdgeInsets.all(10),
//       child: Column(
//         children: [
//           _sectionHeader(
//             icon: Icons.qr_code_2,
//             title: "Saved QR List",
//           ),
//           Expanded(
//             child: BlocBuilder<GrnQrListBloc, GrnQrListState>(
//               builder: (context, state) {
//                 if (state.isLoading) {
//                   return const Center(child: CircularProgressIndicator());
//                 }
//
//                 if (state.isSuccess) {
//                   if (state.grnQrList.isEmpty) {
//                     return Center(
//                       child: Text(
//                         "No saved QR found",
//                         style: textTheme.bodySmall!.copyWith(
//                           color: Colors.black54,
//                         ),
//                       ),
//                     );
//                   }
//
//                   return ListView.separated(
//                     itemBuilder: (context, index) {
//                       final data = state.grnQrList[index];
//
//                       return Container(
//                         padding: const EdgeInsets.all(12),
//                         decoration: BoxDecoration(
//                           color: const Color(0xffDCEAFF),
//                           borderRadius: BorderRadius.circular(16),
//                           border: Border.all(
//                             color: appTheme.primary.withOpacity(0.12),
//                           ),
//                         ),
//                         child: Row(
//                           children: [
//                             Container(
//                               width: 42,
//                               height: 42,
//                               decoration: BoxDecoration(
//                                 color: appTheme.primary,
//                                 borderRadius: BorderRadius.circular(14),
//                               ),
//                               child: Icon(
//                                 Icons.qr_code,
//                                 color: appTheme.white,
//                                 size: 24,
//                               ),
//                             ),
//                             const SizedBox(width: 10),
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     data.itemName.toString(),
//                                     maxLines: 1,
//                                     overflow: TextOverflow.ellipsis,
//                                     style: textTheme.bodyMedium!.copyWith(
//                                       color: appTheme.primary,
//                                       fontWeight: FontWeight.w900,
//                                       fontSize: 13,
//                                     ),
//                                   ),
//                                   const SizedBox(height: 4),
//                                   Text(
//                                     "JO: ${data.jobOrderNo ?? '-'}",
//                                     maxLines: 1,
//                                     overflow: TextOverflow.ellipsis,
//                                     style: textTheme.bodySmall!.copyWith(
//                                       color: appTheme.primary,
//                                       fontWeight: FontWeight.w700,
//                                       fontSize: 11,
//                                     ),
//                                   ),
//                                   const SizedBox(height: 2),
//                                   Text(
//                                     "Trn: ${data.lotNumber ?? '-'}",
//                                     maxLines: 1,
//                                     overflow: TextOverflow.ellipsis,
//                                     style: textTheme.bodySmall!.copyWith(
//                                       color: Colors.black54,
//                                       fontSize: 11,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             const SizedBox(width: 8),
//                             ElevatedButton(
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: appTheme.tertiary,
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 10,
//                                   vertical: 8,
//                                 ),
//                                 minimumSize: const Size(0, 34),
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                               ),
//                               onPressed: () {
//                                 context.pushNamed(
//                                   PrintGrnQrScreen.routeName,
//                                   extra: {
//                                     "grnQrData": data,
//                                     "grnQrPrintBlocCtx": context,
//                                   },
//                                 );
//                               },
//                               child: Row(
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: [
//                                   Text(
//                                     "Print",
//                                     style: textTheme.bodySmall!.copyWith(
//                                       color: appTheme.white,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                   const SizedBox(width: 4),
//                                   Icon(
//                                     Icons.print,
//                                     color: appTheme.white,
//                                     size: 16,
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       );
//                     },
//                     separatorBuilder: (context, index) {
//                       return const SizedBox(height: 8);
//                     },
//                     itemCount: state.grnQrList.length,
//                   );
//                 }
//
//                 return Container();
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _topInputSection() {
//     final bool keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
//     final selectedCount = _selectedPendingCount;
//
//     return ListView(
//       keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
//       padding: EdgeInsets.only(
//         bottom: keyboardOpen ? 180 : 20,
//       ),
//       children: [
//         const SizedBox(height: 10),
//         Container(
//           padding: const EdgeInsets.all(12),
//           decoration: _cardDecoration(
//             color: Colors.white,
//             borderColor: appTheme.primary.withOpacity(0.10),
//             radius: 18,
//           ),
//           child: Form(
//             key: _fromKey,
//             child: Column(
//               children: [
//                 _sectionHeader(
//                   icon: Icons.assignment_add,
//                   title: "Receive Information",
//                 ),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: BlocBuilder<OperationUnitBloc, OperationUnitState>(
//                         builder: (context, state) {
//                           return CustomDropdownSearch<OperationUnit>(
//                             hintText: "Select OU",
//                             enabled: state is OperationUnitSuccess &&
//                                 !_isSavingPendingList,
//                             value: context
//                                 .watch<
//                                 VariableStateHandlerCubit<OperationUnit>>()
//                                 .state,
//                             items: state is OperationUnitSuccess
//                                 ? state.operationUnit
//                                 : [],
//                             onChanged: (value) {
//                               if (value != null) {
//                                 context
//                                     .read<
//                                     VariableStateHandlerCubit<
//                                         OperationUnit>>()
//                                     .update(value);
//
//                                 context.read<GrnPurchaseReqListBloc>().add(
//                                   GrnPurchaseReqListGet(
//                                     orgId: value.organizationId ?? 0,
//                                   ),
//                                 );
//
//                                 context.read<GrnOrgListBloc>().add(
//                                   GrnOrgListGet(
//                                     ouId: value.organizationId ?? 0,
//                                     userId: loggedUser.userId.toString(),
//                                   ),
//                                 );
//
//                                 P_org = value.organizationId ?? 0;
//                               }
//                             },
//                             validator: (value) {
//                               if (value == null) {
//                                 return "Please Select OU";
//                               }
//
//                               return null;
//                             },
//                           );
//                         },
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: BlocBuilder<GrnOrgListBloc, GrnOrgListState>(
//                         builder: (context, state) {
//                           return CustomDropdownSearch<UserOrg>(
//                             hintText: "Select Org",
//                             enabled: state is GrnOrgListSuccess &&
//                                 !_isSavingPendingList,
//                             value: context
//                                 .watch<VariableStateHandlerCubit<UserOrg>>()
//                                 .state,
//                             items: state is GrnOrgListSuccess
//                                 ? state.grnOrg
//                                 : [],
//                             onChanged: (value) {
//                               if (value != null) {
//                                 context
//                                     .read<VariableStateHandlerCubit<UserOrg>>()
//                                     .update(value);
//
//                                 selectedOrg = value.organizationId ?? 0;
//
//                                 context.read<GrnQrListBloc>().add(
//                                   GrnQrListGet(
//                                     userId: loggedUser.userId.toString(),
//                                     qrType: "GRN_QR",
//                                   ),
//                                 );
//
//                                 context.read<GrnPOListBloc>().add(
//                                   GrnPOListGet(
//                                     orgId: P_org,
//                                     P_ORGANIZATION_ID:
//                                     value.organizationId ?? 0,
//                                   ),
//                                 );
//                               }
//                             },
//                             validator: (value) {
//                               return null;
//                             },
//                           );
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 10),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: BlocBuilder<GrnPurchaseReqListBloc,
//                           GrnPurchaseReqListState>(
//                         builder: (context, state) {
//                           return CustomDropdownSearch<GrnPurchaseReqNumber>(
//                             hintText: "Select PR",
//                             enabled: state is GrnPurchaseReqListSuccess &&
//                                 !_isSavingPendingList,
//                             value: context
//                                 .watch<
//                                 VariableStateHandlerCubit<
//                                     GrnPurchaseReqNumber>>()
//                                 .state,
//                             items: state is GrnPurchaseReqListSuccess
//                                 ? state.purchaseReqNumber
//                                 : [],
//                             onChanged: (value) {
//                               if (value != null) {
//                                 context
//                                     .read<VariableStateHandlerCubit<GrnJO>>()
//                                     .reset();
//
//                                 context
//                                     .read<
//                                     VariableStateHandlerCubit<
//                                         GrnPurchaseReqNumber>>()
//                                     .update(value);
//
//                                 context.read<GrnJobOrderListBloc>().add(
//                                   GrnJobOrderListGet(
//                                     reqNo: value.purchaseReqNumber ?? "",
//                                   ),
//                                 );
//                               }
//                             },
//                             validator: (value) {
//                               return null;
//                             },
//                           );
//                         },
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: BlocBuilder<GrnJobOrderListBloc,
//                           GrnJobOrderListState>(
//                         builder: (context, state) {
//                           return CustomDropdownSearch<GrnJO>(
//                             hintText: "Select JO",
//                             enabled: state is GrnJobOrderListSuccess &&
//                                 !_isSavingPendingList,
//                             items: state is GrnJobOrderListSuccess
//                                 ? state.grnJOList
//                                 : [],
//                             value: context
//                                 .watch<VariableStateHandlerCubit<GrnJO>>()
//                                 .state,
//                             onChanged: (value) {
//                               if (value != null) {
//                                 context
//                                     .read<VariableStateHandlerCubit<GrnPO>>()
//                                     .reset();
//
//                                 context
//                                     .read<VariableStateHandlerCubit<GrnJO>>()
//                                     .update(value);
//                               }
//                             },
//                             validator: (value) {
//                               return null;
//                             },
//                           );
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 10),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: BlocBuilder<GrnPOListBloc, GrnPOListState>(
//                         builder: (context, state) {
//                           return CustomDropdownSearch<GrnPO>(
//                             hintText: "Select PO Item",
//                             enabled: state is GrnPOListSuccess &&
//                                 !_isSavingPendingList,
//                             items: state is GrnPOListSuccess
//                                 ? state.grnPOList
//                                 : [],
//                             value: context
//                                 .watch<VariableStateHandlerCubit<GrnPO>>()
//                                 .state,
//                             onChanged: (value) {
//                               if (value != null) {
//                                 context
//                                     .read<VariableStateHandlerCubit<GrnPO>>()
//                                     .update(value);
//                               }
//                             },
//                             validator: (value) {
//                               if (value == null) {
//                                 return "Please Select PO Item";
//                               }
//
//                               return null;
//                             },
//                           );
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//         const SizedBox(height: 14),
//         BlocBuilder<GrnQrSaveBloc, GrnQrSaveState>(
//           builder: (context, state) {
//             return Center(
//               child: ElevatedButton.icon(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: appTheme.primary,
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 28,
//                     vertical: 13,
//                   ),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   elevation: 5,
//                 ),
//                 onPressed: state.isLoading || _isSavingPendingList
//                     ? null
//                     : _addSamePoNoItemsToPendingList,
//                 icon: Icon(
//                   Icons.add_circle_outline,
//                   color: appTheme.white,
//                 ),
//                 label: Text(
//                   "Add Items",
//                   style: textTheme.bodyMedium!.copyWith(
//                     color: appTheme.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             );
//           },
//         ),
//         const SizedBox(height: 14),
//         _pendingItemList(),
//         const SizedBox(height: 12),
//         BlocBuilder<GrnQrSaveBloc, GrnQrSaveState>(
//           builder: (context, state) {
//             return SizedBox(
//               width: double.infinity,
//               child: ElevatedButton.icon(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: appTheme.tertiary,
//                   padding: const EdgeInsets.symmetric(vertical: 14),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   elevation: 4,
//                 ),
//                 onPressed: state.isLoading ||
//                     _isSavingPendingList ||
//                     selectedCount == 0
//                     ? null
//                     : _startSaveAllPendingItems,
//                 icon: Icon(
//                   Icons.save_alt,
//                   color: appTheme.white,
//                 ),
//                 label: Text(
//                   _isSavingPendingList
//                       ? "Saving $_savedCount/$_totalSaveCount"
//                       : "Save Selected Items ($selectedCount)",
//                   style: textTheme.bodyMedium!.copyWith(
//                     color: appTheme.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//             );
//           },
//         ),
//         const SizedBox(height: 20),
//       ],
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final bool keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
//
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       backgroundColor: const Color(0xffEEF4FF),
//       appBar: CommonAppBar(appBartitle: "PO7${widget.fromName}"),
//       body: BlocListener<GrnQrSaveBloc, GrnQrSaveState>(
//         listenWhen: (prev, curr) =>
//         prev.isSuccess != curr.isSuccess || prev.error != curr.error,
//         listener: (context, state) {
//           if (state.isSuccess) {
//             if (_isSavingPendingList && _currentSavingItem != null) {
//               final savedItem = _currentSavingItem!;
//
//               setState(() {
//                 _pendingItems.removeWhere(
//                       (e) => e.localId == savedItem.localId,
//                 );
//                 _savedCount++;
//                 _currentSavingItem = null;
//               });
//
//               _disposePendingItem(savedItem);
//
//               _saveNextItem();
//             }
//           }
//
//           if (state.error != null) {
//             if (_isSavingPendingList) {
//               setState(() {
//                 _isSavingPendingList = false;
//                 _saveQueue.clear();
//                 _currentSavingItem = null;
//               });
//
//               _showMessage(
//                 "Save failed. Saved $_savedCount of $_totalSaveCount items. ${state.error}",
//                 color: Colors.red,
//               );
//             } else {
//               _showMessage(
//                 state.error.toString(),
//                 color: Colors.red,
//               );
//             }
//           }
//         },
//         child: SafeArea(
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 10),
//             child: Column(
//               children: [
//                 Expanded(
//                   child: _topInputSection(),
//                 ),
//                 if (!keyboardOpen) ...[
//                   const SizedBox(height: 8),
//                   SizedBox(
//                     height: 165,
//                     child: _savedQrList(),
//                   ),
//                   const SizedBox(height: 8),
//                 ],
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }






import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pran_rfl_erp/app_data/models/grn_jo_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/grn_po_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/grn_purchase_req_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/operation_unit_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/global_blocs/bloc/operation_unit_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_10_screen/bloc/grn_qr_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_10_screen/bloc/grn_qr_save_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/po_forms/po_c_2_screen/bloc/grn_job_order_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/po_forms/po_c_2_screen/bloc/grn_org_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/po_forms/po_c_2_screen/bloc/grn_po_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/po_forms/po_c_2_screen/bloc/grn_purchase_req_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/print_grn_qr_screen/print_grn_qr_screen.dart';

class PoC7Screen extends StatelessWidget {
  const PoC7Screen({super.key, required this.fromName});

  static const String routeName = "PO-C-7-SCREEN";
  static const String routePath = "/PO-C-7-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => OperationUnitBloc(getService())),
        BlocProvider(create: (context) => GrnOrgListBloc(getService())),
        BlocProvider(create: (context) => GrnPurchaseReqListBloc(getService())),
        BlocProvider(create: (context) => GrnJobOrderListBloc(getService())),
        BlocProvider(create: (context) => GrnPOListBloc(getService())),
        BlocProvider(create: (context) => GrnQrListBloc(getService())),
        BlocProvider(create: (context) => GrnQrSaveBloc(getService())),
        BlocProvider(
          create: (context) => VariableStateHandlerCubit<OperationUnit>(),
        ),
        BlocProvider(
          create: (context) => VariableStateHandlerCubit<UserOrg>(),
        ),
        BlocProvider(
          create: (context) =>
              VariableStateHandlerCubit<GrnPurchaseReqNumber>(),
        ),
        BlocProvider(create: (context) => VariableStateHandlerCubit<GrnJO>()),
        BlocProvider(create: (context) => VariableStateHandlerCubit<GrnPO>()),
      ],
      child: POC7ScreenBody(fromName: fromName),
    );
  }
}

class _PendingGrnQrItem {
  _PendingGrnQrItem({
    required this.sourceKey,
    required this.localId,
    required this.userId,
    required this.orgId,
    required this.itemId,
    required this.poHeaderId,
    required this.maxQty,
    required this.itemLabel,
    required this.poLabel,
    required this.orgLabel,
    required int initialGoodQty,
    required int initialBadQty,
  }) {
    goodQtyController.text = initialGoodQty.toString();
    badQtyController.text = initialBadQty.toString();
    totalQtyController.text = (initialGoodQty + initialBadQty).toString();
  }

  final String sourceKey;
  final String localId;
  final dynamic userId;
  final int orgId;
  final String itemId;
  final int poHeaderId;
  final int maxQty;

  final String itemLabel;
  final String poLabel;
  final String orgLabel;

  bool isSelected = false;

  final TextEditingController goodQtyController = TextEditingController();
  final TextEditingController badQtyController = TextEditingController();
  final TextEditingController totalQtyController = TextEditingController();

  int get goodQty {
    return num.tryParse(goodQtyController.text.trim())?.toInt() ?? 0;
  }

  int get badQty {
    return num.tryParse(badQtyController.text.trim())?.toInt() ?? 0;
  }

  int get totalQty => goodQty + badQty;

  int get saveQty => goodQty;

  void updateTotalQty() {
    totalQtyController.text = totalQty.toString();
  }

  void dispose() {
    goodQtyController.dispose();
    badQtyController.dispose();
    totalQtyController.dispose();
  }
}

class POC7ScreenBody extends StatefulWidget {
  const POC7ScreenBody({super.key, required this.fromName});

  final String fromName;

  @override
  State<POC7ScreenBody> createState() => _POC7ScreenBodyState();
}

class _POC7ScreenBodyState extends State<POC7ScreenBody> {
  final GlobalKey<FormState> _fromKey = GlobalKey<FormState>();

  late UserInfoModel loggedUser;

  final List<_PendingGrnQrItem> _pendingItems = [];
  final List<_PendingGrnQrItem> _saveQueue = [];

  _PendingGrnQrItem? _currentSavingItem;

  bool _isSavingPendingList = false;
  int _savedCount = 0;
  int _totalSaveCount = 0;

  int P_org = 0;
  int selectedOrg = 0;

  int get _selectedPendingCount {
    return _pendingItems.where((item) => item.isSelected).length;
  }

  bool get _isAllPendingSelected {
    return _pendingItems.isNotEmpty &&
        _pendingItems.every((item) => item.isSelected);
  }

  void _toggleSelectAllPendingItems(bool value) {
    if (_isSavingPendingList) return;

    setState(() {
      for (final item in _pendingItems) {
        item.isSelected = value;
      }
    });
  }

  int _wholeNumber(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toInt();
    return num.tryParse(value.toString())?.toInt() ?? 0;
  }

  void _showMessage(String message, {Color? color}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color ?? appTheme.primary,
      ),
    );
  }

  String _dynamicGrnPoText(GrnPO po, String fieldName) {
    final dynamic data = po;

    try {
      switch (fieldName) {
        case "poNo":
          final value = data.poNo;
          return value?.toString().trim() ?? "";
        case "poNO":
          final value = data.poNO;
          return value?.toString().trim() ?? "";
        case "pono":
          final value = data.pono;
          return value?.toString().trim() ?? "";
        case "poNumber":
          final value = data.poNumber;
          return value?.toString().trim() ?? "";
        case "poNum":
          final value = data.poNum;
          return value?.toString().trim() ?? "";
        case "itemName":
          final value = data.itemName;
          return value?.toString().trim() ?? "";
        case "itemDescription":
          final value = data.itemDescription;
          return value?.toString().trim() ?? "";
        default:
          return "";
      }
    } catch (_) {
      return "";
    }
  }

  String _extractPoNoFromText(String text) {
    final patterns = [
      RegExp(r'PoNo\s*[:=]\s*([0-9]+)', caseSensitive: false),
      RegExp(r'PO\s*No\s*[:=]\s*([0-9]+)', caseSensitive: false),
      RegExp(r'PONo\s*[:=]\s*([0-9]+)', caseSensitive: false),
      RegExp(r'po_no\s*[:=]\s*([0-9]+)', caseSensitive: false),
      RegExp(r'poNumber\s*[:=]\s*([0-9]+)', caseSensitive: false),
      RegExp(r'poNum\s*[:=]\s*([0-9]+)', caseSensitive: false),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);

      if (match != null) {
        final value = match.group(1)?.trim() ?? "";

        if (value.isNotEmpty) {
          return value;
        }
      }
    }

    return "";
  }

  String _poNoOnly(GrnPO po) {
    final possiblePoNo = [
      _dynamicGrnPoText(po, "poNo"),
      _dynamicGrnPoText(po, "poNO"),
      _dynamicGrnPoText(po, "pono"),
      _dynamicGrnPoText(po, "poNumber"),
      _dynamicGrnPoText(po, "poNum"),
    ];

    for (final value in possiblePoNo) {
      if (value.trim().isNotEmpty) {
        return value.trim();
      }
    }

    final fromObjectText = _extractPoNoFromText(po.toString());

    if (fromObjectText.isNotEmpty) {
      return fromObjectText;
    }

    return "";
  }

  bool _isSamePoNo({
    required GrnPO po,
    required String selectedPoNo,
  }) {
    final poNo = _poNoOnly(po);

    if (poNo == selectedPoNo) {
      return true;
    }

    return po.toString().contains(selectedPoNo);
  }

  String _poLabel(GrnPO po, {String? forcePoNo}) {
    final poNo = forcePoNo ?? _poNoOnly(po);

    if (poNo.isNotEmpty) {
      return "PO No: $poNo";
    }

    return "PO Header ID: ${po.poHeaderId ?? 0}";
  }

  String _itemLabel(GrnPO po) {
    final itemName = _dynamicGrnPoText(po, "itemName");
    final itemDescription = _dynamicGrnPoText(po, "itemDescription");

    if (itemName.isNotEmpty) {
      return itemName;
    }

    if (itemDescription.isNotEmpty) {
      return itemDescription;
    }

    final itemCode = po.itemId?.toString() ?? "-";
    final inventoryItemId = po.inventoryItemId?.toString() ?? "-";

    return "Item: $itemCode | Inventory Item ID: $inventoryItemId";
  }

  void _disposePendingItem(_PendingGrnQrItem item) {
    item.dispose();
  }

  void _disposeAllPendingControllers() {
    final allItems = <_PendingGrnQrItem>{
      ..._pendingItems,
      ..._saveQueue,
      if (_currentSavingItem != null) _currentSavingItem!,
    };

    for (final item in allItems) {
      item.dispose();
    }
  }

  void _clearSelectedPoOnly() {
    context.read<VariableStateHandlerCubit<GrnPO>>().reset();
  }

  List<GrnPO> _getCurrentLoadedPoList() {
    final state = context.read<GrnPOListBloc>().state;

    if (state is GrnPOListSuccess) {
      return state.grnPOList;
    }

    return [];
  }

  void _addSamePoNoItemsToPendingList() {
    if (!_fromKey.currentState!.validate()) return;

    final selectedOu = context
        .read<VariableStateHandlerCubit<OperationUnit>>()
        .state;

    final selectedOrgData = context
        .read<VariableStateHandlerCubit<UserOrg>>()
        .state;

    final selectedPo = context
        .read<VariableStateHandlerCubit<GrnPO>>()
        .state;

    if (selectedOu == null || selectedOrgData == null || selectedPo == null) {
      _showMessage(
        "Please select OU, Org and PO",
        color: Colors.red,
      );
      return;
    }

    final loadedPoList = _getCurrentLoadedPoList();

    if (loadedPoList.isEmpty) {
      _showMessage(
        "PO list not loaded",
        color: Colors.red,
      );
      return;
    }

    final selectedPoNo = _poNoOnly(selectedPo);

    if (selectedPoNo.trim().isEmpty) {
      _showMessage(
        "Selected PO No not found",
        color: Colors.red,
      );

      debugPrint("========== SELECTED PO DEBUG ==========");
      debugPrint(selectedPo.toString());
      debugPrint("=======================================");

      return;
    }

    final samePoItems = <MapEntry<int, GrnPO>>[];

    for (int i = 0; i < loadedPoList.length; i++) {
      final po = loadedPoList[i];

      if (_isSamePoNo(po: po, selectedPoNo: selectedPoNo)) {
        samePoItems.add(MapEntry(i, po));
      }
    }

    debugPrint("========== SAME PO SEARCH DEBUG ==========");
    debugPrint("Loaded PO List Count : ${loadedPoList.length}");
    debugPrint("Selected PO No       : $selectedPoNo");
    debugPrint("Same PO Items Count  : ${samePoItems.length}");
    debugPrint("==========================================");

    if (samePoItems.isEmpty) {
      _showMessage(
        "No item found for this PO No",
        color: Colors.red,
      );
      return;
    }

    final itemsToAdd = <_PendingGrnQrItem>[];

    for (final entry in samePoItems) {
      final originalIndex = entry.key;
      final po = entry.value;

      final saveOrgId = selectedOrgData.organizationId ??
          po.inventoryOrgId ??
          0;

      final saveItemId = ((po.inventoryItemId ?? '').trim().isNotEmpty)
          ? po.inventoryItemId!
          : (po.itemId?.toString() ?? "0");

      final poHeaderId = po.poHeaderId ?? 0;
      final maxQty = _wholeNumber(po.quantity);

      final sourceKey =
          "PO_NO_${selectedPoNo}_ROW_${originalIndex}_${poHeaderId}_${saveItemId}";

      final item = _PendingGrnQrItem(
        sourceKey: sourceKey,
        localId: "${DateTime.now().microsecondsSinceEpoch}_$originalIndex",
        userId: loggedUser.userId,
        orgId: saveOrgId,
        itemId: saveItemId,
        poHeaderId: poHeaderId,
        maxQty: maxQty,
        initialGoodQty: maxQty,
        initialBadQty: 0,
        itemLabel: _itemLabel(po),
        poLabel: _poLabel(po, forcePoNo: selectedPoNo),
        orgLabel: "Org ID: $saveOrgId",
      );

      itemsToAdd.add(item);
    }

    debugPrint("========== SAME PO ADD RESULT ==========");
    debugPrint("Pending Items To Add : ${itemsToAdd.length}");
    debugPrint("========================================");

    for (final oldItem in _pendingItems) {
      oldItem.dispose();
    }

    setState(() {
      _pendingItems
        ..clear()
        ..addAll(itemsToAdd);

      _saveQueue.clear();
      _currentSavingItem = null;
    });

    _clearSelectedPoOnly();

    _showMessage("${itemsToAdd.length} item added successfully");
  }

  String? _validatePendingItemsBeforeSave() {
    if (_pendingItems.isEmpty) {
      return "Please add at least one item";
    }

    final selectedItems = _pendingItems.where((item) => item.isSelected).toList();

    if (selectedItems.isEmpty) {
      return "Please select at least one pending item";
    }

    for (final item in selectedItems) {
      final goodQty = item.goodQty;
      final badQty = item.badQty;
      final totalQty = item.totalQty;

      if (goodQty <= 0) {
        return "${item.itemLabel}: Good Qty must be greater than 0";
      }

      if (badQty < 0) {
        return "${item.itemLabel}: Bad Qty cannot be negative";
      }

      if (totalQty <= 0) {
        return "${item.itemLabel}: Total Qty must be greater than 0";
      }

      if (item.maxQty > 0 && totalQty > item.maxQty) {
        return "${item.itemLabel}: Good Qty + Bad Qty cannot be greater than ${item.maxQty}";
      }
    }

    return null;
  }

  void _startSaveAllPendingItems() {
    final validationError = _validatePendingItemsBeforeSave();

    if (validationError != null) {
      _showMessage(
        validationError,
        color: Colors.red,
      );
      return;
    }

    final selectedItems = _pendingItems.where((item) => item.isSelected).toList();

    setState(() {
      _isSavingPendingList = true;
      _savedCount = 0;
      _totalSaveCount = selectedItems.length;
      _saveQueue
        ..clear()
        ..addAll(selectedItems);
      _currentSavingItem = null;
    });

    _saveNextItem();
  }

  void _saveNextItem() {
    if (_saveQueue.isEmpty) {
      if (!mounted) return;

      setState(() {
        _isSavingPendingList = false;
        _currentSavingItem = null;
        _savedCount = 0;
        _totalSaveCount = 0;
      });

      _showMessage("Selected items saved successfully");

      context.read<GrnQrListBloc>().add(
        GrnQrListGet(
          userId: loggedUser.userId.toString(),
          qrType: "GRN_QR",
        ),
      );

      return;
    }

    final item = _saveQueue.removeAt(0);

    setState(() {
      _currentSavingItem = item;
    });

    debugPrint("========== LOOP GRN QR SAVE DATA ==========");
    debugPrint("Save orgId      : ${item.orgId}");
    debugPrint("Save itemId     : ${item.itemId}");
    debugPrint("PO header ID    : ${item.poHeaderId}");
    debugPrint("Good Qty        : ${item.goodQty}");
    debugPrint("Bad Qty         : ${item.badQty}");
    debugPrint("Total Qty       : ${item.totalQty}");
    debugPrint("API Save Qty    : ${item.saveQty}");
    debugPrint("===========================================");

    context.read<GrnQrSaveBloc>().add(
      GrnQrSave(
        userId: item.userId,
        orgId: item.orgId,
        itemId: item.itemId,
        poHeaderId: item.poHeaderId,
        qty: item.saveQty,
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    context.read<OperationUnitBloc>().add(OperationUnitGet());

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    context.read<GrnQrListBloc>().add(
      GrnQrListGet(
        userId: loggedUser.userId.toString(),
        qrType: "GRN_QR",
      ),
    );
  }

  @override
  void dispose() {
    _disposeAllPendingControllers();
    super.dispose();
  }

  BoxDecoration _cardDecoration({
    Color? color,
    Color? borderColor,
    double radius = 16,
  }) {
    return BoxDecoration(
      color: color ?? Colors.white,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ?? Colors.blueGrey.withOpacity(0.12),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.06),
          blurRadius: 12,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  Widget _sectionHeader({
    required IconData icon,
    required String title,
    String? count,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: appTheme.primary.withOpacity(0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: appTheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: textTheme.bodyMedium!.copyWith(
                color: appTheme.primary,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ),
          if (count != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: appTheme.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                count,
                style: textTheme.bodySmall!.copyWith(
                  color: appTheme.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _infoChip({
    required IconData icon,
    required String text,
    Color? color,
  }) {
    final chipColor = color ?? appTheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: chipColor.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: chipColor.withOpacity(0.22),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: chipColor,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall!.copyWith(
                color: chipColor,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _qtyTextField({
    required String label,
    required TextEditingController controller,
    required void Function(String value) onChanged,
    bool readOnly = false,
  }) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: TextInputType.number,
      scrollPadding: const EdgeInsets.only(
        bottom: 180,
        top: 80,
      ),
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
      ],
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        filled: true,
        fillColor: readOnly ? Colors.grey.withOpacity(0.10) : Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 9,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: appTheme.primary.withOpacity(0.45),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: appTheme.primary,
            width: 1.5,
          ),
        ),
      ),
      style: textTheme.bodyMedium!.copyWith(
        color: appTheme.primary,
        fontWeight: FontWeight.bold,
      ),
      onChanged: onChanged,
    );
  }

  Widget _pendingItemList() {
    final bool keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    final selectedCount = _selectedPendingCount;

    if (_pendingItems.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: _cardDecoration(
          color: const Color(0xffF7FAFF),
          borderColor: appTheme.primary.withOpacity(0.12),
        ),
        child: Column(
          children: [
            Icon(
              Icons.playlist_add_circle_outlined,
              color: appTheme.primary.withOpacity(0.55),
              size: 38,
            ),
            const SizedBox(height: 8),
            Text(
              "No pending item added yet",
              style: textTheme.bodyMedium!.copyWith(
                color: appTheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Select a PO item and tap Add",
              style: textTheme.bodySmall!.copyWith(
                color: Colors.black54,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          icon: Icons.pending_actions,
          title: "Pending Receive Items",
          count: "$selectedCount/${_pendingItems.length}",
        ),
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: _cardDecoration(
            color: Colors.white,
            borderColor: appTheme.primary.withOpacity(0.12),
            radius: 14,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _isSavingPendingList
                ? null
                : () {
              _toggleSelectAllPendingItems(!_isAllPendingSelected);
            },
            child: Row(
              children: [
                Checkbox(
                  value: _isAllPendingSelected,
                  activeColor: appTheme.primary,
                  onChanged: _isSavingPendingList
                      ? null
                      : (value) {
                    _toggleSelectAllPendingItems(value ?? false);
                  },
                ),
                Expanded(
                  child: Text(
                    _isAllPendingSelected
                        ? "Deselect All Items"
                        : "Select All Items",
                    style: textTheme.bodyMedium!.copyWith(
                      color: appTheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: appTheme.primary.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "$selectedCount selected",
                    style: textTheme.bodySmall!.copyWith(
                      color: appTheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: keyboardOpen ? 430 : 260,
          ),
          child: ListView.separated(
            shrinkWrap: true,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            itemCount: _pendingItems.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = _pendingItems[index];

              return Dismissible(
                key: ValueKey(item.localId),
                direction: _isSavingPendingList
                    ? DismissDirection.none
                    : DismissDirection.startToEnd,
                background: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.delete_forever,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Delete",
                        style: textTheme.bodyMedium!.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                onDismissed: (_) {
                  setState(() {
                    _pendingItems.removeWhere((e) => e.localId == item.localId);
                  });

                  _disposePendingItem(item);

                  _showMessage(
                    "Item deleted from list",
                    color: Colors.red,
                  );
                },
                child: GestureDetector(
                  onTap: _isSavingPendingList
                      ? null
                      : () {
                    setState(() {
                      item.isSelected = !item.isSelected;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: _cardDecoration(
                      color: item.isSelected
                          ? const Color(0xffE7F0FF)
                          : const Color(0xffF2F7FF),
                      borderColor: item.isSelected
                          ? appTheme.primary.withOpacity(0.45)
                          : appTheme.primary.withOpacity(0.16),
                      radius: 18,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Checkbox(
                              value: item.isSelected,
                              activeColor: appTheme.primary,
                              onChanged: _isSavingPendingList
                                  ? null
                                  : (value) {
                                setState(() {
                                  item.isSelected = value ?? false;
                                });
                              },
                            ),
                            Container(
                              width: 34,
                              height: 34,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: item.isSelected
                                    ? appTheme.primary
                                    : appTheme.primary.withOpacity(0.35),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                "${index + 1}",
                                style: textTheme.bodySmall!.copyWith(
                                  color: appTheme.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                item.itemLabel,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodyMedium!.copyWith(
                                  color: appTheme.primary,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                  height: 1.25,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _infoChip(
                              icon: Icons.receipt_long,
                              text: item.poLabel,
                            ),
                            _infoChip(
                              icon: Icons.inventory_2_outlined,
                              text: "Max Qty: ${item.maxQty}",
                              color: Colors.deepOrange,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _qtyTextField(
                                label: "Good Qty",
                                controller: item.goodQtyController,
                                onChanged: (_) {
                                  item.updateTotalQty();
                                  setState(() {});
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _qtyTextField(
                                label: "Bad Qty",
                                controller: item.badQtyController,
                                onChanged: (_) {
                                  item.updateTotalQty();
                                  setState(() {});
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _qtyTextField(
                                label: "Total",
                                controller: item.totalQtyController,
                                readOnly: true,
                                onChanged: (_) {},
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            item.isSelected
                                ? "Selected for save"
                                : "Tap to select • Swipe right to delete",
                            style: textTheme.bodySmall!.copyWith(
                              color: item.isSelected
                                  ? appTheme.primary
                                  : Colors.black45,
                              fontSize: 11,
                              fontWeight: item.isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _savedQrList() {
    return Container(
      decoration: _cardDecoration(
        color: const Color(0xffF7FAFF),
        borderColor: appTheme.primary.withOpacity(0.12),
        radius: 18,
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          _sectionHeader(
            icon: Icons.qr_code_2,
            title: "Saved QR List",
          ),
          Expanded(
            child: BlocBuilder<GrnQrListBloc, GrnQrListState>(
              builder: (context, state) {
                if (state.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.isSuccess) {
                  if (state.grnQrList.isEmpty) {
                    return Center(
                      child: Text(
                        "No saved QR found",
                        style: textTheme.bodySmall!.copyWith(
                          color: Colors.black54,
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    itemBuilder: (context, index) {
                      final data = state.grnQrList[index];

                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xffDCEAFF),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: appTheme.primary.withOpacity(0.12),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: appTheme.primary,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                Icons.qr_code,
                                color: appTheme.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    data.itemName.toString(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodyMedium!.copyWith(
                                      color: appTheme.primary,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "JO: ${data.jobOrderNo ?? '-'}",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodySmall!.copyWith(
                                      color: appTheme.primary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 11,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "Trn: ${data.lotNumber ?? '-'}",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodySmall!.copyWith(
                                      color: Colors.black54,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: appTheme.tertiary,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                minimumSize: const Size(0, 34),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () {
                                context.pushNamed(
                                  PrintGrnQrScreen.routeName,
                                  extra: {
                                    "grnQrData": data,
                                    "grnQrPrintBlocCtx": context,
                                  },
                                );
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "Print",
                                    style: textTheme.bodySmall!.copyWith(
                                      color: appTheme.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.print,
                                    color: appTheme.white,
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    separatorBuilder: (context, index) {
                      return const SizedBox(height: 8);
                    },
                    itemCount: state.grnQrList.length,
                  );
                }

                return Container();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _topInputSection() {
    final bool keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    final selectedCount = _selectedPendingCount;

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(
        bottom: keyboardOpen ? 180 : 20,
      ),
      children: [
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: _cardDecoration(
            color: Colors.white,
            borderColor: appTheme.primary.withOpacity(0.10),
            radius: 18,
          ),
          child: Form(
            key: _fromKey,
            child: Column(
              children: [
                _sectionHeader(
                  icon: Icons.assignment_add,
                  title: "Receive Information",
                ),
                Row(
                  children: [
                    Expanded(
                      child: BlocBuilder<OperationUnitBloc, OperationUnitState>(
                        builder: (context, state) {
                          return CustomDropdownSearch<OperationUnit>(
                            hintText: "Select OU",
                            enabled: state is OperationUnitSuccess &&
                                !_isSavingPendingList,
                            value: context
                                .watch<
                                VariableStateHandlerCubit<OperationUnit>>()
                                .state,
                            items: state is OperationUnitSuccess
                                ? state.operationUnit
                                : [],
                            onChanged: (value) {
                              if (value != null) {
                                context
                                    .read<
                                    VariableStateHandlerCubit<
                                        OperationUnit>>()
                                    .update(value);

                                context.read<GrnPurchaseReqListBloc>().add(
                                  GrnPurchaseReqListGet(
                                    orgId: value.organizationId ?? 0,
                                  ),
                                );

                                context.read<GrnOrgListBloc>().add(
                                  GrnOrgListGet(
                                    ouId: value.organizationId ?? 0,
                                    userId: loggedUser.userId.toString(),
                                  ),
                                );

                                P_org = value.organizationId ?? 0;
                              }
                            },
                            validator: (value) {
                              if (value == null) {
                                return "Please Select OU";
                              }

                              return null;
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: BlocBuilder<GrnOrgListBloc, GrnOrgListState>(
                        builder: (context, state) {
                          return CustomDropdownSearch<UserOrg>(
                            hintText: "Select Org",
                            enabled: state is GrnOrgListSuccess &&
                                !_isSavingPendingList,
                            value: context
                                .watch<VariableStateHandlerCubit<UserOrg>>()
                                .state,
                            items: state is GrnOrgListSuccess
                                ? state.grnOrg
                                : [],
                            onChanged: (value) {
                              if (value != null) {
                                context
                                    .read<VariableStateHandlerCubit<UserOrg>>()
                                    .update(value);

                                selectedOrg = value.organizationId ?? 0;

                                context.read<GrnQrListBloc>().add(
                                  GrnQrListGet(
                                    userId: loggedUser.userId.toString(),
                                    qrType: "GRN_QR",
                                  ),
                                );

                                context.read<GrnPOListBloc>().add(
                                  GrnPOListGet(
                                    orgId: P_org,
                                    P_ORGANIZATION_ID:
                                    value.organizationId ?? 0,
                                  ),
                                );
                              }
                            },
                            validator: (value) {
                              return null;
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: BlocBuilder<GrnPurchaseReqListBloc,
                          GrnPurchaseReqListState>(
                        builder: (context, state) {
                          return CustomDropdownSearch<GrnPurchaseReqNumber>(
                            hintText: "Select PR",
                            enabled: state is GrnPurchaseReqListSuccess &&
                                !_isSavingPendingList,
                            value: context
                                .watch<
                                VariableStateHandlerCubit<
                                    GrnPurchaseReqNumber>>()
                                .state,
                            items: state is GrnPurchaseReqListSuccess
                                ? state.purchaseReqNumber
                                : [],
                            onChanged: (value) {
                              if (value != null) {
                                context
                                    .read<VariableStateHandlerCubit<GrnJO>>()
                                    .reset();

                                context
                                    .read<
                                    VariableStateHandlerCubit<
                                        GrnPurchaseReqNumber>>()
                                    .update(value);

                                context.read<GrnJobOrderListBloc>().add(
                                  GrnJobOrderListGet(
                                    reqNo: value.purchaseReqNumber ?? "",
                                  ),
                                );
                              }
                            },
                            validator: (value) {
                              return null;
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: BlocBuilder<GrnJobOrderListBloc,
                          GrnJobOrderListState>(
                        builder: (context, state) {
                          return CustomDropdownSearch<GrnJO>(
                            hintText: "Select JO",
                            enabled: state is GrnJobOrderListSuccess &&
                                !_isSavingPendingList,
                            items: state is GrnJobOrderListSuccess
                                ? state.grnJOList
                                : [],
                            value: context
                                .watch<VariableStateHandlerCubit<GrnJO>>()
                                .state,
                            onChanged: (value) {
                              if (value != null) {
                                context
                                    .read<VariableStateHandlerCubit<GrnPO>>()
                                    .reset();

                                context
                                    .read<VariableStateHandlerCubit<GrnJO>>()
                                    .update(value);
                              }
                            },
                            validator: (value) {
                              return null;
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: BlocBuilder<GrnPOListBloc, GrnPOListState>(
                        builder: (context, state) {
                          return CustomDropdownSearch<GrnPO>(
                            hintText: "Select PO Item",
                            enabled: state is GrnPOListSuccess &&
                                !_isSavingPendingList,
                            items: state is GrnPOListSuccess
                                ? state.grnPOList
                                : [],
                            value: context
                                .watch<VariableStateHandlerCubit<GrnPO>>()
                                .state,
                            onChanged: (value) {
                              if (value != null) {
                                context
                                    .read<VariableStateHandlerCubit<GrnPO>>()
                                    .update(value);
                              }
                            },
                            validator: (value) {
                              if (value == null) {
                                return "Please Select PO Item";
                              }

                              return null;
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        BlocBuilder<GrnQrSaveBloc, GrnQrSaveState>(
          builder: (context, state) {
            return Center(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: appTheme.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 13,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 5,
                ),
                onPressed: state.isLoading || _isSavingPendingList
                    ? null
                    : _addSamePoNoItemsToPendingList,
                icon: Icon(
                  Icons.add_circle_outline,
                  color: appTheme.white,
                ),
                label: Text(
                  "Add Items",
                  style: textTheme.bodyMedium!.copyWith(
                    color: appTheme.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 14),
        _pendingItemList(),
        const SizedBox(height: 12),
        BlocBuilder<GrnQrSaveBloc, GrnQrSaveState>(
          builder: (context, state) {
            return SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: appTheme.tertiary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 4,
                ),
                onPressed:
                state.isLoading || _isSavingPendingList || selectedCount == 0
                    ? null
                    : _startSaveAllPendingItems,
                icon: Icon(
                  Icons.save_alt,
                  color: appTheme.white,
                ),
                label: Text(
                  _isSavingPendingList
                      ? "Saving $_savedCount/$_totalSaveCount"
                      : "Save Selected Items ($selectedCount)",
                  style: textTheme.bodyMedium!.copyWith(
                    color: appTheme.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xffEEF4FF),
      appBar: CommonAppBar(appBartitle: "PO7${widget.fromName}"),
      body: BlocListener<GrnQrSaveBloc, GrnQrSaveState>(
        listenWhen: (prev, curr) =>
        prev.isSuccess != curr.isSuccess || prev.error != curr.error,
        listener: (context, state) {
          if (state.isSuccess) {
            if (_isSavingPendingList && _currentSavingItem != null) {
              final savedItem = _currentSavingItem!;

              setState(() {
                _pendingItems.removeWhere(
                      (e) => e.localId == savedItem.localId,
                );
                _savedCount++;
                _currentSavingItem = null;
              });

              _disposePendingItem(savedItem);

              _saveNextItem();
            }
          }

          if (state.error != null) {
            if (_isSavingPendingList) {
              setState(() {
                _isSavingPendingList = false;
                _saveQueue.clear();
                _currentSavingItem = null;
              });

              _showMessage(
                "Save failed. Saved $_savedCount of $_totalSaveCount items. ${state.error}",
                color: Colors.red,
              );
            } else {
              _showMessage(
                state.error.toString(),
                color: Colors.red,
              );
            }
          }
        },
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              children: [
                Expanded(
                  child: _topInputSection(),
                ),
                if (!keyboardOpen) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 165,
                    child: _savedQrList(),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}