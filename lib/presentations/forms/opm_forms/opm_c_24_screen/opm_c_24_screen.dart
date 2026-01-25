//
//
//
//
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
// import 'package:mobile_scanner/mobile_scanner.dart';
// import 'package:pran_rfl_erp/app_data/models/test_list_response.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_drop_down_button_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/enums.dart';
// import 'package:pran_rfl_erp/core/utils/healper_functions.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_24_screen/bloc/test_list_bloc.dart';
//
// class OpmC24Screen extends StatelessWidget {
//   const OpmC24Screen({super.key, required this.fromName});
//   static const String routeName = "OPM-C-24-SCREEN";
//   static const String routePath = "/OPM-C-24-SCREEN";
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (context) => ItemQrCubit()),
//         BlocProvider(create: (context) => TestListBloc(getService())),
//       ],
//       child: OpmC24ScreenBody(fromName: fromName),
//     );
//   }
// }
//
// class SampleInfo {
//   final String organization;
//   final String stockType;
//   final String? batchNo;
//   final String quantity;
//
//   final String? itemName;
//   final String? lotNo;
//
//   SampleInfo({
//     required this.organization,
//     required this.stockType,
//     this.batchNo,
//     required this.quantity,
//     this.itemName,
//     this.lotNo,
//   });
// }
//
// /// ✅ NEW: GET response model (item_code based list)
// class ItemOrgModel {
//   final int inventoryItemId;
//   final int organizationId;
//   final String organizationCode;
//   final String organizationName;
//   final String? org;
//
//   ItemOrgModel({
//     required this.inventoryItemId,
//     required this.organizationId,
//     required this.organizationCode,
//     required this.organizationName,
//     this.org,
//   });
//
//   factory ItemOrgModel.fromJson(Map<String, dynamic> json) {
//     int toInt(dynamic v) => int.tryParse(v?.toString() ?? '') ?? 0;
//
//     return ItemOrgModel(
//       inventoryItemId: toInt(json['INVENTORY_ITEM_ID'] ?? json['inventory_item_id']),
//       organizationId: toInt(json['ORGANIZATION_ID'] ?? json['organization_id']),
//       organizationCode: (json['ORGANIZATION_CODE'] ?? json['organization_code'] ?? '').toString(),
//       organizationName: (json['ORGANIZATION_NAME'] ?? json['organization_name'] ?? '').toString(),
//       org: (json['org'] ?? json['ORG'])?.toString(),
//     );
//   }
// }
//
// class OpmC24ScreenBody extends StatefulWidget {
//   const OpmC24ScreenBody({super.key, required this.fromName});
//   final String fromName;
//
//   @override
//   State<OpmC24ScreenBody> createState() => _OpmC24ScreenBodyState();
// }
//
// class _OpmC24ScreenBodyState extends State<OpmC24ScreenBody> {
//   late UserInfoModel loggedUser;
//   MobileScannerController? controller = MobileScannerController();
//
//   String? _selectedStockType;
//   late TextEditingController _batchNoController;
//   late TextEditingController _quantityController;
//   late FocusNode _batchNoFocusNode;
//   late FocusNode _quantityFocusNode;
//   final List<SampleInfo> _samples = [];
//
//   /// ✅ changed: depot list now comes from item_code GET API
//   ItemOrgModel? _selectedDepot;
//   List<ItemOrgModel> _depotList = [];
//   bool _isLoadingDepot = false;
//   String? _depotError;
//
//   /// ✅ last scanned item_code (avoid unnecessary refetch)
//   String? _lastItemCode;
//
//   String? _extractItemCodeFromItemName(String? itemName) {
//     if (itemName == null) return null;
//     // itemName থেকে প্রথম সংখ্যা বের করবে (e.g. "837793 - XXX")
//     final m = RegExp(r'\d+').firstMatch(itemName);
//     return m?.group(0);
//   }
//
//   dynamic safeJsonDecode(String body) {
//     final trimmed = body.trim();
//     try {
//       return jsonDecode(trimmed);
//     } catch (_) {}
//
//     final start = trimmed.indexOf('[');
//     final end = trimmed.lastIndexOf(']');
//     if (start != -1 && end != -1 && end > start) {
//       final arrText = trimmed.substring(start, end + 1);
//       return jsonDecode(arrText);
//     }
//
//     throw FormatException(
//       'Invalid JSON: ${trimmed.substring(0, trimmed.length > 120 ? 120 : trimmed.length)}',
//     );
//   }
//
//   /// ✅ NEW: item_code দিয়ে org list fetch
//   Future<void> _fetchOrgListByItemCode(String itemCode) async {
//     setState(() {
//       _isLoadingDepot = true;
//       _depotError = null;
//       _depotList = [];
//       _selectedDepot = null;
//     });
//
//     try {
//       final uri = Uri.parse(
//         'https://ego.rflgroupbd.com:8077/ords/rpro/QC/create_sample?item_code=${Uri.encodeQueryComponent(itemCode)}',
//       );
//
//       final res = await http.get(uri, headers: {'Accept': 'application/json'});
//
//       if (res.statusCode != 200) {
//         throw Exception('create_sample(item_code) failed: HTTP ${res.statusCode}\n${res.body}');
//       }
//
//       final decoded = safeJsonDecode(res.body);
//
//       List<dynamic> rawList = [];
//       if (decoded is List) {
//         rawList = decoded;
//       } else if (decoded is Map<String, dynamic>) {
//         if (decoded['items'] is List) rawList = decoded['items'] as List;
//         if (decoded['ITEMS'] is List) rawList = decoded['ITEMS'] as List;
//       }
//
//       final list = rawList
//           .where((e) => e is Map)
//           .map((e) => ItemOrgModel.fromJson(Map<String, dynamic>.from(e as Map)))
//           .where((e) => e.organizationId != 0 && e.inventoryItemId != 0)
//           .toList();
//
//       setState(() {
//         _depotList = list;
//       });
//     } catch (e) {
//       setState(() {
//         _depotError = e.toString();
//         _depotList = [];
//         _selectedDepot = null;
//       });
//     } finally {
//       if (mounted) setState(() => _isLoadingDepot = false);
//     }
//   }
//
//   final List<String> _stockTypeList = ['Inventory', 'production'];
//
//   bool get _isCreateButtonEnabled {
//     if (_selectedDepot == null || _selectedStockType == null) return false;
//     if (_quantityController.text.trim().isEmpty) return false;
//
//     if (_selectedStockType?.toLowerCase() == 'production') {
//       return _batchNoController.text.trim().isNotEmpty;
//     }
//     return true;
//   }
//
//   bool _isCreatingSample = false;
//
//   /// ✅ POST (your curl অনুযায়ী p_out_sample_id=null&p_out_sample_no=null)
//   Future<String> _hitCreateSampleApi({
//     required String sampleQty,
//     required String uom,
//     required int samplerId,
//     required int organizationId,
//     required int inventoryItemId,
//     required int pUser,
//   }) async {
//     const base = 'https://ego.rflgroupbd.com:8077/ords/rpro/QC/create_sample';
//
//     final query = <String>[
//       'p_sample_qty=${Uri.encodeQueryComponent(sampleQty)}',
//       'p_sample_qty_uom=${Uri.encodeQueryComponent(uom)}',
//       'p_sampler_id=${Uri.encodeQueryComponent(samplerId.toString())}',
//       'p_organization_id=${Uri.encodeQueryComponent(organizationId.toString())}',
//       'p_inventory_item_id=${Uri.encodeQueryComponent(inventoryItemId.toString())}',
//       'P_USER=${Uri.encodeQueryComponent(pUser.toString())}',
//       'p_out_sample_id=null',
//       'p_out_sample_no=null',
//     ].join('&');
//
//     final uri = Uri.parse('$base?$query');
//
//     final req = http.Request('POST', uri);
//     req.headers['Accept'] = 'application/json';
//
//     final streamed = await req.send();
//     final body = await streamed.stream.bytesToString();
//
//     if (streamed.statusCode != 200) {
//       throw Exception('create_sample POST failed: HTTP ${streamed.statusCode}\n$body');
//     }
//
//     return body;
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//     context.read<TestListBloc>().add(GetTestList());
//
//     _batchNoController = TextEditingController();
//     _quantityController = TextEditingController();
//     _batchNoFocusNode = FocusNode();
//     _quantityFocusNode = FocusNode();
//
//     _batchNoController.addListener(() => setState(() {}));
//     _quantityController.addListener(() => setState(() {}));
//   }
//
//   @override
//   void dispose() {
//     controller?.dispose();
//     _batchNoController.dispose();
//     _quantityController.dispose();
//     _batchNoFocusNode.dispose();
//     _quantityFocusNode.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: false,
//       appBar: CommonAppBar(appBartitle: widget.fromName),
//       body: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 15),
//         margin: const EdgeInsets.fromLTRB(0, 8, 0, 50),
//         child: Column(
//           children: [
//             const SizedBox(height: 10),
//             ReadQrWidget(
//               qrType: "Item QR",
//               onPressed: () async {
//                 final raw = await buildScanner(context, controller);
//                 if (!context.mounted) return;
//
//                 context.read<ItemQrCubit>().setItemData(itemQrData: raw);
//
//                 // ✅ QR state থেকে itemName নিয়ে item_code বের করে GET hit
//                 final st = context.read<ItemQrCubit>().state;
//                 if (st is ItemQrDataLoaded) {
//                   final itemName = st.userBatchQrData.itemname;
//                   final itemCode = _extractItemCodeFromItemName(itemName);
//
//                   if (itemCode != null && itemCode.isNotEmpty) {
//                     if (_lastItemCode != itemCode) {
//                       _lastItemCode = itemCode;
//                       await _fetchOrgListByItemCode(itemCode);
//                     }
//                   } else {
//                     setState(() {
//                       _depotError = 'Item code not found from item name: $itemName';
//                       _depotList = [];
//                       _selectedDepot = null;
//                     });
//                   }
//                 }
//               },
//             ),
//
//             const SizedBox(height: 8),
//
//             BlocBuilder<ItemQrCubit, ItemQrState>(
//               builder: (context, state) {
//                 if (state is ItemQrInitial) return const SizedBox.shrink();
//
//                 if (state is ItemQrDataError) {
//                   return Text(
//                     'Invalid QR / Parse error',
//                     style: textTheme.bodyMedium!.copyWith(
//                       color: Colors.red,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   );
//                 }
//
//                 if (state is ItemQrDataLoaded) {
//                   final data = state.userBatchQrData;
//                   return Container(
//                     width: double.infinity,
//                     padding: const EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       color: Colors.blueAccent.shade100,
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           data.itemname ?? '',
//                           style: textTheme.bodyMedium!.copyWith(
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text('Good Qty : ${data.goodQty ?? 0}'),
//                         Text('Lot No : ${data.lotno ?? ""}'),
//                       ],
//                     ),
//                   );
//                 }
//
//                 return const SizedBox.shrink();
//               },
//             ),
//
//             const SizedBox(height: 5),
//
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.all(10),
//               decoration: BoxDecoration(
//                 color: Colors.grey.shade200,
//                 borderRadius: BorderRadius.circular(8),
//                 border: Border.all(color: Colors.grey.shade400),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     "Sample Info",
//                     style: textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
//                   ),
//                   const SizedBox(height: 10),
//
//                   if (_depotError != null) ...[
//                     Text(_depotError!, style: textTheme.bodyMedium!.copyWith(color: Colors.red)),
//                     const SizedBox(height: 8),
//                   ],
//
//                   /// ✅ Dropdown এখন _depotList (item_code response) দেখাবে
//                   DropdownButtonFormField<ItemOrgModel>(
//                     value: _selectedDepot,
//                     isExpanded: true,
//                     decoration: InputDecoration(
//                       labelText: _isLoadingDepot ? 'Loading Organization...' : 'Select Organization',
//                       border: const OutlineInputBorder(),
//                       isDense: true,
//                     ),
//                     items: _depotList
//                         .map(
//                           (d) => DropdownMenuItem<ItemOrgModel>(
//                         value: d,
//                         child: Text('${d.organizationCode} - ${d.organizationName}'),
//                       ),
//                     )
//                         .toList(),
//                     onChanged: _isLoadingDepot
//                         ? null
//                         : (value) {
//                       setState(() => _selectedDepot = value);
//                     },
//                   ),
//
//                   const SizedBox(height: 10),
//
//                   DropdownButtonFormField<String>(
//                     value: _selectedStockType,
//                     isExpanded: true,
//                     decoration: const InputDecoration(
//                       labelText: 'Select Stock Type',
//                       border: OutlineInputBorder(),
//                       isDense: true,
//                     ),
//                     items: _stockTypeList
//                         .map((st) => DropdownMenuItem<String>(value: st, child: Text(st)))
//                         .toList(),
//                     onChanged: (value) => setState(() => _selectedStockType = value),
//                   ),
//
//                   if (_selectedStockType?.toLowerCase() == 'production') ...[
//                     const SizedBox(height: 10),
//                     CommonTextFieldWidget(
//                       controller: _batchNoController,
//                       focusNode: _batchNoFocusNode,
//                       hintText: "Enter Batch Number",
//                     ),
//                   ],
//
//                   const SizedBox(height: 12),
//
//                   CommonTextFieldWidget(
//                     controller: _quantityController,
//                     focusNode: _quantityFocusNode,
//                     hintText: "Enter Quantity",
//                   ),
//
//                   const SizedBox(height: 12),
//
//                   SizedBox(
//                     width: double.infinity,
//                     child: ElevatedButton(
//                       onPressed: (_isCreateButtonEnabled && !_isCreatingSample)
//                           ? () async {
//                         final qrState = context.read<ItemQrCubit>().state;
//                         if (qrState is! ItemQrDataLoaded) return;
//
//                         if (_selectedDepot == null) return;
//
//                         setState(() => _isCreatingSample = true);
//
//                         try {
//                           final data = qrState.userBatchQrData;
//                           final itemName = data.itemname;
//                           final lotNo = data.lotno?.toString();
//
//                           // ✅ inventoryItemId এখন dropdown(selected org) থেকে আসবে
//                           final selected = _selectedDepot!;
//
//                           await _hitCreateSampleApi(
//                             sampleQty: _quantityController.text.trim(),
//                             uom: "PCS",
//                             samplerId: 27236,
//                             organizationId: selected.organizationId,
//                             inventoryItemId: selected.inventoryItemId,
//                             pUser: int.parse(loggedUser.userId),
//                           );
//
//                           final orgText = '${selected.organizationCode} - ${selected.organizationName}';
//
//                           final sample = SampleInfo(
//                             organization: orgText,
//                             stockType: _selectedStockType!,
//                             batchNo: _selectedStockType?.toLowerCase() == 'production'
//                                 ? _batchNoController.text.trim()
//                                 : null,
//                             quantity: _quantityController.text.trim(),
//                             itemName: itemName,
//                             lotNo: lotNo,
//                           );
//
//                           setState(() => _samples.add(sample));
//
//                           _batchNoController.clear();
//                           _quantityController.clear();
//                         } catch (e) {
//                           // চাইলে showToast(e.toString());
//                         } finally {
//                           if (mounted) setState(() => _isCreatingSample = false);
//                         }
//                       }
//                           : null,
//                       style: ButtonStyle(
//                         foregroundColor: MaterialStateProperty.resolveWith<Color>(
//                               (states) => Colors.black,
//                         ),
//                       ),
//                       child: _isCreatingSample
//                           ? const SizedBox(
//                         height: 18,
//                         width: 18,
//                         child: CircularProgressIndicator(strokeWidth: 2),
//                       )
//                           : const Text('Create'),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             Expanded(
//               child: _samples.isEmpty
//                   ? const SizedBox.shrink()
//                   : ListView.separated(
//                 itemCount: _samples.length,
//                 separatorBuilder: (_, __) => const SizedBox(height: 8),
//                 itemBuilder: (context, index) {
//                   final sample = _samples[index];
//                   return Container(
//                     padding: const EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(8),
//                       border: Border.all(color: Colors.grey.shade300),
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           "${sample.itemName}",
//                           style: textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
//                         ),
//                         const SizedBox(height: 2),
//                         Text(
//                           "Lot No: ${sample.lotNo}",
//                           style: textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
//                         ),
//                         const SizedBox(height: 2),
//                         Text(
//                           "Org: ${sample.organization}",
//                           style: textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
//                         ),
//                         const SizedBox(height: 2),
//                         Text("Stock Type: ${sample.stockType}"),
//                         if (sample.batchNo != null && sample.batchNo!.isNotEmpty)
//                           Text("Batch No: ${sample.batchNo}"),
//                         Text("Quantity: ${sample.quantity}"),
//                       ],
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// /// নিচের অংশ (QcItemWidget etc.) আপনার মতোই থাকবে
// class QcItemWidget extends StatelessWidget {
//   const QcItemWidget({super.key, required this.index, required this.testItem});
//   final int index;
//   final TestList testItem;
//
//   @override
//   Widget build(BuildContext context) {
//     return QcItemWidgetContent(index: index, testItem: testItem);
//   }
// }
//
// class QcItemWidgetContent extends StatefulWidget {
//   const QcItemWidgetContent({
//     super.key,
//     required this.index,
//     required this.testItem,
//   });
//
//   final int index;
//   final TestList testItem;
//
//   @override
//   State<QcItemWidgetContent> createState() => _QcItemWidgetContentState();
// }
//
// class _QcItemWidgetContentState extends State<QcItemWidgetContent> {
//   late TextEditingController addCommentController;
//   late FocusNode addCommentFocusNode;
//   TestParam? _selectedParams;
//
//   @override
//   void initState() {
//     addCommentController = TextEditingController();
//     addCommentFocusNode = FocusNode();
//     super.initState();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(10),
//       child: Dismissible(
//         key: Key(widget.index.toString()),
//         direction: _selectedParams != null ? DismissDirection.startToEnd : DismissDirection.none,
//         dismissThresholds: const {DismissDirection.startToEnd: 0.8},
//         confirmDismiss: (direction) async {
//           return await showDialog<bool>(
//             context: context,
//             builder: (BuildContext context) {
//               return AlertDialog(
//                 title: const Text("Are You Sure"),
//                 actions: <Widget>[
//                   TextButton(
//                     child: const Text("Cancel"),
//                     onPressed: () => Navigator.pop(context, false),
//                   ),
//                   TextButton(
//                     child: const Text("OK"),
//                     onPressed: () => Navigator.pop(context, true),
//                   ),
//                 ],
//               );
//             },
//           ) ??
//               false;
//         },
//         onDismissed: (direction) {},
//         background: Container(
//           decoration: BoxDecoration(color: Colors.green.shade400),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.start,
//             children: [
//               const SizedBox(width: 10),
//               Icon(Icons.save, color: appTheme.white),
//             ],
//           ),
//         ),
//         child: Container(
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.centerLeft,
//               end: Alignment.centerRight,
//               colors: [Colors.pink.shade800, Colors.pink.shade800],
//             ),
//           ),
//           child: Container(
//             color: appTheme.white,
//             child: Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(color: appTheme.primary.withOpacity(0.95)),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     "${widget.testItem.testName}",
//                     style: textTheme.bodyMedium!.copyWith(color: appTheme.white),
//                   ),
//                   Text(
//                     "Remarks- ${widget.testItem.remarks}",
//                     style: textTheme.bodyMedium!.copyWith(color: appTheme.white),
//                   ),
//                   const SizedBox(height: 5),
//                   CommonDropdownButton<TestParam>(
//                     value: _selectedParams,
//                     onChanged: (value) => setState(() => _selectedParams = value),
//                     hintText: "Change Quality",
//                     items: widget.testItem.testParams,
//                   ),
//                   const SizedBox(height: 16),
//                   CommonTextFieldWidget(
//                     controller: addCommentController,
//                     focusNode: addCommentFocusNode,
//                     hintText: "Add Comment",
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }















