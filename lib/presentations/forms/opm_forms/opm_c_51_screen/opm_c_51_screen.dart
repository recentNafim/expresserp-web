//
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
//
// import 'package:pran_rfl_erp/app_data/models/company_model.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
// import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
// import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
// import 'package:pran_rfl_erp/config/app_config.dart';
// import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
//
// // Navigate to batch ingredient/product changes after FPO creation.
// import '../opm_c_36_screen/opm_c_36_screen.dart';
//
// import 'models/recipe_item.dart';
// import 'models/shift_item.dart';
//
// class _OpmC51Item {
//   const _OpmC51Item({
//     required this.itemCode,
//     required this.itemName,
//     this.inventoryItemId,
//     this.uom,
//   });
//
//   final String itemCode;
//   final String itemName;
//   final int? inventoryItemId;
//   final String? uom;
//
//   String get displayText => itemName.isEmpty
//       ? itemCode
//       : '$itemCode — $itemName${uom?.isNotEmpty == true ? ' ($uom)' : ''}';
//
//   factory _OpmC51Item.fromJson(Map<dynamic, dynamic> json) {
//     final values = <String, dynamic>{};
//     json.forEach((key, value) => values[key.toString().toLowerCase()] = value);
//
//     String read(List<String> keys) {
//       for (final key in keys) {
//         final value = values[key.toLowerCase()];
//         if (value != null && value.toString().trim().isNotEmpty &&
//             value.toString().toLowerCase() != 'null') {
//           return value.toString().trim();
//         }
//       }
//       return '';
//     }
//
//     return _OpmC51Item(
//       itemCode: read(const ['item_code', 'itemcode', 'code']),
//       itemName: read(const ['item_name', 'itemname', 'description']),
//       inventoryItemId: int.tryParse(
//         read(const ['inventory_item_id', 'inventoryitemid', 'item_id']),
//       ),
//       uom: read(const ['uom', 'primary_uom_code', 'unit_of_measure']),
//     );
//   }
// }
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
// class OpmC51Screen extends StatelessWidget {
//   const OpmC51Screen({
//     super.key,
//     required this.fromName,
//   });
//
//   static const String routeName = "OPM-C-51-SCREEN";
//   static const String routePath = "/OPM-C-51-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(
//           create: (context) => VariableStateHandlerCubit<UserOrg>(),
//         ),
//       ],
//       child: _OpmC51Body(fromName: fromName),
//     );
//   }
// }
//
// class _OpmC51Body extends StatefulWidget {
//   const _OpmC51Body({
//     required this.fromName,
//   });
//
//   final String fromName;
//
//   @override
//   State<_OpmC51Body> createState() => _OpmC51BodyState();
// }
//
// class _OpmC51BodyState extends State<_OpmC51Body> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   final TextEditingController _quantityController = TextEditingController();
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
//   bool _isRecipeLoading = false;
//   bool _isItemLoading = false;
//   String? _itemErrorMessage;
//   List<_OpmC51Item> _itemList = [];
//   _OpmC51Item? _selectedItem;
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
//   String? _recipeErrorMessage;
//   String? _recipeSuccessMessage;
//
//   String? _fpoCreateSuccessMessage;
//   String? _fpoCreateErrorMessage;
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
//       await _getShiftList();
//     });
//   }
//
//   @override
//   void dispose() {
//     _quantityController.dispose();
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
//   Future<void> _loadItemsForOrganization(int organizationId) async {
//     if (organizationId <= 0) {
//       setState(() {
//         _itemList = [];
//         _selectedItem = null;
//         _itemErrorMessage = 'Invalid organization ID.';
//       });
//       return;
//     }
//
//     setState(() {
//       _isItemLoading = true;
//       _itemErrorMessage = null;
//       _itemList = [];
//       _selectedItem = null;
//     });
//
//     try {
//       final Uri uri = _u(
//         '/ords/rpro/invtran/orgwise_item',
//         query: {'orgId': organizationId},
//       );
//       final http.Response response =
//       await http.get(uri).timeout(const Duration(seconds: 30));
//
//       if (response.statusCode < 200 || response.statusCode >= 300) {
//         throw Exception('Item API failed (${response.statusCode}).');
//       }
//
//       final dynamic decoded = jsonDecode(response.body);
//       dynamic rawItems = decoded;
//       if (decoded is Map) {
//         for (final entry in decoded.entries) {
//           final String key = entry.key.toString().toLowerCase();
//           if (const [
//             'itemstock',
//             'item_stock',
//             'items',
//             'item_list',
//             'orgwise_item',
//           ].contains(key) && entry.value is List) {
//             rawItems = entry.value;
//             break;
//           }
//         }
//       }
//
//       if (rawItems is! List) {
//         throw Exception('Item list was not found in the API response.');
//       }
//
//       final List<_OpmC51Item> items = rawItems
//           .whereType<Map>()
//           .map(_OpmC51Item.fromJson)
//           .where((item) => item.itemCode.isNotEmpty)
//           .toList();
//
//       if (!mounted) return;
//       setState(() {
//         _itemList = items;
//         if (items.isEmpty) {
//           _itemErrorMessage = 'No items found for this organization.';
//         }
//       });
//     } catch (e) {
//       if (!mounted) return;
//       setState(() {
//         _itemErrorMessage = e.toString().replaceFirst('Exception: ', '');
//       });
//     } finally {
//       if (mounted) setState(() => _isItemLoading = false);
//     }
//   }
//
//   Future<void> _onOrganizationChanged(UserOrg? value) async {
//     if (value == null) return;
//
//     context
//         .read<VariableStateHandlerCubit<UserOrg>>()
//         .update(value);
//
//     await _loadItemsForOrganization(value.organizationId ?? 0);
//
//     if (mounted) {
//       setState(() {
//         _recipeList = [];
//         _recipeErrorMessage = null;
//         _recipeSuccessMessage = null;
//         _fpoCreateSuccessMessage = null;
//         _fpoCreateErrorMessage = null;
//
//         _sublineList = [];
//         _selectedSubline = null;
//         _sublineErrorMessage = null;
//         _sublineController.clear();
//       });
//     }
//
//     if (_isPranCompany) {
//       await _getSublineList(
//         organizationCode: value.organizationCode?.toString() ?? '',
//       );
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
//     final UserOrg? selectedOrganization =
//         context.read<VariableStateHandlerCubit<UserOrg>>().state;
//
//     final String selectedOrganizationCode =
//     (organizationCode ??
//         selectedOrganization?.organizationCode?.toString() ??
//         '')
//         .trim()
//         .toUpperCase();
//
//     if (selectedOrganizationCode.isEmpty) {
//       if (!mounted) return;
//
//       setState(() {
//         _isSublineLoading = false;
//         _sublineList = [];
//         _selectedSubline = null;
//         _sublineErrorMessage =
//         "Please select organization first to load subline.";
//         _sublineController.clear();
//       });
//
//       _showSnackBar("Please select organization first to load subline.");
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
//     if (!_formKey.currentState!.validate()) {
//       return;
//     }
//
//     final UserOrg? selectedOrganization =
//         context.read<VariableStateHandlerCubit<UserOrg>>().state;
//
//     final _OpmC51Item? selectedItem = _selectedItem;
//
//     if (selectedOrganization == null) {
//       _showSnackBar('Please select Organization.');
//       return;
//     }
//
//     if (selectedItem == null) {
//       _showSnackBar('Please select Item.');
//       return;
//     }
//
//     final String orgCode =
//     (selectedOrganization.organizationCode ?? '')
//         .toString()
//         .trim()
//         .toUpperCase();
//     final String itemCode =
//     selectedItem.itemCode.trim();
//
//     if (orgCode.isEmpty) {
//       _showSnackBar('Organization Code not found.');
//       return;
//     }
//
//     if (itemCode.isEmpty) {
//       _showSnackBar('Item Code not found.');
//       return;
//     }
//
//     final String shift =
//     (_selectedShift?.categoryName ?? _shiftController.text).trim();
//     final String hr = _hrController.text.trim();
//
//     final bool isPranCompany = _isPranCompany;
//
//     // Subline is optional. Send its SLNO only when the user selects one.
//     final String sublineSlno = isPranCompany
//         ? (_selectedSubline?.slnoText ?? '').trim()
//         : '';
//
//     final Map<String, dynamic> queryParams = {
//       'p_hr': hr,
//       'P_ITEM_CODE': itemCode,
//       'P_ORG_CODE': orgCode,
//       'p_shift': shift,
//     };
//
//     if (isPranCompany && sublineSlno.isNotEmpty) {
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
//   String _readManualBatchSize() {
//     return _cleanQtyText(_quantityController.text);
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
//         : "Batch created successfully.";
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
//       "Batch created successfully.",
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
//   /// Read the *created* batch number from FPOcreate response.
//   /// Never fall back to an arbitrary recipe number or organization code.
//   String _createdBatchNoFromResponse(Map<String, dynamic> data) {
//     const keys = <String>[
//       'batch_no', 'BATCH_NO', 'batchNo', 'batch_number',
//       'BATCH_NUMBER', 'batchNumber',
//     ];
//
//     String fromMap(Map<dynamic, dynamic> source) {
//       for (final key in keys) {
//         final value = source[key];
//         if (value != null && value is! Map && value is! List) {
//           final batch = _cleanApiMessage(value);
//           if (batch.isNotEmpty) return batch;
//         }
//       }
//       return '';
//     }
//
//     String batchNo = fromMap(data);
//     if (batchNo.isNotEmpty) return batchNo;
//
//     for (final key in const ['data', 'result', 'batch', 'details']) {
//       final nested = data[key];
//       if (nested is Map) {
//         batchNo = fromMap(nested);
//         if (batchNo.isNotEmpty) return batchNo;
//       }
//     }
//
//     // Some backends include the batch number only in the message.
//     final message = [
//       data['message'], data['success_message'], data['MESSAGE'],
//     ].map(_cleanApiMessage).where((s) => s.isNotEmpty).join(' ');
//
//     final match = RegExp(
//       r'\bBatch\s*(?:No\.?|Number|#)\s*[:=]\s*([A-Za-z0-9][A-Za-z0-9._/-]*)',
//       caseSensitive: false,
//     ).firstMatch(message);
//     return match?.group(1)?.trim() ?? '';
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
//     final String batchSize = _readManualBatchSize();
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
//     // Optional subline: pass the selected SLNO, otherwise pass "null".
//     // Do not use a server-populated recipe.pSubline as an implicit selection.
//     final String subline = _isPranCompany
//         ? (_selectedSubline?.slnoText ?? '').trim()
//         : '';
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
//     // API te subline-er SLNO pathano hoy, but UI te actual subline number Job No hisebe show korte hobe.
//     // Example: selected subline = 10106260332, SLNO = 320.
//     final String pranJobDisplayNo = isPranCompany && subline.isNotEmpty
//         ? (_selectedSubline?.displayName ?? '').trim()
//         : '';
//
//     if (!mounted) return;
//
//     _isFpoConfirmDialogOpen = true;
//
//     final bool isConfirmed = await _showFpoCreateConfirmDialog(
//       orgCode: recipe.organizationCode,
//       productNo: recipe.itemCode,
//       recipeVersion: recipe.recipeVersion,
//       recipeDescription: recipe.recipeDescription,
//       recipeValidityRuleId: recipe.recipeValidityRuleId,
//       batchSize: batchSize,
//       batchUom: recipe.primaryUomCode,
//       shift: shift,
//       hr: hr,
//       subline: isPranCompany && subline.isNotEmpty ? subline : "null",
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
//     // Navigate only when the FPO was created and the user closed
//     // the success dialog. Keep navigation outside the API try/catch
//     // so a navigation error is never misreported as an FPO failure.
//     bool shouldOpenOpmC36 = false;
//     String createdBatchNo = '';
//     String createdOrgCode = recipe.organizationCode.trim();
//     int? createdOrganizationId;
//
//     try {
//       final Map<String, dynamic> fpoQueryParams = {
//         'p_user_name': user.userId.toString(),
//         'p_org_code': recipe.organizationCode,
//         'p_batch_size': batchSize,
//         'p_batch_size_uom': recipe.primaryUomCode,
//         'p_product_no': recipe.itemCode,
//         'p_recipe_version': recipe.recipeVersion,
//         'p_attribute10': shift,
//         'p_attribute11': hr,
//         'p_attribute21': isPranCompany && subline.isNotEmpty ? subline : 'null',
//         'TYPE': 'GENERAL',
//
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
//               : "Batch create failed.",
//         );
//       }
//
//       final String apiSuccessMessage =
//       message.isNotEmpty ? message : "Batch created successfully.";
//
//       // Only capture identifiers after the API confirms success.
//       createdBatchNo = _createdBatchNoFromResponse(decoded);
//       final selectedOrg =
//           context.read<VariableStateHandlerCubit<UserOrg>>().state;
//       createdOrganizationId = selectedOrg?.organizationId;
//       if (createdOrgCode.isEmpty) {
//         createdOrgCode =
//             (selectedOrg?.organizationCode ?? '').toString().trim();
//       }
//       debugPrint('Batch created -> org: $createdOrgCode '
//           '($createdOrganizationId), batch: $createdBatchNo');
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
//       _showSnackBar("Batch created successfully.");
//
//       await _showFpoResponseDialog(
//         title: "Batch Created",
//         message: successMessage,
//         isSuccess: true,
//       );
//
//       shouldOpenOpmC36 = true;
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
//         title: "Batch Create Failed",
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
//
//     if (shouldOpenOpmC36 && mounted) {
//       Navigator.of(context).pushReplacement(
//         MaterialPageRoute<void>(
//           builder: (_) => OpmC36Screen(
//             fromName: "Batch Ingredients Change",
//             initialOrganizationId: createdOrganizationId,
//             initialOrganizationCode: createdOrgCode,
//             initialBatchNo:
//             createdBatchNo.isEmpty ? null : createdBatchNo,
//           ),
//         ),
//       );
//     }
//   }
//
//   Future<bool> _showFpoCreateConfirmDialog({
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
//           title: const Text("Confirm Batch Create"),
//           content: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 _infoRow("Org Code", orgCode),
//                 _infoRow("Product No", productNo),
//                 _infoRow("Recipe Version", recipeVersion),
//                 if (recipeDescription.trim().isNotEmpty)
//                   _infoRow("Recipe Description", recipeDescription),
//                 if (recipeValidityRuleId.trim().isNotEmpty)
//                   _infoRow("Validity Rule ID", recipeValidityRuleId),
//                 _infoRow("Batch Size", "$batchSize $batchUom"),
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
//   // Clearing subline must also invalidate recipes generated with the old value.
//   void _clearSelectedSubline() {
//     if (!mounted || _selectedSubline == null) return;
//
//     setState(() {
//       _selectedSubline = null;
//       _sublineController.clear();
//       _recipeList = [];
//       _recipeErrorMessage = null;
//       _recipeSuccessMessage = null;
//       _fpoCreateSuccessMessage = null;
//       _fpoCreateErrorMessage = null;
//     });
//   }
//
//   void _clearDependentResults({bool clearSubline = false}) {
//     setState(() {
//       _recipeList = [];
//       _recipeErrorMessage = null;
//       _recipeSuccessMessage = null;
//       _fpoCreateSuccessMessage = null;
//       _fpoCreateErrorMessage = null;
//
//       if (clearSubline) {
//         _sublineList = [];
//         _selectedSubline = null;
//         _sublineErrorMessage = null;
//         _sublineController.clear();
//       }
//     });
//   }
//
//   Widget _manualProductionFields() {
//     final UserOrg? selectedOrganization =
//         context.watch<VariableStateHandlerCubit<UserOrg>>().state;
//
//     return Card(
//       elevation: 2,
//       margin: EdgeInsets.zero,
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               "Production Information",
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const SizedBox(height: 4),
//             const Text(
//               "Select organization and item, then enter batch quantity.",
//               style: TextStyle(
//                 fontSize: 12,
//                 color: Colors.blueGrey,
//               ),
//             ),
//             const SizedBox(height: 14),
//
//             BlocBuilder<UserOrgBloc, UserOrgState>(
//               builder: (context, state) {
//                 return CustomDropdownSearch<UserOrg>(
//                   hintText: "Select Org",
//                   enabled: state is UserOrgSuccess
//                       ? state.userOrg.isNotEmpty
//                       : false,
//                   items: state is UserOrgSuccess
//                       ? state.userOrg
//                       : [],
//                   onChanged: (value) async {
//                     if (value == null) return;
//                     await _onOrganizationChanged(value);
//                   },
//                   validator: (value) {
//                     if (value == null) {
//                       return "Please Select Organization";
//                     }
//                     return null;
//                   },
//                 );
//               },
//             ),
//
//             const SizedBox(height: 10),
//
//             FormField<_OpmC51Item>(
//               initialValue: _selectedItem,
//               validator: (_) => _selectedItem == null ? "Please Select Item" : null,
//               builder: (field) {
//                 return InkWell(
//                   onTap: _isItemLoading || _itemList.isEmpty
//                       ? null
//                       : () async {
//                     String searchQuery = '';
//                     final picked = await showDialog<_OpmC51Item>(
//                       context: context,
//                       builder: (dialogContext) => StatefulBuilder(
//                         builder: (dialogContext, setDialogState) {
//                           final query = searchQuery.trim().toLowerCase();
//                           final filtered = _itemList.where((item) =>
//                               item.displayText.toLowerCase().contains(query)).toList();
//                           final double dialogHeight =
//                           (MediaQuery.of(dialogContext).size.height * 0.4)
//                               .clamp(220.0, 340.0)
//                               .toDouble();
//                           return AlertDialog(
//                             title: const Text('Select Item'),
//                             content: SizedBox(
//                               width: double.maxFinite,
//                               height: dialogHeight,
//                               child: Column(
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: [
//                                   TextField(
//                                     decoration: const InputDecoration(
//                                       hintText: 'Search item code or name',
//                                       prefixIcon: Icon(Icons.search),
//                                       border: OutlineInputBorder(),
//                                     ),
//                                     onChanged: (value) => setDialogState(
//                                           () => searchQuery = value,
//                                     ),
//                                   ),
//                                   const SizedBox(height: 8),
//                                   Expanded(
//                                     child: filtered.isEmpty
//                                         ? const Center(child: Text('No matching items'))
//                                         : ListView.builder(
//                                       itemCount: filtered.length,
//                                       itemBuilder: (_, index) {
//                                         final item = filtered[index];
//                                         return ListTile(
//                                           title: Text(item.itemCode),
//                                           subtitle: Text(item.itemName),
//                                           trailing: item.uom?.isNotEmpty == true
//                                               ? Text(item.uom!)
//                                               : null,
//                                           onTap: () => Navigator.pop(dialogContext, item),
//                                         );
//                                       },
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                     );
//                     if (picked == null || !mounted) return;
//                     setState(() {
//                       _selectedItem = picked;
//                       _recipeList = [];
//                       _recipeErrorMessage = null;
//                       _recipeSuccessMessage = null;
//                       _fpoCreateSuccessMessage = null;
//                       _fpoCreateErrorMessage = null;
//                     });
//                     field.didChange(picked);
//                   },
//                   child: InputDecorator(
//                     decoration: _inputDecoration(label: 'Select Item').copyWith(
//                       errorText: field.errorText ?? (_isItemLoading ? null : _itemErrorMessage),
//                       suffixIcon: _isItemLoading
//                           ? const Padding(
//                         padding: EdgeInsets.all(12),
//                         child: SizedBox(
//                           width: 18, height: 18,
//                           child: CircularProgressIndicator(strokeWidth: 2),
//                         ),
//                       )
//                           : const Icon(Icons.arrow_drop_down),
//                     ),
//                     child: Text(
//                       _selectedItem?.displayText ??
//                           (_isItemLoading ? 'Loading items...' : 'Select Item'),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: TextStyle(
//                         color: _selectedItem == null ? Colors.grey.shade700 : null,
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//
//             const SizedBox(height: 12),
//
//             TextFormField(
//               controller: _quantityController,
//               keyboardType: const TextInputType.numberWithOptions(decimal: true),
//               textInputAction: TextInputAction.next,
//               decoration: _inputDecoration(
//                 label: "Quantity / Batch Size",
//                 hintText: "Enter Quantity",
//               ),
//               onChanged: (_) => _clearDependentResults(),
//               validator: (value) {
//                 final String qty = _cleanQtyText(value ?? "");
//                 if (qty.isEmpty) {
//                   return "Please enter valid Quantity";
//                 }
//
//                 final double? parsed = double.tryParse(qty);
//                 if (parsed == null || parsed <= 0) {
//                   return "Quantity must be greater than 0";
//                 }
//                 return null;
//               },
//             ),
//
//             if (_isPranCompany && selectedOrganization != null) ...[
//               const SizedBox(height: 8),
//               Align(
//                 alignment: Alignment.centerRight,
//                 child: TextButton.icon(
//                   onPressed: _isSublineLoading
//                       ? null
//                       : () => _getSublineList(
//                     organizationCode:
//                     selectedOrganization.organizationCode
//                         ?.toString() ??
//                         '',
//                   ),
//                   icon: _isSublineLoading
//                       ? const SizedBox(
//                     height: 16,
//                     width: 16,
//                     child: CircularProgressIndicator(strokeWidth: 2),
//                   )
//                       : const Icon(Icons.refresh),
//                   label: const Text("Reload Subline"),
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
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
//           // Reset FormField state when selection is cleared programmatically.
//           key: ValueKey<String>(_selectedSubline?.slnoText ?? 'no-subline'),
//           value: currentValue,
//           isExpanded: true,
//           menuMaxHeight: 320,
//           decoration: _inputDecoration(
//             label: "Subline (Optional)",
//             hintText: _isSublineLoading
//                 ? "Loading subline..."
//                 : _sublineList.isEmpty
//                 ? "No subline available (optional)"
//                 : "Select Subline (optional)",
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
//                 : Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 if (_selectedSubline != null)
//                   IconButton(
//                     tooltip: "Clear Subline",
//                     onPressed: _clearSelectedSubline,
//                     icon: const Icon(Icons.clear),
//                   ),
//                 IconButton(
//                   tooltip: "Reload Subline",
//                   onPressed: () => _getSublineList(),
//                   icon: const Icon(Icons.refresh),
//                 ),
//               ],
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
//           // No required-field validation: leaving Subline empty is valid.
//           validator: (_) => null,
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
//   Widget _recipeInputDetails() {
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
//             // if (_isPranCompany) ...[
//             //   const SizedBox(height: 12),
//             //   _sublineDropdownField(),
//             // ],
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
//                     "Tap any recipe item to create Batch",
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
//                             if (recipe.recipeValidityRuleId.trim().isNotEmpty)
//                               _infoRow(
//                                 "Validity Rule ID",
//                                 recipe.recipeValidityRuleId,
//                               ),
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
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       appBar: CommonAppBar(appBartitle: 'opm51'+widget.fromName),
//       body: SafeArea(
//         child: Form(
//           key: _formKey,
//           child: ListView(
//             padding: const EdgeInsets.all(16),
//             children: [
//               const SizedBox(height: 12),
//               _manualProductionFields(),
//               const SizedBox(height: 16),
//               _recipeInputDetails(),
//               _recipeResultWidget(),
//             ],
//           ),
//         ),
//       ),
//       bottomNavigationBar: const UserDetailsWidget(),
//     );
//   }
// }
//


