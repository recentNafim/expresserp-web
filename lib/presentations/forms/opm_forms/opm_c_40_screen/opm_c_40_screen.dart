//
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
//
// import 'package:pran_rfl_erp/app_data/models/company_model.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
// import 'package:pran_rfl_erp/config/app_config.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
//
// import '../opm_c_42_screen/opm_c_42_screen.dart';
//
// import 'models/firm_plan_order_item.dart';
// import 'models/recipe_item.dart';
// import 'models/shift_item.dart';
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
//   /// API te subline name na, selected subline er SLNO pathate hobe.
//   String get slnoText => slno?.toString() ?? "";
//
//   /// Dropdown-er internal/controller value hisebe SLNO rakha hocche.
//   String get value => slnoText;
//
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
//
//         if (text.isNotEmpty && text.toLowerCase() != "null") {
//           return text;
//         }
//       }
//     }
//
//     final Map<String, dynamic> lowerMap = {};
//
//     map.forEach((dynamic key, dynamic value) {
//       lowerMap[key.toString().toLowerCase()] = value;
//     });
//
//     for (final String key in keys) {
//       final dynamic value = lowerMap[key.toLowerCase()];
//       final String text = (value ?? "").toString().trim();
//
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
//
//     if (text.isEmpty) return null;
//
//     return int.tryParse(text);
//   }
//
//   static num? _readStaticNum(
//       Map<dynamic, dynamic> map,
//       List<String> keys,
//       ) {
//     final String text = _readStaticString(map, keys);
//
//     if (text.isEmpty) return null;
//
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
//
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
//   const OpmC40Screen({
//     super.key,
//     required this.fromName,
//   });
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
//   const _OpmC40Body({
//     required this.fromName,
//   });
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
//     loggedUser =
//         context.read<LoggedUserInfoCubit>().state.userInfoModel;
//
//     WidgetsBinding.instance.addPostFrameCallback((_) async {
//       if (!mounted) return;
//
//       // Company login user model theke na, CompanySelectScreen-e
//       // select kore local database-e save kora CompanyModel theke load hobe.
//       await _loadSelectedCompany();
//
//       if (!mounted) return;
//       await _getFirmPlanOrderData();
//
//       if (!mounted) return;
//       await _getShiftList();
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
//     if (query == null) return uri;
//
//     return uri.replace(
//       queryParameters: query.map(
//             (key, value) => MapEntry(key, value.toString()),
//       ),
//     );
//   }
//
//   Future<void> _loadSelectedCompany() async {
//     try {
//       final CompanyModel? selectedCompany =
//       await getIt<LocalDataRepository>().getCompany();
//
//       final String companyName =
//       (selectedCompany?.comName ?? '').trim();
//
//       if (!mounted) return;
//
//       setState(() {
//         _companyText = companyName;
//         _isPranCompanyValue = _resolveIsPranCompany();
//
//         if (!_isPranCompanyValue) {
//           _sublineController.clear();
//           _selectedSubline = null;
//           _sublineList = [];
//           _sublineErrorMessage = null;
//           _isSublineLoading = false;
//         }
//       });
//
//       debugPrint(
//         '++++++++ SELECTED COMPANY FROM LOCAL: $_companyText ++++++++',
//       );
//       debugPrint(
//         '++++++++ IS PRAN COMPANY: $_isPranCompanyValue ++++++++',
//       );
//     } catch (e, stackTrace) {
//       debugPrint('Selected company load error: $e');
//       debugPrintStack(stackTrace: stackTrace);
//
//       if (!mounted) return;
//
//       setState(() {
//         _companyText = '';
//         _isPranCompanyValue = false;
//         _sublineController.clear();
//         _selectedSubline = null;
//         _sublineList = [];
//         _sublineErrorMessage = null;
//         _isSublineLoading = false;
//       });
//     }
//   }
//
//   bool _resolveIsPranCompany() {
//     final String company = _companyText
//         .trim()
//         .toLowerCase()
//         .replaceAll(RegExp(r'[_\-]+'), ' ')
//         .replaceAll(RegExp(r'\s+'), ' ');
//
//     debugPrint('++++++++ COMPANY TEXT: $_companyText ++++++++');
//     debugPrint('++++++++ NORMALIZED COMPANY: $company ++++++++');
//
//     // PRAN age check korte hobe, jate "PRAN-RFL" type name-o
//     // PRAN flow hisebe detect hoy.
//     if (company.contains('pran')) {
//       return true;
//     }
//
//     if (company.contains('rfl')) {
//       return false;
//     }
//
//     return false;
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
//       final http.Response response = await http.put(
//         url,
//         headers: const {
//           'Accept': 'application/json',
//         },
//       );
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
//     } catch (e) {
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
//       final http.Response response = await http.get(
//         url,
//         headers: const {
//           'Accept': 'application/json',
//         },
//       );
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
//       // IMPORTANT: Page load-er shomoy kono Job Order auto-select hobe na.
//       // User dropdown theke select korar por-e selected card/form show hobe.
//       setState(() {
//         _joList = firmPlanOrderResponse.joList;
//         _selectedJoItem = null;
//         _recipeList = [];
//         _recipeErrorMessage = null;
//         _recipeSuccessMessage = null;
//         _fpoCreateSuccessMessage = null;
//         _fpoCreateErrorMessage = null;
//
//         // Job Order select na howa porjonto subline-o unselected/empty thakbe.
//         _sublineList = [];
//         _selectedSubline = null;
//         _sublineErrorMessage = null;
//         _isSublineLoading = false;
//         _sublineController.clear();
//       });
//     } catch (e) {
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
//       final http.Response response = await http.delete(
//         url,
//         headers: const {
//           'Accept': 'application/json',
//         },
//       );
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
//     } catch (e) {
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
//     if (_isRecipeLoading) return;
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
//
//     // IMPORTANT:
//     // API te p_subline er moddhe subline name na,
//     // selected subline er SLNO pathate hobe.
//     final String sublineSlno = isPranCompany
//         ? (_selectedSubline?.slnoText ?? _sublineController.text).trim()
//         : "";
//
//     if (isPranCompany && sublineSlno.isEmpty) {
//       _showSnackBar("Please select valid subline.");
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
//       queryParams['p_subline'] = sublineSlno;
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
//       final http.Response response = await http.post(
//         url,
//         headers: const {
//           'Accept': 'application/json',
//         },
//       );
//
//       if (response.statusCode != 200) {
//         throw Exception("Server error: ${response.statusCode}");
//       }
//
//       final dynamic decoded = jsonDecode(response.body);
//
//       if (decoded is! Map<String, dynamic>) {
//         throw Exception("Invalid recipe response.");
//       }
//
//       final RecipeResponse recipeResponse = RecipeResponse.fromJson(decoded);
//
//       if (recipeResponse.statusCode != 200) {
//         throw Exception(
//           recipeResponse.message.isNotEmpty
//               ? recipeResponse.message
//               : "Failed to submit data.",
//         );
//       }
//
//       if (recipeResponse.recipeList.isEmpty) {
//         throw Exception("No recipe data found from API.");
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
//     return "${recipe.organizationCode}_${recipe.itemCode}_${recipe.recipeVersion}_${recipe.recipeValidityRuleId}";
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
//   String _readValueFromApiMessage(String message, String key) {
//     final RegExp regExp = RegExp(
//       '${RegExp.escape(key)}\\s*:\\s*([^,\\n]+)',
//       caseSensitive: false,
//     );
//
//     final RegExpMatch? match = regExp.firstMatch(message);
//
//     if (match == null) return "";
//
//     final String value = (match.group(1) ?? "").trim();
//
//     if (value.isEmpty || value.toLowerCase() == "null") {
//       return "";
//     }
//
//     return value;
//   }
//
//   String _buildFpoSuccessMessageForUi({
//     required String apiMessage,
//     required bool isPranCompany,
//     required String orgCode,
//     required String productNo,
//     required String recipeVersion,
//     required String pranJobNo,
//   }) {
//     final String safeMessage = apiMessage.trim().isNotEmpty
//         ? apiMessage.trim()
//         : "Firm Plan created successfully.";
//
//     if (!isPranCompany) {
//       return safeMessage;
//     }
//
//     final String batchNo = _readValueFromApiMessage(safeMessage, "Batch No");
//     final String org = _readValueFromApiMessage(safeMessage, "Org");
//     final String product = _readValueFromApiMessage(safeMessage, "Product");
//     final String version = _readValueFromApiMessage(safeMessage, "Version");
//     final String apiSublineNo = _readValueFromApiMessage(safeMessage, "Subline");
//     final String apiJobNo = _readValueFromApiMessage(safeMessage, "Job Order No");
//
//     final List<String> lines = [
//       "Firm Plan created successfully.",
//     ];
//
//     if (batchNo.isNotEmpty) {
//       lines.add("Batch No: $batchNo");
//     }
//
//     final String displayOrg = org.isNotEmpty ? org : orgCode;
//     if (displayOrg.trim().isNotEmpty) {
//       lines.add("Org: $displayOrg");
//     }
//
//     final String displayProduct = product.isNotEmpty ? product : productNo;
//     if (displayProduct.trim().isNotEmpty) {
//       lines.add("Product: $displayProduct");
//     }
//
//     final String displayVersion = version.isNotEmpty ? version : recipeVersion;
//     if (displayVersion.trim().isNotEmpty) {
//       lines.add("Version: $displayVersion");
//     }
//
//     // PRAN-er khetre API message-er "Subline" value-i user-er Job No hisebe show korte hobe.
//     // Example: Subline: 10106260332, Job Order No: 320 => UI te Job No: 10106260332
//     final String displayJobNo = apiSublineNo.trim().isNotEmpty
//         ? apiSublineNo.trim()
//         : (pranJobNo.trim().isNotEmpty ? pranJobNo.trim() : apiJobNo);
//
//     if (displayJobNo.trim().isNotEmpty) {
//       lines.add("Job No: $displayJobNo");
//     }
//
//     return lines.join("\n");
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
//     // FPO create er jonno-o subline field-e SLNO rakha hocche.
//     final String subline = recipe.pSubline.trim().isNotEmpty
//         ? recipe.pSubline.trim()
//         : (_selectedSubline?.slnoText ?? _sublineController.text).trim();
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
//     // API te subline-er SLNO pathano hoy, but UI te actual subline number Job No hisebe show korte hobe.
//     // Example: selected subline = 10106260332, SLNO = 320.
//     final String pranJobDisplayNo = isPranCompany
//         ? ((_selectedSubline?.displayName ?? '').trim().isNotEmpty
//         ? _selectedSubline!.displayName.trim()
//         : (recipe.pSubline.trim().isNotEmpty ? recipe.pSubline.trim() : subline))
//         : "";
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
//       recipeDescription: recipe.recipeDescription,
//       recipeValidityRuleId: recipe.recipeValidityRuleId,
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
//         'TYPE': 'FPO',
//       };
//
//       final Uri url = _u(
//         '/ords/rpro/opm/batch/FPOcreate',
//         query: fpoQueryParams,
//       );
//
//       final http.Response response = await http.post(
//         url,
//         headers: const {
//           'Accept': 'application/json',
//         },
//       );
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
//       final String apiSuccessMessage =
//       message.isNotEmpty ? message : "Firm Plan created successfully.";
//
//       final String successMessage = _buildFpoSuccessMessageForUi(
//         apiMessage: apiSuccessMessage,
//         isPranCompany: isPranCompany,
//         orgCode: recipe.organizationCode,
//         productNo: recipe.itemCode,
//         recipeVersion: recipe.recipeVersion,
//         pranJobNo: pranJobDisplayNo,
//       );
//
//       if (!mounted) return;
//
//       setState(() {
//         _fpoCreateSuccessMessage = successMessage;
//       });
//
//       _showSnackBar("Firm plan created successfully.");
//
//       await _showFpoResponseDialog(
//         title: "Batch Created",
//         message: successMessage,
//         isSuccess: true,
//       );
//
//       // Only after a successful FPO creation AND after user presses OK,
//       // open the Convert FPO to Batch (OPM-C-42) screen.
//       if (!mounted) return;
//       Navigator.of(context).push<void>(
//         MaterialPageRoute<void>(
//           builder: (_) => OpmC42Screen(fromName: widget.fromName),
//         ),
//       );
//     } catch (e) {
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
//     required String recipeDescription,
//     required String recipeValidityRuleId,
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
//                 // Confirm dialog-e always selected Job Order-er JO No show korte hobe.
//                 // PRAN-er subline/SLNO ekhane show kora jabe na, karon user dropdown theke JO select kore.
//                 _infoRow("JO No", jobOrderNo),
//                 _infoRow("Org Code", orgCode),
//                 _infoRow("Product No", productNo),
//                 _infoRow("Recipe Version", recipeVersion),
//                 if (recipeDescription.trim().isNotEmpty)
//                   _infoRow("Recipe Description", recipeDescription),
//                 // if (recipeValidityRuleId.trim().isNotEmpty)
//                 //   _infoRow("Validity Rule ID", recipeValidityRuleId),
//                 _infoRow("Quantity", "$batchSize $batchUom"),
//                 if (!_isPranCompany) ...[
//                   _infoRow("Shift", shift),
//                   _infoRow("HR", hr),
//                 ],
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
//           content: SingleChildScrollView(
//             child: Text(
//               message,
//               style: TextStyle(
//                 fontWeight: isSuccess ? FontWeight.w600 : FontWeight.w500,
//                 height: 1.4,
//               ),
//             ),
//           ),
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
//             width: 135,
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
//   Widget _selectedJobOrderCard() {
//     final FirmPlanOrderItem? item = _selectedJoItem;
//
//     if (item == null) {
//       return const SizedBox.shrink();
//     }
//
//     return Card(
//       elevation: 2,
//       margin: EdgeInsets.zero,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(10),
//         side: BorderSide(
//           color: Colors.green.shade200,
//         ),
//       ),
//       child: Container(
//         width: double.infinity,
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: Colors.green.shade50,
//           borderRadius: BorderRadius.circular(10),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 const Icon(
//                   Icons.check_circle,
//                   color: Colors.green,
//                   size: 20,
//                 ),
//                 const SizedBox(width: 8),
//                 const Expanded(
//                   child: Text(
//                     "Selected Job Order Item",
//                     style: TextStyle(
//                       fontSize: 15,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.green,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 10),
//             const Divider(height: 1),
//             const SizedBox(height: 10),
//             _selectedJobOrderInfoRow(
//               "JO No",
//               item.jobOrderNo,
//             ),
//             _selectedJobOrderInfoRow(
//               "Organization",
//               item.orgCode,
//             ),
//             _selectedJobOrderInfoRow(
//               "Item Code",
//               item.itemCode,
//             ),
//             _selectedJobOrderInfoRow(
//               "Item Name",
//               item.itemName,
//             ),
//             _selectedJobOrderInfoRow(
//               "Quantity",
//               [
//                 item.orderQtyText.trim(),
//                 item.itemUom.trim(),
//               ].where((value) => value.isNotEmpty).join(" "),
//               showBottomPadding: false,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _selectedJobOrderInfoRow(
//       String title,
//       String value, {
//         bool showBottomPadding = true,
//       }) {
//     return Padding(
//       padding: EdgeInsets.only(
//         bottom: showBottomPadding ? 7 : 0,
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 105,
//             child: Text(
//               "$title:",
//               style: const TextStyle(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.blueGrey,
//               ),
//             ),
//           ),
//           Expanded(
//             child: Text(
//               value.trim().isEmpty ? "-" : value,
//               style: const TextStyle(
//                 fontSize: 13,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.black87,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Future<FirmPlanOrderItem?> _showJobOrderSearchBottomSheet() async {
//     return showModalBottomSheet<FirmPlanOrderItem>(
//       context: context,
//       isScrollControlled: true,
//       useSafeArea: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(
//           top: Radius.circular(18),
//         ),
//       ),
//       builder: (BuildContext sheetContext) {
//         return _JobOrderSearchBottomSheet(
//           joList: _joList,
//           selectedJoItem: _selectedJoItem,
//           jobOrderSearchText: _jobOrderSearchText,
//         );
//       },
//     );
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
//                   mainAxisSize: MainAxisSize.min,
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
//           },
//           validator: (ShiftItem? value) {
//             if (value == null || value.categoryName.trim().isEmpty) {
//               return "Please select shift";
//             }
//
//             return null;
//           },
//         ),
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
//               // Controller-e selected subline er SLNO store hobe.
//               _sublineController.text = value?.slnoText ?? "";
//
//               _recipeList = [];
//               _recipeErrorMessage = null;
//               _recipeSuccessMessage = null;
//               _fpoCreateSuccessMessage = null;
//               _fpoCreateErrorMessage = null;
//             });
//           },
//           validator: (SublineItem? value) {
//             if (!_isPranCompany) return null;
//
//             final String selectedValue =
//             (value?.slnoText ?? _sublineController.text).trim();
//
//             if (selectedValue.isEmpty) {
//               return "Please select valid subline";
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
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Expanded(
//                   flex: 2,
//                   child: _shiftDropdownField(),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   flex: 1,
//                   child: TextFormField(
//                     controller: _hrController,
//                     keyboardType: TextInputType.number,
//                     textInputAction: _isPranCompany
//                         ? TextInputAction.next
//                         : TextInputAction.done,
//                     decoration: _inputDecoration(
//                       label: "HR",
//                       hintText: "2",
//                     ),
//                     validator: (value) {
//                       if (value == null || value.trim().isEmpty) {
//                         return "Please enter HR";
//                       }
//
//                       return null;
//                     },
//                   ),
//                 ),
//               ],
//             ),
//             if (_isPranCompany) ...[
//               const SizedBox(height: 12),
//               _sublineDropdownField(),
//             ],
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
//                 label: Text(_isRecipeLoading ? "Loading..." : "Load"),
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
//                             _infoRow("Org Code", recipe.organizationCode),
//                             _infoRow("Recipe Version", recipe.recipeVersion),
//                             if (recipe.recipeDescription.trim().isNotEmpty)
//                               _infoRow(
//                                 "Recipe Description",
//                                 recipe.recipeDescription,
//                               ),
//                             // if (recipe.recipeValidityRuleId.trim().isNotEmpty)
//                             //   _infoRow(
//                             //     "Validity Rule ID",
//                             //     recipe.recipeValidityRuleId,
//                             //   ),
//                             _infoRow("Primary UOM", recipe.primaryUomCode),
//                             _infoRow("Item Code", recipe.itemCode),
//                             if (!_isPranCompany) ...[
//                               _infoRow("Shift", recipe.pShift),
//                               _infoRow("HR", recipe.pHr),
//                             ],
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
//                 if (_selectedJoItem != null) ...[
//                   const SizedBox(height: 10),
//                   _selectedJobOrderCard(),
//                 ],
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
// class _JobOrderSearchBottomSheet extends StatefulWidget {
//   const _JobOrderSearchBottomSheet({
//     required this.joList,
//     required this.selectedJoItem,
//     required this.jobOrderSearchText,
//   });
//
//   final List<FirmPlanOrderItem> joList;
//   final FirmPlanOrderItem? selectedJoItem;
//   final String Function(FirmPlanOrderItem item) jobOrderSearchText;
//
//   @override
//   State<_JobOrderSearchBottomSheet> createState() =>
//       _JobOrderSearchBottomSheetState();
// }
//
// class _JobOrderSearchBottomSheetState
//     extends State<_JobOrderSearchBottomSheet> {
//   final TextEditingController _searchController = TextEditingController();
//   final FocusNode _searchFocusNode = FocusNode();
//
//   late List<FirmPlanOrderItem> _filteredList;
//
//   @override
//   void initState() {
//     super.initState();
//     _filteredList = List<FirmPlanOrderItem>.from(widget.joList);
//   }
//
//   @override
//   void dispose() {
//     _searchController.dispose();
//     _searchFocusNode.dispose();
//     super.dispose();
//   }
//
//   void _filterList(String value) {
//     final String query = value.trim().toLowerCase();
//
//     setState(() {
//       if (query.isEmpty) {
//         _filteredList = List<FirmPlanOrderItem>.from(widget.joList);
//       } else {
//         _filteredList = widget.joList.where((FirmPlanOrderItem item) {
//           return widget.jobOrderSearchText(item).contains(query);
//         }).toList();
//       }
//     });
//   }
//
//   void _clearSearch() {
//     _searchController.clear();
//
//     setState(() {
//       _filteredList = List<FirmPlanOrderItem>.from(widget.joList);
//     });
//   }
//
//   Widget _buildJobOrderTile(
//       BuildContext context,
//       FirmPlanOrderItem item,
//       ) {
//     final bool isSelected = widget.selectedJoItem == item;
//
//     return InkWell(
//       onTap: () {
//         Navigator.of(context).pop(item);
//       },
//       borderRadius: BorderRadius.circular(10),
//       child: Container(
//         width: double.infinity,
//         margin: const EdgeInsets.only(bottom: 8),
//         padding: const EdgeInsets.all(10),
//         decoration: BoxDecoration(
//           color: isSelected ? Colors.green.shade50 : Colors.grey.shade50,
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(
//             color: isSelected ? Colors.green : Colors.grey.shade300,
//           ),
//         ),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text(
//                     "JO No: ${item.jobOrderNo}",
//                     style: const TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 13,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     "Org Code: ${item.orgCode}",
//                     style: const TextStyle(fontSize: 12),
//                   ),
//                   const SizedBox(height: 2),
//                   Text(
//                     "Item Code: ${item.itemCode}",
//                     style: const TextStyle(fontSize: 12),
//                   ),
//                   if (item.itemName.trim().isNotEmpty) ...[
//                     const SizedBox(height: 2),
//                     Text(
//                       "Item Name: ${item.itemName}",
//                       maxLines: 2,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(fontSize: 12),
//                     ),
//                   ],
//                   const SizedBox(height: 2),
//                   Text(
//                     "Quantity: ${item.orderQtyText} ${item.itemUom}",
//                     style: const TextStyle(
//                       fontSize: 12,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             if (isSelected)
//               const Padding(
//                 padding: EdgeInsets.only(left: 8),
//                 child: Icon(
//                   Icons.check_circle,
//                   color: Colors.green,
//                   size: 20,
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
//
//     return AnimatedPadding(
//       duration: const Duration(milliseconds: 180),
//       curve: Curves.easeOut,
//       padding: EdgeInsets.only(bottom: keyboardInset),
//       child: DraggableScrollableSheet(
//         expand: false,
//         initialChildSize: 0.78,
//         minChildSize: 0.45,
//         maxChildSize: 0.92,
//         builder: (
//             BuildContext context,
//             ScrollController scrollController,
//             ) {
//           return CustomScrollView(
//             controller: scrollController,
//             keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
//             slivers: [
//               SliverPadding(
//                 padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
//                 sliver: SliverToBoxAdapter(
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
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
//                               Navigator.of(context).pop();
//                             },
//                             icon: const Icon(Icons.close),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 8),
//                       TextField(
//                         controller: _searchController,
//                         focusNode: _searchFocusNode,
//                         autofocus: true,
//                         textInputAction: TextInputAction.search,
//                         decoration: InputDecoration(
//                           hintText: "Search by JO, Org, Item, Qty...",
//                           prefixIcon: const Icon(Icons.search),
//                           suffixIcon: _searchController.text.isEmpty
//                               ? null
//                               : IconButton(
//                             onPressed: _clearSearch,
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
//                         onChanged: _filterList,
//                       ),
//                       const SizedBox(height: 10),
//                       Align(
//                         alignment: Alignment.centerLeft,
//                         child: Text(
//                           "Found ${_filteredList.length} item(s)",
//                           style: const TextStyle(
//                             fontSize: 12,
//                             color: Colors.blueGrey,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                     ],
//                   ),
//                 ),
//               ),
//               if (_filteredList.isEmpty)
//                 const SliverFillRemaining(
//                   hasScrollBody: false,
//                   child: Center(
//                     child: Padding(
//                       padding: EdgeInsets.all(16),
//                       child: Text(
//                         "No item found",
//                         style: TextStyle(
//                           color: Colors.red,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ),
//                   ),
//                 )
//               else
//                 SliverPadding(
//                   padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
//                   sliver: SliverList(
//                     delegate: SliverChildBuilderDelegate(
//                           (BuildContext context, int index) {
//                         return _buildJobOrderTile(
//                           context,
//                           _filteredList[index],
//                         );
//                       },
//                       childCount: _filteredList.length,
//                     ),
//                   ),
//                 ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }






import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/app_data/models/company_model.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

import '../opm_c_42_screen/opm_c_42_screen.dart';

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

  /// API te subline name na, selected subline er SLNO pathate hobe.
  String get slnoText => slno?.toString() ?? "";

  /// Dropdown-er internal/controller value hisebe SLNO rakha hocche.
  String get value => slnoText;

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

    loggedUser =
        context.read<LoggedUserInfoCubit>().state.userInfoModel;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      // Company login user model theke na, CompanySelectScreen-e
      // select kore local database-e save kora CompanyModel theke load hobe.
      await _loadSelectedCompany();

      if (!mounted) return;
      await _getFirmPlanOrderData();

      if (!mounted) return;
      await _getShiftList();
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

  Future<void> _loadSelectedCompany() async {
    try {
      final CompanyModel? selectedCompany =
      await getIt<LocalDataRepository>().getCompany();

      final String companyName =
      (selectedCompany?.comName ?? '').trim();

      if (!mounted) return;

      setState(() {
        _companyText = companyName;
        _isPranCompanyValue = _resolveIsPranCompany();

        if (!_isPranCompanyValue) {
          _sublineController.clear();
          _selectedSubline = null;
          _sublineList = [];
          _sublineErrorMessage = null;
          _isSublineLoading = false;
        }
      });

      debugPrint(
        '++++++++ SELECTED COMPANY FROM LOCAL: $_companyText ++++++++',
      );
      debugPrint(
        '++++++++ IS PRAN COMPANY: $_isPranCompanyValue ++++++++',
      );
    } catch (e, stackTrace) {
      debugPrint('Selected company load error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _companyText = '';
        _isPranCompanyValue = false;
        _sublineController.clear();
        _selectedSubline = null;
        _sublineList = [];
        _sublineErrorMessage = null;
        _isSublineLoading = false;
      });
    }
  }

  bool _resolveIsPranCompany() {
    final String company = _companyText
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[_\-]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ');

    debugPrint('++++++++ COMPANY TEXT: $_companyText ++++++++');
    debugPrint('++++++++ NORMALIZED COMPANY: $company ++++++++');

    // PRAN age check korte hobe, jate "PRAN-RFL" type name-o
    // PRAN flow hisebe detect hoy.
    if (company.contains('pran')) {
      return true;
    }

    if (company.contains('rfl')) {
      return false;
    }

    return false;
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

      // IMPORTANT: Page load-er shomoy kono Job Order auto-select hobe na.
      // User dropdown theke select korar por-e selected card/form show hobe.
      setState(() {
        _joList = firmPlanOrderResponse.joList;
        _selectedJoItem = null;
        _recipeList = [];
        _recipeErrorMessage = null;
        _recipeSuccessMessage = null;
        _fpoCreateSuccessMessage = null;
        _fpoCreateErrorMessage = null;

        // Job Order select na howa porjonto subline-o unselected/empty thakbe.
        _sublineList = [];
        _selectedSubline = null;
        _sublineErrorMessage = null;
        _isSublineLoading = false;
        _sublineController.clear();
      });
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

      // An empty subline list is valid because this field is optional.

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

    // IMPORTANT:
    // API te p_subline er moddhe subline name na,
    // selected subline er SLNO pathate hobe.
    final String sublineSlno = isPranCompany
        ? (_selectedSubline?.slnoText ?? _sublineController.text).trim()
        : "";

    // Subline is optional. When nothing is selected, continue without it.

    final Map<String, dynamic> queryParams = {
      'p_hr': hr,
      'P_ITEM_CODE': selectedItem.itemCode,
      'P_ORG_CODE': selectedItem.orgCode,
      'p_shift': shift,
    };

    // Only send a valid SLNO for PRAN; otherwise omit p_subline.
    if (isPranCompany && sublineSlno.isNotEmpty) {
      queryParams['p_subline'] = sublineSlno;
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

  String _readValueFromApiMessage(String message, String key) {
    final RegExp regExp = RegExp(
      '${RegExp.escape(key)}\\s*:\\s*([^,\\n]+)',
      caseSensitive: false,
    );

    final RegExpMatch? match = regExp.firstMatch(message);

    if (match == null) return "";

    final String value = (match.group(1) ?? "").trim();

    if (value.isEmpty || value.toLowerCase() == "null") {
      return "";
    }

    return value;
  }

  String _buildFpoSuccessMessageForUi({
    required String apiMessage,
    required bool isPranCompany,
    required String orgCode,
    required String productNo,
    required String recipeVersion,
    required String pranJobNo,
  }) {
    final String safeMessage = apiMessage.trim().isNotEmpty
        ? apiMessage.trim()
        : "Firm Plan created successfully.";

    if (!isPranCompany) {
      return safeMessage;
    }

    final String batchNo = _readValueFromApiMessage(safeMessage, "Batch No");
    final String org = _readValueFromApiMessage(safeMessage, "Org");
    final String product = _readValueFromApiMessage(safeMessage, "Product");
    final String version = _readValueFromApiMessage(safeMessage, "Version");
    final String apiSublineNo = _readValueFromApiMessage(safeMessage, "Subline");
    final String apiJobNo = _readValueFromApiMessage(safeMessage, "Job Order No");

    final List<String> lines = [
      "Firm Plan created successfully.",
    ];

    if (batchNo.isNotEmpty) {
      lines.add("Firm Plan No: $batchNo");
    }

    final String displayOrg = org.isNotEmpty ? org : orgCode;
    if (displayOrg.trim().isNotEmpty) {
      lines.add("Org: $displayOrg");
    }

    final String displayProduct = product.isNotEmpty ? product : productNo;
    if (displayProduct.trim().isNotEmpty) {
      lines.add("Product: $displayProduct");
    }

    final String displayVersion = version.isNotEmpty ? version : recipeVersion;
    if (displayVersion.trim().isNotEmpty) {
      lines.add("Version: $displayVersion");
    }

    // PRAN-er khetre API message-er "Subline" value-i user-er Job No hisebe show korte hobe.
    // Example: Subline: 10106260332, Job Order No: 320 => UI te Job No: 10106260332
    final String displayJobNo = apiSublineNo.trim().isNotEmpty
        ? apiSublineNo.trim()
        : (pranJobNo.trim().isNotEmpty ? pranJobNo.trim() : apiJobNo);

    if (displayJobNo.trim().isNotEmpty) {
      lines.add("Job No: $displayJobNo");
    }

    return lines.join("\n");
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

    // Subline is optional. Ignore a literal "null" returned by the API.
    final String recipeSublineSlno = _cleanApiMessage(recipe.pSubline);
    final String subline = recipeSublineSlno.isNotEmpty
        ? recipeSublineSlno
        : (_selectedSubline?.slnoText ?? _sublineController.text).trim();

    if (shift.isEmpty) {
      _showSnackBar("Shift not found.");
      return;
    }

    if (hr.isEmpty) {
      _showSnackBar("HR not found.");
      return;
    }

    final bool isPranCompany = _isPranCompany;

    // No subline selection is allowed while creating the FPO.

    // API te subline-er SLNO pathano hoy, but UI te actual subline number Job No hisebe show korte hobe.
    // Example: selected subline = 10106260332, SLNO = 320.
    final String pranJobDisplayNo = isPranCompany
        ? ((_selectedSubline?.displayName ?? '').trim().isNotEmpty
        ? _selectedSubline!.displayName.trim()
        : (recipeSublineSlno.isNotEmpty ? recipeSublineSlno : subline))
        : "";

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
      subline: isPranCompany && subline.isNotEmpty ? subline : "null",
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
        'p_attribute21': isPranCompany && subline.isNotEmpty ? subline : 'null',
        'TYPE': 'FPO',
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

      final String apiSuccessMessage =
      message.isNotEmpty ? message : "Firm Plan created successfully.";

      final String successMessage = _buildFpoSuccessMessageForUi(
        apiMessage: apiSuccessMessage,
        isPranCompany: isPranCompany,
        orgCode: recipe.organizationCode,
        productNo: recipe.itemCode,
        recipeVersion: recipe.recipeVersion,
        pranJobNo: pranJobDisplayNo,
      );

      if (!mounted) return;

      setState(() {
        _fpoCreateSuccessMessage = successMessage;
      });

      _showSnackBar("Firm plan created successfully.");

      await _showFpoResponseDialog(
        title: "FPO Created",
        message: successMessage,
        isSuccess: true,
      );

      // Only after a successful FPO creation AND after user presses OK,
      // open the Convert FPO to Batch (OPM-C-42) screen.
      if (!mounted) return;
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => OpmC42Screen(fromName: widget.fromName),
        ),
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
                // Confirm dialog-e always selected Job Order-er JO No show korte hobe.
                // PRAN-er subline/SLNO ekhane show kora jabe na, karon user dropdown theke JO select kore.
                _infoRow("JO No", jobOrderNo),
                _infoRow("Org Code", orgCode),
                _infoRow("Product No", productNo),
                _infoRow("Recipe Version", recipeVersion),
                if (recipeDescription.trim().isNotEmpty)
                  _infoRow("Recipe Description", recipeDescription),
                // if (recipeValidityRuleId.trim().isNotEmpty)
                //   _infoRow("Validity Rule ID", recipeValidityRuleId),
                _infoRow("Quantity", "$batchSize $batchUom"),
                if (!_isPranCompany) ...[
                  _infoRow("Shift", shift),
                  _infoRow("HR", hr),
                ],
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
          content: SingleChildScrollView(
            child: Text(
              message,
              style: TextStyle(
                fontWeight: isSuccess ? FontWeight.w600 : FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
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

  Widget _selectedJobOrderCard() {
    final FirmPlanOrderItem? item = _selectedJoItem;

    if (item == null) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: Colors.green.shade200,
        ),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    "Selected Job Order Item",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),
            _selectedJobOrderInfoRow(
              "JO No",
              item.jobOrderNo,
            ),
            _selectedJobOrderInfoRow(
              "Organization",
              item.orgCode,
            ),
            _selectedJobOrderInfoRow(
              "Item Code",
              item.itemCode,
            ),
            _selectedJobOrderInfoRow(
              "Item Name",
              item.itemName,
            ),
            _selectedJobOrderInfoRow(
              "Quantity",
              [
                item.orderQtyText.trim(),
                item.itemUom.trim(),
              ].where((value) => value.isNotEmpty).join(" "),
              showBottomPadding: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _selectedJobOrderInfoRow(
      String title,
      String value, {
        bool showBottomPadding = true,
      }) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: showBottomPadding ? 7 : 0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              "$title:",
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.blueGrey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.trim().isEmpty ? "-" : value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
        ],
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
                  mainAxisSize: MainAxisSize.min,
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
          key: ValueKey<String>('subline-${currentValue?.slnoText ?? "none"}'),
          value: currentValue,
          isExpanded: true,
          menuMaxHeight: 320,
          decoration: _inputDecoration(
            label: "Subline (Optional)",
            hintText: _isSublineLoading
                ? "Loading subline..."
                : _sublineList.isEmpty
                ? "No subline available (optional)"
                : "Select Subline (optional)",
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
                : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_selectedSubline != null)
                  IconButton(
                    tooltip: "Clear Subline",
                    onPressed: () {
                      setState(() {
                        _selectedSubline = null;
                        _sublineController.clear();
                        _recipeList = [];
                        _recipeErrorMessage = null;
                        _recipeSuccessMessage = null;
                        _fpoCreateSuccessMessage = null;
                        _fpoCreateErrorMessage = null;
                      });
                    },
                    icon: const Icon(Icons.clear),
                  ),
                IconButton(
                  tooltip: "Reload Subline",
                  onPressed: () => _getSublineList(),
                  icon: const Icon(Icons.refresh),
                ),
              ],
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
              // Controller-e selected subline er SLNO store hobe.
              _sublineController.text = value?.slnoText ?? "";

              _recipeList = [];
              _recipeErrorMessage = null;
              _recipeSuccessMessage = null;
              _fpoCreateSuccessMessage = null;
              _fpoCreateErrorMessage = null;
            });
          },
          validator: (SublineItem? value) {
            // Selecting no subline is valid; a selected item still needs an SLNO.
            if (value != null && value.slnoText.trim().isEmpty) {
              return "Selected subline has no valid SLNO";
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
                  child: _shiftDropdownField(),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 1,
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
                label: Text(_isRecipeLoading ? "Loading..." : "Load"),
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
                            // if (recipe.recipeValidityRuleId.trim().isNotEmpty)
                            //   _infoRow(
                            //     "Validity Rule ID",
                            //     recipe.recipeValidityRuleId,
                            //   ),
                            _infoRow("Primary UOM", recipe.primaryUomCode),
                            _infoRow("Item Code", recipe.itemCode),
                            if (!_isPranCompany) ...[
                              _infoRow("Shift", recipe.pShift),
                              _infoRow("HR", recipe.pHr),
                            ],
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
      appBar: CommonAppBar(appBartitle: 'opm40'+widget.fromName),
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
                if (_selectedJoItem != null) ...[
                  const SizedBox(height: 10),
                  _selectedJobOrderCard(),
                ],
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

  Widget _buildJobOrderTile(
      BuildContext context,
      FirmPlanOrderItem item,
      ) {
    final bool isSelected = widget.selectedJoItem == item;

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
          color: isSelected ? Colors.green.shade50 : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? Colors.green : Colors.grey.shade300,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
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
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "Item Code: ${item.itemCode}",
                    style: const TextStyle(fontSize: 12),
                  ),
                  if (item.itemName.trim().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      "Item Name: ${item.itemName}",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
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
  }

  @override
  Widget build(BuildContext context) {
    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        builder: (
            BuildContext context,
            ScrollController scrollController,
            ) {
          return CustomScrollView(
            controller: scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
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
                    ],
                  ),
                ),
              ),
              if (_filteredList.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        "No item found",
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (BuildContext context, int index) {
                        return _buildJobOrderTile(
                          context,
                          _filteredList[index],
                        );
                      },
                      childCount: _filteredList.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