import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:pran_rfl_erp/app_data/models/test_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_drop_down_button_widget.dart';
import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/healper_functions.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_24_screen/bloc/test_list_bloc.dart';

import '../../../../config/app_config.dart';
import 'model/item_org_list_response.dart';

// ✅ AppConfig (path ঠিক করো)
// import 'package:pran_rfl_erp/core/config/app_config.dart';

// ✅ response model (path ঠিক করো)
// import 'item_org_list_response.dart';

class OpmC24Screen extends StatelessWidget {
  const OpmC24Screen({super.key, required this.fromName});
  static const String routeName = "OPM-C-24-SCREEN";
  static const String routePath = "/OPM-C-24-SCREEN";
  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ItemQrCubit()),
        BlocProvider(create: (context) => TestListBloc(getService())),
      ],
      child: OpmC24ScreenBody(fromName: fromName),
    );
  }
}

class SampleInfo {
  final String organization;
  final String stockType;
  final String? batchNo;
  final String quantity;

  final String? itemName;
  final String? lotNo;

  SampleInfo({
    required this.organization,
    required this.stockType,
    this.batchNo,
    required this.quantity,
    this.itemName,
    this.lotNo,
  });
}

class OpmC24ScreenBody extends StatefulWidget {
  const OpmC24ScreenBody({super.key, required this.fromName});
  final String fromName;

