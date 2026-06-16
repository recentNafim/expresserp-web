//
//
//
//
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
// import 'package:pran_rfl_erp/config/app_config.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'models/firm_plan_order_item.dart';
// import 'models/recipe_item.dart';
// import 'models/shift_item.dart';
//
//
// class SublineItem {
//   const SublineItem({
//     required this.subline,
//     this.capacity,
//     this.organizationId,
//     this.slno,
//   });
//
//   final String subline;
//   final num? capacity;
//   final int? organizationId;
//   final int? slno;
//
//   String get value => subline;
//   String get displayName => subline;
//   String get selectedText => subline;
//
//   String get detailsText {
//     final List<String> parts = [];
//
//     if (capacity != null) {
//       parts.add("Capacity: $capacity");
//     }
//
//     if (organizationId != null) {
//       parts.add("Org ID: $organizationId");
//     }
//
//     if (slno != null) {
//       parts.add("SL: $slno");
//     }
//
//     return parts.join(" | ");
//   }
//
//   factory SublineItem.fromJson(Map<dynamic, dynamic> json) {
//     return SublineItem(
//       subline: _readStaticString(json, const [
//         "subline",
//         "SUBLINE",
//         "Subline",
//         "SUB_LINE",
//         "sub_line",
//       ]),
//       capacity: _readStaticNum(json, const [
//         "CAPACITY",
//         "capacity",
//       ]),
//       organizationId: _readStaticInt(json, const [
//         "ORGANIZATION_ID",
//         "organization_id",
//         "organizationId",
//       ]),
//       slno: _readStaticInt(json, const [
//         "slno",
//         "SLNO",
//         "SL_NO",
//         "sl_no",
//       ]),
//     );
//   }
//
//   static String _readStaticString(
//       Map<dynamic, dynamic> map,
//       List<String> keys,
//       ) {
//     for (final String key in keys) {
//       if (map.containsKey(key)) {
//         final String text = (map[key] ?? "").toString().trim();
//         if (text.isNotEmpty && text.toLowerCase() != "null") {
//           return text;
//         }
//       }
//     }
//
//     final Map<String, dynamic> lowerMap = {};
//     map.forEach((dynamic key, dynamic value) {
//       lowerMap[key.toString().toLowerCase()] = value;
//     });
//
//     for (final String key in keys) {
//       final dynamic value = lowerMap[key.toLowerCase()];
//       final String text = (value ?? "").toString().trim();
//       if (text.isNotEmpty && text.toLowerCase() != "null") {
//         return text;
//       }
//     }
//
//     return "";
//   }
//
//   static int? _readStaticInt(
//       Map<dynamic, dynamic> map,
//       List<String> keys,
//       ) {
//     final String text = _readStaticString(map, keys);
//     if (text.isEmpty) return null;
//     return int.tryParse(text);
//   }
//
//   static num? _readStaticNum(
//       Map<dynamic, dynamic> map,
//       List<String> keys,
//       ) {
//     final String text = _readStaticString(map, keys);
//     if (text.isEmpty) return null;
//     return num.tryParse(text);
//   }
// }
//
// class SublineResponse {
//   const SublineResponse({
//     required this.statusCode,
//     required this.message,
//     required this.sublineList,
//   });
//
//   final int statusCode;
//   final String message;
//   final List<SublineItem> sublineList;
//
//   factory SublineResponse.fromJson(Map<String, dynamic> json) {
//     final dynamic rawList = json['subline'] ?? json['SUBLINE'];
//     final List<SublineItem> items = [];
//
//     if (rawList is List) {
//       for (final dynamic item in rawList) {
//         if (item is Map) {
//           final SublineItem sublineItem = SublineItem.fromJson(item);
//
//           if (sublineItem.subline.trim().isNotEmpty) {
//             items.add(sublineItem);
//           }
//         }
//       }
//     }
//
//     final Map<String, SublineItem> uniqueMap = {};
//     for (final SublineItem item in items) {
//       uniqueMap[item.subline.trim().toUpperCase()] = item;
//     }
//
//     return SublineResponse(
//       statusCode: int.tryParse((json['status_code'] ?? '').toString()) ?? 0,
//       message: (json['message'] ?? '').toString().trim(),
//       sublineList: uniqueMap.values.toList(),
//     );
//   }
// }
//
// class OpmC40Screen extends StatelessWidget {
//   const OpmC40Screen({super.key, required this.fromName});
//
//   static const String routeName = "OPM-C-40-SCREEN";
//   static const String routePath = "/OPM-C-40-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return _OpmC40Body(fromName: fromName);
//   }
// }
//
// class _OpmC40Body extends StatefulWidget {
//   const _OpmC40Body({required this.fromName});
//
//   final String fromName;
//
//   @override
//   State<_OpmC40Body> createState() => _OpmC40BodyState();
// }
//
// class _OpmC40BodyState extends State<_OpmC40Body> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   final TextEditingController _shiftController = TextEditingController();
//   final TextEditingController _hrController = TextEditingController();
//   final TextEditingController _sublineController = TextEditingController();
//
//   UserInfoModel? loggedUser;
//
//   late final AppConfig _config;
//   late final String _baseUrl;
//
//   bool _isLoading = false;
//   bool _isRecipeLoading = false;
//
//   bool _isShiftLoading = false;
//   String? _shiftErrorMessage;
//   List<ShiftItem> _shiftList = [];
//   ShiftItem? _selectedShift;
//
//   bool _isSublineLoading = false;
//   String? _sublineErrorMessage;
//   List<SublineItem> _sublineList = [];
//   SublineItem? _selectedSubline;
//
//   bool _isFpoCreateLoading = false;
//   bool _isFpoConfirmDialogOpen = false;
//   String? _creatingRecipeKey;
//
//   String? _errorMessage;
//   String? _recipeErrorMessage;
//   String? _recipeSuccessMessage;
//
//   String? _fpoCreateSuccessMessage;
//   String? _fpoCreateErrorMessage;
//
//   List<FirmPlanOrderItem> _joList = [];
//   FirmPlanOrderItem? _selectedJoItem;
//
//   List<RecipeItem> _recipeList = [];
//
//   String _companyText = "";
//   bool _isPranCompanyValue = false;
//
//   bool get _isPranCompany => _isPranCompanyValue;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _config = getService<AppConfig>();
//     _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');
//
//     final UserInfoModel? user =
//         context.read<LoggedUserInfoCubit>().state.userInfoModel;
//
//     loggedUser = user;
//
//     if (user != null) {
//       _syncCompanyFromUser(user);
//     } else {
//       _isPranCompanyValue = _resolveIsPranCompany();
//     }
//
//     debugPrint("✅ OPM-C-40 FINAL DYNAMIC BASE URL FROM CONFIG => $_baseUrl");
//     debugPrint("✅ OPM-C-40 APP CONFIG TYPE => ${_config.runtimeType}");
//     debugPrint("✅ OPM-C-40 LOGGED USER COMPANY TEXT => $_companyText");
//     debugPrint("✅ OPM-C-40 IS PRAN COMPANY => $_isPranCompanyValue");
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!mounted) return;
//       _getFirmPlanOrderData();
//       _getShiftList();
//     });
//   }
//
//   @override
//   void dispose() {
//     _shiftController.dispose();
//     _hrController.dispose();
//     _sublineController.dispose();
//     super.dispose();
//   }
//
//   Uri _u(String path, {Map<String, dynamic>? query}) {
//     final String safePath = path.startsWith('/') ? path : '/$path';
//     final Uri uri = Uri.parse("$_baseUrl$safePath");
//
//     debugPrint("🌐 OPM-C-40 BASE URL => $_baseUrl");
//     debugPrint("🌐 OPM-C-40 REQUEST URI BEFORE QUERY => $uri");
//
//     if (query == null) return uri;
//
//     final Uri finalUri = uri.replace(
//       queryParameters: query.map(
//             (key, value) => MapEntry(key, value.toString()),
//       ),
//     );
//
//     debugPrint("🌐 OPM-C-40 FINAL REQUEST URI => $finalUri");
//
//     return finalUri;
//   }
//
//   void _syncCompanyFromUser(UserInfoModel user) {
//     final String text = _readCompanyTextFromUser(user);
//
//     if (text.trim().isNotEmpty) {
//       _companyText = text.trim();
//     }
//
//     _isPranCompanyValue = _resolveIsPranCompany();
//
//     if (!_isPranCompanyValue) {
//       _sublineController.clear();
//       _selectedSubline = null;
//       _sublineList = [];
//       _sublineErrorMessage = null;
//       _isSublineLoading = false;
//     }
//
//     debugPrint("========== OPM-C-40 COMPANY SYNC ==========");
//     debugPrint("companyText: $_companyText");
//     debugPrint("configType: ${_config.runtimeType}");
//     debugPrint("isPranCompany: $_isPranCompanyValue");
//     debugPrint("==========================================");
//   }
//
//   bool _resolveIsPranCompany() {
//     final String company = _companyText.trim().toUpperCase();
//
//     if (company.contains("RFL")) {
//       return false;
//     }
//
//     if (company.contains("PRAN")) {
//       return true;
//     }
//
//     final String configType = _config.runtimeType.toString().toUpperCase();
//
//     if (configType.contains("RFL")) {
//       return false;
//     }
//
//     if (configType.contains("PRAN")) {
//       return true;
//     }
//
//     return false;
//   }
//
//   String _readCompanyTextFromUser(UserInfoModel user) {
//     final dynamic dynamicUser = user;
//     final List<String> values = [];
//
//     void addValue(dynamic value) {
//       if (value == null) return;
//
//       final String text = value.toString().trim();
//
//       if (text.isNotEmpty && text.toLowerCase() != "null") {
//         values.add(text);
//       }
//     }
//
//     try {
//       addValue(dynamicUser.company);
//     } catch (_) {}
//
//     try {
//       addValue(dynamicUser.companyName);
//     } catch (_) {}
//
//     try {
//       addValue(dynamicUser.companyCode);
//     } catch (_) {}
//
//     try {
//       addValue(dynamicUser.companyShortName);
//     } catch (_) {}
//
//     try {
//       addValue(dynamicUser.compName);
//     } catch (_) {}
//
//     try {
//       addValue(dynamicUser.compCode);
//     } catch (_) {}
//
//     try {
//       addValue(dynamicUser.businessGroup);
//     } catch (_) {}
//
//     try {
//       addValue(dynamicUser.groupName);
//     } catch (_) {}
//
//     try {
//       addValue(dynamicUser.organizationName);
//     } catch (_) {}
//
//     try {
//       final dynamic jsonData = dynamicUser.toJson();
//
//       if (jsonData is Map) {
//         final List<String> keys = [
//           "company",
//           "companyName",
//           "company_name",
//           "companyCode",
//           "company_code",
//           "companyShortName",
//           "company_short_name",
//           "compName",
//           "comp_name",
//           "compCode",
//           "comp_code",
//           "businessGroup",
//           "business_group",
//           "groupName",
//           "group_name",
//           "organizationName",
//           "organization_name",
//         ];
//
//         for (final String key in keys) {
//           addValue(jsonData[key]);
//         }
//       }
//     } catch (_) {}
//
//     return values.join(" | ");
//   }
//
//   Future<void> _getShiftList() async {
//     if (_isShiftLoading) return;
//
//     if (!mounted) return;
//
//     setState(() {
//       _isShiftLoading = true;
//       _shiftErrorMessage = null;
//       _shiftList = [];
//       _selectedShift = null;
//       _shiftController.clear();
//     });
//
//     try {
//       final Uri url = _u('/ords/rpro/opm/batch/firm_plan_order_get_data');
//
//       debugPrint("========== OPM-C-40 SHIFT PUT API CALL START ==========");
//       debugPrint("URL: $url");
//       debugPrint("METHOD: PUT");
//       debugPrint("BODY => EMPTY BODY");
//       debugPrint("========== OPM-C-40 SHIFT PUT API CALL END ==========");
//
//       final http.Response response = await http.put(
//         url,
//         headers: const {
//           'Accept': 'application/json',
//         },
//       );
//
//       debugPrint("========== OPM-C-40 SHIFT PUT API RESPONSE START ==========");
//       debugPrint("Status Code: ${response.statusCode}");
//       _debugPrintLong("Response Body: ${response.body}");
//       debugPrint("========== OPM-C-40 SHIFT PUT API RESPONSE END ==========");
//
//       if (response.statusCode != 200) {
//         throw Exception("Server error: ${response.statusCode}");
//       }
//
//       final dynamic decoded = jsonDecode(response.body);
//
//       if (decoded is! Map<String, dynamic>) {
//         throw Exception("Invalid shift response.");
//       }
//
//       final ShiftResponse shiftResponse = ShiftResponse.fromJson(decoded);
//
//       if (shiftResponse.statusCode != 200) {
//         throw Exception(
//           shiftResponse.message.isNotEmpty
//               ? shiftResponse.message
//               : "Failed to load shift list.",
//         );
//       }
//
//       if (shiftResponse.shiftList.isEmpty) {
//         throw Exception("No shift data found from API.");
//       }
//
//       if (!mounted) return;
//
//       setState(() {
//         _shiftList = shiftResponse.shiftList;
//         _selectedShift = null;
//         _shiftController.clear();
//       });
//
//       debugPrint("========== OPM-C-40 SHIFT LIST ==========");
//       for (final ShiftItem item in shiftResponse.shiftList) {
//         debugPrint("CATEGORY_NAME => ${item.categoryName}");
//         debugPrint("HR_RATE => ${item.hrRate}");
//       }
//       debugPrint("========================================");
//     } catch (e) {
//       debugPrint("========== OPM-C-40 SHIFT PUT API ERROR ==========");
//       debugPrint(e.toString());
//
//       if (!mounted) return;
//
//       setState(() {
//         _shiftErrorMessage = e.toString().replaceFirst("Exception: ", "");
//       });
//
//       _showSnackBar(_shiftErrorMessage ?? "Shift load failed.");
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isShiftLoading = false;
//         });
//       }
//     }
//   }
//
//   Future<void> _getFirmPlanOrderData() async {
//     final UserInfoModel? user =
//         loggedUser ?? context.read<LoggedUserInfoCubit>().state.userInfoModel;
//
//     loggedUser = user;
//
//     if (user == null) {
//       if (!mounted) return;
//
//       setState(() {
//         _isLoading = false;
//         _errorMessage = "User information not found. Please login again.";
//         _joList = [];
//         _selectedJoItem = null;
//         _recipeList = [];
//         _recipeErrorMessage = null;
//         _recipeSuccessMessage = null;
//         _fpoCreateSuccessMessage = null;
//         _fpoCreateErrorMessage = null;
//         _sublineList = [];
//         _selectedSubline = null;
//         _sublineErrorMessage = null;
//         _isSublineLoading = false;
//         _sublineController.clear();
//       });
//
//       _showSnackBar("User information not found. Please login again.");
//       return;
//     }
//
//     _syncCompanyFromUser(user);
//
//     if (!mounted) return;
//
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//       _joList = [];
//       _selectedJoItem = null;
//       _recipeList = [];
//       _recipeErrorMessage = null;
//       _recipeSuccessMessage = null;
//       _fpoCreateSuccessMessage = null;
//       _fpoCreateErrorMessage = null;
//
//       if (!_isPranCompany) {
//         _sublineList = [];
//         _selectedSubline = null;
//         _sublineErrorMessage = null;
//         _isSublineLoading = false;
//         _sublineController.clear();
//       }
//     });
//
//     try {
//       final Uri url = _u(
//         '/ords/rpro/opm/batch/firm_plan_order_get_data',
//         query: {
//           'p_user_name': user.userId.toString(),
//         },
//       );
//
//       debugPrint("========== OPM-C-40 GET API CALL START ==========");
//       debugPrint("URL: $url");
//       debugPrint("p_user_name: ${user.userId}");
//       debugPrint("companyText: $_companyText");
//       debugPrint("isPranCompany: $_isPranCompany");
//       debugPrint("========== OPM-C-40 GET API CALL END ==========");
//
//       final http.Response response = await http.get(
//         url,
//         headers: const {
//           'Accept': 'application/json',
//         },
//       );
//
//       debugPrint("========== OPM-C-40 GET API RESPONSE START ==========");
//       debugPrint("Status Code: ${response.statusCode}");
//       _debugPrintLong("Response Body: ${response.body}");
//       debugPrint("========== OPM-C-40 GET API RESPONSE END ==========");
//
//       if (response.statusCode != 200) {
//         throw Exception("Server error: ${response.statusCode}");
//       }
//
//       final dynamic decoded = jsonDecode(response.body);
//
//       if (decoded is! Map<String, dynamic>) {
//         throw Exception("Invalid server response.");
//       }
//
//       final FirmPlanOrderResponse firmPlanOrderResponse =
//       FirmPlanOrderResponse.fromJson(decoded);
//
//       if (firmPlanOrderResponse.statusCode != 200) {
//         throw Exception(
//           firmPlanOrderResponse.message.isNotEmpty
//               ? firmPlanOrderResponse.message
//               : "Failed to load data.",
//         );
//       }
//
//       if (!mounted) return;
//
//       if (firmPlanOrderResponse.joList.isEmpty) {
//         setState(() {
//           _joList = [];
//           _selectedJoItem = null;
//           _errorMessage = "No pending job order data found.";
//           _sublineList = [];
//           _selectedSubline = null;
//           _sublineErrorMessage = null;
//           _isSublineLoading = false;
//           _sublineController.clear();
//         });
//         return;
//       }
//
//       final FirmPlanOrderItem firstItem = firmPlanOrderResponse.joList.first;
//
//       setState(() {
//         _joList = firmPlanOrderResponse.joList;
//         _selectedJoItem = firstItem;
//         _recipeList = [];
//         _recipeErrorMessage = null;
//         _recipeSuccessMessage = null;
//         _fpoCreateSuccessMessage = null;
//         _fpoCreateErrorMessage = null;
//
//         if (!_isPranCompany) {
//           _sublineList = [];
//           _selectedSubline = null;
//           _sublineErrorMessage = null;
//           _isSublineLoading = false;
//           _sublineController.clear();
//         }
//       });
//
//       if (_isPranCompany) {
//         _getSublineList(organizationCode: firstItem.orgCode);
//       }
//     } catch (e) {
//       debugPrint("========== OPM-C-40 GET API ERROR ==========");
//       debugPrint(e.toString());
//
//       if (!mounted) return;
//
//       setState(() {
//         _errorMessage = e.toString().replaceFirst("Exception: ", "");
//       });
//
//       _showSnackBar(_errorMessage ?? "Something went wrong.");
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }
//
//   Future<void> _getSublineList({String? organizationCode}) async {
//     if (_isSublineLoading) return;
//
//     final UserInfoModel? user =
//         loggedUser ?? context.read<LoggedUserInfoCubit>().state.userInfoModel;
//
//     loggedUser = user;
//
//     if (user == null) {
//       if (!mounted) return;
//
//       setState(() {
//         _isSublineLoading = false;
//         _sublineList = [];
//         _selectedSubline = null;
//         _sublineErrorMessage = "User information not found. Please login again.";
//         _sublineController.clear();
//       });
//
//       _showSnackBar("User information not found. Please login again.");
//       return;
//     }
//
//     _syncCompanyFromUser(user);
//
//     if (!_isPranCompany) {
//       if (!mounted) return;
//
//       setState(() {
//         _isSublineLoading = false;
//         _sublineList = [];
//         _selectedSubline = null;
//         _sublineErrorMessage = null;
//         _sublineController.clear();
//       });
//       return;
//     }
//
//     final String selectedOrganizationCode =
//     (organizationCode ?? _selectedJoItem?.orgCode ?? '').trim();
//
//     if (selectedOrganizationCode.isEmpty) {
//       if (!mounted) return;
//
//       setState(() {
//         _isSublineLoading = false;
//         _sublineList = [];
//         _selectedSubline = null;
//         _sublineErrorMessage =
//         "Please select job order item first to load subline.";
//         _sublineController.clear();
//       });
//
//       _showSnackBar("Please select job order item first to load subline.");
//       return;
//     }
//
//     if (!mounted) return;
//
//     setState(() {
//       _isSublineLoading = true;
//       _sublineErrorMessage = null;
//       _sublineList = [];
//       _selectedSubline = null;
//       _sublineController.clear();
//     });
//
//     try {
//       final Uri url = _u(
//         '/ords/rpro/opm/batch/firm_plan_order_get_data',
//         query: {
//           'p_user_name': user.userId.toString(),
//           'P_ORGANIZATION_CODE': selectedOrganizationCode,
//         },
//       );
//
//       debugPrint("========== OPM-C-40 SUBLINE DELETE API CALL START ==========");
//       debugPrint("URL: $url");
//       debugPrint("METHOD: DELETE");
//       debugPrint("p_user_name: ${user.userId}");
//       debugPrint("P_ORGANIZATION_CODE: $selectedOrganizationCode");
//       debugPrint("========== OPM-C-40 SUBLINE DELETE API CALL END ==========");
//
//       final http.Response response = await http.delete(
//         url,
//         headers: const {
//           'Accept': 'application/json',
//         },
//       );
//
//       debugPrint("========== OPM-C-40 SUBLINE DELETE API RESPONSE START ==========");
//       debugPrint("Status Code: ${response.statusCode}");
//       _debugPrintLong("Response Body: ${response.body}");
//       debugPrint("========== OPM-C-40 SUBLINE DELETE API RESPONSE END ==========");
//
//       if (response.statusCode != 200) {
//         throw Exception("Server error: ${response.statusCode}");
//       }
//
//       final dynamic decoded = jsonDecode(response.body);
//
//       if (decoded is! Map<String, dynamic>) {
//         throw Exception("Invalid subline response.");
//       }
//
//       final SublineResponse sublineResponse = SublineResponse.fromJson(decoded);
//
//       if (sublineResponse.statusCode != 200) {
//         throw Exception(
//           sublineResponse.message.isNotEmpty
//               ? sublineResponse.message
//               : "Failed to load subline list.",
//         );
//       }
//
//       if (sublineResponse.sublineList.isEmpty) {
//         throw Exception("No subline data found from API.");
//       }
//
//       if (!mounted) return;
//
//       setState(() {
//         _sublineList = sublineResponse.sublineList;
//         _selectedSubline = null;
//         _sublineController.clear();
//         _sublineErrorMessage = null;
//       });
//
//       debugPrint("========== OPM-C-40 SUBLINE LIST ==========");
//       for (final SublineItem item in sublineResponse.sublineList) {
//         debugPrint(
//           "SUBLINE => ${item.subline} | CAPACITY => ${item.capacity} | ORG_ID => ${item.organizationId} | SLNO => ${item.slno}",
//         );
//       }
//       debugPrint("===========================================");
//     } catch (e) {
//       debugPrint("========== OPM-C-40 SUBLINE DELETE API ERROR ==========");
//       debugPrint(e.toString());
//
//       if (!mounted) return;
//
//       setState(() {
//         _sublineErrorMessage = e.toString().replaceFirst("Exception: ", "");
//       });
//
//       _showSnackBar(_sublineErrorMessage ?? "Subline load failed.");
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isSublineLoading = false;
//         });
//       }
//     }
//   }
//
//   Future<void> _submitRecipeData() async {
//     FocusScope.of(context).unfocus();
//
//     if (_isRecipeLoading) {
//       return;
//     }
//
//     if (_selectedJoItem == null) {
//       _showSnackBar("Please select an item first.");
//       return;
//     }
//
//     if (!_formKey.currentState!.validate()) {
//       return;
//     }
//
//     final FirmPlanOrderItem selectedItem = _selectedJoItem!;
//
//     final String shift =
//     (_selectedShift?.categoryName ?? _shiftController.text).trim();
//     final String hr = _hrController.text.trim();
//
//     final bool isPranCompany = _isPranCompany;
//     final String subline = isPranCompany
//         ? (_selectedSubline?.value ?? _sublineController.text).trim()
//         : "";
//
//     if (isPranCompany && subline.isEmpty) {
//       _showSnackBar("Please select subline.");
//       return;
//     }
//
//     final Map<String, dynamic> queryParams = {
//       'p_hr': hr,
//       'P_ITEM_CODE': selectedItem.itemCode,
//       'P_ORG_CODE': selectedItem.orgCode,
//       'p_shift': shift,
//     };
//
//     if (isPranCompany) {
//       queryParams['p_subline'] = subline;
//     }
//
//     if (!mounted) return;
//
//     setState(() {
//       _isRecipeLoading = true;
//       _recipeErrorMessage = null;
//       _recipeSuccessMessage = null;
//       _recipeList = [];
//       _fpoCreateSuccessMessage = null;
//       _fpoCreateErrorMessage = null;
//     });
//
//     try {
//       final Uri url = _u(
//         '/ords/rpro/opm/batch/firm_plan_order_get_data',
//         query: queryParams,
//       );
//
//       debugPrint("========== OPM-C-40 RECIPE REQUEST PARAMS ==========");
//       queryParams.forEach((key, value) {
//         debugPrint("$key => $value");
//       });
//       debugPrint("========== OPM-C-40 RECIPE REQUEST BODY ==========");
//       debugPrint("BODY => EMPTY BODY. Data is sending by query parameters.");
//       debugPrint("===================================================");
//
//       debugPrint("========== OPM-C-40 POST API CALL START ==========");
//       debugPrint("URL: $url");
//       debugPrint("companyText: $_companyText");
//       debugPrint("configType: ${_config.runtimeType}");
//       debugPrint("isPranCompany: $isPranCompany");
//       debugPrint("========== OPM-C-40 POST API CALL END ==========");
//
//       final http.Response response = await http.post(
//         url,
//         headers: const {
//           'Accept': 'application/json',
//         },
//       );
//
//       debugPrint("========== OPM-C-40 POST API RESPONSE START ==========");
//       debugPrint("Status Code: ${response.statusCode}");
//       _debugPrintLong("Response Body: ${response.body}");
//       debugPrint("========== OPM-C-40 POST API RESPONSE END ==========");
//
//       if (response.statusCode != 200) {
//         throw Exception("Server error: ${response.statusCode}");
//       }
//
//       final Map<String, dynamic> decodedJson = jsonDecode(response.body);
//
//       final RecipeResponse recipeResponse = RecipeResponse.fromJson(decodedJson);
//
//       if (recipeResponse.statusCode != 200) {
//         throw Exception(
//           recipeResponse.message.isNotEmpty
//               ? recipeResponse.message
//               : "Failed to submit data.",
//         );
//       }
//
//       if (!mounted) return;
//
//       setState(() {
//         _recipeSuccessMessage = recipeResponse.message;
//         _recipeList = recipeResponse.recipeList;
//       });
//
//       _showSnackBar(recipeResponse.message);
//     } catch (e) {
//       debugPrint("========== OPM-C-40 POST API ERROR ==========");
//       debugPrint(e.toString());
//
//       if (!mounted) return;
//
//       setState(() {
//         _recipeErrorMessage = e.toString().replaceFirst("Exception: ", "");
//       });
//
//       _showSnackBar(_recipeErrorMessage ?? "Something went wrong.");
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isRecipeLoading = false;
//         });
//       }
//     }
//   }
//
//   String _recipeUniqueKey(RecipeItem recipe) {
//     return "${recipe.organizationCode}_${recipe.itemCode}_${recipe.recipeVersion}";
//   }
//
//   String _cleanApiMessage(dynamic value) {
//     if (value == null) return "";
//
//     final String text = value.toString().trim();
//
//     if (text.isEmpty || text.toLowerCase() == "null") {
//       return "";
//     }
//
//     return text;
//   }
//
//   int? _readStatusCode(dynamic value) {
//     if (value == null) return null;
//
//     if (value is int) return value;
//
//     return int.tryParse(value.toString().trim());
//   }
//
//   String _cleanQtyText(String value) {
//     String text = value.trim();
//
//     if (text.isEmpty || text.toLowerCase() == "null") {
//       return "";
//     }
//
//     text = text.replaceAll(",", "").trim();
//
//     final RegExp numberRegex = RegExp(r'[-+]?\d*\.?\d+');
//     final RegExpMatch? match = numberRegex.firstMatch(text);
//
//     if (match == null) {
//       return "";
//     }
//
//     return match.group(0) ?? "";
//   }
//
//   String _readBatchSizeFromSelectedItem(FirmPlanOrderItem item) {
//     final String qtyText = _cleanQtyText(item.orderQtyText.toString());
//
//     if (qtyText.isNotEmpty) {
//       return qtyText;
//     }
//
//     final String qty = _cleanQtyText(item.orderQty.toString());
//
//     if (qty.isNotEmpty) {
//       return qty;
//     }
//
//     return "";
//   }
//
//   Future<void> _createFpoFromRecipe(RecipeItem recipe) async {
//     FocusScope.of(context).unfocus();
//
//     if (_isFpoCreateLoading || _isFpoConfirmDialogOpen) {
//       return;
//     }
//
//     final UserInfoModel? user =
//         loggedUser ?? context.read<LoggedUserInfoCubit>().state.userInfoModel;
//
//     loggedUser = user;
//
//     if (user == null) {
//       _showSnackBar("User information not found. Please login again.");
//       return;
//     }
//
//     if (_selectedJoItem == null) {
//       _showSnackBar("Please select job order item first.");
//       return;
//     }
//
//     final FirmPlanOrderItem selectedItem = _selectedJoItem!;
//
//     final String batchSize = _readBatchSizeFromSelectedItem(selectedItem);
//
//     if (batchSize.isEmpty) {
//       _showSnackBar("Batch size / quantity not found.");
//       return;
//     }
//
//     final String shift = recipe.pShift.trim().isNotEmpty
//         ? recipe.pShift.trim()
//         : (_selectedShift?.categoryName ?? _shiftController.text).trim();
//
//     final String hr = recipe.pHr.trim().isNotEmpty
//         ? recipe.pHr.trim()
//         : _hrController.text.trim();
//
//     final String subline = recipe.pSubline.trim().isNotEmpty
//         ? recipe.pSubline.trim()
//         : (_selectedSubline?.value ?? _sublineController.text).trim();
//
//     if (shift.isEmpty) {
//       _showSnackBar("Shift not found.");
//       return;
//     }
//
//     if (hr.isEmpty) {
//       _showSnackBar("HR not found.");
//       return;
//     }
//
//     final bool isPranCompany = _isPranCompany;
//
//     if (isPranCompany && subline.isEmpty) {
//       _showSnackBar("Subline not found.");
//       return;
//     }
//
//     if (!mounted) return;
//
//     _isFpoConfirmDialogOpen = true;
//
//     final bool isConfirmed = await _showFpoCreateConfirmDialog(
//       jobOrderNo: selectedItem.jobOrderNo,
//       orgCode: recipe.organizationCode,
//       productNo: recipe.itemCode,
//       recipeVersion: recipe.recipeVersion,
//       batchSize: batchSize,
//       batchUom: recipe.primaryUomCode,
//       shift: shift,
//       hr: hr,
//       subline: isPranCompany ? subline : "null",
//     );
//
//     _isFpoConfirmDialogOpen = false;
//
//     if (!isConfirmed) {
//       debugPrint("========== OPM-C-40 FPO CREATE CANCELLED BY USER ==========");
//       return;
//     }
//
//     final String recipeKey = _recipeUniqueKey(recipe);
//
//     if (!mounted) return;
//
//     setState(() {
//       _isFpoCreateLoading = true;
//       _creatingRecipeKey = recipeKey;
//       _fpoCreateSuccessMessage = null;
//       _fpoCreateErrorMessage = null;
//     });
//
//     try {
//       final Map<String, dynamic> fpoQueryParams = {
//         'p_user_name': user.userId.toString(),
//         'p_org_code': recipe.organizationCode,
//         'p_batch_size': batchSize,
//         'p_batch_size_uom': recipe.primaryUomCode,
//         'p_product_no': recipe.itemCode,
//         'p_recipe_version': recipe.recipeVersion,
//         'p_attribute20': selectedItem.jobOrderNo,
//         'p_attribute10': shift,
//         'p_attribute11': hr,
//         'p_attribute21': isPranCompany ? subline : 'null',
//       };
//
//       debugPrint("========== OPM-C-40 FPO CREATE REQUEST PARAMS ==========");
//       fpoQueryParams.forEach((key, value) {
//         debugPrint("$key => $value");
//       });
//
//       debugPrint("========== OPM-C-40 FPO CREATE REQUEST BODY ==========");
//       debugPrint("BODY => EMPTY BODY. Data is sending by query parameters.");
//       debugPrint("=======================================================");
//
//       final Uri url = _u(
//         '/ords/rpro/opm/batch/FPOcreate',
//         query: fpoQueryParams,
//       );
//
//       debugPrint("========== OPM-C-40 FPO CREATE API CALL START ==========");
//       debugPrint("URL: $url");
//       debugPrint("p_batch_size from selected JO quantity => $batchSize");
//       debugPrint("selected JO quantity text => ${selectedItem.orderQtyText}");
//       debugPrint("selected JO raw quantity => ${selectedItem.orderQty}");
//       debugPrint("========== OPM-C-40 FPO CREATE API CALL END ==========");
//
//       final http.Response response = await http.post(
//         url,
//         headers: const {
//           'Accept': 'application/json',
//         },
//       );
//
//       debugPrint("========== OPM-C-40 FPO CREATE API RESPONSE START ==========");
//       debugPrint("Status Code: ${response.statusCode}");
//       _debugPrintLong("Response Body: ${response.body}");
//       debugPrint("========== OPM-C-40 FPO CREATE API RESPONSE END ==========");
//
//       if (response.statusCode != 200) {
//         throw Exception("Server error: ${response.statusCode}");
//       }
//
//       final dynamic decoded = jsonDecode(response.body);
//
//       if (decoded is! Map<String, dynamic>) {
//         throw Exception("Invalid server response.");
//       }
//
//       final int? statusCode = _readStatusCode(decoded['status_code']);
//       final String status = _cleanApiMessage(decoded['status']).toUpperCase();
//       final String returnStatus =
//       _cleanApiMessage(decoded['return_status']).toUpperCase();
//
//       final String message = _cleanApiMessage(decoded['message']);
//       final String errorMessage = _cleanApiMessage(decoded['error_message']);
//
//       final bool isStatusCodeError = statusCode != null && statusCode != 200;
//       final bool isStatusTextError = status == "ERROR" ||
//           status == "FAILED" ||
//           returnStatus == "E" ||
//           returnStatus == "F";
//
//       if (isStatusCodeError || isStatusTextError) {
//         throw Exception(
//           errorMessage.isNotEmpty
//               ? errorMessage
//               : message.isNotEmpty
//               ? message
//               : "FPO create failed.",
//         );
//       }
//
//       final String successMessage =
//       message.isNotEmpty ? message : "FPO created successfully.";
//
//       if (!mounted) return;
//
//       setState(() {
//         _fpoCreateSuccessMessage = successMessage;
//       });
//
//       _showSnackBar(successMessage);
//
//       await _showFpoResponseDialog(
//         title: "Batch Created",
//         message: successMessage,
//         isSuccess: true,
//       );
//     } catch (e) {
//       debugPrint("========== OPM-C-40 FPO CREATE API ERROR ==========");
//       debugPrint(e.toString());
//
//       if (!mounted) return;
//
//       final String error = e.toString().replaceFirst("Exception: ", "");
//
//       setState(() {
//         _fpoCreateErrorMessage = error;
//       });
//
//       _showSnackBar(error);
//
//       await _showFpoResponseDialog(
//         title: "FPO Create Failed",
//         message: error,
//         isSuccess: false,
//       );
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isFpoCreateLoading = false;
//           _creatingRecipeKey = null;
//         });
//       }
//     }
//   }
//
//   Future<bool> _showFpoCreateConfirmDialog({
//     required String jobOrderNo,
//     required String orgCode,
//     required String productNo,
//     required String recipeVersion,
//     required String batchSize,
//     required String batchUom,
//     required String shift,
//     required String hr,
//     required String subline,
//   }) async {
//     if (!mounted) return false;
//
//     final bool? result = await showDialog<bool>(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext dialogContext) {
//         return AlertDialog(
//           title: const Text("Confirm FPO Create"),
//           content: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 _infoRow("JO No", jobOrderNo),
//                 _infoRow("Org Code", orgCode),
//                 _infoRow("Product No", productNo),
//                 _infoRow("Recipe Version", recipeVersion),
//                 _infoRow("Batch Size", "$batchSize $batchUom"),
//                 _infoRow("Shift", shift),
//                 _infoRow("HR", hr),
//                 if (_isPranCompany) _infoRow("Subline", subline),
//                 const SizedBox(height: 10),
//                 const Text(
//                   "Are you sure you want to create this batch?",
//                   style: TextStyle(fontWeight: FontWeight.w600),
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.of(dialogContext).pop(false);
//               },
//               child: const Text("Cancel"),
//             ),
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.green,
//                 foregroundColor: Colors.white,
//               ),
//               onPressed: () {
//                 Navigator.of(dialogContext).pop(true);
//               },
//               child: const Text("Confirm"),
//             ),
//           ],
//         );
//       },
//     );
//
//     return result == true;
//   }
//
//   Future<void> _showFpoResponseDialog({
//     required String title,
//     required String message,
//     required bool isSuccess,
//   }) async {
//     if (!mounted) return;
//
//     await showDialog<void>(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext dialogContext) {
//         return AlertDialog(
//           title: Row(
//             children: [
//               Icon(
//                 isSuccess ? Icons.check_circle : Icons.error,
//                 color: isSuccess ? Colors.green : Colors.red,
//               ),
//               const SizedBox(width: 8),
//               Expanded(child: Text(title)),
//             ],
//           ),
//           content: Text(message),
//           actions: [
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: isSuccess ? Colors.green : Colors.red,
//                 foregroundColor: Colors.white,
//               ),
//               onPressed: () {
//                 Navigator.of(dialogContext).pop();
//               },
//               child: const Text("OK"),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   void _debugPrintLong(String text) {
//     const int chunkSize = 800;
//
//     if (text.length <= chunkSize) {
//       debugPrint(text);
//       return;
//     }
//
//     for (int i = 0; i < text.length; i += chunkSize) {
//       final int end =
//       (i + chunkSize < text.length) ? i + chunkSize : text.length;
//       debugPrint(text.substring(i, end));
//     }
//   }
//
//   void _showSnackBar(String message) {
//     if (!mounted) return;
//
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//       ),
//     );
//   }
//
//   InputDecoration _inputDecoration({
//     required String label,
//     String? hintText,
//   }) {
//     return InputDecoration(
//       labelText: label,
//       hintText: hintText,
//       border: const OutlineInputBorder(),
//       enabledBorder: const OutlineInputBorder(),
//       focusedBorder: const OutlineInputBorder(
//         borderSide: BorderSide(color: Colors.green, width: 1.5),
//       ),
//       contentPadding: const EdgeInsets.symmetric(
//         horizontal: 12,
//         vertical: 14,
//       ),
//     );
//   }
//
//   Widget _infoRow(String title, String value) {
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
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//           Expanded(
//             child: Text(value.isEmpty ? "-" : value),
//           ),
//         ],
//       ),
//     );
//   }
//
//
//   String _readStringFromMap(
//       Map<dynamic, dynamic> map,
//       List<String> keys,
//       ) {
//     for (final String key in keys) {
//       if (map.containsKey(key)) {
//         final String text = _cleanApiMessage(map[key]);
//         if (text.isNotEmpty) return text;
//       }
//     }
//
//     final Map<String, dynamic> lowerCaseMap = {};
//     map.forEach((dynamic key, dynamic value) {
//       lowerCaseMap[key.toString().toLowerCase()] = value;
//     });
//
//     for (final String key in keys) {
//       final String text = _cleanApiMessage(lowerCaseMap[key.toLowerCase()]);
//       if (text.isNotEmpty) return text;
//     }
//
//     return "";
//   }
//
//   bool _mapHasAnySublineKey(Map<dynamic, dynamic> map) {
//     for (final dynamic key in map.keys) {
//       final String lowerKey = key.toString().toLowerCase();
//       if (lowerKey.contains("subline") ||
//           lowerKey.contains("sub_line") ||
//           lowerKey == "line_name" ||
//           lowerKey == "line_no" ||
//           lowerKey == "p_subline" ||
//           lowerKey == "attribute21") {
//         return true;
//       }
//     }
//
//     return false;
//   }
//
//   List<SublineItem> _parseSublineListFromResponse(
//       Map<String, dynamic> decodedJson,
//       ) {
//     final List<dynamic> sourceItems = [];
//
//     final List<String> directListKeys = [
//       "subline_list",
//       "SUBLINE_LIST",
//       "Subline_List",
//       "sub_line_list",
//       "SUB_LINE_LIST",
//       "line_list",
//       "LINE_LIST",
//       "lines",
//       "LINES",
//       "subline",
//       "SUBLINE",
//       "Subline",
//     ];
//
//     for (final String key in directListKeys) {
//       final dynamic value = decodedJson[key];
//
//       if (value is List) {
//         sourceItems.addAll(value);
//       }
//     }
//
//     // Fallback: kono unknown list-er item-er modhye SUBLINE related key thakle
//     // shekhaneo parse korbe. Eita backend response key change holeo kaj korbe.
//     if (sourceItems.isEmpty) {
//       decodedJson.forEach((String key, dynamic value) {
//         if (value is List) {
//           for (final dynamic item in value) {
//             if (item is Map && _mapHasAnySublineKey(item)) {
//               sourceItems.add(item);
//             }
//           }
//         }
//       });
//     }
//
//     final Map<String, SublineItem> uniqueMap = {};
//
//     for (final dynamic rawItem in sourceItems) {
//       String value = "";
//       String displayName = "";
//
//       if (rawItem is Map) {
//         value = _readStringFromMap(rawItem, [
//           "SUBLINE",
//           "SUB_LINE",
//           "SUBLINE_CODE",
//           "SUB_LINE_CODE",
//           "SUBLINE_NO",
//           "LINE_NO",
//           "LINE_CODE",
//           "P_SUBLINE",
//           "p_subline",
//           "ATTRIBUTE21",
//           "attribute21",
//           "VALUE",
//           "value",
//           "CODE",
//           "code",
//         ]);
//
//         displayName = _readStringFromMap(rawItem, [
//           "SUBLINE_NAME",
//           "SUB_LINE_NAME",
//           "LINE_NAME",
//           "NAME",
//           "name",
//           "DISPLAY_NAME",
//           "display_name",
//           "DESCRIPTION",
//           "description",
//           "SUBLINE",
//           "SUB_LINE",
//           "P_SUBLINE",
//           "p_subline",
//         ]);
//
//         if (value.isEmpty) {
//           value = displayName;
//         }
//
//         if (displayName.isEmpty) {
//           displayName = value;
//         }
//       } else {
//         value = _cleanApiMessage(rawItem);
//         displayName = value;
//       }
//
//       if (value.isEmpty) continue;
//
//       final String uniqueKey = value.toUpperCase();
//
//       uniqueMap[uniqueKey] = SublineItem(
//         subline: value,
//       );
//     }
//
//     return uniqueMap.values.toList();
//   }
//
//   String _jobOrderSelectedText(FirmPlanOrderItem item) {
//     return "JO: ${item.jobOrderNo} | Org: ${item.orgCode} | Item: ${item.itemCode} | Qty: ${item.orderQtyText}";
//   }
//
//   String _jobOrderSearchText(FirmPlanOrderItem item) {
//     return [
//       item.jobOrderNo,
//       item.orgCode,
//       item.itemCode,
//       item.itemName,
//       item.itemUom,
//       item.orderQtyText,
//       item.orderQty,
//     ].join(" ").toLowerCase();
//   }
//
//   void _selectJobOrderItem(FirmPlanOrderItem? value) {
//     final String previousOrgCode = (_selectedJoItem?.orgCode ?? '').trim();
//     final String newOrgCode = (value?.orgCode ?? '').trim();
//     final bool shouldReloadSubline =
//         _isPranCompany && value != null && previousOrgCode != newOrgCode;
//
//     setState(() {
//       _selectedJoItem = value;
//       _recipeList = [];
//       _recipeErrorMessage = null;
//       _recipeSuccessMessage = null;
//       _fpoCreateSuccessMessage = null;
//       _fpoCreateErrorMessage = null;
//
//       if (_isPranCompany && (value == null || shouldReloadSubline)) {
//         _sublineList = [];
//         _selectedSubline = null;
//         _sublineErrorMessage = null;
//         _sublineController.clear();
//       } else if (!_isPranCompany) {
//         _sublineController.clear();
//       }
//     });
//
//     if (shouldReloadSubline) {
//       _getSublineList(organizationCode: newOrgCode);
//     }
//
//     debugPrint("========== OPM-C-40 SELECTED ITEM ==========");
//     debugPrint("FILE_ID: ${value?.fileId}");
//     debugPrint("JOB_ORDER_NO: ${value?.jobOrderNo}");
//     debugPrint("ORG_CODE: ${value?.orgCode}");
//     debugPrint("ITEM_CODE: ${value?.itemCode}");
//     debugPrint("ITEM_NAME: ${value?.itemName}");
//     debugPrint("ITEM_UOM: ${value?.itemUom}");
//     debugPrint("ORDER_QTY_TEXT: ${value?.orderQtyText}");
//     debugPrint("ORDER_QTY_RAW: ${value?.orderQty}");
//     debugPrint("companyText: $_companyText");
//     debugPrint("configType: ${_config.runtimeType}");
//     debugPrint("isPranCompany: $_isPranCompany");
//   }
//
//   Widget _jobOrderDropdownField() {
//     final FirmPlanOrderItem? selectedItem = _selectedJoItem;
//
//     return InkWell(
//       borderRadius: BorderRadius.circular(4),
//       onTap: _joList.isEmpty
//           ? null
//           : () async {
//         FocusScope.of(context).unfocus();
//
//         final FirmPlanOrderItem? value =
//         await _showJobOrderSearchBottomSheet();
//
//         if (!mounted || value == null) return;
//
//         _selectJobOrderItem(value);
//       },
//       child: InputDecorator(
//         decoration: _inputDecoration(
//           label: "Select Job Order Item",
//         ).copyWith(
//           suffixIcon: const Icon(Icons.keyboard_arrow_down),
//         ),
//         child: Text(
//           selectedItem == null
//               ? "Select Job Order Item"
//               : _jobOrderSelectedText(selectedItem),
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//           style: TextStyle(
//             fontSize: 13,
//             fontWeight:
//             selectedItem == null ? FontWeight.w400 : FontWeight.w600,
//             color: selectedItem == null ? Colors.grey.shade600 : Colors.black,
//           ),
//         ),
//       ),
//     );
//   }
//
//   Future<FirmPlanOrderItem?> _showJobOrderSearchBottomSheet() async {
//     final TextEditingController searchController = TextEditingController();
//     final FocusNode searchFocusNode = FocusNode();
//
//     List<FirmPlanOrderItem> filteredList =
//     List<FirmPlanOrderItem>.from(_joList);
//
//     final FirmPlanOrderItem? result =
//     await showModalBottomSheet<FirmPlanOrderItem>(
//       context: context,
//       isScrollControlled: true,
//       useSafeArea: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(
//           top: Radius.circular(18),
//         ),
//       ),
//       builder: (BuildContext sheetContext) {
//         return DraggableScrollableSheet(
//           expand: false,
//           initialChildSize: 0.78,
//           minChildSize: 0.45,
//           maxChildSize: 0.92,
//           builder: (
//               BuildContext context,
//               ScrollController scrollController,
//               ) {
//             return StatefulBuilder(
//               builder: (
//                   BuildContext context,
//                   StateSetter modalSetState,
//                   ) {
//                 return Padding(
//                   padding: EdgeInsets.only(
//                     left: 16,
//                     right: 16,
//                     top: 14,
//                     bottom: MediaQuery.of(context).viewInsets.bottom + 16,
//                   ),
//                   child: Column(
//                     children: [
//                       Container(
//                         height: 4,
//                         width: 45,
//                         decoration: BoxDecoration(
//                           color: Colors.grey.shade400,
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                       ),
//                       const SizedBox(height: 14),
//                       Row(
//                         children: [
//                           const Expanded(
//                             child: Text(
//                               "Select Job Order Item",
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                           IconButton(
//                             onPressed: () {
//                               Navigator.of(sheetContext).pop();
//                             },
//                             icon: const Icon(Icons.close),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 8),
//                       TextField(
//                         controller: searchController,
//                         focusNode: searchFocusNode,
//                         autofocus: true,
//                         textInputAction: TextInputAction.search,
//                         decoration: InputDecoration(
//                           hintText: "Search by JO, Org, Item, Qty...",
//                           prefixIcon: const Icon(Icons.search),
//                           suffixIcon: searchController.text.isEmpty
//                               ? null
//                               : IconButton(
//                             onPressed: () {
//                               searchController.clear();
//
//                               modalSetState(() {
//                                 filteredList =
//                                 List<FirmPlanOrderItem>.from(_joList);
//                               });
//                             },
//                             icon: const Icon(Icons.clear),
//                           ),
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           contentPadding: const EdgeInsets.symmetric(
//                             horizontal: 12,
//                             vertical: 12,
//                           ),
//                         ),
//                         onChanged: (String value) {
//                           final String query = value.trim().toLowerCase();
//
//                           modalSetState(() {
//                             if (query.isEmpty) {
//                               filteredList =
//                               List<FirmPlanOrderItem>.from(_joList);
//                             } else {
//                               filteredList = _joList.where((item) {
//                                 return _jobOrderSearchText(item)
//                                     .contains(query);
//                               }).toList();
//                             }
//                           });
//                         },
//                       ),
//                       const SizedBox(height: 10),
//                       Align(
//                         alignment: Alignment.centerLeft,
//                         child: Text(
//                           "Found ${filteredList.length} item(s)",
//                           style: const TextStyle(
//                             fontSize: 12,
//                             color: Colors.blueGrey,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Expanded(
//                         child: filteredList.isEmpty
//                             ? const Center(
//                           child: Text(
//                             "No item found",
//                             style: TextStyle(
//                               color: Colors.red,
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                         )
//                             : ListView.builder(
//                           controller: scrollController,
//                           itemCount: filteredList.length,
//                           itemBuilder: (
//                               BuildContext context,
//                               int index,
//                               ) {
//                             final FirmPlanOrderItem item =
//                             filteredList[index];
//
//                             final bool isSelected =
//                                 _selectedJoItem == item;
//
//                             return InkWell(
//                               onTap: () {
//                                 Navigator.of(sheetContext).pop(item);
//                               },
//                               borderRadius: BorderRadius.circular(10),
//                               child: Container(
//                                 width: double.infinity,
//                                 margin: const EdgeInsets.only(bottom: 8),
//                                 padding: const EdgeInsets.all(10),
//                                 decoration: BoxDecoration(
//                                   color: isSelected
//                                       ? Colors.green.shade50
//                                       : Colors.grey.shade50,
//                                   borderRadius: BorderRadius.circular(10),
//                                   border: Border.all(
//                                     color: isSelected
//                                         ? Colors.green
//                                         : Colors.grey.shade300,
//                                   ),
//                                 ),
//                                 child: Row(
//                                   crossAxisAlignment:
//                                   CrossAxisAlignment.start,
//                                   children: [
//                                     Expanded(
//                                       child: Column(
//                                         crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                         children: [
//                                           Text(
//                                             "JO No: ${item.jobOrderNo}",
//                                             style: const TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               fontSize: 13,
//                                             ),
//                                           ),
//                                           const SizedBox(height: 4),
//                                           Text(
//                                             "Org Code: ${item.orgCode}",
//                                             style: const TextStyle(
//                                               fontSize: 12,
//                                             ),
//                                           ),
//                                           const SizedBox(height: 2),
//                                           Text(
//                                             "Item Code: ${item.itemCode}",
//                                             style: const TextStyle(
//                                               fontSize: 12,
//                                             ),
//                                           ),
//                                           if (item.itemName
//                                               .trim()
//                                               .isNotEmpty) ...[
//                                             const SizedBox(height: 2),
//                                             Text(
//                                               "Item Name: ${item.itemName}",
//                                               maxLines: 2,
//                                               overflow:
//                                               TextOverflow.ellipsis,
//                                               style: const TextStyle(
//                                                 fontSize: 12,
//                                               ),
//                                             ),
//                                           ],
//                                           const SizedBox(height: 2),
//                                           Text(
//                                             "Quantity: ${item.orderQtyText} ${item.itemUom}",
//                                             style: const TextStyle(
//                                               fontSize: 12,
//                                               fontWeight: FontWeight.w600,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                     if (isSelected)
//                                       const Padding(
//                                         padding:
//                                         EdgeInsets.only(left: 8),
//                                         child: Icon(
//                                           Icons.check_circle,
//                                           color: Colors.green,
//                                           size: 20,
//                                         ),
//                                       ),
//                                   ],
//                                 ),
//                               ),
//                             );
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             );
//           },
//         );
//       },
//     );
//
//     searchController.dispose();
//     searchFocusNode.dispose();
//
//     return result;
//   }
//
//   Widget _shiftDropdownField() {
//     final ShiftItem? currentValue =
//     _selectedShift != null && _shiftList.contains(_selectedShift)
//         ? _selectedShift
//         : null;
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         DropdownButtonFormField<ShiftItem>(
//           value: currentValue,
//           isExpanded: true,
//           itemHeight: null,
//           menuMaxHeight: 350,
//           decoration: _inputDecoration(
//             label: "Shift",
//             hintText: _isShiftLoading ? "Loading shift..." : "Select Shift",
//           ),
//           //     .copyWith(
//           //   suffixIcon: _isShiftLoading
//           //       ? const Padding(
//           //     padding: EdgeInsets.all(12),
//           //     child: SizedBox(
//           //       height: 18,
//           //       width: 18,
//           //       child: CircularProgressIndicator(strokeWidth: 2),
//           //     ),
//           //   )
//           //       : IconButton(
//           //     tooltip: "Reload Shift",
//           //     onPressed: _getShiftList,
//           //     icon: const Icon(Icons.refresh),
//           //   ),
//           // ),
//           selectedItemBuilder: (BuildContext context) {
//             return _shiftList.map((ShiftItem item) {
//               return Align(
//                 alignment: Alignment.centerLeft,
//                 child: Text(
//                   item.categoryName,
//                   overflow: TextOverflow.ellipsis,
//                   maxLines: 1,
//                   style: const TextStyle(
//                     fontSize: 13,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               );
//             }).toList();
//           },
//           items: _shiftList.map((ShiftItem item) {
//             return DropdownMenuItem<ShiftItem>(
//               value: item,
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 7),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       item.categoryName,
//                       style: const TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 13,
//                       ),
//                     ),
//                     const SizedBox(height: 3),
//                     Text(
//                       item.hrRate,
//                       style: const TextStyle(
//                         fontSize: 12,
//                         color: Colors.blueGrey,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           }).toList(),
//           onChanged: _isShiftLoading
//               ? null
//               : (ShiftItem? value) {
//             setState(() {
//               _selectedShift = value;
//               _shiftController.text = value?.categoryName ?? "";
//
//               _recipeList = [];
//               _recipeErrorMessage = null;
//               _recipeSuccessMessage = null;
//               _fpoCreateSuccessMessage = null;
//               _fpoCreateErrorMessage = null;
//             });
//
//             debugPrint("========== OPM-C-40 SELECTED SHIFT ==========");
//             debugPrint("CATEGORY_NAME => ${value?.categoryName}");
//             debugPrint("HR_RATE => ${value?.hrRate}");
//             debugPrint("============================================");
//           },
//           validator: (ShiftItem? value) {
//             if (value == null || value.categoryName.trim().isEmpty) {
//               return "Please select shift";
//             }
//             return null;
//           },
//         ),
//         // HR rate is intentionally not shown under the Shift field here,
//         // so the Shift field and HR field stay the same visual height in the row.
//         if (_shiftErrorMessage != null) ...[
//           const SizedBox(height: 8),
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(10),
//             decoration: BoxDecoration(
//               color: Colors.red.shade50,
//               border: Border.all(color: Colors.red.shade200),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Text(
//               _shiftErrorMessage!,
//               style: const TextStyle(
//                 color: Colors.red,
//                 fontWeight: FontWeight.w500,
//                 fontSize: 12,
//               ),
//             ),
//           ),
//         ],
//       ],
//     );
//   }
//
//
//   Widget _sublineDropdownField() {
//     if (!_isPranCompany) {
//       return const SizedBox.shrink();
//     }
//
//     final SublineItem? currentValue =
//     _selectedSubline != null && _sublineList.contains(_selectedSubline)
//         ? _selectedSubline
//         : null;
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         DropdownButtonFormField<SublineItem>(
//           value: currentValue,
//           isExpanded: true,
//           menuMaxHeight: 320,
//           decoration: _inputDecoration(
//             label: "Subline",
//             hintText: _isSublineLoading
//                 ? "Loading subline..."
//                 : _sublineList.isEmpty
//                 ? "No subline found"
//                 : "Select Subline",
//           ).copyWith(
//             suffixIcon: _isSublineLoading
//                 ? const Padding(
//               padding: EdgeInsets.all(12),
//               child: SizedBox(
//                 height: 18,
//                 width: 18,
//                 child: CircularProgressIndicator(strokeWidth: 2),
//               ),
//             )
//                 : IconButton(
//               tooltip: "Reload Subline",
//               onPressed: () => _getSublineList(),
//               icon: const Icon(Icons.refresh),
//             ),
//           ),
//           selectedItemBuilder: (BuildContext context) {
//             return _sublineList.map((SublineItem item) {
//               return Align(
//                 alignment: Alignment.centerLeft,
//                 child: Text(
//                   item.selectedText,
//                   overflow: TextOverflow.ellipsis,
//                   maxLines: 1,
//                   style: const TextStyle(
//                     fontSize: 13,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               );
//             }).toList();
//           },
//           items: _sublineList.map((SublineItem item) {
//             return DropdownMenuItem<SublineItem>(
//               value: item,
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 6),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Text(
//                       item.selectedText,
//                       overflow: TextOverflow.ellipsis,
//                       maxLines: 1,
//                       style: const TextStyle(
//                         fontSize: 13,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     if (item.detailsText.isNotEmpty) ...[
//                       const SizedBox(height: 2),
//                       Text(
//                         item.detailsText,
//                         overflow: TextOverflow.ellipsis,
//                         maxLines: 1,
//                         style: const TextStyle(
//                           fontSize: 11,
//                           color: Colors.blueGrey,
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//             );
//           }).toList(),
//           onChanged: _isSublineLoading || _sublineList.isEmpty
//               ? null
//               : (SublineItem? value) {
//             setState(() {
//               _selectedSubline = value;
//               _sublineController.text = value?.value ?? "";
//
//               _recipeList = [];
//               _recipeErrorMessage = null;
//               _recipeSuccessMessage = null;
//               _fpoCreateSuccessMessage = null;
//               _fpoCreateErrorMessage = null;
//             });
//
//             debugPrint("========== OPM-C-40 SELECTED SUBLINE ==========");
//             debugPrint("SUBLINE VALUE => ${value?.value}");
//             debugPrint("SUBLINE NAME => ${value?.displayName}");
//             debugPrint("==============================================");
//           },
//           validator: (SublineItem? value) {
//             if (!_isPranCompany) return null;
//
//             final String selectedValue =
//             (value?.value ?? _sublineController.text).trim();
//
//             if (selectedValue.isEmpty) {
//               return "Please select subline";
//             }
//
//             return null;
//           },
//         ),
//         if (_sublineErrorMessage != null) ...[
//           const SizedBox(height: 8),
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(10),
//             decoration: BoxDecoration(
//               color: Colors.red.shade50,
//               border: Border.all(color: Colors.red.shade200),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Text(
//               _sublineErrorMessage!,
//               style: const TextStyle(
//                 color: Colors.red,
//                 fontWeight: FontWeight.w500,
//                 fontSize: 12,
//               ),
//             ),
//           ),
//         ],
//       ],
//     );
//   }
//
//   // Widget _selectedItemDetails() {
//   //   if (_selectedJoItem == null) {
//   //     return const SizedBox.shrink();
//   //   }
//   //
//   //   return Card(
//   //     elevation: 2,
//   //     margin: EdgeInsets.zero,
//   //     child: Padding(
//   //       padding: const EdgeInsets.all(12),
//   //       child: Column(
//   //         crossAxisAlignment: CrossAxisAlignment.start,
//   //         children: [
//   //           const SizedBox(height: 12),
//   //           _shiftDropdownField(),
//   //           const SizedBox(height: 12),
//   //           TextFormField(
//   //             controller: _hrController,
//   //             keyboardType: TextInputType.number,
//   //             textInputAction:
//   //             _isPranCompany ? TextInputAction.next : TextInputAction.done,
//   //             decoration: _inputDecoration(
//   //               label: "HR",
//   //               hintText: "Example: 2",
//   //             ),
//   //             validator: (value) {
//   //               if (value == null || value.trim().isEmpty) {
//   //                 return "Please enter HR";
//   //               }
//   //               return null;
//   //             },
//   //           ),
//   //           if (_isPranCompany) ...[
//   //             const SizedBox(height: 12),
//   //             TextFormField(
//   //               controller: _sublineController,
//   //               textInputAction: TextInputAction.done,
//   //               decoration: _inputDecoration(
//   //                 label: "Subline",
//   //                 hintText: "Example: subline",
//   //               ),
//   //               validator: (value) {
//   //                 if (value == null || value.trim().isEmpty) {
//   //                   return "Please enter subline";
//   //                 }
//   //                 return null;
//   //               },
//   //             ),
//   //           ],
//   //           const SizedBox(height: 14),
//   //           SizedBox(
//   //             height: 48,
//   //             width: double.infinity,
//   //             child: ElevatedButton.icon(
//   //               onPressed: _isRecipeLoading ? null : _submitRecipeData,
//   //               icon: _isRecipeLoading
//   //                   ? const SizedBox(
//   //                 height: 18,
//   //                 width: 18,
//   //                 child: CircularProgressIndicator(
//   //                   strokeWidth: 2,
//   //                   color: Colors.white,
//   //                 ),
//   //               )
//   //                   : const Icon(Icons.send),
//   //               label: Text(_isRecipeLoading ? "Submitting..." : "Submit"),
//   //               style: ElevatedButton.styleFrom(
//   //                 backgroundColor: Colors.green,
//   //                 foregroundColor: Colors.white,
//   //               ),
//   //             ),
//   //           ),
//   //         ],
//   //       ),
//   //     ),
//   //   );
//   // }
//
//   Widget _selectedItemDetails() {
//     if (_selectedJoItem == null) {
//       return const SizedBox.shrink();
//     }
//
//     return Card(
//       elevation: 2,
//       margin: EdgeInsets.zero,
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const SizedBox(height: 12),
//
//             /// Shift and HR same row
//
//
//
//
//
//
//
//
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Expanded(
//                   flex: 2,
//                   child: SizedBox(
//                     height: 56,
//                     child: _shiftDropdownField(),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   flex: 1,
//                   child: SizedBox(
//                     height: 56,
//                     child: TextFormField(
//                       controller: _hrController,
//                       keyboardType: TextInputType.number,
//                       textInputAction: _isPranCompany
//                           ? TextInputAction.next
//                           : TextInputAction.done,
//                       decoration: _inputDecoration(
//                         label: "HR",
//                         hintText: "2",
//                       ),
//                       validator: (value) {
//                         if (value == null || value.trim().isEmpty) {
//                           return "Please enter HR";
//                         }
//                         return null;
//                       },
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//
//
//
//
//
//
//             if (_isPranCompany) ...[
//               const SizedBox(height: 12),
//               _sublineDropdownField(),
//             ],
//
//             const SizedBox(height: 14),
//             SizedBox(
//               height: 48,
//               width: double.infinity,
//               child: ElevatedButton.icon(
//                 onPressed: _isRecipeLoading ? null : _submitRecipeData,
//                 icon: _isRecipeLoading
//                     ? const SizedBox(
//                   height: 18,
//                   width: 18,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2,
//                     color: Colors.white,
//                   ),
//                 )
//                     : const Icon(Icons.send),
//                 label: Text(_isRecipeLoading ? "Submitting..." : "Submit"),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.green,
//                   foregroundColor: Colors.white,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _recipeResultWidget() {
//     if (_recipeErrorMessage == null &&
//         _recipeSuccessMessage == null &&
//         _recipeList.isEmpty &&
//         _fpoCreateSuccessMessage == null &&
//         _fpoCreateErrorMessage == null) {
//       return const SizedBox.shrink();
//     }
//
//     return Column(
//       children: [
//         const SizedBox(height: 16),
//         if (_recipeErrorMessage != null)
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: Colors.red.shade50,
//               border: Border.all(color: Colors.red.shade200),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Text(
//               _recipeErrorMessage!,
//               style: const TextStyle(
//                 color: Colors.red,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//         if (_recipeSuccessMessage != null)
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: Colors.green.shade50,
//               border: Border.all(color: Colors.green.shade200),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Text(
//               _recipeSuccessMessage!,
//               style: const TextStyle(
//                 color: Colors.green,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//         if (_recipeList.isNotEmpty) ...[
//           const SizedBox(height: 12),
//           Card(
//             elevation: 2,
//             margin: EdgeInsets.zero,
//             child: Padding(
//               padding: const EdgeInsets.all(12),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     "Recipe List",
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   const Text(
//                     "Tap any recipe item to create FPO",
//                     style: TextStyle(
//                       fontSize: 12,
//                       color: Colors.blueGrey,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                   const Divider(),
//                   ..._recipeList.map((RecipeItem recipe) {
//                     final String recipeKey = _recipeUniqueKey(recipe);
//                     final bool isCreatingThisRecipe =
//                         _isFpoCreateLoading && _creatingRecipeKey == recipeKey;
//
//                     return InkWell(
//                       onTap: _isFpoCreateLoading || _isFpoConfirmDialogOpen
//                           ? null
//                           : () {
//                         _createFpoFromRecipe(recipe);
//                       },
//                       borderRadius: BorderRadius.circular(8),
//                       child: Container(
//                         width: double.infinity,
//                         margin: const EdgeInsets.only(bottom: 10),
//                         padding: const EdgeInsets.all(10),
//                         decoration: BoxDecoration(
//                           color: isCreatingThisRecipe
//                               ? Colors.green.shade50
//                               : Colors.grey.shade50,
//                           borderRadius: BorderRadius.circular(8),
//                           border: Border.all(
//                             color: isCreatingThisRecipe
//                                 ? Colors.green
//                                 : Colors.grey.shade300,
//                           ),
//                         ),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//
//                             _infoRow("Org Code", recipe.organizationCode),
//                             _infoRow("Recipe Version", recipe.recipeVersion),
//                             _infoRow("Primary UOM", recipe.primaryUomCode),
//                             _infoRow("Item Code", recipe.itemCode),
//                             _infoRow("Shift", recipe.pShift),
//                             _infoRow("HR", recipe.pHr),
//                             if (_isPranCompany)
//                               _infoRow("Subline", recipe.pSubline),
//                           ],
//                         ),
//                       ),
//                     );
//                   }).toList(),
//                 ],
//               ),
//             ),
//           ),
//         ],
//         if (_fpoCreateErrorMessage != null) ...[
//           const SizedBox(height: 12),
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: Colors.red.shade50,
//               border: Border.all(color: Colors.red.shade200),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Text(
//               _fpoCreateErrorMessage!,
//               style: const TextStyle(
//                 color: Colors.red,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//         ],
//         if (_fpoCreateSuccessMessage != null) ...[
//           const SizedBox(height: 12),
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: Colors.green.shade50,
//               border: Border.all(color: Colors.green.shade200),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Text(
//               _fpoCreateSuccessMessage!,
//               style: const TextStyle(
//                 color: Colors.green,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//         ],
//       ],
//     );
//   }
//
//   Widget _loadingWidget() {
//     return const Center(
//       child: Padding(
//         padding: EdgeInsets.only(top: 30),
//         child: CircularProgressIndicator(),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       appBar: CommonAppBar(appBartitle: 'opm40'+widget.fromName),
//       body: SafeArea(
//         child: Form(
//           key: _formKey,
//           child: ListView(
//             padding: const EdgeInsets.all(16),
//             children: [
//               const SizedBox(height: 12),
//               if (_isLoading) _loadingWidget(),
//               if (!_isLoading && _errorMessage != null) ...[
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: Colors.red.shade50,
//                     border: Border.all(color: Colors.red.shade200),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Text(
//                     _errorMessage!,
//                     style: const TextStyle(
//                       color: Colors.red,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 ),
//               ],
//               if (!_isLoading && _joList.isNotEmpty) ...[
//                 _jobOrderDropdownField(),
//                 const SizedBox(height: 16),
//                 _selectedItemDetails(),
//                 _recipeResultWidget(),
//               ],
//             ],
//           ),
//         ),
//       ),
//       bottomNavigationBar: const UserDetailsWidget(),
//     );
//   }
// }
//
//
//





import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

import 'models/firm_plan_order_item.dart';
import 'models/recipe_item.dart';
import 'models/shift_item.dart';

class SublineItem {
  const SublineItem({
    required this.subline,
    this.capacity,
    this.organizationId,
    this.slno,
  });

  final String subline;
  final num? capacity;
  final int? organizationId;
  final int? slno;

  String get value => subline;
  String get displayName => subline;
  String get selectedText => subline;

  String get detailsText {
    final List<String> parts = [];

    if (capacity != null) {
      parts.add("Capacity: $capacity");
    }

    if (organizationId != null) {
      parts.add("Org ID: $organizationId");
    }

    if (slno != null) {
      parts.add("SL: $slno");
    }

    return parts.join(" | ");
  }

  factory SublineItem.fromJson(Map<dynamic, dynamic> json) {
    return SublineItem(
      subline: _readStaticString(json, const [
        "subline",
        "SUBLINE",
        "Subline",
        "SUB_LINE",
        "sub_line",
      ]),
      capacity: _readStaticNum(json, const [
        "CAPACITY",
        "capacity",
      ]),
      organizationId: _readStaticInt(json, const [
        "ORGANIZATION_ID",
        "organization_id",
        "organizationId",
      ]),
      slno: _readStaticInt(json, const [
        "slno",
        "SLNO",
        "SL_NO",
        "sl_no",
      ]),
    );
  }

  static String _readStaticString(
      Map<dynamic, dynamic> map,
      List<String> keys,
      ) {
    for (final String key in keys) {
      if (map.containsKey(key)) {
        final String text = (map[key] ?? "").toString().trim();

        if (text.isNotEmpty && text.toLowerCase() != "null") {
          return text;
        }
      }
    }

    final Map<String, dynamic> lowerMap = {};

    map.forEach((dynamic key, dynamic value) {
      lowerMap[key.toString().toLowerCase()] = value;
    });

    for (final String key in keys) {
      final dynamic value = lowerMap[key.toLowerCase()];
      final String text = (value ?? "").toString().trim();

      if (text.isNotEmpty && text.toLowerCase() != "null") {
        return text;
      }
    }

    return "";
  }

  static int? _readStaticInt(
      Map<dynamic, dynamic> map,
      List<String> keys,
      ) {
    final String text = _readStaticString(map, keys);

    if (text.isEmpty) return null;

    return int.tryParse(text);
  }

  static num? _readStaticNum(
      Map<dynamic, dynamic> map,
      List<String> keys,
      ) {
    final String text = _readStaticString(map, keys);

    if (text.isEmpty) return null;

    return num.tryParse(text);
  }
}

class SublineResponse {
  const SublineResponse({
    required this.statusCode,
    required this.message,
    required this.sublineList,
  });

  final int statusCode;
  final String message;
  final List<SublineItem> sublineList;

  factory SublineResponse.fromJson(Map<String, dynamic> json) {
    final dynamic rawList = json['subline'] ?? json['SUBLINE'];
    final List<SublineItem> items = [];

    if (rawList is List) {
      for (final dynamic item in rawList) {
        if (item is Map) {
          final SublineItem sublineItem = SublineItem.fromJson(item);

          if (sublineItem.subline.trim().isNotEmpty) {
            items.add(sublineItem);
          }
        }
      }
    }

    final Map<String, SublineItem> uniqueMap = {};

    for (final SublineItem item in items) {
      uniqueMap[item.subline.trim().toUpperCase()] = item;
    }

    return SublineResponse(
      statusCode: int.tryParse((json['status_code'] ?? '').toString()) ?? 0,
      message: (json['message'] ?? '').toString().trim(),
      sublineList: uniqueMap.values.toList(),
    );
  }
}

class OpmC40Screen extends StatelessWidget {
  const OpmC40Screen({
    super.key,
    required this.fromName,
  });

  static const String routeName = "OPM-C-40-SCREEN";
  static const String routePath = "/OPM-C-40-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return _OpmC40Body(fromName: fromName);
  }
}

class _OpmC40Body extends StatefulWidget {
  const _OpmC40Body({
    required this.fromName,
  });

  final String fromName;

  @override
  State<_OpmC40Body> createState() => _OpmC40BodyState();
}

class _OpmC40BodyState extends State<_OpmC40Body> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _shiftController = TextEditingController();
  final TextEditingController _hrController = TextEditingController();
  final TextEditingController _sublineController = TextEditingController();

  UserInfoModel? loggedUser;

  late final AppConfig _config;
  late final String _baseUrl;

  bool _isLoading = false;
  bool _isRecipeLoading = false;

  bool _isShiftLoading = false;
  String? _shiftErrorMessage;
  List<ShiftItem> _shiftList = [];
  ShiftItem? _selectedShift;

  bool _isSublineLoading = false;
  String? _sublineErrorMessage;
  List<SublineItem> _sublineList = [];
  SublineItem? _selectedSubline;

  bool _isFpoCreateLoading = false;
  bool _isFpoConfirmDialogOpen = false;
  String? _creatingRecipeKey;

  String? _errorMessage;
  String? _recipeErrorMessage;
  String? _recipeSuccessMessage;

  String? _fpoCreateSuccessMessage;
  String? _fpoCreateErrorMessage;

  List<FirmPlanOrderItem> _joList = [];
  FirmPlanOrderItem? _selectedJoItem;

  List<RecipeItem> _recipeList = [];

  String _companyText = "";
  bool _isPranCompanyValue = false;

  bool get _isPranCompany => _isPranCompanyValue;

  @override
  void initState() {
    super.initState();

    _config = getService<AppConfig>();
    _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');

    final UserInfoModel? user =
        context.read<LoggedUserInfoCubit>().state.userInfoModel;

    loggedUser = user;

    if (user != null) {
      _syncCompanyFromUser(user);
    } else {
      _isPranCompanyValue = _resolveIsPranCompany();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _getFirmPlanOrderData();
      _getShiftList();
    });
  }

  @override
  void dispose() {
    _shiftController.dispose();
    _hrController.dispose();
    _sublineController.dispose();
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

  void _syncCompanyFromUser(UserInfoModel user) {
    final String text = _readCompanyTextFromUser(user);

    if (text.trim().isNotEmpty) {
      _companyText = text.trim();
    }

    _isPranCompanyValue = _resolveIsPranCompany();

    if (!_isPranCompanyValue) {
      _sublineController.clear();
      _selectedSubline = null;
      _sublineList = [];
      _sublineErrorMessage = null;
      _isSublineLoading = false;
    }
  }

  bool _resolveIsPranCompany() {
    final String company = _companyText.trim().toUpperCase();

    if (company.contains("RFL")) {
      return false;
    }

    if (company.contains("PRAN")) {
      return true;
    }

    final String configType = _config.runtimeType.toString().toUpperCase();

    if (configType.contains("RFL")) {
      return false;
    }

    if (configType.contains("PRAN")) {
      return true;
    }

    return false;
  }

  String _readCompanyTextFromUser(UserInfoModel user) {
    final dynamic dynamicUser = user;
    final List<String> values = [];

    void addValue(dynamic value) {
      if (value == null) return;

      final String text = value.toString().trim();

      if (text.isNotEmpty && text.toLowerCase() != "null") {
        values.add(text);
      }
    }

    try {
      addValue(dynamicUser.company);
    } catch (_) {}

    try {
      addValue(dynamicUser.companyName);
    } catch (_) {}

    try {
      addValue(dynamicUser.companyCode);
    } catch (_) {}

    try {
      addValue(dynamicUser.companyShortName);
    } catch (_) {}

    try {
      addValue(dynamicUser.compName);
    } catch (_) {}

    try {
      addValue(dynamicUser.compCode);
    } catch (_) {}

    try {
      addValue(dynamicUser.businessGroup);
    } catch (_) {}

    try {
      addValue(dynamicUser.groupName);
    } catch (_) {}

    try {
      addValue(dynamicUser.organizationName);
    } catch (_) {}

    try {
      final dynamic jsonData = dynamicUser.toJson();

      if (jsonData is Map) {
        final List<String> keys = [
          "company",
          "companyName",
          "company_name",
          "companyCode",
          "company_code",
          "companyShortName",
          "company_short_name",
          "compName",
          "comp_name",
          "compCode",
          "comp_code",
          "businessGroup",
          "business_group",
          "groupName",
          "group_name",
          "organizationName",
          "organization_name",
        ];

        for (final String key in keys) {
          addValue(jsonData[key]);
        }
      }
    } catch (_) {}

    return values.join(" | ");
  }

  Future<void> _getShiftList() async {
    if (_isShiftLoading) return;

    if (!mounted) return;

    setState(() {
      _isShiftLoading = true;
      _shiftErrorMessage = null;
      _shiftList = [];
      _selectedShift = null;
      _shiftController.clear();
    });

    try {
      final Uri url = _u('/ords/rpro/opm/batch/firm_plan_order_get_data');

      final http.Response response = await http.put(
        url,
        headers: const {
          'Accept': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        throw Exception("Server error: ${response.statusCode}");
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid shift response.");
      }

      final ShiftResponse shiftResponse = ShiftResponse.fromJson(decoded);

      if (shiftResponse.statusCode != 200) {
        throw Exception(
          shiftResponse.message.isNotEmpty
              ? shiftResponse.message
              : "Failed to load shift list.",
        );
      }

      if (shiftResponse.shiftList.isEmpty) {
        throw Exception("No shift data found from API.");
      }

      if (!mounted) return;

      setState(() {
        _shiftList = shiftResponse.shiftList;
        _selectedShift = null;
        _shiftController.clear();
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _shiftErrorMessage = e.toString().replaceFirst("Exception: ", "");
      });

      _showSnackBar(_shiftErrorMessage ?? "Shift load failed.");
    } finally {
      if (mounted) {
        setState(() {
          _isShiftLoading = false;
        });
      }
    }
  }

  Future<void> _getFirmPlanOrderData() async {
    final UserInfoModel? user =
        loggedUser ?? context.read<LoggedUserInfoCubit>().state.userInfoModel;

    loggedUser = user;

    if (user == null) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = "User information not found. Please login again.";
        _joList = [];
        _selectedJoItem = null;
        _recipeList = [];
        _recipeErrorMessage = null;
        _recipeSuccessMessage = null;
        _fpoCreateSuccessMessage = null;
        _fpoCreateErrorMessage = null;
        _sublineList = [];
        _selectedSubline = null;
        _sublineErrorMessage = null;
        _isSublineLoading = false;
        _sublineController.clear();
      });

      _showSnackBar("User information not found. Please login again.");
      return;
    }

    _syncCompanyFromUser(user);

    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _joList = [];
      _selectedJoItem = null;
      _recipeList = [];
      _recipeErrorMessage = null;
      _recipeSuccessMessage = null;
      _fpoCreateSuccessMessage = null;
      _fpoCreateErrorMessage = null;

      if (!_isPranCompany) {
        _sublineList = [];
        _selectedSubline = null;
        _sublineErrorMessage = null;
        _isSublineLoading = false;
        _sublineController.clear();
      }
    });

    try {
      final Uri url = _u(
        '/ords/rpro/opm/batch/firm_plan_order_get_data',
        query: {
          'p_user_name': user.userId.toString(),
        },
      );

      final http.Response response = await http.get(
        url,
        headers: const {
          'Accept': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        throw Exception("Server error: ${response.statusCode}");
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid server response.");
      }

      final FirmPlanOrderResponse firmPlanOrderResponse =
      FirmPlanOrderResponse.fromJson(decoded);

      if (firmPlanOrderResponse.statusCode != 200) {
        throw Exception(
          firmPlanOrderResponse.message.isNotEmpty
              ? firmPlanOrderResponse.message
              : "Failed to load data.",
        );
      }

      if (!mounted) return;

      if (firmPlanOrderResponse.joList.isEmpty) {
        setState(() {
          _joList = [];
          _selectedJoItem = null;
          _errorMessage = "No pending job order data found.";
          _sublineList = [];
          _selectedSubline = null;
          _sublineErrorMessage = null;
          _isSublineLoading = false;
          _sublineController.clear();
        });
        return;
      }

      final FirmPlanOrderItem firstItem = firmPlanOrderResponse.joList.first;

      setState(() {
        _joList = firmPlanOrderResponse.joList;
        _selectedJoItem = firstItem;
        _recipeList = [];
        _recipeErrorMessage = null;
        _recipeSuccessMessage = null;
        _fpoCreateSuccessMessage = null;
        _fpoCreateErrorMessage = null;

        if (!_isPranCompany) {
          _sublineList = [];
          _selectedSubline = null;
          _sublineErrorMessage = null;
          _isSublineLoading = false;
          _sublineController.clear();
        }
      });

      if (_isPranCompany) {
        _getSublineList(organizationCode: firstItem.orgCode);
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceFirst("Exception: ", "");
      });

      _showSnackBar(_errorMessage ?? "Something went wrong.");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _getSublineList({String? organizationCode}) async {
    if (_isSublineLoading) return;

    final UserInfoModel? user =
        loggedUser ?? context.read<LoggedUserInfoCubit>().state.userInfoModel;

    loggedUser = user;

    if (user == null) {
      if (!mounted) return;

      setState(() {
        _isSublineLoading = false;
        _sublineList = [];
        _selectedSubline = null;
        _sublineErrorMessage = "User information not found. Please login again.";
        _sublineController.clear();
      });

      _showSnackBar("User information not found. Please login again.");
      return;
    }

    _syncCompanyFromUser(user);

    if (!_isPranCompany) {
      if (!mounted) return;

      setState(() {
        _isSublineLoading = false;
        _sublineList = [];
        _selectedSubline = null;
        _sublineErrorMessage = null;
        _sublineController.clear();
      });
      return;
    }

    final String selectedOrganizationCode =
    (organizationCode ?? _selectedJoItem?.orgCode ?? '').trim();

    if (selectedOrganizationCode.isEmpty) {
      if (!mounted) return;

      setState(() {
        _isSublineLoading = false;
        _sublineList = [];
        _selectedSubline = null;
        _sublineErrorMessage =
        "Please select job order item first to load subline.";
        _sublineController.clear();
      });

      _showSnackBar("Please select job order item first to load subline.");
      return;
    }

    if (!mounted) return;

    setState(() {
      _isSublineLoading = true;
      _sublineErrorMessage = null;
      _sublineList = [];
      _selectedSubline = null;
      _sublineController.clear();
    });

    try {
      final Uri url = _u(
        '/ords/rpro/opm/batch/firm_plan_order_get_data',
        query: {
          'p_user_name': user.userId.toString(),
          'P_ORGANIZATION_CODE': selectedOrganizationCode,
        },
      );

      final http.Response response = await http.delete(
        url,
        headers: const {
          'Accept': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        throw Exception("Server error: ${response.statusCode}");
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid subline response.");
      }

      final SublineResponse sublineResponse = SublineResponse.fromJson(decoded);

      if (sublineResponse.statusCode != 200) {
        throw Exception(
          sublineResponse.message.isNotEmpty
              ? sublineResponse.message
              : "Failed to load subline list.",
        );
      }

      if (sublineResponse.sublineList.isEmpty) {
        throw Exception("No subline data found from API.");
      }

      if (!mounted) return;

      setState(() {
        _sublineList = sublineResponse.sublineList;
        _selectedSubline = null;
        _sublineController.clear();
        _sublineErrorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _sublineErrorMessage = e.toString().replaceFirst("Exception: ", "");
      });

      _showSnackBar(_sublineErrorMessage ?? "Subline load failed.");
    } finally {
      if (mounted) {
        setState(() {
          _isSublineLoading = false;
        });
      }
    }
  }

  Future<void> _submitRecipeData() async {
    FocusScope.of(context).unfocus();

    if (_isRecipeLoading) return;

    if (_selectedJoItem == null) {
      _showSnackBar("Please select an item first.");
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final FirmPlanOrderItem selectedItem = _selectedJoItem!;

    final String shift =
    (_selectedShift?.categoryName ?? _shiftController.text).trim();
    final String hr = _hrController.text.trim();

    final bool isPranCompany = _isPranCompany;
    final String subline = isPranCompany
        ? (_selectedSubline?.value ?? _sublineController.text).trim()
        : "";

    if (isPranCompany && subline.isEmpty) {
      _showSnackBar("Please select subline.");
      return;
    }

    final Map<String, dynamic> queryParams = {
      'p_hr': hr,
      'P_ITEM_CODE': selectedItem.itemCode,
      'P_ORG_CODE': selectedItem.orgCode,
      'p_shift': shift,
    };

    if (isPranCompany) {
      queryParams['p_subline'] = subline;
    }

    if (!mounted) return;

    setState(() {
      _isRecipeLoading = true;
      _recipeErrorMessage = null;
      _recipeSuccessMessage = null;
      _recipeList = [];
      _fpoCreateSuccessMessage = null;
      _fpoCreateErrorMessage = null;
    });

    try {
      final Uri url = _u(
        '/ords/rpro/opm/batch/firm_plan_order_get_data',
        query: queryParams,
      );

      final http.Response response = await http.post(
        url,
        headers: const {
          'Accept': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        throw Exception("Server error: ${response.statusCode}");
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid recipe response.");
      }

      final RecipeResponse recipeResponse = RecipeResponse.fromJson(decoded);

      if (recipeResponse.statusCode != 200) {
        throw Exception(
          recipeResponse.message.isNotEmpty
              ? recipeResponse.message
              : "Failed to submit data.",
        );
      }

      if (recipeResponse.recipeList.isEmpty) {
        throw Exception("No recipe data found from API.");
      }

      if (!mounted) return;

      setState(() {
        _recipeSuccessMessage = recipeResponse.message;
        _recipeList = recipeResponse.recipeList;
      });

      _showSnackBar(recipeResponse.message);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _recipeErrorMessage = e.toString().replaceFirst("Exception: ", "");
      });

      _showSnackBar(_recipeErrorMessage ?? "Something went wrong.");
    } finally {
      if (mounted) {
        setState(() {
          _isRecipeLoading = false;
        });
      }
    }
  }

  String _recipeUniqueKey(RecipeItem recipe) {
    return "${recipe.organizationCode}_${recipe.itemCode}_${recipe.recipeVersion}_${recipe.recipeValidityRuleId}";
  }

  String _cleanApiMessage(dynamic value) {
    if (value == null) return "";

    final String text = value.toString().trim();

    if (text.isEmpty || text.toLowerCase() == "null") {
      return "";
    }

    return text;
  }

  int? _readStatusCode(dynamic value) {
    if (value == null) return null;

    if (value is int) return value;

    return int.tryParse(value.toString().trim());
  }

  String _cleanQtyText(String value) {
    String text = value.trim();

    if (text.isEmpty || text.toLowerCase() == "null") {
      return "";
    }

    text = text.replaceAll(",", "").trim();

    final RegExp numberRegex = RegExp(r'[-+]?\d*\.?\d+');
    final RegExpMatch? match = numberRegex.firstMatch(text);

    if (match == null) {
      return "";
    }

    return match.group(0) ?? "";
  }

  String _readBatchSizeFromSelectedItem(FirmPlanOrderItem item) {
    final String qtyText = _cleanQtyText(item.orderQtyText.toString());

    if (qtyText.isNotEmpty) {
      return qtyText;
    }

    final String qty = _cleanQtyText(item.orderQty.toString());

    if (qty.isNotEmpty) {
      return qty;
    }

    return "";
  }

  Future<void> _createFpoFromRecipe(RecipeItem recipe) async {
    FocusScope.of(context).unfocus();

    if (_isFpoCreateLoading || _isFpoConfirmDialogOpen) {
      return;
    }

    final UserInfoModel? user =
        loggedUser ?? context.read<LoggedUserInfoCubit>().state.userInfoModel;

    loggedUser = user;

    if (user == null) {
      _showSnackBar("User information not found. Please login again.");
      return;
    }

    if (_selectedJoItem == null) {
      _showSnackBar("Please select job order item first.");
      return;
    }

    final FirmPlanOrderItem selectedItem = _selectedJoItem!;

    final String batchSize = _readBatchSizeFromSelectedItem(selectedItem);

    if (batchSize.isEmpty) {
      _showSnackBar("Batch size / quantity not found.");
      return;
    }

    final String shift = recipe.pShift.trim().isNotEmpty
        ? recipe.pShift.trim()
        : (_selectedShift?.categoryName ?? _shiftController.text).trim();

    final String hr = recipe.pHr.trim().isNotEmpty
        ? recipe.pHr.trim()
        : _hrController.text.trim();

    final String subline = recipe.pSubline.trim().isNotEmpty
        ? recipe.pSubline.trim()
        : (_selectedSubline?.value ?? _sublineController.text).trim();

    if (shift.isEmpty) {
      _showSnackBar("Shift not found.");
      return;
    }

    if (hr.isEmpty) {
      _showSnackBar("HR not found.");
      return;
    }

    final bool isPranCompany = _isPranCompany;

    if (isPranCompany && subline.isEmpty) {
      _showSnackBar("Subline not found.");
      return;
    }

    if (!mounted) return;

    _isFpoConfirmDialogOpen = true;

    final bool isConfirmed = await _showFpoCreateConfirmDialog(
      jobOrderNo: selectedItem.jobOrderNo,
      orgCode: recipe.organizationCode,
      productNo: recipe.itemCode,
      recipeVersion: recipe.recipeVersion,
      recipeDescription: recipe.recipeDescription,
      recipeValidityRuleId: recipe.recipeValidityRuleId,
      batchSize: batchSize,
      batchUom: recipe.primaryUomCode,
      shift: shift,
      hr: hr,
      subline: isPranCompany ? subline : "null",
    );

    _isFpoConfirmDialogOpen = false;

    if (!isConfirmed) {
      return;
    }

    final String recipeKey = _recipeUniqueKey(recipe);

    if (!mounted) return;

    setState(() {
      _isFpoCreateLoading = true;
      _creatingRecipeKey = recipeKey;
      _fpoCreateSuccessMessage = null;
      _fpoCreateErrorMessage = null;
    });

    try {
      final Map<String, dynamic> fpoQueryParams = {
        'p_user_name': user.userId.toString(),
        'p_org_code': recipe.organizationCode,
        'p_batch_size': batchSize,
        'p_batch_size_uom': recipe.primaryUomCode,
        'p_product_no': recipe.itemCode,
        'p_recipe_version': recipe.recipeVersion,
        'p_attribute20': selectedItem.jobOrderNo,
        'p_attribute10': shift,
        'p_attribute11': hr,
        'p_attribute21': isPranCompany ? subline : 'null',
      };

      final Uri url = _u(
        '/ords/rpro/opm/batch/FPOcreate',
        query: fpoQueryParams,
      );

      final http.Response response = await http.post(
        url,
        headers: const {
          'Accept': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        throw Exception("Server error: ${response.statusCode}");
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid server response.");
      }

      final int? statusCode = _readStatusCode(decoded['status_code']);
      final String status = _cleanApiMessage(decoded['status']).toUpperCase();
      final String returnStatus =
      _cleanApiMessage(decoded['return_status']).toUpperCase();

      final String message = _cleanApiMessage(decoded['message']);
      final String errorMessage = _cleanApiMessage(decoded['error_message']);

      final bool isStatusCodeError = statusCode != null && statusCode != 200;
      final bool isStatusTextError = status == "ERROR" ||
          status == "FAILED" ||
          returnStatus == "E" ||
          returnStatus == "F";

      if (isStatusCodeError || isStatusTextError) {
        throw Exception(
          errorMessage.isNotEmpty
              ? errorMessage
              : message.isNotEmpty
              ? message
              : "FPO create failed.",
        );
      }

      final String successMessage =
      message.isNotEmpty ? message : "FPO created successfully.";

      if (!mounted) return;

      setState(() {
        _fpoCreateSuccessMessage = successMessage;
      });

      _showSnackBar(successMessage);

      await _showFpoResponseDialog(
        title: "Batch Created",
        message: successMessage,
        isSuccess: true,
      );
    } catch (e) {
      if (!mounted) return;

      final String error = e.toString().replaceFirst("Exception: ", "");

      setState(() {
        _fpoCreateErrorMessage = error;
      });

      _showSnackBar(error);

      await _showFpoResponseDialog(
        title: "FPO Create Failed",
        message: error,
        isSuccess: false,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isFpoCreateLoading = false;
          _creatingRecipeKey = null;
        });
      }
    }
  }

  Future<bool> _showFpoCreateConfirmDialog({
    required String jobOrderNo,
    required String orgCode,
    required String productNo,
    required String recipeVersion,
    required String recipeDescription,
    required String recipeValidityRuleId,
    required String batchSize,
    required String batchUom,
    required String shift,
    required String hr,
    required String subline,
  }) async {
    if (!mounted) return false;

    final bool? result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text("Confirm FPO Create"),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _infoRow("JO No", jobOrderNo),
                _infoRow("Org Code", orgCode),
                _infoRow("Product No", productNo),
                _infoRow("Recipe Version", recipeVersion),
                if (recipeDescription.trim().isNotEmpty)
                  _infoRow("Recipe Description", recipeDescription),
                if (recipeValidityRuleId.trim().isNotEmpty)
                  _infoRow("Validity Rule ID", recipeValidityRuleId),
                _infoRow("Batch Size", "$batchSize $batchUom"),
                _infoRow("Shift", shift),
                _infoRow("HR", hr),
                if (_isPranCompany) _infoRow("Subline", subline),
                const SizedBox(height: 10),
                const Text(
                  "Are you sure you want to create this batch?",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text("Confirm"),
            ),
          ],
        );
      },
    );

    return result == true;
  }

  Future<void> _showFpoResponseDialog({
    required String title,
    required String message,
    required bool isSuccess,
  }) async {
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                isSuccess ? Icons.check_circle : Icons.error,
                color: isSuccess ? Colors.green : Colors.red,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(title)),
            ],
          ),
          content: Text(message),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isSuccess ? Colors.green : Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  void _showSnackBar(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    String? hintText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      border: const OutlineInputBorder(),
      enabledBorder: const OutlineInputBorder(),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.green, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 14,
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 135,
            child: Text(
              "$title:",
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(value.isEmpty ? "-" : value),
          ),
        ],
      ),
    );
  }

  String _jobOrderSelectedText(FirmPlanOrderItem item) {
    return "JO: ${item.jobOrderNo} | Org: ${item.orgCode} | Item: ${item.itemCode} | Qty: ${item.orderQtyText}";
  }

  String _jobOrderSearchText(FirmPlanOrderItem item) {
    return [
      item.jobOrderNo,
      item.orgCode,
      item.itemCode,
      item.itemName,
      item.itemUom,
      item.orderQtyText,
      item.orderQty,
    ].join(" ").toLowerCase();
  }

  void _selectJobOrderItem(FirmPlanOrderItem? value) {
    final String previousOrgCode = (_selectedJoItem?.orgCode ?? '').trim();
    final String newOrgCode = (value?.orgCode ?? '').trim();
    final bool shouldReloadSubline =
        _isPranCompany && value != null && previousOrgCode != newOrgCode;

    setState(() {
      _selectedJoItem = value;
      _recipeList = [];
      _recipeErrorMessage = null;
      _recipeSuccessMessage = null;
      _fpoCreateSuccessMessage = null;
      _fpoCreateErrorMessage = null;

      if (_isPranCompany && (value == null || shouldReloadSubline)) {
        _sublineList = [];
        _selectedSubline = null;
        _sublineErrorMessage = null;
        _sublineController.clear();
      } else if (!_isPranCompany) {
        _sublineController.clear();
      }
    });

    if (shouldReloadSubline) {
      _getSublineList(organizationCode: newOrgCode);
    }
  }

  Widget _jobOrderDropdownField() {
    final FirmPlanOrderItem? selectedItem = _selectedJoItem;

    return InkWell(
      borderRadius: BorderRadius.circular(4),
      onTap: _joList.isEmpty
          ? null
          : () async {
        FocusScope.of(context).unfocus();

        final FirmPlanOrderItem? value =
        await _showJobOrderSearchBottomSheet();

        if (!mounted || value == null) return;

        _selectJobOrderItem(value);
      },
      child: InputDecorator(
        decoration: _inputDecoration(
          label: "Select Job Order Item",
        ).copyWith(
          suffixIcon: const Icon(Icons.keyboard_arrow_down),
        ),
        child: Text(
          selectedItem == null
              ? "Select Job Order Item"
              : _jobOrderSelectedText(selectedItem),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            fontWeight:
            selectedItem == null ? FontWeight.w400 : FontWeight.w600,
            color: selectedItem == null ? Colors.grey.shade600 : Colors.black,
          ),
        ),
      ),
    );
  }

  Future<FirmPlanOrderItem?> _showJobOrderSearchBottomSheet() async {
    return showModalBottomSheet<FirmPlanOrderItem>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(18),
        ),
      ),
      builder: (BuildContext sheetContext) {
        return _JobOrderSearchBottomSheet(
          joList: _joList,
          selectedJoItem: _selectedJoItem,
          jobOrderSearchText: _jobOrderSearchText,
        );
      },
    );
  }

  Widget _shiftDropdownField() {
    final ShiftItem? currentValue =
    _selectedShift != null && _shiftList.contains(_selectedShift)
        ? _selectedShift
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<ShiftItem>(
          value: currentValue,
          isExpanded: true,
          itemHeight: null,
          menuMaxHeight: 350,
          decoration: _inputDecoration(
            label: "Shift",
            hintText: _isShiftLoading ? "Loading shift..." : "Select Shift",
          ),
          selectedItemBuilder: (BuildContext context) {
            return _shiftList.map((ShiftItem item) {
              return Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  item.categoryName,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }).toList();
          },
          items: _shiftList.map((ShiftItem item) {
            return DropdownMenuItem<ShiftItem>(
              value: item,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.categoryName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.hrRate,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.blueGrey,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
          onChanged: _isShiftLoading
              ? null
              : (ShiftItem? value) {
            setState(() {
              _selectedShift = value;
              _shiftController.text = value?.categoryName ?? "";

              _recipeList = [];
              _recipeErrorMessage = null;
              _recipeSuccessMessage = null;
              _fpoCreateSuccessMessage = null;
              _fpoCreateErrorMessage = null;
            });
          },
          validator: (ShiftItem? value) {
            if (value == null || value.categoryName.trim().isEmpty) {
              return "Please select shift";
            }

            return null;
          },
        ),
        if (_shiftErrorMessage != null) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              border: Border.all(color: Colors.red.shade200),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _shiftErrorMessage!,
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _sublineDropdownField() {
    if (!_isPranCompany) {
      return const SizedBox.shrink();
    }

    final SublineItem? currentValue =
    _selectedSubline != null && _sublineList.contains(_selectedSubline)
        ? _selectedSubline
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<SublineItem>(
          value: currentValue,
          isExpanded: true,
          menuMaxHeight: 320,
          decoration: _inputDecoration(
            label: "Subline",
            hintText: _isSublineLoading
                ? "Loading subline..."
                : _sublineList.isEmpty
                ? "No subline found"
                : "Select Subline",
          ).copyWith(
            suffixIcon: _isSublineLoading
                ? const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
                : IconButton(
              tooltip: "Reload Subline",
              onPressed: () => _getSublineList(),
              icon: const Icon(Icons.refresh),
            ),
          ),
          selectedItemBuilder: (BuildContext context) {
            return _sublineList.map((SublineItem item) {
              return Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  item.selectedText,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }).toList();
          },
          items: _sublineList.map((SublineItem item) {
            return DropdownMenuItem<SublineItem>(
              value: item,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.selectedText,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (item.detailsText.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        item.detailsText,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.blueGrey,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }).toList(),
          onChanged: _isSublineLoading || _sublineList.isEmpty
              ? null
              : (SublineItem? value) {
            setState(() {
              _selectedSubline = value;
              _sublineController.text = value?.value ?? "";

              _recipeList = [];
              _recipeErrorMessage = null;
              _recipeSuccessMessage = null;
              _fpoCreateSuccessMessage = null;
              _fpoCreateErrorMessage = null;
            });
          },
          validator: (SublineItem? value) {
            if (!_isPranCompany) return null;

            final String selectedValue =
            (value?.value ?? _sublineController.text).trim();

            if (selectedValue.isEmpty) {
              return "Please select subline";
            }

            return null;
          },
        ),
        if (_sublineErrorMessage != null) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              border: Border.all(color: Colors.red.shade200),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _sublineErrorMessage!,
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _selectedItemDetails() {
    if (_selectedJoItem == null) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 56,
                    child: _shiftDropdownField(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 1,
                  child: SizedBox(
                    height: 56,
                    child: TextFormField(
                      controller: _hrController,
                      keyboardType: TextInputType.number,
                      textInputAction: _isPranCompany
                          ? TextInputAction.next
                          : TextInputAction.done,
                      decoration: _inputDecoration(
                        label: "HR",
                        hintText: "2",
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Please enter HR";
                        }

                        return null;
                      },
                    ),
                  ),
                ),
              ],
            ),
            if (_isPranCompany) ...[
              const SizedBox(height: 12),
              _sublineDropdownField(),
            ],
            const SizedBox(height: 14),
            SizedBox(
              height: 48,
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isRecipeLoading ? null : _submitRecipeData,
                icon: _isRecipeLoading
                    ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.send),
                label: Text(_isRecipeLoading ? "Submitting..." : "Submit"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _recipeResultWidget() {
    if (_recipeErrorMessage == null &&
        _recipeSuccessMessage == null &&
        _recipeList.isEmpty &&
        _fpoCreateSuccessMessage == null &&
        _fpoCreateErrorMessage == null) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        const SizedBox(height: 16),
        if (_recipeErrorMessage != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              border: Border.all(color: Colors.red.shade200),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _recipeErrorMessage!,
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        if (_recipeSuccessMessage != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              border: Border.all(color: Colors.green.shade200),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _recipeSuccessMessage!,
              style: const TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        if (_recipeList.isNotEmpty) ...[
          const SizedBox(height: 12),
          Card(
            elevation: 2,
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Recipe List",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Tap any recipe item to create FPO",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blueGrey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Divider(),
                  ..._recipeList.map((RecipeItem recipe) {
                    final String recipeKey = _recipeUniqueKey(recipe);
                    final bool isCreatingThisRecipe =
                        _isFpoCreateLoading && _creatingRecipeKey == recipeKey;

                    return InkWell(
                      onTap: _isFpoCreateLoading || _isFpoConfirmDialogOpen
                          ? null
                          : () {
                        _createFpoFromRecipe(recipe);
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isCreatingThisRecipe
                              ? Colors.green.shade50
                              : Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isCreatingThisRecipe
                                ? Colors.green
                                : Colors.grey.shade300,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _infoRow("Org Code", recipe.organizationCode),
                            _infoRow("Recipe Version", recipe.recipeVersion),
                            if (recipe.recipeDescription.trim().isNotEmpty)
                              _infoRow(
                                "Recipe Description",
                                recipe.recipeDescription,
                              ),
                            if (recipe.recipeValidityRuleId.trim().isNotEmpty)
                              _infoRow(
                                "Validity Rule ID",
                                recipe.recipeValidityRuleId,
                              ),
                            _infoRow("Primary UOM", recipe.primaryUomCode),
                            _infoRow("Item Code", recipe.itemCode),
                            _infoRow("Shift", recipe.pShift),
                            _infoRow("HR", recipe.pHr),
                            if (_isPranCompany)
                              _infoRow("Subline", recipe.pSubline),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
        ],
        if (_fpoCreateErrorMessage != null) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              border: Border.all(color: Colors.red.shade200),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _fpoCreateErrorMessage!,
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
        if (_fpoCreateSuccessMessage != null) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              border: Border.all(color: Colors.green.shade200),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _fpoCreateSuccessMessage!,
              style: const TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _loadingWidget() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.only(top: 30),
        child: CircularProgressIndicator(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: 'opm40${widget.fromName}'),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SizedBox(height: 12),
              if (_isLoading) _loadingWidget(),
              if (!_isLoading && _errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    border: Border.all(color: Colors.red.shade200),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
              if (!_isLoading && _joList.isNotEmpty) ...[
                _jobOrderDropdownField(),
                const SizedBox(height: 16),
                _selectedItemDetails(),
                _recipeResultWidget(),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: const UserDetailsWidget(),
    );
  }
}

class _JobOrderSearchBottomSheet extends StatefulWidget {
  const _JobOrderSearchBottomSheet({
    required this.joList,
    required this.selectedJoItem,
    required this.jobOrderSearchText,
  });

  final List<FirmPlanOrderItem> joList;
  final FirmPlanOrderItem? selectedJoItem;
  final String Function(FirmPlanOrderItem item) jobOrderSearchText;

  @override
  State<_JobOrderSearchBottomSheet> createState() =>
      _JobOrderSearchBottomSheetState();
}

class _JobOrderSearchBottomSheetState
    extends State<_JobOrderSearchBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  late List<FirmPlanOrderItem> _filteredList;

  @override
  void initState() {
    super.initState();
    _filteredList = List<FirmPlanOrderItem>.from(widget.joList);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _filterList(String value) {
    final String query = value.trim().toLowerCase();

    setState(() {
      if (query.isEmpty) {
        _filteredList = List<FirmPlanOrderItem>.from(widget.joList);
      } else {
        _filteredList = widget.joList.where((FirmPlanOrderItem item) {
          return widget.jobOrderSearchText(item).contains(query);
        }).toList();
      }
    });
  }

  void _clearSearch() {
    _searchController.clear();

    setState(() {
      _filteredList = List<FirmPlanOrderItem>.from(widget.joList);
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (
          BuildContext context,
          ScrollController scrollController,
          ) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 14,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            children: [
              Container(
                height: 4,
                width: 45,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      "Select Job Order Item",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                autofocus: true,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: "Search by JO, Org, Item, Qty...",
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                    onPressed: _clearSearch,
                    icon: const Icon(Icons.clear),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                onChanged: _filterList,
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Found ${_filteredList.length} item(s)",
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.blueGrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _filteredList.isEmpty
                    ? const Center(
                  child: Text(
                    "No item found",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )
                    : ListView.builder(
                  controller: scrollController,
                  itemCount: _filteredList.length,
                  itemBuilder: (
                      BuildContext context,
                      int index,
                      ) {
                    final FirmPlanOrderItem item = _filteredList[index];

                    final bool isSelected =
                        widget.selectedJoItem == item;

                    return InkWell(
                      onTap: () {
                        Navigator.of(context).pop(item);
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.green.shade50
                              : Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? Colors.green
                                : Colors.grey.shade300,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "JO No: ${item.jobOrderNo}",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Org Code: ${item.orgCode}",
                                    style: const TextStyle(
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "Item Code: ${item.itemCode}",
                                    style: const TextStyle(
                                      fontSize: 12,
                                    ),
                                  ),
                                  if (item.itemName
                                      .trim()
                                      .isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      "Item Name: ${item.itemName}",
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 2),
                                  Text(
                                    "Quantity: ${item.orderQtyText} ${item.itemUom}",
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              const Padding(
                                padding: EdgeInsets.only(left: 8),
                                child: Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 20,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}