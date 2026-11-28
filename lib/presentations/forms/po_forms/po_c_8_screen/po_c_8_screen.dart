//
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
//
// import 'package:pran_rfl_erp/app_data/models/depot_model.dart';
// import 'package:pran_rfl_erp/app_data/models/grn_jo_list_response.dart';
// import 'package:pran_rfl_erp/app_data/models/grn_po_list_response.dart';
// import 'package:pran_rfl_erp/app_data/models/grn_purchase_req_list_response.dart';
// import 'package:pran_rfl_erp/app_data/models/operation_unit_list_response.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/config/app_config.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
// import 'package:pran_rfl_erp/global_blocs/bloc/operation_unit_bloc.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_10_screen/bloc/grn_qr_list_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_10_screen/bloc/grn_qr_save_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/po_forms/po_c_2_screen/bloc/grn_job_order_list_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/po_forms/po_c_2_screen/bloc/grn_po_list_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/po_forms/po_c_2_screen/bloc/grn_purchase_req_list_bloc.dart';
//
// class PoC8Screen extends StatelessWidget {
//   const PoC8Screen({super.key, required this.fromName});
//
//   static const String routeName = "PO-C-8-SCREEN";
//   static const String routePath = "/PO-C-8-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (context) => OperationUnitBloc(getService())),
//         BlocProvider(create: (context) => GrnPurchaseReqListBloc(getService())),
//         BlocProvider(create: (context) => GrnJobOrderListBloc(getService())),
//         BlocProvider(create: (context) => GrnPOListBloc(getService())),
//         BlocProvider(create: (context) => GrnQrListBloc(getService())),
//         BlocProvider(create: (context) => GrnQrSaveBloc(getService())),
//         BlocProvider(
//           create: (context) => VariableStateHandlerCubit<OperationUnit>(),
//         ),
//         BlocProvider(
//           create: (context) =>
//               VariableStateHandlerCubit<GrnPurchaseReqNumber>(),
//         ),
//         BlocProvider(create: (context) => VariableStateHandlerCubit<GrnJO>()),
//         BlocProvider(create: (context) => VariableStateHandlerCubit<GrnPO>()),
//       ],
//       child: POC8ScreenBody(fromName: fromName),
//     );
//   }
// }
//
// class POC8ScreenBody extends StatefulWidget {
//   const POC8ScreenBody({super.key, required this.fromName});
//
//   final String fromName;
//
//   @override
//   State<POC8ScreenBody> createState() => _POC8ScreenBodyState();
// }
//
// class _POC8ScreenBodyState extends State<POC8ScreenBody> {
//   late final AppConfig _config;
//   late final String _baseUrl;
//
//   final GlobalKey<FormState> _loadFormKey = GlobalKey<FormState>();
//   final GlobalKey<FormState> _submitFormKey = GlobalKey<FormState>();
//
//   final TextEditingController _poHeaderIdController = TextEditingController();
//   final TextEditingController _organizationIdController =
//   TextEditingController();
//
//   List<DepotModel> _organizationList = [];
//   DepotModel? _selectedOrganization;
//   bool _isLoadingOrganization = false;
//   String? _organizationError;
//
//   List<MultipleItemGrnPoHeader> _poHeaderList = [];
//   MultipleItemGrnPoHeader? _selectedPoHeader;
//   bool _isLoadingPoHeaders = false;
//   String? _poHeaderError;
//
//   // Ignore an older PO request if the user switches organization quickly.
//   int _poRequestSerial = 0;
//
//   final TextEditingController _getSerialNoController = TextEditingController();
//   final TextEditingController _deliveryChallanNoController =
//   TextEditingController();
//   final TextEditingController _vatChallanNoController =
//   TextEditingController();
//   final TextEditingController _vehicleNumberController =
//   TextEditingController();
//
//   final Map<int, TextEditingController> _receivedQtyControllers = {};
//
//   late UserInfoModel loggedUser;
//
//   bool _isLoading = false;
//   bool _isSubmitting = false;
//
//   String? _errorMessage;
//
//   MultipleItemGrnResponse? _multipleItemGrnResponse;
//   List<MultipleItemGrnItem> _grnItems = [];
//
//   final TextEditingController _searchController = TextEditingController();
//   String _searchQuery = "";
//
//   List<MultipleItemGrnItem> get _filteredGrnItems {
//     final query = _searchQuery.trim().toLowerCase();
//
//     if (query.isEmpty) {
//       return _grnItems;
//     }
//
//     return _grnItems.where((item) {
//       return item.itemCode.toLowerCase().contains(query) ||
//           item.itemDescription.toLowerCase().contains(query);
//     }).toList();
//   }
//
//   Set<int> _selectedPoLineIds = {};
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
//     debugPrint("==========================================");
//     debugPrint("✅ PO-C-8 RAW BASE URL     => ${_config.baseUrl}");
//     debugPrint("✅ PO-C-8 FINAL BASE URL   => $_baseUrl");
//     debugPrint("==========================================");
//
//     /// Test value chaile uncomment kore test korte paro
//     /// _poHeaderIdController.text = "1";
//     /// _organizationIdController.text = "164";
//     /// _getSerialNoController.text = "SER-001";
//     /// _deliveryChallanNoController.text = "CH-001";
//
//     _fetchUserOrgList();
//   }
//
//   String _normalizeRproBaseUrl(String rawBaseUrl) {
//     var baseUrl = rawBaseUrl.trim();
//
//     // Remove trailing slash(es)
//     baseUrl = baseUrl.replaceAll(RegExp(r'/+$'), '');
//
//     // AppConfig e already /ords/rpro thakle abar add korbe na.
//     if (baseUrl.toLowerCase().endsWith('/ords/rpro')) {
//       return baseUrl;
//     }
//
//     // AppConfig e shudhu host thakle /ords/rpro add korbe.
//     return '$baseUrl/ords/rpro';
//   }
//
//
//   Future<void> _fetchUserOrgList() async {
//     if (!mounted) return;
//
//     setState(() {
//       _isLoadingOrganization = true;
//       _organizationError = null;
//     });
//
//     try {
//       final uri = Uri.parse('$_baseUrl/batch/userorgs');
//
//       debugPrint('==========================================');
//       debugPrint('✅ USER ORGANIZATION API');
//       debugPrint('✅ URL => $uri');
//       debugPrint('✅ USER ID => ${loggedUser.userId}');
//       debugPrint('==========================================');
//
//       final response = await http
//           .post(
//         uri,
//         headers: const {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: jsonEncode({
//           'userid': loggedUser.userId,
//         }),
//       )
//           .timeout(const Duration(seconds: 30));
//
//       final body = utf8.decode(response.bodyBytes).trim();
//
//       debugPrint('ORG API STATUS => ${response.statusCode}');
//       debugPrint('ORG API RESPONSE => $body');
//
//       if (response.statusCode < 200 || response.statusCode >= 300) {
//         throw Exception(
//           'UserOrg API failed: HTTP ${response.statusCode}',
//         );
//       }
//
//       final decoded = jsonDecode(body);
//
//       if (decoded is! Map<String, dynamic>) {
//         throw Exception('Invalid organization response format');
//       }
//
//       final rawList = decoded['user_orgs'];
//
//       if (rawList is! List) {
//         throw Exception('user_orgs not found in response');
//       }
//
//       final orgs = rawList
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
//       setState(() {
//         _organizationList = orgs;
//         _organizationError = null;
//       });
//     } catch (e, stackTrace) {
//       debugPrint('❌ ORGANIZATION LOAD ERROR => $e');
//       debugPrint('$stackTrace');
//
//       if (!mounted) return;
//
//       setState(() {
//         _organizationList = [];
//         _selectedOrganization = null;
//         _organizationIdController.clear();
//         _organizationError = e.toString();
//
//         _poHeaderList = [];
//         _selectedPoHeader = null;
//         _poHeaderIdController.clear();
//         _poHeaderError = null;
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
//   Future<void> _fetchPoHeaderList(int organizationId) async {
//     if (!mounted) return;
//
//     // The selected organization is the only source of truth. Never silently
//     // substitute a sample cURL's organization ID (e.g. 183) for the user's
//     // selected organization (e.g. 281).
//     if (_selectedOrganization?.organizationId != organizationId) {
//       debugPrint(
//         'PO LIST: skipped request because selected organization changed. '
//             'Requested=$organizationId, selected=${_selectedOrganization?.organizationId}',
//       );
//       return;
//     }
//
//     final requestSerial = ++_poRequestSerial;
//
//     setState(() {
//       _isLoadingPoHeaders = true;
//       _poHeaderError = null;
//       _poHeaderList = [];
//       _selectedPoHeader = null;
//       _poHeaderIdController.clear();
//     });
//
//     bool isCurrentRequest() =>
//         mounted &&
//             requestSerial == _poRequestSerial &&
//             _selectedOrganization?.organizationId == organizationId;
//
//     try {
//       // Use AppConfig's active environment so PO listing, GRN loading and
//       // GRN submission all talk to the same backend.
//       // For the supplied cURL AppConfig must point to:
//       // https://e102.ideolive.com:8020 (or .../ords/rpro).
//       final uri = Uri.parse('$_baseUrl/po/Multiple_Item_GRN_List').replace(
//         queryParameters: {
//           'p_organization_id': organizationId.toString(),
//         },
//       );
//
//       debugPrint('========== PO LIST REQUEST ==========');
//       debugPrint('METHOD: DELETE');
//       debugPrint('CONFIG BASE URL: ${_config.baseUrl}');
//       debugPrint('NORMALIZED BASE URL: $_baseUrl');
//       debugPrint('FULL REQUEST URL: $uri');
//       debugPrint('SELECTED ORGANIZATION ID: $organizationId');
//       debugPrint('=====================================');
//
//       final response = await http.delete(
//         uri,
//         headers: const {'Accept': 'application/json'},
//       ).timeout(const Duration(seconds: 30));
//
//       if (!isCurrentRequest()) return;
//
//       final body = utf8.decode(response.bodyBytes).trim();
//       debugPrint('PO LIST HTTP STATUS: ${response.statusCode}');
//       debugPrint(
//         'PO LIST RESPONSE PREVIEW: '
//             '${body.length > 1200 ? body.substring(0, 1200) : body}',
//       );
//
//       if (response.statusCode < 200 || response.statusCode >= 300) {
//         throw Exception(
//           'PO API HTTP ${response.statusCode} '
//               '(Org: $organizationId, Server: ${uri.authority}). '
//               '${body.length > 300 ? body.substring(0, 300) : body}',
//         );
//       }
//
//       if (body.isEmpty) {
//         throw Exception('PO API returned an empty response for org $organizationId');
//       }
//
//       final dynamic decoded = jsonDecode(body);
//       if (decoded is! Map<String, dynamic>) {
//         throw Exception('Invalid PO API response: expected JSON object');
//       }
//
//       final statusCode = MultipleItemGrnResponse._asInt(
//         decoded['status_code'],
//       );
//       final returnStatus =
//           decoded['return_status']?.toString().trim().toUpperCase() ?? '';
//       final errorMessage = (decoded['error_message'] ??
//           decoded['message'] ??
//           decoded['error'] ??
//           '')
//           .toString()
//           .trim();
//
//       debugPrint('PO LIST JSON STATUS: $statusCode');
//       debugPrint('PO LIST RETURN STATUS: $returnStatus');
//       if (statusCode != 200 ||
//           (returnStatus.isNotEmpty && returnStatus != 'S')) {
//         throw Exception(
//           errorMessage.isNotEmpty
//               ? errorMessage
//               : 'PO API returned status_code=$statusCode, '
//               'return_status=$returnStatus',
//         );
//       }
//
//       final rawItems = decoded['items'];
//       if (rawItems is! List) {
//         throw Exception('Invalid PO response: items array not found');
//       }
//
//       final poHeaders = rawItems
//           .whereType<Map>()
//           .map((item) => MultipleItemGrnPoHeader.fromJson(
//         Map<String, dynamic>.from(item),
//       ))
//           .where((po) => po.poHeaderId > 0 && po.poNumber.isNotEmpty)
//           .toList()
//         ..sort((a, b) => a.poNumber.compareTo(b.poNumber));
//
//       debugPrint('========== PO LIST DIAGNOSTIC ==========');
//       debugPrint('REQUESTED ORG: $organizationId');
//       debugPrint('HOST: ${uri.authority}');
//       debugPrint('RAW PO COUNT: ${rawItems.length}');
//       debugPrint('PARSED PO COUNT: ${poHeaders.length}');
//       if (poHeaders.isNotEmpty) {
//         debugPrint('FIRST PO: ${poHeaders.first.poNumber}');
//         debugPrint('FIRST PO ID: ${poHeaders.first.poHeaderId}');
//       }
//       debugPrint('========================================');
//
//       if (rawItems.isNotEmpty && poHeaders.isEmpty) {
//         throw Exception(
//           'PO API returned ${rawItems.length} records, but no valid '
//               'po_header_id / po_number could be parsed. Check the JSON keys.',
//         );
//       }
//
//       if (!isCurrentRequest()) return;
//       setState(() {
//         _poHeaderList = poHeaders;
//         _poHeaderError = poHeaders.isEmpty
//             ? 'No pending PO for organization $organizationId '
//             'on ${uri.authority}. Please verify the same org ID in Postman.'
//             : null;
//       });
//     } catch (e, stackTrace) {
//       debugPrint('PO LIST ERROR: $e');
//       debugPrint('$stackTrace');
//       if (!isCurrentRequest()) return;
//       setState(() {
//         _poHeaderList = [];
//         _selectedPoHeader = null;
//         _poHeaderIdController.clear();
//         _poHeaderError = e.toString().replaceFirst('Exception: ', '');
//       });
//     } finally {
//       if (isCurrentRequest()) {
//         setState(() => _isLoadingPoHeaders = false);
//       }
//     }
//   }
//
//   @override
//   void dispose() {
//     _poHeaderIdController.dispose();
//     _organizationIdController.dispose();
//     _getSerialNoController.dispose();
//     _deliveryChallanNoController.dispose();
//     _vatChallanNoController.dispose();
//     _vehicleNumberController.dispose();
//     _searchController.dispose();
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
//   void _createReceivedQtyControllers(List<MultipleItemGrnItem> items) {
//     _clearReceivedQtyControllers();
//
//     for (final item in items) {
//       _receivedQtyControllers[item.poLineId] = TextEditingController(
//         text: _formatNum(item.receivedQty),
//       );
//     }
//   }
//
//   TextEditingController _getReceivedQtyController(MultipleItemGrnItem item) {
//     return _receivedQtyControllers.putIfAbsent(
//       item.poLineId,
//           () => TextEditingController(
//         text: _formatNum(item.receivedQty),
//       ),
//     );
//   }
//
//   bool _isItemSelected(MultipleItemGrnItem item) {
//     return _selectedPoLineIds.contains(item.poLineId);
//   }
//
//   bool get _isAllSelected {
//     return _grnItems.isNotEmpty && _selectedPoLineIds.length == _grnItems.length;
//   }
//
//   void _toggleItemSelection(MultipleItemGrnItem item) {
//     setState(() {
//       if (_selectedPoLineIds.contains(item.poLineId)) {
//         _selectedPoLineIds.remove(item.poLineId);
//       } else {
//         _selectedPoLineIds.add(item.poLineId);
//       }
//     });
//   }
//
//   void _toggleSelectAllItems() {
//     setState(() {
//       if (_isAllSelected) {
//         _selectedPoLineIds.clear();
//       } else {
//         _selectedPoLineIds = _grnItems.map((item) => item.poLineId).toSet();
//       }
//     });
//   }
//
//   Future<void> _getMultipleItemGrn() async {
//     if (!_loadFormKey.currentState!.validate()) return;
//
//     FocusScope.of(context).unfocus();
//
//     _clearReceivedQtyControllers();
//     _searchController.clear();
//
//     setState(() {
//       _searchQuery = "";
//       _isLoading = true;
//       _errorMessage = null;
//       _multipleItemGrnResponse = null;
//       _grnItems = [];
//       _selectedPoLineIds.clear();
//     });
//
//     try {
//       final uri = Uri.parse(
//         "$_baseUrl/po/Multiple_Item_GRN",
//       ).replace(
//         queryParameters: {
//           "p_po_header_id": _poHeaderIdController.text.trim(),
//           "p_organization_id": _organizationIdController.text.trim(),
//         },
//       );
//
//       debugPrint("==========================================");
//       debugPrint("✅ Multiple Item GRN GET API");
//       debugPrint("✅ URL => $uri");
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
//       debugPrint("GET Status Code => ${response.statusCode}");
//       debugPrint("GET Response Body => ${response.body}");
//
//       if (!mounted) return;
//
//       if (response.statusCode < 200 || response.statusCode >= 300) {
//         setState(() {
//           _errorMessage =
//           "API Error: ${response.statusCode}\n\n"
//               "URL: $uri\n\n"
//               "Response: ${response.body}";
//         });
//         return;
//       }
//
//       dynamic decoded;
//       try {
//         decoded = jsonDecode(response.body);
//       } catch (e) {
//         setState(() {
//           _errorMessage =
//           "Invalid JSON Response\n\n"
//               "URL: $uri\n\n"
//               "Response: ${response.body}";
//         });
//         return;
//       }
//
//       if (decoded is! Map<String, dynamic>) {
//         setState(() {
//           _errorMessage =
//           "Invalid API response format. Expected JSON object.\n\n"
//               "Response: ${response.body}";
//         });
//         return;
//       }
//
//       final result = MultipleItemGrnResponse.fromJson(decoded);
//
//       if (result.statusCode == 200 &&
//           result.returnStatus.toUpperCase() == "S") {
//         if (result.items.isEmpty) {
//           setState(() {
//             _multipleItemGrnResponse = result;
//             _grnItems = [];
//             _selectedPoLineIds.clear();
//             _errorMessage = "No item found.";
//           });
//         } else {
//           _createReceivedQtyControllers(result.items);
//
//           setState(() {
//             _multipleItemGrnResponse = result;
//             _grnItems = result.items;
//             _selectedPoLineIds.clear();
//             _errorMessage = null;
//           });
//         }
//       } else {
//         setState(() {
//           _errorMessage =
//           "No data found or invalid response.\n\n"
//               "status_code: ${result.statusCode}\n"
//               "return_status: ${result.returnStatus}\n\n"
//               "Response: ${response.body}";
//         });
//       }
//     } catch (e, stackTrace) {
//       debugPrint("❌ Multiple Item GRN Exception => $e");
//       debugPrint("$stackTrace");
//
//       if (!mounted) return;
//
//       setState(() {
//         _errorMessage = "Something went wrong: $e";
//       });
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }
//
//   Future<void> _submitSelectedItems() async {
//     FocusScope.of(context).unfocus();
//
//     if (_selectedPoLineIds.isEmpty) {
//       _showSnackBar("Minimum 1 ta item select korte hobe");
//       return;
//     }
//
//     if (!_submitFormKey.currentState!.validate()) return;
//
//     final getSerialNo = _getSerialNoController.text.trim();
//     final deliveryChallanNo = _deliveryChallanNoController.text.trim();
//
//     if (getSerialNo.isEmpty) {
//       _showSnackBar("Get Serial No required");
//       return;
//     }
//
//     if (deliveryChallanNo.isEmpty) {
//       _showSnackBar("Delivery Challan No required");
//       return;
//     }
//
//     final int? poHeaderId = int.tryParse(_poHeaderIdController.text.trim());
//     final int? organizationId =
//     int.tryParse(_organizationIdController.text.trim());
//
//     if (poHeaderId == null || organizationId == null) {
//       _showSnackBar("PO Header ID / Organization ID invalid");
//       return;
//     }
//
//     final List<MultipleItemGrnItem> selectedItems = _grnItems
//         .where((item) => _selectedPoLineIds.contains(item.poLineId))
//         .toList();
//
//     final List<Map<String, dynamic>> lines = [];
//
//     for (final item in selectedItems) {
//       final controller = _getReceivedQtyController(item);
//       final receiveQty = num.tryParse(controller.text.trim()) ?? 0;
//
//       if (receiveQty <= 0) {
//         _showSnackBar(
//           "${item.itemCode} er receive qty 0 er cheye boro dite hobe",
//         );
//         return;
//       }
//
//       if (receiveQty > item.openGrnQty) {
//         _showSnackBar(
//           "${item.itemCode} er receive qty Open GRN (${_formatNum(item.openGrnQty)}) er cheye boro hote parbe na",
//         );
//         return;
//       }
//
//       lines.add({
//         "po_line_id": item.poLineId,
//         "po_line_location_id": item.poLineLocationId,
//         "po_distribution_id": item.poDistributionId,
//         "inventory_item_id": item.inventoryItemId,
//         "receive_qty": receiveQty,
//       });
//     }
//
//     final Map<String, dynamic> payload = {
//       "po_header_id": poHeaderId,
//       "organization_id": organizationId,
//       "get_seril_no": getSerialNo,
//       "dele_challan_no": deliveryChallanNo,
//       "user_name": loggedUser.userId.toString(),
//       "lines": lines,
//     };
//
//     debugPrint("Multiple Item GRN POST Payload:");
//     debugPrint(const JsonEncoder.withIndent("  ").convert(payload));
//
//     setState(() {
//       _isSubmitting = true;
//     });
//
//     try {
//       final uri = Uri.parse(
//         "$_baseUrl/po/Multiple_Item_GRN",
//       );
//
//       debugPrint("✅ Multiple Item GRN POST URL => $uri");
//
//       final response = await http
//           .post(
//         uri,
//         headers: const {
//           "Content-Type": "application/json",
//           "Accept": "application/json",
//         },
//         body: jsonEncode(payload),
//       )
//           .timeout(
//         const Duration(seconds: 30),
//       );
//
//       debugPrint("POST Status Code: ${response.statusCode}");
//       debugPrint("POST Response Body: ${response.body}");
//       debugPrint("+++++++++++++++++POST Body: ${jsonEncode(payload)}+++++++++++++++++++");
//
//       if (!mounted) return;
//
//       dynamic decodedResponse;
//
//       try {
//         decodedResponse = jsonDecode(response.body);
//       } catch (_) {
//         decodedResponse = response.body;
//       }
//
//       final bool isSuccess = _isPostApiSuccess(
//         statusCode: response.statusCode,
//         decodedResponse: decodedResponse,
//       );
//
//       setState(() {
//         _isSubmitting = false;
//       });
//
//       await _showPostResponseDialog(
//         isSuccess: isSuccess,
//         statusCode: response.statusCode,
//         decodedResponse: decodedResponse,
//       );
//
//       if (!mounted) return;
//
//       if (isSuccess) {
//         setState(() {
//           _selectedPoLineIds.clear();
//         });
//
//         await _getMultipleItemGrn();
//       }
//     } catch (e) {
//       if (!mounted) return;
//
//       setState(() {
//         _isSubmitting = false;
//       });
//
//       await _showPostResponseDialog(
//         isSuccess: false,
//         statusCode: 0,
//         decodedResponse: "Something went wrong: $e",
//       );
//     }
//   }
//
//   bool _isPostApiSuccess({
//     required int statusCode,
//     required dynamic decodedResponse,
//   }) {
//     if (statusCode < 200 || statusCode >= 300) {
//       return false;
//     }
//
//     if (decodedResponse is Map<String, dynamic>) {
//       final int bodyStatusCode = MultipleItemGrnResponse._asInt(
//         decodedResponse["status_code"],
//       );
//
//       final String returnStatus =
//           decodedResponse["return_status"]?.toString().toUpperCase() ?? "";
//
//       final String status =
//           decodedResponse["status"]?.toString().toUpperCase() ?? "";
//
//       if (bodyStatusCode != 0 &&
//           bodyStatusCode != 200 &&
//           bodyStatusCode != 201) {
//         return false;
//       }
//
//       if (returnStatus.isNotEmpty) {
//         return returnStatus == "S" || returnStatus == "SUCCESS";
//       }
//
//       if (status.isNotEmpty) {
//         return status == "S" || status == "SUCCESS";
//       }
//     }
//
//     return true;
//   }
//
// // String _getDialogMessage(dynamic decodedResponse) {
// //   if (decodedResponse is Map<String, dynamic>) {
// //     return decodedResponse["message"]?.toString() ??
// //         decodedResponse["errmsg"]?.toString() ??
// //         decodedResponse["error"]?.toString() ??
// //         _prettyJson(decodedResponse);
// //   }
// //
// //   return decodedResponse.toString();
// // }
//
//
//   String _getDialogMessage(dynamic decodedResponse) {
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
//   Widget _buildSuccessResponseContent(dynamic decodedResponse) {
//     if (decodedResponse is Map<String, dynamic>) {
//       final message = decodedResponse["message"]?.toString() ?? "";
//       final receiptNum = decodedResponse["receipt_num"]?.toString() ?? "";
//       final requestId = decodedResponse["request_id"]?.toString() ?? "";
//
//       return Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           _buildDialogInfoRow("Message", message),
//           const SizedBox(height: 10),
//           _buildDialogInfoRow("Receipt No", receiptNum, selectable: true),
//           const SizedBox(height: 10),
//           _buildDialogInfoRow("Request ID", requestId),
//         ],
//       );
//     }
//
//     return Text(
//       decodedResponse.toString(),
//       style: const TextStyle(
//         fontSize: 13,
//         fontWeight: FontWeight.w600,
//         color: Colors.black87,
//       ),
//     );
//   }
//
//   // Widget _buildDialogInfoRow(String title, String value) {
//   //   return Row(
//   //     crossAxisAlignment: CrossAxisAlignment.start,
//   //     children: [
//   //       SizedBox(
//   //         width: 90,
//   //         child: Text(
//   //           "$title:",
//   //           style: const TextStyle(
//   //             fontSize: 13,
//   //             fontWeight: FontWeight.w800,
//   //             color: Colors.black87,
//   //           ),
//   //         ),
//   //       ),
//   //       Expanded(
//   //         child: Text(
//   //           value,
//   //           style: const TextStyle(
//   //             fontSize: 13,
//   //             fontWeight: FontWeight.w600,
//   //             color: Colors.black87,
//   //           ),
//   //         ),
//   //       ),
//   //     ],
//   //   );
//   // }
//
//
//
//
//   Widget _buildDialogInfoRow(
//       String title,
//       String value, {
//         bool selectable = false,
//       }) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         SizedBox(
//           width: 90,
//           child: Text(
//             "$title:",
//             style: const TextStyle(
//               fontSize: 13,
//               fontWeight: FontWeight.w800,
//               color: Colors.black87,
//             ),
//           ),
//         ),
//
//         Expanded(
//           child: selectable
//               ? SelectableText(
//             value,
//             style: const TextStyle(
//               fontSize: 13,
//               fontWeight: FontWeight.w600,
//               color: Colors.black87,
//             ),
//           )
//               : Text(
//             value,
//             style: const TextStyle(
//               fontSize: 13,
//               fontWeight: FontWeight.w600,
//               color: Colors.black87,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//
//
//
// // Future<void> _showPostResponseDialog({
// //   required bool isSuccess,
// //   required int statusCode,
// //   required dynamic decodedResponse,
// // }) async {
// //   if (!mounted) return;
// //
// //   await showDialog<void>(
// //     context: context,
// //     barrierDismissible: false,
// //     builder: (dialogContext) {
// //       return AlertDialog(
// //         shape: RoundedRectangleBorder(
// //           borderRadius: BorderRadius.circular(14),
// //         ),
// //         title: Row(
// //           children: [
// //             Icon(
// //               isSuccess ? Icons.check_circle : Icons.error,
// //               color: isSuccess ? Colors.green : Colors.red,
// //             ),
// //             const SizedBox(width: 8),
// //             Text(
// //               isSuccess ? "Success" : "Failed",
// //               style: TextStyle(
// //                 fontWeight: FontWeight.w800,
// //                 color: isSuccess ? Colors.green : Colors.red,
// //               ),
// //             ),
// //           ],
// //         ),
// //         content: SingleChildScrollView(
// //           child: Text(
// //             "Status Code: $statusCode\n\n${_getDialogMessage(decodedResponse)}",
// //             style: const TextStyle(
// //               fontSize: 13,
// //               fontWeight: FontWeight.w600,
// //               color: Colors.black87,
// //             ),
// //           ),
// //         ),
// //         actions: [
// //           TextButton(
// //             onPressed: () {
// //               Navigator.pop(dialogContext);
// //             },
// //             child: const Text(
// //               "OK",
// //               style: TextStyle(
// //                 fontWeight: FontWeight.w800,
// //               ),
// //             ),
// //           ),
// //         ],
// //       );
// //     },
// //   );
// // }
//
//
//   Future<void> _showPostResponseDialog({
//     required bool isSuccess,
//     required int statusCode,
//     required dynamic decodedResponse,
//   }) async {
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
//           title: Row(
//             children: [
//               Icon(
//                 isSuccess ? Icons.check_circle : Icons.error,
//                 color: isSuccess ? Colors.green : Colors.red,
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 isSuccess ? "Success" : "Failed",
//                 style: TextStyle(
//                   fontWeight: FontWeight.w800,
//                   color: isSuccess ? Colors.green : Colors.red,
//                 ),
//               ),
//             ],
//           ),
//           content: SingleChildScrollView(
//             child: isSuccess
//                 ? _buildSuccessResponseContent(decodedResponse)
//                 : Text(
//               "Status Code: $statusCode\n\n${_getDialogMessage(decodedResponse)}",
//               style: const TextStyle(
//                 fontSize: 13,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.black87,
//               ),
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
//
//
//
//
//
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
//     required MultipleItemGrnItem item,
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
//     if (inputQty > item.openGrnQty) {
//       controller.text = _formatNum(item.openGrnQty);
//       controller.selection = TextSelection.fromPosition(
//         TextPosition(offset: controller.text.length),
//       );
//
//       _showSnackBar(
//         "Received qty Open GRN qty (${_formatNum(item.openGrnQty)}) er cheye boro hote parbe na",
//       );
//     }
//   }
//
//   List<Map<String, dynamic>> getEditedReceivedQtyList() {
//     return _grnItems.map((item) {
//       final controller = _receivedQtyControllers[item.poLineId];
//       final receivedQty = num.tryParse(controller?.text.trim() ?? "0") ?? 0;
//
//       return {
//         "po_header_id": item.poHeaderId,
//         "po_number": item.poNumber,
//         "organization_id": item.organizationId,
//         "organization_code": item.organizationCode,
//         "po_line_id": item.poLineId,
//         "po_line_location_id": item.poLineLocationId,
//         "po_distribution_id": item.poDistributionId,
//         "inventory_item_id": item.inventoryItemId,
//         "item_code": item.itemCode,
//         "item_description": item.itemDescription,
//         "received_qty": receivedQty,
//         "open_grn_qty": item.openGrnQty,
//       };
//     }).toList();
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
//             "PO Number: ${firstItem.poNumber}",
//             style: const TextStyle(
//               fontSize: 15,
//               fontWeight: FontWeight.w800,
//               color: Colors.black87,
//             ),
//           ),
//           const SizedBox(height: 6),
//           Text(
//             "Vendor: ${firstItem.vendorName}",
//             style: const TextStyle(
//               fontSize: 13,
//               fontWeight: FontWeight.w600,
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
//           // const SizedBox(height: 8),
//           Row(
//             children: [
//               Expanded(
//                 child: Text(
//                   "Total Items: ${_grnItems.length} | Selected: ${_selectedPoLineIds.length}",
//                   style: const TextStyle(
//                     fontSize: 13,
//                     fontWeight: FontWeight.w800,
//                     color: Color(0xff1E5AA8),
//                   ),
//                 ),
//               ),
//               TextButton.icon(
//                 onPressed: _toggleSelectAllItems,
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
//   Widget _buildInlineInfoCell(String title, String value) {
//     return Expanded(
//       child: Text.rich(
//         TextSpan(
//           children: [
//             TextSpan(
//               text: "$title: ",
//               style: const TextStyle(
//                 fontSize: 12.5,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.black54,
//               ),
//             ),
//             TextSpan(
//               text: value,
//               style: const TextStyle(
//                 fontSize: 12.5,
//                 fontWeight: FontWeight.w700,
//                 color: Colors.black87,
//               ),
//             ),
//           ],
//         ),
//         softWrap: true,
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
//   Widget _buildEditableReceivedQtyBox(MultipleItemGrnItem item) {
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
//                 if (inputQty > item.openGrnQty) {
//                   return "Max ${_formatNum(item.openGrnQty)}";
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
//   Widget _buildGrnItemCard(MultipleItemGrnItem item) {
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
//               // GestureDetector(
//               //   onTap: () => _toggleItemSelection(item),
//               //   child: Container(
//               //     height: 36,
//               //     width: 36,
//               //     alignment: Alignment.center,
//               //     decoration: BoxDecoration(
//               //       color: selected
//               //           ? const Color(0xff0D47A1)
//               //           : const Color(0xff1E5AA8),
//               //       borderRadius: BorderRadius.circular(8),
//               //     ),
//               //     child: Text(
//               //       item.lineNum.toString(),
//               //       style: const TextStyle(
//               //         color: Colors.white,
//               //         fontWeight: FontWeight.w800,
//               //         fontSize: 13,
//               //       ),
//               //     ),
//               //   ),
//               // ),
//               // const SizedBox(width: 10),
//               Expanded(
//                 child: GestureDetector(
//                   onTap: () => _toggleItemSelection(item),
//                   behavior: HitTestBehavior.opaque,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         item.itemDescription+" - ${item.itemCode}",
//                         style: const TextStyle(
//                           fontSize: 15,
//                           fontWeight: FontWeight.w800,
//                           color: Colors.black87,
//                         ),
//                       ),
//                       // const SizedBox(height: 4),
//                       // Text(
//                       //   "Item Code: ${item.itemCode}",
//                       //   style: const TextStyle(
//                       //     fontSize: 12.5,
//                       //     fontWeight: FontWeight.w600,
//                       //     color: Colors.black54,
//                       //   ),
//                       // ),
//                     ],
//                   ),
//                 ),
//               ),
//               Checkbox(
//                 value: selected,
//                 activeColor: const Color(0xff1E5AA8),
//                 onChanged: (_) {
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
//                 title: "PO Qty",
//                 value: _formatNum(item.poQty),
//               ),
//               const SizedBox(width: 8),
//               _buildEditableReceivedQtyBox(item),
//               const SizedBox(width: 8),
//               _buildQtyBox(
//                 title: "Open GRN",
//                 value: _formatNum(item.openGrnQty),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildInlineInfoCell("UOM", item.uom),
//               const SizedBox(width: 10),
//               _buildInlineInfoCell("Cancelled Qty", _formatNum(item.cancelledQty)),
//             ],
//           ),
//           const SizedBox(height: 8),
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildInlineInfoCell("Current Price", _formatNum(item.currentPoPrice)),
//               const SizedBox(width: 10),
//               _buildInlineInfoCell("Last Price", _formatNum(item.lastPoPrice)),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildSubmitSection() {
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
//           const Text(
//             "Submit Selected GRN Items",
//             style: TextStyle(
//               fontSize: 16,
//               fontWeight: FontWeight.w800,
//               color: Colors.black87,
//             ),
//           ),
//           const SizedBox(height: 12),
//           TextFormField(
//             controller: _getSerialNoController,
//             textInputAction: TextInputAction.next,
//             decoration: InputDecoration(
//               labelText: "Get Serial No",
//               hintText: "Example: SER-001",
//               filled: true,
//               fillColor: const Color(0xffF7F9FC),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide(
//                   color: Colors.grey.shade300,
//                 ),
//               ),
//             ),
//             validator: (value) {
//               if (value == null || value.trim().isEmpty) {
//                 return "Get Serial No required";
//               }
//               return null;
//             },
//           ),
//           const SizedBox(height: 12),
//           TextFormField(
//             controller: _deliveryChallanNoController,
//             textInputAction: TextInputAction.next,
//             decoration: InputDecoration(
//               labelText: "Delivery Challan No",
//               hintText: "Example: CH-001",
//               filled: true,
//               fillColor: const Color(0xffF7F9FC),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide(
//                   color: Colors.grey.shade300,
//                 ),
//               ),
//             ),
//             validator: (value) {
//               if (value == null || value.trim().isEmpty) {
//                 return "Delivery Challan No required";
//               }
//               return null;
//             },
//           ),
//           const SizedBox(height: 12),
//           TextFormField(
//             controller: _vatChallanNoController,
//             textInputAction: TextInputAction.next,
//             decoration: InputDecoration(
//               labelText: "VAT Challan No",
//               hintText: "Enter VAT Challan No",
//               filled: true,
//               fillColor: const Color(0xffF7F9FC),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide(
//                   color: Colors.grey.shade300,
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(height: 12),
//           TextFormField(
//             controller: _vehicleNumberController,
//             textInputAction: TextInputAction.done,
//             textCapitalization: TextCapitalization.characters,
//             decoration: InputDecoration(
//               labelText: "Vehicle Number",
//               hintText: "Enter Vehicle Number",
//               filled: true,
//               fillColor: const Color(0xffF7F9FC),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide(
//                   color: Colors.grey.shade300,
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(height: 12),
//           Text(
//             "Selected Items: ${_selectedPoLineIds.length}",
//             style: const TextStyle(
//               fontSize: 13,
//               fontWeight: FontWeight.w800,
//               color: Color(0xff1E5AA8),
//             ),
//           ),
//           const SizedBox(height: 12),
//           SizedBox(
//             width: double.infinity,
//             height: 48,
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
//                   fontSize: 15,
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
//   Widget _buildItemSearchField() {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: TextField(
//         controller: _searchController,
//         textInputAction: TextInputAction.search,
//         onChanged: (value) {
//           setState(() {
//             _searchQuery = value;
//           });
//         },
//         decoration: InputDecoration(
//           hintText: "Search by Item Code or Description",
//           prefixIcon: const Icon(Icons.search),
//           suffixIcon: _searchQuery.isNotEmpty
//               ? IconButton(
//             tooltip: "Clear",
//             icon: const Icon(Icons.clear),
//             onPressed: () {
//               _searchController.clear();
//               setState(() {
//                 _searchQuery = "";
//               });
//               FocusScope.of(context).unfocus();
//             },
//           )
//               : null,
//           filled: true,
//           fillColor: Colors.white,
//           contentPadding: const EdgeInsets.symmetric(
//             horizontal: 14,
//             vertical: 12,
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide(
//               color: Colors.grey.shade300,
//             ),
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide(
//               color: Colors.grey.shade300,
//             ),
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: const BorderSide(
//               color: Color(0xff1E5AA8),
//               width: 1.5,
//             ),
//           ),
//         ),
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
//       key: _submitFormKey,
//       child: Column(
//         children: [
//           _buildHeaderInfo(),
//           _buildItemSearchField(),
//           if (_filteredGrnItems.isEmpty)
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.symmetric(
//                 vertical: 30,
//                 horizontal: 16,
//               ),
//               alignment: Alignment.center,
//               child: Column(
//                 children: [
//                   Icon(
//                     Icons.search_off,
//                     size: 42,
//                     color: Colors.grey.shade400,
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     "No item found",
//                     style: TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w600,
//                       color: Colors.grey.shade600,
//                     ),
//                   ),
//                 ],
//               ),
//             )
//           else
//             ListView.separated(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               itemCount: _filteredGrnItems.length,
//               separatorBuilder: (_, __) => const SizedBox(height: 10),
//               itemBuilder: (context, index) {
//                 final item = _filteredGrnItems[index];
//                 return _buildGrnItemCard(item);
//               },
//             ),
//           _buildSubmitSection(),
//         ],
//       ),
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
//               "Multiple Item GRN",
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w800,
//                 color: Colors.black87,
//               ),
//             ),
//
//
//
//             const SizedBox(height: 16),
//
//             CustomDropdownSearch<DepotModel>(
//               hintText: "Select Organization",
//               value: _selectedOrganization,
//               enabled: !_isLoadingOrganization &&
//                   _organizationList.isNotEmpty &&
//                   !_isLoading,
//               items: _organizationList,
//               onChanged: (value) async {
//                 if (value == null) return;
//
//                 _clearReceivedQtyControllers();
//
//                 setState(() {
//                   _selectedOrganization = value;
//                   _organizationIdController.text =
//                       value.organizationId.toString();
//
//                   // Organization change hole selected PO + previous GRN data clear.
//                   _poHeaderList = [];
//                   _selectedPoHeader = null;
//                   _poHeaderIdController.clear();
//                   _poHeaderError = null;
//
//                   _multipleItemGrnResponse = null;
//                   _grnItems = [];
//                   _selectedPoLineIds.clear();
//                   _searchController.clear();
//                   _searchQuery = "";
//                   _errorMessage = null;
//                 });
//
//                 debugPrint('==========================================');
//                 debugPrint(
//                   '✅ SELECTED ORG ID   => ${value.organizationId}',
//                 );
//                 debugPrint(
//                   '✅ SELECTED ORG CODE => ${value.organizationCode}',
//                 );
//                 debugPrint(
//                   '✅ SELECTED ORG NAME => ${value.organizationName}',
//                 );
//                 debugPrint('==========================================');
//
//                 await _fetchPoHeaderList(value.organizationId);
//               },
//               validator: (value) {
//                 if (value == null) {
//                   return "Please Select Organization";
//                 }
//                 return null;
//               },
//             ),
//
//             if (_isLoadingOrganization)
//               const Padding(
//                 padding: EdgeInsets.only(top: 6),
//                 child: Row(
//                   children: [
//                     SizedBox(
//                       height: 14,
//                       width: 14,
//                       child: CircularProgressIndicator(strokeWidth: 2),
//                     ),
//                     SizedBox(width: 8),
//                     Text(
//                       "Loading organization list...",
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: Colors.grey,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//
//             if (_organizationError != null)
//               Padding(
//                 padding: const EdgeInsets.only(top: 6),
//                 child: Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Icon(
//                       Icons.error_outline,
//                       size: 16,
//                       color: Colors.red,
//                     ),
//                     const SizedBox(width: 6),
//                     Expanded(
//                       child: Text(
//                         "Organization error: $_organizationError",
//                         style: const TextStyle(
//                           fontSize: 12,
//                           color: Colors.red,
//                         ),
//                       ),
//                     ),
//                     IconButton(
//                       tooltip: "Retry",
//                       visualDensity: VisualDensity.compact,
//                       padding: EdgeInsets.zero,
//                       constraints: const BoxConstraints(
//                         minWidth: 28,
//                         minHeight: 28,
//                       ),
//                       onPressed: _isLoadingOrganization
//                           ? null
//                           : _fetchUserOrgList,
//                       icon: const Icon(Icons.refresh, size: 18),
//                     ),
//                   ],
//                 ),
//               ),
//
//             const SizedBox(height: 18),
//
//             CustomDropdownSearch<MultipleItemGrnPoHeader>(
//               hintText: _selectedOrganization == null
//                   ? "Select Organization First"
//                   : "Select PO Number",
//               value: _selectedPoHeader,
//               enabled: _selectedOrganization != null &&
//                   !_isLoadingPoHeaders &&
//                   _poHeaderList.isNotEmpty &&
//                   !_isLoading,
//               items: _poHeaderList,
//               onChanged: (value) {
//                 if (value == null) return;
//
//                 _clearReceivedQtyControllers();
//
//                 setState(() {
//                   _selectedPoHeader = value;
//                   _poHeaderIdController.text =
//                       value.poHeaderId.toString();
//
//                   // PO change hole previous loaded GRN data clear korbo.
//                   _multipleItemGrnResponse = null;
//                   _grnItems = [];
//                   _selectedPoLineIds.clear();
//                   _searchController.clear();
//                   _searchQuery = "";
//                   _errorMessage = null;
//                 });
//
//                 debugPrint('==========================================');
//                 debugPrint(
//                   '✅ SELECTED PO HEADER ID => ${value.poHeaderId}',
//                 );
//                 debugPrint(
//                   '✅ SELECTED PO NUMBER    => ${value.poNumber}',
//                 );
//                 debugPrint(
//                   '✅ SELECTED SUPPLIER     => ${value.supplier}',
//                 );
//                 debugPrint('==========================================');
//               },
//               validator: (value) {
//                 if (value == null) {
//                   return "Please Select PO Number";
//                 }
//                 return null;
//               },
//             ),
//
//             // if (!_isLoadingPoHeaders && _poHeaderList.isNotEmpty)
//             //   Padding(
//             //     padding: const EdgeInsets.only(top: 6),
//             //     child: Text(
//             //       '${_poHeaderList.length} PO(s) found for organization '
//             //           '${_selectedOrganization?.organizationId ?? ''}',
//             //       style: const TextStyle(
//             //         fontSize: 12,
//             //         color: Color(0xff1E5AA8),
//             //         fontWeight: FontWeight.w600,
//             //       ),
//             //     ),
//             //   ),
//
//             if (_isLoadingPoHeaders)
//               const Padding(
//                 padding: EdgeInsets.only(top: 6),
//                 child: Row(
//                   children: [
//                     SizedBox(
//                       height: 14,
//                       width: 14,
//                       child: CircularProgressIndicator(strokeWidth: 2),
//                     ),
//                     SizedBox(width: 8),
//                     Text(
//                       "Loading PO list...",
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: Colors.grey,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//
//             if (_poHeaderError != null)
//               Padding(
//                 padding: const EdgeInsets.only(top: 6),
//                 child: Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Icon(
//                       Icons.error_outline,
//                       size: 16,
//                       color: Colors.red,
//                     ),
//                     const SizedBox(width: 6),
//                     Expanded(
//                       child: Text(
//                         "PO error: $_poHeaderError",
//                         style: const TextStyle(
//                           fontSize: 12,
//                           color: Colors.red,
//                         ),
//                       ),
//                     ),
//                     if (_selectedOrganization != null)
//                       IconButton(
//                         tooltip: "Retry",
//                         visualDensity: VisualDensity.compact,
//                         padding: EdgeInsets.zero,
//                         constraints: const BoxConstraints(
//                           minWidth: 28,
//                           minHeight: 28,
//                         ),
//                         onPressed: _isLoadingPoHeaders
//                             ? null
//                             : () => _fetchPoHeaderList(
//                           _selectedOrganization!.organizationId,
//                         ),
//                         icon: const Icon(Icons.refresh, size: 18),
//                       ),
//                   ],
//                 ),
//               ),
//
//             const SizedBox(height: 14),
//
//
//
//             SizedBox(
//               width: double.infinity,
//               height: 48,
//               child: ElevatedButton(
//                 onPressed: (_isLoading ||
//                     _isLoadingPoHeaders ||
//                     _selectedOrganization == null ||
//                     _selectedPoHeader == null)
//                     ? null
//                     : _getMultipleItemGrn,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xff1E5AA8),
//                   foregroundColor: Colors.white,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//                 child: _isLoading
//                     ? const SizedBox(
//                   height: 22,
//                   width: 22,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2,
//                     color: Colors.white,
//                   ),
//                 )
//                     : const Text(
//                   "Load GRN Items",
//                   style: TextStyle(
//                     fontSize: 15,
//                     fontWeight: FontWeight.w800,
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
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       backgroundColor: const Color(0xffEEF4FF),
//       appBar: CommonAppBar(appBartitle: "PO8${widget.fromName}"),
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
// class MultipleItemGrnPoHeader {
//   final int poHeaderId;
//   final String poNumber;
//   final int vendorId;
//   final String supplier;
//
//   const MultipleItemGrnPoHeader({
//     required this.poHeaderId,
//     required this.poNumber,
//     required this.vendorId,
//     required this.supplier,
//   });
//
//   factory MultipleItemGrnPoHeader.fromJson(Map<String, dynamic> json) {
//     return MultipleItemGrnPoHeader(
//       poHeaderId: MultipleItemGrnResponse._asInt(json['po_header_id']),
//       poNumber: json['po_number']?.toString().trim() ?? '',
//       vendorId: MultipleItemGrnResponse._asInt(json['vendor_id']),
//       supplier: (json['Supplier'] ??
//           json['supplier'] ??
//           json['supplier_name'] ??
//           '')
//           .toString()
//           .trim(),
//     );
//   }
//
//   @override
//   String toString() {
//     if (poNumber.isNotEmpty && supplier.isNotEmpty) {
//       return '$poNumber - $supplier';
//     }
//     if (poNumber.isNotEmpty) return poNumber;
//     return poHeaderId.toString();
//   }
// }
//
// class MultipleItemGrnResponse {
//   final int statusCode;
//   final String returnStatus;
//   final List<MultipleItemGrnItem> items;
//
//   MultipleItemGrnResponse({
//     required this.statusCode,
//     required this.returnStatus,
//     required this.items,
//   });
//
//   factory MultipleItemGrnResponse.fromJson(Map<String, dynamic> json) {
//     return MultipleItemGrnResponse(
//       statusCode: _asInt(json["status_code"]),
//       returnStatus: json["return_status"]?.toString() ?? "",
//       items: (json["items"] as List<dynamic>? ?? [])
//           .map(
//             (e) => MultipleItemGrnItem.fromJson(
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
// class MultipleItemGrnItem {
//   final int poHeaderId;
//   final String poNumber;
//   final String vendorName;
//   final int organizationId;
//   final String organizationCode;
//   final int lineNum;
//   final int poLineId;
//   final int poLineLocationId;
//   final int poDistributionId;
//   final int inventoryItemId;
//   final String itemCode;
//   final String itemDescription;
//   final String uom;
//   final num currentPoPrice;
//   final num lastPoPrice;
//   final num poQty;
//   final num receivedQty;
//   final num cancelledQty;
//   final num openGrnQty;
//   final String inspectionRequiredFlag;
//
//   MultipleItemGrnItem({
//     required this.poHeaderId,
//     required this.poNumber,
//     required this.vendorName,
//     required this.organizationId,
//     required this.organizationCode,
//     required this.lineNum,
//     required this.poLineId,
//     required this.poLineLocationId,
//     required this.poDistributionId,
//     required this.inventoryItemId,
//     required this.itemCode,
//     required this.itemDescription,
//     required this.uom,
//     required this.currentPoPrice,
//     required this.lastPoPrice,
//     required this.poQty,
//     required this.receivedQty,
//     required this.cancelledQty,
//     required this.openGrnQty,
//     required this.inspectionRequiredFlag,
//   });
//
//   factory MultipleItemGrnItem.fromJson(Map<String, dynamic> json) {
//     return MultipleItemGrnItem(
//       poHeaderId: _asInt(json["po_header_id"]),
//       poNumber: json["po_number"]?.toString() ?? "",
//       vendorName: json["vendor_name"]?.toString() ?? "",
//       organizationId: _asInt(json["organization_id"]),
//       organizationCode: json["organization_code"]?.toString() ?? "",
//       lineNum: _asInt(json["line_num"]),
//       poLineId: _asInt(json["po_line_id"]),
//       poLineLocationId: _asInt(json["po_line_location_id"]),
//       poDistributionId: _asInt(json["po_distribution_id"]),
//       inventoryItemId: _asInt(json["inventory_item_id"]),
//       itemCode: json["item_code"]?.toString() ?? "",
//       itemDescription: json["item_description"]?.toString() ?? "",
//       uom: json["uom"]?.toString() ?? "",
//       currentPoPrice: _asNum(json["current_po_price"]),
//       lastPoPrice: _asNum(json["last_po_price"]),
//       poQty: _asNum(json["po_qty"]),
//       receivedQty: _asNum(json["received_qty"]),
//       cancelledQty: _asNum(json["cancelled_qty"]),
//       openGrnQty: _asNum(json["open_grn_qty"]),
//       inspectionRequiredFlag:
//       json["inspection_required_flag"]?.toString() ?? "",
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



import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/app_data/models/depot_model.dart';
import 'package:pran_rfl_erp/app_data/models/grn_jo_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/grn_po_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/grn_purchase_req_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/operation_unit_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
import 'package:pran_rfl_erp/global_blocs/bloc/operation_unit_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_10_screen/bloc/grn_qr_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_10_screen/bloc/grn_qr_save_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/po_forms/po_c_2_screen/bloc/grn_job_order_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/po_forms/po_c_2_screen/bloc/grn_po_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/po_forms/po_c_2_screen/bloc/grn_purchase_req_list_bloc.dart';

class PoC8Screen extends StatelessWidget {
  const PoC8Screen({super.key, required this.fromName});

  static const String routeName = "PO-C-8-SCREEN";
  static const String routePath = "/PO-C-8-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => OperationUnitBloc(getService())),
        BlocProvider(create: (context) => GrnPurchaseReqListBloc(getService())),
        BlocProvider(create: (context) => GrnJobOrderListBloc(getService())),
        BlocProvider(create: (context) => GrnPOListBloc(getService())),
        BlocProvider(create: (context) => GrnQrListBloc(getService())),
        BlocProvider(create: (context) => GrnQrSaveBloc(getService())),
        BlocProvider(
          create: (context) => VariableStateHandlerCubit<OperationUnit>(),
        ),
        BlocProvider(
          create: (context) =>
              VariableStateHandlerCubit<GrnPurchaseReqNumber>(),
        ),
        BlocProvider(create: (context) => VariableStateHandlerCubit<GrnJO>()),
        BlocProvider(create: (context) => VariableStateHandlerCubit<GrnPO>()),
      ],
      child: POC8ScreenBody(fromName: fromName),
    );
  }
}

class POC8ScreenBody extends StatefulWidget {
  const POC8ScreenBody({super.key, required this.fromName});

  final String fromName;

  @override
  State<POC8ScreenBody> createState() => _POC8ScreenBodyState();
}

class _POC8ScreenBodyState extends State<POC8ScreenBody> {
  late final AppConfig _config;
  late final String _baseUrl;

  final GlobalKey<FormState> _loadFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _submitFormKey = GlobalKey<FormState>();

  final TextEditingController _poHeaderIdController = TextEditingController();
  final TextEditingController _organizationIdController =
  TextEditingController();

  List<DepotModel> _organizationList = [];
  DepotModel? _selectedOrganization;
  bool _isLoadingOrganization = false;
  String? _organizationError;

  List<MultipleItemGrnPoHeader> _poHeaderList = [];
  MultipleItemGrnPoHeader? _selectedPoHeader;
  bool _isLoadingPoHeaders = false;
  String? _poHeaderError;

  // Ignore an older PO request if the user switches organization quickly.
  int _poRequestSerial = 0;

  final TextEditingController _getSerialNoController = TextEditingController();
  final TextEditingController _deliveryChallanNoController =
  TextEditingController();
  final TextEditingController _vatChallanNoController =
  TextEditingController();
  final TextEditingController _vehicleNumberController =
  TextEditingController();

  final TextEditingController _vehicleEntryDateController =
  TextEditingController();
  final TextEditingController _truckEntryTimeController =
  TextEditingController();
  final TextEditingController _gateSerial2Controller = TextEditingController();
  final TextEditingController _challanNumber2Controller =
  TextEditingController();

  Timer? _systemDateTimeTimer;
  bool _vehicleEntryDateEdited = false;
  bool _truckEntryTimeEdited = false;

  final Map<int, TextEditingController> _receivedQtyControllers = {};

  late UserInfoModel loggedUser;

  bool _isLoading = false;
  bool _isSubmitting = false;

  String? _errorMessage;

  MultipleItemGrnResponse? _multipleItemGrnResponse;
  List<MultipleItemGrnItem> _grnItems = [];

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  List<MultipleItemGrnItem> get _filteredGrnItems {
    final query = _searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return _grnItems;
    }

    return _grnItems.where((item) {
      return item.itemCode.toLowerCase().contains(query) ||
          item.itemDescription.toLowerCase().contains(query);
    }).toList();
  }

  Set<int> _selectedPoLineIds = {};

  @override
  void initState() {
    super.initState();

    _config = getService<AppConfig>();
    _baseUrl = _normalizeRproBaseUrl(_config.baseUrl);

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    debugPrint("==========================================");
    debugPrint("✅ PO-C-8 RAW BASE URL     => ${_config.baseUrl}");
    debugPrint("✅ PO-C-8 FINAL BASE URL   => $_baseUrl");
    debugPrint("==========================================");

    /// Test value chaile uncomment kore test korte paro
    /// _poHeaderIdController.text = "1";
    /// _organizationIdController.text = "164";
    /// _getSerialNoController.text = "SER-001";
    /// _deliveryChallanNoController.text = "CH-001";

    _updateSystemEntryDateTime();
    _systemDateTimeTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !_isSubmitting) {
        _updateSystemEntryDateTime();
      }
    });

    _fetchUserOrgList();
  }

  String _normalizeRproBaseUrl(String rawBaseUrl) {
    var baseUrl = rawBaseUrl.trim();

    // Remove trailing slash(es)
    baseUrl = baseUrl.replaceAll(RegExp(r'/+$'), '');

    // AppConfig e already /ords/rpro thakle abar add korbe na.
    if (baseUrl.toLowerCase().endsWith('/ords/rpro')) {
      return baseUrl;
    }

    // AppConfig e shudhu host thakle /ords/rpro add korbe.
    return '$baseUrl/ords/rpro';
  }


  Future<void> _fetchUserOrgList() async {
    if (!mounted) return;

    setState(() {
      _isLoadingOrganization = true;
      _organizationError = null;
    });

    try {
      final uri = Uri.parse('$_baseUrl/batch/userorgs');

      debugPrint('==========================================');
      debugPrint('✅ USER ORGANIZATION API');
      debugPrint('✅ URL => $uri');
      debugPrint('✅ USER ID => ${loggedUser.userId}');
      debugPrint('==========================================');

      final response = await http
          .post(
        uri,
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'userid': loggedUser.userId,
        }),
      )
          .timeout(const Duration(seconds: 30));

      final body = utf8.decode(response.bodyBytes).trim();

      debugPrint('ORG API STATUS => ${response.statusCode}');
      debugPrint('ORG API RESPONSE => $body');

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          'UserOrg API failed: HTTP ${response.statusCode}',
        );
      }

      final decoded = jsonDecode(body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid organization response format');
      }

      final rawList = decoded['user_orgs'];

      if (rawList is! List) {
        throw Exception('user_orgs not found in response');
      }

      final orgs = rawList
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

      setState(() {
        _organizationList = orgs;
        _organizationError = null;
      });
    } catch (e, stackTrace) {
      debugPrint('❌ ORGANIZATION LOAD ERROR => $e');
      debugPrint('$stackTrace');

      if (!mounted) return;

      setState(() {
        _organizationList = [];
        _selectedOrganization = null;
        _organizationIdController.clear();
        _organizationError = e.toString();

        _poHeaderList = [];
        _selectedPoHeader = null;
        _poHeaderIdController.clear();
        _poHeaderError = null;
      });
    } finally {
      if (!mounted) return;

      setState(() {
        _isLoadingOrganization = false;
      });
    }
  }

  Future<void> _fetchPoHeaderList(int organizationId) async {
    if (!mounted) return;

    // The selected organization is the only source of truth. Never silently
    // substitute a sample cURL's organization ID (e.g. 183) for the user's
    // selected organization (e.g. 281).
    if (_selectedOrganization?.organizationId != organizationId) {
      debugPrint(
        'PO LIST: skipped request because selected organization changed. '
            'Requested=$organizationId, selected=${_selectedOrganization?.organizationId}',
      );
      return;
    }

    final requestSerial = ++_poRequestSerial;

    setState(() {
      _isLoadingPoHeaders = true;
      _poHeaderError = null;
      _poHeaderList = [];
      _selectedPoHeader = null;
      _poHeaderIdController.clear();
    });

    bool isCurrentRequest() =>
        mounted &&
            requestSerial == _poRequestSerial &&
            _selectedOrganization?.organizationId == organizationId;

    try {
      // Use AppConfig's active environment so PO listing, GRN loading and
      // GRN submission all talk to the same backend.
      // For the supplied cURL AppConfig must point to:
      // https://e102.ideolive.com:8020 (or .../ords/rpro).
      final uri = Uri.parse('$_baseUrl/po/Multiple_Item_GRN_List').replace(
        queryParameters: {
          'p_organization_id': organizationId.toString(),
        },
      );

      debugPrint('========== PO LIST REQUEST ==========');
      debugPrint('METHOD: DELETE');
      debugPrint('CONFIG BASE URL: ${_config.baseUrl}');
      debugPrint('NORMALIZED BASE URL: $_baseUrl');
      debugPrint('FULL REQUEST URL: $uri');
      debugPrint('SELECTED ORGANIZATION ID: $organizationId');
      debugPrint('=====================================');

      final response = await http.delete(
        uri,
        headers: const {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 30));

      if (!isCurrentRequest()) return;

      final body = utf8.decode(response.bodyBytes).trim();
      debugPrint('PO LIST HTTP STATUS: ${response.statusCode}');
      debugPrint(
        'PO LIST RESPONSE PREVIEW: '
            '${body.length > 1200 ? body.substring(0, 1200) : body}',
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          'PO API HTTP ${response.statusCode} '
              '(Org: $organizationId, Server: ${uri.authority}). '
              '${body.length > 300 ? body.substring(0, 300) : body}',
        );
      }

      if (body.isEmpty) {
        throw Exception('PO API returned an empty response for org $organizationId');
      }

      final dynamic decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid PO API response: expected JSON object');
      }

      final statusCode = MultipleItemGrnResponse._asInt(
        decoded['status_code'],
      );
      final returnStatus =
          decoded['return_status']?.toString().trim().toUpperCase() ?? '';
      final errorMessage = (decoded['error_message'] ??
          decoded['message'] ??
          decoded['error'] ??
          '')
          .toString()
          .trim();

      debugPrint('PO LIST JSON STATUS: $statusCode');
      debugPrint('PO LIST RETURN STATUS: $returnStatus');
      if (statusCode != 200 ||
          (returnStatus.isNotEmpty && returnStatus != 'S')) {
        throw Exception(
          errorMessage.isNotEmpty
              ? errorMessage
              : 'PO API returned status_code=$statusCode, '
              'return_status=$returnStatus',
        );
      }

      final rawItems = decoded['items'];
      if (rawItems is! List) {
        throw Exception('Invalid PO response: items array not found');
      }

      final poHeaders = rawItems
          .whereType<Map>()
          .map((item) => MultipleItemGrnPoHeader.fromJson(
        Map<String, dynamic>.from(item),
      ))
          .where((po) => po.poHeaderId > 0 && po.poNumber.isNotEmpty)
          .toList()
        ..sort((a, b) => a.poNumber.compareTo(b.poNumber));

      debugPrint('========== PO LIST DIAGNOSTIC ==========');
      debugPrint('REQUESTED ORG: $organizationId');
      debugPrint('HOST: ${uri.authority}');
      debugPrint('RAW PO COUNT: ${rawItems.length}');
      debugPrint('PARSED PO COUNT: ${poHeaders.length}');
      if (poHeaders.isNotEmpty) {
        debugPrint('FIRST PO: ${poHeaders.first.poNumber}');
        debugPrint('FIRST PO ID: ${poHeaders.first.poHeaderId}');
      }
      debugPrint('========================================');

      if (rawItems.isNotEmpty && poHeaders.isEmpty) {
        throw Exception(
          'PO API returned ${rawItems.length} records, but no valid '
              'po_header_id / po_number could be parsed. Check the JSON keys.',
        );
      }

      if (!isCurrentRequest()) return;
      setState(() {
        _poHeaderList = poHeaders;
        _poHeaderError = poHeaders.isEmpty
            ? 'No pending PO for organization $organizationId '
            'on ${uri.authority}. Please verify the same org ID in Postman.'
            : null;
      });
    } catch (e, stackTrace) {
      debugPrint('PO LIST ERROR: $e');
      debugPrint('$stackTrace');
      if (!isCurrentRequest()) return;
      setState(() {
        _poHeaderList = [];
        _selectedPoHeader = null;
        _poHeaderIdController.clear();
        _poHeaderError = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (isCurrentRequest()) {
        setState(() => _isLoadingPoHeaders = false);
      }
    }
  }

  @override
  void dispose() {
    _systemDateTimeTimer?.cancel();
    _poHeaderIdController.dispose();
    _organizationIdController.dispose();
    _getSerialNoController.dispose();
    _deliveryChallanNoController.dispose();
    _vatChallanNoController.dispose();
    _vehicleNumberController.dispose();
    _vehicleEntryDateController.dispose();
    _truckEntryTimeController.dispose();
    _gateSerial2Controller.dispose();
    _challanNumber2Controller.dispose();
    _searchController.dispose();
    _clearReceivedQtyControllers();
    super.dispose();
  }

  void _clearReceivedQtyControllers() {
    for (final controller in _receivedQtyControllers.values) {
      controller.dispose();
    }
    _receivedQtyControllers.clear();
  }

  void _createReceivedQtyControllers(List<MultipleItemGrnItem> items) {
    _clearReceivedQtyControllers();

    for (final item in items) {
      _receivedQtyControllers[item.poLineId] = TextEditingController(
        text: _formatNum(item.receivedQty),
      );
    }
  }

  TextEditingController _getReceivedQtyController(MultipleItemGrnItem item) {
    return _receivedQtyControllers.putIfAbsent(
      item.poLineId,
          () => TextEditingController(
        text: _formatNum(item.receivedQty),
      ),
    );
  }

  bool _isItemSelected(MultipleItemGrnItem item) {
    return _selectedPoLineIds.contains(item.poLineId);
  }

  bool get _isAllSelected {
    return _grnItems.isNotEmpty && _selectedPoLineIds.length == _grnItems.length;
  }

  void _toggleItemSelection(MultipleItemGrnItem item) {
    setState(() {
      if (_selectedPoLineIds.contains(item.poLineId)) {
        _selectedPoLineIds.remove(item.poLineId);
      } else {
        _selectedPoLineIds.add(item.poLineId);
      }
    });
  }

  void _toggleSelectAllItems() {
    setState(() {
      if (_isAllSelected) {
        _selectedPoLineIds.clear();
      } else {
        _selectedPoLineIds = _grnItems.map((item) => item.poLineId).toSet();
      }
    });
  }

  Future<void> _getMultipleItemGrn() async {
    if (!_loadFormKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    _clearReceivedQtyControllers();
    _searchController.clear();

    setState(() {
      _searchQuery = "";
      _isLoading = true;
      _errorMessage = null;
      _multipleItemGrnResponse = null;
      _grnItems = [];
      _selectedPoLineIds.clear();
    });

    try {
      final uri = Uri.parse(
        "$_baseUrl/po/Multiple_Item_GRN",
      ).replace(
        queryParameters: {
          "p_po_header_id": _poHeaderIdController.text.trim(),
          "p_organization_id": _organizationIdController.text.trim(),
        },
      );

      debugPrint("==========================================");
      debugPrint("✅ Multiple Item GRN GET API");
      debugPrint("✅ URL => $uri");
      debugPrint("==========================================");

      final response = await http.get(
        uri,
        headers: const {
          "Accept": "application/json",
        },
      ).timeout(
        const Duration(seconds: 30),
      );

      debugPrint("GET Status Code => ${response.statusCode}");
      debugPrint("GET Response Body => ${response.body}");

      if (!mounted) return;

      if (response.statusCode < 200 || response.statusCode >= 300) {
        setState(() {
          _errorMessage =
          "API Error: ${response.statusCode}\n\n"
              "URL: $uri\n\n"
              "Response: ${response.body}";
        });
        return;
      }

      dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } catch (e) {
        setState(() {
          _errorMessage =
          "Invalid JSON Response\n\n"
              "URL: $uri\n\n"
              "Response: ${response.body}";
        });
        return;
      }

      if (decoded is! Map<String, dynamic>) {
        setState(() {
          _errorMessage =
          "Invalid API response format. Expected JSON object.\n\n"
              "Response: ${response.body}";
        });
        return;
      }

      final result = MultipleItemGrnResponse.fromJson(decoded);

      if (result.statusCode == 200 &&
          result.returnStatus.toUpperCase() == "S") {
        if (result.items.isEmpty) {
          setState(() {
            _multipleItemGrnResponse = result;
            _grnItems = [];
            _selectedPoLineIds.clear();
            _errorMessage = "No item found.";
          });
        } else {
          _createReceivedQtyControllers(result.items);

          setState(() {
            _multipleItemGrnResponse = result;
            _grnItems = result.items;
            _selectedPoLineIds.clear();
            _errorMessage = null;
          });
        }
      } else {
        setState(() {
          _errorMessage =
          "No data found or invalid response.\n\n"
              "status_code: ${result.statusCode}\n"
              "return_status: ${result.returnStatus}\n\n"
              "Response: ${response.body}";
        });
      }
    } catch (e, stackTrace) {
      debugPrint("❌ Multiple Item GRN Exception => $e");
      debugPrint("$stackTrace");

      if (!mounted) return;

      setState(() {
        _errorMessage = "Something went wrong: $e";
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _submitSelectedItems() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();

    if (_selectedPoLineIds.isEmpty) {
      _showSnackBar("Minimum 1 ta item select korte hobe");
      return;
    }

    if (!_submitFormKey.currentState!.validate()) return;

    final getSerialNo = _getSerialNoController.text.trim();
    final deliveryChallanNo = _deliveryChallanNoController.text.trim();

    if (getSerialNo.isEmpty) {
      _showSnackBar("Get Serial No required");
      return;
    }

    if (deliveryChallanNo.isEmpty) {
      _showSnackBar("Delivery Challan No required");
      return;
    }

    final int? poHeaderId = int.tryParse(_poHeaderIdController.text.trim());
    final int? organizationId =
    int.tryParse(_organizationIdController.text.trim());

    if (poHeaderId == null || organizationId == null) {
      _showSnackBar("PO Header ID / Organization ID invalid");
      return;
    }

    final List<MultipleItemGrnItem> selectedItems = _grnItems
        .where((item) => _selectedPoLineIds.contains(item.poLineId))
        .toList();

    if (selectedItems.isEmpty) {
      _showSnackBar("No valid selected items found");
      return;
    }

    final List<Map<String, dynamic>> lines = [];

    for (final item in selectedItems) {
      final controller = _getReceivedQtyController(item);
      final receiveQty = num.tryParse(controller.text.trim()) ?? 0;

      if (!receiveQty.isFinite || receiveQty <= 0) {
        _showSnackBar(
          "${item.itemCode} er receive qty 0 er cheye boro dite hobe",
        );
        return;
      }

      if (receiveQty > item.openGrnQty) {
        _showSnackBar(
          "${item.itemCode} er receive qty Open GRN (${_formatNum(item.openGrnQty)}) er cheye boro hote parbe na",
        );
        return;
      }

      final requiredIds = <String, int>{
        "po_line_id": item.poLineId,
        "po_line_location_id": item.poLineLocationId,
        "po_distribution_id": item.poDistributionId,
        "inventory_item_id": item.inventoryItemId,
      };

      final invalidIds = requiredIds.entries
          .where((entry) => entry.value <= 0)
          .map((entry) => entry.key)
          .join(", ");

      if (invalidIds.isNotEmpty) {
        debugPrint("GRN invalid IDs for ${item.itemCode}: $requiredIds");
        _showSnackBar("${item.itemCode}: Invalid $invalidIds");
        return;
      }

      lines.add({
        ...requiredIds,
        "receive_qty": receiveQty,
      });
    }

    // Refresh only untouched fields; preserve user-selected date and time.
    _updateSystemEntryDateTime();

    final Map<String, dynamic> payload = {
      "po_header_id": poHeaderId,
      "organization_id": organizationId,
      "get_seril_no": getSerialNo,
      "dele_challan_no": deliveryChallanNo,
      "user_name": loggedUser.userId.toString(),
      "vat_challan_ref": _vatChallanNoController.text.trim(),
      "vehicle_info": _vehicleNumberController.text.trim(),
      "vehicle_entry_date": _vehicleEntryDateController.text.trim(),
      "truck_entry_time": _truckEntryTimeController.text.trim(),
      "gate_serial2": _gateSerial2Controller.text.trim(),
      "challen_number2": _challanNumber2Controller.text.trim(),
      "lines": lines,
    };

    debugPrint("Multiple Item GRN POST Payload:");
    debugPrint(const JsonEncoder.withIndent("  ").convert(payload));

    setState(() {
      _isSubmitting = true;
    });

    try {
      final uri = Uri.parse(
        "$_baseUrl/po/Multiple_Item_GRN",
      );

      debugPrint("✅ Multiple Item GRN POST URL => $uri");

      final response = await http
          .post(
        uri,
        headers: const {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(payload),
      )
          .timeout(
        const Duration(seconds: 30),
      );

      debugPrint("POST Status Code: ${response.statusCode}");
      debugPrint("POST Response Body: ${response.body}");
      debugPrint("+++++++++++++++++POST Body: ${jsonEncode(payload)}+++++++++++++++++++");

      if (!mounted) return;

      dynamic decodedResponse;

      try {
        decodedResponse = jsonDecode(response.body);
      } catch (_) {
        decodedResponse = response.body;
      }

      final bool isSuccess = _isPostApiSuccess(
        statusCode: response.statusCode,
        decodedResponse: decodedResponse,
      );

      setState(() {
        _isSubmitting = false;
      });

      await _showPostResponseDialog(
        isSuccess: isSuccess,
        statusCode: response.statusCode,
        decodedResponse: decodedResponse,
      );

      if (!mounted) return;

      if (isSuccess) {
        setState(() {
          _selectedPoLineIds.clear();
        });

        await _getMultipleItemGrn();
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
      });

      await _showPostResponseDialog(
        isSuccess: false,
        statusCode: 0,
        decodedResponse: "Something went wrong: $e",
      );
    }
  }

  bool _isPostApiSuccess({
    required int statusCode,
    required dynamic decodedResponse,
  }) {
    if (statusCode < 200 || statusCode >= 300) {
      return false;
    }

    if (decodedResponse is Map<String, dynamic>) {
      final int bodyStatusCode = MultipleItemGrnResponse._asInt(
        decodedResponse["status_code"],
      );

      final String returnStatus =
          decodedResponse["return_status"]?.toString().toUpperCase() ?? "";

      final String status =
          decodedResponse["status"]?.toString().toUpperCase() ?? "";

      if (bodyStatusCode != 0 &&
          bodyStatusCode != 200 &&
          bodyStatusCode != 201) {
        return false;
      }

      if (returnStatus.isNotEmpty) {
        return returnStatus == "S" || returnStatus == "SUCCESS";
      }

      if (status.isNotEmpty) {
        return status == "S" || status == "SUCCESS";
      }
    }

    return true;
  }

// String _getDialogMessage(dynamic decodedResponse) {
//   if (decodedResponse is Map<String, dynamic>) {
//     return decodedResponse["message"]?.toString() ??
//         decodedResponse["errmsg"]?.toString() ??
//         decodedResponse["error"]?.toString() ??
//         _prettyJson(decodedResponse);
//   }
//
//   return decodedResponse.toString();
// }


  String _getDialogMessage(dynamic decodedResponse) {
    if (decodedResponse is Map<String, dynamic>) {
      return decodedResponse["message"]?.toString() ??
          decodedResponse["errmsg"]?.toString() ??
          decodedResponse["error"]?.toString() ??
          _prettyJson(decodedResponse);
    }

    return decodedResponse.toString();
  }

  Widget _buildSuccessResponseContent(dynamic decodedResponse) {
    if (decodedResponse is Map<String, dynamic>) {
      final message = decodedResponse["message"]?.toString() ?? "";
      final receiptNum = decodedResponse["receipt_num"]?.toString() ?? "";
      final requestId = decodedResponse["request_id"]?.toString() ?? "";

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildDialogInfoRow("Message", message),
          const SizedBox(height: 10),
          _buildDialogInfoRow("Receipt No", receiptNum, selectable: true),
          const SizedBox(height: 10),
          _buildDialogInfoRow("Request ID", requestId),
        ],
      );
    }

    return Text(
      decodedResponse.toString(),
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }

  // Widget _buildDialogInfoRow(String title, String value) {
  //   return Row(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       SizedBox(
  //         width: 90,
  //         child: Text(
  //           "$title:",
  //           style: const TextStyle(
  //             fontSize: 13,
  //             fontWeight: FontWeight.w800,
  //             color: Colors.black87,
  //           ),
  //         ),
  //       ),
  //       Expanded(
  //         child: Text(
  //           value,
  //           style: const TextStyle(
  //             fontSize: 13,
  //             fontWeight: FontWeight.w600,
  //             color: Colors.black87,
  //           ),
  //         ),
  //       ),
  //     ],
  //   );
  // }




  Widget _buildDialogInfoRow(
      String title,
      String value, {
        bool selectable = false,
      }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            "$title:",
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
            ),
          ),
        ),

        Expanded(
          child: selectable
              ? SelectableText(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          )
              : Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }




// Future<void> _showPostResponseDialog({
//   required bool isSuccess,
//   required int statusCode,
//   required dynamic decodedResponse,
// }) async {
//   if (!mounted) return;
//
//   await showDialog<void>(
//     context: context,
//     barrierDismissible: false,
//     builder: (dialogContext) {
//       return AlertDialog(
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(14),
//         ),
//         title: Row(
//           children: [
//             Icon(
//               isSuccess ? Icons.check_circle : Icons.error,
//               color: isSuccess ? Colors.green : Colors.red,
//             ),
//             const SizedBox(width: 8),
//             Text(
//               isSuccess ? "Success" : "Failed",
//               style: TextStyle(
//                 fontWeight: FontWeight.w800,
//                 color: isSuccess ? Colors.green : Colors.red,
//               ),
//             ),
//           ],
//         ),
//         content: SingleChildScrollView(
//           child: Text(
//             "Status Code: $statusCode\n\n${_getDialogMessage(decodedResponse)}",
//             style: const TextStyle(
//               fontSize: 13,
//               fontWeight: FontWeight.w600,
//               color: Colors.black87,
//             ),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(dialogContext);
//             },
//             child: const Text(
//               "OK",
//               style: TextStyle(
//                 fontWeight: FontWeight.w800,
//               ),
//             ),
//           ),
//         ],
//       );
//     },
//   );
// }


  Future<void> _showPostResponseDialog({
    required bool isSuccess,
    required int statusCode,
    required dynamic decodedResponse,
  }) async {
    if (!mounted) return;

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
                isSuccess ? Icons.check_circle : Icons.error,
                color: isSuccess ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 8),
              Text(
                isSuccess ? "Success" : "Failed",
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: isSuccess ? Colors.green : Colors.red,
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: isSuccess
                ? _buildSuccessResponseContent(decodedResponse)
                : Text(
              "Status Code: $statusCode\n\n${_getDialogMessage(decodedResponse)}",
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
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
    required MultipleItemGrnItem item,
    required String value,
  }) {
    final controller = _getReceivedQtyController(item);

    if (value.trim().isEmpty) return;

    final inputQty = num.tryParse(value.trim());

    if (inputQty == null) return;

    if (inputQty > item.openGrnQty) {
      controller.text = _formatNum(item.openGrnQty);
      controller.selection = TextSelection.fromPosition(
        TextPosition(offset: controller.text.length),
      );

      _showSnackBar(
        "Received qty Open GRN qty (${_formatNum(item.openGrnQty)}) er cheye boro hote parbe na",
      );
    }
  }

  List<Map<String, dynamic>> getEditedReceivedQtyList() {
    return _grnItems.map((item) {
      final controller = _receivedQtyControllers[item.poLineId];
      final receivedQty = num.tryParse(controller?.text.trim() ?? "0") ?? 0;

      return {
        "po_header_id": item.poHeaderId,
        "po_number": item.poNumber,
        "organization_id": item.organizationId,
        "organization_code": item.organizationCode,
        "po_line_id": item.poLineId,
        "po_line_location_id": item.poLineLocationId,
        "po_distribution_id": item.poDistributionId,
        "inventory_item_id": item.inventoryItemId,
        "item_code": item.itemCode,
        "item_description": item.itemDescription,
        "received_qty": receivedQty,
        "open_grn_qty": item.openGrnQty,
      };
    }).toList();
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
            "PO Number: ${firstItem.poNumber}",
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Vendor: ${firstItem.vendorName}",
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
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
          // const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  "Total Items: ${_grnItems.length} | Selected: ${_selectedPoLineIds.length}",
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xff1E5AA8),
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _toggleSelectAllItems,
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

  Widget _buildInlineInfoCell(String title, String value) {
    return Expanded(
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: "$title: ",
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        softWrap: true,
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

  Widget _buildEditableReceivedQtyBox(MultipleItemGrnItem item) {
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

                if (inputQty > item.openGrnQty) {
                  return "Max ${_formatNum(item.openGrnQty)}";
                }

                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrnItemCard(MultipleItemGrnItem item) {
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
              // GestureDetector(
              //   onTap: () => _toggleItemSelection(item),
              //   child: Container(
              //     height: 36,
              //     width: 36,
              //     alignment: Alignment.center,
              //     decoration: BoxDecoration(
              //       color: selected
              //           ? const Color(0xff0D47A1)
              //           : const Color(0xff1E5AA8),
              //       borderRadius: BorderRadius.circular(8),
              //     ),
              //     child: Text(
              //       item.lineNum.toString(),
              //       style: const TextStyle(
              //         color: Colors.white,
              //         fontWeight: FontWeight.w800,
              //         fontSize: 13,
              //       ),
              //     ),
              //   ),
              // ),
              // const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: () => _toggleItemSelection(item),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.itemDescription+" - ${item.itemCode}",
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.black87,
                        ),
                      ),
                      // const SizedBox(height: 4),
                      // Text(
                      //   "Item Code: ${item.itemCode}",
                      //   style: const TextStyle(
                      //     fontSize: 12.5,
                      //     fontWeight: FontWeight.w600,
                      //     color: Colors.black54,
                      //   ),
                      // ),
                    ],
                  ),
                ),
              ),
              Checkbox(
                value: selected,
                activeColor: const Color(0xff1E5AA8),
                onChanged: (_) {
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
                title: "PO Qty",
                value: _formatNum(item.poQty),
              ),
              const SizedBox(width: 8),
              _buildEditableReceivedQtyBox(item),
              const SizedBox(width: 8),
              _buildQtyBox(
                title: "Open GRN",
                value: _formatNum(item.openGrnQty),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInlineInfoCell("UOM", item.uom),
              const SizedBox(width: 10),
              _buildInlineInfoCell("Cancelled Qty", _formatNum(item.cancelledQty)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInlineInfoCell("Current Price", _formatNum(item.currentPoPrice)),
              const SizedBox(width: 10),
              _buildInlineInfoCell("Last Price", _formatNum(item.lastPoPrice)),
            ],
          ),
        ],
      ),
    );
  }

  String _twoDigits(int value) => value.toString().padLeft(2, '0');

  void _updateSystemEntryDateTime() {
    // Use one local device timestamp for both API fields.
    final now = DateTime.now();
    final date = '${now.year.toString().padLeft(4, '0')}-'
        '${_twoDigits(now.month)}-${_twoDigits(now.day)}';
    final time = '${_twoDigits(now.hour)}:'
        '${_twoDigits(now.minute)}:${_twoDigits(now.second)}';

    if (!_vehicleEntryDateEdited &&
        _vehicleEntryDateController.text != date) {
      _vehicleEntryDateController.text = date;
    }
    if (!_truckEntryTimeEdited &&
        _truckEntryTimeController.text != time) {
      _truckEntryTimeController.text = time;
    }
  }

  Future<void> _pickVehicleEntryDate() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();
    final initialDate = DateTime.tryParse(
      _vehicleEntryDateController.text,
    ) ?? DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(initialDate.year - 100),
      lastDate: DateTime(initialDate.year + 100, 12, 31),
    );
    if (!mounted || _isSubmitting || date == null) return;

    _vehicleEntryDateEdited = true;
    _vehicleEntryDateController.text =
    '${date.year.toString().padLeft(4, '0')}-'
        '${_twoDigits(date.month)}-${_twoDigits(date.day)}';
  }

  Future<void> _pickTruckEntryTime() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();
    final now = DateTime.now();
    final parts = _truckEntryTimeController.text.split(':');
    final hour = parts.isNotEmpty ? int.tryParse(parts[0]) : null;
    final minute = parts.length > 1 ? int.tryParse(parts[1]) : null;
    final initialTime = TimeOfDay(
      hour: hour ?? now.hour,
      minute: minute ?? now.minute,
    );
    final time = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (!mounted || _isSubmitting || time == null) return;

    _truckEntryTimeEdited = true;
    _truckEntryTimeController.text =
    '${_twoDigits(time.hour)}:${_twoDigits(time.minute)}:00';
  }

  Widget _buildGrnSubmitField({
    required TextEditingController controller,
    required String label,
    required String hint,
    bool isRequired = false,
    bool readOnly = false,
    VoidCallback? onTap,
    IconData? pickerIcon,
    TextCapitalization capitalization = TextCapitalization.none,
    TextInputAction inputAction = TextInputAction.next,
  }) {
    return TextFormField(
      controller: controller,
      enabled: !_isSubmitting,
      readOnly: readOnly,
      onTap: _isSubmitting ? null : onTap,
      textInputAction: inputAction,
      textCapitalization: capitalization,
      style: const TextStyle(fontSize: 13),
      decoration: InputDecoration(
        suffixIcon: pickerIcon == null
            ? null
            : IconButton(
          onPressed: _isSubmitting ? null : onTap,
          icon: Icon(pickerIcon, size: 18),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 34, minHeight: 40),
        ),
        suffixIconConstraints: const BoxConstraints(minWidth: 34, minHeight: 40),
        labelText: isRequired ? '$label *' : label,
        labelStyle: const TextStyle(fontSize: 12),
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 11),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 14,
        ),
        filled: true,
        fillColor: const Color(0xffF7F9FC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      validator: isRequired
          ? (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Required';
        }
        return null;
      }
          : null,
    );
  }

  Widget _buildGrnSubmitRow(Widget left, Widget right) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 8),
        Expanded(child: right),
      ],
    );
  }

  Widget _buildSubmitSection() {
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
          const Text(
            "Submit Selected GRN Items",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          _buildGrnSubmitRow(
            _buildGrnSubmitField(
              controller: _getSerialNoController,
              label: 'Get Serial No',
              hint: 'SER-001',
              isRequired: true,
            ),
            _buildGrnSubmitField(
              controller: _deliveryChallanNoController,
              label: 'Delivery Challan No',
              hint: 'CH-001',
              isRequired: true,
            ),
          ),
          const SizedBox(height: 12),
          _buildGrnSubmitRow(
            _buildGrnSubmitField(
              controller: _vatChallanNoController,
              label: 'VAT Challan No',
              hint: 'VAT Challan No',
            ),
            _buildGrnSubmitField(
              controller: _vehicleNumberController,
              label: 'Vehicle Number',
              hint: 'Vehicle Number',
              capitalization: TextCapitalization.characters,
            ),
          ),
          const SizedBox(height: 12),
          _buildGrnSubmitRow(
            _buildGrnSubmitField(
              controller: _vehicleEntryDateController,
              label: 'Vehicle Entry Date',
              hint: 'YYYY-MM-DD',
              readOnly: true,
              onTap: _pickVehicleEntryDate,
              pickerIcon: Icons.calendar_today_outlined,
            ),
            _buildGrnSubmitField(
              controller: _truckEntryTimeController,
              label: 'Truck Entry Time',
              hint: 'HH:mm:ss',
              readOnly: true,
              onTap: _pickTruckEntryTime,
              pickerIcon: Icons.access_time,
            ),
          ),
          const SizedBox(height: 12),
          _buildGrnSubmitRow(
            _buildGrnSubmitField(
              controller: _gateSerial2Controller,
              label: 'Gate Serial No 2',
              hint: 'Gate Serial No 2',
            ),
            _buildGrnSubmitField(
              controller: _challanNumber2Controller,
              label: 'Challan Number 2',
              hint: 'Challan Number 2',
              inputAction: TextInputAction.done,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Selected Items: ${_selectedPoLineIds.length}",
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Color(0xff1E5AA8),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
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
    );
  }

  Widget _buildItemSearchField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: _searchController,
        textInputAction: TextInputAction.search,
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: "Search by Item Code or Description",
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
            tooltip: "Clear",
            icon: const Icon(Icons.clear),
            onPressed: () {
              _searchController.clear();
              setState(() {
                _searchQuery = "";
              });
              FocusScope.of(context).unfocus();
            },
          )
              : null,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: Colors.grey.shade300,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: Colors.grey.shade300,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xff1E5AA8),
              width: 1.5,
            ),
          ),
        ),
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
      key: _submitFormKey,
      child: Column(
        children: [
          _buildHeaderInfo(),
          _buildItemSearchField(),
          if (_filteredGrnItems.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                vertical: 30,
                horizontal: 16,
              ),
              alignment: Alignment.center,
              child: Column(
                children: [
                  Icon(
                    Icons.search_off,
                    size: 42,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "No item found",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _filteredGrnItems.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = _filteredGrnItems[index];
                return _buildGrnItemCard(item);
              },
            ),
          _buildSubmitSection(),
        ],
      ),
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
              "Multiple Item GRN",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.black87,
              ),
            ),



            const SizedBox(height: 16),

            CustomDropdownSearch<DepotModel>(
              hintText: "Select Organization",
              value: _selectedOrganization,
              enabled: !_isLoadingOrganization &&
                  _organizationList.isNotEmpty &&
                  !_isLoading,
              items: _organizationList,
              onChanged: (value) async {
                if (value == null) return;

                _clearReceivedQtyControllers();

                setState(() {
                  _selectedOrganization = value;
                  _organizationIdController.text =
                      value.organizationId.toString();

                  // Organization change hole selected PO + previous GRN data clear.
                  _poHeaderList = [];
                  _selectedPoHeader = null;
                  _poHeaderIdController.clear();
                  _poHeaderError = null;

                  _multipleItemGrnResponse = null;
                  _grnItems = [];
                  _selectedPoLineIds.clear();
                  _searchController.clear();
                  _searchQuery = "";
                  _errorMessage = null;
                });

                debugPrint('==========================================');
                debugPrint(
                  '✅ SELECTED ORG ID   => ${value.organizationId}',
                );
                debugPrint(
                  '✅ SELECTED ORG CODE => ${value.organizationCode}',
                );
                debugPrint(
                  '✅ SELECTED ORG NAME => ${value.organizationName}',
                );
                debugPrint('==========================================');

                await _fetchPoHeaderList(value.organizationId);
              },
              validator: (value) {
                if (value == null) {
                  return "Please Select Organization";
                }
                return null;
              },
            ),

            if (_isLoadingOrganization)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    SizedBox(
                      height: 14,
                      width: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 8),
                    Text(
                      "Loading organization list...",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

            if (_organizationError != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 16,
                      color: Colors.red,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        "Organization error: $_organizationError",
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.red,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: "Retry",
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 28,
                        minHeight: 28,
                      ),
                      onPressed: _isLoadingOrganization
                          ? null
                          : _fetchUserOrgList,
                      icon: const Icon(Icons.refresh, size: 18),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 18),

            CustomDropdownSearch<MultipleItemGrnPoHeader>(
              hintText: _selectedOrganization == null
                  ? "Select Organization First"
                  : "Select PO Number",
              value: _selectedPoHeader,
              enabled: _selectedOrganization != null &&
                  !_isLoadingPoHeaders &&
                  _poHeaderList.isNotEmpty &&
                  !_isLoading,
              items: _poHeaderList,
              onChanged: (value) {
                if (value == null) return;

                _clearReceivedQtyControllers();

                setState(() {
                  _selectedPoHeader = value;
                  _poHeaderIdController.text =
                      value.poHeaderId.toString();

                  // PO change hole previous loaded GRN data clear korbo.
                  _multipleItemGrnResponse = null;
                  _grnItems = [];
                  _selectedPoLineIds.clear();
                  _searchController.clear();
                  _searchQuery = "";
                  _errorMessage = null;
                });

                debugPrint('==========================================');
                debugPrint(
                  '✅ SELECTED PO HEADER ID => ${value.poHeaderId}',
                );
                debugPrint(
                  '✅ SELECTED PO NUMBER    => ${value.poNumber}',
                );
                debugPrint(
                  '✅ SELECTED SUPPLIER     => ${value.supplier}',
                );
                debugPrint('==========================================');
              },
              validator: (value) {
                if (value == null) {
                  return "Please Select PO Number";
                }
                return null;
              },
            ),

            // if (!_isLoadingPoHeaders && _poHeaderList.isNotEmpty)
            //   Padding(
            //     padding: const EdgeInsets.only(top: 6),
            //     child: Text(
            //       '${_poHeaderList.length} PO(s) found for organization '
            //           '${_selectedOrganization?.organizationId ?? ''}',
            //       style: const TextStyle(
            //         fontSize: 12,
            //         color: Color(0xff1E5AA8),
            //         fontWeight: FontWeight.w600,
            //       ),
            //     ),
            //   ),

            if (_isLoadingPoHeaders)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    SizedBox(
                      height: 14,
                      width: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 8),
                    Text(
                      "Loading PO list...",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

            if (_poHeaderError != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 16,
                      color: Colors.red,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        "PO error: $_poHeaderError",
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.red,
                        ),
                      ),
                    ),
                    if (_selectedOrganization != null)
                      IconButton(
                        tooltip: "Retry",
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 28,
                          minHeight: 28,
                        ),
                        onPressed: _isLoadingPoHeaders
                            ? null
                            : () => _fetchPoHeaderList(
                          _selectedOrganization!.organizationId,
                        ),
                        icon: const Icon(Icons.refresh, size: 18),
                      ),
                  ],
                ),
              ),

            const SizedBox(height: 14),



            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: (_isLoading ||
                    _isLoadingPoHeaders ||
                    _selectedOrganization == null ||
                    _selectedPoHeader == null)
                    ? null
                    : _getMultipleItemGrn,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff1E5AA8),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Text(
                  "Load GRN Items",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xffEEF4FF),
      appBar: CommonAppBar(appBartitle: "PO8${widget.fromName}"),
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

