// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
//
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/config/app_config.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_49_screen/opm_c_49_screen.dart';
//
// class OpmC46Screen extends StatelessWidget {
//   const OpmC46Screen({
//     super.key,
//     required this.fromName,
//     this.initialBatchNo,
//   });
//
//   static const String routeName = "OPM-C-46-SCREEN";
//   static const String routePath = "/OPM-C-46-SCREEN";
//
//   final String fromName;
//   // Optional: Dashboard and other existing routes can still pass only fromName.
//   final String? initialBatchNo;
//
//   @override
//   Widget build(BuildContext context) {
//     return _OpmC46Body(
//       fromName: fromName,
//       initialBatchNo: initialBatchNo,
//     );
//   }
// }
//
// class _OpmC46Body extends StatefulWidget {
//   const _OpmC46Body({
//     required this.fromName,
//     this.initialBatchNo,
//   });
//
//   final String fromName;
//   final String? initialBatchNo;
//
//   @override
//   State<_OpmC46Body> createState() => _OpmC46BodyState();
// }
//
// class _OpmC46BodyState extends State<_OpmC46Body> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   final TextEditingController _searchController = TextEditingController();
//
//   late UserInfoModel loggedUser;
//
//   late final AppConfig _config;
//   late final String _baseUrl;
//
//   bool _isLoading = false;
//   bool _isReleasingBatch = false;
//
//   String? _errorMessage;
//
//   List<PendingBatchModel> _pendingBatchList = [];
//   List<PendingBatchModel> _filteredPendingBatchList = [];
//
//   @override
//   void initState() {
//     super.initState();
//
//     _config = getService<AppConfig>();
//     _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');
//
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//
//     // Set the initial search before fetching pending batches. The existing
//     // _getPendingBatchList() applies this query to the API response list.
//     // Dashboard opens this screen without initialBatchNo: search stays empty.
//     _searchController.text = widget.initialBatchNo?.trim() ?? '';
//     _searchController.addListener(_onSearchChanged);
//
//     _getPendingBatchList();
//   }
//
//   @override
//   void dispose() {
//     _searchController.removeListener(_onSearchChanged);
//     _searchController.dispose();
//
//     super.dispose();
//   }
//
//   Uri _u(String path, {Map<String, dynamic>? query}) {
//     final String safePath = path.startsWith('/') ? path : '/$path';
//     final Uri uri = Uri.parse("$_baseUrl$safePath");
//
//     if (query == null) return uri;
//
//     return uri.replace(
//       queryParameters: query.map(
//             (key, value) => MapEntry(key, value.toString()),
//       ),
//     );
//   }
//
//   Uri _getBatchReleaseGetUri() {
//     return _u(
//       '/ords/rpro/opm/batch/BatchRelease',
//       query: {
//         "P_USER_NAME": loggedUser.userId.toString(),
//       },
//     );
//   }
//
//   Uri _getBatchReleasePostUri(PendingBatchModel data) {
//     return _u(
//       '/ords/rpro/opm/batch/BatchRelease',
//       query: {
//         "p_user_name": loggedUser.userId.toString(),
//         "p_org_code": data.organizationCode,
//         "p_batchstep_no": data.batchStepNo?.toString() ?? "",
//         "p_batch_no": data.batchNo,
//       },
//     );
//   }
//
//   void _onSearchChanged() {
//     final query = _searchController.text.trim().toLowerCase();
//
//     final filteredList = _getFilteredList(
//       list: _pendingBatchList,
//       query: query,
//     );
//
//     setState(() {
//       _filteredPendingBatchList = filteredList;
//     });
//   }
//
//   List<PendingBatchModel> _getFilteredList({
//     required List<PendingBatchModel> list,
//     required String query,
//   }) {
//     if (query.isEmpty) {
//       return List<PendingBatchModel>.from(list);
//     }
//
//     return list.where((data) {
//       final batchNo = data.batchNo.toLowerCase();
//       final itemCode = data.itemCode.toLowerCase();
//       final jobOrderNo = data.jobOrderNo.toLowerCase();
//
//       return batchNo.contains(query) ||
//           itemCode.contains(query) ||
//           jobOrderNo.contains(query);
//     }).toList();
//   }
//
//
//   // ---------------------------------------------------------------------------
//   // READ-ONLY BATCH MATERIALS: GET /batch/batch_update?ptype=MATERIAL
//   // ---------------------------------------------------------------------------
//   Future<List<Map<String, dynamic>>> _fetchBatchMaterials(
//       PendingBatchModel batch,
//       ) async {
//     final int? organizationId = batch.organizationId;
//     final String batchNo = batch.batchNo.trim();
//     if (organizationId == null || batchNo.isEmpty || batchNo == '-') {
//       throw Exception('Organization ID or Batch No is missing for this batch.');
//     }
//
//     // Every row uses its own organization and batch; do not use a global
//     // organization/batch selection or the currently applied search filter.
//     final uri = _u(
//       '/ords/rpro/batch/batch_update',
//       query: {
//         'p_organization_id': organizationId,
//         'p_batch_no': batchNo,
//         'ptype': 'MATERIAL',
//       },
//     );
//
//     debugPrint('OPM-C-46 MATERIAL GET: $uri');
//     final response = await http.get(
//       uri,
//       headers: const {'Accept': 'application/json'},
//     ).timeout(const Duration(seconds: 30));
//
//     if (response.statusCode < 200 || response.statusCode >= 300) {
//       throw Exception('Unable to load batch materials (HTTP ${response.statusCode}).');
//     }
//
//     final dynamic decoded = jsonDecode(response.body);
//     if (decoded is! Map) {
//       throw Exception('Invalid materials API response.');
//     }
//     final Map<String, dynamic> data = Map<String, dynamic>.from(decoded);
//     final int? apiStatus = int.tryParse(data['status_code']?.toString() ?? '');
//     final String returnStatus =
//     (data['return_status']?.toString() ?? '').trim().toUpperCase();
//
//     if ((apiStatus != null && apiStatus != 200) ||
//         (returnStatus.isNotEmpty && returnStatus != 'S')) {
//       throw Exception(
//         (data['message'] ?? data['error_message'] ?? 'Unable to load materials.')
//             .toString(),
//       );
//     }
//
//     final dynamic rawMaterials = data['materials'];
//     if (rawMaterials is! List) {
//       throw Exception('The materials list is missing from the API response.');
//     }
//
//     return rawMaterials
//         .whereType<Map>()
//         .map((row) => Map<String, dynamic>.from(row))
//         .toList();
//   }
//
//   int? _materialLineType(Map<String, dynamic> row) {
//     final dynamic value = row['line_type'] ?? row['LINE_TYPE'];
//     if (value is num) return value.toInt();
//     return int.tryParse(value?.toString() ?? '');
//   }
//
//   String _materialText(Map<String, dynamic> row, String key) {
//     final dynamic value = row[key] ?? row[key.toUpperCase()];
//     final String text = value?.toString().trim() ?? '';
//     return text.isEmpty ? '-' : text;
//   }
//
//   Widget _readOnlyMaterialField(String title, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(top: 6),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 108,
//             child: Text(
//               '$title:',
//               style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
//             ),
//           ),
//           Expanded(
//             child: Text(
//               value,
//               style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _readOnlyMaterialList(
//       List<Map<String, dynamic>> items, {
//         required String emptyMessage,
//       }) {
//     if (items.isEmpty) {
//       return Center(
//         child: Text(emptyMessage, style: const TextStyle(color: Colors.grey)),
//       );
//     }
//
//     return ListView.separated(
//       padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
//       itemCount: items.length,
//       separatorBuilder: (_, __) => const SizedBox(height: 8),
//       itemBuilder: (context, index) {
//         final row = items[index];
//         final String code = _materialText(row, 'item_code');
//         final String description = _materialText(row, 'item_description') == '-'
//             ? _materialText(row, 'item_name')
//             : _materialText(row, 'item_description');
//         final String uom = _materialText(row, 'uom');
//         final String primaryUom = _materialText(row, 'primary_uom');
//         final String planQty = _materialText(row, 'plan_qty');
//         final String actualQty = _materialText(row, 'actual_qty');
//         final String currentStock = _materialText(row, 'current_stock');
//         final String costAllocation = _materialText(row, 'cost_alloc');
//         String withUnit(String amount, String unit) =>
//             unit == '-' ? amount : '$amount $unit';
//
//         return Card(
//           elevation: 0,
//           margin: EdgeInsets.zero,
//           color: Theme.of(context).colorScheme.surface,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//             side: BorderSide(color: Colors.grey.shade300),
//           ),
//           child: Padding(
//             padding: const EdgeInsets.all(12),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   '$code - $description',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w700,
//                     fontSize: 14,
//                   ),
//                 ),
//                 if (_materialText(row, 'line_no') != '-')
//                   _readOnlyMaterialField('Line No', _materialText(row, 'line_no')),
//                 _readOnlyMaterialField('Plan Qty', withUnit(planQty, uom)),
//                 _readOnlyMaterialField('Actual Qty', withUnit(actualQty, uom)),
//                 _readOnlyMaterialField(
//                   'Current Stock',
//                   withUnit(currentStock, primaryUom),
//                 ),
//                 if (costAllocation != '-')
//                   _readOnlyMaterialField('Cost Allocation', costAllocation),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   Future<void> _showBatchMaterialsSheet(PendingBatchModel batch) async {
//     Future<List<Map<String, dynamic>>> materialsFuture =
//     _fetchBatchMaterials(batch);
//
//     await showModalBottomSheet<void>(
//       context: context,
//       isScrollControlled: true,
//       useSafeArea: true,
//       showDragHandle: true,
//       backgroundColor: Theme.of(context).colorScheme.surface,
//       builder: (sheetContext) {
//         return StatefulBuilder(
//           builder: (context, setSheetState) {
//             return SizedBox(
//               height: MediaQuery.of(sheetContext).size.height * 0.82,
//               child: DefaultTabController(
//                 length: 2,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.stretch,
//                   children: [
//                     Padding(
//                       padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
//                       child: Row(
//                         children: [
//                           const Icon(Icons.inventory_2_outlined),
//                           const SizedBox(width: 10),
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 const Text(
//                                   'Batch Materials (View Only)',
//                                   style: TextStyle(
//                                     fontSize: 17,
//                                     fontWeight: FontWeight.w700,
//                                   ),
//                                 ),
//                                 Text(
//                                   'Batch: ${batch.batchNo}  •  Org: ${batch.organizationCode}',
//                                   style: TextStyle(
//                                     fontSize: 12,
//                                     color: Colors.grey.shade700,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           IconButton(
//                             tooltip: 'Close',
//                             onPressed: () => Navigator.of(sheetContext).pop(),
//                             icon: const Icon(Icons.close),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const TabBar(
//                       tabs: [
//                         Tab(text: 'Ingredients'),
//                         Tab(text: 'Products'),
//                       ],
//                     ),
//                     Expanded(
//                       child: FutureBuilder<List<Map<String, dynamic>>>(
//                         future: materialsFuture,
//                         builder: (context, snapshot) {
//                           if (snapshot.connectionState != ConnectionState.done) {
//                             return const Center(child: CircularProgressIndicator());
//                           }
//                           if (snapshot.hasError) {
//                             return Center(
//                               child: Padding(
//                                 padding: const EdgeInsets.all(20),
//                                 child: Column(
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     const Icon(Icons.error_outline,
//                                         color: Colors.red, size: 34),
//                                     const SizedBox(height: 10),
//                                     Text(
//                                       snapshot.error.toString().replaceFirst('Exception: ', ''),
//                                       textAlign: TextAlign.center,
//                                     ),
//                                     const SizedBox(height: 12),
//                                     ElevatedButton.icon(
//                                       onPressed: () => setSheetState(() {
//                                         materialsFuture = _fetchBatchMaterials(batch);
//                                       }),
//                                       icon: const Icon(Icons.refresh),
//                                       label: const Text('Retry'),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             );
//                           }
//                           final materials = snapshot.data ?? <Map<String, dynamic>>[];
//                           final ingredients = materials
//                               .where((row) => _materialLineType(row) == -1)
//                               .toList();
//                           final products = materials
//                               .where((row) => _materialLineType(row) == 1)
//                               .toList();
//
//                           return TabBarView(
//                             children: [
//                               _readOnlyMaterialList(
//                                 ingredients,
//                                 emptyMessage: 'No ingredients found for this batch.',
//                               ),
//                               _readOnlyMaterialList(
//                                 products,
//                                 emptyMessage: 'No products found for this batch.',
//                               ),
//                             ],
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
//   Future<void> _getPendingBatchList() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });
//
//     try {
//       final response = await http.get(
//         _getBatchReleaseGetUri(),
//         headers: const {
//           'Accept': 'application/json',
//         },
//       );
//
//       if (!mounted) return;
//
//       if (response.statusCode != 200) {
//         setState(() {
//           _errorMessage = "Server error: ${response.statusCode}";
//           _isLoading = false;
//         });
//         return;
//       }
//
//       final decodedData = jsonDecode(response.body);
//
//       if (decodedData is! Map<String, dynamic>) {
//         setState(() {
//           _errorMessage = "Invalid API response.";
//           _isLoading = false;
//         });
//         return;
//       }
//
//       final pendingBatchData = decodedData["Pending_batch"];
//
//       if (pendingBatchData is! List) {
//         setState(() {
//           _pendingBatchList = [];
//           _filteredPendingBatchList = [];
//           _isLoading = false;
//         });
//         return;
//       }
//
//       final list = pendingBatchData
//           .whereType<Map<String, dynamic>>()
//           .map((e) => PendingBatchModel.fromJson(e))
//           .toList();
//
//       final query = _searchController.text.trim().toLowerCase();
//
//       setState(() {
//         _pendingBatchList = list;
//         _filteredPendingBatchList = _getFilteredList(
//           list: list,
//           query: query,
//         );
//         _isLoading = false;
//       });
//     } catch (e) {
//       if (!mounted) return;
//
//       setState(() {
//         _errorMessage = "Something went wrong: $e";
//         _isLoading = false;
//       });
//     }
//   }
//
//   Future<bool> _showReleaseConfirmationDialog(PendingBatchModel data) async {
//     final result = await showDialog<bool>(
//       context: context,
//       barrierDismissible: false,
//       builder: (dialogContext) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(14),
//           ),
//           title: const Row(
//             children: [
//               Icon(Icons.warning_amber_rounded, color: Colors.orange),
//               SizedBox(width: 8),
//               Expanded(
//                 child: Text(
//                   "Confirm Batch Release",
//                   style: TextStyle(fontSize: 18),
//                 ),
//               ),
//             ],
//           ),
//           content: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 const Text(
//                   "Are you sure you want to release this batch?",
//                   style: TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 const SizedBox(height: 14),
//                 _dialogInfoRow("Batch No", data.batchNo),
//                 _dialogInfoRow("Org Code", data.organizationCode),
//                 _dialogInfoRow("Batch Step No", data.batchStepNoText),
//                 _dialogInfoRow("Item Code", data.itemCode),
//                 _dialogInfoRow("Job Order", data.jobOrderNo),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.pop(dialogContext, false);
//               },
//               child: const Text("Cancel"),
//             ),
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.green,
//                 foregroundColor: Colors.white,
//               ),
//               onPressed: () {
//                 Navigator.pop(dialogContext, true);
//               },
//               child: const Text("Confirm"),
//             ),
//           ],
//         );
//       },
//     );
//
//     return result ?? false;
//   }
//
//   Future<void> _releaseBatch(PendingBatchModel data) async {
//     if (_isReleasingBatch) return;
//
//     if (data.organizationCode == "-" ||
//         data.batchNo == "-" ||
//         data.batchStepNo == null) {
//       await _showReleaseApiResponseDialog(
//         isSuccess: false,
//         responseData: {
//           "status_code": "-",
//           "return_status": "E",
//           "error_message": "Invalid batch data.",
//           "api_user_name": loggedUser.userId.toString(),
//           "batch_no": data.batchNo,
//           "org_code": data.organizationCode,
//           "batchstep_no": data.batchStepNoText,
//         },
//       );
//       return;
//     }
//
//     setState(() {
//       _isReleasingBatch = true;
//     });
//
//     bool isSuccess = false;
//     Map<String, dynamic> responseData = {};
//
//     try {
//
//       debugPrint("++++++++++++++++++++++++++++${_getBatchReleasePostUri(data).toString()}+++++++++++++++++");
//       final response = await http.post(
//         _getBatchReleasePostUri(data),
//         headers: const {
//           'Accept': 'application/json',
//         },
//       );
//
//       if (!mounted) return;
//
//       try {
//         final decodedData = jsonDecode(response.body);
//
//         if (decodedData is Map<String, dynamic>) {
//           responseData = decodedData;
//         } else {
//           responseData = {
//             "status_code": response.statusCode,
//             "return_status": "E",
//             "error_message": "Invalid API response format.",
//             "api_user_name": loggedUser.userId.toString(),
//             "batch_no": data.batchNo,
//             "org_code": data.organizationCode,
//             "batchstep_no": data.batchStepNoText,
//           };
//         }
//       } catch (_) {
//         responseData = {
//           "status_code": response.statusCode,
//           "return_status": "E",
//           "error_message": response.body.isEmpty
//               ? "Empty response from server."
//               : response.body,
//           "api_user_name": loggedUser.userId.toString(),
//           "batch_no": data.batchNo,
//           "org_code": data.organizationCode,
//           "batchstep_no": data.batchStepNoText,
//         };
//       }
//
//       final apiStatusCode = responseData["status_code"]?.toString();
//       final returnStatus = responseData["return_status"]?.toString();
//
//       isSuccess = response.statusCode == 200 &&
//           apiStatusCode == "200" &&
//           returnStatus == "S";
//     } catch (e) {
//       responseData = {
//         "status_code": "-",
//         "return_status": "E",
//         "error_message": "Batch release failed: $e",
//         "api_user_name": loggedUser.userId.toString(),
//         "batch_no": data.batchNo,
//         "org_code": data.organizationCode,
//         "batchstep_no": data.batchStepNoText,
//       };
//       isSuccess = false;
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isReleasingBatch = false;
//         });
//       }
//     }
//
//     if (!mounted) return;
//
//     await _showReleaseApiResponseDialog(
//       isSuccess: isSuccess,
//       responseData: responseData,
//     );
//
//     if (!mounted) return;
//
//     if (isSuccess) {
//       // Navigate only after the successful API response dialog is dismissed.
//       // The destination owns all of its required BlocProviders.
//       await Navigator.of(context).push<void>(
//         MaterialPageRoute<void>(
//           builder: (_) => OpmC49Screen(
//             fromName: 'New Production(No Lot)',
//             initialOrganizationId: data.organizationId,
//             initialOrganizationCode: data.organizationCode,
//             initialBatchNo: (() {
//               final releasedNo = responseData['batch_no']?.toString().trim() ?? '';
//               return releasedNo.isNotEmpty && releasedNo != '-'
//                   ? releasedNo
//                   : data.batchNo;
//             })(),
//           ),
//         ),
//       );
//
//       // Refresh pending batches if the user returns to Batch Release.
//       if (!mounted) return;
//       await _getPendingBatchList();
//     }
//   }
//
//   Future<void> _showReleaseApiResponseDialog({
//     required bool isSuccess,
//     required Map<String, dynamic> responseData,
//   }) async {
//     final message = _getResponseMessage(responseData);
//
//     await showDialog<void>(
//       context: context,
//       barrierDismissible: false,
//       builder: (dialogContext) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(14),
//           ),
//           title: Row(
//             children: [
//               Icon(
//                 isSuccess ? Icons.check_circle_outline : Icons.error_outline,
//                 color: isSuccess ? Colors.green : Colors.red,
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: Text(
//                   isSuccess
//                       ? "Batch Release Successful"
//                       : "Batch Release Failed",
//                   style: const TextStyle(fontSize: 18),
//                 ),
//               ),
//             ],
//           ),
//           content: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Container(
//                   width: double.infinity,
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: isSuccess ? Colors.green.shade50 : Colors.red.shade50,
//                     borderRadius: BorderRadius.circular(10),
//                     border: Border.all(
//                       color: isSuccess
//                           ? Colors.green.shade100
//                           : Colors.red.shade100,
//                     ),
//                   ),
//                   child: Text(
//                     message,
//                     style: TextStyle(
//                       color: isSuccess
//                           ? Colors.green.shade900
//                           : Colors.red.shade900,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 14),
//                 _dialogInfoRow(
//                   "Status Code",
//                   responseData["status_code"]?.toString() ?? "-",
//                 ),
//                 _dialogInfoRow(
//                   "Return Status",
//                   responseData["return_status"]?.toString() ?? "-",
//                 ),
//                 _dialogInfoRow(
//                   "API User",
//                   responseData["api_user_name"]?.toString() ?? "-",
//                 ),
//                 _dialogInfoRow(
//                   "EBS User",
//                   responseData["ebs_user_name"]?.toString() ?? "-",
//                 ),
//                 _dialogInfoRow(
//                   "EBS User ID",
//                   responseData["ebs_user_id"]?.toString() ?? "-",
//                 ),
//                 _dialogInfoRow(
//                   "Batch No",
//                   responseData["batch_no"]?.toString() ?? "-",
//                 ),
//                 _dialogInfoRow(
//                   "Org Code",
//                   responseData["org_code"]?.toString() ?? "-",
//                 ),
//                 _dialogInfoRow(
//                   "Batch Step No",
//                   responseData["batchstep_no"]?.toString() ?? "-",
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: isSuccess ? Colors.green : Colors.red,
//                 foregroundColor: Colors.white,
//               ),
//               onPressed: () {
//                 Navigator.pop(dialogContext);
//               },
//               child: const Text("OK"),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   String _getResponseMessage(Map<String, dynamic> responseData) {
//     final successMessage = responseData["message"]?.toString().trim();
//     final errorMessage = responseData["error_message"]?.toString().trim();
//
//     if (successMessage != null && successMessage.isNotEmpty) {
//       return successMessage;
//     }
//
//     if (errorMessage != null && errorMessage.isNotEmpty) {
//       return errorMessage;
//     }
//
//     return "No message found from API response.";
//   }
//
//   Widget _dialogInfoRow(String title, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 7),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 115,
//             child: Text(
//               "$title:",
//               style: const TextStyle(
//                 fontSize: 13,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//           ),
//           Expanded(
//             child: Text(
//               value,
//               style: const TextStyle(
//                 fontSize: 13,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Future<void> _onRefresh() async {
//     await _getPendingBatchList();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       appBar: CommonAppBar(appBartitle: "opm46"+widget.fromName),
//       body: Stack(
//         children: [
//           Form(
//             key: _formKey,
//             child: RefreshIndicator(
//               onRefresh: _onRefresh,
//               child: _buildBody(),
//             ),
//           ),
//           if (_isReleasingBatch)
//             Positioned.fill(
//               child: Container(
//                 color: Colors.black.withOpacity(0.15),
//                 child: const Center(
//                   child: CircularProgressIndicator(),
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildBody() {
//     if (_isLoading) {
//       return const Center(
//         child: CircularProgressIndicator(),
//       );
//     }
//
//     if (_errorMessage != null) {
//       return ListView(
//         physics: const AlwaysScrollableScrollPhysics(),
//         padding: const EdgeInsets.all(16),
//         children: [
//           const SizedBox(height: 120),
//           Icon(
//             Icons.error_outline,
//             size: 60,
//             color: Colors.red.shade400,
//           ),
//           const SizedBox(height: 12),
//           Text(
//             _errorMessage!,
//             textAlign: TextAlign.center,
//             style: const TextStyle(
//               fontSize: 15,
//               color: Colors.red,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           const SizedBox(height: 16),
//           ElevatedButton.icon(
//             onPressed: _getPendingBatchList,
//             icon: const Icon(Icons.refresh),
//             label: const Text("Retry"),
//           ),
//         ],
//       );
//     }
//
//     if (_pendingBatchList.isEmpty) {
//       return ListView(
//         physics: const AlwaysScrollableScrollPhysics(),
//         padding: const EdgeInsets.all(16),
//         children: const [
//           SizedBox(height: 140),
//           Icon(
//             Icons.inbox_outlined,
//             size: 70,
//             color: Colors.grey,
//           ),
//           SizedBox(height: 12),
//           Text(
//             "No pending batch found.",
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               fontSize: 16,
//               color: Colors.grey,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ],
//       );
//     }
//
//     return Column(
//       children: [
//         _buildSearchField(),
//         Expanded(
//           child: _filteredPendingBatchList.isEmpty
//               ? ListView(
//             physics: const AlwaysScrollableScrollPhysics(),
//             padding: const EdgeInsets.all(16),
//             children: const [
//               SizedBox(height: 120),
//               Icon(
//                 Icons.search_off,
//                 size: 70,
//                 color: Colors.grey,
//               ),
//               SizedBox(height: 12),
//               Text(
//                 "No matching batch found.",
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontSize: 16,
//                   color: Colors.grey,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ],
//           )
//               : ListView.separated(
//             physics: const AlwaysScrollableScrollPhysics(),
//             padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
//             itemCount: _filteredPendingBatchList.length,
//             separatorBuilder: (_, __) => const SizedBox(height: 10),
//             itemBuilder: (context, index) {
//               final data = _filteredPendingBatchList[index];
//
//               return InkWell(
//                 borderRadius: BorderRadius.circular(14),
//                 onTap: _isReleasingBatch
//                     ? null
//                     : () => _showBatchMaterialsSheet(data),
//                 child: Container(
//                   padding: const EdgeInsets.all(14),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(14),
//                     border: Border.all(color: Colors.black12),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.05),
//                         blurRadius: 8,
//                         offset: const Offset(0, 3),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 10,
//                               vertical: 6,
//                             ),
//                             decoration: BoxDecoration(
//                               color: Colors.green.shade50,
//                               borderRadius: BorderRadius.circular(30),
//                               border: Border.all(
//                                 color: Colors.green.shade100,
//                               ),
//                             ),
//                             child: Text(
//                               data.organizationCode,
//                               style: TextStyle(
//                                 color: Colors.green.shade800,
//                                 fontWeight: FontWeight.w700,
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           Expanded(
//                             child: Text(
//                               data.description,
//                               style: const TextStyle(
//                                 fontSize: 15,
//                                 fontWeight: FontWeight.w700,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 12),
//                       _infoRow(
//                         title: "Batch No",
//                         value: data.batchNo,
//                         icon: Icons.confirmation_number_outlined,
//                       ),
//                       _infoRow(
//                         title: "Item Code",
//                         value: data.itemCode,
//                         icon: Icons.qr_code_2,
//                       ),
//                       _infoRow(
//                         title: "Job Order",
//                         value: data.jobOrderNo,
//                         icon: Icons.work_outline,
//                       ),
//                       _infoRow(
//                         title: "Original Qty",
//                         value: data.originalQtyText,
//                         icon: Icons.production_quantity_limits,
//                       ),
//                       _infoRow(
//                         title: "Actual Qty",
//                         value: data.actualQtyText,
//                         icon: Icons.fact_check_outlined,
//                       ),
//                       _infoRow(
//                         title: "Plan Start Date",
//                         value: data.formattedPlanStartDate,
//                         icon: Icons.calendar_month_outlined,
//                       ),
//                       const Divider(height: 24),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Text(
//                               'Tap this batch to view Ingredients & Products',
//                               style: TextStyle(
//                                 fontSize: 12,
//                                 color: Colors.grey.shade600,
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           ElevatedButton.icon(
//                             onPressed: _isReleasingBatch
//                                 ? null
//                                 : () async {
//                               final confirmed =
//                               await _showReleaseConfirmationDialog(data);
//                               if (!mounted || !confirmed) return;
//                               await _releaseBatch(data);
//                             },
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.green.shade700,
//                               foregroundColor: Colors.white,
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 12,
//                                 vertical: 10,
//                               ),
//                             ),
//                             icon: const Icon(Icons.task_alt, size: 18),
//                             label: const Text('Release Batch'),
//                           ),
//                         ],
//                       ),
//                     ],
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
//   Widget _buildSearchField() {
//     return Container(
//       margin: const EdgeInsets.fromLTRB(12, 12, 12, 6),
//       child: TextField(
//         controller: _searchController,
//         textInputAction: TextInputAction.search,
//         decoration: InputDecoration(
//           hintText: "Search by Batch No / Item Code / Job Order",
//           prefixIcon: const Icon(Icons.search),
//           suffixIcon: _searchController.text.trim().isEmpty
//               ? null
//               : IconButton(
//             onPressed: () {
//               _searchController.clear();
//             },
//             icon: const Icon(Icons.clear),
//           ),
//           filled: true,
//           fillColor: Colors.white,
//           contentPadding: const EdgeInsets.symmetric(
//             horizontal: 14,
//             vertical: 14,
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(14),
//             borderSide: const BorderSide(color: Colors.black12),
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(14),
//             borderSide: const BorderSide(color: Colors.black12),
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(14),
//             borderSide: BorderSide(color: Colors.blue.shade300),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _infoRow({
//     required String title,
//     required String value,
//     required IconData icon,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 7),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(icon, size: 17, color: Colors.grey.shade600),
//           const SizedBox(width: 8),
//           SizedBox(
//             width: 115,
//             child: Text(
//               "$title:",
//               style: TextStyle(
//                 fontSize: 13,
//                 color: Colors.grey.shade700,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//           Expanded(
//             child: Text(
//               value,
//               style: const TextStyle(
//                 fontSize: 13,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class PendingBatchModel {
//   final int? organizationId;
//   final String organizationCode;
//   final String batchNo;
//   final String itemCode;
//   final String description;
//   final num? originalQty;
//   final num? actualQty;
//   final num? costAlloc;
//   final String planStartDate;
//   final int? batchStepNo;
//   final String jobOrderNo;
//
//   PendingBatchModel({
//     required this.organizationId,
//     required this.organizationCode,
//     required this.batchNo,
//     required this.itemCode,
//     required this.description,
//     required this.originalQty,
//     required this.actualQty,
//     required this.costAlloc,
//     required this.planStartDate,
//     required this.batchStepNo,
//     required this.jobOrderNo,
//   });
//
//   factory PendingBatchModel.fromJson(Map<String, dynamic> json) {
//     return PendingBatchModel(
//       organizationId: _toInt(json["organization_id"]),
//       organizationCode: _toText(json["organization_code"]),
//       batchNo: _toText(json["batch_no"]),
//       itemCode: _toText(json["item_code"]),
//       description: _toText(json["description"]),
//       originalQty: _toNum(json["original_qty"]),
//       actualQty: _toNum(json["actual_qty"]),
//       costAlloc: _toNum(json["cost_alloc"]),
//       planStartDate: _toText(json["plan_start_date"]),
//       batchStepNo: _toInt(json["BATCHSTEP_NO"] ?? json["batchstep_no"]),
//       jobOrderNo: _toText(json["job_order_no"]),
//     );
//   }
//
//   static String _toText(dynamic value) {
//     if (value == null) return "-";
//     final text = value.toString().trim();
//     return text.isEmpty ? "-" : text;
//   }
//
//   static int? _toInt(dynamic value) {
//     if (value == null) return null;
//     if (value is int) return value;
//     if (value is num) return value.toInt();
//     return int.tryParse(value.toString());
//   }
//
//   static num? _toNum(dynamic value) {
//     if (value == null) return null;
//     if (value is num) return value;
//     return num.tryParse(value.toString());
//   }
//
//   String get originalQtyText => originalQty?.toString() ?? "-";
//
//   String get actualQtyText => actualQty?.toString() ?? "-";
//
//   String get costAllocText => costAlloc?.toString() ?? "-";
//
//   String get batchStepNoText => batchStepNo?.toString() ?? "-";
//
//   String get formattedPlanStartDate {
//     if (planStartDate == "-") return "-";
//
//     final dateTime = DateTime.tryParse(planStartDate);
//     if (dateTime == null) return planStartDate;
//
//     final localDate = dateTime.toLocal();
//
//     String twoDigit(int value) => value.toString().padLeft(2, "0");
//
//     final day = twoDigit(localDate.day);
//     final month = twoDigit(localDate.month);
//     final year = localDate.year;
//     final hour = twoDigit(localDate.hour);
//     final minute = twoDigit(localDate.minute);
//
//     return "$day-$month-$year $hour:$minute";
//   }
// }



import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_49_screen/opm_c_49_screen.dart';

class OpmC46Screen extends StatelessWidget {
  const OpmC46Screen({
    super.key,
    required this.fromName,
    this.initialBatchNo,
  });

  static const String routeName = "OPM-C-46-SCREEN";
  static const String routePath = "/OPM-C-46-SCREEN";

  final String fromName;
  // Optional: Dashboard and other existing routes can still pass only fromName.
  final String? initialBatchNo;

  @override
  Widget build(BuildContext context) {
    return _OpmC46Body(
      fromName: fromName,
      initialBatchNo: initialBatchNo,
    );
  }
}

class _OpmC46Body extends StatefulWidget {
  const _OpmC46Body({
    required this.fromName,
    this.initialBatchNo,
  });

  final String fromName;
  final String? initialBatchNo;

  @override
  State<_OpmC46Body> createState() => _OpmC46BodyState();
}

class _OpmC46BodyState extends State<_OpmC46Body> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _searchController = TextEditingController();

  late UserInfoModel loggedUser;

  late final AppConfig _config;
  late final String _baseUrl;

  bool _isLoading = false;
  bool _isReleasingBatch = false;

  String? _errorMessage;

  List<PendingBatchModel> _pendingBatchList = [];
  List<PendingBatchModel> _filteredPendingBatchList = [];

  @override
  void initState() {
    super.initState();

    _config = getService<AppConfig>();
    _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    // Set the initial search before fetching pending batches. The existing
    // _getPendingBatchList() applies this query to the API response list.
    // Dashboard opens this screen without initialBatchNo: search stays empty.
    _searchController.text = widget.initialBatchNo?.trim() ?? '';
    _searchController.addListener(_onSearchChanged);

    _getPendingBatchList();
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();

    super.dispose();
  }

  Uri _u(String path, {Map<String, dynamic>? query}) {
    final String safePath = path.startsWith('/') ? path : '/$path';
    final Uri uri = Uri.parse("$_baseUrl$safePath");

    if (query == null) return uri;

    return uri.replace(
      queryParameters: query.map(
            (key, value) => MapEntry(key, value.toString()),
      ),
    );
  }

  Uri _getBatchReleaseGetUri() {
    return _u(
      '/ords/rpro/opm/batch/BatchRelease',
      query: {
        "P_USER_NAME": loggedUser.userId.toString(),
      },
    );
  }

  Uri _getBatchReleasePostUri(PendingBatchModel data) {
    return _u(
      '/ords/rpro/opm/batch/BatchRelease',
      query: {
        "p_user_name": loggedUser.userId.toString(),
        "p_org_code": data.organizationCode,
        "p_batchstep_no": data.batchStepNo?.toString() ?? "",
        "p_batch_no": data.batchNo,
      },
    );
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim().toLowerCase();

    final filteredList = _getFilteredList(
      list: _pendingBatchList,
      query: query,
    );

    setState(() {
      _filteredPendingBatchList = filteredList;
    });
  }

  List<PendingBatchModel> _getFilteredList({
    required List<PendingBatchModel> list,
    required String query,
  }) {
    if (query.isEmpty) {
      return List<PendingBatchModel>.from(list);
    }

    return list.where((data) {
      final batchNo = data.batchNo.toLowerCase();
      final itemCode = data.itemCode.toLowerCase();
      final jobOrderNo = data.jobOrderNo.toLowerCase();

      return batchNo.contains(query) ||
          itemCode.contains(query) ||
          jobOrderNo.contains(query);
    }).toList();
  }


  // ---------------------------------------------------------------------------
  // READ-ONLY BATCH MATERIALS: GET /batch/batch_update?ptype=MATERIAL
  // ---------------------------------------------------------------------------
  Future<List<Map<String, dynamic>>> _fetchBatchMaterials(
      PendingBatchModel batch,
      ) async {
    final int? organizationId = batch.organizationId;
    final String batchNo = batch.batchNo.trim();
    if (organizationId == null || batchNo.isEmpty || batchNo == '-') {
      throw Exception('Organization ID or Batch No is missing for this batch.');
    }

    // Every row uses its own organization and batch; do not use a global
    // organization/batch selection or the currently applied search filter.
    final uri = _u(
      '/ords/rpro/batch/batch_update',
      query: {
        'p_organization_id': organizationId,
        'p_batch_no': batchNo,
        'ptype': 'MATERIAL',
      },
    );

    debugPrint('OPM-C-46 MATERIAL GET: $uri');
    final response = await http.get(
      uri,
      headers: const {'Accept': 'application/json'},
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Unable to load batch materials (HTTP ${response.statusCode}).');
    }

    final dynamic decoded = jsonDecode(response.body);
    if (decoded is! Map) {
      throw Exception('Invalid materials API response.');
    }
    final Map<String, dynamic> data = Map<String, dynamic>.from(decoded);
    final int? apiStatus = int.tryParse(data['status_code']?.toString() ?? '');
    final String returnStatus =
    (data['return_status']?.toString() ?? '').trim().toUpperCase();

    if ((apiStatus != null && apiStatus != 200) ||
        (returnStatus.isNotEmpty && returnStatus != 'S')) {
      throw Exception(
        (data['message'] ?? data['error_message'] ?? 'Unable to load materials.')
            .toString(),
      );
    }

    final dynamic rawMaterials = data['materials'];
    if (rawMaterials is! List) {
      throw Exception('The materials list is missing from the API response.');
    }

    return rawMaterials
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
  }

  int? _materialLineType(Map<String, dynamic> row) {
    final dynamic value = row['line_type'] ?? row['LINE_TYPE'];
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  String _materialText(Map<String, dynamic> row, String key) {
    final dynamic value = row[key] ?? row[key.toUpperCase()];
    final String text = value?.toString().trim() ?? '';
    return text.isEmpty ? '-' : text;
  }

  // A horizontally and vertically scrollable, read-only table for both tabs.
  // No edit, delete, swipe actions, or mutation callbacks are provided here.
  Widget _readOnlyMaterialTable(
      List<Map<String, dynamic>> items, {
        required String emptyMessage,
        required bool showCostAllocation,
      }) {
    if (items.isEmpty && !showCostAllocation) {
      return Center(
        child: Text(
          emptyMessage,
          style: const TextStyle(color: Colors.grey),
          textAlign: TextAlign.center,
        ),
      );
    }

    final colors = Theme.of(context).colorScheme;
    final Color headingColor = colors.primary.withOpacity(0.10);
    final Color alternateRowColor = colors.primary.withOpacity(0.035);

    // Only product rows contribute to the cost allocation total.
    // Missing/non-numeric values are treated as invalid, not silently as zero.
    double totalCostAllocation = 0.0;
    bool hasInvalidCostAllocation = false;
    if (showCostAllocation) {
      for (final row in items) {
        final allocation = double.tryParse(_materialText(row, 'cost_alloc'));
        if (allocation == null || !allocation.isFinite) {
          hasInvalidCostAllocation = true;
        } else {
          totalCostAllocation += allocation;
        }
      }
    }
    // Allow a tiny floating-point tolerance when comparing sums to 1.
    final bool isAbnormalCostAllocation = showCostAllocation &&
        (hasInvalidCostAllocation || (totalCostAllocation - 1.0).abs() > 0.000001);
    final String formattedTotalCostAllocation = totalCostAllocation
        .toStringAsFixed(6)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');

    DataCell textCell(String value, {bool bold = false, Color? color}) {
      return DataCell(
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
            color: color,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          child: Row(
            children: [
              Text(
                '${items.length} item(s)',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Icon(Icons.swipe, size: 16, color: colors.primary),
              const SizedBox(width: 5),
              Text(
                'Scroll sideways for all columns',
                style: TextStyle(fontSize: 11, color: colors.primary),
              ),
            ],
          ),
        ),
        Expanded(
          child: Scrollbar(
            notificationPredicate: (notification) =>
            notification.metrics.axis == Axis.horizontal,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Scrollbar(
                notificationPredicate: (notification) =>
                notification.metrics.axis == Axis.vertical,
                child: SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DataTable(
                          showBottomBorder: true,
                          headingRowHeight: 38,
                          dataRowMinHeight: 36,
                          dataRowMaxHeight: 48,
                          horizontalMargin: 12,
                          columnSpacing: 18,
                          headingRowColor: MaterialStateProperty.all(headingColor),
                          border: TableBorder(
                            top: BorderSide(color: colors.outline.withOpacity(0.22)),
                            left: BorderSide(color: colors.outline.withOpacity(0.22)),
                            right: BorderSide(color: colors.outline.withOpacity(0.22)),
                            horizontalInside: BorderSide(
                              color: colors.outline.withOpacity(0.16),
                            ),
                          ),
                          columns: [
                            const DataColumn(label: Text('Line No'), numeric: true),
                            const DataColumn(label: Text('Item Code')),
                            const DataColumn(label: Text('Item Name')),
                            const DataColumn(label: Text('Plan Qty'), numeric: true),
                            const DataColumn(label: Text('UOM')),
                            const DataColumn(label: Text('Current Stock'), numeric: true),
                            if (showCostAllocation)
                              const DataColumn(label: Text('Cost Allocation'), numeric: true),
                          ],
                          rows: List<DataRow>.generate(items.length, (index) {
                            final row = items[index];
                            final String code = _materialText(row, 'item_code');
                            final String description =
                            _materialText(row, 'item_description') == '-'
                                ? _materialText(row, 'item_name')
                                : _materialText(row, 'item_description');
                            final String planQty = _materialText(row, 'plan_qty');
                            final String stock = _materialText(row, 'current_stock');
                            final double? planned = double.tryParse(planQty);
                            final double? available = double.tryParse(stock);
                            final bool lowStock = _materialLineType(row) == -1 &&
                                planned != null &&
                                available != null &&
                                available < planned;
                            final String primaryUom =
                            _materialText(row, 'primary_uom');
                            // Current Stock: display a number with exactly 2 decimals,
                            // without appending the stock unit / UOM.
                            final String stockText =
                                available?.toStringAsFixed(2) ?? stock;

                            return DataRow(
                              color: MaterialStateProperty.all(
                                index.isEven ? alternateRowColor : colors.surface,
                              ),
                              cells: [
                                textCell(_materialText(row, 'line_no')),
                                textCell(code, bold: true),
                                DataCell(
                                  SizedBox(
                                    width: 240,
                                    child: Text(
                                      description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ),
                                textCell(planQty),
                                textCell(_materialText(row, 'uom') == '-'
                                    ? primaryUom
                                    : _materialText(row, 'uom')),
                                textCell(
                                  stockText,
                                  bold: lowStock,
                                  color: lowStock ? const Color(0xFFB36B00) : null,
                                ),
                                if (showCostAllocation)
                                  textCell(_materialText(row, 'cost_alloc')),
                              ],
                            );
                          }),
                        ),
                        if (items.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Text(
                              emptyMessage,
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ),
                        // This is always immediately after the Products table,
                        // even when there are no product rows or total equals 1.
                        if (showCostAllocation)
                          Container(
                            margin: const EdgeInsets.fromLTRB(0, 8, 0, 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primary.withOpacity(0.06),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: colors.outline.withOpacity(0.20),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'Total Cost Allocation',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(width: 20),
                                    Text(
                                      formattedTotalCostAllocation,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                if (isAbnormalCostAllocation) ...[
                                  const SizedBox(height: 7),
                                  const Text(
                                    'Abnormal Cost Allocation',
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showBatchMaterialsSheet(PendingBatchModel batch) async {
    Future<List<Map<String, dynamic>>> materialsFuture =
    _fetchBatchMaterials(batch);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SizedBox(
              height: MediaQuery.of(sheetContext).size.height * 0.82,
              child: DefaultTabController(
                length: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
                      child: Row(
                        children: [
                          const Icon(Icons.inventory_2_outlined),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Batch Materials (View Only)',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Batch: ${batch.batchNo}  •  Org: ${batch.organizationCode}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Close',
                            onPressed: () => Navigator.of(sheetContext).pop(),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                    ),
                    const TabBar(
                      tabs: [
                        Tab(text: 'Ingredients'),
                        Tab(text: 'Products'),
                      ],
                    ),
                    Expanded(
                      child: FutureBuilder<List<Map<String, dynamic>>>(
                        future: materialsFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState != ConnectionState.done) {
                            return const Center(child: CircularProgressIndicator());
                          }
                          if (snapshot.hasError) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.error_outline,
                                        color: Colors.red, size: 34),
                                    const SizedBox(height: 10),
                                    Text(
                                      snapshot.error.toString().replaceFirst('Exception: ', ''),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 12),
                                    ElevatedButton.icon(
                                      onPressed: () => setSheetState(() {
                                        materialsFuture = _fetchBatchMaterials(batch);
                                      }),
                                      icon: const Icon(Icons.refresh),
                                      label: const Text('Retry'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }
                          final materials = snapshot.data ?? <Map<String, dynamic>>[];
                          final ingredients = materials
                              .where((row) => _materialLineType(row) == -1)
                              .toList();
                          final products = materials
                              .where((row) => _materialLineType(row) == 1)
                              .toList();

                          return TabBarView(
                            children: [
                              _readOnlyMaterialTable(
                                ingredients,
                                emptyMessage: 'No ingredients found for this batch.',
                                showCostAllocation: false,
                              ),
                              _readOnlyMaterialTable(
                                products,
                                emptyMessage: 'No products found for this batch.',
                                showCostAllocation: true,
                              ),
                            ],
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

  Future<void> _getPendingBatchList() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await http.get(
        _getBatchReleaseGetUri(),
        headers: const {
          'Accept': 'application/json',
        },
      );

      if (!mounted) return;

      if (response.statusCode != 200) {
        setState(() {
          _errorMessage = "Server error: ${response.statusCode}";
          _isLoading = false;
        });
        return;
      }

      final decodedData = jsonDecode(response.body);

      if (decodedData is! Map<String, dynamic>) {
        setState(() {
          _errorMessage = "Invalid API response.";
          _isLoading = false;
        });
        return;
      }

      final pendingBatchData = decodedData["Pending_batch"];

      if (pendingBatchData is! List) {
        setState(() {
          _pendingBatchList = [];
          _filteredPendingBatchList = [];
          _isLoading = false;
        });
        return;
      }

      final list = pendingBatchData
          .whereType<Map<String, dynamic>>()
          .map((e) => PendingBatchModel.fromJson(e))
          .toList();

      final query = _searchController.text.trim().toLowerCase();

      setState(() {
        _pendingBatchList = list;
        _filteredPendingBatchList = _getFilteredList(
          list: list,
          query: query,
        );
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = "Something went wrong: $e";
        _isLoading = false;
      });
    }
  }

  Future<bool> _showReleaseConfirmationDialog(PendingBatchModel data) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  "Confirm Batch Release",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Are you sure you want to release this batch?",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 14),
                _dialogInfoRow("Batch No", data.batchNo),
                _dialogInfoRow("Org Code", data.organizationCode),
                _dialogInfoRow("Batch Step No", data.batchStepNoText),
                _dialogInfoRow("Item Code", data.itemCode),
                _dialogInfoRow("Job Order", data.jobOrderNo),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text("Confirm"),
            ),
          ],
        );
      },
    );

    return result ?? false;
  }

  Future<void> _releaseBatch(PendingBatchModel data) async {
    if (_isReleasingBatch) return;

    if (data.organizationCode == "-" ||
        data.batchNo == "-" ||
        data.batchStepNo == null) {
      await _showReleaseApiResponseDialog(
        isSuccess: false,
        responseData: {
          "status_code": "-",
          "return_status": "E",
          "error_message": "Invalid batch data.",
          "api_user_name": loggedUser.userId.toString(),
          "batch_no": data.batchNo,
          "org_code": data.organizationCode,
          "batchstep_no": data.batchStepNoText,
        },
      );
      return;
    }

    setState(() {
      _isReleasingBatch = true;
    });

    bool isSuccess = false;
    Map<String, dynamic> responseData = {};

    try {

      debugPrint("++++++++++++++++++++++++++++${_getBatchReleasePostUri(data).toString()}+++++++++++++++++");
      final response = await http.post(
        _getBatchReleasePostUri(data),
        headers: const {
          'Accept': 'application/json',
        },
      );

      if (!mounted) return;

      try {
        final decodedData = jsonDecode(response.body);

        if (decodedData is Map<String, dynamic>) {
          responseData = decodedData;
        } else {
          responseData = {
            "status_code": response.statusCode,
            "return_status": "E",
            "error_message": "Invalid API response format.",
            "api_user_name": loggedUser.userId.toString(),
            "batch_no": data.batchNo,
            "org_code": data.organizationCode,
            "batchstep_no": data.batchStepNoText,
          };
        }
      } catch (_) {
        responseData = {
          "status_code": response.statusCode,
          "return_status": "E",
          "error_message": response.body.isEmpty
              ? "Empty response from server."
              : response.body,
          "api_user_name": loggedUser.userId.toString(),
          "batch_no": data.batchNo,
          "org_code": data.organizationCode,
          "batchstep_no": data.batchStepNoText,
        };
      }

      final apiStatusCode = responseData["status_code"]?.toString();
      final returnStatus = responseData["return_status"]?.toString();

      isSuccess = response.statusCode == 200 &&
          apiStatusCode == "200" &&
          returnStatus == "S";
    } catch (e) {
      responseData = {
        "status_code": "-",
        "return_status": "E",
        "error_message": "Batch release failed: $e",
        "api_user_name": loggedUser.userId.toString(),
        "batch_no": data.batchNo,
        "org_code": data.organizationCode,
        "batchstep_no": data.batchStepNoText,
      };
      isSuccess = false;
    } finally {
      if (mounted) {
        setState(() {
          _isReleasingBatch = false;
        });
      }
    }

    if (!mounted) return;

    await _showReleaseApiResponseDialog(
      isSuccess: isSuccess,
      responseData: responseData,
    );

    if (!mounted) return;

    if (isSuccess) {
      // Navigate only after the successful API response dialog is dismissed.
      // The destination owns all of its required BlocProviders.
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => OpmC49Screen(
            fromName: 'New Production(No Lot)',
            initialOrganizationId: data.organizationId,
            initialOrganizationCode: data.organizationCode,
            initialBatchNo: (() {
              final releasedNo = responseData['batch_no']?.toString().trim() ?? '';
              return releasedNo.isNotEmpty && releasedNo != '-'
                  ? releasedNo
                  : data.batchNo;
            })(),
          ),
        ),
      );

      // Refresh pending batches if the user returns to Batch Release.
      if (!mounted) return;
      await _getPendingBatchList();
    }
  }

  Future<void> _showReleaseApiResponseDialog({
    required bool isSuccess,
    required Map<String, dynamic> responseData,
  }) async {
    final message = _getResponseMessage(responseData);

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: Row(
            children: [
              Icon(
                isSuccess ? Icons.check_circle_outline : Icons.error_outline,
                color: isSuccess ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isSuccess
                      ? "Batch Release Successful"
                      : "Batch Release Failed",
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSuccess ? Colors.green.shade50 : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSuccess
                          ? Colors.green.shade100
                          : Colors.red.shade100,
                    ),
                  ),
                  child: Text(
                    message,
                    style: TextStyle(
                      color: isSuccess
                          ? Colors.green.shade900
                          : Colors.red.shade900,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _dialogInfoRow(
                  "Status Code",
                  responseData["status_code"]?.toString() ?? "-",
                ),
                _dialogInfoRow(
                  "Return Status",
                  responseData["return_status"]?.toString() ?? "-",
                ),
                _dialogInfoRow(
                  "API User",
                  responseData["api_user_name"]?.toString() ?? "-",
                ),
                _dialogInfoRow(
                  "EBS User",
                  responseData["ebs_user_name"]?.toString() ?? "-",
                ),
                _dialogInfoRow(
                  "EBS User ID",
                  responseData["ebs_user_id"]?.toString() ?? "-",
                ),
                _dialogInfoRow(
                  "Batch No",
                  responseData["batch_no"]?.toString() ?? "-",
                ),
                _dialogInfoRow(
                  "Org Code",
                  responseData["org_code"]?.toString() ?? "-",
                ),
                _dialogInfoRow(
                  "Batch Step No",
                  responseData["batchstep_no"]?.toString() ?? "-",
                ),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isSuccess ? Colors.green : Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  String _getResponseMessage(Map<String, dynamic> responseData) {
    final successMessage = responseData["message"]?.toString().trim();
    final errorMessage = responseData["error_message"]?.toString().trim();

    if (successMessage != null && successMessage.isNotEmpty) {
      return successMessage;
    }

    if (errorMessage != null && errorMessage.isNotEmpty) {
      return errorMessage;
    }

    return "No message found from API response.";
  }

  Widget _dialogInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              "$title:",
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onRefresh() async {
    await _getPendingBatchList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: "opm46"+widget.fromName),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              child: _buildBody(),
            ),
          ),
          if (_isReleasingBatch)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.15),
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 120),
          Icon(
            Icons.error_outline,
            size: 60,
            color: Colors.red.shade400,
          ),
          const SizedBox(height: 12),
          Text(
            _errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.red,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _getPendingBatchList,
            icon: const Icon(Icons.refresh),
            label: const Text("Retry"),
          ),
        ],
      );
    }

    if (_pendingBatchList.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: const [
          SizedBox(height: 140),
          Icon(
            Icons.inbox_outlined,
            size: 70,
            color: Colors.grey,
          ),
          SizedBox(height: 12),
          Text(
            "No pending batch found.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        _buildSearchField(),
        Expanded(
          child: _filteredPendingBatchList.isEmpty
              ? ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: const [
              SizedBox(height: 120),
              Icon(
                Icons.search_off,
                size: 70,
                color: Colors.grey,
              ),
              SizedBox(height: 12),
              Text(
                "No matching batch found.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          )
              : ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
            itemCount: _filteredPendingBatchList.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final data = _filteredPendingBatchList[index];

              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _isReleasingBatch
                    ? null
                    : () => _showBatchMaterialsSheet(data),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.black12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: Colors.green.shade100,
                              ),
                            ),
                            child: Text(
                              data.organizationCode,
                              style: TextStyle(
                                color: Colors.green.shade800,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              data.description,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _infoRow(
                        title: "Batch No",
                        value: data.batchNo,
                        icon: Icons.confirmation_number_outlined,
                      ),
                      _infoRow(
                        title: "Item Code",
                        value: data.itemCode,
                        icon: Icons.qr_code_2,
                      ),
                      _infoRow(
                        title: "Job Order",
                        value: data.jobOrderNo,
                        icon: Icons.work_outline,
                      ),
                      _infoRow(
                        title: "Original Qty",
                        value: data.originalQtyText,
                        icon: Icons.production_quantity_limits,
                      ),
                      _infoRow(
                        title: "Actual Qty",
                        value: data.actualQtyText,
                        icon: Icons.fact_check_outlined,
                      ),
                      _infoRow(
                        title: "Plan Start Date",
                        value: data.formattedPlanStartDate,
                        icon: Icons.calendar_month_outlined,
                      ),
                      const Divider(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Tap this batch to view Ingredients & Products',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: _isReleasingBatch
                                ? null
                                : () async {
                              final confirmed =
                              await _showReleaseConfirmationDialog(data);
                              if (!mounted || !confirmed) return;
                              await _releaseBatch(data);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green.shade700,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                            ),
                            icon: const Icon(Icons.task_alt, size: 18),
                            label: const Text('Release Batch'),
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
      ],
    );
  }

  Widget _buildSearchField() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 6),
      child: TextField(
        controller: _searchController,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: "Search by Batch No / Item Code / Job Order",
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.trim().isEmpty
              ? null
              : IconButton(
            onPressed: () {
              _searchController.clear();
            },
            icon: const Icon(Icons.clear),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.black12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.black12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.blue.shade300),
          ),
        ),
      ),
    );
  }

  Widget _infoRow({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          SizedBox(
            width: 115,
            child: Text(
              "$title:",
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PendingBatchModel {
  final int? organizationId;
  final String organizationCode;
  final String batchNo;
  final String itemCode;
  final String description;
  final num? originalQty;
  final num? actualQty;
  final num? costAlloc;
  final String planStartDate;
  final int? batchStepNo;
  final String jobOrderNo;

  PendingBatchModel({
    required this.organizationId,
    required this.organizationCode,
    required this.batchNo,
    required this.itemCode,
    required this.description,
    required this.originalQty,
    required this.actualQty,
    required this.costAlloc,
    required this.planStartDate,
    required this.batchStepNo,
    required this.jobOrderNo,
  });

  factory PendingBatchModel.fromJson(Map<String, dynamic> json) {
    return PendingBatchModel(
      organizationId: _toInt(json["organization_id"]),
      organizationCode: _toText(json["organization_code"]),
      batchNo: _toText(json["batch_no"]),
      itemCode: _toText(json["item_code"]),
      description: _toText(json["description"]),
      originalQty: _toNum(json["original_qty"]),
      actualQty: _toNum(json["actual_qty"]),
      costAlloc: _toNum(json["cost_alloc"]),
      planStartDate: _toText(json["plan_start_date"]),
      batchStepNo: _toInt(json["BATCHSTEP_NO"] ?? json["batchstep_no"]),
      jobOrderNo: _toText(json["job_order_no"]),
    );
  }

  static String _toText(dynamic value) {
    if (value == null) return "-";
    final text = value.toString().trim();
    return text.isEmpty ? "-" : text;
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  static num? _toNum(dynamic value) {
    if (value == null) return null;
    if (value is num) return value;
    return num.tryParse(value.toString());
  }

  String get originalQtyText => originalQty?.toString() ?? "-";

  String get actualQtyText => actualQty?.toString() ?? "-";

  String get costAllocText => costAlloc?.toString() ?? "-";

  String get batchStepNoText => batchStepNo?.toString() ?? "-";

  String get formattedPlanStartDate {
    if (planStartDate == "-") return "-";

    final dateTime = DateTime.tryParse(planStartDate);
    if (dateTime == null) return planStartDate;

    final localDate = dateTime.toLocal();

    String twoDigit(int value) => value.toString().padLeft(2, "0");

    final day = twoDigit(localDate.day);
    final month = twoDigit(localDate.month);
    final year = localDate.year;
    final hour = twoDigit(localDate.hour);
    final minute = twoDigit(localDate.minute);

    return "$day-$month-$year $hour:$minute";
  }
}