import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/app_data/models/company_model.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';

// Navigate to batch ingredient/product changes after FPO creation.
import '../opm_c_36_screen/opm_c_36_screen.dart';

import 'models/recipe_item.dart';
import 'models/shift_item.dart';

class _OpmC51Item {
  const _OpmC51Item({
    required this.itemCode,
    required this.itemName,
    this.inventoryItemId,
    this.uom,
  });

  final String itemCode;
  final String itemName;
  final int? inventoryItemId;
  final String? uom;

  String get displayText => itemName.isEmpty
      ? itemCode
      : '$itemCode — $itemName${uom?.isNotEmpty == true ? ' ($uom)' : ''}';

  factory _OpmC51Item.fromJson(Map<dynamic, dynamic> json) {
    final values = <String, dynamic>{};
    json.forEach((key, value) => values[key.toString().toLowerCase()] = value);

    String read(List<String> keys) {
      for (final key in keys) {
        final value = values[key.toLowerCase()];
        if (value != null && value.toString().trim().isNotEmpty &&
            value.toString().toLowerCase() != 'null') {
          return value.toString().trim();
        }
      }
      return '';
    }

    return _OpmC51Item(
      itemCode: read(const ['item_code', 'itemcode', 'code']),
      itemName: read(const ['item_name', 'itemname', 'description']),
      inventoryItemId: int.tryParse(
        read(const ['inventory_item_id', 'inventoryitemid', 'item_id']),
      ),
      uom: read(const ['uom', 'primary_uom_code', 'unit_of_measure']),
    );
  }
}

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