  @override
  State<OpmC24ScreenBody> createState() => _OpmC24ScreenBodyState();
}

class _OpmC24ScreenBodyState extends State<OpmC24ScreenBody> {
  late UserInfoModel loggedUser;

  late final MobileScannerController controller;

  String? _selectedStockType;
  late TextEditingController _batchNoController;
  late TextEditingController _quantityController;
  late FocusNode _batchNoFocusNode;
  late FocusNode _quantityFocusNode;
  final List<SampleInfo> _samples = [];

  // ✅ org dropdown now comes from item_code GET API
  ItemOrgModel? _selectedDepot;
  List<ItemOrgModel> _depotList = [];
  bool _isLoadingDepot = false;
  String? _depotError;

  // ✅ last scanned item_code
  String? _lastItemCode;

  final List<String> _stockTypeList = ['Inventory', 'production'];

  bool _isCreatingSample = false;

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

  String? _extractItemCodeFromItemName(String? itemName) {
    if (itemName == null) return null;
    // itemName থেকে প্রথম সংখ্যা বের করবে (e.g. "837793 - XXX")
    final m = RegExp(r'\d+').firstMatch(itemName);
    return m?.group(0);
  }

  int _safeInt(dynamic v, {int fallback = 0}) {
    return int.tryParse(v?.toString() ?? '') ?? fallback;
  }

