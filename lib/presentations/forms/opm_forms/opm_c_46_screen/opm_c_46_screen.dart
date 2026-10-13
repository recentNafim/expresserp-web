// //
// // import 'dart:convert';
// //
// // import 'package:flutter/material.dart';
// // import 'package:flutter_bloc/flutter_bloc.dart';
// // import 'package:http/http.dart' as http;
// //
// // import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// // import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// // import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// // import 'package:pran_rfl_erp/config/app_config.dart';
// // import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// //
// // class OpmC46Screen extends StatelessWidget {
// //   const OpmC46Screen({super.key, required this.fromName});
// //
// //   static const String routeName = "OPM-C-46-SCREEN";
// //   static const String routePath = "/OPM-C-46-SCREEN";
// //
// //   final String fromName;
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return _OpmC46Body(fromName: fromName);
// //   }
// // }
// //
// // class _OpmC46Body extends StatefulWidget {
// //   const _OpmC46Body({required this.fromName});
// //
// //   final String fromName;
// //
// //   @override
// //   State<_OpmC46Body> createState() => _OpmC46BodyState();
// // }
// //
// // class _OpmC46BodyState extends State<_OpmC46Body> {
// //   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
// //
// //   final TextEditingController _searchController = TextEditingController();
// //
// //   late UserInfoModel loggedUser;
// //
// //   late final AppConfig _config;
// //   late final String _baseUrl;
// //
// //   bool _isLoading = false;
// //   bool _isReleasingBatch = false;
// //
// //   String? _errorMessage;
// //
// //   List<PendingBatchModel> _pendingBatchList = [];
// //   List<PendingBatchModel> _filteredPendingBatchList = [];
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //
// //     _config = getService<AppConfig>();
// //     _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');
// //
// //     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
// //
// //     _searchController.addListener(_onSearchChanged);
// //
// //     _getPendingBatchList();
// //   }
// //
// //   @override
// //   void dispose() {
// //     _searchController.removeListener(_onSearchChanged);
// //     _searchController.dispose();
// //
// //     super.dispose();
// //   }
// //
// //   Uri _u(String path, {Map<String, dynamic>? query}) {
// //     final String safePath = path.startsWith('/') ? path : '/$path';
// //     final Uri uri = Uri.parse("$_baseUrl$safePath");
// //
// //     if (query == null) return uri;
// //
// //     return uri.replace(
// //       queryParameters: query.map(
// //             (key, value) => MapEntry(key, value.toString()),
// //       ),
// //     );
// //   }
// //
// //   Uri _getBatchReleaseGetUri() {
// //     return _u(
// //       '/ords/rpro/opm/batch/BatchRelease',
// //       query: {
// //         "P_USER_NAME": loggedUser.userId.toString(),
// //       },
// //     );
// //   }
// //
// //   Uri _getBatchReleasePostUri(PendingBatchModel data) {
// //     return _u(
// //       '/ords/rpro/opm/batch/BatchRelease',
// //       query: {
// //         "p_user_name": loggedUser.userId.toString(),
// //         "p_org_code": data.organizationCode,
// //         "p_batchstep_no": data.batchStepNo?.toString() ?? "",
// //         "p_batch_no": data.batchNo,
// //       },
// //     );
// //   }
// //
// //   void _onSearchChanged() {
// //     final query = _searchController.text.trim().toLowerCase();
// //
// //     final filteredList = _getFilteredList(
// //       list: _pendingBatchList,
// //       query: query,
// //     );
// //
// //     setState(() {
// //       _filteredPendingBatchList = filteredList;
// //     });
// //   }
// //
// //   List<PendingBatchModel> _getFilteredList({
// //     required List<PendingBatchModel> list,
// //     required String query,
// //   }) {
// //     if (query.isEmpty) {
// //       return List<PendingBatchModel>.from(list);
// //     }
// //
// //     return list.where((data) {
// //       final batchNo = data.batchNo.toLowerCase();
// //       final itemCode = data.itemCode.toLowerCase();
// //       final jobOrderNo = data.jobOrderNo.toLowerCase();
// //
// //       return batchNo.contains(query) ||
// //           itemCode.contains(query) ||
// //           jobOrderNo.contains(query);
// //     }).toList();
// //   }
// //
// //   Future<void> _getPendingBatchList() async {
// //     setState(() {
// //       _isLoading = true;
// //       _errorMessage = null;
// //     });
// //
// //     try {
// //       final response = await http.get(
// //         _getBatchReleaseGetUri(),
// //         headers: const {
// //           'Accept': 'application/json',
// //         },
// //       );
// //
// //       if (!mounted) return;
// //
// //       if (response.statusCode != 200) {
// //         setState(() {
// //           _errorMessage = "Server error: ${response.statusCode}";
// //           _isLoading = false;
// //         });
// //         return;
// //       }
// //
// //       final decodedData = jsonDecode(response.body);
// //
// //       if (decodedData is! Map<String, dynamic>) {
// //         setState(() {
// //           _errorMessage = "Invalid API response.";
// //           _isLoading = false;
// //         });
// //         return;
// //       }
// //
// //       final pendingBatchData = decodedData["Pending_batch"];
// //
// //       if (pendingBatchData is! List) {
// //         setState(() {
// //           _pendingBatchList = [];
// //           _filteredPendingBatchList = [];
// //           _isLoading = false;
// //         });
// //         return;
// //       }
// //
// //       final list = pendingBatchData
// //           .whereType<Map<String, dynamic>>()
// //           .map((e) => PendingBatchModel.fromJson(e))
// //           .toList();
// //
// //       final query = _searchController.text.trim().toLowerCase();
// //
// //       setState(() {
// //         _pendingBatchList = list;
// //         _filteredPendingBatchList = _getFilteredList(
// //           list: list,
// //           query: query,
// //         );
// //         _isLoading = false;
// //       });
// //     } catch (e) {
// //       if (!mounted) return;
// //
// //       setState(() {
// //         _errorMessage = "Something went wrong: $e";
// //         _isLoading = false;
// //       });
// //     }
// //   }
// //
// //   Future<bool> _showReleaseConfirmationDialog(PendingBatchModel data) async {
// //     final result = await showDialog<bool>(
// //       context: context,
// //       barrierDismissible: false,
// //       builder: (dialogContext) {
// //         return AlertDialog(
// //           shape: RoundedRectangleBorder(
// //             borderRadius: BorderRadius.circular(14),
// //           ),
// //           title: const Row(
// //             children: [
// //               Icon(Icons.warning_amber_rounded, color: Colors.orange),
// //               SizedBox(width: 8),
// //               Expanded(
// //                 child: Text(
// //                   "Confirm Batch Release",
// //                   style: TextStyle(fontSize: 18),
// //                 ),
// //               ),
// //             ],
// //           ),
// //           content: SingleChildScrollView(
// //             child: Column(
// //               mainAxisSize: MainAxisSize.min,
// //               children: [
// //                 const Text(
// //                   "Are you sure you want to release this batch?",
// //                   style: TextStyle(
// //                     fontSize: 14,
// //                     fontWeight: FontWeight.w600,
// //                   ),
// //                 ),
// //                 const SizedBox(height: 14),
// //                 _dialogInfoRow("Batch No", data.batchNo),
// //                 _dialogInfoRow("Org Code", data.organizationCode),
// //                 _dialogInfoRow("Batch Step No", data.batchStepNoText),
// //                 _dialogInfoRow("Item Code", data.itemCode),
// //                 _dialogInfoRow("Job Order", data.jobOrderNo),
// //               ],
// //             ),
// //           ),
// //           actions: [
// //             TextButton(
// //               onPressed: () {
// //                 Navigator.pop(dialogContext, false);
// //               },
// //               child: const Text("Cancel"),
// //             ),
// //             ElevatedButton(
// //               style: ElevatedButton.styleFrom(
// //                 backgroundColor: Colors.green,
// //                 foregroundColor: Colors.white,
// //               ),
// //               onPressed: () {
// //                 Navigator.pop(dialogContext, true);
// //               },
// //               child: const Text("Confirm"),
// //             ),
// //           ],
// //         );
// //       },
// //     );
// //
// //     return result ?? false;
// //   }
// //
// //   Future<void> _releaseBatch(PendingBatchModel data) async {
// //     if (_isReleasingBatch) return;
// //
// //     if (data.organizationCode == "-" ||
// //         data.batchNo == "-" ||
// //         data.batchStepNo == null) {
// //       await _showReleaseApiResponseDialog(
// //         isSuccess: false,
// //         responseData: {
// //           "status_code": "-",
// //           "return_status": "E",
// //           "error_message": "Invalid batch data.",
// //           "api_user_name": loggedUser.userId.toString(),
// //           "batch_no": data.batchNo,
// //           "org_code": data.organizationCode,
// //           "batchstep_no": data.batchStepNoText,
// //         },
// //       );
// //       return;
// //     }
// //
// //     setState(() {
// //       _isReleasingBatch = true;
// //     });
// //
// //     bool isSuccess = false;
// //     Map<String, dynamic> responseData = {};
// //
// //     try {
// //
// //       debugPrint("++++++++++++++++++++++++++++${_getBatchReleasePostUri(data).toString()}+++++++++++++++++");
// //       final response = await http.post(
// //         _getBatchReleasePostUri(data),
// //         headers: const {
// //           'Accept': 'application/json',
// //         },
// //       );
// //
// //       if (!mounted) return;
// //
// //       try {
// //         final decodedData = jsonDecode(response.body);
// //
// //         if (decodedData is Map<String, dynamic>) {
// //           responseData = decodedData;
// //         } else {
// //           responseData = {
// //             "status_code": response.statusCode,
// //             "return_status": "E",
// //             "error_message": "Invalid API response format.",
// //             "api_user_name": loggedUser.userId.toString(),
// //             "batch_no": data.batchNo,
// //             "org_code": data.organizationCode,
// //             "batchstep_no": data.batchStepNoText,
// //           };
// //         }
// //       } catch (_) {
// //         responseData = {
// //           "status_code": response.statusCode,
// //           "return_status": "E",
// //           "error_message": response.body.isEmpty
// //               ? "Empty response from server."
// //               : response.body,
// //           "api_user_name": loggedUser.userId.toString(),
// //           "batch_no": data.batchNo,
// //           "org_code": data.organizationCode,
// //           "batchstep_no": data.batchStepNoText,
// //         };
// //       }
// //
// //       final apiStatusCode = responseData["status_code"]?.toString();
// //       final returnStatus = responseData["return_status"]?.toString();
// //
// //       isSuccess = response.statusCode == 200 &&
// //           apiStatusCode == "200" &&
// //           returnStatus == "S";
// //     } catch (e) {
// //       responseData = {
// //         "status_code": "-",
// //         "return_status": "E",
// //         "error_message": "Batch release failed: $e",
// //         "api_user_name": loggedUser.userId.toString(),
// //         "batch_no": data.batchNo,
// //         "org_code": data.organizationCode,
// //         "batchstep_no": data.batchStepNoText,
// //       };
// //       isSuccess = false;
// //     } finally {
// //       if (mounted) {
// //         setState(() {
// //           _isReleasingBatch = false;
// //         });
// //       }
// //     }
// //
// //     if (!mounted) return;
// //
// //     await _showReleaseApiResponseDialog(
// //       isSuccess: isSuccess,
// //       responseData: responseData,
// //     );
// //
// //     if (isSuccess) {
// //       await _getPendingBatchList();
// //     }
// //   }
// //
// //   Future<void> _showReleaseApiResponseDialog({
// //     required bool isSuccess,
// //     required Map<String, dynamic> responseData,
// //   }) async {
// //     final message = _getResponseMessage(responseData);
// //
// //     await showDialog<void>(
// //       context: context,
// //       barrierDismissible: false,
// //       builder: (dialogContext) {
// //         return AlertDialog(
// //           shape: RoundedRectangleBorder(
// //             borderRadius: BorderRadius.circular(14),
// //           ),
// //           title: Row(
// //             children: [
// //               Icon(
// //                 isSuccess ? Icons.check_circle_outline : Icons.error_outline,
// //                 color: isSuccess ? Colors.green : Colors.red,
// //               ),
// //               const SizedBox(width: 8),
// //               Expanded(
// //                 child: Text(
// //                   isSuccess
// //                       ? "Batch Release Successful"
// //                       : "Batch Release Failed",
// //                   style: const TextStyle(fontSize: 18),
// //                 ),
// //               ),
// //             ],
// //           ),
// //           content: SingleChildScrollView(
// //             child: Column(
// //               mainAxisSize: MainAxisSize.min,
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Container(
// //                   width: double.infinity,
// //                   padding: const EdgeInsets.all(12),
// //                   decoration: BoxDecoration(
// //                     color: isSuccess ? Colors.green.shade50 : Colors.red.shade50,
// //                     borderRadius: BorderRadius.circular(10),
// //                     border: Border.all(
// //                       color: isSuccess
// //                           ? Colors.green.shade100
// //                           : Colors.red.shade100,
// //                     ),
// //                   ),
// //                   child: Text(
// //                     message,
// //                     style: TextStyle(
// //                       color: isSuccess
// //                           ? Colors.green.shade900
// //                           : Colors.red.shade900,
// //                       fontWeight: FontWeight.w600,
// //                     ),
// //                   ),
// //                 ),
// //                 const SizedBox(height: 14),
// //                 _dialogInfoRow(
// //                   "Status Code",
// //                   responseData["status_code"]?.toString() ?? "-",
// //                 ),
// //                 _dialogInfoRow(
// //                   "Return Status",
// //                   responseData["return_status"]?.toString() ?? "-",
// //                 ),
// //                 _dialogInfoRow(
// //                   "API User",
// //                   responseData["api_user_name"]?.toString() ?? "-",
// //                 ),
// //                 _dialogInfoRow(
// //                   "EBS User",
// //                   responseData["ebs_user_name"]?.toString() ?? "-",
// //                 ),
// //                 _dialogInfoRow(
// //                   "EBS User ID",
// //                   responseData["ebs_user_id"]?.toString() ?? "-",
// //                 ),
// //                 _dialogInfoRow(
// //                   "Batch No",
// //                   responseData["batch_no"]?.toString() ?? "-",
// //                 ),
// //                 _dialogInfoRow(
// //                   "Org Code",
// //                   responseData["org_code"]?.toString() ?? "-",
// //                 ),
// //                 _dialogInfoRow(
// //                   "Batch Step No",
// //                   responseData["batchstep_no"]?.toString() ?? "-",
// //                 ),
// //               ],
// //             ),
// //           ),
// //           actions: [
// //             ElevatedButton(
// //               style: ElevatedButton.styleFrom(
// //                 backgroundColor: isSuccess ? Colors.green : Colors.red,
// //                 foregroundColor: Colors.white,
// //               ),
// //               onPressed: () {
// //                 Navigator.pop(dialogContext);
// //               },
// //               child: const Text("OK"),
// //             ),
// //           ],
// //         );
// //       },
// //     );
// //   }
// //
// //   String _getResponseMessage(Map<String, dynamic> responseData) {
// //     final successMessage = responseData["message"]?.toString().trim();
// //     final errorMessage = responseData["error_message"]?.toString().trim();
// //
// //     if (successMessage != null && successMessage.isNotEmpty) {
// //       return successMessage;
// //     }
// //
// //     if (errorMessage != null && errorMessage.isNotEmpty) {
// //       return errorMessage;
// //     }
// //
// //     return "No message found from API response.";
// //   }
// //
// //   Widget _dialogInfoRow(String title, String value) {
// //     return Padding(
// //       padding: const EdgeInsets.only(bottom: 7),
// //       child: Row(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           SizedBox(
// //             width: 115,
// //             child: Text(
// //               "$title:",
// //               style: const TextStyle(
// //                 fontSize: 13,
// //                 fontWeight: FontWeight.w700,
// //               ),
// //             ),
// //           ),
// //           Expanded(
// //             child: Text(
// //               value,
// //               style: const TextStyle(
// //                 fontSize: 13,
// //                 fontWeight: FontWeight.w500,
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Future<void> _onRefresh() async {
// //     await _getPendingBatchList();
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       resizeToAvoidBottomInset: true,
// //       appBar: CommonAppBar(appBartitle: "opm46"+widget.fromName),
// //       body: Stack(
// //         children: [
// //           Form(
// //             key: _formKey,
// //             child: RefreshIndicator(
// //               onRefresh: _onRefresh,
// //               child: _buildBody(),
// //             ),
// //           ),
// //           if (_isReleasingBatch)
// //             Positioned.fill(
// //               child: Container(
// //                 color: Colors.black.withOpacity(0.15),
// //                 child: const Center(
// //                   child: CircularProgressIndicator(),
// //                 ),
// //               ),
// //             ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _buildBody() {
// //     if (_isLoading) {
// //       return const Center(
// //         child: CircularProgressIndicator(),
// //       );
// //     }
// //
// //     if (_errorMessage != null) {
// //       return ListView(
// //         physics: const AlwaysScrollableScrollPhysics(),
// //         padding: const EdgeInsets.all(16),
// //         children: [
// //           const SizedBox(height: 120),
// //           Icon(
// //             Icons.error_outline,
// //             size: 60,
// //             color: Colors.red.shade400,
// //           ),
// //           const SizedBox(height: 12),
// //           Text(
// //             _errorMessage!,
// //             textAlign: TextAlign.center,
// //             style: const TextStyle(
// //               fontSize: 15,
// //               color: Colors.red,
// //               fontWeight: FontWeight.w600,
// //             ),
// //           ),
// //           const SizedBox(height: 16),
// //           ElevatedButton.icon(
// //             onPressed: _getPendingBatchList,
// //             icon: const Icon(Icons.refresh),
// //             label: const Text("Retry"),
// //           ),
// //         ],
// //       );
// //     }
// //
// //     if (_pendingBatchList.isEmpty) {
// //       return ListView(
// //         physics: const AlwaysScrollableScrollPhysics(),
// //         padding: const EdgeInsets.all(16),
// //         children: const [
// //           SizedBox(height: 140),
// //           Icon(
// //             Icons.inbox_outlined,
// //             size: 70,
// //             color: Colors.grey,
// //           ),
// //           SizedBox(height: 12),
// //           Text(
// //             "No pending batch found.",
// //             textAlign: TextAlign.center,
// //             style: TextStyle(
// //               fontSize: 16,
// //               color: Colors.grey,
// //               fontWeight: FontWeight.w600,
// //             ),
// //           ),
// //         ],
// //       );
// //     }
// //
// //     return Column(
// //       children: [
// //         _buildSearchField(),
// //         Expanded(
// //           child: _filteredPendingBatchList.isEmpty
// //               ? ListView(
// //             physics: const AlwaysScrollableScrollPhysics(),
// //             padding: const EdgeInsets.all(16),
// //             children: const [
// //               SizedBox(height: 120),
// //               Icon(
// //                 Icons.search_off,
// //                 size: 70,
// //                 color: Colors.grey,
// //               ),
// //               SizedBox(height: 12),
// //               Text(
// //                 "No matching batch found.",
// //                 textAlign: TextAlign.center,
// //                 style: TextStyle(
// //                   fontSize: 16,
// //                   color: Colors.grey,
// //                   fontWeight: FontWeight.w600,
// //                 ),
// //               ),
// //             ],
// //           )
// //               : ListView.separated(
// //             physics: const AlwaysScrollableScrollPhysics(),
// //             padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
// //             itemCount: _filteredPendingBatchList.length,
// //             separatorBuilder: (_, __) => const SizedBox(height: 10),
// //             itemBuilder: (context, index) {
// //               final data = _filteredPendingBatchList[index];
// //
// //               return Dismissible(
// //                 key: ValueKey(
// //                   "${data.organizationCode}_${data.batchNo}_${data.batchStepNoText}_$index",
// //                 ),
// //                 direction: DismissDirection.startToEnd,
// //                 confirmDismiss: (_) async {
// //                   final confirmed =
// //                   await _showReleaseConfirmationDialog(data);
// //
// //                   if (!confirmed) {
// //                     return false;
// //                   }
// //
// //                   await _releaseBatch(data);
// //
// //                   return false;
// //                 },
// //                 background: Container(
// //                   padding: const EdgeInsets.symmetric(horizontal: 20),
// //                   decoration: BoxDecoration(
// //                     color: Colors.green,
// //                     borderRadius: BorderRadius.circular(14),
// //                   ),
// //                   alignment: Alignment.centerLeft,
// //                   child: const Row(
// //                     children: [
// //                       Icon(
// //                         Icons.check_circle_outline,
// //                         color: Colors.white,
// //                       ),
// //                       SizedBox(width: 8),
// //                       Text(
// //                         "Release Batch",
// //                         style: TextStyle(
// //                           color: Colors.white,
// //                           fontWeight: FontWeight.w700,
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //                 child: Container(
// //                   padding: const EdgeInsets.all(14),
// //                   decoration: BoxDecoration(
// //                     color: Colors.white,
// //                     borderRadius: BorderRadius.circular(14),
// //                     border: Border.all(color: Colors.black12),
// //                     boxShadow: [
// //                       BoxShadow(
// //                         color: Colors.black.withOpacity(0.05),
// //                         blurRadius: 8,
// //                         offset: const Offset(0, 3),
// //                       ),
// //                     ],
// //                   ),
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       Row(
// //                         crossAxisAlignment: CrossAxisAlignment.start,
// //                         children: [
// //                           Container(
// //                             padding: const EdgeInsets.symmetric(
// //                               horizontal: 10,
// //                               vertical: 6,
// //                             ),
// //                             decoration: BoxDecoration(
// //                               color: Colors.green.shade50,
// //                               borderRadius: BorderRadius.circular(30),
// //                               border: Border.all(
// //                                 color: Colors.green.shade100,
// //                               ),
// //                             ),
// //                             child: Text(
// //                               data.organizationCode,
// //                               style: TextStyle(
// //                                 color: Colors.green.shade800,
// //                                 fontWeight: FontWeight.w700,
// //                               ),
// //                             ),
// //                           ),
// //                           const SizedBox(width: 8),
// //                           Expanded(
// //                             child: Text(
// //                               data.description,
// //                               style: const TextStyle(
// //                                 fontSize: 15,
// //                                 fontWeight: FontWeight.w700,
// //                               ),
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                       const SizedBox(height: 12),
// //                       _infoRow(
// //                         title: "Batch No",
// //                         value: data.batchNo,
// //                         icon: Icons.confirmation_number_outlined,
// //                       ),
// //                       _infoRow(
// //                         title: "Item Code",
// //                         value: data.itemCode,
// //                         icon: Icons.qr_code_2,
// //                       ),
// //                       _infoRow(
// //                         title: "Job Order",
// //                         value: data.jobOrderNo,
// //                         icon: Icons.work_outline,
// //                       ),
// //                       _infoRow(
// //                         title: "Original Qty",
// //                         value: data.originalQtyText,
// //                         icon: Icons.production_quantity_limits,
// //                       ),
// //                       _infoRow(
// //                         title: "Actual Qty",
// //                         value: data.actualQtyText,
// //                         icon: Icons.fact_check_outlined,
// //                       ),
// //                       _infoRow(
// //                         title: "Plan Start Date",
// //                         value: data.formattedPlanStartDate,
// //                         icon: Icons.calendar_month_outlined,
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //               );
// //             },
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// //
// //   Widget _buildSearchField() {
// //     return Container(
// //       margin: const EdgeInsets.fromLTRB(12, 12, 12, 6),
// //       child: TextField(
// //         controller: _searchController,
// //         textInputAction: TextInputAction.search,
// //         decoration: InputDecoration(
// //           hintText: "Search by Batch No / Item Code / Job Order",
// //           prefixIcon: const Icon(Icons.search),
// //           suffixIcon: _searchController.text.trim().isEmpty
// //               ? null
// //               : IconButton(
// //             onPressed: () {
// //               _searchController.clear();
// //             },
// //             icon: const Icon(Icons.clear),
// //           ),
// //           filled: true,
// //           fillColor: Colors.white,
// //           contentPadding: const EdgeInsets.symmetric(
// //             horizontal: 14,
// //             vertical: 14,
// //           ),
// //           border: OutlineInputBorder(
// //             borderRadius: BorderRadius.circular(14),
// //             borderSide: const BorderSide(color: Colors.black12),
// //           ),
// //           enabledBorder: OutlineInputBorder(
// //             borderRadius: BorderRadius.circular(14),
// //             borderSide: const BorderSide(color: Colors.black12),
// //           ),
// //           focusedBorder: OutlineInputBorder(
// //             borderRadius: BorderRadius.circular(14),
// //             borderSide: BorderSide(color: Colors.blue.shade300),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _infoRow({
// //     required String title,
// //     required String value,
// //     required IconData icon,
// //   }) {
// //     return Padding(
// //       padding: const EdgeInsets.only(bottom: 7),
// //       child: Row(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Icon(icon, size: 17, color: Colors.grey.shade600),
// //           const SizedBox(width: 8),
// //           SizedBox(
// //             width: 115,
// //             child: Text(
// //               "$title:",
// //               style: TextStyle(
// //                 fontSize: 13,
// //                 color: Colors.grey.shade700,
// //                 fontWeight: FontWeight.w600,
// //               ),
// //             ),
// //           ),
// //           Expanded(
// //             child: Text(
// //               value,
// //               style: const TextStyle(
// //                 fontSize: 13,
// //                 fontWeight: FontWeight.w600,
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// //
// // class PendingBatchModel {
// //   final int? organizationId;
// //   final String organizationCode;
// //   final String batchNo;
// //   final String itemCode;
// //   final String description;
// //   final num? originalQty;
// //   final num? actualQty;
// //   final num? costAlloc;
// //   final String planStartDate;
// //   final int? batchStepNo;
// //   final String jobOrderNo;
// //
// //   PendingBatchModel({
// //     required this.organizationId,
// //     required this.organizationCode,
// //     required this.batchNo,
// //     required this.itemCode,
// //     required this.description,
// //     required this.originalQty,
// //     required this.actualQty,
// //     required this.costAlloc,
// //     required this.planStartDate,
// //     required this.batchStepNo,
// //     required this.jobOrderNo,
// //   });
// //
// //   factory PendingBatchModel.fromJson(Map<String, dynamic> json) {
// //     return PendingBatchModel(
// //       organizationId: _toInt(json["organization_id"]),
// //       organizationCode: _toText(json["organization_code"]),
// //       batchNo: _toText(json["batch_no"]),
// //       itemCode: _toText(json["item_code"]),
// //       description: _toText(json["description"]),
// //       originalQty: _toNum(json["original_qty"]),
// //       actualQty: _toNum(json["actual_qty"]),
// //       costAlloc: _toNum(json["cost_alloc"]),
// //       planStartDate: _toText(json["plan_start_date"]),
// //       batchStepNo: _toInt(json["BATCHSTEP_NO"] ?? json["batchstep_no"]),
// //       jobOrderNo: _toText(json["job_order_no"]),
// //     );
// //   }
// //
// //   static String _toText(dynamic value) {
// //     if (value == null) return "-";
// //     final text = value.toString().trim();
// //     return text.isEmpty ? "-" : text;
// //   }
// //
// //   static int? _toInt(dynamic value) {
// //     if (value == null) return null;
// //     if (value is int) return value;
// //     if (value is num) return value.toInt();
// //     return int.tryParse(value.toString());
// //   }
// //
// //   static num? _toNum(dynamic value) {
// //     if (value == null) return null;
// //     if (value is num) return value;
// //     return num.tryParse(value.toString());
// //   }
// //
// //   String get originalQtyText => originalQty?.toString() ?? "-";
// //
// //   String get actualQtyText => actualQty?.toString() ?? "-";
// //
// //   String get costAllocText => costAlloc?.toString() ?? "-";
// //
// //   String get batchStepNoText => batchStepNo?.toString() ?? "-";
// //
// //   String get formattedPlanStartDate {
// //     if (planStartDate == "-") return "-";
// //
// //     final dateTime = DateTime.tryParse(planStartDate);
// //     if (dateTime == null) return planStartDate;
// //
// //     final localDate = dateTime.toLocal();
// //
// //     String twoDigit(int value) => value.toString().padLeft(2, "0");
// //
// //     final day = twoDigit(localDate.day);
// //     final month = twoDigit(localDate.month);
// //     final year = localDate.year;
// //     final hour = twoDigit(localDate.hour);
// //     final minute = twoDigit(localDate.minute);
// //
// //     return "$day-$month-$year $hour:$minute";
// //   }
// // }
//
//
//
//
//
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
//   const OpmC46Screen({super.key, required this.fromName});
//
//   static const String routeName = "OPM-C-46-SCREEN";
//   static const String routePath = "/OPM-C-46-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return _OpmC46Body(fromName: fromName);
//   }
// }
//
// class _OpmC46Body extends StatefulWidget {
//   const _OpmC46Body({required this.fromName});
//
//   final String fromName;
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
//           builder: (_) => OpmC49Screen(fromName: widget.fromName),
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
//               return Dismissible(
//                 key: ValueKey(
//                   "${data.organizationCode}_${data.batchNo}_${data.batchStepNoText}_$index",
//                 ),
//                 direction: DismissDirection.startToEnd,
//                 confirmDismiss: (_) async {
//                   final confirmed =
//                   await _showReleaseConfirmationDialog(data);
//
//                   if (!confirmed) {
//                     return false;
//                   }
//
//                   await _releaseBatch(data);
//
//                   return false;
//                 },
//                 background: Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 20),
//                   decoration: BoxDecoration(
//                     color: Colors.green,
//                     borderRadius: BorderRadius.circular(14),
//                   ),
//                   alignment: Alignment.centerLeft,
//                   child: const Row(
//                     children: [
//                       Icon(
//                         Icons.check_circle_outline,
//                         color: Colors.white,
//                       ),
//                       SizedBox(width: 8),
//                       Text(
//                         "Release Batch",
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontWeight: FontWeight.w700,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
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
                    : () async {
                  final bool confirmed =
                  await _showReleaseConfirmationDialog(data);

                  if (!mounted || !confirmed) return;

                  await _releaseBatch(data);
                },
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


