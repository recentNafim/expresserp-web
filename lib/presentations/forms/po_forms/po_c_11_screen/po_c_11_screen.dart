//
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
//
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/config/app_config.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
//
// class PoC11Screen extends StatelessWidget {
//   const PoC11Screen({super.key, required this.fromName});
//
//   static const String routeName = "PO-C-11-SCREEN";
//   static const String routePath = "/PO-C-11-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return POC11ScreenBody(fromName: fromName);
//   }
// }
//
// class POC11ScreenBody extends StatefulWidget {
//   const POC11ScreenBody({super.key, required this.fromName});
//
//   final String fromName;
//
//   @override
//   State<POC11ScreenBody> createState() => _POC11ScreenBodyState();
// }
//
// class _POC11ScreenBodyState extends State<POC11ScreenBody> {
//   late final AppConfig _config;
//   late final String _baseUrl;
//
//   final GlobalKey<FormState> _loadFormKey = GlobalKey<FormState>();
//   final GlobalKey<FormState> _listFormKey = GlobalKey<FormState>();
//
//   final TextEditingController _receiptNumController = TextEditingController();
//
//   final Map<MultipleItemGrnListItem, TextEditingController> _deliverQtyControllers = {};
//
// // Locator list is cached organization-wise so the same organization
// // does not call the locator API repeatedly for every GRN item.
//   final Map<int, List<GrnLocatorItem>> _locatorItemsByOrg = {};
//   final Map<MultipleItemGrnListItem, int?> _selectedLocatorIdByItem = {};
//   final Set<int> _loadingLocatorOrgIds = {};
//   final Map<int, String> _locatorLoadErrorsByOrg = {};
//
//   late UserInfoModel loggedUser;
//
//   bool _isLoading = false;
//   bool _isSubmitting = false;
//
//   String? _errorMessage;
//   String? _loadedReceiptNum;
//
//   MultipleItemGrnListResponse? _multipleItemGrnListResponse;
//   List<MultipleItemGrnListItem> _grnItems = [];
//
//   Set<MultipleItemGrnListItem> _selectedItems = <MultipleItemGrnListItem>{};
//
//   @override
//   void initState() {
//     super.initState();
//
//     _config = getService<AppConfig>();
//     _baseUrl = _normalizeRproBaseUrl(_config.baseUrl);
//
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//
//     debugPrint("========================================");
//     debugPrint("✅ PO-C-10 RAW BASE URL   => ${_config.baseUrl}");
//     debugPrint("✅ PO-C-10 FINAL BASE URL => $_baseUrl");
//     debugPrint("========================================");
//
//     /// Test value chaile uncomment kore test korte paro
//     /// _receiptNumController.text = "70516490000002";
//   }
//
//   String _normalizeRproBaseUrl(String rawBaseUrl) {
//     String baseUrl = rawBaseUrl.trim();
//
// // Remove trailing slash/slashes.
//     baseUrl = baseUrl.replaceAll(RegExp(r'/+$'), '');
//
// // Already complete ORDS base URL.
//     if (baseUrl.toLowerCase().endsWith('/ords/rpro')) {
//       return baseUrl;
//     }
//
// // If base URL already ends with /ords, only append /rpro.
//     if (baseUrl.toLowerCase().endsWith('/ords')) {
//       return '$baseUrl/rpro';
//     }
//
// // Host-only base URL hole /ords/rpro automatically append hobe.
//     return '$baseUrl/ords/rpro';
//   }
//
//   @override
//   void dispose() {
//     _receiptNumController.dispose();
//     _clearDeliverQtyControllers();
//     super.dispose();
//   }
//
//   void _clearDeliverQtyControllers() {
//     for (final controller in _deliverQtyControllers.values) {
//       controller.dispose();
//     }
//     _deliverQtyControllers.clear();
//   }
//
//   void _createDeliverQtyControllers(List<MultipleItemGrnListItem> items) {
//     _clearDeliverQtyControllers();
//
//     for (final item in items) {
//       _deliverQtyControllers[item] = TextEditingController(
//         text: _formatNum(item.deliverQty),
//       );
//     }
//   }
//
//   TextEditingController _getDeliverQtyController(
//       MultipleItemGrnListItem item,
//       ) {
//     return _deliverQtyControllers.putIfAbsent(
//       item,
//           () => TextEditingController(
//         text: _formatNum(item.deliverQty),
//       ),
//     );
//   }
//
//   void _clearLocatorState() {
//     _locatorItemsByOrg.clear();
//     _selectedLocatorIdByItem.clear();
//     _loadingLocatorOrgIds.clear();
//     _locatorLoadErrorsByOrg.clear();
//   }
//
//   Future<void> _loadLocatorListsForItems(
//       List<MultipleItemGrnListItem> items,
//       ) async {
//     final Set<int> organizationIds = items
//         .map((item) => item.organizationId)
//         .where((organizationId) => organizationId > 0)
//         .toSet();
//
//     if (organizationIds.isEmpty) return;
//
//     await Future.wait(
//       organizationIds.map(_getLocatorListByOrganization),
//     );
//   }
//
//   Future<void> _getLocatorListByOrganization(int organizationId) async {
//     if (organizationId <= 0) return;
//
// // Already loaded or currently loading.
//     if (_locatorItemsByOrg.containsKey(organizationId) ||
//         _loadingLocatorOrgIds.contains(organizationId)) {
//       return;
//     }
//
//     if (mounted) {
//       setState(() {
//         _loadingLocatorOrgIds.add(organizationId);
//         _locatorLoadErrorsByOrg.remove(organizationId);
//       });
//     }
//
//     try {
//       final uri = Uri.parse(
//         "$_baseUrl/po/Multiple_Item_GRN_List",
//       ).replace(
//         queryParameters: {
//           "P_ORGANIZATION_ID": organizationId.toString(),
//         },
//       );
//
//       debugPrint("==========================================");
//       debugPrint("✅ GRN Locator List PUT API");
//       debugPrint("✅ URL             => $uri");
//       debugPrint("✅ Organization ID => $organizationId");
//       debugPrint("==========================================");
//
//       final response = await http.put(
//         uri,
//         headers: const {
//           "Accept": "application/json",
//         },
//       ).timeout(
//         const Duration(seconds: 30),
//       );
//
//       debugPrint("Locator PUT Status Code   => ${response.statusCode}");
//       debugPrint("Locator PUT Response Body => ${response.body}");
//
//       if (!mounted) return;
//
//       if (response.statusCode < 200 || response.statusCode >= 300) {
//         setState(() {
//           _locatorLoadErrorsByOrg[organizationId] =
//           "Locator API Error: ${response.statusCode}";
//         });
//         return;
//       }
//
//       dynamic decodedResponse;
//
//       try {
//         decodedResponse = jsonDecode(response.body);
//       } catch (_) {
//         setState(() {
//           _locatorLoadErrorsByOrg[organizationId] =
//           "Invalid locator API JSON response";
//         });
//         return;
//       }
//
//       if (decodedResponse is! Map<String, dynamic>) {
//         setState(() {
//           _locatorLoadErrorsByOrg[organizationId] =
//           "Invalid locator API response format";
//         });
//         return;
//       }
//
//       final result = GrnLocatorListResponse.fromJson(decodedResponse);
//
//       if (result.statusCode != 200 ||
//           result.returnStatus.toUpperCase() != "S") {
//         setState(() {
//           _locatorLoadErrorsByOrg[organizationId] =
//           "Locator list load failed. Status: ${result.returnStatus}";
//         });
//         return;
//       }
//
//       setState(() {
//         _locatorItemsByOrg[organizationId] = result.items;
//
//         if (result.items.isEmpty) {
//           _locatorLoadErrorsByOrg[organizationId] =
//           "No locator found for organization $organizationId";
//         } else {
//           _locatorLoadErrorsByOrg.remove(organizationId);
//         }
//       });
//     } catch (e, stackTrace) {
//       debugPrint("❌ GRN Locator List PUT Error => $e");
//       debugPrint("$stackTrace");
//
//       if (!mounted) return;
//
//       setState(() {
//         _locatorLoadErrorsByOrg[organizationId] =
//         "Locator load failed: $e";
//       });
//     } finally {
//       if (!mounted) return;
//
//       setState(() {
//         _loadingLocatorOrgIds.remove(organizationId);
//       });
//     }
//   }
//
//   Future<void> _retryLocatorLoad(int organizationId) async {
//     if (!mounted) return;
//
//     setState(() {
//       _locatorItemsByOrg.remove(organizationId);
//       _locatorLoadErrorsByOrg.remove(organizationId);
//     });
//
//     await _getLocatorListByOrganization(organizationId);
//   }
//
//   bool _isItemSelected(MultipleItemGrnListItem item) {
//     return _selectedItems.contains(item);
//   }
//
//   bool get _isAllSelected {
//     return _grnItems.isNotEmpty &&
//         _selectedItems.length == _grnItems.length;
//   }
//
//   void _toggleItemSelection(MultipleItemGrnListItem item) {
//     if (_isSubmitting) return;
//
//     setState(() {
//       if (_selectedItems.contains(item)) {
//         _selectedItems.remove(item);
//       } else {
//         _selectedItems.add(item);
//       }
//     });
//   }
//
//   void _toggleSelectAllItems() {
//     if (_isSubmitting) return;
//
//     setState(() {
//       if (_isAllSelected) {
//         _selectedItems.clear();
//       } else {
//         _selectedItems = _grnItems.toSet();
//       }
//     });
//   }
//
//   Future<void> _getMultipleItemGrnList() async {
//     if (!_loadFormKey.currentState!.validate()) return;
//
//     FocusScope.of(context).unfocus();
//
// // Receipt Number field-er value-i API-r p_grn_no parameter-e jabe.
//     final String grnNo = _receiptNumController.text.trim();
//
//     _clearDeliverQtyControllers();
//     _clearLocatorState();
//
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//       _loadedReceiptNum = grnNo;
//       _multipleItemGrnListResponse = null;
//       _grnItems = [];
//       _selectedItems.clear();
//     });
//
//     try {
//       final uri = Uri.parse(
//         "$_baseUrl/po/Multiple_Item_GRN_List",
//       ).replace(
//         queryParameters: {
//           "p_grn_no": grnNo,
//         },
//       );
//
//       debugPrint("==========================================");
//       debugPrint("✅ Multiple Item GRN List POST API");
//       debugPrint("✅ URL    => $uri");
//       debugPrint("✅ GRN No => $grnNo");
//       debugPrint("==========================================");
//
// // API POST, but body lage na. p_grn_no query parameter hisebe jacche.
//       final response = await http.post(
//         uri,
//         headers: const {
//           "Accept": "application/json",
//         },
//       ).timeout(
//         const Duration(seconds: 30),
//       );
//
//       debugPrint("==========================================");
//       debugPrint("POST Status Code   => ${response.statusCode}");
//       debugPrint("POST Response Body => ${response.body}");
//       debugPrint("==========================================");
//
//       if (!mounted) return;
//
//       if (response.statusCode < 200 || response.statusCode >= 300) {
//         setState(() {
//           _errorMessage =
//           "API Error: ${response.statusCode}\n\n"
//               "URL:\n$uri\n\n"
//               "Response:\n${response.body}";
//         });
//         return;
//       }
//
//       dynamic decodedResponse;
//
//       try {
//         decodedResponse = jsonDecode(response.body);
//       } catch (_) {
//         setState(() {
//           _errorMessage =
//           "Invalid JSON response.\n\n"
//               "URL:\n$uri\n\n"
//               "Response:\n${response.body}";
//         });
//         return;
//       }
//
//       if (decodedResponse is! Map<String, dynamic>) {
//         setState(() {
//           _errorMessage =
//           "Invalid API response format. Expected JSON object.\n\n"
//               "URL:\n$uri";
//         });
//         return;
//       }
//
//       final result = MultipleItemGrnListResponse.fromJson(decodedResponse);
//
//       if (result.statusCode != 200 ||
//           result.returnStatus.toUpperCase() != "S") {
//         setState(() {
//           _multipleItemGrnListResponse = result;
//           _errorMessage =
//           "No data found or invalid response.\n\n"
//               "Body Status Code: ${result.statusCode}\n"
//               "Return Status: ${result.returnStatus}\n"
//               "Message: ${result.message}\n\n"
//               "Response:\n${response.body}";
//         });
//         return;
//       }
//
//       if (result.items.isEmpty) {
//         setState(() {
//           _multipleItemGrnListResponse = result;
//           _grnItems = [];
//           _selectedItems.clear();
//           _errorMessage = result.message.isNotEmpty
//               ? result.message
//               : "No item found.";
//         });
//         return;
//       }
//
//       _createDeliverQtyControllers(result.items);
//
//       setState(() {
//         _multipleItemGrnListResponse = result;
//         _grnItems = result.items;
//
// // API selected=Y pathale initial selection preserve korbe.
//         _selectedItems = result.items
//             .where((item) => item.selected.toUpperCase() == "Y")
//             .toSet();
//
//         _errorMessage = null;
//       });
//
// // Load dropdown locator options using each item's organization_id.
//       await _loadLocatorListsForItems(result.items);
//     } catch (e, stackTrace) {
//       debugPrint("❌ Multiple Item GRN List POST Error => $e");
//       debugPrint("$stackTrace");
//
//       if (!mounted) return;
//
//       setState(() {
//         _errorMessage = "Something went wrong:\n$e";
//       });
//     } finally {
//       if (!mounted) return;
//
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }
//
//   Future<void> _submitSelectedItems() async {
//     FocusScope.of(context).unfocus();
//
//     if (_selectedItems.isEmpty) {
//       _showSnackBar("Minimum 1 ta item select korte hobe");
//       return;
//     }
//
//     if (!_listFormKey.currentState!.validate()) {
//       return;
//     }
//
//     // ============================================================
//     // SELECTED ITEMS
//     // ============================================================
//     final List<MultipleItemGrnListItem> selectedItems = _grnItems
//         .where((item) => _selectedItems.contains(item))
//         .toList();
//
//     // ============================================================
//     // GRN NO
//     // ============================================================
//     final String apiGrnNo =
//         _multipleItemGrnListResponse?.grnNo.trim() ?? "";
//
//     final String grnNo = apiGrnNo.isNotEmpty
//         ? apiGrnNo
//         : (_loadedReceiptNum ?? _receiptNumController.text.trim());
//
//     if (grnNo.isEmpty) {
//       _showSnackBar("GRN No পাওয়া যায়নি");
//       return;
//     }
//
//     // ============================================================
//     // CREATE LINES
//     // ============================================================
//     final List<Map<String, dynamic>> lines = [];
//
//     for (final item in selectedItems) {
//       // ----------------------------------------------------------
//       // DELIVER QTY
//       // ----------------------------------------------------------
//       final TextEditingController qtyController =
//       _getDeliverQtyController(item);
//
//       final num deliverQty =
//           num.tryParse(qtyController.text.trim()) ?? 0;
//
//       // ----------------------------------------------------------
//       // PARENT TXN ID
//       // ----------------------------------------------------------
//       final int parentTxnId = item.parentTxnId;
//
//       if (parentTxnId <= 0) {
//         _showSnackBar(
//           "Item ${item.itemCode} er Parent Txn ID পাওয়া যায়নি",
//         );
//         return;
//       }
//
//       // ----------------------------------------------------------
//       // SELECTED LOCATOR ID
//       // ----------------------------------------------------------
//       final int locatorId =
//           _selectedLocatorIdByItem[item] ?? 0;
//
//       if (locatorId <= 0) {
//         _showSnackBar(
//           "Item ${item.itemCode} er Locator select korte hobe",
//         );
//         return;
//       }
//
//       // ----------------------------------------------------------
//       // FIND SELECTED LOCATOR OBJECT
//       // ----------------------------------------------------------
//       final List<GrnLocatorItem> locatorList =
//           _locatorItemsByOrg[item.organizationId] ??
//               <GrnLocatorItem>[];
//
//       GrnLocatorItem? selectedLocator;
//
//       for (final locator in locatorList) {
//         if (locator.locatorId == locatorId) {
//           selectedLocator = locator;
//           break;
//         }
//       }
//
//       if (selectedLocator == null) {
//         _showSnackBar(
//           "Item ${item.itemCode} er selected Locator পাওয়া যায়নি",
//         );
//         return;
//       }
//
//       // ----------------------------------------------------------
//       // FULL LOCATOR
//       // ----------------------------------------------------------
//       final String fullLocator =
//       selectedLocator.fullLocator.trim();
//
//       if (fullLocator.isEmpty) {
//         _showSnackBar(
//           "Item ${item.itemCode} er FULL_LOCATOR পাওয়া যায়নি",
//         );
//         return;
//       }
//
//       // ----------------------------------------------------------
//       // QTY VALIDATION
//       // ----------------------------------------------------------
//       if (deliverQty <= 0) {
//         _showSnackBar(
//           "Item ${item.itemCode} er Deliver Qty 0 er cheye boro hote hobe",
//         );
//         return;
//       }
//
//       if (deliverQty > item.readyDeliverQty) {
//         _showSnackBar(
//           "Item ${item.itemCode} er Deliver Qty "
//               "Ready Qty (${_formatNum(item.readyDeliverQty)}) "
//               "er cheye boro hote parbe na",
//         );
//         return;
//       }
//
//       // ==========================================================
//       // NEW API LINE
//       // ==========================================================
//       final Map<String, dynamic> line = {
//         "parent_txn_id": parentTxnId,
//         "locator_id": locatorId,
//         "FULL_LOCATOR": fullLocator,
//         "deliver_qty": deliverQty,
//       };
//
//       lines.add(line);
//
//       print("---------------------------------------------");
//       print("✅ NEW POST LINE");
//       print("Item Code      => ${item.itemCode}");
//       print("Parent Txn ID  => $parentTxnId");
//       print("Locator ID     => $locatorId");
//       print("FULL LOCATOR   => $fullLocator");
//       print("Deliver Qty    => $deliverQty");
//       print("---------------------------------------------");
//     }
//
//     if (lines.isEmpty) {
//       _showSnackBar("No line found for submit");
//       return;
//     }
//
//     // ============================================================
//     // NEW API REQUEST BODY
//     // ============================================================
//     final Map<String, dynamic> requestBody = {
//       "grn_no": grnNo,
//       "user_name": loggedUser.userId.toString(),
//       "lines": lines,
//     };
//
//     // ============================================================
//     // IMPORTANT:
//     // THIS IS THE NEW POST API
//     // ============================================================
//     final Uri uri = Uri.parse(
//       "$_baseUrl/po/Multipule_no_lot_item_grn",
//     );
//
//     final String jsonBody = jsonEncode(requestBody);
//
//     final String prettyBody =
//     const JsonEncoder.withIndent("  ").convert(requestBody);
//
//     // ============================================================
//     // PRINT EXACT REQUEST
//     // ============================================================
//     print("");
//     print("======================================================");
//     print("🚀 NEW MULTIPLE NO LOT ITEM GRN POST API");
//     print("======================================================");
//
//     print("METHOD => POST");
//     print("URL => $uri");
//
//     print("------------------------------------------------------");
//     print("HEADERS =>");
//     print({
//       "Accept": "application/json",
//       "Content-Type": "application/json",
//     });
//
//     print("------------------------------------------------------");
//     print("📦 POST REQUEST BODY =>");
//     print(prettyBody);
//
//     print("======================================================");
//
//     debugPrint(
//       "POST REQUEST BODY => $jsonBody",
//       wrapWidth: 1024,
//     );
//
//     if (!mounted) return;
//
//     setState(() {
//       _isSubmitting = true;
//     });
//
//     try {
//       // ==========================================================
//       // POST API CALL
//       // ==========================================================
//       final http.Response response = await http
//           .post(
//         uri,
//         headers: const {
//           "Accept": "application/json",
//           "Content-Type": "application/json",
//         },
//         body: jsonBody,
//       )
//           .timeout(
//         const Duration(seconds: 220),
//       );
//
//       // ==========================================================
//       // PRINT RESPONSE
//       // ==========================================================
//       print("");
//       print("======================================================");
//       print("📥 NEW GRN POST API RESPONSE");
//       print("======================================================");
//
//       print("HTTP STATUS CODE => ${response.statusCode}");
//
//       print("------------------------------------------------------");
//       print("RESPONSE HEADERS =>");
//       print(response.headers);
//
//       print("------------------------------------------------------");
//       print("RAW RESPONSE BODY =>");
//       print(response.body);
//
//       print("======================================================");
//
//       debugPrint(
//         "POST RESPONSE BODY => ${response.body}",
//         wrapWidth: 1024,
//       );
//
//       if (!mounted) return;
//
//       dynamic decodedResponse;
//
//       if (response.body.trim().isEmpty) {
//         decodedResponse = <String, dynamic>{};
//       } else {
//         try {
//           decodedResponse = jsonDecode(response.body);
//         } catch (e) {
//           print("❌ JSON DECODE ERROR => $e");
//           decodedResponse = response.body;
//         }
//       }
//
//       // ==========================================================
//       // PRINT DECODED RESPONSE
//       // ==========================================================
//       if (decodedResponse is Map ||
//           decodedResponse is List) {
//         try {
//           final String prettyResponse =
//           const JsonEncoder.withIndent("  ")
//               .convert(decodedResponse);
//
//           print("------------------------------------------------------");
//           print("📥 DECODED RESPONSE =>");
//           print(prettyResponse);
//           print("------------------------------------------------------");
//         } catch (_) {}
//       }
//
//       // ==========================================================
//       // HTTP STATUS CHECK
//       // ==========================================================
//       if (response.statusCode < 200 ||
//           response.statusCode >= 300) {
//         await _showSingleErrorDialog(
//           "GRN submit failed.\n\n"
//               "HTTP Status: ${response.statusCode}\n\n"
//               "${_getResponseMessage(decodedResponse)}",
//         );
//
//         return;
//       }
//
//       // ==========================================================
//       // BODY STATUS CHECK
//       // ==========================================================
//       if (decodedResponse is Map<String, dynamic>) {
//         final int statusCode =
//         MultipleItemGrnListResponse._asInt(
//           decodedResponse["status_code"],
//         );
//
//         final String returnStatus =
//             decodedResponse["return_status"]
//                 ?.toString()
//                 .trim()
//                 .toUpperCase() ??
//                 "";
//
//         final String requestStatus =
//             decodedResponse["request_status"]
//                 ?.toString()
//                 .trim()
//                 .toUpperCase() ??
//                 "";
//
//         final String message =
//             decodedResponse["message"]
//                 ?.toString()
//                 .trim() ??
//                 "";
//
//         print("BODY STATUS CODE => $statusCode");
//         print("RETURN STATUS    => $returnStatus");
//         print("REQUEST STATUS   => $requestStatus");
//         print("MESSAGE          => $message");
//
//         // Error response
//         if (statusCode != 200 ||
//             returnStatus == "E" ||
//             returnStatus == "ERROR" ||
//             requestStatus == "ERROR" ||
//             requestStatus == "FAILED" ||
//             requestStatus == "FAILURE") {
//           await _showSingleErrorDialog(
//             "GRN submit failed.\n\n"
//                 "HTTP Status: ${response.statusCode}\n"
//                 "Status Code: $statusCode\n"
//                 "Return Status: "
//                 "${returnStatus.isEmpty ? "-" : returnStatus}\n"
//                 "Request Status: "
//                 "${requestStatus.isEmpty ? "-" : requestStatus}\n\n"
//                 "Message:\n$message",
//           );
//
//           return;
//         }
//
//         // Success
//         await _showSingleSuccessDialog(
//           message.isEmpty
//               ? "Selected item(s) successfully submitted."
//               : message,
//         );
//       } else {
//         await _showSingleSuccessDialog(
//           "Selected item(s) successfully submitted.",
//         );
//       }
//
//       if (!mounted) return;
//
//       setState(() {
//         _selectedItems.clear();
//       });
//
//       // Reload GRN
//       await _getMultipleItemGrnList();
//     } catch (e, stackTrace) {
//       print("");
//       print("======================================================");
//       print("❌ NEW GRN POST API EXCEPTION");
//       print("======================================================");
//       print("ERROR => $e");
//       print("STACK TRACE =>");
//       print(stackTrace);
//       print("======================================================");
//
//       if (!mounted) return;
//
//       await _showSingleErrorDialog(
//         "Something went wrong:\n$e",
//       );
//     } finally {
//       if (!mounted) return;
//
//       setState(() {
//         _isSubmitting = false;
//       });
//     }
//   }
//
//   void _printLongLog(String text) {
//     const int chunkSize = 800;
//
//     if (text.isEmpty) {
//       debugPrint("");
//       return;
//     }
//
//     for (int start = 0; start < text.length; start += chunkSize) {
//       final int end = (start + chunkSize < text.length)
//           ? start + chunkSize
//           : text.length;
//       debugPrint(text.substring(start, end));
//     }
//   }
//
//   bool _isNewGrnSubmitSuccess({
//     required int httpStatusCode,
//     required dynamic decodedResponse,
//   }) {
//     if (httpStatusCode < 200 || httpStatusCode >= 300) {
//       return false;
//     }
//
//     if (decodedResponse is! Map<String, dynamic>) {
//       return false;
//     }
//
//     final int bodyStatusCode = MultipleItemGrnListResponse._asInt(
//       decodedResponse["status_code"],
//     );
//
//     if (bodyStatusCode != 200) {
//       return false;
//     }
//
//     final String returnStatus =
//         decodedResponse["return_status"]?.toString().trim().toUpperCase() ??
//             "";
//
//     final String requestStatus =
//         decodedResponse["request_status"]?.toString().trim().toUpperCase() ??
//             "";
//
//     if (returnStatus.isNotEmpty &&
//         returnStatus != "S" &&
//         returnStatus != "SUCCESS") {
//       return false;
//     }
//
//     if (requestStatus == "ERROR" ||
//         requestStatus == "FAILED" ||
//         requestStatus == "FAILURE" ||
//         requestStatus == "F") {
//       return false;
//     }
//
//     return true;
//   }
//
//   bool _isPutApiSuccess({
//     required int httpStatusCode,
//     required dynamic decodedResponse,
//   }) {
//     if (httpStatusCode < 200 || httpStatusCode >= 300) {
//       return false;
//     }
//
//     if (decodedResponse is Map<String, dynamic>) {
//       final int bodyStatusCode = MultipleItemGrnListResponse._asInt(
//         decodedResponse["status_code"],
//       );
//
//       final String message =
//           decodedResponse["message"]?.toString().trim().toUpperCase() ?? "";
//
//       final String requestStatus =
//           decodedResponse["request_status"]?.toString().trim().toUpperCase() ??
//               "";
//
//       if (bodyStatusCode == 200 && message == "SUCCESS") {
//         if (requestStatus.isEmpty || requestStatus == "COMPLETE/NORMAL") {
//           return true;
//         }
//       }
//
//       return false;
//     }
//
//     return false;
//   }
//
//   String _getResponseMessage(dynamic decodedResponse) {
//     if (decodedResponse is Map<String, dynamic>) {
//       return decodedResponse["message"]?.toString() ??
//           decodedResponse["errmsg"]?.toString() ??
//           decodedResponse["error"]?.toString() ??
//           _prettyJson(decodedResponse);
//     }
//
//     return decodedResponse.toString();
//   }
//
//   String _getRequestId(dynamic decodedResponse) {
//     if (decodedResponse is Map<String, dynamic>) {
//       return decodedResponse["request_id"]?.toString() ?? "";
//     }
//
//     return "";
//   }
//
//   String _getRequestStatus(dynamic decodedResponse) {
//     if (decodedResponse is Map<String, dynamic>) {
//       return decodedResponse["request_status"]?.toString() ?? "";
//     }
//
//     return "";
//   }
//
//   Future<void> _showSubmitResultDialog(
//       List<MultipleItemGrnPutResult> results,
//       ) async {
//     if (!mounted) return;
//
//     final int successCount = results.where((result) => result.isSuccess).length;
//     final int failedCount = results.length - successCount;
//     final bool allSuccess = failedCount == 0;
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
//                 allSuccess ? Icons.check_circle : Icons.error,
//                 color: allSuccess ? Colors.green : Colors.red,
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: Text(
//                   allSuccess ? "Success" : "Partial/Failed",
//                   style: TextStyle(
//                     fontWeight: FontWeight.w800,
//                     color: allSuccess ? Colors.green : Colors.red,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           content: SizedBox(
//             width: double.maxFinite,
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   "Total: ${results.length} | Success: $successCount | Failed: $failedCount",
//                   style: const TextStyle(
//                     fontSize: 13,
//                     fontWeight: FontWeight.w800,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 ConstrainedBox(
//                   constraints: const BoxConstraints(
//                     maxHeight: 330,
//                   ),
//                   child: ListView.separated(
//                     shrinkWrap: true,
//                     itemCount: results.length,
//                     separatorBuilder: (_, __) => const Divider(height: 16),
//                     itemBuilder: (context, index) {
//                       final result = results[index];
//
//                       return Row(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Icon(
//                             result.isSuccess
//                                 ? Icons.check_circle
//                                 : Icons.cancel,
//                             size: 18,
//                             color: result.isSuccess ? Colors.green : Colors.red,
//                           ),
//                           const SizedBox(width: 8),
//                           Expanded(
//                             child: Text(
//                               "Receive Txn ID: ${result.receiveTxnId}\n"
//                                   "Qty: ${_formatNum(result.qty)} | HTTP Status: ${result.httpStatusCode}\n"
//                                   "Message: ${result.message}\n"
//                                   "Request ID: ${result.requestId.isEmpty ? "-" : result.requestId}\n"
//                                   "Request Status: ${result.requestStatus.isEmpty ? "-" : result.requestStatus}",
//                               style: const TextStyle(
//                                 fontSize: 12.5,
//                                 fontWeight: FontWeight.w600,
//                                 color: Colors.black87,
//                               ),
//                             ),
//                           ),
//                         ],
//                       );
//                     },
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.pop(dialogContext);
//               },
//               child: const Text(
//                 "OK",
//                 style: TextStyle(
//                   fontWeight: FontWeight.w800,
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   Future<void> _showSingleSuccessDialog(String message) async {
//     if (!mounted) return;
//
//     await showDialog<void>(
//       context: context,
//       barrierDismissible: false,
//       builder: (dialogContext) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(14),
//           ),
//           title: const Row(
//             children: [
//               Icon(
//                 Icons.check_circle,
//                 color: Colors.green,
//               ),
//               SizedBox(width: 8),
//               Text(
//                 "Success",
//                 style: TextStyle(
//                   fontWeight: FontWeight.w800,
//                   color: Colors.green,
//                 ),
//               ),
//             ],
//           ),
//           content: Text(
//             message,
//             style: const TextStyle(
//               fontSize: 13,
//               fontWeight: FontWeight.w600,
//               color: Colors.black87,
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.pop(dialogContext);
//               },
//               child: const Text(
//                 "OK",
//                 style: TextStyle(
//                   fontWeight: FontWeight.w800,
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   Future<void> _showSingleErrorDialog(String message) async {
//     if (!mounted) return;
//
//     await showDialog<void>(
//       context: context,
//       builder: (dialogContext) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(14),
//           ),
//           title: const Row(
//             children: [
//               Icon(
//                 Icons.error,
//                 color: Colors.red,
//               ),
//               SizedBox(width: 8),
//               Text(
//                 "Failed",
//                 style: TextStyle(
//                   fontWeight: FontWeight.w800,
//                   color: Colors.red,
//                 ),
//               ),
//             ],
//           ),
//           content: Text(
//             message,
//             style: const TextStyle(
//               fontSize: 13,
//               fontWeight: FontWeight.w600,
//               color: Colors.black87,
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.pop(dialogContext);
//               },
//               child: const Text(
//                 "OK",
//                 style: TextStyle(
//                   fontWeight: FontWeight.w800,
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   String _formatNum(num value) {
//     if (value % 1 == 0) {
//       return value.toInt().toString();
//     }
//     return value.toString();
//   }
//
//   String _prettyJson(dynamic data) {
//     try {
//       return const JsonEncoder.withIndent("  ").convert(data);
//     } catch (_) {
//       return data.toString();
//     }
//   }
//
//   num get _totalQuantity {
//     num total = 0;
//
//     for (final item in _grnItems) {
//       total += item.readyDeliverQty;
//     }
//
//     return total;
//   }
//
//   void _showSnackBar(String message) {
//     if (!mounted) return;
//
//     ScaffoldMessenger.of(context).hideCurrentSnackBar();
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         duration: const Duration(seconds: 2),
//       ),
//     );
//   }
//
//   void _handleDeliverQtyChange({
//     required MultipleItemGrnListItem item,
//     required String value,
//   }) {
//     final controller = _getDeliverQtyController(item);
//
//     if (value.trim().isEmpty) return;
//
//     final inputQty = num.tryParse(value.trim());
//
//     if (inputQty == null) return;
//
//     if (inputQty > item.readyDeliverQty) {
//       controller.text = _formatNum(item.readyDeliverQty);
//       controller.selection = TextSelection.fromPosition(
//         TextPosition(offset: controller.text.length),
//       );
//
//       _showSnackBar(
//         "Deliver Qty Ready Deliver Qty "
//             "(${_formatNum(item.readyDeliverQty)}) er cheye boro hote parbe na",
//       );
//     }
//   }
//
//   List<Map<String, dynamic>> getEditedDeliverQtyList() {
//     return _grnItems.map((item) {
//       final controller = _deliverQtyControllers[item];
//       final deliverQty = num.tryParse(controller?.text.trim() ?? "0") ?? 0;
//
//       return {
//         "selected": _selectedItems.contains(item) ? "Y" : "N",
//         "grn_no": item.grnNo,
//         "item_code": item.itemCode,
//         "item_description": item.itemDescription,
//         "inventory_item_id": item.inventoryItemId,
//         "organization_id": item.organizationId,
//         "organization_code": item.organizationCode,
//         "po_number": item.poNumber,
//         "po_header_id": item.poHeaderId,
//         "po_line_id": item.poLineId,
//         "po_line_location_id": item.poLineLocationId,
//         "po_distribution_id": item.poDistributionId,
//         "receive_txn_id": item.receiveTxnId,
//         "parent_txn_id": item.parentTxnId,
//         "parent_txn_type": item.parentTxnType,
//         "inspection_required_flag": item.inspectionRequiredFlag,
//         "received_qty": item.receivedQty,
//         "already_delivered_qty": item.alreadyDeliveredQty,
//         "pending_interface_qty": item.pendingInterfaceQty,
//         "ready_deliver_qty": item.readyDeliverQty,
//         "deliver_qty": deliverQty,
//         "locator_id": _selectedLocatorIdByItem[item],
//         "unit_of_measure": item.unitOfMeasure,
//         "delivery_status": item.deliveryStatus,
//       };
//     }).toList();
//   }
//
//   List<Map<String, dynamic>> getSelectedEditedDeliverQtyList() {
//     return _grnItems
//         .where(
//           (item) => _selectedItems.contains(item),
//     )
//         .map((item) {
//       final controller = _deliverQtyControllers[item];
//       final deliverQty = num.tryParse(controller?.text.trim() ?? "0") ?? 0;
//
//       return {
//         "selected": "Y",
//         "grn_no": item.grnNo,
//         "item_code": item.itemCode,
//         "item_description": item.itemDescription,
//         "inventory_item_id": item.inventoryItemId,
//         "organization_id": item.organizationId,
//         "organization_code": item.organizationCode,
//         "po_number": item.poNumber,
//         "po_header_id": item.poHeaderId,
//         "po_line_id": item.poLineId,
//         "po_line_location_id": item.poLineLocationId,
//         "po_distribution_id": item.poDistributionId,
//         "receive_txn_id": item.receiveTxnId,
//         "parent_txn_id": item.parentTxnId,
//         "parent_txn_type": item.parentTxnType,
//         "inspection_required_flag": item.inspectionRequiredFlag,
//         "received_qty": item.receivedQty,
//         "already_delivered_qty": item.alreadyDeliveredQty,
//         "pending_interface_qty": item.pendingInterfaceQty,
//         "ready_deliver_qty": item.readyDeliverQty,
//         "deliver_qty": deliverQty,
//         "locator_id": _selectedLocatorIdByItem[item],
//         "unit_of_measure": item.unitOfMeasure,
//         "delivery_status": item.deliveryStatus,
//       };
//     }).toList();
//   }
//
//   Widget _buildLoadForm() {
//     return Form(
//       key: _loadFormKey,
//       child: Container(
//         width: double.infinity,
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(14),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.05),
//               blurRadius: 10,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               "Multiple Item GRN List",
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w800,
//                 color: Colors.black87,
//               ),
//             ),
//             const SizedBox(height: 16),
//             TextFormField(
//               controller: _receiptNumController,
//               enabled: !_isSubmitting,
//               keyboardType: TextInputType.number,
//               textInputAction: TextInputAction.done,
//               inputFormatters: [
//                 FilteringTextInputFormatter.digitsOnly,
//               ],
//               decoration: InputDecoration(
//                 labelText: "Receipt Number",
//                 hintText: "Example: 527100030113",
//                 filled: true,
//                 fillColor: const Color(0xffF7F9FC),
//                 prefixIcon: const Icon(Icons.receipt_long),
//                 suffixIcon: _receiptNumController.text.trim().isNotEmpty
//                     ? IconButton(
//                   onPressed: _isSubmitting
//                       ? null
//                       : () {
//                     _receiptNumController.clear();
//                     _clearDeliverQtyControllers();
//                     _clearLocatorState();
//
//                     setState(() {
//                       _errorMessage = null;
//                       _loadedReceiptNum = null;
//                       _multipleItemGrnListResponse = null;
//                       _grnItems = [];
//                       _selectedItems.clear();
//                     });
//                   },
//                   icon: const Icon(Icons.clear),
//                 )
//                     : null,
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 enabledBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                   borderSide: BorderSide(
//                     color: Colors.grey.shade300,
//                   ),
//                 ),
//               ),
//               onChanged: (_) {
//                 setState(() {});
//               },
//               validator: (value) {
//                 if (value == null || value.trim().isEmpty) {
//                   return "Receipt Number required";
//                 }
//                 return null;
//               },
//               onFieldSubmitted: (_) {
//                 if (!_isLoading && !_isSubmitting) {
//                   _getMultipleItemGrnList();
//                 }
//               },
//             ),
//             const SizedBox(height: 18),
//             SizedBox(
//               width: double.infinity,
//               height: 48,
//               child: ElevatedButton.icon(
//                 onPressed:
//                 (_isLoading || _isSubmitting) ? null : _getMultipleItemGrnList,
//                 icon: _isLoading
//                     ? const SizedBox(
//                   height: 20,
//                   width: 20,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2,
//                     color: Colors.white,
//                   ),
//                 )
//                     : const Icon(Icons.search),
//                 label: Text(
//                   _isLoading ? "Loading..." : "Load GRN List",
//                   style: const TextStyle(
//                     fontSize: 15,
//                     fontWeight: FontWeight.w800,
//                   ),
//                 ),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xff1E5AA8),
//                   foregroundColor: Colors.white,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildHeaderInfo() {
//     if (_grnItems.isEmpty) return const SizedBox.shrink();
//
//     final firstItem = _grnItems.first;
//     final response = _multipleItemGrnListResponse;
//     final String displayGrnNo = response != null && response.grnNo.isNotEmpty
//         ? response.grnNo
//         : (_loadedReceiptNum ?? _receiptNumController.text.trim());
//
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(14),
//       margin: const EdgeInsets.only(bottom: 12),
//       decoration: BoxDecoration(
//         color: const Color(0xffEAF1FF),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: const Color(0xffBFD3FF)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             "GRN No: $displayGrnNo",
//             style: const TextStyle(
//               fontSize: 15,
//               fontWeight: FontWeight.w800,
//               color: Colors.black87,
//             ),
//           ),
//           const SizedBox(height: 6),
//           Text(
//             "Organization: ${firstItem.organizationCode}",
//             style: const TextStyle(
//               fontSize: 13,
//               fontWeight: FontWeight.w600,
//               color: Colors.black87,
//             ),
//           ),
//           const SizedBox(height: 6),
//           Text(
//             "Return Status: ${response?.returnStatus ?? "-"}",
//             style: const TextStyle(
//               fontSize: 13,
//               fontWeight: FontWeight.w600,
//               color: Colors.black87,
//             ),
//           ),
//           if ((response?.message ?? "").isNotEmpty) ...[
//             const SizedBox(height: 6),
//             Text(
//               "Message: ${response!.message}",
//               style: const TextStyle(
//                 fontSize: 13,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.black87,
//               ),
//             ),
//           ],
//           const SizedBox(height: 8),
//           Row(
//             children: [
//               Expanded(
//                 child: Text(
//                   "Total Lines: ${response?.totalLines ?? _grnItems.length} | "
//                       "Selected: ${_selectedItems.length} | "
//                       "Ready Qty: ${_formatNum(_totalQuantity)}",
//                   style: const TextStyle(
//                     fontSize: 13,
//                     fontWeight: FontWeight.w800,
//                     color: Color(0xff1E5AA8),
//                   ),
//                 ),
//               ),
//               TextButton.icon(
//                 onPressed: _isSubmitting ? null : _toggleSelectAllItems,
//                 icon: Icon(
//                   _isAllSelected
//                       ? Icons.check_box
//                       : Icons.check_box_outline_blank,
//                   size: 18,
//                 ),
//                 label: Text(
//                   _isAllSelected ? "Unselect All" : "Select All",
//                   style: const TextStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildInfoRow(String title, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 6),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 135,
//             child: Text(
//               title,
//               style: const TextStyle(
//                 fontSize: 12.5,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.black54,
//               ),
//             ),
//           ),
//           Expanded(
//             child: Text(
//               value,
//               style: const TextStyle(
//                 fontSize: 12.5,
//                 fontWeight: FontWeight.w700,
//                 color: Colors.black87,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildQtyBox({
//     required String title,
//     required String value,
//   }) {
//     return Expanded(
//       child: Container(
//         padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
//         decoration: BoxDecoration(
//           color: const Color(0xffF7F9FC),
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(color: Colors.grey.shade300),
//         ),
//         child: Column(
//           children: [
//             Text(
//               title,
//               textAlign: TextAlign.center,
//               style: const TextStyle(
//                 fontSize: 11,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.black54,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Text(
//               value,
//               textAlign: TextAlign.center,
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//               style: const TextStyle(
//                 fontSize: 14,
//                 fontWeight: FontWeight.w800,
//                 color: Colors.black87,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildEditableReceivedQtyBox(MultipleItemGrnListItem item) {
//     final controller = _getDeliverQtyController(item);
//
//     return Expanded(
//       child: Container(
//         padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
//         decoration: BoxDecoration(
//           color: const Color(0xffF7F9FC),
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(color: Colors.grey.shade300),
//         ),
//         child: Column(
//           children: [
//             const Text(
//               "Deliver Qty",
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 11,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.black54,
//               ),
//             ),
//             const SizedBox(height: 4),
//             TextFormField(
//               controller: controller,
//               enabled: !_isSubmitting,
//               keyboardType: const TextInputType.numberWithOptions(
//                 decimal: true,
//               ),
//               textAlign: TextAlign.center,
//               inputFormatters: [
//                 TextInputFormatter.withFunction(
//                       (oldValue, newValue) {
//                     if (newValue.text.isEmpty) return newValue;
//
//                     final bool isValid = RegExp(
//                       r'^\d*\.?\d{0,3}$',
//                     ).hasMatch(newValue.text);
//
//                     return isValid ? newValue : oldValue;
//                   },
//                 ),
//               ],
//               style: const TextStyle(
//                 fontSize: 14,
//                 fontWeight: FontWeight.w800,
//                 color: Colors.black87,
//               ),
//               decoration: const InputDecoration(
//                 isDense: true,
//                 contentPadding: EdgeInsets.symmetric(
//                   vertical: 4,
//                   horizontal: 4,
//                 ),
//                 border: InputBorder.none,
//                 errorStyle: TextStyle(
//                   fontSize: 9,
//                   height: 0.8,
//                 ),
//               ),
//               onChanged: (value) {
//                 _handleDeliverQtyChange(
//                   item: item,
//                   value: value,
//                 );
//               },
//               validator: (value) {
//                 final bool selected = _isItemSelected(item);
//
//                 if (!selected) return null;
//
//                 if (value == null || value.trim().isEmpty) {
//                   return "Required";
//                 }
//
//                 final inputQty = num.tryParse(value.trim());
//
//                 if (inputQty == null || inputQty <= 0) {
//                   return "Invalid";
//                 }
//
//                 if (inputQty > item.readyDeliverQty) {
//                   return "Max ${_formatNum(item.readyDeliverQty)}";
//                 }
//
//                 return null;
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildLocatorDropdown(MultipleItemGrnListItem item) {
//     final int organizationId = item.organizationId;
//     final bool isLoading = _loadingLocatorOrgIds.contains(organizationId);
//     final String? loadError = _locatorLoadErrorsByOrg[organizationId];
//     final List<GrnLocatorItem> locators =
//         _locatorItemsByOrg[organizationId] ?? const <GrnLocatorItem>[];
//
//     final int? selectedLocatorId =
//     _selectedLocatorIdByItem[item];
//
//     final bool selectedValueExists = selectedLocatorId != null &&
//         locators.any((locator) => locator.locatorId == selectedLocatorId);
//
//     if (isLoading) {
//       return Container(
//         width: double.infinity,
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//         decoration: BoxDecoration(
//           color: const Color(0xffF7F9FC),
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(color: Colors.grey.shade300),
//         ),
//         child: const Row(
//           children: [
//             SizedBox(
//               height: 18,
//               width: 18,
//               child: CircularProgressIndicator(strokeWidth: 2),
//             ),
//             SizedBox(width: 10),
//             Expanded(
//               child: Text(
//                 "Loading locators...",
//                 style: TextStyle(
//                   fontSize: 13,
//                   fontWeight: FontWeight.w600,
//                   color: Colors.black54,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       );
//     }
//
//     if (loadError != null && locators.isEmpty) {
//       return Container(
//         width: double.infinity,
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: Colors.red.shade50,
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(color: Colors.red.shade200),
//         ),
//         child: Row(
//           children: [
//             const Icon(Icons.error_outline, color: Colors.red),
//             const SizedBox(width: 8),
//             Expanded(
//               child: Text(
//                 loadError,
//                 style: const TextStyle(
//                   fontSize: 12,
//                   fontWeight: FontWeight.w600,
//                   color: Colors.red,
//                 ),
//               ),
//             ),
//             TextButton(
//               onPressed: _isSubmitting
//                   ? null
//                   : () => _retryLocatorLoad(organizationId),
//               child: const Text("Retry"),
//             ),
//           ],
//         ),
//       );
//     }
//
//     return DropdownButtonFormField<int>(
//       key: ValueKey(
//         "locator_${item.receiveTxnId}_${selectedLocatorId ?? 0}_${locators.length}",
//       ),
//       value: selectedValueExists ? selectedLocatorId : null,
//       isExpanded: true,
//       menuMaxHeight: 350,
//       decoration: InputDecoration(
//         labelText: "Locator",
//         hintText: "Select Locator",
//         prefixIcon: const Icon(Icons.location_on_outlined),
//         filled: true,
//         fillColor: const Color(0xffF7F9FC),
//         isDense: true,
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: BorderSide(
//             color: Colors.grey.shade300,
//           ),
//         ),
//       ),
//       items: locators.map((locator) {
//         return DropdownMenuItem<int>(
//           value: locator.locatorId,
//           child: Tooltip(
//             message:
//             "${locator.fullLocator}\n${locator.subinventoryCode}\n${locator.description}",
//             child: Text(
//               "${locator.subinventoryCode} | ${locator.fullLocator}  [${locator.locatorId}]",
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//               style: const TextStyle(
//                 fontSize: 12.5,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//         );
//       }).toList(),
//       onChanged: (_isSubmitting || locators.isEmpty)
//           ? null
//           : (value) {
//         setState(() {
//           _selectedLocatorIdByItem[item] = value;
//         });
//       },
//       validator: (value) {
//         if (!_isItemSelected(item)) {
//           return null;
//         }
//
//         if (value == null || value <= 0) {
//           return "Locator required";
//         }
//
//         return null;
//       },
//     );
//   }
//
//   Widget _buildGrnItemCard({
//     required MultipleItemGrnListItem item,
//     required int index,
//   }) {
//     final bool selected = _isItemSelected(item);
//
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: selected ? const Color(0xffF0F7FF) : Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(
//           color: selected ? const Color(0xff1E5AA8) : Colors.grey.shade300,
//           width: selected ? 1.5 : 1,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               GestureDetector(
//                 onTap: _isSubmitting ? null : () => _toggleItemSelection(item),
//                 child: Container(
//                   height: 36,
//                   width: 36,
//                   alignment: Alignment.center,
//                   decoration: BoxDecoration(
//                     color: selected
//                         ? const Color(0xff0D47A1)
//                         : const Color(0xff1E5AA8),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Text(
//                     (index + 1).toString(),
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.w800,
//                       fontSize: 13,
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: GestureDetector(
//                   onTap: _isSubmitting ? null : () => _toggleItemSelection(item),
//                   behavior: HitTestBehavior.opaque,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         item.itemCode,
//                         style: const TextStyle(
//                           fontSize: 15,
//                           fontWeight: FontWeight.w800,
//                           color: Colors.black87,
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         item.itemDescription,
//                         style: const TextStyle(
//                           fontSize: 12.5,
//                           fontWeight: FontWeight.w600,
//                           color: Colors.black54,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               Checkbox(
//                 value: selected,
//                 activeColor: const Color(0xff1E5AA8),
//                 onChanged: _isSubmitting
//                     ? null
//                     : (_) {
//                   _toggleItemSelection(item);
//                 },
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildQtyBox(
//                 title: "Received",
//                 value: _formatNum(item.receivedQty),
//               ),
//               const SizedBox(width: 8),
//               _buildQtyBox(
//                 title: "Ready",
//                 value: _formatNum(item.readyDeliverQty),
//               ),
//               const SizedBox(width: 8),
//               _buildEditableReceivedQtyBox(item),
//             ],
//           ),
//           const SizedBox(height: 12),
//           _buildLocatorDropdown(item),
//           const SizedBox(height: 12),
//           _buildInfoRow("GRN No", item.grnNo),
//           _buildInfoRow("PO Number", item.poNumber),
// // _buildInfoRow("Receive Txn ID", item.receiveTxnId.toString()),
// // _buildInfoRow("Parent Txn ID", item.parentTxnId.toString()),
// // _buildInfoRow("Parent Txn Type", item.parentTxnType),
// // _buildInfoRow("Inventory Item ID", item.inventoryItemId.toString()),
//           _buildInfoRow(
//             "Organization",
//             "${item.organizationCode} (${item.organizationId})",
//           ),
// // _buildInfoRow("PO Header ID", item.poHeaderId.toString()),
// // _buildInfoRow("PO Line ID", item.poLineId.toString()),
// // _buildInfoRow("Line Location", item.poLineLocationId.toString()),
// // _buildInfoRow("Distribution ID", item.poDistributionId.toString()),
// // _buildInfoRow(
// //   "Already Delivered",
// //   _formatNum(item.alreadyDeliveredQty),
// // ),
// // _buildInfoRow(
// //   "Pending Interface",
// //   _formatNum(item.pendingInterfaceQty),
// // ),
//           _buildInfoRow("UOM", item.unitOfMeasure),
// // _buildInfoRow("Inspection", item.inspectionRequiredFlag),
// // _buildInfoRow("Delivery Status", item.deliveryStatus),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildSelectedSummary() {
//     if (_grnItems.isEmpty) return const SizedBox.shrink();
//
//     return Container(
//       width: double.infinity,
//       margin: const EdgeInsets.only(top: 14),
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: Colors.grey.shade300),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               const Icon(
//                 Icons.check_circle_outline,
//                 color: Color(0xff1E5AA8),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Text(
//                   "Selected Items: ${_selectedItems.length}",
//                   style: const TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w800,
//                     color: Color(0xff1E5AA8),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           SizedBox(
//             width: double.infinity,
//             height: 46,
//             child: ElevatedButton.icon(
//               onPressed: _isSubmitting ? null : _submitSelectedItems,
//               icon: _isSubmitting
//                   ? const SizedBox(
//                 height: 18,
//                 width: 18,
//                 child: CircularProgressIndicator(
//                   strokeWidth: 2,
//                   color: Colors.white,
//                 ),
//               )
//                   : const Icon(Icons.send),
//               label: Text(
//                 _isSubmitting ? "Submitting..." : "Submit Selected Items",
//                 style: const TextStyle(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w800,
//                 ),
//               ),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xff1E5AA8),
//                 foregroundColor: Colors.white,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildResponseView() {
//     if (_errorMessage != null) {
//       return Container(
//         width: double.infinity,
//         padding: const EdgeInsets.all(14),
//         decoration: BoxDecoration(
//           color: Colors.red.shade50,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: Colors.red.shade200),
//         ),
//         child: Text(
//           _errorMessage!,
//           style: const TextStyle(
//             color: Colors.red,
//             fontWeight: FontWeight.w700,
//           ),
//         ),
//       );
//     }
//
//     if (_grnItems.isEmpty) {
//       return const SizedBox.shrink();
//     }
//
//     return Form(
//       key: _listFormKey,
//       child: Column(
//         children: [
//           _buildHeaderInfo(),
//           ListView.separated(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: _grnItems.length,
//             separatorBuilder: (_, __) => const SizedBox(height: 10),
//             itemBuilder: (context, index) {
//               final item = _grnItems[index];
//
//               return _buildGrnItemCard(
//                 item: item,
//                 index: index,
//               );
//             },
//           ),
//           _buildSelectedSummary(),
//         ],
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       backgroundColor: const Color(0xffEEF4FF),
//       appBar: CommonAppBar(appBartitle: "PO11${widget.fromName}"),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             children: [
//               _buildLoadForm(),
//               const SizedBox(height: 16),
//               _buildResponseView(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class MultipleItemGrnListResponse {
//   final int statusCode;
//   final String returnStatus;
//   final String grnNo;
//   final List<MultipleItemGrnListItem> items;
//   final int totalLines;
//   final String message;
//
//   MultipleItemGrnListResponse({
//     required this.statusCode,
//     required this.returnStatus,
//     required this.grnNo,
//     required this.items,
//     required this.totalLines,
//     required this.message,
//   });
//
//   factory MultipleItemGrnListResponse.fromJson(Map<String, dynamic> json) {
//     final rawItems = json["items"];
//
//     return MultipleItemGrnListResponse(
//       statusCode: _asInt(json["status_code"]),
//       returnStatus: json["return_status"]?.toString() ?? "",
//       grnNo: json["grn_no"]?.toString() ?? "",
//       items: rawItems is List
//           ? rawItems
//           .whereType<Map>()
//           .map(
//             (e) => MultipleItemGrnListItem.fromJson(
//           Map<String, dynamic>.from(e),
//         ),
//       )
//           .toList()
//           : <MultipleItemGrnListItem>[],
//       totalLines: _asInt(json["total_lines"]),
//       message: json["message"]?.toString() ?? "",
//     );
//   }
//
//   static int _asInt(dynamic value) {
//     if (value == null) return 0;
//     if (value is int) return value;
//     if (value is num) return value.toInt();
//     return int.tryParse(value.toString()) ?? 0;
//   }
// }
//
// class MultipleItemGrnListItem {
//   final String selected;
//   final String grnNo;
//   final String itemCode;
//   final String itemDescription;
//   final int inventoryItemId;
//   final int organizationId;
//   final String organizationCode;
//   final String poNumber;
//   final int poHeaderId;
//   final int poLineId;
//   final int poLineLocationId;
//   final int poDistributionId;
//   final int receiveTxnId;
//   final int parentTxnId;
//   final String parentTxnType;
//   final String inspectionRequiredFlag;
//   final num receivedQty;
//   final num alreadyDeliveredQty;
//   final num pendingInterfaceQty;
//   final num readyDeliverQty;
//   final num deliverQty;
//   final String unitOfMeasure;
//   final String deliveryStatus;
//
//   MultipleItemGrnListItem({
//     required this.selected,
//     required this.grnNo,
//     required this.itemCode,
//     required this.itemDescription,
//     required this.inventoryItemId,
//     required this.organizationId,
//     required this.organizationCode,
//     required this.poNumber,
//     required this.poHeaderId,
//     required this.poLineId,
//     required this.poLineLocationId,
//     required this.poDistributionId,
//     required this.receiveTxnId,
//     required this.parentTxnId,
//     required this.parentTxnType,
//     required this.inspectionRequiredFlag,
//     required this.receivedQty,
//     required this.alreadyDeliveredQty,
//     required this.pendingInterfaceQty,
//     required this.readyDeliverQty,
//     required this.deliverQty,
//     required this.unitOfMeasure,
//     required this.deliveryStatus,
//   });
//
//   factory MultipleItemGrnListItem.fromJson(Map<String, dynamic> json) {
//     return MultipleItemGrnListItem(
//       selected: json["selected"]?.toString() ?? "N",
//       grnNo: json["grn_no"]?.toString() ?? "",
//       itemCode: json["item_code"]?.toString() ?? "",
//       itemDescription: json["item_description"]?.toString() ?? "",
//       inventoryItemId: _asInt(json["inventory_item_id"]),
//       organizationId: _asInt(json["organization_id"]),
//       organizationCode: json["organization_code"]?.toString() ?? "",
//       poNumber: json["po_number"]?.toString() ?? "",
//       poHeaderId: _asInt(json["po_header_id"]),
//       poLineId: _asInt(json["po_line_id"]),
//       poLineLocationId: _asInt(json["po_line_location_id"]),
//       poDistributionId: _asInt(json["po_distribution_id"]),
//       receiveTxnId: _asInt(json["receive_txn_id"]),
// // Comes directly from POST GRN List response.
//       parentTxnId: _asInt(json["parent_txn_id"]),
//       parentTxnType: json["parent_txn_type"]?.toString() ?? "",
//       inspectionRequiredFlag:
//       json["inspection_required_flag"]?.toString() ?? "",
//       receivedQty: _asNum(json["received_qty"]),
//       alreadyDeliveredQty: _asNum(json["already_delivered_qty"]),
//       pendingInterfaceQty: _asNum(json["pending_interface_qty"]),
//       readyDeliverQty: _asNum(json["ready_deliver_qty"]),
//       deliverQty: _asNum(json["deliver_qty"]),
//       unitOfMeasure: json["unit_of_measure"]?.toString() ?? "",
//       deliveryStatus: json["delivery_status"]?.toString() ?? "",
//     );
//   }
//
//   static int _asInt(dynamic value) {
//     if (value == null) return 0;
//     if (value is int) return value;
//     if (value is num) return value.toInt();
//     return int.tryParse(value.toString()) ?? 0;
//   }
//
//   static num _asNum(dynamic value) {
//     if (value == null) return 0;
//     if (value is num) return value;
//     return num.tryParse(value.toString()) ?? 0;
//   }
// }
//
//
// class GrnLocatorListResponse {
//   final int statusCode;
//   final String returnStatus;
//   final List<GrnLocatorItem> items;
//
//   GrnLocatorListResponse({
//     required this.statusCode,
//     required this.returnStatus,
//     required this.items,
//   });
//
//   factory GrnLocatorListResponse.fromJson(Map<String, dynamic> json) {
//     final rawItems = json["items"];
//
//     return GrnLocatorListResponse(
//       statusCode: _asInt(json["status_code"]),
//       returnStatus: json["return_status"]?.toString() ?? "",
//       items: rawItems is List
//           ? rawItems
//           .whereType<Map>()
//           .map(
//             (e) => GrnLocatorItem.fromJson(
//           Map<String, dynamic>.from(e),
//         ),
//       )
//           .toList()
//           : <GrnLocatorItem>[],
//     );
//   }
//
//   static int _asInt(dynamic value) {
//     if (value == null) return 0;
//     if (value is int) return value;
//     if (value is num) return value.toInt();
//     return int.tryParse(value.toString()) ?? 0;
//   }
// }
//
// class GrnLocatorItem {
//   final int locatorId;
//   final String subinventoryCode;
//   final String description;
//   final String fullLocator;
//
//   GrnLocatorItem({
//     required this.locatorId,
//     required this.subinventoryCode,
//     required this.description,
//     required this.fullLocator,
//   });
//
//   factory GrnLocatorItem.fromJson(Map<String, dynamic> json) {
//     return GrnLocatorItem(
// // Comes directly from PUT Locator List response.
//       locatorId: _asInt(json["LOCATOR_ID"]),
//       subinventoryCode: json["SUBINVENTORY_CODE"]?.toString() ?? "",
//       description: json["DESCRIPTION"]?.toString() ?? "",
//       fullLocator: json["FULL_LOCATOR"]?.toString() ?? "",
//     );
//   }
//
//   static int _asInt(dynamic value) {
//     if (value == null) return 0;
//     if (value is int) return value;
//     if (value is num) return value.toInt();
//     return int.tryParse(value.toString()) ?? 0;
//   }
// }
//
// class MultipleItemGrnPutResult {
//   final int receiveTxnId;
//   final num qty;
//   final bool isSuccess;
//   final int httpStatusCode;
//   final String message;
//   final String requestId;
//   final String requestStatus;
//
//   MultipleItemGrnPutResult({
//     required this.receiveTxnId,
//     required this.qty,
//     required this.isSuccess,
//     required this.httpStatusCode,
//     required this.message,
//     required this.requestId,
//     required this.requestStatus,
//   });
// }





import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/models/depot_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

class PoC11Screen extends StatelessWidget {
  const PoC11Screen({super.key, required this.fromName});

  static const String routeName = "PO-C-11-SCREEN";
  static const String routePath = "/PO-C-11-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return POC11ScreenBody(fromName: fromName);
  }
}

class POC11ScreenBody extends StatefulWidget {
  const POC11ScreenBody({super.key, required this.fromName});

  final String fromName;

  @override
  State<POC11ScreenBody> createState() => _POC11ScreenBodyState();
}

class _POC11ScreenBodyState extends State<POC11ScreenBody> {
  late final AppConfig _config;
  late final String _baseUrl;

  final GlobalKey<FormState> _loadFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _listFormKey = GlobalKey<FormState>();

  final TextEditingController _receiptNumController = TextEditingController();

  final Map<MultipleItemGrnListItem, TextEditingController> _deliverQtyControllers = {};

// Locator list is cached organization-wise so the same organization
// does not call the locator API repeatedly for every GRN item.
  final Map<int, List<GrnLocatorItem>> _locatorItemsByOrg = {};
  final Map<MultipleItemGrnListItem, int?> _selectedLocatorIdByItem = {};
  final Set<int> _loadingLocatorOrgIds = {};
  final Map<int, String> _locatorLoadErrorsByOrg = {};

  late UserInfoModel loggedUser;

  // Logged-in user organization list
  List<DepotModel> _organizationList = [];
  DepotModel? _selectedOrganization;
  bool _isLoadingOrganization = false;
  String? _organizationError;

  // Receipt numbers loaded organization-wise from Multiple_Item_GRN_List2
  List<String> _receiptNumberList = [];
  String? _selectedReceiptNumber;
  bool _isLoadingReceiptNumbers = false;
  String? _receiptNumberError;

  bool _isLoading = false;
  bool _isSubmitting = false;

  String? _errorMessage;
  String? _loadedReceiptNum;

  MultipleItemGrnListResponse? _multipleItemGrnListResponse;
  List<MultipleItemGrnListItem> _grnItems = [];

  Set<MultipleItemGrnListItem> _selectedItems = <MultipleItemGrnListItem>{};

  @override
  void initState() {
    super.initState();

    _config = getService<AppConfig>();
    _baseUrl = _normalizeRproBaseUrl(_config.baseUrl);

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    // Same flow as PO-C-10:
    // user org -> selected org wise receipt number list.
    _fetchUserOrgList();

    debugPrint("========================================");
    debugPrint("✅ PO-C-11 RAW BASE URL   => ${_config.baseUrl}");
    debugPrint("✅ PO-C-11 FINAL BASE URL => $_baseUrl");
    debugPrint("========================================");

    /// Test value chaile uncomment kore test korte paro
    /// _receiptNumController.text = "70516490000002";
  }

  String _normalizeRproBaseUrl(String rawBaseUrl) {
    String baseUrl = rawBaseUrl.trim();

// Remove trailing slash/slashes.
    baseUrl = baseUrl.replaceAll(RegExp(r'/+$'), '');

// Already complete ORDS base URL.
    if (baseUrl.toLowerCase().endsWith('/ords/rpro')) {
      return baseUrl;
    }

// If base URL already ends with /ords, only append /rpro.
    if (baseUrl.toLowerCase().endsWith('/ords')) {
      return '$baseUrl/rpro';
    }

// Host-only base URL hole /ords/rpro automatically append hobe.
    return '$baseUrl/ords/rpro';
  }


  Future<void> _fetchUserOrgList() async {
    if (!mounted) return;

    setState(() {
      _isLoadingOrganization = true;
      _organizationError = null;
      _organizationList = [];
      _selectedOrganization = null;

      _receiptNumberList = [];
      _selectedReceiptNumber = null;
      _receiptNumberError = null;
      _receiptNumController.clear();

      _clearLoadedGrnData();
    });

    try {
      final Uri uri = Uri.parse("$_baseUrl/batch/userorgs");

      debugPrint("==========================================");
      debugPrint("✅ USER ORGANIZATION POST API");
      debugPrint("✅ URL     => $uri");
      debugPrint("✅ USER ID => ${loggedUser.userId}");
      debugPrint("==========================================");

      final http.Response response = await http
          .post(
        uri,
        headers: const {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({
          "userid": loggedUser.userId,
        }),
      )
          .timeout(const Duration(seconds: 30));

      final String body = utf8.decode(response.bodyBytes).trim();

      debugPrint("ORG Status Code   => ${response.statusCode}");
      debugPrint("ORG Response Body => $body");

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          "Organization API failed: HTTP ${response.statusCode}",
        );
      }

      final dynamic decodedResponse;
      try {
        decodedResponse = jsonDecode(body);
      } catch (_) {
        throw Exception("Invalid Organization API JSON response");
      }

      if (decodedResponse is! Map) {
        throw Exception("Invalid Organization API response format");
      }

      final Map<String, dynamic> map =
      Map<String, dynamic>.from(decodedResponse);
      final dynamic rawList = map["user_orgs"];

      if (rawList is! List) {
        throw Exception("user_orgs not found in response");
      }

      final List<DepotModel> organizations = rawList
          .whereType<Map>()
          .map(
            (e) => DepotModel.fromJson(
          Map<String, dynamic>.from(e),
        ),
      )
          .toList()
        ..sort(
              (a, b) => a.organizationName.compareTo(b.organizationName),
        );

      if (!mounted) return;

      DepotModel? autoSelectedOrganization;

      setState(() {
        _organizationList = organizations;

        if (_organizationList.length == 1) {
          autoSelectedOrganization = _organizationList.first;
          _selectedOrganization = autoSelectedOrganization;
        }
      });

      // Only one organization hole automatically receipt list load hobe.
      if (autoSelectedOrganization != null) {
        await _fetchReceiptNumberList(autoSelectedOrganization!);
      }
    } catch (e, stackTrace) {
      debugPrint("❌ Organization List Error => $e");
      debugPrint("$stackTrace");

      if (!mounted) return;

      setState(() {
        _organizationList = [];
        _selectedOrganization = null;
        _organizationError = e.toString().replaceFirst("Exception: ", "");

        _receiptNumberList = [];
        _selectedReceiptNumber = null;
        _receiptNumberError = null;
        _receiptNumController.clear();

        _clearLoadedGrnData();
      });
    } finally {
      if (!mounted) return;

      setState(() {
        _isLoadingOrganization = false;
      });
    }
  }

  String _normalizeJsonKey(String key) {
    return key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  bool _isReceiptNumberKey(String key) {
    final String normalized = _normalizeJsonKey(key);

    return normalized == 'receiptnum' ||
        normalized == 'receiptnumber' ||
        normalized == 'receiptno' ||
        normalized == 'receipt' ||
        normalized == 'grnno' ||
        normalized == 'grnnumber';
  }

  List<String> _extractReceiptNumbers(dynamic decoded) {
    final List<String> result = <String>[];
    final Set<String> seen = <String>{};

    void addValue(dynamic value) {
      if (value == null || value is Map || value is List) return;

      final String receipt = value.toString().trim();
      if (receipt.isEmpty || receipt.toLowerCase() == 'null') return;

      if (seen.add(receipt)) {
        result.add(receipt);
      }
    }

    void scan(dynamic value, {bool scalarListIsReceiptList = false}) {
      if (value is Map) {
        for (final entry in value.entries) {
          final String key = entry.key.toString();
          final String normalizedKey = _normalizeJsonKey(key);
          final dynamic entryValue = entry.value;

          if (_isReceiptNumberKey(key)) {
            if (entryValue is List) {
              for (final dynamic v in entryValue) {
                addValue(v);
              }
            } else {
              addValue(entryValue);
            }
          }

          final bool receiptWrapper =
              (normalizedKey.contains('receipt') ||
                  normalizedKey.contains('grn')) &&
                  entryValue is List;

          scan(
            entryValue,
            scalarListIsReceiptList: receiptWrapper,
          );
        }
        return;
      }

      if (value is List) {
        final bool allScalar = value.every(
              (e) => e == null || (e is! Map && e is! List),
        );

        if (scalarListIsReceiptList && allScalar) {
          for (final dynamic item in value) {
            addValue(item);
          }
          return;
        }

        for (final dynamic item in value) {
          scan(item);
        }
      }
    }

    if (decoded is List &&
        decoded.every((e) => e == null || (e is! Map && e is! List))) {
      for (final dynamic item in decoded) {
        addValue(item);
      }
    } else {
      scan(decoded);
    }

    return result;
  }

  Future<void> _fetchReceiptNumberList(DepotModel organization) async {
    if (!mounted) return;

    setState(() {
      _isLoadingReceiptNumbers = true;
      _receiptNumberError = null;
      _receiptNumberList = [];
      _selectedReceiptNumber = null;
      _receiptNumController.clear();
      _clearLoadedGrnData();
    });

    try {
      final Uri uri = Uri.parse(
        "$_baseUrl/po/Multiple_Item_GRN_List2",
      ).replace(
        queryParameters: {
          "TYPE": "DELIVER",
          "p_organization_id": organization.organizationId.toString(),
        },
      );

      debugPrint("==========================================");
      debugPrint("✅ RECEIPT NUMBER LIST GET API");
      debugPrint("✅ URL      => $uri");
      debugPrint("✅ TYPE     => DELIVER");
      debugPrint("✅ ORG ID   => ${organization.organizationId}");
      debugPrint("✅ ORG CODE => ${organization.organizationCode}");
      debugPrint("==========================================");

      final http.Response response = await http
          .get(
        uri,
        headers: const {
          "Accept": "application/json",
        },
      )
          .timeout(const Duration(seconds: 30));

      final String body = utf8.decode(response.bodyBytes).trim();

      debugPrint("RECEIPT LIST Status Code   => ${response.statusCode}");
      debugPrint("RECEIPT LIST Response Body => $body");

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          "Receipt Number API failed: HTTP ${response.statusCode}",
        );
      }

      dynamic decodedResponse;
      try {
        decodedResponse = jsonDecode(body);
      } catch (_) {
        throw Exception("Invalid Receipt Number API JSON response");
      }

      final List<String> receiptNumbers =
      _extractReceiptNumbers(decodedResponse);

      if (!mounted) return;

      setState(() {
        _receiptNumberList = receiptNumbers;

        // Only one receipt hole automatically select hobe.
        if (_receiptNumberList.length == 1) {
          _selectedReceiptNumber = _receiptNumberList.first;
          _receiptNumController.text = _selectedReceiptNumber!;
        }

        if (_receiptNumberList.isEmpty) {
          _receiptNumberError =
          "No Receipt Number found for ${organization.organizationCode}";
        }
      });
    } catch (e, stackTrace) {
      debugPrint("❌ Receipt Number List Error => $e");
      debugPrint("$stackTrace");

      if (!mounted) return;

      setState(() {
        _receiptNumberList = [];
        _selectedReceiptNumber = null;
        _receiptNumController.clear();
        _receiptNumberError =
            e.toString().replaceFirst("Exception: ", "");
      });
    } finally {
      if (!mounted) return;

      setState(() {
        _isLoadingReceiptNumbers = false;
      });
    }
  }

  void _clearLoadedGrnData() {
    _clearDeliverQtyControllers();
    _clearLocatorState();

    _errorMessage = null;
    _loadedReceiptNum = null;
    _multipleItemGrnListResponse = null;
    _grnItems = [];
    _selectedItems.clear();
  }

  @override
  void dispose() {
    _receiptNumController.dispose();
    _clearDeliverQtyControllers();
    super.dispose();
  }

  void _clearDeliverQtyControllers() {
    for (final controller in _deliverQtyControllers.values) {
      controller.dispose();
    }
    _deliverQtyControllers.clear();
  }

  void _createDeliverQtyControllers(List<MultipleItemGrnListItem> items) {
    _clearDeliverQtyControllers();

    for (final item in items) {
      _deliverQtyControllers[item] = TextEditingController(
        text: _formatNum(item.deliverQty),
      );
    }
  }

  TextEditingController _getDeliverQtyController(
      MultipleItemGrnListItem item,
      ) {
    return _deliverQtyControllers.putIfAbsent(
      item,
          () => TextEditingController(
        text: _formatNum(item.deliverQty),
      ),
    );
  }

  void _clearLocatorState() {
    _locatorItemsByOrg.clear();
    _selectedLocatorIdByItem.clear();
    _loadingLocatorOrgIds.clear();
    _locatorLoadErrorsByOrg.clear();
  }

  Future<void> _loadLocatorListsForItems(
      List<MultipleItemGrnListItem> items,
      ) async {
    final Set<int> organizationIds = items
        .map((item) => item.organizationId)
        .where((organizationId) => organizationId > 0)
        .toSet();

    if (organizationIds.isEmpty) return;

    await Future.wait(
      organizationIds.map(_getLocatorListByOrganization),
    );
  }

  Future<void> _getLocatorListByOrganization(int organizationId) async {
    if (organizationId <= 0) return;

// Already loaded or currently loading.
    if (_locatorItemsByOrg.containsKey(organizationId) ||
        _loadingLocatorOrgIds.contains(organizationId)) {
      return;
    }

    if (mounted) {
      setState(() {
        _loadingLocatorOrgIds.add(organizationId);
        _locatorLoadErrorsByOrg.remove(organizationId);
      });
    }

    try {
      final uri = Uri.parse(
        "$_baseUrl/po/Multiple_Item_GRN_List",
      ).replace(
        queryParameters: {
          "P_ORGANIZATION_ID": organizationId.toString(),
        },
      );

      debugPrint("==========================================");
      debugPrint("✅ GRN Locator List PUT API");
      debugPrint("✅ URL             => $uri");
      debugPrint("✅ Organization ID => $organizationId");
      debugPrint("==========================================");

      final response = await http.put(
        uri,
        headers: const {
          "Accept": "application/json",
        },
      ).timeout(
        const Duration(seconds: 30),
      );

      debugPrint("Locator PUT Status Code   => ${response.statusCode}");
      debugPrint("Locator PUT Response Body => ${response.body}");

      if (!mounted) return;

      if (response.statusCode < 200 || response.statusCode >= 300) {
        setState(() {
          _locatorLoadErrorsByOrg[organizationId] =
          "Locator API Error: ${response.statusCode}";
        });
        return;
      }

      dynamic decodedResponse;

      try {
        decodedResponse = jsonDecode(response.body);
      } catch (_) {
        setState(() {
          _locatorLoadErrorsByOrg[organizationId] =
          "Invalid locator API JSON response";
        });
        return;
      }

      if (decodedResponse is! Map<String, dynamic>) {
        setState(() {
          _locatorLoadErrorsByOrg[organizationId] =
          "Invalid locator API response format";
        });
        return;
      }

      final result = GrnLocatorListResponse.fromJson(decodedResponse);

      if (result.statusCode != 200 ||
          result.returnStatus.toUpperCase() != "S") {
        setState(() {
          _locatorLoadErrorsByOrg[organizationId] =
          "Locator list load failed. Status: ${result.returnStatus}";
        });
        return;
      }

      setState(() {
        _locatorItemsByOrg[organizationId] = result.items;

        if (result.items.isEmpty) {
          _locatorLoadErrorsByOrg[organizationId] =
          "No locator found for organization $organizationId";
        } else {
          _locatorLoadErrorsByOrg.remove(organizationId);
        }
      });
    } catch (e, stackTrace) {
      debugPrint("❌ GRN Locator List PUT Error => $e");
      debugPrint("$stackTrace");

      if (!mounted) return;

      setState(() {
        _locatorLoadErrorsByOrg[organizationId] =
        "Locator load failed: $e";
      });
    } finally {
      if (!mounted) return;

      setState(() {
        _loadingLocatorOrgIds.remove(organizationId);
      });
    }
  }

  Future<void> _retryLocatorLoad(int organizationId) async {
    if (!mounted) return;

    setState(() {
      _locatorItemsByOrg.remove(organizationId);
      _locatorLoadErrorsByOrg.remove(organizationId);
    });

    await _getLocatorListByOrganization(organizationId);
  }

  bool _isItemSelected(MultipleItemGrnListItem item) {
    return _selectedItems.contains(item);
  }

  bool get _isAllSelected {
    return _grnItems.isNotEmpty &&
        _selectedItems.length == _grnItems.length;
  }

  void _toggleItemSelection(MultipleItemGrnListItem item) {
    if (_isSubmitting) return;

    setState(() {
      if (_selectedItems.contains(item)) {
        _selectedItems.remove(item);
      } else {
        _selectedItems.add(item);
      }
    });
  }

  void _toggleSelectAllItems() {
    if (_isSubmitting) return;

    setState(() {
      if (_isAllSelected) {
        _selectedItems.clear();
      } else {
        _selectedItems = _grnItems.toSet();
      }
    });
  }

  Future<void> _getMultipleItemGrnList() async {
    if (_isLoadingOrganization) {
      _showSnackBar("Organization list is still loading");
      return;
    }

    if (_isLoadingReceiptNumbers) {
      _showSnackBar("Receipt Number list is still loading");
      return;
    }

    if (!_loadFormKey.currentState!.validate()) return;

    if (_selectedOrganization == null) {
      _showSnackBar("Please Select Organization");
      return;
    }

    FocusScope.of(context).unfocus();

    final String grnNo =
    (_selectedReceiptNumber ?? _receiptNumController.text).trim();

    if (grnNo.isEmpty) {
      _showSnackBar("Please Select Receipt Number");
      return;
    }

    debugPrint("==========================================");
    debugPrint("✅ LOAD GRN WITH SELECTED ORGANIZATION");
    debugPrint("ORG ID   => ${_selectedOrganization!.organizationId}");
    debugPrint("ORG CODE => ${_selectedOrganization!.organizationCode}");
    debugPrint("GRN NO   => $grnNo");
    debugPrint("==========================================");

    _clearDeliverQtyControllers();
    _clearLocatorState();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _loadedReceiptNum = grnNo;
      _multipleItemGrnListResponse = null;
      _grnItems = [];
      _selectedItems.clear();
    });

    try {
      final uri = Uri.parse(
        "$_baseUrl/po/Multiple_Item_GRN_List",
      ).replace(
        queryParameters: {
          "p_grn_no": grnNo,
        },
      );

      debugPrint("==========================================");
      debugPrint("✅ Multiple Item GRN List POST API");
      debugPrint("✅ URL    => $uri");
      debugPrint("✅ GRN No => $grnNo");
      debugPrint("==========================================");

// API POST, but body lage na. p_grn_no query parameter hisebe jacche.
      final response = await http.post(
        uri,
        headers: const {
          "Accept": "application/json",
        },
      ).timeout(
        const Duration(seconds: 30),
      );

      debugPrint("==========================================");
      debugPrint("POST Status Code   => ${response.statusCode}");
      debugPrint("POST Response Body => ${response.body}");
      debugPrint("==========================================");

      if (!mounted) return;

      if (response.statusCode < 200 || response.statusCode >= 300) {
        setState(() {
          _errorMessage =
          "API Error: ${response.statusCode}\n\n"
              "URL:\n$uri\n\n"
              "Response:\n${response.body}";
        });
        return;
      }

      dynamic decodedResponse;

      try {
        decodedResponse = jsonDecode(response.body);
      } catch (_) {
        setState(() {
          _errorMessage =
          "Invalid JSON response.\n\n"
              "URL:\n$uri\n\n"
              "Response:\n${response.body}";
        });
        return;
      }

      if (decodedResponse is! Map<String, dynamic>) {
        setState(() {
          _errorMessage =
          "Invalid API response format. Expected JSON object.\n\n"
              "URL:\n$uri";
        });
        return;
      }

      final result = MultipleItemGrnListResponse.fromJson(decodedResponse);

      if (result.statusCode != 200 ||
          result.returnStatus.toUpperCase() != "S") {
        setState(() {
          _multipleItemGrnListResponse = result;
          _errorMessage =
          "No data found or invalid response.\n\n"
              "Body Status Code: ${result.statusCode}\n"
              "Return Status: ${result.returnStatus}\n"
              "Message: ${result.message}\n\n"
              "Response:\n${response.body}";
        });
        return;
      }

      if (result.items.isEmpty) {
        setState(() {
          _multipleItemGrnListResponse = result;
          _grnItems = [];
          _selectedItems.clear();
          _errorMessage = result.message.isNotEmpty
              ? result.message
              : "No item found.";
        });
        return;
      }

      _createDeliverQtyControllers(result.items);

      setState(() {
        _multipleItemGrnListResponse = result;
        _grnItems = result.items;

// API selected=Y pathale initial selection preserve korbe.
        _selectedItems = result.items
            .where((item) => item.selected.toUpperCase() == "Y")
            .toSet();

        _errorMessage = null;
      });

// Load dropdown locator options using each item's organization_id.
      await _loadLocatorListsForItems(result.items);
    } catch (e, stackTrace) {
      debugPrint("❌ Multiple Item GRN List POST Error => $e");
      debugPrint("$stackTrace");

      if (!mounted) return;

      setState(() {
        _errorMessage = "Something went wrong:\n$e";
      });
    } finally {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _submitSelectedItems() async {
    FocusScope.of(context).unfocus();

    if (_selectedItems.isEmpty) {
      _showSnackBar("Minimum 1 ta item select korte hobe");
      return;
    }

    if (!_listFormKey.currentState!.validate()) {
      return;
    }

    // ============================================================
    // SELECTED ITEMS
    // ============================================================
    final List<MultipleItemGrnListItem> selectedItems = _grnItems
        .where((item) => _selectedItems.contains(item))
        .toList();

    // ============================================================
    // GRN NO
    // ============================================================
    final String apiGrnNo =
        _multipleItemGrnListResponse?.grnNo.trim() ?? "";

    final String grnNo = apiGrnNo.isNotEmpty
        ? apiGrnNo
        : (_loadedReceiptNum ?? _receiptNumController.text.trim());

    if (grnNo.isEmpty) {
      _showSnackBar("GRN No পাওয়া যায়নি");
      return;
    }

    // ============================================================
    // CREATE LINES
    // ============================================================
    final List<Map<String, dynamic>> lines = [];

    for (final item in selectedItems) {
      // ----------------------------------------------------------
      // DELIVER QTY
      // ----------------------------------------------------------
      final TextEditingController qtyController =
      _getDeliverQtyController(item);

      final num deliverQty =
          num.tryParse(qtyController.text.trim()) ?? 0;

      // ----------------------------------------------------------
      // PARENT TXN ID
      // ----------------------------------------------------------
      final int parentTxnId = item.parentTxnId;

      if (parentTxnId <= 0) {
        _showSnackBar(
          "Item ${item.itemCode} er Parent Txn ID পাওয়া যায়নি",
        );
        return;
      }

      // ----------------------------------------------------------
      // SELECTED LOCATOR ID
      // ----------------------------------------------------------
      final int locatorId =
          _selectedLocatorIdByItem[item] ?? 0;

      if (locatorId <= 0) {
        _showSnackBar(
          "Item ${item.itemCode} er Locator select korte hobe",
        );
        return;
      }

      // ----------------------------------------------------------
      // FIND SELECTED LOCATOR OBJECT
      // ----------------------------------------------------------
      final List<GrnLocatorItem> locatorList =
          _locatorItemsByOrg[item.organizationId] ??
              <GrnLocatorItem>[];

      GrnLocatorItem? selectedLocator;

      for (final locator in locatorList) {
        if (locator.locatorId == locatorId) {
          selectedLocator = locator;
          break;
        }
      }

      if (selectedLocator == null) {
        _showSnackBar(
          "Item ${item.itemCode} er selected Locator পাওয়া যায়নি",
        );
        return;
      }

      // ----------------------------------------------------------
      // FULL LOCATOR
      // ----------------------------------------------------------
      final String fullLocator =
      selectedLocator.fullLocator.trim();

      if (fullLocator.isEmpty) {
        _showSnackBar(
          "Item ${item.itemCode} er FULL_LOCATOR পাওয়া যায়নি",
        );
        return;
      }

      // ----------------------------------------------------------
      // QTY VALIDATION
      // ----------------------------------------------------------
      if (deliverQty <= 0) {
        _showSnackBar(
          "Item ${item.itemCode} er Deliver Qty 0 er cheye boro hote hobe",
        );
        return;
      }

      if (deliverQty > item.readyDeliverQty) {
        _showSnackBar(
          "Item ${item.itemCode} er Deliver Qty "
              "Ready Qty (${_formatNum(item.readyDeliverQty)}) "
              "er cheye boro hote parbe na",
        );
        return;
      }

      // ==========================================================
      // NEW API LINE
      // ==========================================================
      final Map<String, dynamic> line = {
        "parent_txn_id": parentTxnId,
        "locator_id": locatorId,
        "FULL_LOCATOR": fullLocator,
        "deliver_qty": deliverQty,
      };

      lines.add(line);

      print("---------------------------------------------");
      print("✅ NEW POST LINE");
      print("Item Code      => ${item.itemCode}");
      print("Parent Txn ID  => $parentTxnId");
      print("Locator ID     => $locatorId");
      print("FULL LOCATOR   => $fullLocator");
      print("Deliver Qty    => $deliverQty");
      print("---------------------------------------------");
    }

    if (lines.isEmpty) {
      _showSnackBar("No line found for submit");
      return;
    }

    // ============================================================
    // NEW API REQUEST BODY
    // ============================================================
    final Map<String, dynamic> requestBody = {
      "grn_no": grnNo,
      "user_name": loggedUser.userId.toString(),
      "lines": lines,
    };

    // ============================================================
    // IMPORTANT:
    // THIS IS THE NEW POST API
    // ============================================================
    final Uri uri = Uri.parse(
      "$_baseUrl/po/Multipule_no_lot_item_grn",
    );

    final String jsonBody = jsonEncode(requestBody);

    final String prettyBody =
    const JsonEncoder.withIndent("  ").convert(requestBody);

    // ============================================================
    // PRINT EXACT REQUEST
    // ============================================================
    print("");
    print("======================================================");
    print("🚀 NEW MULTIPLE NO LOT ITEM GRN POST API");
    print("======================================================");

    print("METHOD => POST");
    print("URL => $uri");

    print("------------------------------------------------------");
    print("HEADERS =>");
    print({
      "Accept": "application/json",
      "Content-Type": "application/json",
    });

    print("------------------------------------------------------");
    print("📦 POST REQUEST BODY =>");
    print(prettyBody);

    print("======================================================");

    debugPrint(
      "POST REQUEST BODY => $jsonBody",
      wrapWidth: 1024,
    );

    if (!mounted) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      // ==========================================================
      // POST API CALL
      // ==========================================================
      final http.Response response = await http
          .post(
        uri,
        headers: const {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonBody,
      )
          .timeout(
        const Duration(seconds: 220),
      );

      // ==========================================================
      // PRINT RESPONSE
      // ==========================================================
      print("");
      print("======================================================");
      print("📥 NEW GRN POST API RESPONSE");
      print("======================================================");

      print("HTTP STATUS CODE => ${response.statusCode}");

      print("------------------------------------------------------");
      print("RESPONSE HEADERS =>");
      print(response.headers);

      print("------------------------------------------------------");
      print("RAW RESPONSE BODY =>");
      print(response.body);

      print("======================================================");

      debugPrint(
        "POST RESPONSE BODY => ${response.body}",
        wrapWidth: 1024,
      );

      if (!mounted) return;

      dynamic decodedResponse;

      if (response.body.trim().isEmpty) {
        decodedResponse = <String, dynamic>{};
      } else {
        try {
          decodedResponse = jsonDecode(response.body);
        } catch (e) {
          print("❌ JSON DECODE ERROR => $e");
          decodedResponse = response.body;
        }
      }

      // ==========================================================
      // PRINT DECODED RESPONSE
      // ==========================================================
      if (decodedResponse is Map ||
          decodedResponse is List) {
        try {
          final String prettyResponse =
          const JsonEncoder.withIndent("  ")
              .convert(decodedResponse);

          print("------------------------------------------------------");
          print("📥 DECODED RESPONSE =>");
          print(prettyResponse);
          print("------------------------------------------------------");
        } catch (_) {}
      }

      // ==========================================================
      // HTTP STATUS CHECK
      // ==========================================================
      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        await _showSingleErrorDialog(
          "GRN submit failed.\n\n"
              "HTTP Status: ${response.statusCode}\n\n"
              "${_getResponseMessage(decodedResponse)}",
        );

        return;
      }

      // ==========================================================
      // BODY STATUS CHECK
      // ==========================================================
      if (decodedResponse is Map<String, dynamic>) {
        final int statusCode =
        MultipleItemGrnListResponse._asInt(
          decodedResponse["status_code"],
        );

        final String returnStatus =
            decodedResponse["return_status"]
                ?.toString()
                .trim()
                .toUpperCase() ??
                "";

        final String requestStatus =
            decodedResponse["request_status"]
                ?.toString()
                .trim()
                .toUpperCase() ??
                "";

        final String message =
            decodedResponse["message"]
                ?.toString()
                .trim() ??
                "";

        print("BODY STATUS CODE => $statusCode");
        print("RETURN STATUS    => $returnStatus");
        print("REQUEST STATUS   => $requestStatus");
        print("MESSAGE          => $message");

        // Error response
        if (statusCode != 200 ||
            returnStatus == "E" ||
            returnStatus == "ERROR" ||
            requestStatus == "ERROR" ||
            requestStatus == "FAILED" ||
            requestStatus == "FAILURE") {
          await _showSingleErrorDialog(
            "GRN submit failed.\n\n"
                "HTTP Status: ${response.statusCode}\n"
                "Status Code: $statusCode\n"
                "Return Status: "
                "${returnStatus.isEmpty ? "-" : returnStatus}\n"
                "Request Status: "
                "${requestStatus.isEmpty ? "-" : requestStatus}\n\n"
                "Message:\n$message",
          );

          return;
        }

        // Success
        await _showSingleSuccessDialog(
          message.isEmpty
              ? "Selected item(s) successfully submitted."
              : message,
        );
      } else {
        await _showSingleSuccessDialog(
          "Selected item(s) successfully submitted.",
        );
      }

      if (!mounted) return;

      setState(() {
        _selectedItems.clear();
      });

      // Reload GRN
      await _getMultipleItemGrnList();
    } catch (e, stackTrace) {
      print("");
      print("======================================================");
      print("❌ NEW GRN POST API EXCEPTION");
      print("======================================================");
      print("ERROR => $e");
      print("STACK TRACE =>");
      print(stackTrace);
      print("======================================================");

      if (!mounted) return;

      await _showSingleErrorDialog(
        "Something went wrong:\n$e",
      );
    } finally {
      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
      });
    }
  }

  void _printLongLog(String text) {
    const int chunkSize = 800;

    if (text.isEmpty) {
      debugPrint("");
      return;
    }

    for (int start = 0; start < text.length; start += chunkSize) {
      final int end = (start + chunkSize < text.length)
          ? start + chunkSize
          : text.length;
      debugPrint(text.substring(start, end));
    }
  }

  bool _isNewGrnSubmitSuccess({
    required int httpStatusCode,
    required dynamic decodedResponse,
  }) {
    if (httpStatusCode < 200 || httpStatusCode >= 300) {
      return false;
    }

    if (decodedResponse is! Map<String, dynamic>) {
      return false;
    }

    final int bodyStatusCode = MultipleItemGrnListResponse._asInt(
      decodedResponse["status_code"],
    );

    if (bodyStatusCode != 200) {
      return false;
    }

    final String returnStatus =
        decodedResponse["return_status"]?.toString().trim().toUpperCase() ??
            "";

    final String requestStatus =
        decodedResponse["request_status"]?.toString().trim().toUpperCase() ??
            "";

    if (returnStatus.isNotEmpty &&
        returnStatus != "S" &&
        returnStatus != "SUCCESS") {
      return false;
    }

    if (requestStatus == "ERROR" ||
        requestStatus == "FAILED" ||
        requestStatus == "FAILURE" ||
        requestStatus == "F") {
      return false;
    }

    return true;
  }

  bool _isPutApiSuccess({
    required int httpStatusCode,
    required dynamic decodedResponse,
  }) {
    if (httpStatusCode < 200 || httpStatusCode >= 300) {
      return false;
    }

    if (decodedResponse is Map<String, dynamic>) {
      final int bodyStatusCode = MultipleItemGrnListResponse._asInt(
        decodedResponse["status_code"],
      );

      final String message =
          decodedResponse["message"]?.toString().trim().toUpperCase() ?? "";

      final String requestStatus =
          decodedResponse["request_status"]?.toString().trim().toUpperCase() ??
              "";

      if (bodyStatusCode == 200 && message == "SUCCESS") {
        if (requestStatus.isEmpty || requestStatus == "COMPLETE/NORMAL") {
          return true;
        }
      }

      return false;
    }

    return false;
  }

  String _getResponseMessage(dynamic decodedResponse) {
    if (decodedResponse is Map<String, dynamic>) {
      return decodedResponse["message"]?.toString() ??
          decodedResponse["errmsg"]?.toString() ??
          decodedResponse["error"]?.toString() ??
          _prettyJson(decodedResponse);
    }

    return decodedResponse.toString();
  }

  String _getRequestId(dynamic decodedResponse) {
    if (decodedResponse is Map<String, dynamic>) {
      return decodedResponse["request_id"]?.toString() ?? "";
    }

    return "";
  }

  String _getRequestStatus(dynamic decodedResponse) {
    if (decodedResponse is Map<String, dynamic>) {
      return decodedResponse["request_status"]?.toString() ?? "";
    }

    return "";
  }

  Future<void> _showSubmitResultDialog(
      List<MultipleItemGrnPutResult> results,
      ) async {
    if (!mounted) return;

    final int successCount = results.where((result) => result.isSuccess).length;
    final int failedCount = results.length - successCount;
    final bool allSuccess = failedCount == 0;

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
                allSuccess ? Icons.check_circle : Icons.error,
                color: allSuccess ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  allSuccess ? "Success" : "Partial/Failed",
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: allSuccess ? Colors.green : Colors.red,
                  ),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Total: ${results.length} | Success: $successCount | Failed: $failedCount",
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxHeight: 330,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: results.length,
                    separatorBuilder: (_, __) => const Divider(height: 16),
                    itemBuilder: (context, index) {
                      final result = results[index];

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            result.isSuccess
                                ? Icons.check_circle
                                : Icons.cancel,
                            size: 18,
                            color: result.isSuccess ? Colors.green : Colors.red,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "Receive Txn ID: ${result.receiveTxnId}\n"
                                  "Qty: ${_formatNum(result.qty)} | HTTP Status: ${result.httpStatusCode}\n"
                                  "Message: ${result.message}\n"
                                  "Request ID: ${result.requestId.isEmpty ? "-" : result.requestId}\n"
                                  "Request Status: ${result.requestStatus.isEmpty ? "-" : result.requestStatus}",
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                "OK",
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showSingleSuccessDialog(String message) async {
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.check_circle,
                color: Colors.green,
              ),
              SizedBox(width: 8),
              Text(
                "Success",
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          content: Text(
            message,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                "OK",
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showSingleErrorDialog(String message) async {
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.error,
                color: Colors.red,
              ),
              SizedBox(width: 8),
              Text(
                "Failed",
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          content: Text(
            message,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                "OK",
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  String _formatNum(num value) {
    if (value % 1 == 0) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  String _prettyJson(dynamic data) {
    try {
      return const JsonEncoder.withIndent("  ").convert(data);
    } catch (_) {
      return data.toString();
    }
  }

  num get _totalQuantity {
    num total = 0;

    for (final item in _grnItems) {
      total += item.readyDeliverQty;
    }

    return total;
  }

  void _showSnackBar(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleDeliverQtyChange({
    required MultipleItemGrnListItem item,
    required String value,
  }) {
    final controller = _getDeliverQtyController(item);

    if (value.trim().isEmpty) return;

    final inputQty = num.tryParse(value.trim());

    if (inputQty == null) return;

    if (inputQty > item.readyDeliverQty) {
      controller.text = _formatNum(item.readyDeliverQty);
      controller.selection = TextSelection.fromPosition(
        TextPosition(offset: controller.text.length),
      );

      _showSnackBar(
        "Deliver Qty Ready Deliver Qty "
            "(${_formatNum(item.readyDeliverQty)}) er cheye boro hote parbe na",
      );
    }
  }

  List<Map<String, dynamic>> getEditedDeliverQtyList() {
    return _grnItems.map((item) {
      final controller = _deliverQtyControllers[item];
      final deliverQty = num.tryParse(controller?.text.trim() ?? "0") ?? 0;

      return {
        "selected": _selectedItems.contains(item) ? "Y" : "N",
        "grn_no": item.grnNo,
        "item_code": item.itemCode,
        "item_description": item.itemDescription,
        "inventory_item_id": item.inventoryItemId,
        "organization_id": item.organizationId,
        "organization_code": item.organizationCode,
        "po_number": item.poNumber,
        "po_header_id": item.poHeaderId,
        "po_line_id": item.poLineId,
        "po_line_location_id": item.poLineLocationId,
        "po_distribution_id": item.poDistributionId,
        "receive_txn_id": item.receiveTxnId,
        "parent_txn_id": item.parentTxnId,
        "parent_txn_type": item.parentTxnType,
        "inspection_required_flag": item.inspectionRequiredFlag,
        "received_qty": item.receivedQty,
        "already_delivered_qty": item.alreadyDeliveredQty,
        "pending_interface_qty": item.pendingInterfaceQty,
        "ready_deliver_qty": item.readyDeliverQty,
        "deliver_qty": deliverQty,
        "locator_id": _selectedLocatorIdByItem[item],
        "unit_of_measure": item.unitOfMeasure,
        "delivery_status": item.deliveryStatus,
      };
    }).toList();
  }

  List<Map<String, dynamic>> getSelectedEditedDeliverQtyList() {
    return _grnItems
        .where(
          (item) => _selectedItems.contains(item),
    )
        .map((item) {
      final controller = _deliverQtyControllers[item];
      final deliverQty = num.tryParse(controller?.text.trim() ?? "0") ?? 0;

      return {
        "selected": "Y",
        "grn_no": item.grnNo,
        "item_code": item.itemCode,
        "item_description": item.itemDescription,
        "inventory_item_id": item.inventoryItemId,
        "organization_id": item.organizationId,
        "organization_code": item.organizationCode,
        "po_number": item.poNumber,
        "po_header_id": item.poHeaderId,
        "po_line_id": item.poLineId,
        "po_line_location_id": item.poLineLocationId,
        "po_distribution_id": item.poDistributionId,
        "receive_txn_id": item.receiveTxnId,
        "parent_txn_id": item.parentTxnId,
        "parent_txn_type": item.parentTxnType,
        "inspection_required_flag": item.inspectionRequiredFlag,
        "received_qty": item.receivedQty,
        "already_delivered_qty": item.alreadyDeliveredQty,
        "pending_interface_qty": item.pendingInterfaceQty,
        "ready_deliver_qty": item.readyDeliverQty,
        "deliver_qty": deliverQty,
        "locator_id": _selectedLocatorIdByItem[item],
        "unit_of_measure": item.unitOfMeasure,
        "delivery_status": item.deliveryStatus,
      };
    }).toList();
  }

  Widget _buildOrganizationDropdown() {
    if (_isLoadingOrganization) {
      return Container(
        width: double.infinity,
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xffF7F9FC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: const Row(
          children: [
            SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                "Loading Organization...",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomDropdownSearch<DepotModel>(
          hintText: "Select Organization",
          value: _selectedOrganization,
          enabled: !_isSubmitting &&
              !_isLoading &&
              _organizationList.isNotEmpty,
          items: _organizationList,
          onChanged: (value) async {
            if (value == null) return;

            setState(() {
              _selectedOrganization = value;

              _receiptNumberList = [];
              _selectedReceiptNumber = null;
              _receiptNumberError = null;
              _receiptNumController.clear();

              _clearLoadedGrnData();
            });

            debugPrint("==========================================");
            debugPrint("✅ SELECTED ORGANIZATION");
            debugPrint("ORG ID   => ${value.organizationId}");
            debugPrint("ORG CODE => ${value.organizationCode}");
            debugPrint("ORG NAME => ${value.organizationName}");
            debugPrint("==========================================");

            await _fetchReceiptNumberList(value);
          },
          validator: (value) {
            if (value == null) {
              return "Please Select Organization";
            }
            return null;
          },
        ),
        if (_organizationError != null) ...[
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 17,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _organizationError!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: _fetchUserOrgList,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    "Retry",
                    style: TextStyle(
                      color: Color(0xff1E5AA8),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildReceiptNumberDropdown() {
    if (_selectedOrganization == null) {
      return CustomDropdownSearch<String>(
        hintText: "Select Organization First",
        value: null,
        enabled: false,
        items: const <String>[],
        onChanged: (_) {},
        validator: (_) {
          if (_selectedOrganization != null) {
            return "Please Select Receipt Number";
          }
          return null;
        },
      );
    }

    if (_isLoadingReceiptNumbers) {
      return Container(
        width: double.infinity,
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xffF7F9FC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: const Row(
          children: [
            SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                "Loading Receipt Numbers...",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomDropdownSearch<String>(
          hintText: "Select Receipt Number",
          value: _selectedReceiptNumber,
          enabled: !_isSubmitting &&
              !_isLoading &&
              !_isLoadingOrganization &&
              _receiptNumberList.isNotEmpty,
          items: _receiptNumberList,
          onChanged: (value) {
            if (value == null) return;

            setState(() {
              _selectedReceiptNumber = value;
              _receiptNumController.text = value;
              _clearLoadedGrnData();
            });

            debugPrint("==========================================");
            debugPrint("✅ SELECTED RECEIPT NUMBER => $value");
            debugPrint("==========================================");
          },
          validator: (value) {
            if (_selectedOrganization != null && value == null) {
              return "Please Select Receipt Number";
            }
            return null;
          },
        ),
        if (_receiptNumberError != null) ...[
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 17,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _receiptNumberError!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (_selectedOrganization != null) ...[
                const SizedBox(width: 6),
                InkWell(
                  onTap: () {
                    _fetchReceiptNumberList(_selectedOrganization!);
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      "Retry",
                      style: TextStyle(
                        color: Color(0xff1E5AA8),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildLoadForm() {
    return Form(
      key: _loadFormKey,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Multiple Item GRN List",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            _buildOrganizationDropdown(),
            const SizedBox(height: 16),
            _buildReceiptNumberDropdown(),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: (_isLoading ||
                    _isSubmitting ||
                    _isLoadingOrganization ||
                    _isLoadingReceiptNumbers)
                    ? null
                    : _getMultipleItemGrnList,
                icon: _isLoading
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.search),
                label: Text(
                  _isLoading ? "Loading..." : "Load GRN List",
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff1E5AA8),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderInfo() {
    if (_grnItems.isEmpty) return const SizedBox.shrink();

    final firstItem = _grnItems.first;
    final response = _multipleItemGrnListResponse;
    final String displayGrnNo = response != null && response.grnNo.isNotEmpty
        ? response.grnNo
        : (_loadedReceiptNum ?? _receiptNumController.text.trim());

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xffEAF1FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xffBFD3FF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "GRN No: $displayGrnNo",
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Organization: ${firstItem.organizationCode}",
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Return Status: ${response?.returnStatus ?? "-"}",
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          if ((response?.message ?? "").isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              "Message: ${response!.message}",
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  "Total Lines: ${response?.totalLines ?? _grnItems.length} | "
                      "Selected: ${_selectedItems.length} | "
                      "Ready Qty: ${_formatNum(_totalQuantity)}",
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xff1E5AA8),
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _isSubmitting ? null : _toggleSelectAllItems,
                icon: Icon(
                  _isAllSelected
                      ? Icons.check_box
                      : Icons.check_box_outline_blank,
                  size: 18,
                ),
                label: Text(
                  _isAllSelected ? "Unselect All" : "Select All",
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 135,
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQtyBox({
    required String title,
    required String value,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
        decoration: BoxDecoration(
          color: const Color(0xffF7F9FC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditableReceivedQtyBox(MultipleItemGrnListItem item) {
    final controller = _getDeliverQtyController(item);

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
        decoration: BoxDecoration(
          color: const Color(0xffF7F9FC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          children: [
            const Text(
              "Deliver Qty",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 4),
            TextFormField(
              controller: controller,
              enabled: !_isSubmitting,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textAlign: TextAlign.center,
              inputFormatters: [
                TextInputFormatter.withFunction(
                      (oldValue, newValue) {
                    if (newValue.text.isEmpty) return newValue;

                    final bool isValid = RegExp(
                      r'^\d*\.?\d{0,3}$',
                    ).hasMatch(newValue.text);

                    return isValid ? newValue : oldValue;
                  },
                ),
              ],
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Colors.black87,
              ),
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  vertical: 4,
                  horizontal: 4,
                ),
                border: InputBorder.none,
                errorStyle: TextStyle(
                  fontSize: 9,
                  height: 0.8,
                ),
              ),
              onChanged: (value) {
                _handleDeliverQtyChange(
                  item: item,
                  value: value,
                );
              },
              validator: (value) {
                final bool selected = _isItemSelected(item);

                if (!selected) return null;

                if (value == null || value.trim().isEmpty) {
                  return "Required";
                }

                final inputQty = num.tryParse(value.trim());

                if (inputQty == null || inputQty <= 0) {
                  return "Invalid";
                }

                if (inputQty > item.readyDeliverQty) {
                  return "Max ${_formatNum(item.readyDeliverQty)}";
                }

                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocatorDropdown(MultipleItemGrnListItem item) {
    final int organizationId = item.organizationId;
    final bool isLoading = _loadingLocatorOrgIds.contains(organizationId);
    final String? loadError = _locatorLoadErrorsByOrg[organizationId];
    final List<GrnLocatorItem> locators =
        _locatorItemsByOrg[organizationId] ?? const <GrnLocatorItem>[];

    final int? selectedLocatorId =
    _selectedLocatorIdByItem[item];

    final bool selectedValueExists = selectedLocatorId != null &&
        locators.any((locator) => locator.locatorId == selectedLocatorId);

    if (isLoading) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xffF7F9FC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: const Row(
          children: [
            SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                "Loading locators...",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black54,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (loadError != null && locators.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                loadError,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.red,
                ),
              ),
            ),
            TextButton(
              onPressed: _isSubmitting
                  ? null
                  : () => _retryLocatorLoad(organizationId),
              child: const Text("Retry"),
            ),
          ],
        ),
      );
    }

    return DropdownButtonFormField<int>(
      key: ValueKey(
        "locator_${item.receiveTxnId}_${selectedLocatorId ?? 0}_${locators.length}",
      ),
      value: selectedValueExists ? selectedLocatorId : null,
      isExpanded: true,
      menuMaxHeight: 350,
      decoration: InputDecoration(
        labelText: "Locator",
        hintText: "Select Locator",
        prefixIcon: const Icon(Icons.location_on_outlined),
        filled: true,
        fillColor: const Color(0xffF7F9FC),
        isDense: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: Colors.grey.shade300,
          ),
        ),
      ),
      items: locators.map((locator) {
        return DropdownMenuItem<int>(
          value: locator.locatorId,
          child: Tooltip(
            message:
            "${locator.fullLocator}\n${locator.subinventoryCode}\n${locator.description}",
            child: Text(
              "${locator.subinventoryCode} | ${locator.fullLocator}  [${locator.locatorId}]",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }).toList(),
      onChanged: (_isSubmitting || locators.isEmpty)
          ? null
          : (value) {
        setState(() {
          _selectedLocatorIdByItem[item] = value;
        });
      },
      validator: (value) {
        if (!_isItemSelected(item)) {
          return null;
        }

        if (value == null || value <= 0) {
          return "Locator required";
        }

        return null;
      },
    );
  }

  Widget _buildGrnItemCard({
    required MultipleItemGrnListItem item,
    required int index,
  }) {
    final bool selected = _isItemSelected(item);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: selected ? const Color(0xffF0F7FF) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected ? const Color(0xff1E5AA8) : Colors.grey.shade300,
          width: selected ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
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
              GestureDetector(
                onTap: _isSubmitting ? null : () => _toggleItemSelection(item),
                child: Container(
                  height: 36,
                  width: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xff0D47A1)
                        : const Color(0xff1E5AA8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    (index + 1).toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: _isSubmitting ? null : () => _toggleItemSelection(item),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.itemCode,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.itemDescription,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Checkbox(
                value: selected,
                activeColor: const Color(0xff1E5AA8),
                onChanged: _isSubmitting
                    ? null
                    : (_) {
                  _toggleItemSelection(item);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildQtyBox(
                title: "Received",
                value: _formatNum(item.receivedQty),
              ),
              const SizedBox(width: 8),
              _buildQtyBox(
                title: "Ready",
                value: _formatNum(item.readyDeliverQty),
              ),
              const SizedBox(width: 8),
              _buildEditableReceivedQtyBox(item),
            ],
          ),
          const SizedBox(height: 12),
          _buildLocatorDropdown(item),
          const SizedBox(height: 12),
          _buildInfoRow("GRN No", item.grnNo),
          _buildInfoRow("PO Number", item.poNumber),
// _buildInfoRow("Receive Txn ID", item.receiveTxnId.toString()),
// _buildInfoRow("Parent Txn ID", item.parentTxnId.toString()),
// _buildInfoRow("Parent Txn Type", item.parentTxnType),
// _buildInfoRow("Inventory Item ID", item.inventoryItemId.toString()),
          _buildInfoRow(
            "Organization",
            "${item.organizationCode} (${item.organizationId})",
          ),
// _buildInfoRow("PO Header ID", item.poHeaderId.toString()),
// _buildInfoRow("PO Line ID", item.poLineId.toString()),
// _buildInfoRow("Line Location", item.poLineLocationId.toString()),
// _buildInfoRow("Distribution ID", item.poDistributionId.toString()),
// _buildInfoRow(
//   "Already Delivered",
//   _formatNum(item.alreadyDeliveredQty),
// ),
// _buildInfoRow(
//   "Pending Interface",
//   _formatNum(item.pendingInterfaceQty),
// ),
          _buildInfoRow("UOM", item.unitOfMeasure),
// _buildInfoRow("Inspection", item.inspectionRequiredFlag),
// _buildInfoRow("Delivery Status", item.deliveryStatus),
        ],
      ),
    );
  }

  Widget _buildSelectedSummary() {
    if (_grnItems.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: Color(0xff1E5AA8),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Selected Items: ${_selectedItems.length}",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xff1E5AA8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: _isSubmitting ? null : _submitSelectedItems,
              icon: _isSubmitting
                  ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const Icon(Icons.send),
              label: Text(
                _isSubmitting ? "Submitting..." : "Submit Selected Items",
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff1E5AA8),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResponseView() {
    if (_errorMessage != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Text(
          _errorMessage!,
          style: const TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    if (_grnItems.isEmpty) {
      return const SizedBox.shrink();
    }

    return Form(
      key: _listFormKey,
      child: Column(
        children: [
          _buildHeaderInfo(),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _grnItems.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = _grnItems[index];

              return _buildGrnItemCard(
                item: item,
                index: index,
              );
            },
          ),
          _buildSelectedSummary(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xffEEF4FF),
      appBar: CommonAppBar(appBartitle: "PO11${widget.fromName}"),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildLoadForm(),
              const SizedBox(height: 16),
              _buildResponseView(),
            ],
          ),
        ),
      ),
    );
  }
}

class MultipleItemGrnListResponse {
  final int statusCode;
  final String returnStatus;
  final String grnNo;
  final List<MultipleItemGrnListItem> items;
  final int totalLines;
  final String message;

  MultipleItemGrnListResponse({
    required this.statusCode,
    required this.returnStatus,
    required this.grnNo,
    required this.items,
    required this.totalLines,
    required this.message,
  });

  factory MultipleItemGrnListResponse.fromJson(Map<String, dynamic> json) {
    final rawItems = json["items"];

    return MultipleItemGrnListResponse(
      statusCode: _asInt(json["status_code"]),
      returnStatus: json["return_status"]?.toString() ?? "",
      grnNo: json["grn_no"]?.toString() ?? "",
      items: rawItems is List
          ? rawItems
          .whereType<Map>()
          .map(
            (e) => MultipleItemGrnListItem.fromJson(
          Map<String, dynamic>.from(e),
        ),
      )
          .toList()
          : <MultipleItemGrnListItem>[],
      totalLines: _asInt(json["total_lines"]),
      message: json["message"]?.toString() ?? "",
    );
  }

  static int _asInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}

class MultipleItemGrnListItem {
  final String selected;
  final String grnNo;
  final String itemCode;
  final String itemDescription;
  final int inventoryItemId;
  final int organizationId;
  final String organizationCode;
  final String poNumber;
  final int poHeaderId;
  final int poLineId;
  final int poLineLocationId;
  final int poDistributionId;
  final int receiveTxnId;
  final int parentTxnId;
  final String parentTxnType;
  final String inspectionRequiredFlag;
  final num receivedQty;
  final num alreadyDeliveredQty;
  final num pendingInterfaceQty;
  final num readyDeliverQty;
  final num deliverQty;
  final String unitOfMeasure;
  final String deliveryStatus;

  MultipleItemGrnListItem({
    required this.selected,
    required this.grnNo,
    required this.itemCode,
    required this.itemDescription,
    required this.inventoryItemId,
    required this.organizationId,
    required this.organizationCode,
    required this.poNumber,
    required this.poHeaderId,
    required this.poLineId,
    required this.poLineLocationId,
    required this.poDistributionId,
    required this.receiveTxnId,
    required this.parentTxnId,
    required this.parentTxnType,
    required this.inspectionRequiredFlag,
    required this.receivedQty,
    required this.alreadyDeliveredQty,
    required this.pendingInterfaceQty,
    required this.readyDeliverQty,
    required this.deliverQty,
    required this.unitOfMeasure,
    required this.deliveryStatus,
  });

  factory MultipleItemGrnListItem.fromJson(Map<String, dynamic> json) {
    return MultipleItemGrnListItem(
      selected: json["selected"]?.toString() ?? "N",
      grnNo: json["grn_no"]?.toString() ?? "",
      itemCode: json["item_code"]?.toString() ?? "",
      itemDescription: json["item_description"]?.toString() ?? "",
      inventoryItemId: _asInt(json["inventory_item_id"]),
      organizationId: _asInt(json["organization_id"]),
      organizationCode: json["organization_code"]?.toString() ?? "",
      poNumber: json["po_number"]?.toString() ?? "",
      poHeaderId: _asInt(json["po_header_id"]),
      poLineId: _asInt(json["po_line_id"]),
      poLineLocationId: _asInt(json["po_line_location_id"]),
      poDistributionId: _asInt(json["po_distribution_id"]),
      receiveTxnId: _asInt(json["receive_txn_id"]),
// Comes directly from POST GRN List response.
      parentTxnId: _asInt(json["parent_txn_id"]),
      parentTxnType: json["parent_txn_type"]?.toString() ?? "",
      inspectionRequiredFlag:
      json["inspection_required_flag"]?.toString() ?? "",
      receivedQty: _asNum(json["received_qty"]),
      alreadyDeliveredQty: _asNum(json["already_delivered_qty"]),
      pendingInterfaceQty: _asNum(json["pending_interface_qty"]),
      readyDeliverQty: _asNum(json["ready_deliver_qty"]),
      deliverQty: _asNum(json["deliver_qty"]),
      unitOfMeasure: json["unit_of_measure"]?.toString() ?? "",
      deliveryStatus: json["delivery_status"]?.toString() ?? "",
    );
  }

  static int _asInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  static num _asNum(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value;
    return num.tryParse(value.toString()) ?? 0;
  }
}


class GrnLocatorListResponse {
  final int statusCode;
  final String returnStatus;
  final List<GrnLocatorItem> items;

  GrnLocatorListResponse({
    required this.statusCode,
    required this.returnStatus,
    required this.items,
  });

  factory GrnLocatorListResponse.fromJson(Map<String, dynamic> json) {
    final rawItems = json["items"];

    return GrnLocatorListResponse(
      statusCode: _asInt(json["status_code"]),
      returnStatus: json["return_status"]?.toString() ?? "",
      items: rawItems is List
          ? rawItems
          .whereType<Map>()
          .map(
            (e) => GrnLocatorItem.fromJson(
          Map<String, dynamic>.from(e),
        ),
      )
          .toList()
          : <GrnLocatorItem>[],
    );
  }

  static int _asInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}

class GrnLocatorItem {
  final int locatorId;
  final String subinventoryCode;
  final String description;
  final String fullLocator;

  GrnLocatorItem({
    required this.locatorId,
    required this.subinventoryCode,
    required this.description,
    required this.fullLocator,
  });

  factory GrnLocatorItem.fromJson(Map<String, dynamic> json) {
    return GrnLocatorItem(
// Comes directly from PUT Locator List response.
      locatorId: _asInt(json["LOCATOR_ID"]),
      subinventoryCode: json["SUBINVENTORY_CODE"]?.toString() ?? "",
      description: json["DESCRIPTION"]?.toString() ?? "",
      fullLocator: json["FULL_LOCATOR"]?.toString() ?? "",
    );
  }

  static int _asInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}

class MultipleItemGrnPutResult {
  final int receiveTxnId;
  final num qty;
  final bool isSuccess;
  final int httpStatusCode;
  final String message;
  final String requestId;
  final String requestStatus;

  MultipleItemGrnPutResult({
    required this.receiveTxnId,
    required this.qty,
    required this.isSuccess,
    required this.httpStatusCode,
    required this.message,
    required this.requestId,
    required this.requestStatus,
  });
}