  // ✅ item_code দিয়ে org list fetch (GET)
  Future<void> _fetchOrgListByItemCode(String itemCode) async {
    setState(() {
      _isLoadingDepot = true;
      _depotError = null;
      _depotList = [];
      _selectedDepot = null;
    });

    try {
      final uri = _u(
        '/ords/rpro/QC/create_sample',
        query: {'item_code': itemCode},
      );

      final res = await http.get(uri, headers: const {'Accept': 'application/json'});

      if (res.statusCode != 200) {
        throw Exception('create_sample(item_code) failed: HTTP ${res.statusCode}\n${res.body}');
      }

      final model = ItemOrgListResponse.fromRawJson(res.body);

      setState(() {
        _depotList = model.items;
      });
    } catch (e) {
      setState(() {
        _depotError = e.toString();
        _depotList = [];
        _selectedDepot = null;
      });
    } finally {
      if (mounted) setState(() => _isLoadingDepot = false);
    }
  }

  bool get _isCreateButtonEnabled {
    if (_selectedDepot == null || _selectedStockType == null) return false;
    if (_quantityController.text.trim().isEmpty) return false;

    if (_selectedStockType?.toLowerCase() == 'production') {
      return _batchNoController.text.trim().isNotEmpty;
    }
    return true;
  }

