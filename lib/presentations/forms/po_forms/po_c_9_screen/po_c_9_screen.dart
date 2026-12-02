//
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
//
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_data/models/depot_model.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/config/app_config.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
//
// class PoC9Screen extends StatelessWidget {
//   const PoC9Screen({super.key, required this.fromName});
//
//   static const String routeName = "PO-C-9-SCREEN";
//   static const String routePath = "/PO-C-9-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return POC9ScreenBody(fromName: fromName);
//   }
// }
//
// class POC9ScreenBody extends StatefulWidget {
//   const POC9ScreenBody({super.key, required this.fromName});
//
//   final String fromName;
//
//   @override
//   State<POC9ScreenBody> createState() => _POC9ScreenBodyState();
// }
//
// class _POC9ScreenBodyState extends State<POC9ScreenBody> {
//   late final AppConfig _config;
//   late final String _baseUrl;
//
//   final GlobalKey<FormState> _loadFormKey = GlobalKey<FormState>();
//   final GlobalKey<FormState> _listFormKey = GlobalKey<FormState>();
//
//   final TextEditingController _receiptNumController = TextEditingController();
//
//   final Map<int, TextEditingController> _receivedQtyControllers = {};
//
//   late UserInfoModel loggedUser;
//
//   // Logged-in user organization list
//   List<DepotModel> _organizationList = [];
//   DepotModel? _selectedOrganization;
//   bool _isLoadingOrganization = false;
//   String? _organizationError;
//
//   // Receipt numbers loaded organization-wise from Multiple_Item_GRN_List2
//   List<String> _receiptNumberList = [];
//   String? _selectedReceiptNumber;
//   bool _isLoadingReceiptNumbers = false;
//   String? _receiptNumberError;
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
//   Set<int> _selectedTransactionIds = {};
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
//     _fetchUserOrgList();
//
//     debugPrint("========================================");
//     debugPrint("✅ PO-C-9 RAW BASE URL   => ${_config.baseUrl}");
//     debugPrint("✅ PO-C-9 FINAL BASE URL => $_baseUrl");
//     debugPrint("========================================");
//
//     /// Test value chaile uncomment kore test korte paro
//     /// _receiptNumController.text = "70516490000002";
//   }
//
//   String _normalizeRproBaseUrl(String rawBaseUrl) {
//     String baseUrl = rawBaseUrl.trim();
//
//     // Remove trailing slash/slashes.
//     baseUrl = baseUrl.replaceAll(RegExp(r'/+$'), '');
//
//     // Already complete ORDS base URL.
//     if (baseUrl.toLowerCase().endsWith('/ords/rpro')) {
//       return baseUrl;
//     }
//
//     // If base URL already ends with /ords, only append /rpro.
//     if (baseUrl.toLowerCase().endsWith('/ords')) {
//       return '$baseUrl/rpro';
//     }
//
//     // Example:
//     // https://e502.sihirbox.com:8072
//     // -> https://e502.sihirbox.com:8072/ords/rpro
//     return '$baseUrl/ords/rpro';
//   }
//
//   Future<void> _fetchUserOrgList() async {
//     if (!mounted) return;
//
//     setState(() {
//       _isLoadingOrganization = true;
//       _organizationError = null;
//       _organizationList = [];
//       _selectedOrganization = null;
//
//       _receiptNumberList = [];
//       _selectedReceiptNumber = null;
//       _receiptNumberError = null;
//       _receiptNumController.clear();
//     });
//
//     try {
//       final uri = Uri.parse("$_baseUrl/batch/userorgs");
//
//       debugPrint("==========================================");
//       debugPrint("✅ USER ORGANIZATION POST API");
//       debugPrint("✅ URL     => $uri");
//       debugPrint("✅ USER ID => ${loggedUser.userId}");
//       debugPrint("==========================================");
//
//       final response = await http.post(
//         uri,
//         headers: const {
//           "Content-Type": "application/json",
//           "Accept": "application/json",
//         },
//         body: jsonEncode({
//           "userid": loggedUser.userId,
//         }),
//       ).timeout(
//         const Duration(seconds: 30),
//       );
//
//       final body = utf8.decode(response.bodyBytes).trim();
//
//       debugPrint("ORG Status Code   => ${response.statusCode}");
//       debugPrint("ORG Response Body => $body");
//
//       if (response.statusCode < 200 || response.statusCode >= 300) {
//         throw Exception(
//           "Organization API failed: HTTP ${response.statusCode}",
//         );
//       }
//
//       final dynamic decodedResponse;
//       try {
//         decodedResponse = jsonDecode(body);
//       } catch (_) {
//         throw Exception("Invalid Organization API JSON response");
//       }
//
//       if (decodedResponse is! Map) {
//         throw Exception("Invalid Organization API response format");
//       }
//
//       final map = Map<String, dynamic>.from(decodedResponse);
//       final rawList = map["user_orgs"];
//
//       if (rawList is! List) {
//         throw Exception("user_orgs not found in response");
//       }
//
//       final organizations = rawList
//           .whereType<Map>()
//           .map(
//             (e) => DepotModel.fromJson(
//           Map<String, dynamic>.from(e),
//         ),
//       )
//           .toList()
//         ..sort(
//               (a, b) => a.organizationName.compareTo(b.organizationName),
//         );
//
//       if (!mounted) return;
//
//       DepotModel? autoSelectedOrganization;
//
//       setState(() {
//         _organizationList = organizations;
//
//         // User-er only one organization thakle auto select korbe.
//         if (_organizationList.length == 1) {
//           autoSelectedOrganization = _organizationList.first;
//           _selectedOrganization = autoSelectedOrganization;
//         }
//       });
//
//       // Single organization hole receipt list-o automatically load hobe.
//       if (autoSelectedOrganization != null) {
//         await _fetchReceiptNumberList(autoSelectedOrganization!);
//       }
//     } catch (e, stackTrace) {
//       debugPrint("❌ Organization List Error => $e");
//       debugPrint("$stackTrace");
//
//       if (!mounted) return;
//
//       setState(() {
//         _organizationList = [];
//         _selectedOrganization = null;
//         _organizationError = e.toString().replaceFirst("Exception: ", "");
//
//         _receiptNumberList = [];
//         _selectedReceiptNumber = null;
//         _receiptNumberError = null;
//         _receiptNumController.clear();
//       });
//     } finally {
//       if (!mounted) return;
//
//       setState(() {
//         _isLoadingOrganization = false;
//       });
//     }
//   }
//
//   String _normalizeJsonKey(String key) {
//     return key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
//   }
//
//   bool _isReceiptNumberKey(String key) {
//     final normalized = _normalizeJsonKey(key);
//     return normalized == 'receiptnum' ||
//         normalized == 'receiptnumber' ||
//         normalized == 'receiptno' ||
//         normalized == 'receipt';
//   }
//
//   /// Multiple_Item_GRN_List2 response-er wrapper/key change holeo
//   /// common receipt-number key gulo theke value ber korbe.
//   List<String> _extractReceiptNumbers(dynamic decoded) {
//     final result = <String>[];
//     final seen = <String>{};
//
//     void addValue(dynamic value) {
//       if (value == null || value is Map || value is List) return;
//
//       final receipt = value.toString().trim();
//       if (receipt.isEmpty || receipt.toLowerCase() == 'null') return;
//
//       if (seen.add(receipt)) {
//         result.add(receipt);
//       }
//     }
//
//     void scan(dynamic value, {bool scalarListIsReceiptList = false}) {
//       if (value is Map) {
//         for (final entry in value.entries) {
//           final key = entry.key.toString();
//           final normalizedKey = _normalizeJsonKey(key);
//           final entryValue = entry.value;
//
//           if (_isReceiptNumberKey(key)) {
//             if (entryValue is List) {
//               for (final v in entryValue) {
//                 addValue(v);
//               }
//             } else {
//               addValue(entryValue);
//             }
//           }
//
//           final bool receiptWrapper =
//               normalizedKey.contains('receipt') && entryValue is List;
//
//           scan(
//             entryValue,
//             scalarListIsReceiptList: receiptWrapper,
//           );
//         }
//         return;
//       }
//
//       if (value is List) {
//         final bool allScalar = value.every(
//               (e) => e == null || (e is! Map && e is! List),
//         );
//
//         if (scalarListIsReceiptList && allScalar) {
//           for (final item in value) {
//             addValue(item);
//           }
//           return;
//         }
//
//         for (final item in value) {
//           scan(item);
//         }
//       }
//     }
//
//     // Root direct scalar-list response-o support korbe.
//     if (decoded is List &&
//         decoded.every((e) => e == null || (e is! Map && e is! List))) {
//       for (final item in decoded) {
//         addValue(item);
//       }
//     } else {
//       scan(decoded);
//     }
//
//     return result;
//   }
//
//   // Future<void> _fetchReceiptNumberList(DepotModel organization) async {
//   //   if (!mounted) return;
//   //
//   //   setState(() {
//   //     _isLoadingReceiptNumbers = true;
//   //     _receiptNumberError = null;
//   //     _receiptNumberList = [];
//   //     _selectedReceiptNumber = null;
//   //     _receiptNumController.clear();
//   //     _clearLoadedGrnData();
//   //   });
//   //
//   //   try {
//   //     // Receipt dropdown API now uses the page's dynamic ORDS base URL.
//   //     final uri = Uri.parse(
//   //       "$_baseUrl/po/Multiple_Item_GRN_List2",
//   //     ).replace(
//   //       queryParameters: {
//   //         "p_organization_id": organization.organizationId.toString(),
//   //       },
//   //     );
//   //
//   //     debugPrint("==========================================");
//   //     debugPrint("✅ RECEIPT NUMBER LIST GET API");
//   //     debugPrint("✅ URL      => $uri");
//   //     debugPrint("✅ ORG ID   => ${organization.organizationId}");
//   //     debugPrint("✅ ORG CODE => ${organization.organizationCode}");
//   //     debugPrint("==========================================");
//   //
//   //     final response = await http.get(
//   //       uri,
//   //       headers: const {
//   //         "Accept": "application/json",
//   //       },
//   //     ).timeout(
//   //       const Duration(seconds: 30),
//   //     );
//   //
//   //     final body = utf8.decode(response.bodyBytes).trim();
//   //
//   //     debugPrint("RECEIPT LIST Status Code   => ${response.statusCode}");
//   //     debugPrint("RECEIPT LIST Response Body => $body");
//   //
//   //     if (response.statusCode < 200 || response.statusCode >= 300) {
//   //       throw Exception(
//   //         "Receipt Number API failed: HTTP ${response.statusCode}",
//   //       );
//   //     }
//   //
//   //     dynamic decodedResponse;
//   //     try {
//   //       decodedResponse = jsonDecode(body);
//   //     } catch (_) {
//   //       throw Exception("Invalid Receipt Number API JSON response");
//   //     }
//   //
//   //     final receiptNumbers = _extractReceiptNumbers(decodedResponse);
//   //
//   //     if (!mounted) return;
//   //
//   //     setState(() {
//   //       _receiptNumberList = receiptNumbers;
//   //
//   //       if (_receiptNumberList.length == 1) {
//   //         _selectedReceiptNumber = _receiptNumberList.first;
//   //         _receiptNumController.text = _selectedReceiptNumber!;
//   //       }
//   //
//   //       if (_receiptNumberList.isEmpty) {
//   //         _receiptNumberError =
//   //         "No Receipt Number found for ${organization.organizationCode}";
//   //       }
//   //     });
//   //   } catch (e, stackTrace) {
//   //     debugPrint("❌ Receipt Number List Error => $e");
//   //     debugPrint("$stackTrace");
//   //
//   //     if (!mounted) return;
//   //
//   //     setState(() {
//   //       _receiptNumberList = [];
//   //       _selectedReceiptNumber = null;
//   //       _receiptNumController.clear();
//   //       _receiptNumberError = e.toString().replaceFirst("Exception: ", "");
//   //     });
//   //   } finally {
//   //     if (!mounted) return;
//   //
//   //     setState(() {
//   //       _isLoadingReceiptNumbers = false;
//   //     });
//   //   }
//   // }
//
//
//
//   Future<void> _fetchReceiptNumberList(DepotModel organization) async {
//     if (!mounted) return;
//
//     setState(() {
//       _isLoadingReceiptNumbers = true;
//       _receiptNumberError = null;
//       _receiptNumberList = [];
//       _selectedReceiptNumber = null;
//       _receiptNumController.clear();
//       _clearLoadedGrnData();
//     });
//
//     try {
//       final uri = Uri.parse(
//         "$_baseUrl/po/Multiple_Item_GRN_List2",
//       ).replace(
//         queryParameters: {
//           "TYPE": "ACCEPT",
//           "p_organization_id": organization.organizationId.toString(),
//         },
//       );
//
//       debugPrint("==========================================");
//       debugPrint("✅ RECEIPT NUMBER LIST GET API");
//       debugPrint("✅ URL      => $uri");
//       debugPrint("✅ TYPE     => ACCEPT");
//       debugPrint("✅ ORG ID   => ${organization.organizationId}");
//       debugPrint("✅ ORG CODE => ${organization.organizationCode}");
//       debugPrint("==========================================");
//
//       final response = await http.get(
//         uri,
//         headers: const {
//           "Accept": "application/json",
//         },
//       ).timeout(
//         const Duration(seconds: 30),
//       );
//
//       final body = utf8.decode(response.bodyBytes).trim();
//
//       debugPrint("RECEIPT LIST Status Code   => ${response.statusCode}");
//       debugPrint("RECEIPT LIST Response Body => $body");
//
//       if (response.statusCode < 200 || response.statusCode >= 300) {
//         throw Exception(
//           "Receipt Number API failed: HTTP ${response.statusCode}",
//         );
//       }
//
//       dynamic decodedResponse;
//
//       try {
//         decodedResponse = jsonDecode(body);
//       } catch (_) {
//         throw Exception("Invalid Receipt Number API JSON response");
//       }
//
//       final receiptNumbers = _extractReceiptNumbers(decodedResponse);
//
//       if (!mounted) return;
//
//       setState(() {
//         _receiptNumberList = receiptNumbers;
//
//         if (_receiptNumberList.length == 1) {
//           _selectedReceiptNumber = _receiptNumberList.first;
//           _receiptNumController.text = _selectedReceiptNumber!;
//         }
//
//         if (_receiptNumberList.isEmpty) {
//           _receiptNumberError =
//           "No Receipt Number found for ${organization.organizationCode}";
//         }
//       });
//     } catch (e, stackTrace) {
//       debugPrint("❌ Receipt Number List Error => $e");
//       debugPrint("$stackTrace");
//
//       if (!mounted) return;
//
//       setState(() {
//         _receiptNumberList = [];
//         _selectedReceiptNumber = null;
//         _receiptNumController.clear();
//         _receiptNumberError =
//             e.toString().replaceFirst("Exception: ", "");
//       });
//     } finally {
//       if (!mounted) return;
//
//       setState(() {
//         _isLoadingReceiptNumbers = false;
//       });
//     }
//   }
//
//
//   void _clearLoadedGrnData() {
//     _clearReceivedQtyControllers();
//     _errorMessage = null;
//     _loadedReceiptNum = null;
//     _multipleItemGrnListResponse = null;
//     _grnItems = [];
//     _selectedTransactionIds.clear();
//   }
//
//   @override
//   void dispose() {
//     _receiptNumController.dispose();
//     _clearReceivedQtyControllers();
//     super.dispose();
//   }
//
//   void _clearReceivedQtyControllers() {
//     for (final controller in _receivedQtyControllers.values) {
//       controller.dispose();
//     }
//     _receivedQtyControllers.clear();
//   }
//
//   void _createReceivedQtyControllers(List<MultipleItemGrnListItem> items) {
//     _clearReceivedQtyControllers();
//
//     for (final item in items) {
//       _receivedQtyControllers[item.transactionId] = TextEditingController(
//         text: _formatNum(item.quantity),
//       );
//     }
//   }
//
//   TextEditingController _getReceivedQtyController(
//       MultipleItemGrnListItem item,
//       ) {
//     return _receivedQtyControllers.putIfAbsent(
//       item.transactionId,
//           () => TextEditingController(
//         text: _formatNum(item.quantity),
//       ),
//     );
//   }
//
//   bool _isItemSelected(MultipleItemGrnListItem item) {
//     return _selectedTransactionIds.contains(item.transactionId);
//   }
//
//   bool get _isAllSelected {
//     return _grnItems.isNotEmpty &&
//         _selectedTransactionIds.length == _grnItems.length;
//   }
//
//   void _toggleItemSelection(MultipleItemGrnListItem item) {
//     if (_isSubmitting) return;
//
//     setState(() {
//       if (_selectedTransactionIds.contains(item.transactionId)) {
//         _selectedTransactionIds.remove(item.transactionId);
//       } else {
//         _selectedTransactionIds.add(item.transactionId);
//       }
//     });
//   }
//
//   void _toggleSelectAllItems() {
//     if (_isSubmitting) return;
//
//     setState(() {
//       if (_isAllSelected) {
//         _selectedTransactionIds.clear();
//       } else {
//         _selectedTransactionIds =
//             _grnItems.map((item) => item.transactionId).toSet();
//       }
//     });
//   }
//
//   Future<void> _getMultipleItemGrnList() async {
//     if (_isLoadingOrganization) {
//       _showSnackBar("Organization list is still loading");
//       return;
//     }
//
//     if (!_loadFormKey.currentState!.validate()) return;
//
//     if (_selectedOrganization == null) {
//       _showSnackBar("Please Select Organization");
//       return;
//     }
//
//     FocusScope.of(context).unfocus();
//
//     final String receiptNum =
//     (_selectedReceiptNumber ?? _receiptNumController.text).trim();
//
//     if (receiptNum.isEmpty) {
//       _showSnackBar("Please Select Receipt Number");
//       return;
//     }
//
//     final selectedOrganization = _selectedOrganization!;
//
//     debugPrint("==========================================");
//     debugPrint("✅ LOAD GRN WITH SELECTED ORGANIZATION");
//     debugPrint("ORG ID   => ${selectedOrganization.organizationId}");
//     debugPrint("ORG CODE => ${selectedOrganization.organizationCode}");
//     debugPrint("ORG NAME => ${selectedOrganization.organizationName}");
//     debugPrint("RECEIPT  => $receiptNum");
//     debugPrint("==========================================");
//
//     _clearReceivedQtyControllers();
//
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//       _loadedReceiptNum = receiptNum;
//       _multipleItemGrnListResponse = null;
//       _grnItems = [];
//       _selectedTransactionIds.clear();
//     });
//
//     try {
//       final uri = Uri.parse(
//         "$_baseUrl/po/Multiple_Item_GRN_List",
//       ).replace(
//         queryParameters: {
//           "p_receipt_num": receiptNum,
//         },
//       );
//
//       debugPrint("==========================================");
//       debugPrint("✅ Multiple Item GRN List GET API");
//       debugPrint("✅ URL     => $uri");
//       debugPrint("✅ Receipt => $receiptNum");
//       debugPrint("==========================================");
//
//       final response = await http.get(
//         uri,
//         headers: const {
//           "Accept": "application/json",
//         },
//       ).timeout(
//         const Duration(seconds: 30),
//       );
//
//       debugPrint("==========================================");
//       debugPrint("GET Status Code   => ${response.statusCode}");
//       debugPrint("GET Response Body => ${response.body}");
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
//       try {
//         decodedResponse = jsonDecode(response.body);
//       } catch (e) {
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
//               "Return Status: ${result.returnStatus}\n\n"
//               "Response:\n${response.body}";
//         });
//         return;
//       }
//
//       if (result.items.isEmpty) {
//         setState(() {
//           _multipleItemGrnListResponse = result;
//           _grnItems = [];
//           _selectedTransactionIds.clear();
//           _errorMessage = "No item found.";
//         });
//         return;
//       }
//
//       _createReceivedQtyControllers(result.items);
//
//       setState(() {
//         _multipleItemGrnListResponse = result;
//         _grnItems = result.items;
//         _selectedTransactionIds.clear();
//         _errorMessage = null;
//       });
//     } catch (e, stackTrace) {
//       debugPrint("❌ Multiple Item GRN List GET Error => $e");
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
//   Future<void> _submitSelectedItemsByLoop() async {
//     FocusScope.of(context).unfocus();
//
//     if (_selectedTransactionIds.isEmpty) {
//       _showSnackBar("Minimum 1 ta item select korte hobe");
//       return;
//     }
//
//     if (!_listFormKey.currentState!.validate()) return;
//
//     final List<MultipleItemGrnListItem> selectedItems = _grnItems
//         .where((item) => _selectedTransactionIds.contains(item.transactionId))
//         .toList();
//
//     for (final item in selectedItems) {
//       final controller = _getReceivedQtyController(item);
//       final receiveQty = num.tryParse(controller.text.trim()) ?? 0;
//
//       if (receiveQty <= 0) {
//         _showSnackBar(
//           "Transaction ${item.transactionId} er receive qty 0 er cheye boro dite hobe",
//         );
//         return;
//       }
//
//       if (receiveQty > item.quantity) {
//         _showSnackBar(
//           "Transaction ${item.transactionId} er receive qty Quantity (${_formatNum(item.quantity)}) er cheye boro hote parbe na",
//         );
//         return;
//       }
//     }
//
//     setState(() {
//       _isSubmitting = true;
//     });
//
//     final List<MultipleItemGrnPutResult> submitResults = [];
//
//     try {
//       for (final item in selectedItems) {
//         final controller = _getReceivedQtyController(item);
//         final receiveQty = num.tryParse(controller.text.trim()) ?? 0;
//
//         final uri = Uri.parse(
//           "$_baseUrl/po/Multiple_Item_GRN",
//         ).replace(
//           queryParameters: {
//             "p_receive_txn_id": item.transactionId.toString(),
//             "p_user_name": loggedUser.userId.toString(),
//             "p_qty": _formatNum(receiveQty),
//           },
//         );
//
//         debugPrint("==========================================");
//         debugPrint("✅ Multiple Item GRN PUT API");
//         debugPrint("✅ URL => $uri");
//         debugPrint("==========================================");
//
//         try {
//           /// Important:
//           /// Body pathano hocche na, tai Content-Type: application/json deya jabe na.
//           /// Na hole ORDS empty body parse korte giye EOF error dite pare.
//           final response = await http.put(
//             uri,
//             headers: const {
//               "Accept": "application/json",
//             },
//           ).timeout(
//             const Duration(seconds: 30),
//           );
//
//           debugPrint("PUT Status Code: ${response.statusCode}");
//           debugPrint("PUT Response Body: ${response.body}");
//
//           dynamic decodedResponse;
//
//           try {
//             decodedResponse = jsonDecode(response.body);
//           } catch (_) {
//             decodedResponse = response.body;
//           }
//
//           final bool isSuccess = _isPutApiSuccess(
//             httpStatusCode: response.statusCode,
//             decodedResponse: decodedResponse,
//           );
//
//           submitResults.add(
//             MultipleItemGrnPutResult(
//               transactionId: item.transactionId,
//               qty: receiveQty,
//               isSuccess: isSuccess,
//               httpStatusCode: response.statusCode,
//               message: _getResponseMessage(decodedResponse),
//               requestId: _getRequestId(decodedResponse),
//               requestStatus: _getRequestStatus(decodedResponse),
//             ),
//           );
//         } catch (e) {
//           submitResults.add(
//             MultipleItemGrnPutResult(
//               transactionId: item.transactionId,
//               qty: receiveQty,
//               isSuccess: false,
//               httpStatusCode: 0,
//               message: "Something went wrong: $e",
//               requestId: "",
//               requestStatus: "",
//             ),
//           );
//         }
//       }
//
//       if (!mounted) return;
//
//       setState(() {
//         _isSubmitting = false;
//       });
//
//       final bool allSuccess = submitResults.every((result) => result.isSuccess);
//
//       await _showSubmitResultDialog(submitResults);
//
//       if (!mounted) return;
//
//       if (allSuccess) {
//         setState(() {
//           _selectedTransactionIds.clear();
//         });
//
//         await _getMultipleItemGrnList();
//       }
//     } catch (e) {
//       if (!mounted) return;
//
//       setState(() {
//         _isSubmitting = false;
//       });
//
//       await _showSingleErrorDialog("Something went wrong: $e");
//     }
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
//                               "Txn ID: ${result.transactionId}\n"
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
//       total += item.quantity;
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
//   void _handleReceivedQtyChange({
//     required MultipleItemGrnListItem item,
//     required String value,
//   }) {
//     final controller = _getReceivedQtyController(item);
//
//     if (value.trim().isEmpty) return;
//
//     final inputQty = num.tryParse(value.trim());
//
//     if (inputQty == null) return;
//
//     if (inputQty > item.quantity) {
//       controller.text = _formatNum(item.quantity);
//       controller.selection = TextSelection.fromPosition(
//         TextPosition(offset: controller.text.length),
//       );
//
//       _showSnackBar(
//         "Receive qty Quantity (${_formatNum(item.quantity)}) er cheye boro hote parbe na",
//       );
//     }
//   }
//
//   List<Map<String, dynamic>> getEditedReceivedQtyList() {
//     return _grnItems.map((item) {
//       final controller = _receivedQtyControllers[item.transactionId];
//       final receivedQty = num.tryParse(controller?.text.trim() ?? "0") ?? 0;
//
//       return {
//         "transaction_id": item.transactionId,
//         "po_header_id": item.poHeaderId,
//         "po_line_id": item.poLineId,
//         "po_line_location_id": item.poLineLocationId,
//         "po_distribution_id": item.poDistributionId,
//         "vendor_id": item.vendorId,
//         "operating_unit_id": item.operatingUnitId,
//         "organization_id": item.organizationId,
//         "organization_code": item.organizationCode,
//         "quantity": item.quantity,
//         "unit_of_measure": item.unitOfMeasure,
//         "receive_qty": receivedQty,
//         "inspection_required_flag": item.inspectionRequiredFlag,
//         "transaction_type": item.transactionType,
//       };
//     }).toList();
//   }
//
//   List<Map<String, dynamic>> getSelectedEditedReceivedQtyList() {
//     return _grnItems
//         .where((item) => _selectedTransactionIds.contains(item.transactionId))
//         .map((item) {
//       final controller = _receivedQtyControllers[item.transactionId];
//       final receivedQty = num.tryParse(controller?.text.trim() ?? "0") ?? 0;
//
//       return {
//         "transaction_id": item.transactionId,
//         "po_header_id": item.poHeaderId,
//         "po_line_id": item.poLineId,
//         "po_line_location_id": item.poLineLocationId,
//         "po_distribution_id": item.poDistributionId,
//         "vendor_id": item.vendorId,
//         "operating_unit_id": item.operatingUnitId,
//         "organization_id": item.organizationId,
//         "organization_code": item.organizationCode,
//         "quantity": item.quantity,
//         "unit_of_measure": item.unitOfMeasure,
//         "receive_qty": receivedQty,
//         "inspection_required_flag": item.inspectionRequiredFlag,
//         "transaction_type": item.transactionType,
//       };
//     }).toList();
//   }
//
//   Widget _buildOrganizationDropdown() {
//     if (_isLoadingOrganization) {
//       return Container(
//         width: double.infinity,
//         height: 56,
//         padding: const EdgeInsets.symmetric(horizontal: 14),
//         decoration: BoxDecoration(
//           color: const Color(0xffF7F9FC),
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: Colors.grey.shade300),
//         ),
//         child: const Row(
//           children: [
//             SizedBox(
//               height: 20,
//               width: 20,
//               child: CircularProgressIndicator(strokeWidth: 2),
//             ),
//             SizedBox(width: 12),
//             Expanded(
//               child: Text(
//                 "Loading Organization...",
//                 style: TextStyle(fontWeight: FontWeight.w600),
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
//         CustomDropdownSearch<DepotModel>(
//           hintText: "Select Organization",
//           value: _selectedOrganization,
//           enabled: !_isSubmitting &&
//               !_isLoading &&
//               _organizationList.isNotEmpty,
//           items: _organizationList,
//           onChanged: (value) async {
//             if (value == null) return;
//
//             setState(() {
//               _selectedOrganization = value;
//
//               _receiptNumberList = [];
//               _selectedReceiptNumber = null;
//               _receiptNumberError = null;
//               _receiptNumController.clear();
//
//               _clearLoadedGrnData();
//             });
//
//             debugPrint("==========================================");
//             debugPrint("✅ SELECTED ORGANIZATION");
//             debugPrint("ORG ID   => ${value.organizationId}");
//             debugPrint("ORG CODE => ${value.organizationCode}");
//             debugPrint("ORG NAME => ${value.organizationName}");
//             debugPrint("==========================================");
//
//             await _fetchReceiptNumberList(value);
//           },
//           validator: (value) {
//             if (value == null) {
//               return "Please Select Organization";
//             }
//             return null;
//           },
//         ),
//         if (_organizationError != null) ...[
//           const SizedBox(height: 6),
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Icon(
//                 Icons.error_outline,
//                 color: Colors.red,
//                 size: 17,
//               ),
//               const SizedBox(width: 6),
//               Expanded(
//                 child: Text(
//                   _organizationError!,
//                   style: const TextStyle(
//                     color: Colors.red,
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 6),
//               InkWell(
//                 onTap: _fetchUserOrgList,
//                 child: const Padding(
//                   padding: EdgeInsets.symmetric(vertical: 2),
//                   child: Text(
//                     "Retry",
//                     style: TextStyle(
//                       color: Color(0xff1E5AA8),
//                       fontSize: 12,
//                       fontWeight: FontWeight.w800,
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ],
//     );
//   }
//
//   Widget _buildReceiptNumberDropdown() {
//     if (_selectedOrganization == null) {
//       return CustomDropdownSearch<String>(
//         hintText: "Select Organization First",
//         value: null,
//         enabled: false,
//         items: const <String>[],
//         onChanged: (_) {},
//         validator: (_) {
//           if (_selectedOrganization != null) {
//             return "Please Select Receipt Number";
//           }
//           return null;
//         },
//       );
//     }
//
//     if (_isLoadingReceiptNumbers) {
//       return Container(
//         width: double.infinity,
//         height: 56,
//         padding: const EdgeInsets.symmetric(horizontal: 14),
//         decoration: BoxDecoration(
//           color: const Color(0xffF7F9FC),
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: Colors.grey.shade300),
//         ),
//         child: const Row(
//           children: [
//             SizedBox(
//               height: 20,
//               width: 20,
//               child: CircularProgressIndicator(strokeWidth: 2),
//             ),
//             SizedBox(width: 12),
//             Expanded(
//               child: Text(
//                 "Loading Receipt Numbers...",
//                 style: TextStyle(fontWeight: FontWeight.w600),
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
//         CustomDropdownSearch<String>(
//           hintText: "Select Receipt Number",
//           value: _selectedReceiptNumber,
//           enabled: !_isSubmitting &&
//               !_isLoading &&
//               !_isLoadingOrganization &&
//               _receiptNumberList.isNotEmpty,
//           items: _receiptNumberList,
//           onChanged: (value) {
//             if (value == null) return;
//
//             setState(() {
//               _selectedReceiptNumber = value;
//               _receiptNumController.text = value;
//               _clearLoadedGrnData();
//             });
//
//             debugPrint("==========================================");
//             debugPrint("✅ SELECTED RECEIPT NUMBER => $value");
//             debugPrint("==========================================");
//           },
//           validator: (value) {
//             if (_selectedOrganization != null && value == null) {
//               return "Please Select Receipt Number";
//             }
//             return null;
//           },
//         ),
//         if (_receiptNumberError != null) ...[
//           const SizedBox(height: 6),
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Icon(
//                 Icons.error_outline,
//                 color: Colors.red,
//                 size: 17,
//               ),
//               const SizedBox(width: 6),
//               Expanded(
//                 child: Text(
//                   _receiptNumberError!,
//                   style: const TextStyle(
//                     color: Colors.red,
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//               if (_selectedOrganization != null) ...[
//                 const SizedBox(width: 6),
//                 InkWell(
//                   onTap: () {
//                     _fetchReceiptNumberList(_selectedOrganization!);
//                   },
//                   child: const Padding(
//                     padding: EdgeInsets.symmetric(vertical: 2),
//                     child: Text(
//                       "Retry",
//                       style: TextStyle(
//                         color: Color(0xff1E5AA8),
//                         fontSize: 12,
//                         fontWeight: FontWeight.w800,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ],
//           ),
//         ],
//       ],
//     );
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
//             _buildOrganizationDropdown(),
//             const SizedBox(height: 16),
//             _buildReceiptNumberDropdown(),
//             const SizedBox(height: 18),
//             SizedBox(
//               width: double.infinity,
//               height: 48,
//               child: ElevatedButton.icon(
//                 onPressed: (_isLoading ||
//                     _isSubmitting ||
//                     _isLoadingOrganization ||
//                     _isLoadingReceiptNumbers)
//                     ? null
//                     : _getMultipleItemGrnList,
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
//             "Receipt No: ${_loadedReceiptNum ?? _receiptNumController.text.trim()}",
//             style: const TextStyle(
//               fontSize: 15,
//               fontWeight: FontWeight.w800,
//               color: Colors.black87,
//             ),
//           ),
//           // const SizedBox(height: 6),
//           // Text(
//           //   "Organization: ${firstItem.organizationCode}",
//           //   style: const TextStyle(
//           //     fontSize: 13,
//           //     fontWeight: FontWeight.w600,
//           //     color: Colors.black87,
//           //   ),
//           // ),
//
//
//           // const SizedBox(height: 6),
//           //
//           // Text(
//           //   "vendor: ${firstItem.vendorId}",
//           //   style: const TextStyle(
//           //     fontSize: 13,
//           //     fontWeight: FontWeight.w600,
//           //     color: Colors.black87,
//           //   ),
//           // ),
//           const SizedBox(height: 6),
//           Text(
//             "Return Status: ${_multipleItemGrnListResponse?.returnStatus ?? "-"}",
//             style: const TextStyle(
//               fontSize: 13,
//               fontWeight: FontWeight.w600,
//               color: Colors.black87,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Row(
//             children: [
//               Expanded(
//                 child: Text(
//                   "Total Items: ${_grnItems.length} | Selected: ${_selectedTransactionIds.length} | Qty: ${_formatNum(_totalQuantity)}",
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
//     final controller = _getReceivedQtyController(item);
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
//               "Received",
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
//                 _handleReceivedQtyChange(
//                   item: item,
//                   value: value,
//                 );
//               },
//               validator: (value) {
//                 final bool selected = _isItemSelected(item);
//
//                 if (!selected) {
//                   return null;
//                 }
//
//                 if (value == null || value.trim().isEmpty) {
//                   return "Required";
//                 }
//
//                 final inputQty = num.tryParse(value.trim());
//
//                 if (inputQty == null) {
//                   return "Invalid";
//                 }
//
//                 if (inputQty <= 0) {
//                   return "Invalid";
//                 }
//
//                 if (inputQty > item.quantity) {
//                   return "Max ${_formatNum(item.quantity)}";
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
//                   onTap: _isSubmitting
//                       ? null
//                       : () => _toggleItemSelection(item),
//                   behavior: HitTestBehavior.opaque,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         item.itemName.trim().isEmpty
//                             ? "Unknown Item"
//                             : item.itemName,
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                         style: const TextStyle(
//                           fontSize: 15,
//                           fontWeight: FontWeight.w800,
//                           color: Colors.black87,
//                         ),
//                       ),
//                       const SizedBox(height: 5),
//                       Text(
//                         "Item Code: ${item.itemCode.trim().isEmpty ? "-" : item.itemCode}",
//                         style: const TextStyle(
//                           fontSize: 12.5,
//                           fontWeight: FontWeight.w600,
//                           color: Colors.black54,
//                         ),
//                       ),
//                       const SizedBox(height: 3),
//                       Text(
//                         "PO Number: ${item.poNumber.trim().isEmpty ? "-" : item.poNumber}",
//                         style: const TextStyle(
//                           fontSize: 12.5,
//                           fontWeight: FontWeight.w700,
//                           color: Color(0xff1E5AA8),
//                         ),
//                       ),
//                       const SizedBox(height: 3),
//                       Text(
//                         "Transaction ID: ${item.transactionId}",
//                         style: const TextStyle(
//                           fontSize: 11.5,
//                           fontWeight: FontWeight.w600,
//                           color: Colors.black45,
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
//                 title: "Qty",
//                 value: _formatNum(item.quantity),
//               ),
//               const SizedBox(width: 8),
//               _buildEditableReceivedQtyBox(item),
//               const SizedBox(width: 8),
//               _buildQtyBox(
//                 title: "UOM",
//                 value: item.unitOfMeasure,
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           // _buildInfoRow("Line Location", item.poLineLocationId.toString()),
//           // _buildInfoRow("Distribution ID", item.poDistributionId.toString()),
//           // _buildInfoRow("Vendor ID", item.vendorId.toString()),
//           _buildInfoRow("Operating Unit", item.operatingUnitId.toString()),
//           _buildInfoRow(
//             "Organization",
//             "${item.organizationCode} (${item.organizationId})",
//           ),
//           _buildInfoRow("Transaction Type", item.transactionType),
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
//                   "Selected Items: ${_selectedTransactionIds.length}",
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
//               onPressed: _isSubmitting ? null : _submitSelectedItemsByLoop,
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
//       appBar: CommonAppBar(appBartitle: "PO9${widget.fromName}"),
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
//   final List<MultipleItemGrnListItem> items;
//
//   MultipleItemGrnListResponse({
//     required this.statusCode,
//     required this.returnStatus,
//     required this.items,
//   });
//
//   factory MultipleItemGrnListResponse.fromJson(Map<String, dynamic> json) {
//     return MultipleItemGrnListResponse(
//       statusCode: _asInt(json["status_code"]),
//       returnStatus: json["return_status"]?.toString() ?? "",
//       items: (json["items"] as List<dynamic>? ?? [])
//           .map(
//             (e) => MultipleItemGrnListItem.fromJson(
//           e as Map<String, dynamic>,
//         ),
//       )
//           .toList(),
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
//   final int transactionId;
//   final int poHeaderId;
//   final int poLineId;
//   final String itemName;
//   final String itemCode;
//   final String poNumber;
//   final num quantity;
//   final String unitOfMeasure;
//   final int poLineLocationId;
//   final int poDistributionId;
//   final int vendorId;
//   final int operatingUnitId;
//   final int organizationId;
//   final String organizationCode;
//   final String inspectionRequiredFlag;
//   final String transactionType;
//
//   MultipleItemGrnListItem({
//     required this.transactionId,
//     required this.poHeaderId,
//     required this.poLineId,
//     required this.itemName,
//     required this.itemCode,
//     required this.poNumber,
//     required this.quantity,
//     required this.unitOfMeasure,
//     required this.poLineLocationId,
//     required this.poDistributionId,
//     required this.vendorId,
//     required this.operatingUnitId,
//     required this.organizationId,
//     required this.organizationCode,
//     required this.inspectionRequiredFlag,
//     required this.transactionType,
//   });
//
//   factory MultipleItemGrnListItem.fromJson(Map<String, dynamic> json) {
//     return MultipleItemGrnListItem(
//       transactionId: _asInt(_valueByKeys(json, [
//         "transaction_id",
//         "transactionId",
//       ])),
//       poHeaderId: _asInt(_valueByKeys(json, [
//         "po_header_id",
//         "poHeaderId",
//       ])),
//       poLineId: _asInt(_valueByKeys(json, [
//         "po_line_id",
//         "poLineId",
//       ])),
//       itemName: _asString(_valueByKeys(json, [
//         "item_name",
//         "itemName",
//         "item_description",
//       ])),
//       itemCode: _asString(_valueByKeys(json, [
//         "item_code",
//         "itemCode",
//         "item_number",
//       ])),
//       poNumber: _asString(_valueByKeys(json, [
//         "po_number",
//         "po_num",
//         "po_no",
//         "poNumber",
//       ])),
//       quantity: _asNum(_valueByKeys(json, [
//         "quantity",
//         "qty",
//       ])),
//       unitOfMeasure: _asString(_valueByKeys(json, [
//         "unit_of_measure",
//         "uom",
//         "unitOfMeasure",
//       ])),
//       poLineLocationId: _asInt(_valueByKeys(json, [
//         "po_line_location_id",
//         "poLineLocationId",
//       ])),
//       poDistributionId: _asInt(_valueByKeys(json, [
//         "po_distribution_id",
//         "poDistributionId",
//       ])),
//       vendorId: _asInt(_valueByKeys(json, [
//         "vendor_id",
//         "vendorId",
//       ])),
//       operatingUnitId: _asInt(_valueByKeys(json, [
//         "operating_unit_id",
//         "operatingUnitId",
//       ])),
//       organizationId: _asInt(_valueByKeys(json, [
//         "organization_id",
//         "organizationId",
//       ])),
//       organizationCode: _asString(_valueByKeys(json, [
//         "organization_code",
//         "organizationCode",
//       ])),
//       inspectionRequiredFlag: _asString(_valueByKeys(json, [
//         "inspection_required_flag",
//         "inspectionRequiredFlag",
//       ])),
//       transactionType: _asString(_valueByKeys(json, [
//         "transaction_type",
//         "transactionType",
//       ])),
//     );
//   }
//
//   /// API response-er key uppercase/lowercase/mixed-case holeo value ber kore.
//   /// Example: item_name / ITEM_NAME / Item_Name sob support korbe.
//   static dynamic _valueByKeys(
//       Map<String, dynamic> json,
//       List<String> possibleKeys,
//       ) {
//     for (final key in possibleKeys) {
//       if (json.containsKey(key) && json[key] != null) {
//         return json[key];
//       }
//     }
//
//     final Map<String, dynamic> lowerCaseMap = {
//       for (final entry in json.entries) entry.key.toLowerCase(): entry.value,
//     };
//
//     for (final key in possibleKeys) {
//       final value = lowerCaseMap[key.toLowerCase()];
//       if (value != null) {
//         return value;
//       }
//     }
//
//     return null;
//   }
//
//   static String _asString(dynamic value) {
//     if (value == null) return "";
//     return value.toString().trim();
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
// class MultipleItemGrnPutResult {
//   final int transactionId;
//   final num qty;
//   final bool isSuccess;
//   final int httpStatusCode;
//   final String message;
//   final String requestId;
//   final String requestStatus;
//
//   MultipleItemGrnPutResult({
//     required this.transactionId,
//     required this.qty,
//     required this.isSuccess,
//     required this.httpStatusCode,
//     required this.message,
//     required this.requestId,
//     required this.requestStatus,
//   });
// }
//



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

class PoC9Screen extends StatelessWidget {
  const PoC9Screen({super.key, required this.fromName});

  static const String routeName = "PO-C-9-SCREEN";
  static const String routePath = "/PO-C-9-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return POC9ScreenBody(fromName: fromName);
  }
}

class POC9ScreenBody extends StatefulWidget {
  const POC9ScreenBody({super.key, required this.fromName});

  final String fromName;

  @override
  State<POC9ScreenBody> createState() => _POC9ScreenBodyState();
}

class _POC9ScreenBodyState extends State<POC9ScreenBody> {
  late final AppConfig _config;
  late final String _baseUrl;

  final GlobalKey<FormState> _loadFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _listFormKey = GlobalKey<FormState>();

  final TextEditingController _receiptNumController = TextEditingController();

  final Map<int, TextEditingController> _receivedQtyControllers = {};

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

  Set<int> _selectedTransactionIds = {};

  @override
  void initState() {
    super.initState();

    _config = getService<AppConfig>();
    _baseUrl = _normalizeRproBaseUrl(_config.baseUrl);

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    _fetchUserOrgList();

    debugPrint("========================================");
    debugPrint("✅ PO-C-9 RAW BASE URL   => ${_config.baseUrl}");
    debugPrint("✅ PO-C-9 FINAL BASE URL => $_baseUrl");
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

    // Example:
    // https://e502.sihirbox.com:8072
    // -> https://e502.sihirbox.com:8072/ords/rpro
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
    });

    try {
      final uri = Uri.parse("$_baseUrl/batch/userorgs");

      debugPrint("==========================================");
      debugPrint("✅ USER ORGANIZATION POST API");
      debugPrint("✅ URL     => $uri");
      debugPrint("✅ USER ID => ${loggedUser.userId}");
      debugPrint("==========================================");

      final response = await http.post(
        uri,
        headers: const {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({
          "userid": loggedUser.userId,
        }),
      ).timeout(
        const Duration(seconds: 30),
      );

      final body = utf8.decode(response.bodyBytes).trim();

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

      final map = Map<String, dynamic>.from(decodedResponse);
      final rawList = map["user_orgs"];

      if (rawList is! List) {
        throw Exception("user_orgs not found in response");
      }

      final organizations = rawList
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

        // User-er only one organization thakle auto select korbe.
        if (_organizationList.length == 1) {
          autoSelectedOrganization = _organizationList.first;
          _selectedOrganization = autoSelectedOrganization;
        }
      });

      // Single organization hole receipt list-o automatically load hobe.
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
    final normalized = _normalizeJsonKey(key);
    return normalized == 'receiptnum' ||
        normalized == 'receiptnumber' ||
        normalized == 'receiptno' ||
        normalized == 'receipt';
  }

  /// Multiple_Item_GRN_List2 response-er wrapper/key change holeo
  /// common receipt-number key gulo theke value ber korbe.
  List<String> _extractReceiptNumbers(dynamic decoded) {
    final result = <String>[];
    final seen = <String>{};

    void addValue(dynamic value) {
      if (value == null || value is Map || value is List) return;

      final receipt = value.toString().trim();
      if (receipt.isEmpty || receipt.toLowerCase() == 'null') return;

      if (seen.add(receipt)) {
        result.add(receipt);
      }
    }

    void scan(dynamic value, {bool scalarListIsReceiptList = false}) {
      if (value is Map) {
        for (final entry in value.entries) {
          final key = entry.key.toString();
          final normalizedKey = _normalizeJsonKey(key);
          final entryValue = entry.value;

          if (_isReceiptNumberKey(key)) {
            if (entryValue is List) {
              for (final v in entryValue) {
                addValue(v);
              }
            } else {
              addValue(entryValue);
            }
          }

          final bool receiptWrapper =
              normalizedKey.contains('receipt') && entryValue is List;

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
          for (final item in value) {
            addValue(item);
          }
          return;
        }

        for (final item in value) {
          scan(item);
        }
      }
    }

    // Root direct scalar-list response-o support korbe.
    if (decoded is List &&
        decoded.every((e) => e == null || (e is! Map && e is! List))) {
      for (final item in decoded) {
        addValue(item);
      }
    } else {
      scan(decoded);
    }

    return result;
  }

  // Future<void> _fetchReceiptNumberList(DepotModel organization) async {
  //   if (!mounted) return;
  //
  //   setState(() {
  //     _isLoadingReceiptNumbers = true;
  //     _receiptNumberError = null;
  //     _receiptNumberList = [];
  //     _selectedReceiptNumber = null;
  //     _receiptNumController.clear();
  //     _clearLoadedGrnData();
  //   });
  //
  //   try {
  //     // Receipt dropdown API now uses the page's dynamic ORDS base URL.
  //     final uri = Uri.parse(
  //       "$_baseUrl/po/Multiple_Item_GRN_List2",
  //     ).replace(
  //       queryParameters: {
  //         "p_organization_id": organization.organizationId.toString(),
  //       },
  //     );
  //
  //     debugPrint("==========================================");
  //     debugPrint("✅ RECEIPT NUMBER LIST GET API");
  //     debugPrint("✅ URL      => $uri");
  //     debugPrint("✅ ORG ID   => ${organization.organizationId}");
  //     debugPrint("✅ ORG CODE => ${organization.organizationCode}");
  //     debugPrint("==========================================");
  //
  //     final response = await http.get(
  //       uri,
  //       headers: const {
  //         "Accept": "application/json",
  //       },
  //     ).timeout(
  //       const Duration(seconds: 30),
  //     );
  //
  //     final body = utf8.decode(response.bodyBytes).trim();
  //
  //     debugPrint("RECEIPT LIST Status Code   => ${response.statusCode}");
  //     debugPrint("RECEIPT LIST Response Body => $body");
  //
  //     if (response.statusCode < 200 || response.statusCode >= 300) {
  //       throw Exception(
  //         "Receipt Number API failed: HTTP ${response.statusCode}",
  //       );
  //     }
  //
  //     dynamic decodedResponse;
  //     try {
  //       decodedResponse = jsonDecode(body);
  //     } catch (_) {
  //       throw Exception("Invalid Receipt Number API JSON response");
  //     }
  //
  //     final receiptNumbers = _extractReceiptNumbers(decodedResponse);
  //
  //     if (!mounted) return;
  //
  //     setState(() {
  //       _receiptNumberList = receiptNumbers;
  //
  //       if (_receiptNumberList.length == 1) {
  //         _selectedReceiptNumber = _receiptNumberList.first;
  //         _receiptNumController.text = _selectedReceiptNumber!;
  //       }
  //
  //       if (_receiptNumberList.isEmpty) {
  //         _receiptNumberError =
  //         "No Receipt Number found for ${organization.organizationCode}";
  //       }
  //     });
  //   } catch (e, stackTrace) {
  //     debugPrint("❌ Receipt Number List Error => $e");
  //     debugPrint("$stackTrace");
  //
  //     if (!mounted) return;
  //
  //     setState(() {
  //       _receiptNumberList = [];
  //       _selectedReceiptNumber = null;
  //       _receiptNumController.clear();
  //       _receiptNumberError = e.toString().replaceFirst("Exception: ", "");
  //     });
  //   } finally {
  //     if (!mounted) return;
  //
  //     setState(() {
  //       _isLoadingReceiptNumbers = false;
  //     });
  //   }
  // }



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
      final uri = Uri.parse(
        "$_baseUrl/po/Multiple_Item_GRN_List2",
      ).replace(
        queryParameters: {
          "TYPE": "ACCEPT",
          "p_organization_id": organization.organizationId.toString(),
        },
      );

      debugPrint("==========================================");
      debugPrint("✅ RECEIPT NUMBER LIST GET API");
      debugPrint("✅ URL      => $uri");
      debugPrint("✅ TYPE     => ACCEPT");
      debugPrint("✅ ORG ID   => ${organization.organizationId}");
      debugPrint("✅ ORG CODE => ${organization.organizationCode}");
      debugPrint("==========================================");

      final response = await http.get(
        uri,
        headers: const {
          "Accept": "application/json",
        },
      ).timeout(
        const Duration(seconds: 30),
      );

      final body = utf8.decode(response.bodyBytes).trim();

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

      final receiptNumbers = _extractReceiptNumbers(decodedResponse);

      if (!mounted) return;

      setState(() {
        _receiptNumberList = receiptNumbers;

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
    _clearReceivedQtyControllers();
    _errorMessage = null;
    _loadedReceiptNum = null;
    _multipleItemGrnListResponse = null;
    _grnItems = [];
    _selectedTransactionIds.clear();
  }

  @override
  void dispose() {
    _receiptNumController.dispose();
    _clearReceivedQtyControllers();
    super.dispose();
  }

  void _clearReceivedQtyControllers() {
    for (final controller in _receivedQtyControllers.values) {
      controller.dispose();
    }
    _receivedQtyControllers.clear();
  }

  void _createReceivedQtyControllers(List<MultipleItemGrnListItem> items) {
    _clearReceivedQtyControllers();

    for (final item in items) {
      _receivedQtyControllers[item.transactionId] = TextEditingController(
        text: _formatNum(item.quantity),
      );
    }
  }

  TextEditingController _getReceivedQtyController(
      MultipleItemGrnListItem item,
      ) {
    return _receivedQtyControllers.putIfAbsent(
      item.transactionId,
          () => TextEditingController(
        text: _formatNum(item.quantity),
      ),
    );
  }

  bool _isItemSelected(MultipleItemGrnListItem item) {
    return _selectedTransactionIds.contains(item.transactionId);
  }

  bool get _isAllSelected {
    return _grnItems.isNotEmpty &&
        _selectedTransactionIds.length == _grnItems.length;
  }

  void _toggleItemSelection(MultipleItemGrnListItem item) {
    if (_isSubmitting) return;

    setState(() {
      if (_selectedTransactionIds.contains(item.transactionId)) {
        _selectedTransactionIds.remove(item.transactionId);
      } else {
        _selectedTransactionIds.add(item.transactionId);
      }
    });
  }

  void _toggleSelectAllItems() {
    if (_isSubmitting) return;

    setState(() {
      if (_isAllSelected) {
        _selectedTransactionIds.clear();
      } else {
        _selectedTransactionIds =
            _grnItems.map((item) => item.transactionId).toSet();
      }
    });
  }

  Future<void> _getMultipleItemGrnList() async {
    if (_isLoadingOrganization) {
      _showSnackBar("Organization list is still loading");
      return;
    }

    if (!_loadFormKey.currentState!.validate()) return;

    if (_selectedOrganization == null) {
      _showSnackBar("Please Select Organization");
      return;
    }

    FocusScope.of(context).unfocus();

    final String receiptNum =
    (_selectedReceiptNumber ?? _receiptNumController.text).trim();

    if (receiptNum.isEmpty) {
      _showSnackBar("Please Select Receipt Number");
      return;
    }

    final selectedOrganization = _selectedOrganization!;

    debugPrint("==========================================");
    debugPrint("✅ LOAD GRN WITH SELECTED ORGANIZATION");
    debugPrint("ORG ID   => ${selectedOrganization.organizationId}");
    debugPrint("ORG CODE => ${selectedOrganization.organizationCode}");
    debugPrint("ORG NAME => ${selectedOrganization.organizationName}");
    debugPrint("RECEIPT  => $receiptNum");
    debugPrint("==========================================");

    _clearReceivedQtyControllers();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _loadedReceiptNum = receiptNum;
      _multipleItemGrnListResponse = null;
      _grnItems = [];
      _selectedTransactionIds.clear();
    });

    try {
      final uri = Uri.parse(
        "$_baseUrl/po/Multiple_Item_GRN_List",
      ).replace(
        queryParameters: {
          "p_receipt_num": receiptNum,
        },
      );

      debugPrint("==========================================");
      debugPrint("✅ Multiple Item GRN List GET API");
      debugPrint("✅ URL     => $uri");
      debugPrint("✅ Receipt => $receiptNum");
      debugPrint("==========================================");

      final response = await http.get(
        uri,
        headers: const {
          "Accept": "application/json",
        },
      ).timeout(
        const Duration(seconds: 30),
      );

      debugPrint("==========================================");
      debugPrint("GET Status Code   => ${response.statusCode}");
      debugPrint("GET Response Body => ${response.body}");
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
      } catch (e) {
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
              "Return Status: ${result.returnStatus}\n\n"
              "Response:\n${response.body}";
        });
        return;
      }

      if (result.items.isEmpty) {
        setState(() {
          _multipleItemGrnListResponse = result;
          _grnItems = [];
          _selectedTransactionIds.clear();
          _errorMessage = "No item found.";
        });
        return;
      }

      _createReceivedQtyControllers(result.items);

      setState(() {
        _multipleItemGrnListResponse = result;
        _grnItems = result.items;
        _selectedTransactionIds.clear();
        _errorMessage = null;
      });
    } catch (e, stackTrace) {
      debugPrint("❌ Multiple Item GRN List GET Error => $e");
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

  Future<void> _submitSelectedItemsByLoop() async {
    FocusScope.of(context).unfocus();

    if (_selectedTransactionIds.isEmpty) {
      _showSnackBar("Minimum 1 ta item select korte hobe");
      return;
    }

    if (!_listFormKey.currentState!.validate()) return;

    final List<MultipleItemGrnListItem> selectedItems = _grnItems
        .where((item) => _selectedTransactionIds.contains(item.transactionId))
        .toList();

    for (final item in selectedItems) {
      final controller = _getReceivedQtyController(item);
      final receiveQty = num.tryParse(controller.text.trim()) ?? 0;

      if (receiveQty <= 0) {
        _showSnackBar(
          "Transaction ${item.transactionId} er receive qty 0 er cheye boro dite hobe",
        );
        return;
      }

      if (receiveQty > item.quantity) {
        _showSnackBar(
          "Transaction ${item.transactionId} er receive qty Quantity (${_formatNum(item.quantity)}) er cheye boro hote parbe na",
        );
        return;
      }
    }

    setState(() {
      _isSubmitting = true;
    });

    final List<MultipleItemGrnPutResult> submitResults = [];

    try {
      for (final item in selectedItems) {
        final controller = _getReceivedQtyController(item);
        final receiveQty = num.tryParse(controller.text.trim()) ?? 0;

        final uri = Uri.parse(
          "$_baseUrl/po/Multiple_Item_GRN",
        ).replace(
          queryParameters: {
            "p_receive_txn_id": item.transactionId.toString(),
            "p_user_name": loggedUser.userId.toString(),
            "p_qty": _formatNum(receiveQty),
          },
        );

        debugPrint("==========================================");
        debugPrint("✅ Multiple Item GRN PUT API");
        debugPrint("✅ URL => $uri");
        debugPrint("==========================================");

        try {
          /// Important:
          /// Body pathano hocche na, tai Content-Type: application/json deya jabe na.
          /// Na hole ORDS empty body parse korte giye EOF error dite pare.
          final response = await http.put(
            uri,
            headers: const {
              "Accept": "application/json",
            },
          ).timeout(
            const Duration(seconds: 30),
          );

          debugPrint("PUT Status Code: ${response.statusCode}");
          debugPrint("PUT Response Body: ${response.body}");

          dynamic decodedResponse;

          try {
            decodedResponse = jsonDecode(response.body);
          } catch (_) {
            decodedResponse = response.body;
          }

          final bool isSuccess = _isPutApiSuccess(
            httpStatusCode: response.statusCode,
            decodedResponse: decodedResponse,
          );

          submitResults.add(
            MultipleItemGrnPutResult(
              transactionId: item.transactionId,
              qty: receiveQty,
              isSuccess: isSuccess,
              httpStatusCode: response.statusCode,
              message: _getResponseMessage(decodedResponse),
              requestId: _getRequestId(decodedResponse),
              requestStatus: _getRequestStatus(decodedResponse),
            ),
          );
        } catch (e) {
          submitResults.add(
            MultipleItemGrnPutResult(
              transactionId: item.transactionId,
              qty: receiveQty,
              isSuccess: false,
              httpStatusCode: 0,
              message: "Something went wrong: $e",
              requestId: "",
              requestStatus: "",
            ),
          );
        }
      }

      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
      });

      final bool allSuccess = submitResults.every((result) => result.isSuccess);

      await _showSubmitResultDialog(submitResults);

      if (!mounted) return;

      if (allSuccess) {
        setState(() {
          _selectedTransactionIds.clear();
        });

        await _getMultipleItemGrnList();
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
      });

      await _showSingleErrorDialog("Something went wrong: $e");
    }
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
                              "Txn ID: ${result.transactionId}\n"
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
      total += item.quantity;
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

  void _handleReceivedQtyChange({
    required MultipleItemGrnListItem item,
    required String value,
  }) {
    final controller = _getReceivedQtyController(item);

    if (value.trim().isEmpty) return;

    final inputQty = num.tryParse(value.trim());

    if (inputQty == null) return;

    if (inputQty > item.quantity) {
      controller.text = _formatNum(item.quantity);
      controller.selection = TextSelection.fromPosition(
        TextPosition(offset: controller.text.length),
      );

      _showSnackBar(
        "Receive qty Quantity (${_formatNum(item.quantity)}) er cheye boro hote parbe na",
      );
    }
  }

  List<Map<String, dynamic>> getEditedReceivedQtyList() {
    return _grnItems.map((item) {
      final controller = _receivedQtyControllers[item.transactionId];
      final receivedQty = num.tryParse(controller?.text.trim() ?? "0") ?? 0;

      return {
        "transaction_id": item.transactionId,
        "po_header_id": item.poHeaderId,
        "po_line_id": item.poLineId,
        "po_line_location_id": item.poLineLocationId,
        "po_distribution_id": item.poDistributionId,
        "vendor_id": item.vendorId,
        "operating_unit_id": item.operatingUnitId,
        "organization_id": item.organizationId,
        "organization_code": item.organizationCode,
        "quantity": item.quantity,
        "unit_of_measure": item.unitOfMeasure,
        "receive_qty": receivedQty,
        "inspection_required_flag": item.inspectionRequiredFlag,
        "transaction_type": item.transactionType,
      };
    }).toList();
  }

  List<Map<String, dynamic>> getSelectedEditedReceivedQtyList() {
    return _grnItems
        .where((item) => _selectedTransactionIds.contains(item.transactionId))
        .map((item) {
      final controller = _receivedQtyControllers[item.transactionId];
      final receivedQty = num.tryParse(controller?.text.trim() ?? "0") ?? 0;

      return {
        "transaction_id": item.transactionId,
        "po_header_id": item.poHeaderId,
        "po_line_id": item.poLineId,
        "po_line_location_id": item.poLineLocationId,
        "po_distribution_id": item.poDistributionId,
        "vendor_id": item.vendorId,
        "operating_unit_id": item.operatingUnitId,
        "organization_id": item.organizationId,
        "organization_code": item.organizationCode,
        "quantity": item.quantity,
        "unit_of_measure": item.unitOfMeasure,
        "receive_qty": receivedQty,
        "inspection_required_flag": item.inspectionRequiredFlag,
        "transaction_type": item.transactionType,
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
            "Receipt No: ${_loadedReceiptNum ?? _receiptNumController.text.trim()}",
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
            ),
          ),
          // const SizedBox(height: 6),
          // Text(
          //   "Organization: ${firstItem.organizationCode}",
          //   style: const TextStyle(
          //     fontSize: 13,
          //     fontWeight: FontWeight.w600,
          //     color: Colors.black87,
          //   ),
          // ),


          // const SizedBox(height: 6),
          //
          // Text(
          //   "vendor: ${firstItem.vendorId}",
          //   style: const TextStyle(
          //     fontSize: 13,
          //     fontWeight: FontWeight.w600,
          //     color: Colors.black87,
          //   ),
          // ),
          const SizedBox(height: 6),
          Text(
            "Return Status: ${_multipleItemGrnListResponse?.returnStatus ?? "-"}",
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  "Total Items: ${_grnItems.length} | Selected: ${_selectedTransactionIds.length} | Qty: ${_formatNum(_totalQuantity)}",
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
    final controller = _getReceivedQtyController(item);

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
              "Received",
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
                _handleReceivedQtyChange(
                  item: item,
                  value: value,
                );
              },
              validator: (value) {
                final bool selected = _isItemSelected(item);

                if (!selected) {
                  return null;
                }

                if (value == null || value.trim().isEmpty) {
                  return "Required";
                }

                final inputQty = num.tryParse(value.trim());

                if (inputQty == null) {
                  return "Invalid";
                }

                if (inputQty <= 0) {
                  return "Invalid";
                }

                if (inputQty > item.quantity) {
                  return "Max ${_formatNum(item.quantity)}";
                }

                return null;
              },
            ),
          ],
        ),
      ),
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
                  onTap: _isSubmitting
                      ? null
                      : () => _toggleItemSelection(item),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.itemName.trim().isEmpty
                            ? "Unknown Item"
                            : item.itemName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "Item Code: ${item.itemCode.trim().isEmpty ? "-" : item.itemCode}",
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        "PO Number: ${item.poNumber.trim().isEmpty ? "-" : item.poNumber}",
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xff1E5AA8),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        "Transaction ID: ${item.transactionId}",
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.black45,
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
                title: "Qty",
                value: _formatNum(item.quantity),
              ),
              const SizedBox(width: 8),
              _buildEditableReceivedQtyBox(item),
              const SizedBox(width: 8),
              _buildQtyBox(
                title: "UOM",
                value: item.unitOfMeasure,
              ),
            ],
          ),
          const SizedBox(height: 12),
          // _buildInfoRow("Line Location", item.poLineLocationId.toString()),
          // _buildInfoRow("Distribution ID", item.poDistributionId.toString()),
          _buildInfoRow(
            "Vendor Name",
            item.vendorName.isEmpty ? "-" : item.vendorName,
          ),
          _buildInfoRow(
            "Vendor ID",
            item.vendorId == 0 ? "-" : item.vendorId.toString(),
          ),
          _buildInfoRow("Operating Unit", item.operatingUnitId.toString()),
          _buildInfoRow(
            "Organization",
            "${item.organizationCode} (${item.organizationId})",
          ),
          _buildInfoRow("Transaction Type", item.transactionType),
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
                  "Selected Items: ${_selectedTransactionIds.length}",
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
              onPressed: _isSubmitting ? null : _submitSelectedItemsByLoop,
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
      appBar: CommonAppBar(appBartitle: "PO9${widget.fromName}"),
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
  final List<MultipleItemGrnListItem> items;

  MultipleItemGrnListResponse({
    required this.statusCode,
    required this.returnStatus,
    required this.items,
  });

  factory MultipleItemGrnListResponse.fromJson(Map<String, dynamic> json) {
    return MultipleItemGrnListResponse(
      statusCode: _asInt(json["status_code"]),
      returnStatus: json["return_status"]?.toString() ?? "",
      items: (json["items"] as List<dynamic>? ?? [])
          .map(
            (e) => MultipleItemGrnListItem.fromJson(
          e as Map<String, dynamic>,
        ),
      )
          .toList(),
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
  final int transactionId;
  final int poHeaderId;
  final int poLineId;
  final String itemName;
  final String itemCode;
  final String poNumber;
  final num quantity;
  final String unitOfMeasure;
  final int poLineLocationId;
  final int poDistributionId;
  final int vendorId;
  final String vendorName;
  final int operatingUnitId;
  final int organizationId;
  final String organizationCode;
  final String inspectionRequiredFlag;
  final String transactionType;

  MultipleItemGrnListItem({
    required this.transactionId,
    required this.poHeaderId,
    required this.poLineId,
    required this.itemName,
    required this.itemCode,
    required this.poNumber,
    required this.quantity,
    required this.unitOfMeasure,
    required this.poLineLocationId,
    required this.poDistributionId,
    required this.vendorId,
    this.vendorName = "",
    required this.operatingUnitId,
    required this.organizationId,
    required this.organizationCode,
    required this.inspectionRequiredFlag,
    required this.transactionType,
  });

  factory MultipleItemGrnListItem.fromJson(Map<String, dynamic> json) {
    return MultipleItemGrnListItem(
      transactionId: _asInt(_valueByKeys(json, [
        "transaction_id",
        "transactionId",
      ])),
      poHeaderId: _asInt(_valueByKeys(json, [
        "po_header_id",
        "poHeaderId",
      ])),
      poLineId: _asInt(_valueByKeys(json, [
        "po_line_id",
        "poLineId",
      ])),
      itemName: _asString(_valueByKeys(json, [
        "item_name",
        "itemName",
        "item_description",
      ])),
      itemCode: _asString(_valueByKeys(json, [
        "item_code",
        "itemCode",
        "item_number",
      ])),
      poNumber: _asString(_valueByKeys(json, [
        "po_number",
        "po_num",
        "po_no",
        "poNumber",
      ])),
      quantity: _asNum(_valueByKeys(json, [
        "quantity",
        "qty",
      ])),
      unitOfMeasure: _asString(_valueByKeys(json, [
        "unit_of_measure",
        "uom",
        "unitOfMeasure",
      ])),
      poLineLocationId: _asInt(_valueByKeys(json, [
        "po_line_location_id",
        "poLineLocationId",
      ])),
      poDistributionId: _asInt(_valueByKeys(json, [
        "po_distribution_id",
        "poDistributionId",
      ])),
      vendorId: _asInt(_valueByKeys(json, [
        "vendor_id",
        "vendorId",
      ])),
      vendorName: _asString(_valueByKeys(json, [
        "vendor_name",
        "vendorName",
      ])),
      operatingUnitId: _asInt(_valueByKeys(json, [
        "operating_unit_id",
        "operatingUnitId",
      ])),
      organizationId: _asInt(_valueByKeys(json, [
        "organization_id",
        "organizationId",
      ])),
      organizationCode: _asString(_valueByKeys(json, [
        "organization_code",
        "organizationCode",
      ])),
      inspectionRequiredFlag: _asString(_valueByKeys(json, [
        "inspection_required_flag",
        "inspectionRequiredFlag",
      ])),
      transactionType: _asString(_valueByKeys(json, [
        "transaction_type",
        "transactionType",
      ])),
    );
  }

  /// API response-er key uppercase/lowercase/mixed-case holeo value ber kore.
  /// Example: item_name / ITEM_NAME / Item_Name sob support korbe.
  static dynamic _valueByKeys(
      Map<String, dynamic> json,
      List<String> possibleKeys,
      ) {
    for (final key in possibleKeys) {
      if (json.containsKey(key) && json[key] != null) {
        return json[key];
      }
    }

    final Map<String, dynamic> lowerCaseMap = {
      for (final entry in json.entries) entry.key.toLowerCase(): entry.value,
    };

    for (final key in possibleKeys) {
      final value = lowerCaseMap[key.toLowerCase()];
      if (value != null) {
        return value;
      }
    }

    return null;
  }

  static String _asString(dynamic value) {
    if (value == null) return "";
    return value.toString().trim();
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

class MultipleItemGrnPutResult {
  final int transactionId;
  final num qty;
  final bool isSuccess;
  final int httpStatusCode;
  final String message;
  final String requestId;
  final String requestStatus;

  MultipleItemGrnPutResult({
    required this.transactionId,
    required this.qty,
    required this.isSuccess,
    required this.httpStatusCode,
    required this.message,
    required this.requestId,
    required this.requestStatus,
  });
}
