//
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
//
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
//
// class OpmC45Screen extends StatelessWidget {
//   const OpmC45Screen({super.key, required this.fromName});
//
//   static const String routeName = "OPM-C-45-SCREEN";
//   static const String routePath = "/OPM-C-45-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return _OpmC45Body(fromName: fromName);
//   }
// }
//
// class _OpmC45Body extends StatefulWidget {
//   const _OpmC45Body({required this.fromName});
//
//   final String fromName;
//
//   @override
//   State<_OpmC45Body> createState() => _OpmC45BodyState();
// }
//
// class _OpmC45BodyState extends State<_OpmC45Body> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   late final UserInfoModel loggedUser;
//
//   static const String _userRoleApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/user-role";
//
//   static const String _surveyTypeApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/survay-type";
//
//   static const String _surveyTypeFieldApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/survay-type";
//
//   static const String _lovItemPutApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/get-category";
//
//   static const String _surveyDetailSaveApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/market-list";
//
//   static const String _marketListGetApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/market-list";
//
//   // "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/survey-detail-items";
//
//   /// Jodi specific non-market survey type er under e field create korte chao,
//   /// tahole ekhane SURVEY_TYPE_ID boshao.
//   /// Empty thakle first non-market survey type auto use korbe.
//   static const String _fixedSurveyTypeId = "";
//
//   static const List<_RequiredFieldConfig> _requiredFieldConfigs = [
//     _RequiredFieldConfig(
//       key: "market_name",
//       labelName: "Market Name",
//       fieldName: "Market Name",
//       fieldType: "lov",
//       fieldApiName: "market_name",
//     ),
//     _RequiredFieldConfig(
//       key: "company_name",
//       labelName: "Company Name",
//       fieldName: "Company Name",
//       fieldType: "lov",
//       fieldApiName: "company_name",
//     ),
//     _RequiredFieldConfig(
//       key: "product_category",
//       labelName: "Product Category",
//       fieldName: "Product Category",
//       fieldType: "lov",
//       fieldApiName: "product_category",
//     ),
//     _RequiredFieldConfig(
//       key: "product_name",
//       labelName: "Product Name",
//       fieldName: "Product Name",
//       fieldType: "lov",
//       fieldApiName: "product_name",
//     ),
//     _RequiredFieldConfig(
//       key: "market_share",
//       labelName: "Market Share",
//       fieldName: "Market Share",
//       fieldType: "number",
//       fieldApiName: "market_share",
//     ),
//     _RequiredFieldConfig(
//       key: "market_size",
//       labelName: "Market Size",
//       fieldName: "Market Size",
//       fieldType: "number",
//       fieldApiName: "market_size",
//     ),
//   ];
//
//   // UI theke address field hidden rakha hoyeche.
//   // Selected market-er FULL_ADDRESS backend-er MARKET_FULL_ADDRESS column-e save hobe.
//   static const _RequiredFieldConfig _hiddenAddressNameConfig =
//   _RequiredFieldConfig(
//     key: "address_name",
//     labelName: "Address Name",
//     fieldName: "Address Name",
//     fieldType: "text",
//     fieldApiName: "address_name",
//   );
//
//   static const List<_RequiredFieldConfig> _allRequiredFieldConfigs = [
//     ..._requiredFieldConfigs,
//     _hiddenAddressNameConfig,
//   ];
//
//   final TextEditingController _marketShareController = TextEditingController();
//   final TextEditingController _marketSizeController = TextEditingController();
//   final TextEditingController _addLovItemNameController =
//   TextEditingController();
//
//   final List<_SurveyType> _surveyTypeList = [];
//   final List<_SurveyTypeField> _surveyFieldList = [];
//
//   final Map<String, _SurveyTypeField> _fieldByKey = {};
//   final Map<String, _LovItem> _selectedLovValues = {};
//
//   final List<_MarketListItem> _marketList = [];
//   final List<_SavedSurveyItem> _savedSurveyItems = [];
//   _MarketListItem? _selectedMarket;
//
//   final Set<String> _createdFieldRequestKeys = {};
//
//   String? _selectedSurveyTypeId;
//   String? _selectedSurveyTypeName;
//
//   String? _roleCode;
//   String? _roleError;
//
//   bool _isLoadingUserRole = false;
//   bool _isLoadingPage = false;
//   bool _isSaving = false;
//   bool _isAddingLovItem = false;
//   bool _isLoadingMarketList = false;
//
//   String? _pageError;
//   String? _marketListError;
//
//   String get _loggedUserId => loggedUser.userId.toString().trim();
//
//   String get _normalizedRole => (_roleCode ?? "").trim().toUpperCase();
//
//   bool get _isAdmin => _normalizedRole == "ADMIN";
//
//   bool get _isUser => _normalizedRole == "USER";
//
//   bool get _hasValidRole => _isAdmin || _isUser;
//
//   bool _ensureAdminPermission() {
//     if (_isAdmin) return true;
//
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content: Text("Only admin can add dropdown items."),
//         backgroundColor: Colors.red,
//       ),
//     );
//
//     return false;
//   }
//
//   void _assertAdminPermission() {
//     if (!_isAdmin) {
//       throw StateError("Only admin can add dropdown items.");
//     }
//   }
//
//   ButtonStyle get _positiveButtonStyle {
//     return ElevatedButton.styleFrom(
//       backgroundColor: Colors.green,
//       foregroundColor: Colors.white,
//     );
//   }
//
//   @override
//   void initState() {
//     super.initState();
//
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _refreshPageData();
//     });
//   }
//
//   @override
//   void dispose() {
//     _marketShareController.dispose();
//     _marketSizeController.dispose();
//     _addLovItemNameController.dispose();
//     super.dispose();
//   }
//
//   String _normalizeFieldKey(String value) {
//     return value
//         .trim()
//         .toLowerCase()
//         .replaceAll(RegExp(r'[^a-z0-9]'), '');
//   }
//
//   bool _isMarketSurveyType(_SurveyType surveyType) {
//     final name = _normalizeFieldKey(surveyType.surveyTypeName);
//     final description = _normalizeFieldKey(surveyType.surveyTypeDescription);
//
//     return name.contains("marketsurvey") ||
//         name.contains("marketsurvay") ||
//         description.contains("marketsurvey") ||
//         description.contains("marketsurvay");
//   }
//
//   Future<void> _refreshPageData() async {
//     await _getUserRole();
//
//     if (!mounted || !_hasValidRole) return;
//
//     await Future.wait([
//       _loadPageData(),
//       _loadMarketList(),
//     ]);
//   }
//
//   Future<void> _getUserRole() async {
//     if (_isLoadingUserRole) return;
//
//     final userId = _loggedUserId;
//
//     debugPrint("Logged User ID from Cubit: $userId");
//
//     if (userId.isEmpty || userId.toLowerCase() == "null") {
//       if (!mounted) return;
//
//       setState(() {
//         _roleCode = null;
//         _roleError = "Logged user ID not found.";
//         _isLoadingUserRole = false;
//       });
//       return;
//     }
//
//     setState(() {
//       _isLoadingUserRole = true;
//       _roleError = null;
//       _roleCode = null;
//     });
//
//     final uri = Uri.parse(_userRoleApiUrl).replace(
//       queryParameters: {
//         "P_USER_ID": userId,
//       },
//     );
//
//     try {
//       debugPrint("========== USER ROLE GET API START ==========");
//       debugPrint("GET URL: $uri");
//       debugPrint("USER ID FROM CUBIT: $userId");
//
//       final response = await http
//           .get(
//         uri,
//         headers: const {
//           "Accept": "application/json",
//         },
//       )
//           .timeout(const Duration(seconds: 30));
//
//       debugPrint("User Role Status Code: ${response.statusCode}");
//       debugPrint("User Role Response Body: ${response.body}");
//       debugPrint("========== USER ROLE GET API END ==========");
//
//       if (response.body.trim().isEmpty) {
//         throw Exception("User role API returned empty response.");
//       }
//
//       final rawDecoded = jsonDecode(response.body);
//
//       if (rawDecoded is! Map<String, dynamic>) {
//         throw Exception("Invalid user role API response format.");
//       }
//
//       final apiStatusCode =
//           rawDecoded["status_code"]?.toString().trim() ?? "";
//
//       if (response.statusCode != 200 || apiStatusCode != "200") {
//         throw Exception(
//           rawDecoded["error_message"]?.toString() ??
//               rawDecoded["message"]?.toString() ??
//               "User role load failed.",
//         );
//       }
//
//       final roleCode =
//           rawDecoded["role_code"]?.toString().trim().toUpperCase() ??
//               rawDecoded["ROLE_CODE"]?.toString().trim().toUpperCase() ??
//               "";
//
//       if (roleCode != "ADMIN" && roleCode != "USER") {
//         throw Exception("Invalid role received from API: $roleCode");
//       }
//
//       if (!mounted) return;
//
//       setState(() {
//         _roleCode = roleCode;
//         _roleError = null;
//         _isLoadingUserRole = false;
//       });
//
//       debugPrint("Logged User Role: $_roleCode");
//     } catch (e, s) {
//       debugPrint("User role API error: $e");
//       debugPrint("$s");
//
//       if (!mounted) return;
//
//       setState(() {
//         _roleCode = null;
//         _roleError = "User role load failed: $e";
//         _isLoadingUserRole = false;
//       });
//     }
//   }
//
//   Future<void> _loadPageData() async {
//     if (_isLoadingPage) return;
//
//     setState(() {
//       _isLoadingPage = true;
//       _pageError = null;
//       _surveyTypeList.clear();
//       _surveyFieldList.clear();
//       _fieldByKey.clear();
//       _selectedSurveyTypeId = null;
//       _selectedSurveyTypeName = null;
//       _selectedLovValues.clear();
//       _selectedMarket = null;
//       _marketShareController.clear();
//       _marketSizeController.clear();
//     });
//
//     try {
//       final surveyTypes = await _getSurveyTypeListFromApi();
//
//       final selectedSurveyType = _findTargetSurveyType(surveyTypes);
//
//       if (selectedSurveyType == null) {
//         throw Exception("Non-market survey type not found.");
//       }
//
//       var fields = await _getSurveyTypeFieldListFromApi(
//         surveyTypeId: selectedSurveyType.surveyTypeId,
//       );
//
//       if (_isAdmin) {
//         final fieldCreated = await _ensureRequiredFieldsExist(
//           surveyTypeId: selectedSurveyType.surveyTypeId,
//           existingFields: fields,
//         );
//
//         if (fieldCreated) {
//           fields = await _getSurveyTypeFieldListFromApi(
//             surveyTypeId: selectedSurveyType.surveyTypeId,
//           );
//         }
//       }
//
//       final mappedFields = _mapRequiredFields(fields);
//
//       final missingFields = _allRequiredFieldConfigs
//           .where((config) => !mappedFields.containsKey(config.key))
//           .map((config) => config.labelName)
//           .toList();
//
//       if (missingFields.isNotEmpty) {
//         throw Exception(
//           _isAdmin
//               ? "Required fields could not be prepared: ${missingFields.join(", ")}"
//               : "Required fields are not configured: ${missingFields.join(", ")}. Please contact admin.",
//         );
//       }
//
//       if (!mounted) return;
//
//       setState(() {
//         _surveyTypeList
//           ..clear()
//           ..addAll(surveyTypes);
//
//         _surveyFieldList
//           ..clear()
//           ..addAll(fields);
//
//         _fieldByKey
//           ..clear()
//           ..addAll(mappedFields);
//
//         _selectedSurveyTypeId = selectedSurveyType.surveyTypeId;
//         _selectedSurveyTypeName = selectedSurveyType.surveyTypeName;
//
//         _isLoadingPage = false;
//       });
//
//       debugPrint("Selected hidden Survey Type ID: $_selectedSurveyTypeId");
//       debugPrint("Selected hidden Survey Type Name: $_selectedSurveyTypeName");
//       debugPrint("Loaded required field count: ${_fieldByKey.length}");
//     } catch (e, s) {
//       debugPrint("OPM C45 page load error: $e");
//       debugPrint("$s");
//
//       if (!mounted) return;
//
//       setState(() {
//         _isLoadingPage = false;
//         _pageError = "Page data load failed: $e";
//       });
//     }
//   }
//
//   Future<void> _loadMarketList() async {
//     if (_isLoadingMarketList) return;
//
//     setState(() {
//       _isLoadingMarketList = true;
//       _marketListError = null;
//     });
//
//     try {
//       final uri = Uri.parse(_marketListGetApiUrl).replace(
//         queryParameters: {
//           "p_user_id": _loggedUserId,
//         },
//       );
//
//       debugPrint("========== MARKET LIST GET API START ==========");
//       debugPrint("GET URL: $uri");
//
//       final response = await http
//           .get(
//         uri,
//         headers: const {
//           "Accept": "application/json",
//         },
//       )
//           .timeout(const Duration(seconds: 30));
//
//       debugPrint("Market List Status Code: ${response.statusCode}");
//       debugPrint("Market List Response Body: ${response.body}");
//       debugPrint("========== MARKET LIST GET API END ==========");
//
//       if (response.statusCode != 200) {
//         throw Exception(
//           "Market list API failed. Status: ${response.statusCode}",
//         );
//       }
//
//       if (response.body.trim().isEmpty) {
//         throw Exception("Market list API returned empty response.");
//       }
//
//       final responseText = response.body.trim().toLowerCase();
//
//       if (responseText.startsWith("<!doctype html") ||
//           responseText.startsWith("<html")) {
//         throw Exception(
//           "Server returned HTML error page. Please check ORDS GET API.",
//         );
//       }
//
//       final decoded = jsonDecode(response.body);
//
//       if (decoded is! Map<String, dynamic>) {
//         throw Exception("Invalid market list API response format.");
//       }
//
//       final apiStatusCode = decoded["status_code"]?.toString();
//
//       if (apiStatusCode != "200") {
//         throw Exception(
//           decoded["error_message"]?.toString() ??
//               decoded["message"]?.toString() ??
//               "Market list load failed.",
//         );
//       }
//
//       final rawList = decoded["market_list"] ??
//           decoded["marketList"] ??
//           decoded["data"];
//
//       if (rawList is! List) {
//         throw Exception("market_list not found in API response.");
//       }
//
//       final list = rawList
//           .where((item) => item is Map)
//           .map((item) {
//         return _MarketListItem.fromJson(
//           Map<String, dynamic>.from(item as Map),
//         );
//       })
//           .where((item) => item.marketName.trim().isNotEmpty)
//           .toList();
//
//       if (!mounted) return;
//
//       setState(() {
//         _marketList
//           ..clear()
//           ..addAll(list);
//
//         if (_selectedMarket != null &&
//             !_marketList.any((item) => item.id == _selectedMarket!.id)) {
//           _selectedMarket = null;
//         }
//
//         _isLoadingMarketList = false;
//       });
//     } catch (e, s) {
//       debugPrint("Market list load error: $e");
//       debugPrint("$s");
//
//       if (!mounted) return;
//
//       setState(() {
//         _isLoadingMarketList = false;
//         _marketListError = "Market list load failed: $e";
//       });
//     }
//   }
//
//   Future<List<_SurveyType>> _getSurveyTypeListFromApi() async {
//     debugPrint("========== SURVEY TYPE GET API START ==========");
//     debugPrint("GET URL: $_surveyTypeApiUrl");
//
//     final response = await http
//         .get(
//       Uri.parse(_surveyTypeApiUrl),
//       headers: const {
//         "Accept": "application/json",
//       },
//     )
//         .timeout(const Duration(seconds: 30));
//
//     debugPrint("Survey Type Status Code: ${response.statusCode}");
//     debugPrint("Survey Type Response Body: ${response.body}");
//     debugPrint("========== SURVEY TYPE GET API END ==========");
//
//     if (response.statusCode != 200) {
//       throw Exception(
//         "Survey type API failed. Status: ${response.statusCode}",
//       );
//     }
//
//     if (response.body.trim().isEmpty) {
//       throw Exception("Survey type API returned empty response.");
//     }
//
//     final decoded = jsonDecode(response.body);
//
//     if (decoded is! Map<String, dynamic>) {
//       throw Exception("Invalid survey type API response format.");
//     }
//
//     final apiStatusCode = decoded["status_code"]?.toString();
//
//     if (apiStatusCode != "200") {
//       throw Exception(
//         decoded["error_message"]?.toString() ??
//             decoded["message"]?.toString() ??
//             "Survey type load failed.",
//       );
//     }
//
//     final rawList = decoded["survey_type_list"];
//
//     if (rawList is! List) {
//       throw Exception("survey_type_list not found in API response.");
//     }
//
//     final surveyTypes = rawList
//         .where((item) => item is Map)
//         .map((item) {
//       return _SurveyType.fromJson(
//         Map<String, dynamic>.from(item as Map),
//       );
//     })
//         .where(
//           (item) =>
//       item.surveyTypeId.trim().isNotEmpty &&
//           item.surveyTypeName.trim().isNotEmpty,
//     )
//         .where((item) => !_isMarketSurveyType(item))
//         .toList();
//
//     surveyTypes.sort(
//           (a, b) => a.surveyTypeIdAsNumber.compareTo(b.surveyTypeIdAsNumber),
//     );
//
//     return surveyTypes;
//   }
//
//   _SurveyType? _findTargetSurveyType(List<_SurveyType> surveyTypes) {
//     if (surveyTypes.isEmpty) return null;
//
//     final fixedId = _fixedSurveyTypeId.trim();
//
//     if (fixedId.isNotEmpty) {
//       for (final surveyType in surveyTypes) {
//         if (surveyType.surveyTypeId.trim() == fixedId) {
//           return surveyType;
//         }
//       }
//     }
//
//     return surveyTypes.first;
//   }
//
//   Future<List<_SurveyTypeField>> _getSurveyTypeFieldListFromApi({
//     required String surveyTypeId,
//   }) async {
//     final body = {
//       "USER_ID": _loggedUserId,
//       "SURVEY_TYPE_ID": int.tryParse(surveyTypeId) ?? surveyTypeId,
//     };
//
//     debugPrint("========== SURVEY TYPE FIELD POST API START ==========");
//     debugPrint("POST URL: $_surveyTypeFieldApiUrl");
//     debugPrint("POST Body: ${jsonEncode(body)}");
//
//     final response = await http
//         .post(
//       Uri.parse(_surveyTypeFieldApiUrl),
//       headers: const {
//         "Content-Type": "application/json",
//         "Accept": "application/json",
//       },
//       body: jsonEncode(body),
//     )
//         .timeout(const Duration(seconds: 30));
//
//     debugPrint("Survey Field Status Code: ${response.statusCode}");
//     debugPrint("Survey Field Response Body: ${response.body}");
//     debugPrint("========== SURVEY TYPE FIELD POST API END ==========");
//
//     if (response.statusCode != 200) {
//       throw Exception(
//         "Survey field API failed. Status: ${response.statusCode}",
//       );
//     }
//
//     if (response.body.trim().isEmpty) {
//       throw Exception("Survey field API returned empty response.");
//     }
//
//     final decoded = jsonDecode(response.body);
//
//     if (decoded is! Map<String, dynamic>) {
//       throw Exception("Invalid survey field API response format.");
//     }
//
//     final apiStatusCode = decoded["status_code"]?.toString();
//
//     if (apiStatusCode != "200") {
//       throw Exception(
//         decoded["error_message"]?.toString() ??
//             decoded["message"]?.toString() ??
//             "Survey field load failed.",
//       );
//     }
//
//     final rawList = decoded["survey_type_field_list"];
//
//     if (rawList is! List) {
//       throw Exception("survey_type_field_list not found in API response.");
//     }
//
//     final fields = rawList
//         .where((item) => item is Map)
//         .map((item) {
//       return _SurveyTypeField.fromJson(
//         Map<String, dynamic>.from(item as Map),
//       );
//     })
//         .where(
//           (item) =>
//       item.id.trim().isNotEmpty &&
//           item.labelName.trim().isNotEmpty &&
//           item.fieldName.trim().isNotEmpty,
//     )
//         .toList();
//
//     fields.sort((a, b) => a.sequenceNo.compareTo(b.sequenceNo));
//
//     return fields;
//   }
//
//   Future<bool> _ensureRequiredFieldsExist({
//     required String surveyTypeId,
//     required List<_SurveyTypeField> existingFields,
//   }) async {
//     bool createdAnyField = false;
//
//     for (final config in _allRequiredFieldConfigs) {
//       final existingField = _findFieldForConfig(existingFields, config);
//
//       if (existingField != null) {
//         continue;
//       }
//
//       if (_createdFieldRequestKeys.contains(config.key)) {
//         continue;
//       }
//
//       await _putSurveyTypeFieldData(
//         surveyTypeId: surveyTypeId,
//         labelName: config.labelName,
//         fieldName: config.fieldName,
//         fieldType: config.fieldType,
//         fieldApiName: config.fieldApiName,
//         active: "Y",
//       );
//
//       _createdFieldRequestKeys.add(config.key);
//       createdAnyField = true;
//
//       debugPrint(
//         "Required field created => ${config.labelName}, ${config.fieldApiName}",
//       );
//     }
//
//     return createdAnyField;
//   }
//
//   Map<String, _SurveyTypeField> _mapRequiredFields(
//       List<_SurveyTypeField> fields,
//       ) {
//     final result = <String, _SurveyTypeField>{};
//
//     for (final config in _allRequiredFieldConfigs) {
//       final field = _findFieldForConfig(fields, config);
//
//       if (field != null) {
//         result[config.key] = field;
//       }
//     }
//
//     return result;
//   }
//
//   _SurveyTypeField? _findFieldForConfig(
//       List<_SurveyTypeField> fields,
//       _RequiredFieldConfig config,
//       ) {
//     final configApiName = _normalizeFieldKey(config.fieldApiName);
//     final configLabel = _normalizeFieldKey(config.labelName);
//     final configFieldName = _normalizeFieldKey(config.fieldName);
//
//     final typeMatchedFields = fields.where((field) {
//       if (config.isLov) {
//         return field.isLov;
//       }
//
//       if (config.isNumber) {
//         return field.isNumber;
//       }
//
//       return true;
//     }).toList();
//
//     for (final field in typeMatchedFields) {
//       final fieldApiName = _normalizeFieldKey(field.fieldApiName);
//
//       if (fieldApiName.isNotEmpty && fieldApiName == configApiName) {
//         return field;
//       }
//     }
//
//     for (final field in typeMatchedFields) {
//       final labelName = _normalizeFieldKey(field.labelName);
//       final fieldName = _normalizeFieldKey(field.fieldName);
//
//       if (labelName == configLabel || fieldName == configFieldName) {
//         return field;
//       }
//     }
//
//     return null;
//   }
//
//   Future<Map<String, dynamic>> _putSurveyTypeFieldData({
//     required String surveyTypeId,
//     required String labelName,
//     required String fieldName,
//     required String fieldType,
//     required String fieldApiName,
//     required String active,
//   }) async {
//     _assertAdminPermission();
//
//     final body = {
//       "USER_ID": _loggedUserId,
//       "SURVEY_TYPE_ID": int.tryParse(surveyTypeId) ?? surveyTypeId,
//       "LABEL_NAME": labelName,
//       "FIELD_NAME": fieldName,
//       "FIELD_TYPE": fieldType,
//       "FIELD_API_NAME": fieldApiName,
//       "ACTIVE": active,
//     };
//
//     debugPrint("========== SURVEY TYPE FIELD PUT API START ==========");
//     debugPrint("PUT URL: $_surveyTypeFieldApiUrl");
//     debugPrint("PUT Body: ${jsonEncode(body)}");
//
//     final response = await http
//         .put(
//       Uri.parse(_surveyTypeFieldApiUrl),
//       headers: const {
//         "Content-Type": "application/json",
//         "Accept": "application/json",
//       },
//       body: jsonEncode(body),
//     )
//         .timeout(const Duration(seconds: 30));
//
//     debugPrint("PUT Status Code: ${response.statusCode}");
//     debugPrint("PUT Response Body: ${response.body}");
//     debugPrint("========== SURVEY TYPE FIELD PUT API END ==========");
//
//     if (response.body.trim().isEmpty) {
//       throw Exception("Server returned an empty response.");
//     }
//
//     final decoded = jsonDecode(response.body);
//
//     if (decoded is! Map<String, dynamic>) {
//       throw Exception("Invalid server response format.");
//     }
//
//     final apiStatusCode = decoded["status_code"]?.toString();
//
//     if (response.statusCode != 200 || apiStatusCode != "200") {
//       throw Exception(
//         decoded["error_message"]?.toString() ??
//             decoded["message"]?.toString() ??
//             "Survey field save failed.",
//       );
//     }
//
//     return decoded;
//   }
//
//   Future<Map<String, dynamic>> _putLovItemData({
//     required String fieldApiName,
//     required String lovItemName,
//     String active = "Y",
//   }) async {
//     _assertAdminPermission();
//
//     final body = {
//       "USER_ID": _loggedUserId,
//       "FIELD_API_NAME": fieldApiName,
//       "LOV_ITEM_NAME": lovItemName,
//       "ACTIVE": active,
//     };
//
//     debugPrint("========== LOV ITEM PUT API START ==========");
//     debugPrint("PUT URL: $_lovItemPutApiUrl");
//     debugPrint("PUT Body: ${jsonEncode(body)}");
//
//     final response = await http
//         .put(
//       Uri.parse(_lovItemPutApiUrl),
//       headers: const {
//         "Content-Type": "application/json",
//         "Accept": "application/json",
//       },
//       body: jsonEncode(body),
//     )
//         .timeout(const Duration(seconds: 30));
//
//     debugPrint("LOV ITEM PUT Status Code: ${response.statusCode}");
//     debugPrint("LOV ITEM PUT Response Body: ${response.body}");
//     debugPrint("========== LOV ITEM PUT API END ==========");
//
//     if (response.body.trim().isEmpty) {
//       throw Exception("Server returned an empty response.");
//     }
//
//     final decoded = jsonDecode(response.body);
//
//     if (decoded is! Map<String, dynamic>) {
//       throw Exception("Invalid server response format.");
//     }
//
//     final apiStatusCode = decoded["status_code"]?.toString();
//
//     if (response.statusCode != 200 || apiStatusCode != "200") {
//       throw Exception(
//         decoded["error_message"]?.toString() ??
//             decoded["message"]?.toString() ??
//             "LOV item save failed.",
//       );
//     }
//
//     return decoded;
//   }
//
//   Future<Map<String, dynamic>> _postSurveyDetailItemData({
//     required Map<String, dynamic> body,
//   }) async {
//     debugPrint("========== SURVEY DETAIL SAVE POST API START ==========");
//     debugPrint("POST URL: $_surveyDetailSaveApiUrl");
//     debugPrint("POST Body: ${const JsonEncoder.withIndent("  ").convert(body)}");
//
//     final response = await http
//         .post(
//       Uri.parse(_surveyDetailSaveApiUrl),
//       headers: const {
//         "Content-Type": "application/json",
//         "Accept": "application/json",
//       },
//       body: jsonEncode(body),
//     )
//         .timeout(const Duration(seconds: 30));
//
//     debugPrint("Survey Detail Save Status Code: ${response.statusCode}");
//     debugPrint("Survey Detail Save Response Body: ${response.body}");
//     debugPrint("========== SURVEY DETAIL SAVE POST API END ==========");
//
//     if (response.body.trim().isEmpty) {
//       throw Exception("Server returned an empty response.");
//     }
//
//     final responseText = response.body.trim().toLowerCase();
//
//     if (responseText.startsWith("<!doctype html") ||
//         responseText.startsWith("<html")) {
//       throw Exception(
//         "Server returned HTML error page. Please check ORDS PL/SQL API.",
//       );
//     }
//
//     final decoded = jsonDecode(response.body);
//
//     if (decoded is! Map<String, dynamic>) {
//       throw Exception("Invalid server response format.");
//     }
//
//     final apiStatusCode = decoded["status_code"]?.toString();
//
//     if (response.statusCode != 200 || apiStatusCode != "200") {
//       throw Exception(
//         decoded["error_message"]?.toString() ??
//             decoded["message"]?.toString() ??
//             "Survey detail save failed.",
//       );
//     }
//
//     return decoded;
//   }
//
//   _SurveyTypeField? _fieldByConfigKey(String key) {
//     return _fieldByKey[key];
//   }
//
//   _LovItem? _safeSelectedLov({
//     required String key,
//     required List<_LovItem> items,
//   }) {
//     final selectedLov = _selectedLovValues[key];
//
//     if (selectedLov == null) return null;
//
//     for (final item in items) {
//       if (item == selectedLov) {
//         return item;
//       }
//     }
//
//     return null;
//   }
//
//   _LovItem? _findLovByName({
//     required List<_LovItem> items,
//     required String lovItemName,
//   }) {
//     for (final item in items) {
//       if (item.lovItemName.trim().toLowerCase() ==
//           lovItemName.trim().toLowerCase()) {
//         return item;
//       }
//     }
//
//     return null;
//   }
//
//   bool _containsLovNameIgnoreCase(List<_LovItem> items, String value) {
//     return items.any(
//           (item) =>
//       item.lovItemName.trim().toLowerCase() ==
//           value.trim().toLowerCase(),
//     );
//   }
//
//   Future<void> _reloadFieldListForSelectedSurvey() async {
//     final surveyTypeId = _selectedSurveyTypeId;
//
//     if (surveyTypeId == null || surveyTypeId.trim().isEmpty) {
//       return;
//     }
//
//     final fields = await _getSurveyTypeFieldListFromApi(
//       surveyTypeId: surveyTypeId,
//     );
//
//     final mappedFields = _mapRequiredFields(fields);
//
//     if (!mounted) return;
//
//     setState(() {
//       _surveyFieldList
//         ..clear()
//         ..addAll(fields);
//
//       _fieldByKey
//         ..clear()
//         ..addAll(mappedFields);
//     });
//   }
//
//   Future<void> _showAddLovItemDialog({
//     required _RequiredFieldConfig config,
//     required _SurveyTypeField field,
//   }) async {
//     if (!_ensureAdminPermission()) return;
//
//     if (field.fieldApiName.trim().isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("${config.labelName} FIELD_API_NAME is empty."),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     _addLovItemNameController.clear();
//
//     final dialogFormKey = GlobalKey<FormState>();
//     bool dialogIsOpen = true;
//
//     await showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (dialogContext) {
//         return StatefulBuilder(
//           builder: (context, setDialogState) {
//             return AlertDialog(
//               title: Text("Add LOV Item - ${config.labelName}"),
//               content: Form(
//                 key: dialogFormKey,
//                 child: SingleChildScrollView(
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         "FIELD_API_NAME: ${field.fieldApiName}",
//                         style: TextStyle(
//                           color: Colors.grey.shade700,
//                           fontSize: 12,
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       TextFormField(
//                         controller: _addLovItemNameController,
//                         enabled: !_isAddingLovItem,
//                         textInputAction: TextInputAction.done,
//                         decoration: InputDecoration(
//                           labelText: "LOV Item Name",
//                           hintText: "Example: New ${config.labelName}",
//                           border: const OutlineInputBorder(),
//                           contentPadding: const EdgeInsets.symmetric(
//                             horizontal: 12,
//                             vertical: 12,
//                           ),
//                         ),
//                         validator: (value) {
//                           final text = value?.trim() ?? "";
//
//                           if (text.isEmpty) {
//                             return "LOV item name is required.";
//                           }
//
//                           if (_containsLovNameIgnoreCase(field.lovList, text)) {
//                             return "This item already exists.";
//                           }
//
//                           return null;
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: _isAddingLovItem
//                       ? null
//                       : () {
//                     dialogIsOpen = false;
//                     Navigator.pop(dialogContext);
//                   },
//                   child: const Text("Cancel"),
//                 ),
//                 ElevatedButton.icon(
//                   onPressed: _isAddingLovItem
//                       ? null
//                       : () async {
//                     if (!(dialogFormKey.currentState?.validate() ??
//                         false)) {
//                       return;
//                     }
//
//                     final lovItemName =
//                     _addLovItemNameController.text.trim();
//
//                     setState(() {
//                       _isAddingLovItem = true;
//                     });
//
//                     setDialogState(() {});
//
//                     try {
//                       final result = await _putLovItemData(
//                         fieldApiName: field.fieldApiName.trim(),
//                         lovItemName: lovItemName,
//                         active: "Y",
//                       );
//
//                       final message = result["message"]?.toString() ??
//                           "LOV item saved successfully.";
//
//                       if (!mounted) return;
//
//                       dialogIsOpen = false;
//                       Navigator.pop(dialogContext);
//
//                       await _reloadFieldListForSelectedSurvey();
//
//                       final freshField = _fieldByConfigKey(config.key);
//                       final freshLov = freshField == null
//                           ? null
//                           : _findLovByName(
//                         items: freshField.lovList,
//                         lovItemName: lovItemName,
//                       );
//
//                       if (!mounted) return;
//
//                       if (freshLov != null) {
//                         setState(() {
//                           _selectedLovValues[config.key] = freshLov;
//                         });
//                       }
//
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(
//                           content: Text(message),
//                           backgroundColor: Colors.green,
//                         ),
//                       );
//                     } catch (e, s) {
//                       debugPrint("Add LOV item error: $e");
//                       debugPrint("$s");
//
//                       if (!mounted) return;
//
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(
//                           content: Text("LOV item add failed: $e"),
//                           backgroundColor: Colors.red,
//                         ),
//                       );
//                     } finally {
//                       if (mounted) {
//                         setState(() {
//                           _isAddingLovItem = false;
//                         });
//                       }
//
//                       if (dialogIsOpen) {
//                         setDialogState(() {});
//                       }
//                     }
//                   },
//                   icon: _isAddingLovItem
//                       ? const SizedBox(
//                     height: 18,
//                     width: 18,
//                     child: CircularProgressIndicator(
//                       strokeWidth: 2,
//                       color: Colors.white,
//                     ),
//                   )
//                       : const Icon(Icons.add),
//                   label: Text(_isAddingLovItem ? "Adding..." : "Add"),
//                   style: _positiveButtonStyle,
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }
//
//   String _getSelectedMarketAddress() {
//     return _selectedMarket?.fullAddress.trim() ?? "";
//   }
//
//   Map<String, dynamic> _buildFieldValueMap({
//     required _RequiredFieldConfig config,
//     required _SurveyTypeField? field,
//     required String value,
//     _LovItem? selectedLov,
//   }) {
//     return {
//       "ID": field?.id ?? "",
//       "SURVEY_TYPE_ID": field?.surveyTypeId ?? _selectedSurveyTypeId ?? "",
//       "SEQN_NO": field?.sequenceNo ?? "",
//       "LABEL_NAME": field?.labelName ?? config.labelName,
//       "FIELD_NAME": field?.fieldName ?? config.fieldName,
//       "FIELD_TYPE": field?.fieldType ?? config.fieldType,
//       "FIELD_API_NAME": field?.fieldApiName ?? config.fieldApiName,
//       "VALUE": value,
//       if (config.isLov) ...{
//         "LOV_ID": selectedLov?.lovId ?? "",
//         "LOV_ITEM_NO": selectedLov?.lovItemNo ?? "",
//         "LOV_ITEM_NAME": selectedLov?.lovItemName ?? "",
//       },
//     };
//   }
//
//   _SurveyTypeField? _findHiddenAddressNameField() {
//     final mappedField = _fieldByConfigKey(_hiddenAddressNameConfig.key);
//
//     if (mappedField != null) {
//       return mappedField;
//     }
//
//     return _findFieldForConfig(
//       _surveyFieldList,
//       _hiddenAddressNameConfig,
//     );
//   }
//
//   String _getSelectedLovItemNameByKey(String key) {
//     if (key == "market_name") {
//       return _selectedMarket?.marketName.trim() ?? "";
//     }
//
//     return _selectedLovValues[key]?.lovItemName.trim() ?? "";
//   }
//
//   Map<String, dynamic> _buildDirectSaveFields() {
//     final marketId = _selectedMarket?.id.trim() ?? "";
//     final marketName = _getSelectedLovItemNameByKey("market_name");
//     final companyName = _getSelectedLovItemNameByKey("company_name");
//     final productCategory =
//     _getSelectedLovItemNameByKey("product_category");
//     final productName = _getSelectedLovItemNameByKey("product_name");
//     final marketAddress = _getSelectedMarketAddress();
//     final marketShare = _marketShareController.text.trim();
//     final marketSize = _marketSizeController.text.trim();
//
//     return {
//       // Different ORDS handlers sometimes read different naming styles.
//       // Extra JSON keys are ignored by APEX_JSON when not used.
//       "MARKET_ID": marketId,
//       "marketId": marketId,
//       "marketID": marketId,
//       "market_id": marketId,
//       "marketid": marketId,
//       "P_MARKET_ID": marketId,
//       "p_market_id": marketId,
//       "Market ID": marketId,
//       "MARKET_NAME": marketName,
//       "marketName": marketName,
//       "market_name": marketName,
//       "COMPANY_NAME": companyName,
//       "companyName": companyName,
//       "company_name": companyName,
//       "PRODUCT_CATEGORY": productCategory,
//       "productCategory": productCategory,
//       "product_category": productCategory,
//       "PRODUCT_NAME": productName,
//       "productName": productName,
//       "product_name": productName,
//       // Selected market-er actual FULL_ADDRESS MARKET_FULL_ADDRESS alias-e pathano hocche.
//       "ADDRESS_NAME": marketAddress,
//       "addressName": marketAddress,
//       "address_name": marketAddress,
//       "Address Name": marketAddress,
//       "MARKET_FULL_ADDRESS": marketAddress,
//       "marketFullAddress": marketAddress,
//       "market_full_address": marketAddress,
//       "FULL_ADDRESS": marketAddress,
//       "fullAddress": marketAddress,
//       "full_address": marketAddress,
//       "MARKET_ADDRESS": marketAddress,
//       "marketAddress": marketAddress,
//       "market_address": marketAddress,
//       "LATITUDE": _selectedMarket?.latitude ?? "",
//       "latitude": _selectedMarket?.latitude ?? "",
//       "LONGITUDE": _selectedMarket?.longitude ?? "",
//       "longitude": _selectedMarket?.longitude ?? "",
//       "DISTRICT_NAME": _selectedMarket?.districtName ?? "",
//       "districtName": _selectedMarket?.districtName ?? "",
//       "THANA_NAME": _selectedMarket?.thanaName ?? "",
//       "thanaName": _selectedMarket?.thanaName ?? "",
//       "SALES_ZONE": _selectedMarket?.salesZone ?? "",
//       "salesZone": _selectedMarket?.salesZone ?? "",
//       "MARKET_SHARE": marketShare,
//       "marketShare": marketShare,
//       "market_share": marketShare,
//       "MARKET_SIZE": marketSize,
//       "marketSize": marketSize,
//       "market_size": marketSize,
//     };
//   }
//
//   List<Map<String, dynamic>> _buildFieldValues() {
//     final values = _requiredFieldConfigs.map((config) {
//       final field = _fieldByConfigKey(config.key);
//       _LovItem? selectedLov = _selectedLovValues[config.key];
//
//       String value = "";
//
//       if (config.key == "market_name") {
//         final marketId = _selectedMarket?.id.trim() ?? "";
//         final marketName = _selectedMarket?.marketName.trim() ?? "";
//         value = marketName;
//
//         // Market Name এখন APPS.OPM392_SURVEY_MASTER table থেকে আসে, LOV table থেকে না।
//         // কিন্তু পুরোনো save API যদি FIELD_VALUES এর LOV_ID/LOV_ITEM_NO থেকে MARKET_ID পড়ে,
//         // তাহলে MARKET_ID null হবে। তাই selected market id কে LOV_ID/LOV_ITEM_NO হিসেবেও পাঠানো হচ্ছে।
//         if (marketId.isNotEmpty || marketName.isNotEmpty) {
//           selectedLov = _LovItem(
//             lovId: marketId,
//             fieldApiName: "market_name",
//             lovItemNo: marketId,
//             lovItemName: marketName,
//             active: "Y",
//           );
//         }
//       } else if (config.key == "market_share") {
//         value = _marketShareController.text.trim();
//       } else if (config.key == "market_size") {
//         value = _marketSizeController.text.trim();
//       } else {
//         value = selectedLov?.lovItemName.trim() ?? "";
//       }
//
//       final map = _buildFieldValueMap(
//         config: config,
//         field: field,
//         value: value,
//         selectedLov: selectedLov,
//       );
//
//       if (config.key == "market_name") {
//         final marketId = _selectedMarket?.id.trim() ?? "";
//         map["MARKET_ID"] = marketId;
//         map["marketId"] = marketId;
//         map["market_id"] = marketId;
//       }
//
//       return map;
//     }).toList();
//
//     // Address field UI theke hidden, kintu backend-er MARKET_FULL_ADDRESS column-er jonno
//     // selected market-er actual FULL_ADDRESS pathano hocche.
//     final addressNameValue = _getSelectedMarketAddress();
//     final addressField = _findHiddenAddressNameField();
//
//     values.add(
//       _buildFieldValueMap(
//         config: _hiddenAddressNameConfig,
//         field: addressField,
//         value: addressNameValue,
//       ),
//     );
//
//     return values;
//   }
//
//   Future<void> _saveData() async {
//     if (_isSaving) return;
//
//     if (!_hasValidRole) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text(
//             "Only an active ADMIN or USER can save survey data.",
//           ),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     if (!(_formKey.currentState?.validate() ?? false)) {
//       return;
//     }
//
//     if (_selectedMarket == null || _selectedMarket!.id.trim().isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text(
//             "Market ID not found. Please reload and select market again.",
//           ),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     if (_getSelectedMarketAddress().isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text(
//             "Selected market address not found. Please update/reload the market and try again.",
//           ),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     // Form clear হওয়ার আগে selected data snapshot করে রাখা হচ্ছে।
//     final savedItemSnapshot = _SavedSurveyItem(
//       entryId: "",
//       marketId: _selectedMarket?.id.trim() ?? "",
//       marketName: _selectedMarket?.marketName.trim() ?? "",
//       marketAddress: _getSelectedMarketAddress(),
//       companyName:
//       _selectedLovValues["company_name"]?.lovItemName.trim() ?? "",
//       productCategory:
//       _selectedLovValues["product_category"]?.lovItemName.trim() ?? "",
//       productName:
//       _selectedLovValues["product_name"]?.lovItemName.trim() ?? "",
//       marketSize: _marketSizeController.text.trim(),
//       marketShare: _marketShareController.text.trim(),
//       savedAt: DateTime.now(),
//     );
//
//     setState(() {
//       _isSaving = true;
//     });
//
//     try {
//       FocusScope.of(context).unfocus();
//
//       final directFields = _buildDirectSaveFields();
//
//       final body = {
//         "SURVEY_TYPE_ID": _selectedSurveyTypeId ?? "",
//         "SURVEY_TYPE_NAME": _selectedSurveyTypeName ?? "",
//         "USER_ID": _loggedUserId,
//         "CREATED_BY": _loggedUserId,
//         ...directFields,
//         "FIELD_VALUES": _buildFieldValues(),
//       };
//
//       final result = await _postSurveyDetailItemData(body: body);
//
//       if (!mounted) return;
//
//       final message = result["message"]?.toString() ??
//           "Survey detail item saved successfully.";
//       final entryId = result["entry_id"]?.toString() ?? "";
//
//       // API সফল হলে সর্বশেষ saved item list-এর উপরে দেখাবে।
//       setState(() {
//         _savedSurveyItems.insert(
//           0,
//           savedItemSnapshot.copyWith(entryId: entryId),
//         );
//       });
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             entryId.isEmpty ? message : "$message Entry ID: $entryId",
//           ),
//           backgroundColor: Colors.green,
//         ),
//       );
//
//       _clearAfterSuccessfulSave();
//     } catch (e, s) {
//       debugPrint("Save error: $e");
//       debugPrint("$s");
//
//       if (!mounted) return;
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Save failed: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isSaving = false;
//         });
//       }
//     }
//   }
//
//   /// Save সফল হওয়ার পরে শুধু নতুন entry-র পরিবর্তনশীল field clear হবে।
//   /// Selected Market এবং Market Size অপরিবর্তিত থাকবে।
//   void _clearAfterSuccessfulSave() {
//     setState(() {
//       _selectedLovValues.clear();
//       _marketShareController.clear();
//     });
//
//     FocusScope.of(context).unfocus();
//   }
//
//   /// Clear button চাপলে সম্পূর্ণ form reset হবে।
//   void _clearForm() {
//     setState(() {
//       _selectedLovValues.clear();
//       _selectedMarket = null;
//       _marketShareController.clear();
//       _marketSizeController.clear();
//     });
//
//     FocusScope.of(context).unfocus();
//     _formKey.currentState?.reset();
//   }
//
//   bool get _isPageBusy {
//     return _isLoadingUserRole ||
//         _isLoadingPage ||
//         _isSaving ||
//         _isAddingLovItem;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       appBar: CommonAppBar(appBartitle: "opm45${widget.fromName}"),
//       body: SafeArea(
//         child: RefreshIndicator(
//           onRefresh: _refreshPageData,
//           child: Form(
//             key: _formKey,
//             child: ListView(
//               physics: const AlwaysScrollableScrollPhysics(),
//               padding: const EdgeInsets.all(16),
//               keyboardDismissBehavior:
//               ScrollViewKeyboardDismissBehavior.onDrag,
//               children: [
//                 _buildRoleStatusCard(),
//                 const SizedBox(height: 16),
//                 if (_hasValidRole) ...[
//                   const Text(
//                     "Market Information",
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                   const SizedBox(height: 18),
//                   if (_isLoadingPage) ...[
//                     const LinearProgressIndicator(),
//                     const SizedBox(height: 12),
//                   ],
//                   if (_pageError != null) ...[
//                     _buildErrorCard(
//                       message: _pageError!,
//                       onRetry: _loadPageData,
//                     ),
//                     const SizedBox(height: 12),
//                   ],
//                   _buildMarketNameDropdown(),
//                   const SizedBox(height: 14),
//                   _buildNumberField(
//                     config: _requiredFieldConfigs[5],
//                     controller: _marketSizeController,
//                   ),
//                   const SizedBox(height: 14),
//                   _buildLovField(_requiredFieldConfigs[1]),
//                   const SizedBox(height: 14),
//                   _buildLovField(_requiredFieldConfigs[2]),
//                   const SizedBox(height: 14),
//                   _buildLovField(_requiredFieldConfigs[3]),
//                   const SizedBox(height: 14),
//                   _buildNumberField(
//                     config: _requiredFieldConfigs[4],
//                     controller: _marketShareController,
//                   ),
//                   const SizedBox(height: 24),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: OutlinedButton.icon(
//                           onPressed: _isPageBusy ? null : _clearForm,
//                           icon: const Icon(Icons.clear),
//                           label: const Text("Clear"),
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: ElevatedButton.icon(
//                           onPressed:
//                           (_isPageBusy || _pageError != null)
//                               ? null
//                               : _saveData,
//                           icon:
//                           _isSaving
//                               ? const SizedBox(
//                             height: 18,
//                             width: 18,
//                             child: CircularProgressIndicator(
//                               strokeWidth: 2,
//                               color: Colors.white,
//                             ),
//                           )
//                               : const Icon(Icons.save),
//                           label: Text(_isSaving ? "Saving..." : "Save"),
//                           style: _positiveButtonStyle,
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 24),
//                   _buildSavedSurveyList(),
//                 ] else if (!_isLoadingUserRole) ...[
//                   Card(
//                     color: Colors.red.shade50,
//                     child: Padding(
//                       padding: const EdgeInsets.all(16),
//                       child: Text(
//                         _roleError ??
//                             "No valid ADMIN or USER role found for this account.",
//                         style: TextStyle(
//                           color: Colors.red.shade800,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSavedSurveyList() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             const Expanded(
//               child: Text(
//                 "Added Items",
//                 style: TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//             ),
//             Container(
//               padding: const EdgeInsets.symmetric(
//                 horizontal: 10,
//                 vertical: 5,
//               ),
//               decoration: BoxDecoration(
//                 color: Colors.green.shade100,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Text(
//                 "${_savedSurveyItems.length}",
//                 style: TextStyle(
//                   color: Colors.green.shade800,
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 12),
//         if (_savedSurveyItems.isEmpty)
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(18),
//             decoration: BoxDecoration(
//               color: Colors.grey.shade100,
//               borderRadius: BorderRadius.circular(10),
//               border: Border.all(color: Colors.grey.shade300),
//             ),
//             child: const Column(
//               children: [
//                 Icon(
//                   Icons.inbox_outlined,
//                   size: 38,
//                   color: Colors.grey,
//                 ),
//                 SizedBox(height: 8),
//                 Text(
//                   "No item added yet",
//                   style: TextStyle(
//                     fontWeight: FontWeight.w600,
//                     color: Colors.grey,
//                   ),
//                 ),
//                 SizedBox(height: 4),
//                 Text(
//                   "Successfully saved items will appear here.",
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: Colors.grey,
//                   ),
//                 ),
//               ],
//             ),
//           )
//         else
//           ListView.separated(
//             itemCount: _savedSurveyItems.length,
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             separatorBuilder: (_, __) => const SizedBox(height: 10),
//             itemBuilder: (context, index) {
//               return _buildSavedSurveyCard(
//                 item: _savedSurveyItems[index],
//                 index: index,
//               );
//             },
//           ),
//       ],
//     );
//   }
//
//   Widget _buildSavedSurveyCard({
//     required _SavedSurveyItem item,
//     required int index,
//   }) {
//     return Card(
//       margin: EdgeInsets.zero,
//       elevation: 1.5,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//         side: BorderSide(color: Colors.green.shade200),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(14),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 CircleAvatar(
//                   radius: 18,
//                   backgroundColor: Colors.green.shade100,
//                   child: Text(
//                     "${_savedSurveyItems.length - index}",
//                     style: TextStyle(
//                       color: Colors.green.shade800,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         item.productName.isEmpty
//                             ? "Unnamed Product"
//                             : item.productName,
//                         style: const TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w700,
//                         ),
//                       ),
//                       const SizedBox(height: 2),
//                       Text(
//                         item.companyName.isEmpty
//                             ? "Company not available"
//                             : item.companyName,
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: Colors.grey.shade700,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 8,
//                     vertical: 4,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.green.shade50,
//                     borderRadius: BorderRadius.circular(6),
//                   ),
//                   child: Text(
//                     "Saved",
//                     style: TextStyle(
//                       color: Colors.green.shade800,
//                       fontSize: 11,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const Divider(height: 24),
//             _buildSavedItemRow(
//               icon: Icons.store_outlined,
//               label: "Market",
//               value: item.marketName,
//             ),
//             _buildSavedItemRow(
//               icon: Icons.category_outlined,
//               label: "Category",
//               value: item.productCategory,
//             ),
//             _buildSavedItemRow(
//               icon: Icons.inventory_2_outlined,
//               label: "Product",
//               value: item.productName,
//             ),
//             _buildSavedItemRow(
//               icon: Icons.straighten_outlined,
//               label: "Market Size",
//               value: item.marketSize,
//             ),
//             _buildSavedItemRow(
//               icon: Icons.percent,
//               label: "Market Share",
//               value: item.marketShare,
//             ),
//             if (item.marketAddress.isNotEmpty)
//               _buildSavedItemRow(
//                 icon: Icons.location_on_outlined,
//                 label: "Address",
//                 value: item.marketAddress,
//               ),
//             if (item.entryId.isNotEmpty)
//               _buildSavedItemRow(
//                 icon: Icons.tag,
//                 label: "Entry ID",
//                 value: item.entryId,
//               ),
//             _buildSavedItemRow(
//               icon: Icons.access_time,
//               label: "Saved Time",
//               value: _formatSavedTime(item.savedAt),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSavedItemRow({
//     required IconData icon,
//     required String label,
//     required String value,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 8),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(icon, size: 17, color: Colors.grey.shade700),
//           const SizedBox(width: 8),
//           SizedBox(
//             width: 92,
//             child: Text(
//               label,
//               style: TextStyle(
//                 fontSize: 12,
//                 color: Colors.grey.shade700,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//           const SizedBox(width: 6),
//           Expanded(
//             child: Text(
//               value.trim().isEmpty ? "N/A" : value.trim(),
//               style: const TextStyle(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   String _formatSavedTime(DateTime dateTime) {
//     String twoDigits(int value) => value.toString().padLeft(2, "0");
//
//     return "${twoDigits(dateTime.day)}-${twoDigits(dateTime.month)}-"
//         "${dateTime.year} ${twoDigits(dateTime.hour)}:"
//         "${twoDigits(dateTime.minute)}:${twoDigits(dateTime.second)}";
//   }
//
//   Widget _buildRoleStatusCard() {
//     if (_isLoadingUserRole) {
//       return const Card(
//         child: Padding(
//           padding: EdgeInsets.all(14),
//           child: Row(
//             children: [
//               SizedBox(
//                 height: 20,
//                 width: 20,
//                 child: CircularProgressIndicator(strokeWidth: 2),
//               ),
//               SizedBox(width: 12),
//               Expanded(child: Text("User permission loading...")),
//             ],
//           ),
//         ),
//       );
//     }
//
//     if (_roleError != null || !_hasValidRole) {
//       return Card(
//         color: Colors.red.shade50,
//         child: Padding(
//           padding: const EdgeInsets.all(14),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Icon(Icons.lock_outline, color: Colors.red.shade700),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: Text(
//                       _roleError ?? "No valid role found.",
//                       style: TextStyle(
//                         color: Colors.red.shade800,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 10),
//               OutlinedButton.icon(
//                 onPressed:
//                 _isLoadingUserRole ? null : _refreshPageData,
//                 icon: const Icon(Icons.refresh),
//                 label: const Text("Retry Permission"),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//
//     return Card(
//       color: _isAdmin ? Colors.green.shade50 : Colors.blue.shade50,
//       child: ListTile(
//         leading: Icon(
//           _isAdmin ? Icons.admin_panel_settings : Icons.person_outline,
//           color:
//           _isAdmin ? Colors.green.shade700 : Colors.blue.shade700,
//         ),
//         title: Text("Role: $_normalizedRole"),
//         subtitle: Text(
//           _isAdmin
//               ? "You can enter/save data and add dropdown items."
//               : "You can enter and save data. Dropdown item management is admin-only.",
//         ),
//       ),
//     );
//   }
//
//   Widget _buildMarketNameDropdown() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.stretch,
//       children: [
//         DropdownButtonFormField<_MarketListItem>(
//           value: _selectedMarket,
//           isExpanded: true,
//           decoration: InputDecoration(
//             labelText: "Market Name",
//             hintText: _isLoadingMarketList
//                 ? "Market loading..."
//                 : _marketList.isEmpty
//                 ? "No market found"
//                 : "Select Market Name",
//             border: const OutlineInputBorder(),
//             contentPadding: const EdgeInsets.symmetric(
//               horizontal: 12,
//               vertical: 12,
//             ),
//             suffixIcon: _isLoadingMarketList
//                 ? const Padding(
//               padding: EdgeInsets.all(14),
//               child: SizedBox(
//                 height: 18,
//                 width: 18,
//                 child: CircularProgressIndicator(strokeWidth: 2),
//               ),
//             )
//                 : IconButton(
//               tooltip: "Reload Market List",
//               icon: const Icon(Icons.refresh),
//               onPressed: _loadMarketList,
//             ),
//           ),
//           items: _marketList.map((market) {
//             return DropdownMenuItem<_MarketListItem>(
//               value: market,
//               child: Text(
//                 market.marketName,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             );
//           }).toList(),
//           onChanged: (_isPageBusy || _isLoadingMarketList || _marketList.isEmpty)
//               ? null
//               : (value) {
//             if (value == null) return;
//
//             setState(() {
//               _selectedMarket = value;
//             });
//
//             debugPrint(
//               "Selected Market => "
//                   "ID: ${value.id}, "
//                   "MARKET_NAME: ${value.marketName}, "
//                   "SALES_ZONE: ${value.salesZone}",
//             );
//           },
//           validator: (value) {
//             if (_isLoadingMarketList) {
//               return "Market list is loading. Please wait.";
//             }
//
//             if (_marketListError != null) {
//               return "Market list load failed. Please reload.";
//             }
//
//             if (value == null) {
//               return "Market Name is required.";
//             }
//
//             if (value.id.trim().isEmpty) {
//               return "Market ID not found. Please reload market list.";
//             }
//
//             return null;
//           },
//         ),
//         if (_marketListError != null) ...[
//           const SizedBox(height: 8),
//           _buildErrorCard(
//             message: _marketListError!,
//             onRetry: _loadMarketList,
//           ),
//         ],
//         // if (_selectedMarket != null) ...[
//         //   const SizedBox(height: 8),
//         //   _buildSelectedMarketInfo(_selectedMarket!),
//         // ],
//       ],
//     );
//   }
//
//   // Widget _buildSelectedMarketInfo(_MarketListItem market) {
//   //   return Container(
//   //     padding: const EdgeInsets.all(12),
//   //     decoration: BoxDecoration(
//   //       color: Colors.green.shade50,
//   //       borderRadius: BorderRadius.circular(8),
//   //       border: Border.all(color: Colors.green.shade200),
//   //     ),
//   //     child: Column(
//   //       crossAxisAlignment: CrossAxisAlignment.start,
//   //       children: [
//   //         _buildInfoRow(
//   //           label: "Market ID",
//   //           value: market.id,
//   //         ),
//   //         _buildInfoRow(
//   //           label: "Address",
//   //           value: market.fullAddress,
//   //         ),
//   //         _buildInfoRow(
//   //           label: "District",
//   //           value: market.districtName,
//   //         ),
//   //         _buildInfoRow(
//   //           label: "Thana",
//   //           value: market.thanaName,
//   //         ),
//   //         _buildInfoRow(
//   //           label: "Sales Zone",
//   //           value: market.salesZone,
//   //         ),
//   //       ],
//   //     ),
//   //   );
//   // }
//
//   Widget _buildInfoRow({
//     required String label,
//     required String value,
//   }) {
//     final displayValue = value.trim().isEmpty ? "N/A" : value.trim();
//
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 4),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 82,
//             child: Text(
//               label,
//               style: const TextStyle(
//                 fontWeight: FontWeight.w600,
//                 fontSize: 12,
//               ),
//             ),
//           ),
//           const SizedBox(width: 6),
//           Expanded(
//             child: Text(
//               displayValue,
//               style: const TextStyle(fontSize: 12),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildErrorCard({
//     required String message,
//     required VoidCallback onRetry,
//   }) {
//     return Card(
//       color: Colors.red.shade50,
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Icon(Icons.error_outline, color: Colors.red.shade700),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: Text(
//                     message,
//                     style: TextStyle(
//                       color: Colors.red.shade800,
//                       fontSize: 12,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Align(
//               alignment: Alignment.centerRight,
//               child: OutlinedButton.icon(
//                 onPressed: onRetry,
//                 icon: const Icon(Icons.refresh),
//                 label: const Text("Retry"),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildLovField(_RequiredFieldConfig config) {
//     final field = _fieldByConfigKey(config.key);
//     final items = field?.lovList ?? <_LovItem>[];
//     final selectedValue = _safeSelectedLov(
//       key: config.key,
//       items: items,
//     );
//     final selectedValueKey = selectedValue == null
//         ? "empty"
//         : "${selectedValue.lovId}_${selectedValue.lovItemNo}";
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.stretch,
//       children: [
//         DropdownButtonFormField<_LovItem>(
//           key: ValueKey<String>(
//             "lov_${config.key}_$selectedValueKey",
//           ),
//           value: selectedValue,
//           isExpanded: true,
//           decoration: InputDecoration(
//             labelText: config.labelName,
//             hintText: items.isEmpty
//                 ? "No LOV item found"
//                 : "Select ${config.labelName}",
//             border: const OutlineInputBorder(),
//             contentPadding: const EdgeInsets.symmetric(
//               horizontal: 12,
//               vertical: 12,
//             ),
//           ),
//           items: items.map((lov) {
//             return DropdownMenuItem<_LovItem>(
//               value: lov,
//               child: Text(
//                 lov.lovItemName,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             );
//           }).toList(),
//           onChanged: (_isPageBusy || items.isEmpty)
//               ? null
//               : (value) {
//             if (value == null) return;
//
//             setState(() {
//               _selectedLovValues[config.key] = value;
//             });
//
//             debugPrint(
//               "Selected LOV => "
//                   "Field: ${config.labelName}, "
//                   "FIELD_API_NAME: ${field?.fieldApiName ?? config.fieldApiName}, "
//                   "LOV_ID: ${value.lovId}, "
//                   "LOV_ITEM_NO: ${value.lovItemNo}, "
//                   "LOV_ITEM_NAME: ${value.lovItemName}",
//             );
//           },
//           validator: (value) {
//             if (field == null) {
//               return "${config.labelName} field not ready.";
//             }
//
//             if (value == null) {
//               return "${config.labelName} is required.";
//             }
//
//             return null;
//           },
//         ),
//         if (_isAdmin) ...[
//           const SizedBox(height: 8),
//           Align(
//             alignment: Alignment.centerRight,
//             child: OutlinedButton.icon(
//               onPressed:
//               (_isPageBusy || field == null)
//                   ? null
//                   : () => _showAddLovItemDialog(
//                 config: config,
//                 field: field,
//               ),
//               icon:
//               _isAddingLovItem
//                   ? const SizedBox(
//                 height: 16,
//                 width: 16,
//                 child: CircularProgressIndicator(strokeWidth: 2),
//               )
//                   : const Icon(Icons.add),
//               label: Text(
//                 _isAddingLovItem ? "Adding LOV..." : "Add LOV Item",
//               ),
//             ),
//           ),
//         ],
//       ],
//     );
//   }
//
//   Widget _buildNumberField({
//     required _RequiredFieldConfig config,
//     required TextEditingController controller,
//   }) {
//     return TextFormField(
//       controller: controller,
//       enabled: !_isPageBusy,
//       keyboardType: const TextInputType.numberWithOptions(decimal: true),
//       textInputAction: TextInputAction.next,
//       decoration: InputDecoration(
//         labelText: config.labelName,
//         hintText: "Enter ${config.labelName}",
//         border: const OutlineInputBorder(),
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 12,
//           vertical: 12,
//         ),
//       ),
//       validator: (value) {
//         final text = value?.trim() ?? "";
//
//         if (text.isEmpty) {
//           return "${config.labelName} is required.";
//         }
//
//         final number = double.tryParse(text.replaceAll(",", ""));
//
//         if (number == null) {
//           return "Enter valid number.";
//         }
//
//         return null;
//       },
//     );
//   }
// }
//
// class _MarketListItem {
//   final String id;
//   final String userId;
//   final String marketName;
//   final String fullAddress;
//   final String latitude;
//   final String longitude;
//   final String districtName;
//   final String thanaName;
//   final String inactive;
//   final String inactiveId;
//   final String salesZone;
//   final String salesZoneId;
//   final String createdBy;
//   final String createdAt;
//   final String status;
//
//   const _MarketListItem({
//     required this.id,
//     required this.userId,
//     required this.marketName,
//     required this.fullAddress,
//     required this.latitude,
//     required this.longitude,
//     required this.districtName,
//     required this.thanaName,
//     required this.inactive,
//     required this.inactiveId,
//     required this.salesZone,
//     required this.salesZoneId,
//     required this.createdBy,
//     required this.createdAt,
//     required this.status,
//   });
//
//   static String _read(Map<String, dynamic> json, List<String> keys) {
//     for (final key in keys) {
//       final value = json[key];
//
//       if (value != null) {
//         final text = value.toString().trim();
//
//         if (text.isNotEmpty) {
//           return text;
//         }
//       }
//     }
//
//     return "";
//   }
//
//   factory _MarketListItem.fromJson(Map<String, dynamic> json) {
//     return _MarketListItem(
//       id: _read(json, [
//         "id",
//         "ID",
//         "marketId",
//         "MARKET_ID",
//         "market_id",
//         "marketID",
//         "MARKETID",
//         "marketid",
//         "p_market_id",
//         "P_MARKET_ID",
//       ]),
//       userId: _read(json, ["userId", "USER_ID", "user_id"]),
//       marketName: _read(json, ["marketName", "MARKET_NAME", "market_name"]),
//       fullAddress: _read(json, ["fullAddress", "FULL_ADDRESS", "full_address"]),
//       latitude: _read(json, ["latitude", "LATITUDE"]),
//       longitude: _read(json, ["longitude", "LONGITUDE"]),
//       districtName: _read(json, ["districtName", "DISTRICT_NAME", "district_name"]),
//       thanaName: _read(json, ["thanaName", "THANA_NAME", "thana_name"]),
//       inactive: _read(json, ["inactive", "INACTIVE"]),
//       inactiveId: _read(json, ["inactiveId", "INACTIVE_ID", "inactive_id"]),
//       salesZone: _read(json, ["salesZone", "SALES_ZONE", "sales_zone"]),
//       salesZoneId: _read(json, ["salesZoneId", "SALES_ZONE_ID", "sales_zone_id"]),
//       createdBy: _read(json, ["createdBy", "CREATED_BY", "created_by"]),
//       createdAt: _read(json, ["createdAt", "CREATED_AT", "created_at"]),
//       status: _read(json, ["status", "STATUS"]),
//     );
//   }
//
//   @override
//   bool operator ==(Object other) {
//     if (identical(this, other)) return true;
//
//     if (other is! _MarketListItem) return false;
//
//     if (id.trim().isNotEmpty && other.id.trim().isNotEmpty) {
//       return other.id == id;
//     }
//
//     return other.marketName == marketName &&
//         other.fullAddress == fullAddress &&
//         other.latitude == latitude &&
//         other.longitude == longitude;
//   }
//
//   @override
//   int get hashCode {
//     if (id.trim().isNotEmpty) {
//       return id.hashCode;
//     }
//
//     return Object.hash(marketName, fullAddress, latitude, longitude);
//   }
// }
//
// class _RequiredFieldConfig {
//   final String key;
//   final String labelName;
//   final String fieldName;
//   final String fieldType;
//   final String fieldApiName;
//
//   const _RequiredFieldConfig({
//     required this.key,
//     required this.labelName,
//     required this.fieldName,
//     required this.fieldType,
//     required this.fieldApiName,
//   });
//
//   bool get isLov {
//     return fieldType.trim().toLowerCase() == "lov";
//   }
//
//   bool get isNumber {
//     return fieldType.trim().toLowerCase() == "number";
//   }
// }
//
// class _SurveyType {
//   final String surveyTypeId;
//   final String surveyTypeName;
//   final String surveyTypeDescription;
//   final String active;
//
//   const _SurveyType({
//     required this.surveyTypeId,
//     required this.surveyTypeName,
//     required this.surveyTypeDescription,
//     required this.active,
//   });
//
//   int get surveyTypeIdAsNumber {
//     return int.tryParse(surveyTypeId) ?? 0;
//   }
//
//   factory _SurveyType.fromJson(Map<String, dynamic> json) {
//     return _SurveyType(
//       surveyTypeId: json["SURVEY_TYPE_ID"]?.toString() ??
//           json["survey_type_id"]?.toString() ??
//           "",
//       surveyTypeName: json["SURVEY_TYPE_NAME"]?.toString() ??
//           json["survey_type_name"]?.toString() ??
//           "",
//       surveyTypeDescription: json["SURVEY_TYPE_DESCRIPTION"]?.toString() ??
//           json["survey_type_description"]?.toString() ??
//           "",
//       active: json["ACTIVE"]?.toString() ??
//           json["active"]?.toString() ??
//           "",
//     );
//   }
// }
//
// class _SurveyTypeField {
//   final String id;
//   final String surveyTypeId;
//   final int sequenceNo;
//   final String labelName;
//   final String fieldName;
//   final String fieldType;
//   final String fieldApiName;
//   final String active;
//   final List<_LovItem> lovList;
//
//   const _SurveyTypeField({
//     required this.id,
//     required this.surveyTypeId,
//     required this.sequenceNo,
//     required this.labelName,
//     required this.fieldName,
//     required this.fieldType,
//     required this.fieldApiName,
//     required this.active,
//     required this.lovList,
//   });
//
//   bool get isLov {
//     return fieldType.trim().toLowerCase() == "lov";
//   }
//
//   bool get isNumber {
//     return fieldType.trim().toLowerCase() == "number";
//   }
//
//   String get fieldKey {
//     if (id.trim().isNotEmpty) {
//       return id;
//     }
//
//     if (fieldName.trim().isNotEmpty) {
//       return fieldName;
//     }
//
//     return sequenceNo.toString();
//   }
//
//   factory _SurveyTypeField.fromJson(Map<String, dynamic> json) {
//     final seqnNoText = json["SEQN_NO"]?.toString() ??
//         json["seqn_no"]?.toString() ??
//         "0";
//
//     final rawLovList = json["lov_list"] ?? json["LOV_LIST"];
//
//     final lovList = rawLovList is List
//         ? rawLovList
//         .where((item) => item is Map)
//         .map((item) {
//       return _LovItem.fromJson(
//         Map<String, dynamic>.from(item as Map),
//       );
//     })
//         .where((item) => item.lovItemName.trim().isNotEmpty)
//         .toList()
//         : <_LovItem>[];
//
//     return _SurveyTypeField(
//       id: json["ID"]?.toString() ?? json["id"]?.toString() ?? "",
//       surveyTypeId: json["SURVEY_TYPE_ID"]?.toString() ??
//           json["survey_type_id"]?.toString() ??
//           "",
//       sequenceNo: int.tryParse(seqnNoText) ?? 0,
//       labelName: json["LABEL_NAME"]?.toString() ??
//           json["label_name"]?.toString() ??
//           "",
//       fieldName: json["FIELD_NAME"]?.toString() ??
//           json["field_name"]?.toString() ??
//           "",
//       fieldType: json["FIELD_TYPE"]?.toString() ??
//           json["field_type"]?.toString() ??
//           "text",
//       fieldApiName: json["FIELD_API_NAME"]?.toString() ??
//           json["field_api_name"]?.toString() ??
//           "",
//       active: json["ACTIVE"]?.toString() ??
//           json["active"]?.toString() ??
//           "",
//       lovList: lovList,
//     );
//   }
// }
//
// class _LovItem {
//   final String lovId;
//   final String fieldApiName;
//   final String lovItemNo;
//   final String lovItemName;
//   final String active;
//
//   const _LovItem({
//     required this.lovId,
//     required this.fieldApiName,
//     required this.lovItemNo,
//     required this.lovItemName,
//     required this.active,
//   });
//
//   factory _LovItem.fromJson(Map<String, dynamic> json) {
//     return _LovItem(
//       lovId: json["LOV_ID"]?.toString() ??
//           json["lov_id"]?.toString() ??
//           "",
//       fieldApiName: json["FIELD_API_NAME"]?.toString() ??
//           json["field_api_name"]?.toString() ??
//           "",
//       lovItemNo: json["LOV_ITEM_NO"]?.toString() ??
//           json["lov_item_no"]?.toString() ??
//           "",
//       lovItemName: json["LOV_ITEM_NAME"]?.toString() ??
//           json["lov_item_name"]?.toString() ??
//           "",
//       active: json["ACTIVE"]?.toString() ??
//           json["active"]?.toString() ??
//           "",
//     );
//   }
//
//   @override
//   bool operator ==(Object other) {
//     if (identical(this, other)) return true;
//
//     return other is _LovItem &&
//         other.lovId == lovId &&
//         other.fieldApiName == fieldApiName &&
//         other.lovItemNo == lovItemNo &&
//         other.lovItemName == lovItemName;
//   }
//
//   @override
//   int get hashCode {
//     return Object.hash(
//       lovId,
//       fieldApiName,
//       lovItemNo,
//       lovItemName,
//     );
//   }
// }
//
// class _SavedSurveyItem {
//   final String entryId;
//   final String marketId;
//   final String marketName;
//   final String marketAddress;
//   final String companyName;
//   final String productCategory;
//   final String productName;
//   final String marketSize;
//   final String marketShare;
//   final DateTime savedAt;
//
//   const _SavedSurveyItem({
//     required this.entryId,
//     required this.marketId,
//     required this.marketName,
//     required this.marketAddress,
//     required this.companyName,
//     required this.productCategory,
//     required this.productName,
//     required this.marketSize,
//     required this.marketShare,
//     required this.savedAt,
//   });
//
//   _SavedSurveyItem copyWith({String? entryId}) {
//     return _SavedSurveyItem(
//       entryId: entryId ?? this.entryId,
//       marketId: marketId,
//       marketName: marketName,
//       marketAddress: marketAddress,
//       companyName: companyName,
//       productCategory: productCategory,
//       productName: productName,
//       marketSize: marketSize,
//       marketShare: marketShare,
//       savedAt: savedAt,
//     );
//   }
// }
//






import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

import '../../../../app_dependency/di_container.dart';
import '../../../../config/app_config.dart';

class OpmC45Screen extends StatelessWidget {
  const OpmC45Screen({super.key, required this.fromName});

  static const String routeName = "OPM-C-45-SCREEN";
  static const String routePath = "/OPM-C-45-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return _OpmC45Body(fromName: fromName);
  }
}