  // ✅ POST create_sample (baseUrl + query builder)
  Future<String> _hitCreateSampleApi({
    required String sampleQty,
    required String uom,
    required int samplerId,
    required int organizationId,
    required int inventoryItemId,
    required int pUser,
  }) async {
    final uri = _u(
      '/ords/rpro/QC/create_sample',
      query: {
        'p_sample_qty': sampleQty,
        'p_sample_qty_uom': uom,
        'p_sampler_id': samplerId,
        'p_organization_id': organizationId,
        'p_inventory_item_id': inventoryItemId,
        'P_USER': pUser,
        'p_out_sample_id': 'null',
        'p_out_sample_no': 'null',
      },
    );

    final req = http.Request('POST', uri);
    req.headers['Accept'] = 'application/json';

    final streamed = await req.send();
    final body = await streamed.stream.bytesToString();

    if (streamed.statusCode != 200) {
      throw Exception('create_sample POST failed: HTTP ${streamed.statusCode}\n$body');
    }

    return body;
  }

  @override
  void initState() {
    super.initState();

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    context.read<TestListBloc>().add(GetTestList());

    controller = MobileScannerController();

    // ✅ get AppConfig from DI
    try {
      _config = getService<AppConfig>();
    } catch (e) {
      debugPrint("⚠️ AppConfig DI missing, fallback RFL. Error: $e");
      _config = AppConfigImplRfl.instance;
    }
    _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');

    _batchNoController = TextEditingController();
    _quantityController = TextEditingController();
    _batchNoFocusNode = FocusNode();
    _quantityFocusNode = FocusNode();

    _batchNoController.addListener(() => setState(() {}));
    _quantityController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    controller.dispose();
    _batchNoController.dispose();
    _quantityController.dispose();
    _batchNoFocusNode.dispose();
    _quantityFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppBar(appBartitle: "opm24"+widget.fromName),
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        margin: const EdgeInsets.fromLTRB(0, 8, 0, 50),
        child: Column(
          children: [
            const SizedBox(height: 10),

            ReadQrWidget(
              qrType: "Item QR",
              onPressed: () async {
                final raw = await buildScanner(context, controller);
                if (!context.mounted) return;

                context.read<ItemQrCubit>().setItemData(itemQrData: raw);

                // ✅ QR state থেকে itemName নিয়ে item_code বের করে GET hit
                final st = context.read<ItemQrCubit>().state;
                if (st is ItemQrDataLoaded) {
                  final itemName = st.userBatchQrData.itemname;
                  final itemCode = _extractItemCodeFromItemName(itemName);

                  if (itemCode != null && itemCode.isNotEmpty) {
                    if (_lastItemCode != itemCode) {
                      _lastItemCode = itemCode;
                      await _fetchOrgListByItemCode(itemCode);
                    }
                  } else {
                    setState(() {
                      _depotError = 'Item code not found from item name: $itemName';
                      _depotList = [];
                      _selectedDepot = null;
                    });
                  }
                }
              },
            ),

            const SizedBox(height: 8),

            BlocBuilder<ItemQrCubit, ItemQrState>(
              builder: (context, state) {
                if (state is ItemQrInitial) return const SizedBox.shrink();

                if (state is ItemQrDataError) {
                  return Text(
                    'Invalid QR / Parse error',
                    style: textTheme.bodyMedium!.copyWith(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }

                if (state is ItemQrDataLoaded) {
                  final data = state.userBatchQrData;
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blueAccent.shade100,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.itemname ?? '',
                          style: textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text('Good Qty : ${data.goodQty ?? 0}'),
                        Text('Lot No : ${data.lotno ?? ""}'),
                      ],
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),

            const SizedBox(height: 5),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Sample Info",
                    style: textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),

                  if (_depotError != null) ...[
                    Text(_depotError!, style: textTheme.bodyMedium!.copyWith(color: Colors.red)),
                    const SizedBox(height: 8),
                  ],

                  /// ✅ Dropdown এখন _depotList (model response) দেখাবে
                  DropdownButtonFormField<ItemOrgModel>(
                    value: _selectedDepot,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: _isLoadingDepot ? 'Loading Organization...' : 'Select Organization',
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: _depotList
                        .map((d) => DropdownMenuItem<ItemOrgModel>(
                      value: d,
                      child: Text('${d.organizationCode} - ${d.organizationName}'),
                    ))
                        .toList(),
                    onChanged: _isLoadingDepot ? null : (value) => setState(() => _selectedDepot = value),
                  ),

                  const SizedBox(height: 10),

                  DropdownButtonFormField<String>(
                    value: _selectedStockType,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Select Stock Type',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: _stockTypeList
                        .map((st) => DropdownMenuItem<String>(value: st, child: Text(st)))
                        .toList(),
                    onChanged: (value) => setState(() => _selectedStockType = value),
                  ),

                  if (_selectedStockType?.toLowerCase() == 'production') ...[
                    const SizedBox(height: 10),
                    CommonTextFieldWidget(
                      controller: _batchNoController,
                      focusNode: _batchNoFocusNode,
                      hintText: "Enter Batch Number",
                    ),
                  ],

                  const SizedBox(height: 12),

                  CommonTextFieldWidget(
                    controller: _quantityController,
                    focusNode: _quantityFocusNode,
                    hintText: "Enter Quantity",
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: (_isCreateButtonEnabled && !_isCreatingSample)
                          ? () async {
                        final qrState = context.read<ItemQrCubit>().state;
                        if (qrState is! ItemQrDataLoaded) return;
                        if (_selectedDepot == null) return;

                        setState(() => _isCreatingSample = true);

                        try {
                          final data = qrState.userBatchQrData;
                          final selected = _selectedDepot!;

                          final int userId = _safeInt(loggedUser.userId, fallback: 0);
                          if (userId <= 0) {
                            throw Exception("Invalid userId: ${loggedUser.userId}");
                          }

                          await _hitCreateSampleApi(
                            sampleQty: _quantityController.text.trim(),
                            uom: "PCS",
                            samplerId: 27236,
                            organizationId: selected.organizationId,
                            inventoryItemId: selected.inventoryItemId,
                            pUser: userId,
                          );

                          final orgText = '${selected.organizationCode} - ${selected.organizationName}';

                          final sample = SampleInfo(
                            organization: orgText,
                            stockType: _selectedStockType!,
                            batchNo: _selectedStockType?.toLowerCase() == 'production'
                                ? _batchNoController.text.trim()
                                : null,
                            quantity: _quantityController.text.trim(),
                            itemName: data.itemname,
                            lotNo: data.lotno?.toString(),
                          );

                          setState(() => _samples.add(sample));

                          _batchNoController.clear();
                          _quantityController.clear();

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Sample Created Successfully")),
                          );
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Create failed: $e"), backgroundColor: Colors.red),
                          );
                        } finally {
                          if (mounted) setState(() => _isCreatingSample = false);
                        }
                      }
                          : null,
                      style: ButtonStyle(
                        foregroundColor: MaterialStateProperty.resolveWith<Color>((states) => Colors.black),
                      ),
                      child: _isCreatingSample
                          ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Create'),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: _samples.isEmpty
                  ? const SizedBox.shrink()
                  : ListView.separated(
                itemCount: _samples.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final sample = _samples[index];
                  return Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${sample.itemName}",
                          style: textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Lot No: ${sample.lotNo}",
                          style: textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Org: ${sample.organization}",
                          style: textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text("Stock Type: ${sample.stockType}"),
                        if (sample.batchNo != null && sample.batchNo!.isNotEmpty) Text("Batch No: ${sample.batchNo}"),
                        Text("Quantity: ${sample.quantity}"),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// নিচের অংশ (QcItemWidget etc.) আগের মতোই থাকবে
class QcItemWidget extends StatelessWidget {
  const QcItemWidget({super.key, required this.index, required this.testItem});
  final int index;
  final TestList testItem;

  @override
  Widget build(BuildContext context) {
    return QcItemWidgetContent(index: index, testItem: testItem);
  }
}

class QcItemWidgetContent extends StatefulWidget {
  const QcItemWidgetContent({super.key, required this.index, required this.testItem});
  final int index;
  final TestList testItem;

  @override
  State<QcItemWidgetContent> createState() => _QcItemWidgetContentState();
}

class _QcItemWidgetContentState extends State<QcItemWidgetContent> {
  late TextEditingController addCommentController;
  late FocusNode addCommentFocusNode;
  TestParam? _selectedParams;

  @override
  void initState() {
    addCommentController = TextEditingController();
    addCommentFocusNode = FocusNode();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Dismissible(
        key: Key(widget.index.toString()),
        direction: _selectedParams != null ? DismissDirection.startToEnd : DismissDirection.none,
        dismissThresholds: const {DismissDirection.startToEnd: 0.8},
        confirmDismiss: (direction) async {
          return await showDialog<bool>(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: const Text("Are You Sure"),
                actions: <Widget>[
                  TextButton(
                    child: const Text("Cancel"),
                    onPressed: () => Navigator.pop(context, false),
                  ),
                  TextButton(
                    child: const Text("OK"),
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ],
              );
            },
          ) ??
              false;
        },
        onDismissed: (direction) {},
        background: Container(
          decoration: BoxDecoration(color: Colors.green.shade400),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(width: 10),
              Icon(Icons.save, color: appTheme.white),
            ],
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Colors.pink.shade800, Colors.pink.shade800],
            ),
          ),
          child: Container(
            color: appTheme.white,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: appTheme.primary.withOpacity(0.95)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${widget.testItem.testName}",
                    style: textTheme.bodyMedium!.copyWith(color: appTheme.white),
                  ),
                  Text(
                    "Remarks- ${widget.testItem.remarks}",
                    style: textTheme.bodyMedium!.copyWith(color: appTheme.white),
                  ),
                  const SizedBox(height: 5),
                  CommonDropdownButton<TestParam>(
                    value: _selectedParams,
                    onChanged: (value) => setState(() => _selectedParams = value),
                    hintText: "Change Quality",
                    items: widget.testItem.testParams,
                  ),
                  const SizedBox(height: 16),
                  CommonTextFieldWidget(
                    controller: addCommentController,
                    focusNode: addCommentFocusNode,
                    hintText: "Add Comment",
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}