class MultipleItemGrnPoHeader {
  final int poHeaderId;
  final String poNumber;
  final int vendorId;
  final String supplier;

  const MultipleItemGrnPoHeader({
    required this.poHeaderId,
    required this.poNumber,
    required this.vendorId,
    required this.supplier,
  });

  factory MultipleItemGrnPoHeader.fromJson(Map<String, dynamic> json) {
    return MultipleItemGrnPoHeader(
      poHeaderId: MultipleItemGrnResponse._asInt(json['po_header_id']),
      poNumber: json['po_number']?.toString().trim() ?? '',
      vendorId: MultipleItemGrnResponse._asInt(json['vendor_id']),
      supplier: (json['Supplier'] ??
          json['supplier'] ??
          json['supplier_name'] ??
          '')
          .toString()
          .trim(),
    );
  }

  @override
  String toString() {
    if (poNumber.isNotEmpty && supplier.isNotEmpty) {
      return '$poNumber - $supplier';
    }
    if (poNumber.isNotEmpty) return poNumber;
    return poHeaderId.toString();
  }
}

class MultipleItemGrnResponse {
  final int statusCode;
  final String returnStatus;
  final List<MultipleItemGrnItem> items;

  MultipleItemGrnResponse({
    required this.statusCode,
    required this.returnStatus,
    required this.items,
  });