class _OpmC45Body extends StatefulWidget {
  const _OpmC45Body({required this.fromName});

  final String fromName;

  @override
  State<_OpmC45Body> createState() => _OpmC45BodyState();
}

class _OpmC45BodyState extends State<_OpmC45Body> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final UserInfoModel loggedUser;
  late final AppConfig _config;
  late final String _baseUrl;



  String get _userRoleApiUrl =>
      "$_baseUrl/ords/rpro/market-size/user-role";

  String get _surveyTypeApiUrl =>
      "$_baseUrl/ords/rpro/market-size/survay-type";

  String get _surveyTypeFieldApiUrl =>
      "$_baseUrl/ords/rpro/market-size/survay-type";

  String get _lovItemPutApiUrl =>
      "$_baseUrl/ords/rpro/market-size/get-category";

  String get _surveyDetailSaveApiUrl =>
      "$_baseUrl/ords/rpro/market-size/market-list";

  String get _marketListGetApiUrl =>
      "$_baseUrl/ords/rpro/market-size/market-list";

  // "$_baseUrl/ords/rpro/market-size/survey-detail-items";

  /// Jodi specific non-market survey type er under e field create korte chao,
  /// tahole ekhane SURVEY_TYPE_ID boshao.
  /// Empty thakle first non-market survey type auto use korbe.
  static const String _fixedSurveyTypeId = "";

  static const List<_RequiredFieldConfig> _requiredFieldConfigs = [
    _RequiredFieldConfig(
      key: "market_name",
      labelName: "Market Name",
      fieldName: "Market Name",
      fieldType: "lov",
      fieldApiName: "market_name",
    ),
    _RequiredFieldConfig(
      key: "company_name",
      labelName: "Company Name",
      fieldName: "Company Name",
      fieldType: "lov",
      fieldApiName: "company_name",
    ),
    _RequiredFieldConfig(
      key: "product_category",
      labelName: "Product Category",
      fieldName: "Product Category",
      fieldType: "lov",
      fieldApiName: "product_category",
    ),
    _RequiredFieldConfig(
      key: "product_name",
      labelName: "Product Name",
      fieldName: "Product Name",
      fieldType: "lov",
      fieldApiName: "product_name",
    ),
    _RequiredFieldConfig(
      key: "market_share",
      labelName: "Market Share",
      fieldName: "Market Share",
      fieldType: "number",
      fieldApiName: "market_share",
    ),
    _RequiredFieldConfig(
      key: "market_size",
      labelName: "Market Size",
      fieldName: "Market Size",
      fieldType: "number",
      fieldApiName: "market_size",
    ),
  ];

  // UI theke address field hidden rakha hoyeche.
  // Selected market-er FULL_ADDRESS backend-er MARKET_FULL_ADDRESS column-e save hobe.
  static const _RequiredFieldConfig _hiddenAddressNameConfig =
  _RequiredFieldConfig(
    key: "address_name",
    labelName: "Address Name",
    fieldName: "Address Name",
    fieldType: "text",
    fieldApiName: "address_name",
  );

  static const List<_RequiredFieldConfig> _allRequiredFieldConfigs = [
    ..._requiredFieldConfigs,
    _hiddenAddressNameConfig,
  ];

  final TextEditingController _marketShareController = TextEditingController();
  final TextEditingController _marketSizeController = TextEditingController();
  final TextEditingController _addLovItemNameController =
  TextEditingController();

  final List<_SurveyType> _surveyTypeList = [];
  final List<_SurveyTypeField> _surveyFieldList = [];

  final Map<String, _SurveyTypeField> _fieldByKey = {};
  final Map<String, _LovItem> _selectedLovValues = {};

  final List<_MarketListItem> _marketList = [];
  final List<_SavedSurveyItem> _savedSurveyItems = [];
  _MarketListItem? _selectedMarket;

  final Set<String> _createdFieldRequestKeys = {};

  String? _selectedSurveyTypeId;
  String? _selectedSurveyTypeName;

  String? _roleCode;
  String? _roleError;

  bool _isLoadingUserRole = false;
  bool _isLoadingPage = false;
  bool _isSaving = false;
  bool _isAddingLovItem = false;
  bool _isLoadingMarketList = false;

  String? _pageError;
  String? _marketListError;

  String get _loggedUserId => loggedUser.userId.toString().trim();

  String get _normalizedRole => (_roleCode ?? "").trim().toUpperCase();

  bool get _isAdmin => _normalizedRole == "ADMIN";

  bool get _isUser => _normalizedRole == "USER";

  bool get _hasValidRole => _isAdmin || _isUser;

  bool _ensureAdminPermission() {
    if (_isAdmin) return true;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Only admin can add dropdown items."),
        backgroundColor: Colors.red,
      ),
    );

    return false;
  }

  void _assertAdminPermission() {
    if (!_isAdmin) {
      throw StateError("Only admin can add dropdown items.");
    }
  }

  ButtonStyle get _positiveButtonStyle {
    return ElevatedButton.styleFrom(
      backgroundColor: Colors.green,
      foregroundColor: Colors.white,
    );
  }

  @override
  void initState() {
    super.initState();

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    _config = getService<AppConfig>();
    _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');

    debugPrint("OPM-C-47 DYNAMIC BASE URL => $_baseUrl");

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshPageData();
    });
  }

  @override
  void dispose() {
    _marketShareController.dispose();
    _marketSizeController.dispose();
    _addLovItemNameController.dispose();
    super.dispose();
  }

  String _normalizeFieldKey(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  bool _isMarketSurveyType(_SurveyType surveyType) {
    final name = _normalizeFieldKey(surveyType.surveyTypeName);
    final description = _normalizeFieldKey(surveyType.surveyTypeDescription);

    return name.contains("marketsurvey") ||
        name.contains("marketsurvay") ||
        description.contains("marketsurvey") ||
        description.contains("marketsurvay");
  }

  Future<void> _refreshPageData() async {
    await _getUserRole();

    if (!mounted || !_hasValidRole) return;

    await Future.wait([
      _loadPageData(),
      _loadMarketList(),
    ]);
  }

  Future<void> _getUserRole() async {
    if (_isLoadingUserRole) return;

    final userId = _loggedUserId;

    debugPrint("Logged User ID from Cubit: $userId");

    if (userId.isEmpty || userId.toLowerCase() == "null") {
      if (!mounted) return;

      setState(() {
        _roleCode = null;
        _roleError = "Logged user ID not found.";
        _isLoadingUserRole = false;
      });
      return;
    }

    setState(() {
      _isLoadingUserRole = true;
      _roleError = null;
      _roleCode = null;
    });

    final uri = Uri.parse(_userRoleApiUrl).replace(
      queryParameters: {
        "P_USER_ID": userId,
      },
    );

    try {
      debugPrint("========== USER ROLE GET API START ==========");
      debugPrint("GET URL: $uri");
      debugPrint("USER ID FROM CUBIT: $userId");

      final response = await http
          .get(
        uri,
        headers: const {
          "Accept": "application/json",
        },
      )
          .timeout(const Duration(seconds: 30));

      debugPrint("User Role Status Code: ${response.statusCode}");
      debugPrint("User Role Response Body: ${response.body}");
      debugPrint("========== USER ROLE GET API END ==========");

      if (response.body.trim().isEmpty) {
        throw Exception("User role API returned empty response.");
      }

      final rawDecoded = jsonDecode(response.body);

      if (rawDecoded is! Map<String, dynamic>) {
        throw Exception("Invalid user role API response format.");
      }

      final apiStatusCode =
          rawDecoded["status_code"]?.toString().trim() ?? "";

      if (response.statusCode != 200 || apiStatusCode != "200") {
        throw Exception(
          rawDecoded["error_message"]?.toString() ??
              rawDecoded["message"]?.toString() ??
              "User role load failed.",
        );
      }

      final roleCode =
          rawDecoded["role_code"]?.toString().trim().toUpperCase() ??
              rawDecoded["ROLE_CODE"]?.toString().trim().toUpperCase() ??
              "";

      if (roleCode != "ADMIN" && roleCode != "USER") {
        throw Exception("Invalid role received from API: $roleCode");
      }

      if (!mounted) return;

      setState(() {
        _roleCode = roleCode;
        _roleError = null;
        _isLoadingUserRole = false;
      });

      debugPrint("Logged User Role: $_roleCode");
    } catch (e, s) {
      debugPrint("User role API error: $e");
      debugPrint("$s");

      if (!mounted) return;

      setState(() {
        _roleCode = null;
        _roleError = "User role load failed: $e";
        _isLoadingUserRole = false;
      });
    }
  }

  Future<void> _loadPageData() async {
    if (_isLoadingPage) return;

    setState(() {
      _isLoadingPage = true;
      _pageError = null;
      _surveyTypeList.clear();
      _surveyFieldList.clear();
      _fieldByKey.clear();
      _selectedSurveyTypeId = null;
      _selectedSurveyTypeName = null;
      _selectedLovValues.clear();
      _selectedMarket = null;
      _marketShareController.clear();
      _marketSizeController.clear();
    });

    try {
      final surveyTypes = await _getSurveyTypeListFromApi();

      final selectedSurveyType = _findTargetSurveyType(surveyTypes);

      if (selectedSurveyType == null) {
        throw Exception("Non-market survey type not found.");
      }

      var fields = await _getSurveyTypeFieldListFromApi(
        surveyTypeId: selectedSurveyType.surveyTypeId,
      );

      if (_isAdmin) {
        final fieldCreated = await _ensureRequiredFieldsExist(
          surveyTypeId: selectedSurveyType.surveyTypeId,
          existingFields: fields,
        );

        if (fieldCreated) {
          fields = await _getSurveyTypeFieldListFromApi(
            surveyTypeId: selectedSurveyType.surveyTypeId,
          );
        }
      }

      final mappedFields = _mapRequiredFields(fields);

      final missingFields = _allRequiredFieldConfigs
          .where((config) => !mappedFields.containsKey(config.key))
          .map((config) => config.labelName)
          .toList();

      if (missingFields.isNotEmpty) {
        throw Exception(
          _isAdmin
              ? "Required fields could not be prepared: ${missingFields.join(", ")}"
              : "Required fields are not configured: ${missingFields.join(", ")}. Please contact admin.",
        );
      }

      if (!mounted) return;

      setState(() {
        _surveyTypeList
          ..clear()
          ..addAll(surveyTypes);

        _surveyFieldList
          ..clear()
          ..addAll(fields);

        _fieldByKey
          ..clear()
          ..addAll(mappedFields);

        _selectedSurveyTypeId = selectedSurveyType.surveyTypeId;
        _selectedSurveyTypeName = selectedSurveyType.surveyTypeName;

        _isLoadingPage = false;
      });

      debugPrint("Selected hidden Survey Type ID: $_selectedSurveyTypeId");
      debugPrint("Selected hidden Survey Type Name: $_selectedSurveyTypeName");
      debugPrint("Loaded required field count: ${_fieldByKey.length}");
    } catch (e, s) {
      debugPrint("OPM C45 page load error: $e");
      debugPrint("$s");

      if (!mounted) return;

      setState(() {
        _isLoadingPage = false;
        _pageError = "Page data load failed: $e";
      });
    }
  }

  Future<void> _loadMarketList() async {
    if (_isLoadingMarketList) return;

    setState(() {
      _isLoadingMarketList = true;
      _marketListError = null;
    });

    try {
      final uri = Uri.parse(_marketListGetApiUrl).replace(
        queryParameters: {
          "p_user_id": _loggedUserId,
        },
      );

      debugPrint("========== MARKET LIST GET API START ==========");
      debugPrint("GET URL: $uri");

      final response = await http
          .get(
        uri,
        headers: const {
          "Accept": "application/json",
        },
      )
          .timeout(const Duration(seconds: 30));

      debugPrint("Market List Status Code: ${response.statusCode}");
      debugPrint("Market List Response Body: ${response.body}");
      debugPrint("========== MARKET LIST GET API END ==========");

      if (response.statusCode != 200) {
        throw Exception(
          "Market list API failed. Status: ${response.statusCode}",
        );
      }

      if (response.body.trim().isEmpty) {
        throw Exception("Market list API returned empty response.");
      }

      final responseText = response.body.trim().toLowerCase();

      if (responseText.startsWith("<!doctype html") ||
          responseText.startsWith("<html")) {
        throw Exception(
          "Server returned HTML error page. Please check ORDS GET API.",
        );
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid market list API response format.");
      }

      final apiStatusCode = decoded["status_code"]?.toString();

      if (apiStatusCode != "200") {
        throw Exception(
          decoded["error_message"]?.toString() ??
              decoded["message"]?.toString() ??
              "Market list load failed.",
        );
      }

      final rawList = decoded["market_list"] ??
          decoded["marketList"] ??
          decoded["data"];

      if (rawList is! List) {
        throw Exception("market_list not found in API response.");
      }

      final list = rawList
          .where((item) => item is Map)
          .map((item) {
        return _MarketListItem.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      })
          .where((item) => item.marketName.trim().isNotEmpty)
          .toList();

      if (!mounted) return;

      setState(() {
        _marketList
          ..clear()
          ..addAll(list);

        if (_selectedMarket != null &&
            !_marketList.any((item) => item.id == _selectedMarket!.id)) {
          _selectedMarket = null;
        }

        _isLoadingMarketList = false;
      });
    } catch (e, s) {
      debugPrint("Market list load error: $e");
      debugPrint("$s");

      if (!mounted) return;

      setState(() {
        _isLoadingMarketList = false;
        _marketListError = "Market list load failed: $e";
      });
    }
  }

  Future<List<_SurveyType>> _getSurveyTypeListFromApi() async {
    debugPrint("========== SURVEY TYPE GET API START ==========");
    debugPrint("GET URL: $_surveyTypeApiUrl");

    final response = await http
        .get(
      Uri.parse(_surveyTypeApiUrl),
      headers: const {
        "Accept": "application/json",
      },
    )
        .timeout(const Duration(seconds: 30));

    debugPrint("Survey Type Status Code: ${response.statusCode}");
    debugPrint("Survey Type Response Body: ${response.body}");
    debugPrint("========== SURVEY TYPE GET API END ==========");

    if (response.statusCode != 200) {
      throw Exception(
        "Survey type API failed. Status: ${response.statusCode}",
      );
    }

    if (response.body.trim().isEmpty) {
      throw Exception("Survey type API returned empty response.");
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception("Invalid survey type API response format.");
    }

    final apiStatusCode = decoded["status_code"]?.toString();

    if (apiStatusCode != "200") {
      throw Exception(
        decoded["error_message"]?.toString() ??
            decoded["message"]?.toString() ??
            "Survey type load failed.",
      );
    }

    final rawList = decoded["survey_type_list"];

    if (rawList is! List) {
      throw Exception("survey_type_list not found in API response.");
    }

    final surveyTypes = rawList
        .where((item) => item is Map)
        .map((item) {
      return _SurveyType.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    })
        .where(
          (item) =>
      item.surveyTypeId.trim().isNotEmpty &&
          item.surveyTypeName.trim().isNotEmpty,
    )
        .where((item) => !_isMarketSurveyType(item))
        .toList();

    surveyTypes.sort(
          (a, b) => a.surveyTypeIdAsNumber.compareTo(b.surveyTypeIdAsNumber),
    );

    return surveyTypes;
  }

  _SurveyType? _findTargetSurveyType(List<_SurveyType> surveyTypes) {
    if (surveyTypes.isEmpty) return null;

    final fixedId = _fixedSurveyTypeId.trim();

    if (fixedId.isNotEmpty) {
      for (final surveyType in surveyTypes) {
        if (surveyType.surveyTypeId.trim() == fixedId) {
          return surveyType;
        }
      }
    }

    return surveyTypes.first;
  }

  Future<List<_SurveyTypeField>> _getSurveyTypeFieldListFromApi({
    required String surveyTypeId,
  }) async {
    final body = {
      "USER_ID": _loggedUserId,
      "SURVEY_TYPE_ID": int.tryParse(surveyTypeId) ?? surveyTypeId,
    };

    debugPrint("========== SURVEY TYPE FIELD POST API START ==========");
    debugPrint("POST URL: $_surveyTypeFieldApiUrl");
    debugPrint("POST Body: ${jsonEncode(body)}");

    final response = await http
        .post(
      Uri.parse(_surveyTypeFieldApiUrl),
      headers: const {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode(body),
    )
        .timeout(const Duration(seconds: 30));

    debugPrint("Survey Field Status Code: ${response.statusCode}");
    debugPrint("Survey Field Response Body: ${response.body}");
    debugPrint("========== SURVEY TYPE FIELD POST API END ==========");

    if (response.statusCode != 200) {
      throw Exception(
        "Survey field API failed. Status: ${response.statusCode}",
      );
    }

    if (response.body.trim().isEmpty) {
      throw Exception("Survey field API returned empty response.");
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception("Invalid survey field API response format.");
    }

    final apiStatusCode = decoded["status_code"]?.toString();

    if (apiStatusCode != "200") {
      throw Exception(
        decoded["error_message"]?.toString() ??
            decoded["message"]?.toString() ??
            "Survey field load failed.",
      );
    }

    final rawList = decoded["survey_type_field_list"];

    if (rawList is! List) {
      throw Exception("survey_type_field_list not found in API response.");
    }

    final fields = rawList
        .where((item) => item is Map)
        .map((item) {
      return _SurveyTypeField.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    })
        .where(
          (item) =>
      item.id.trim().isNotEmpty &&
          item.labelName.trim().isNotEmpty &&
          item.fieldName.trim().isNotEmpty,
    )
        .toList();

    fields.sort((a, b) => a.sequenceNo.compareTo(b.sequenceNo));

    return fields;
  }

  Future<bool> _ensureRequiredFieldsExist({
    required String surveyTypeId,
    required List<_SurveyTypeField> existingFields,
  }) async {
    bool createdAnyField = false;

    for (final config in _allRequiredFieldConfigs) {
      final existingField = _findFieldForConfig(existingFields, config);

      if (existingField != null) {
        continue;
      }

      if (_createdFieldRequestKeys.contains(config.key)) {
        continue;
      }

      await _putSurveyTypeFieldData(
        surveyTypeId: surveyTypeId,
        labelName: config.labelName,
        fieldName: config.fieldName,
        fieldType: config.fieldType,
        fieldApiName: config.fieldApiName,
        active: "Y",
      );

      _createdFieldRequestKeys.add(config.key);
      createdAnyField = true;

      debugPrint(
        "Required field created => ${config.labelName}, ${config.fieldApiName}",
      );
    }

    return createdAnyField;
  }

  Map<String, _SurveyTypeField> _mapRequiredFields(
      List<_SurveyTypeField> fields,
      ) {
    final result = <String, _SurveyTypeField>{};

    for (final config in _allRequiredFieldConfigs) {
      final field = _findFieldForConfig(fields, config);

      if (field != null) {
        result[config.key] = field;
      }
    }

    return result;
  }

  _SurveyTypeField? _findFieldForConfig(
      List<_SurveyTypeField> fields,
      _RequiredFieldConfig config,
      ) {
    final configApiName = _normalizeFieldKey(config.fieldApiName);
    final configLabel = _normalizeFieldKey(config.labelName);
    final configFieldName = _normalizeFieldKey(config.fieldName);

    final typeMatchedFields = fields.where((field) {
      if (config.isLov) {
        return field.isLov;
      }

      if (config.isNumber) {
        return field.isNumber;
      }

      return true;
    }).toList();

    for (final field in typeMatchedFields) {
      final fieldApiName = _normalizeFieldKey(field.fieldApiName);

      if (fieldApiName.isNotEmpty && fieldApiName == configApiName) {
        return field;
      }
    }

    for (final field in typeMatchedFields) {
      final labelName = _normalizeFieldKey(field.labelName);
      final fieldName = _normalizeFieldKey(field.fieldName);

      if (labelName == configLabel || fieldName == configFieldName) {
        return field;
      }
    }

    return null;
  }

  Future<Map<String, dynamic>> _putSurveyTypeFieldData({
    required String surveyTypeId,
    required String labelName,
    required String fieldName,
    required String fieldType,
    required String fieldApiName,
    required String active,
  }) async {
    _assertAdminPermission();

    final body = {
      "USER_ID": _loggedUserId,
      "SURVEY_TYPE_ID": int.tryParse(surveyTypeId) ?? surveyTypeId,
      "LABEL_NAME": labelName,
      "FIELD_NAME": fieldName,
      "FIELD_TYPE": fieldType,
      "FIELD_API_NAME": fieldApiName,
      "ACTIVE": active,
    };

    debugPrint("========== SURVEY TYPE FIELD PUT API START ==========");
    debugPrint("PUT URL: $_surveyTypeFieldApiUrl");
    debugPrint("PUT Body: ${jsonEncode(body)}");

    final response = await http
        .put(
      Uri.parse(_surveyTypeFieldApiUrl),
      headers: const {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode(body),
    )
        .timeout(const Duration(seconds: 30));

    debugPrint("PUT Status Code: ${response.statusCode}");
    debugPrint("PUT Response Body: ${response.body}");
    debugPrint("========== SURVEY TYPE FIELD PUT API END ==========");

    if (response.body.trim().isEmpty) {
      throw Exception("Server returned an empty response.");
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception("Invalid server response format.");
    }

    final apiStatusCode = decoded["status_code"]?.toString();

    if (response.statusCode != 200 || apiStatusCode != "200") {
      throw Exception(
        decoded["error_message"]?.toString() ??
            decoded["message"]?.toString() ??
            "Survey field save failed.",
      );
    }

    return decoded;
  }

  Future<Map<String, dynamic>> _putLovItemData({
    required String fieldApiName,
    required String lovItemName,
    String active = "Y",
  }) async {
    _assertAdminPermission();

    final body = {
      "USER_ID": _loggedUserId,
      "FIELD_API_NAME": fieldApiName,
      "LOV_ITEM_NAME": lovItemName,
      "ACTIVE": active,
    };

    debugPrint("========== LOV ITEM PUT API START ==========");
    debugPrint("PUT URL: $_lovItemPutApiUrl");
    debugPrint("PUT Body: ${jsonEncode(body)}");

    final response = await http
        .put(
      Uri.parse(_lovItemPutApiUrl),
      headers: const {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode(body),
    )
        .timeout(const Duration(seconds: 30));

    debugPrint("LOV ITEM PUT Status Code: ${response.statusCode}");
    debugPrint("LOV ITEM PUT Response Body: ${response.body}");
    debugPrint("========== LOV ITEM PUT API END ==========");

    if (response.body.trim().isEmpty) {
      throw Exception("Server returned an empty response.");
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception("Invalid server response format.");
    }

    final apiStatusCode = decoded["status_code"]?.toString();

    if (response.statusCode != 200 || apiStatusCode != "200") {
      throw Exception(
        decoded["error_message"]?.toString() ??
            decoded["message"]?.toString() ??
            "LOV item save failed.",
      );
    }

    return decoded;
  }

  Future<Map<String, dynamic>> _postSurveyDetailItemData({
    required Map<String, dynamic> body,
  }) async {
    debugPrint("========== SURVEY DETAIL SAVE POST API START ==========");
    debugPrint("POST URL: $_surveyDetailSaveApiUrl");
    debugPrint("POST Body: ${const JsonEncoder.withIndent("  ").convert(body)}");

    final response = await http
        .post(
      Uri.parse(_surveyDetailSaveApiUrl),
      headers: const {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode(body),
    )
        .timeout(const Duration(seconds: 30));

    debugPrint("Survey Detail Save Status Code: ${response.statusCode}");
    debugPrint("Survey Detail Save Response Body: ${response.body}");
    debugPrint("========== SURVEY DETAIL SAVE POST API END ==========");

    if (response.body.trim().isEmpty) {
      throw Exception("Server returned an empty response.");
    }

    final responseText = response.body.trim().toLowerCase();

    if (responseText.startsWith("<!doctype html") ||
        responseText.startsWith("<html")) {
      throw Exception(
        "Server returned HTML error page. Please check ORDS PL/SQL API.",
      );
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception("Invalid server response format.");
    }

    final apiStatusCode = decoded["status_code"]?.toString();

    if (response.statusCode != 200 || apiStatusCode != "200") {
      throw Exception(
        decoded["error_message"]?.toString() ??
            decoded["message"]?.toString() ??
            "Survey detail save failed.",
      );
    }

    return decoded;
  }

  _SurveyTypeField? _fieldByConfigKey(String key) {
    return _fieldByKey[key];
  }

  _LovItem? _safeSelectedLov({
    required String key,
    required List<_LovItem> items,
  }) {
    final selectedLov = _selectedLovValues[key];

    if (selectedLov == null) return null;

    for (final item in items) {
      if (item == selectedLov) {
        return item;
      }
    }

    return null;
  }

  _LovItem? _findLovByName({
    required List<_LovItem> items,
    required String lovItemName,
  }) {
    for (final item in items) {
      if (item.lovItemName.trim().toLowerCase() ==
          lovItemName.trim().toLowerCase()) {
        return item;
      }
    }

    return null;
  }

  bool _containsLovNameIgnoreCase(List<_LovItem> items, String value) {
    return items.any(
          (item) =>
      item.lovItemName.trim().toLowerCase() ==
          value.trim().toLowerCase(),
    );
  }

  Future<void> _reloadFieldListForSelectedSurvey() async {
    final surveyTypeId = _selectedSurveyTypeId;

    if (surveyTypeId == null || surveyTypeId.trim().isEmpty) {
      return;
    }

    final fields = await _getSurveyTypeFieldListFromApi(
      surveyTypeId: surveyTypeId,
    );

    final mappedFields = _mapRequiredFields(fields);

    if (!mounted) return;

    setState(() {
      _surveyFieldList
        ..clear()
        ..addAll(fields);

      _fieldByKey
        ..clear()
        ..addAll(mappedFields);
    });
  }

  Future<void> _showAddLovItemDialog({
    required _RequiredFieldConfig config,
    required _SurveyTypeField field,
  }) async {
    if (!_ensureAdminPermission()) return;

    if (field.fieldApiName.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("${config.labelName} FIELD_API_NAME is empty."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    _addLovItemNameController.clear();

    final dialogFormKey = GlobalKey<FormState>();
    bool dialogIsOpen = true;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text("Add LOV Item - ${config.labelName}"),
              content: Form(
                key: dialogFormKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "FIELD_API_NAME: ${field.fieldApiName}",
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _addLovItemNameController,
                        enabled: !_isAddingLovItem,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          labelText: "LOV Item Name",
                          hintText: "Example: New ${config.labelName}",
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                        validator: (value) {
                          final text = value?.trim() ?? "";

                          if (text.isEmpty) {
                            return "LOV item name is required.";
                          }

                          if (_containsLovNameIgnoreCase(field.lovList, text)) {
                            return "This item already exists.";
                          }

                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: _isAddingLovItem
                      ? null
                      : () {
                    dialogIsOpen = false;
                    Navigator.pop(dialogContext);
                  },
                  child: const Text("Cancel"),
                ),
                ElevatedButton.icon(
                  onPressed: _isAddingLovItem
                      ? null
                      : () async {
                    if (!(dialogFormKey.currentState?.validate() ??
                        false)) {
                      return;
                    }

                    final lovItemName =
                    _addLovItemNameController.text.trim();

                    setState(() {
                      _isAddingLovItem = true;
                    });

                    setDialogState(() {});

                    try {
                      final result = await _putLovItemData(
                        fieldApiName: field.fieldApiName.trim(),
                        lovItemName: lovItemName,
                        active: "Y",
                      );

                      final message = result["message"]?.toString() ??
                          "LOV item saved successfully.";

                      if (!mounted) return;

                      dialogIsOpen = false;
                      Navigator.pop(dialogContext);

                      await _reloadFieldListForSelectedSurvey();

                      final freshField = _fieldByConfigKey(config.key);
                      final freshLov = freshField == null
                          ? null
                          : _findLovByName(
                        items: freshField.lovList,
                        lovItemName: lovItemName,
                      );

                      if (!mounted) return;

                      if (freshLov != null) {
                        setState(() {
                          _selectedLovValues[config.key] = freshLov;
                        });
                      }

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(message),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } catch (e, s) {
                      debugPrint("Add LOV item error: $e");
                      debugPrint("$s");

                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("LOV item add failed: $e"),
                          backgroundColor: Colors.red,
                        ),
                      );
                    } finally {
                      if (mounted) {
                        setState(() {
                          _isAddingLovItem = false;
                        });
                      }

                      if (dialogIsOpen) {
                        setDialogState(() {});
                      }
                    }
                  },
                  icon: _isAddingLovItem
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.add),
                  label: Text(_isAddingLovItem ? "Adding..." : "Add"),
                  style: _positiveButtonStyle,
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _getSelectedMarketAddress() {
    return _selectedMarket?.fullAddress.trim() ?? "";
  }

  Map<String, dynamic> _buildFieldValueMap({
    required _RequiredFieldConfig config,
    required _SurveyTypeField? field,
    required String value,
    _LovItem? selectedLov,
  }) {
    return {
      "ID": field?.id ?? "",
      "SURVEY_TYPE_ID": field?.surveyTypeId ?? _selectedSurveyTypeId ?? "",
      "SEQN_NO": field?.sequenceNo ?? "",
      "LABEL_NAME": field?.labelName ?? config.labelName,
      "FIELD_NAME": field?.fieldName ?? config.fieldName,
      "FIELD_TYPE": field?.fieldType ?? config.fieldType,
      "FIELD_API_NAME": field?.fieldApiName ?? config.fieldApiName,
      "VALUE": value,
      if (config.isLov) ...{
        "LOV_ID": selectedLov?.lovId ?? "",
        "LOV_ITEM_NO": selectedLov?.lovItemNo ?? "",
        "LOV_ITEM_NAME": selectedLov?.lovItemName ?? "",
      },
    };
  }

  _SurveyTypeField? _findHiddenAddressNameField() {
    final mappedField = _fieldByConfigKey(_hiddenAddressNameConfig.key);

    if (mappedField != null) {
      return mappedField;
    }

    return _findFieldForConfig(
      _surveyFieldList,
      _hiddenAddressNameConfig,
    );
  }

  String _getSelectedLovItemNameByKey(String key) {
    if (key == "market_name") {
      return _selectedMarket?.marketName.trim() ?? "";
    }

    return _selectedLovValues[key]?.lovItemName.trim() ?? "";
  }

  Map<String, dynamic> _buildDirectSaveFields() {
    final marketId = _selectedMarket?.id.trim() ?? "";
    final marketName = _getSelectedLovItemNameByKey("market_name");
    final companyName = _getSelectedLovItemNameByKey("company_name");
    final productCategory =
    _getSelectedLovItemNameByKey("product_category");
    final productName = _getSelectedLovItemNameByKey("product_name");
    final marketAddress = _getSelectedMarketAddress();
    final marketShare = _marketShareController.text.trim();
    final marketSize = _marketSizeController.text.trim();

    return {
      // Different ORDS handlers sometimes read different naming styles.
      // Extra JSON keys are ignored by APEX_JSON when not used.
      "MARKET_ID": marketId,
      "marketId": marketId,
      "marketID": marketId,
      "market_id": marketId,
      "marketid": marketId,
      "P_MARKET_ID": marketId,
      "p_market_id": marketId,
      "Market ID": marketId,
      "MARKET_NAME": marketName,
      "marketName": marketName,
      "market_name": marketName,
      "COMPANY_NAME": companyName,
      "companyName": companyName,
      "company_name": companyName,
      "PRODUCT_CATEGORY": productCategory,
      "productCategory": productCategory,
      "product_category": productCategory,
      "PRODUCT_NAME": productName,
      "productName": productName,
      "product_name": productName,
      // Selected market-er actual FULL_ADDRESS MARKET_FULL_ADDRESS alias-e pathano hocche.
      "ADDRESS_NAME": marketAddress,
      "addressName": marketAddress,
      "address_name": marketAddress,
      "Address Name": marketAddress,
      "MARKET_FULL_ADDRESS": marketAddress,
      "marketFullAddress": marketAddress,
      "market_full_address": marketAddress,
      "FULL_ADDRESS": marketAddress,
      "fullAddress": marketAddress,
      "full_address": marketAddress,
      "MARKET_ADDRESS": marketAddress,
      "marketAddress": marketAddress,
      "market_address": marketAddress,
      "LATITUDE": _selectedMarket?.latitude ?? "",
      "latitude": _selectedMarket?.latitude ?? "",
      "LONGITUDE": _selectedMarket?.longitude ?? "",
      "longitude": _selectedMarket?.longitude ?? "",
      "DISTRICT_NAME": _selectedMarket?.districtName ?? "",
      "districtName": _selectedMarket?.districtName ?? "",
      "THANA_NAME": _selectedMarket?.thanaName ?? "",
      "thanaName": _selectedMarket?.thanaName ?? "",
      "SALES_ZONE": _selectedMarket?.salesZone ?? "",
      "salesZone": _selectedMarket?.salesZone ?? "",
      "MARKET_SHARE": marketShare,
      "marketShare": marketShare,
      "market_share": marketShare,
      "MARKET_SIZE": marketSize,
      "marketSize": marketSize,
      "market_size": marketSize,
    };
  }

  List<Map<String, dynamic>> _buildFieldValues() {
    final values = _requiredFieldConfigs.map((config) {
      final field = _fieldByConfigKey(config.key);
      _LovItem? selectedLov = _selectedLovValues[config.key];

      String value = "";

      if (config.key == "market_name") {
        final marketId = _selectedMarket?.id.trim() ?? "";
        final marketName = _selectedMarket?.marketName.trim() ?? "";
        value = marketName;

        // Market Name এখন APPS.OPM392_SURVEY_MASTER table থেকে আসে, LOV table থেকে না।
        // কিন্তু পুরোনো save API যদি FIELD_VALUES এর LOV_ID/LOV_ITEM_NO থেকে MARKET_ID পড়ে,
        // তাহলে MARKET_ID null হবে। তাই selected market id কে LOV_ID/LOV_ITEM_NO হিসেবেও পাঠানো হচ্ছে।
        if (marketId.isNotEmpty || marketName.isNotEmpty) {
          selectedLov = _LovItem(
            lovId: marketId,
            fieldApiName: "market_name",
            lovItemNo: marketId,
            lovItemName: marketName,
            active: "Y",
          );
        }
      } else if (config.key == "market_share") {
        value = _marketShareController.text.trim();
      } else if (config.key == "market_size") {
        value = _marketSizeController.text.trim();
      } else {
        value = selectedLov?.lovItemName.trim() ?? "";
      }

      final map = _buildFieldValueMap(
        config: config,
        field: field,
        value: value,
        selectedLov: selectedLov,
      );

      if (config.key == "market_name") {
        final marketId = _selectedMarket?.id.trim() ?? "";
        map["MARKET_ID"] = marketId;
        map["marketId"] = marketId;
        map["market_id"] = marketId;
      }

      return map;
    }).toList();

    // Address field UI theke hidden, kintu backend-er MARKET_FULL_ADDRESS column-er jonno
    // selected market-er actual FULL_ADDRESS pathano hocche.
    final addressNameValue = _getSelectedMarketAddress();
    final addressField = _findHiddenAddressNameField();

    values.add(
      _buildFieldValueMap(
        config: _hiddenAddressNameConfig,
        field: addressField,
        value: addressNameValue,
      ),
    );

    return values;
  }

  Future<void> _saveData() async {
    if (_isSaving) return;

    if (!_hasValidRole) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Only an active ADMIN or USER can save survey data.",
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (_selectedMarket == null || _selectedMarket!.id.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Market ID not found. Please reload and select market again.",
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_getSelectedMarketAddress().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Selected market address not found. Please update/reload the market and try again.",
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Form clear হওয়ার আগে selected data snapshot করে রাখা হচ্ছে।
    final savedItemSnapshot = _SavedSurveyItem(
      entryId: "",
      marketId: _selectedMarket?.id.trim() ?? "",
      marketName: _selectedMarket?.marketName.trim() ?? "",
      marketAddress: _getSelectedMarketAddress(),
      companyName:
      _selectedLovValues["company_name"]?.lovItemName.trim() ?? "",
      productCategory:
      _selectedLovValues["product_category"]?.lovItemName.trim() ?? "",
      productName:
      _selectedLovValues["product_name"]?.lovItemName.trim() ?? "",
      marketSize: _marketSizeController.text.trim(),
      marketShare: _marketShareController.text.trim(),
      savedAt: DateTime.now(),
    );

    setState(() {
      _isSaving = true;
    });

    try {
      FocusScope.of(context).unfocus();

      final directFields = _buildDirectSaveFields();

      final body = {
        "SURVEY_TYPE_ID": _selectedSurveyTypeId ?? "",
        "SURVEY_TYPE_NAME": _selectedSurveyTypeName ?? "",
        "USER_ID": _loggedUserId,
        "CREATED_BY": _loggedUserId,
        ...directFields,
        "FIELD_VALUES": _buildFieldValues(),
      };

      final result = await _postSurveyDetailItemData(body: body);

      if (!mounted) return;

      final message = result["message"]?.toString() ??
          "Survey detail item saved successfully.";
      final entryId = result["entry_id"]?.toString() ?? "";

      // API সফল হলে সর্বশেষ saved item list-এর উপরে দেখাবে।
      setState(() {
        _savedSurveyItems.insert(
          0,
          savedItemSnapshot.copyWith(entryId: entryId),
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            entryId.isEmpty ? message : "$message Entry ID: $entryId",
          ),
          backgroundColor: Colors.green,
        ),
      );

      _clearAfterSuccessfulSave();
    } catch (e, s) {
      debugPrint("Save error: $e");
      debugPrint("$s");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Save failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  /// Save সফল হওয়ার পরে শুধু নতুন entry-র পরিবর্তনশীল field clear হবে।
  /// Selected Market এবং Market Size অপরিবর্তিত থাকবে।
  void _clearAfterSuccessfulSave() {
    setState(() {
      _selectedLovValues.clear();
      _marketShareController.clear();
    });

    FocusScope.of(context).unfocus();
  }

  /// Clear button চাপলে সম্পূর্ণ form reset হবে।
  void _clearForm() {
    setState(() {
      _selectedLovValues.clear();
      _selectedMarket = null;
      _marketShareController.clear();
      _marketSizeController.clear();
    });

    FocusScope.of(context).unfocus();
    _formKey.currentState?.reset();
  }

  bool get _isPageBusy {
    return _isLoadingUserRole ||
        _isLoadingPage ||
        _isSaving ||
        _isAddingLovItem;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: "opm45${widget.fromName}"),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshPageData,
          child: Form(
            key: _formKey,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                _buildRoleStatusCard(),
                const SizedBox(height: 16),
                if (_hasValidRole) ...[
                  const Text(
                    "Market Information",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (_isLoadingPage) ...[
                    const LinearProgressIndicator(),
                    const SizedBox(height: 12),
                  ],
                  if (_pageError != null) ...[
                    _buildErrorCard(
                      message: _pageError!,
                      onRetry: _loadPageData,
                    ),
                    const SizedBox(height: 12),
                  ],
                  _buildMarketNameDropdown(),
                  const SizedBox(height: 14),
                  _buildNumberField(
                    config: _requiredFieldConfigs[5],
                    controller: _marketSizeController,
                  ),
                  const SizedBox(height: 14),
                  _buildLovField(_requiredFieldConfigs[1]),
                  const SizedBox(height: 14),
                  _buildLovField(_requiredFieldConfigs[2]),
                  const SizedBox(height: 14),
                  _buildLovField(_requiredFieldConfigs[3]),
                  const SizedBox(height: 14),
                  _buildNumberField(
                    config: _requiredFieldConfigs[4],
                    controller: _marketShareController,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isPageBusy ? null : _clearForm,
                          icon: const Icon(Icons.clear),
                          label: const Text("Clear"),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed:
                          (_isPageBusy || _pageError != null)
                              ? null
                              : _saveData,
                          icon:
                          _isSaving
                              ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                              : const Icon(Icons.save),
                          label: Text(_isSaving ? "Saving..." : "Save"),
                          style: _positiveButtonStyle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildSavedSurveyList(),
                ] else if (!_isLoadingUserRole) ...[
                  Card(
                    color: Colors.red.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        _roleError ??
                            "No valid ADMIN or USER role found for this account.",
                        style: TextStyle(
                          color: Colors.red.shade800,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSavedSurveyList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                "Added Items",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                "${_savedSurveyItems.length}",
                style: TextStyle(
                  color: Colors.green.shade800,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_savedSurveyItems.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.table_rows_outlined,
                  size: 38,
                  color: Colors.grey,
                ),
                SizedBox(height: 8),
                Text(
                  "No item added yet",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "Successfully saved items will appear in this table.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(10),
            ),
            clipBehavior: Clip.antiAlias,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: MaterialStatePropertyAll(
                  Colors.green.shade50,
                ),
                headingTextStyle: TextStyle(
                  color: Colors.green.shade900,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
                dataTextStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                columnSpacing: 24,
                horizontalMargin: 14,
                dividerThickness: 0.8,
                columns: const [
                  DataColumn(label: Text("Company")),
                  DataColumn(label: Text("Category")),
                  DataColumn(
                    label: Text("Market Share"),
                    numeric: true,
                  ),
                ],
                rows: List<DataRow>.generate(
                  _savedSurveyItems.length,
                      (index) {
                    final item = _savedSurveyItems[index];

                    return DataRow(
                      cells: [
                        DataCell(_buildTableText(item.companyName)),
                        DataCell(_buildTableText(item.productCategory)),
                        DataCell(_buildTableText(item.marketShare)),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTableText(
      String value, {
        double maxWidth = 150,
      }) {
    final displayValue = value.trim().isEmpty ? "N/A" : value.trim();

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Tooltip(
        message: displayValue,
        child: Text(
          displayValue,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  String _formatSavedTime(DateTime dateTime) {
    String twoDigits(int value) => value.toString().padLeft(2, "0");

    return "${twoDigits(dateTime.day)}-${twoDigits(dateTime.month)}-"
        "${dateTime.year} ${twoDigits(dateTime.hour)}:"
        "${twoDigits(dateTime.minute)}:${twoDigits(dateTime.second)}";
  }

  Widget _buildRoleStatusCard() {
    if (_isLoadingUserRole) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(14),
          child: Row(
            children: [
              SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 12),
              Expanded(child: Text("User permission loading...")),
            ],
          ),
        ),
      );
    }

    if (_roleError != null || !_hasValidRole) {
      return Card(
        color: Colors.red.shade50,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lock_outline, color: Colors.red.shade700),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _roleError ?? "No valid role found.",
                      style: TextStyle(
                        color: Colors.red.shade800,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed:
                _isLoadingUserRole ? null : _refreshPageData,
                icon: const Icon(Icons.refresh),
                label: const Text("Retry Permission"),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      color: _isAdmin ? Colors.green.shade50 : Colors.blue.shade50,
      child: ListTile(
        leading: Icon(
          _isAdmin ? Icons.admin_panel_settings : Icons.person_outline,
          color:
          _isAdmin ? Colors.green.shade700 : Colors.blue.shade700,
        ),
        title: Text("Role: $_normalizedRole"),
        subtitle: Text(
          _isAdmin
              ? "You can enter/save data and add dropdown items."
              : "You can enter and save data. Dropdown item management is admin-only.",
        ),
      ),
    );
  }

  Widget _buildMarketNameDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<_MarketListItem>(
          value: _selectedMarket,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: "Market Name",
            hintText: _isLoadingMarketList
                ? "Market loading..."
                : _marketList.isEmpty
                ? "No market found"
                : "Select Market Name",
            border: const OutlineInputBorder(),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            suffixIcon: _isLoadingMarketList
                ? const Padding(
              padding: EdgeInsets.all(14),
              child: SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
                : IconButton(
              tooltip: "Reload Market List",
              icon: const Icon(Icons.refresh),
              onPressed: _loadMarketList,
            ),
          ),
          items: _marketList.map((market) {
            return DropdownMenuItem<_MarketListItem>(
              value: market,
              child: Text(
                market.marketName,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (_isPageBusy || _isLoadingMarketList || _marketList.isEmpty)
              ? null
              : (value) {
            if (value == null) return;

            setState(() {
              _selectedMarket = value;
            });

            debugPrint(
              "Selected Market => "
                  "ID: ${value.id}, "
                  "MARKET_NAME: ${value.marketName}, "
                  "SALES_ZONE: ${value.salesZone}",
            );
          },
          validator: (value) {
            if (_isLoadingMarketList) {
              return "Market list is loading. Please wait.";
            }

            if (_marketListError != null) {
              return "Market list load failed. Please reload.";
            }

            if (value == null) {
              return "Market Name is required.";
            }

            if (value.id.trim().isEmpty) {
              return "Market ID not found. Please reload market list.";
            }

            return null;
          },
        ),
        if (_marketListError != null) ...[
          const SizedBox(height: 8),
          _buildErrorCard(
            message: _marketListError!,
            onRetry: _loadMarketList,
          ),
        ],
        // if (_selectedMarket != null) ...[
        //   const SizedBox(height: 8),
        //   _buildSelectedMarketInfo(_selectedMarket!),
        // ],
      ],
    );
  }

  // Widget _buildSelectedMarketInfo(_MarketListItem market) {
  //   return Container(
  //     padding: const EdgeInsets.all(12),
  //     decoration: BoxDecoration(
  //       color: Colors.green.shade50,
  //       borderRadius: BorderRadius.circular(8),
  //       border: Border.all(color: Colors.green.shade200),
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         _buildInfoRow(
  //           label: "Market ID",
  //           value: market.id,
  //         ),
  //         _buildInfoRow(
  //           label: "Address",
  //           value: market.fullAddress,
  //         ),
  //         _buildInfoRow(
  //           label: "District",
  //           value: market.districtName,
  //         ),
  //         _buildInfoRow(
  //           label: "Thana",
  //           value: market.thanaName,
  //         ),
  //         _buildInfoRow(
  //           label: "Sales Zone",
  //           value: market.salesZone,
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildInfoRow({
    required String label,
    required String value,
  }) {
    final displayValue = value.trim().isEmpty ? "N/A" : value.trim();

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              displayValue,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard({
    required String message,
    required VoidCallback onRetry,
  }) {
    return Card(
      color: Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.error_outline, color: Colors.red.shade700),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    message,
                    style: TextStyle(
                      color: Colors.red.shade800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text("Retry"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLovField(_RequiredFieldConfig config) {
    final field = _fieldByConfigKey(config.key);
    final items = field?.lovList ?? <_LovItem>[];
    final selectedValue = _safeSelectedLov(
      key: config.key,
      items: items,
    );
    final selectedValueKey = selectedValue == null
        ? "empty"
        : "${selectedValue.lovId}_${selectedValue.lovItemNo}";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<_LovItem>(
          key: ValueKey<String>(
            "lov_${config.key}_$selectedValueKey",
          ),
          value: selectedValue,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: config.labelName,
            hintText: items.isEmpty
                ? "No LOV item found"
                : "Select ${config.labelName}",
            border: const OutlineInputBorder(),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
          items: items.map((lov) {
            return DropdownMenuItem<_LovItem>(
              value: lov,
              child: Text(
                lov.lovItemName,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (_isPageBusy || items.isEmpty)
              ? null
              : (value) {
            if (value == null) return;

            setState(() {
              _selectedLovValues[config.key] = value;
            });

            debugPrint(
              "Selected LOV => "
                  "Field: ${config.labelName}, "
                  "FIELD_API_NAME: ${field?.fieldApiName ?? config.fieldApiName}, "
                  "LOV_ID: ${value.lovId}, "
                  "LOV_ITEM_NO: ${value.lovItemNo}, "
                  "LOV_ITEM_NAME: ${value.lovItemName}",
            );
          },
          validator: (value) {
            if (field == null) {
              return "${config.labelName} field not ready.";
            }

            if (value == null) {
              return "${config.labelName} is required.";
            }

            return null;
          },
        ),
        if (_isAdmin) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed:
              (_isPageBusy || field == null)
                  ? null
                  : () => _showAddLovItemDialog(
                config: config,
                field: field,
              ),
              icon:
              _isAddingLovItem
                  ? const SizedBox(
                height: 16,
                width: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Icon(Icons.add),
              label: Text(
                _isAddingLovItem ? "Adding LOV..." : "Add LOV Item",
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildNumberField({
    required _RequiredFieldConfig config,
    required TextEditingController controller,
  }) {
    return TextFormField(
      controller: controller,
      enabled: !_isPageBusy,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: config.labelName,
        hintText: "Enter ${config.labelName}",
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
      validator: (value) {
        final text = value?.trim() ?? "";

        if (text.isEmpty) {
          return "${config.labelName} is required.";
        }

        final number = double.tryParse(text.replaceAll(",", ""));

        if (number == null) {
          return "Enter valid number.";
        }

        return null;
      },
    );
  }
}

class _MarketListItem {
  final String id;
  final String userId;
  final String marketName;
  final String fullAddress;
  final String latitude;
  final String longitude;
  final String districtName;
  final String thanaName;
  final String inactive;
  final String inactiveId;
  final String salesZone;
  final String salesZoneId;
  final String createdBy;
  final String createdAt;
  final String status;

  const _MarketListItem({
    required this.id,
    required this.userId,
    required this.marketName,
    required this.fullAddress,
    required this.latitude,
    required this.longitude,
    required this.districtName,
    required this.thanaName,
    required this.inactive,
    required this.inactiveId,
    required this.salesZone,
    required this.salesZoneId,
    required this.createdBy,
    required this.createdAt,
    required this.status,
  });

  static String _read(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];

      if (value != null) {
        final text = value.toString().trim();

        if (text.isNotEmpty) {
          return text;
        }
      }
    }

    return "";
  }

  factory _MarketListItem.fromJson(Map<String, dynamic> json) {
    return _MarketListItem(
      id: _read(json, [
        "id",
        "ID",
        "marketId",
        "MARKET_ID",
        "market_id",
        "marketID",
        "MARKETID",
        "marketid",
        "p_market_id",
        "P_MARKET_ID",
      ]),
      userId: _read(json, ["userId", "USER_ID", "user_id"]),
      marketName: _read(json, ["marketName", "MARKET_NAME", "market_name"]),
      fullAddress: _read(json, ["fullAddress", "FULL_ADDRESS", "full_address"]),
      latitude: _read(json, ["latitude", "LATITUDE"]),
      longitude: _read(json, ["longitude", "LONGITUDE"]),
      districtName: _read(json, ["districtName", "DISTRICT_NAME", "district_name"]),
      thanaName: _read(json, ["thanaName", "THANA_NAME", "thana_name"]),
      inactive: _read(json, ["inactive", "INACTIVE"]),
      inactiveId: _read(json, ["inactiveId", "INACTIVE_ID", "inactive_id"]),
      salesZone: _read(json, ["salesZone", "SALES_ZONE", "sales_zone"]),
      salesZoneId: _read(json, ["salesZoneId", "SALES_ZONE_ID", "sales_zone_id"]),
      createdBy: _read(json, ["createdBy", "CREATED_BY", "created_by"]),
      createdAt: _read(json, ["createdAt", "CREATED_AT", "created_at"]),
      status: _read(json, ["status", "STATUS"]),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    if (other is! _MarketListItem) return false;

    if (id.trim().isNotEmpty && other.id.trim().isNotEmpty) {
      return other.id == id;
    }

    return other.marketName == marketName &&
        other.fullAddress == fullAddress &&
        other.latitude == latitude &&
        other.longitude == longitude;
  }

  @override
  int get hashCode {
    if (id.trim().isNotEmpty) {
      return id.hashCode;
    }

    return Object.hash(marketName, fullAddress, latitude, longitude);
  }
}

class _RequiredFieldConfig {
  final String key;
  final String labelName;
  final String fieldName;
  final String fieldType;
  final String fieldApiName;

  const _RequiredFieldConfig({
    required this.key,
    required this.labelName,
    required this.fieldName,
    required this.fieldType,
    required this.fieldApiName,
  });

  bool get isLov {
    return fieldType.trim().toLowerCase() == "lov";
  }

  bool get isNumber {
    return fieldType.trim().toLowerCase() == "number";
  }
}

class _SurveyType {
  final String surveyTypeId;
  final String surveyTypeName;
  final String surveyTypeDescription;
  final String active;

  const _SurveyType({
    required this.surveyTypeId,
    required this.surveyTypeName,
    required this.surveyTypeDescription,
    required this.active,
  });

  int get surveyTypeIdAsNumber {
    return int.tryParse(surveyTypeId) ?? 0;
  }

  factory _SurveyType.fromJson(Map<String, dynamic> json) {
    return _SurveyType(
      surveyTypeId: json["SURVEY_TYPE_ID"]?.toString() ??
          json["survey_type_id"]?.toString() ??
          "",
      surveyTypeName: json["SURVEY_TYPE_NAME"]?.toString() ??
          json["survey_type_name"]?.toString() ??
          "",
      surveyTypeDescription: json["SURVEY_TYPE_DESCRIPTION"]?.toString() ??
          json["survey_type_description"]?.toString() ??
          "",
      active: json["ACTIVE"]?.toString() ??
          json["active"]?.toString() ??
          "",
    );
  }
}

class _SurveyTypeField {
  final String id;
  final String surveyTypeId;
  final int sequenceNo;
  final String labelName;
  final String fieldName;
  final String fieldType;
  final String fieldApiName;
  final String active;
  final List<_LovItem> lovList;

  const _SurveyTypeField({
    required this.id,
    required this.surveyTypeId,
    required this.sequenceNo,
    required this.labelName,
    required this.fieldName,
    required this.fieldType,
    required this.fieldApiName,
    required this.active,
    required this.lovList,
  });

  bool get isLov {
    return fieldType.trim().toLowerCase() == "lov";
  }

  bool get isNumber {
    return fieldType.trim().toLowerCase() == "number";
  }

  String get fieldKey {
    if (id.trim().isNotEmpty) {
      return id;
    }

    if (fieldName.trim().isNotEmpty) {
      return fieldName;
    }

    return sequenceNo.toString();
  }

  factory _SurveyTypeField.fromJson(Map<String, dynamic> json) {
    final seqnNoText = json["SEQN_NO"]?.toString() ??
        json["seqn_no"]?.toString() ??
        "0";

    final rawLovList = json["lov_list"] ?? json["LOV_LIST"];

    final lovList = rawLovList is List
        ? rawLovList
        .where((item) => item is Map)
        .map((item) {
      return _LovItem.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    })
        .where((item) => item.lovItemName.trim().isNotEmpty)
        .toList()
        : <_LovItem>[];

    return _SurveyTypeField(
      id: json["ID"]?.toString() ?? json["id"]?.toString() ?? "",
      surveyTypeId: json["SURVEY_TYPE_ID"]?.toString() ??
          json["survey_type_id"]?.toString() ??
          "",
      sequenceNo: int.tryParse(seqnNoText) ?? 0,
      labelName: json["LABEL_NAME"]?.toString() ??
          json["label_name"]?.toString() ??
          "",
      fieldName: json["FIELD_NAME"]?.toString() ??
          json["field_name"]?.toString() ??
          "",
      fieldType: json["FIELD_TYPE"]?.toString() ??
          json["field_type"]?.toString() ??
          "text",
      fieldApiName: json["FIELD_API_NAME"]?.toString() ??
          json["field_api_name"]?.toString() ??
          "",
      active: json["ACTIVE"]?.toString() ??
          json["active"]?.toString() ??
          "",
      lovList: lovList,
    );
  }
}

class _LovItem {
  final String lovId;
  final String fieldApiName;
  final String lovItemNo;
  final String lovItemName;
  final String active;

  const _LovItem({
    required this.lovId,
    required this.fieldApiName,
    required this.lovItemNo,
    required this.lovItemName,
    required this.active,
  });

  factory _LovItem.fromJson(Map<String, dynamic> json) {
    return _LovItem(
      lovId: json["LOV_ID"]?.toString() ??
          json["lov_id"]?.toString() ??
          "",
      fieldApiName: json["FIELD_API_NAME"]?.toString() ??
          json["field_api_name"]?.toString() ??
          "",
      lovItemNo: json["LOV_ITEM_NO"]?.toString() ??
          json["lov_item_no"]?.toString() ??
          "",
      lovItemName: json["LOV_ITEM_NAME"]?.toString() ??
          json["lov_item_name"]?.toString() ??
          "",
      active: json["ACTIVE"]?.toString() ??
          json["active"]?.toString() ??
          "",
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is _LovItem &&
        other.lovId == lovId &&
        other.fieldApiName == fieldApiName &&
        other.lovItemNo == lovItemNo &&
        other.lovItemName == lovItemName;
  }

  @override
  int get hashCode {
    return Object.hash(
      lovId,
      fieldApiName,
      lovItemNo,
      lovItemName,
    );
  }
}

class _SavedSurveyItem {
  final String entryId;
  final String marketId;
  final String marketName;
  final String marketAddress;
  final String companyName;
  final String productCategory;
  final String productName;
  final String marketSize;
  final String marketShare;
  final DateTime savedAt;

  const _SavedSurveyItem({
    required this.entryId,
    required this.marketId,
    required this.marketName,
    required this.marketAddress,
    required this.companyName,
    required this.productCategory,
    required this.productName,
    required this.marketSize,
    required this.marketShare,
    required this.savedAt,
  });

  _SavedSurveyItem copyWith({String? entryId}) {
    return _SavedSurveyItem(
      entryId: entryId ?? this.entryId,
      marketId: marketId,
      marketName: marketName,
      marketAddress: marketAddress,
      companyName: companyName,
      productCategory: productCategory,
      productName: productName,
      marketSize: marketSize,
      marketShare: marketShare,
      savedAt: savedAt,
    );
  }
}