class OpmC51Screen extends StatelessWidget {
  const OpmC51Screen({
    super.key,
    required this.fromName,
  });

  static const String routeName = "OPM-C-51-SCREEN";
  static const String routePath = "/OPM-C-51-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => VariableStateHandlerCubit<UserOrg>(),
        ),
      ],
      child: _OpmC51Body(fromName: fromName),
    );
  }
}

class _OpmC51Body extends StatefulWidget {
  const _OpmC51Body({
    required this.fromName,
  });

  final String fromName;

  @override
  State<_OpmC51Body> createState() => _OpmC51BodyState();
}

class _OpmC51BodyState extends State<_OpmC51Body> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _quantityController = TextEditingController();

  final TextEditingController _shiftController = TextEditingController();
  final TextEditingController _hrController = TextEditingController();
  final TextEditingController _sublineController = TextEditingController();

  UserInfoModel? loggedUser;

  late final AppConfig _config;
  late final String _baseUrl;

  bool _isRecipeLoading = false;
  bool _isItemLoading = false;
  String? _itemErrorMessage;
  List<_OpmC51Item> _itemList = [];
  _OpmC51Item? _selectedItem;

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

  String? _recipeErrorMessage;
  String? _recipeSuccessMessage;

  String? _fpoCreateSuccessMessage;
  String? _fpoCreateErrorMessage;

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
      await _getShiftList();
    });
  }

  @override
  void dispose() {
    _quantityController.dispose();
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

  Future<void> _loadItemsForOrganization(int organizationId) async {
    if (organizationId <= 0) {
      setState(() {
        _itemList = [];
        _selectedItem = null;
        _itemErrorMessage = 'Invalid organization ID.';
      });
      return;
    }

    setState(() {
      _isItemLoading = true;
      _itemErrorMessage = null;
      _itemList = [];
      _selectedItem = null;
    });

    try {
      final Uri uri = _u(
        '/ords/rpro/invtran/orgwise_item',
        query: {
          'type': 'finished_goods',
          'orgId': organizationId,
        },
      );
      final http.Response response =
      await http.get(uri).timeout(const Duration(seconds: 30));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Item API failed (${response.statusCode}).');
      }

      final dynamic decoded = jsonDecode(response.body);
      dynamic rawItems = decoded;
      if (decoded is Map) {
        for (final entry in decoded.entries) {
          final String key = entry.key.toString().toLowerCase();
          if (const [
            'itemstock',
            'item_stock',
            'items',
            'item_list',
            'orgwise_item',
          ].contains(key) && entry.value is List) {
            rawItems = entry.value;
            break;
          }
        }
      }

      if (rawItems is! List) {
        throw Exception('Item list was not found in the API response.');
      }

      final List<_OpmC51Item> items = rawItems
          .whereType<Map>()
          .map(_OpmC51Item.fromJson)
          .where((item) => item.itemCode.isNotEmpty)
          .toList();

      if (!mounted) return;
      setState(() {
        _itemList = items;
        if (items.isEmpty) {
          _itemErrorMessage = 'No items found for this organization.';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _itemErrorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _isItemLoading = false);
    }
  }

  Future<void> _onOrganizationChanged(UserOrg? value) async {
    if (value == null) return;

    context
        .read<VariableStateHandlerCubit<UserOrg>>()
        .update(value);

    await _loadItemsForOrganization(value.organizationId ?? 0);

    if (mounted) {
      setState(() {
        _recipeList = [];
        _recipeErrorMessage = null;
        _recipeSuccessMessage = null;
        _fpoCreateSuccessMessage = null;
        _fpoCreateErrorMessage = null;

        _sublineList = [];
        _selectedSubline = null;
        _sublineErrorMessage = null;
        _sublineController.clear();
      });
    }

    if (_isPranCompany) {
      await _getSublineList(
        organizationCode: value.organizationCode?.toString() ?? '',
      );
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

    final UserOrg? selectedOrganization =
        context.read<VariableStateHandlerCubit<UserOrg>>().state;

    final String selectedOrganizationCode =
    (organizationCode ??
        selectedOrganization?.organizationCode?.toString() ??
        '')
        .trim()
        .toUpperCase();

    if (selectedOrganizationCode.isEmpty) {
      if (!mounted) return;

      setState(() {
        _isSublineLoading = false;
        _sublineList = [];
        _selectedSubline = null;
        _sublineErrorMessage =
        "Please select organization first to load subline.";
        _sublineController.clear();
      });

      _showSnackBar("Please select organization first to load subline.");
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

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final UserOrg? selectedOrganization =
        context.read<VariableStateHandlerCubit<UserOrg>>().state;

    final _OpmC51Item? selectedItem = _selectedItem;

    if (selectedOrganization == null) {
      _showSnackBar('Please select Organization.');
      return;
    }

    if (selectedItem == null) {
      _showSnackBar('Please select Item.');
      return;
    }

    final String orgCode =
    (selectedOrganization.organizationCode ?? '')
        .toString()
        .trim()
        .toUpperCase();
    final String itemCode =
    selectedItem.itemCode.trim();

    if (orgCode.isEmpty) {
      _showSnackBar('Organization Code not found.');
      return;
    }

    if (itemCode.isEmpty) {
      _showSnackBar('Item Code not found.');
      return;
    }

    final String shift =
    (_selectedShift?.categoryName ?? _shiftController.text).trim();
    final String hr = _hrController.text.trim();

    final bool isPranCompany = _isPranCompany;

    // Subline is optional. Send its SLNO only when the user selects one.
    // final String sublineSlno = isPranCompany
    //     ? (_selectedSubline?.slnoText ?? '').trim()
    //     : '';

    final Map<String, dynamic> queryParams = {
      'p_hr': hr,
      'P_ITEM_CODE': itemCode,
      'P_ORG_CODE': orgCode,
      'p_shift': shift,
    };

    // if (isPranCompany && sublineSlno.isNotEmpty) {
    //   queryParams['p_subline'] = sublineSlno;
    // }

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

  String _readManualBatchSize() {
    return _cleanQtyText(_quantityController.text);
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
        : "Batch created successfully.";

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
      "Batch created successfully.",
    ];

    if (batchNo.isNotEmpty) {
      lines.add("Batch No: $batchNo");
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

  /// Read the *created* batch number from FPOcreate response.
  /// Never fall back to an arbitrary recipe number or organization code.
  String _createdBatchNoFromResponse(Map<String, dynamic> data) {
    const keys = <String>[
      'batch_no', 'BATCH_NO', 'batchNo', 'batch_number',
      'BATCH_NUMBER', 'batchNumber',
    ];

    String fromMap(Map<dynamic, dynamic> source) {
      for (final key in keys) {
        final value = source[key];
        if (value != null && value is! Map && value is! List) {
          final batch = _cleanApiMessage(value);
          if (batch.isNotEmpty) return batch;
        }
      }
      return '';
    }

    String batchNo = fromMap(data);
    if (batchNo.isNotEmpty) return batchNo;

    for (final key in const ['data', 'result', 'batch', 'details']) {
      final nested = data[key];
      if (nested is Map) {
        batchNo = fromMap(nested);
        if (batchNo.isNotEmpty) return batchNo;
      }
    }

    // Some backends include the batch number only in the message.
    final message = [
      data['message'], data['success_message'], data['MESSAGE'],
    ].map(_cleanApiMessage).where((s) => s.isNotEmpty).join(' ');

    final match = RegExp(
      r'\bBatch\s*(?:No\.?|Number|#)\s*[:=]\s*([A-Za-z0-9][A-Za-z0-9._/-]*)',
      caseSensitive: false,
    ).firstMatch(message);
    return match?.group(1)?.trim() ?? '';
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

    final String batchSize = _readManualBatchSize();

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

    // Optional subline: pass the selected SLNO, otherwise pass "null".
    // Do not use a server-populated recipe.pSubline as an implicit selection.
    final String subline = _isPranCompany
        ? (_selectedSubline?.slnoText ?? '').trim()
        : '';

    if (shift.isEmpty) {
      _showSnackBar("Shift not found.");
      return;
    }

    if (hr.isEmpty) {
      _showSnackBar("HR not found.");
      return;
    }

    final bool isPranCompany = _isPranCompany;

    // API te subline-er SLNO pathano hoy, but UI te actual subline number Job No hisebe show korte hobe.
    // Example: selected subline = 10106260332, SLNO = 320.
    final String pranJobDisplayNo = isPranCompany && subline.isNotEmpty
        ? (_selectedSubline?.displayName ?? '').trim()
        : '';

    if (!mounted) return;

    _isFpoConfirmDialogOpen = true;

    final bool isConfirmed = await _showFpoCreateConfirmDialog(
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

    // Navigate only when the FPO was created and the user closed
    // the success dialog. Keep navigation outside the API try/catch
    // so a navigation error is never misreported as an FPO failure.
    bool shouldOpenOpmC36 = false;
    String createdBatchNo = '';
    String createdOrgCode = recipe.organizationCode.trim();
    int? createdOrganizationId;

    try {
      final Map<String, dynamic> fpoQueryParams = {
        'p_user_name': user.userId.toString(),
        'p_org_code': recipe.organizationCode,
        'p_batch_size': batchSize,
        'p_batch_size_uom': recipe.primaryUomCode,
        'p_product_no': recipe.itemCode,
        'p_recipe_version': recipe.recipeVersion,
        'p_attribute10': shift,
        'p_attribute11': hr,
        'p_attribute21': isPranCompany && subline.isNotEmpty ? subline : 'null',
        'TYPE': 'GENERAL',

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
              : "Batch create failed.",
        );
      }

      final String apiSuccessMessage =
      message.isNotEmpty ? message : "Batch created successfully.";

      // Only capture identifiers after the API confirms success.
      createdBatchNo = _createdBatchNoFromResponse(decoded);
      final selectedOrg =
          context.read<VariableStateHandlerCubit<UserOrg>>().state;
      createdOrganizationId = selectedOrg?.organizationId;
      if (createdOrgCode.isEmpty) {
        createdOrgCode =
            (selectedOrg?.organizationCode ?? '').toString().trim();
      }
      debugPrint('Batch created -> org: $createdOrgCode '
          '($createdOrganizationId), batch: $createdBatchNo');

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

      _showSnackBar("Batch created successfully.");

      await _showFpoResponseDialog(
        title: "Batch Created",
        message: successMessage,
        isSuccess: true,
      );

      shouldOpenOpmC36 = true;
    } catch (e) {
      if (!mounted) return;

      final String error = e.toString().replaceFirst("Exception: ", "");

      setState(() {
        _fpoCreateErrorMessage = error;
      });

      _showSnackBar(error);

      await _showFpoResponseDialog(
        title: "Batch Create Failed",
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

    if (shouldOpenOpmC36 && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => OpmC36Screen(
            fromName: "Batch Ingredients Change",
            initialOrganizationId: createdOrganizationId,
            initialOrganizationCode: createdOrgCode,
            initialBatchNo:
            createdBatchNo.isEmpty ? null : createdBatchNo,
          ),
        ),
      );
    }
  }

  Future<bool> _showFpoCreateConfirmDialog({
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
          title: const Text("Confirm Batch Create"),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _infoRow("Org Code", orgCode),
                _infoRow("Product No", productNo),
                _infoRow("Recipe Version", recipeVersion),
                if (recipeDescription.trim().isNotEmpty)
                  _infoRow("Recipe Description", recipeDescription),
                if (recipeValidityRuleId.trim().isNotEmpty)
                  _infoRow("Validity Rule ID", recipeValidityRuleId),
                _infoRow("Batch Size", "$batchSize $batchUom"),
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

  // Clearing subline must also invalidate recipes generated with the old value.
  void _clearSelectedSubline() {
    if (!mounted || _selectedSubline == null) return;

    setState(() {
      _selectedSubline = null;
      _sublineController.clear();
      _recipeList = [];
      _recipeErrorMessage = null;
      _recipeSuccessMessage = null;
      _fpoCreateSuccessMessage = null;
      _fpoCreateErrorMessage = null;
    });
  }

  void _clearDependentResults({bool clearSubline = false}) {
    setState(() {
      _recipeList = [];
      _recipeErrorMessage = null;
      _recipeSuccessMessage = null;
      _fpoCreateSuccessMessage = null;
      _fpoCreateErrorMessage = null;

      if (clearSubline) {
        _sublineList = [];
        _selectedSubline = null;
        _sublineErrorMessage = null;
        _sublineController.clear();
      }
    });
  }

  Widget _manualProductionFields() {
    final UserOrg? selectedOrganization =
        context.watch<VariableStateHandlerCubit<UserOrg>>().state;

    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Production Information",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              "Select organization and item, then enter batch quantity.",
              style: TextStyle(
                fontSize: 12,
                color: Colors.blueGrey,
              ),
            ),
            const SizedBox(height: 14),

            BlocBuilder<UserOrgBloc, UserOrgState>(
              builder: (context, state) {
                return CustomDropdownSearch<UserOrg>(
                  hintText: "Select Org",
                  enabled: state is UserOrgSuccess
                      ? state.userOrg.isNotEmpty
                      : false,
                  items: state is UserOrgSuccess
                      ? state.userOrg
                      : [],
                  onChanged: (value) async {
                    if (value == null) return;
                    await _onOrganizationChanged(value);
                  },
                  validator: (value) {
                    if (value == null) {
                      return "Please Select Organization";
                    }
                    return null;
                  },
                );
              },
            ),

            const SizedBox(height: 10),

            FormField<_OpmC51Item>(
              initialValue: _selectedItem,
              validator: (_) => _selectedItem == null ? "Please Select Item" : null,
              builder: (field) {
                return InkWell(
                  onTap: _isItemLoading || _itemList.isEmpty
                      ? null
                      : () async {
                    String searchQuery = '';
                    final picked = await showDialog<_OpmC51Item>(
                      context: context,
                      builder: (dialogContext) => StatefulBuilder(
                        builder: (dialogContext, setDialogState) {
                          final query = searchQuery.trim().toLowerCase();
                          final filtered = _itemList.where((item) =>
                              item.displayText.toLowerCase().contains(query)).toList();
                          final double dialogHeight =
                          (MediaQuery.of(dialogContext).size.height * 0.4)
                              .clamp(220.0, 340.0)
                              .toDouble();
                          return AlertDialog(
                            title: const Text('Select Item'),
                            content: SizedBox(
                              width: double.maxFinite,
                              height: dialogHeight,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TextField(
                                    decoration: const InputDecoration(
                                      hintText: 'Search item code or name',
                                      prefixIcon: Icon(Icons.search),
                                      border: OutlineInputBorder(),
                                    ),
                                    onChanged: (value) => setDialogState(
                                          () => searchQuery = value,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Expanded(
                                    child: filtered.isEmpty
                                        ? const Center(child: Text('No matching items'))
                                        : ListView.builder(
                                      itemCount: filtered.length,
                                      itemBuilder: (_, index) {
                                        final item = filtered[index];
                                        return ListTile(
                                          title: Text(item.itemCode),
                                          subtitle: Text(item.itemName),
                                          trailing: item.uom?.isNotEmpty == true
                                              ? Text(item.uom!)
                                              : null,
                                          onTap: () => Navigator.pop(dialogContext, item),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                    if (picked == null || !mounted) return;
                    setState(() {
                      _selectedItem = picked;
                      _recipeList = [];
                      _recipeErrorMessage = null;
                      _recipeSuccessMessage = null;
                      _fpoCreateSuccessMessage = null;
                      _fpoCreateErrorMessage = null;
                    });
                    field.didChange(picked);
                  },
                  child: InputDecorator(
                    decoration: _inputDecoration(label: 'Select Item').copyWith(
                      errorText: field.errorText ?? (_isItemLoading ? null : _itemErrorMessage),
                      suffixIcon: _isItemLoading
                          ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 18, height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                          : const Icon(Icons.arrow_drop_down),
                    ),
                    child: Text(
                      _selectedItem?.displayText ??
                          (_isItemLoading ? 'Loading items...' : 'Select Item'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _selectedItem == null ? Colors.grey.shade700 : null,
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 12),

            TextFormField(
              controller: _quantityController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.next,
              decoration: _inputDecoration(
                label: "Quantity / Batch Size",
                hintText: "Enter Quantity",
              ),
              onChanged: (_) => _clearDependentResults(),
              validator: (value) {
                final String qty = _cleanQtyText(value ?? "");
                if (qty.isEmpty) {
                  return "Please enter valid Quantity";
                }

                final double? parsed = double.tryParse(qty);
                if (parsed == null || parsed <= 0) {
                  return "Quantity must be greater than 0";
                }
                return null;
              },
            ),

            if (_isPranCompany && selectedOrganization != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _isSublineLoading
                      ? null
                      : () => _getSublineList(
                    organizationCode:
                    selectedOrganization.organizationCode
                        ?.toString() ??
                        '',
                  ),
                  icon: _isSublineLoading
                      ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Icon(Icons.refresh),
                  label: const Text("Reload Subline"),
                ),
              ),
            ],
          ],
        ),
      ),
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
          // Reset FormField state when selection is cleared programmatically.
          key: ValueKey<String>(_selectedSubline?.slnoText ?? 'no-subline'),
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
                    onPressed: _clearSelectedSubline,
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
          // No required-field validation: leaving Subline empty is valid.
          validator: (_) => null,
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

  Widget _recipeInputDetails() {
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
            // if (_isPranCompany) ...[
            //   const SizedBox(height: 12),
            //   _sublineDropdownField(),
            // ],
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
                    "Tap any recipe item to create Batch",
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: 'opm51'+widget.fromName),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SizedBox(height: 12),
              _manualProductionFields(),
              const SizedBox(height: 16),
              _recipeInputDetails(),
              _recipeResultWidget(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const UserDetailsWidget(),
    );
  }
}