  factory MultipleItemGrnResponse.fromJson(Map<String, dynamic> json) {
    return MultipleItemGrnResponse(
      statusCode: _asInt(json["status_code"]),
      returnStatus: json["return_status"]?.toString() ?? "",
      items: (json["items"] as List<dynamic>? ?? [])
          .map(
            (e) => MultipleItemGrnItem.fromJson(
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

class MultipleItemGrnItem {
  final int poHeaderId;
  final String poNumber;
  final String vendorName;
  final int organizationId;
  final String organizationCode;
  final int lineNum;
  final int poLineId;
  final int poLineLocationId;
  final int poDistributionId;
  final int inventoryItemId;
  final String itemCode;
  final String itemDescription;
  final String uom;
  final num currentPoPrice;
  final num lastPoPrice;
  final num poQty;
  final num receivedQty;
  final num cancelledQty;
  final num openGrnQty;
  final String inspectionRequiredFlag;

  MultipleItemGrnItem({
    required this.poHeaderId,
    required this.poNumber,
    required this.vendorName,
    required this.organizationId,
    required this.organizationCode,
    required this.lineNum,
    required this.poLineId,
    required this.poLineLocationId,
    required this.poDistributionId,
    required this.inventoryItemId,
    required this.itemCode,
    required this.itemDescription,
    required this.uom,
    required this.currentPoPrice,
    required this.lastPoPrice,
    required this.poQty,
    required this.receivedQty,
    required this.cancelledQty,
    required this.openGrnQty,
    required this.inspectionRequiredFlag,
  });

  factory MultipleItemGrnItem.fromJson(Map<String, dynamic> json) {
    return MultipleItemGrnItem(
      poHeaderId: _asInt(json["po_header_id"]),
      poNumber: json["po_number"]?.toString() ?? "",
      vendorName: json["vendor_name"]?.toString() ?? "",
      organizationId: _asInt(json["organization_id"]),
      organizationCode: json["organization_code"]?.toString() ?? "",
      lineNum: _asInt(json["line_num"]),
      poLineId: _asInt(json["po_line_id"]),
      poLineLocationId: _asInt(json["po_line_location_id"]),
      poDistributionId: _asInt(json["po_distribution_id"]),
      inventoryItemId: _asInt(json["inventory_item_id"]),
      itemCode: json["item_code"]?.toString() ?? "",
      itemDescription: json["item_description"]?.toString() ?? "",
      uom: json["uom"]?.toString() ?? "",
      currentPoPrice: _asNum(json["current_po_price"]),
      lastPoPrice: _asNum(json["last_po_price"]),
      poQty: _asNum(json["po_qty"]),
      receivedQty: _asNum(json["received_qty"]),
      cancelledQty: _asNum(json["cancelled_qty"]),
      openGrnQty: _asNum(json["open_grn_qty"]),
      inspectionRequiredFlag:
      json["inspection_required_flag"]?.toString() ?? "",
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
