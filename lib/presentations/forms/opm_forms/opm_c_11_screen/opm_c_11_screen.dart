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
//
// class _OrganizationOption {
//   const _OrganizationOption({
//     required this.organizationId,
//     required this.organizationCode,
//     required this.organizationName,
//   });
//
//   final int organizationId;
//   final String organizationCode;
//   final String organizationName;
//
//   String get label {
//     final String code = organizationCode.trim();
//     final String name = organizationName.trim();
//
//     if (code.isNotEmpty && name.isNotEmpty) {
//       return "$code - $name";
//     }
//
//     if (code.isNotEmpty) return code;
//     if (name.isNotEmpty) return name;
//
//     return organizationId.toString();
//   }
// }
//
// class _OrgItemOption {
//   const _OrgItemOption({
//     required this.inventoryItemId,
//     required this.itemCode,
//     required this.itemName,
//     required this.uom,
//   });
//
//   final int inventoryItemId;
//   final String itemCode;
//   final String itemName;
//   final String uom;
//
//   String get label {
//     final String code = itemCode.trim();
//     final String name = itemName.trim();
//
//     if (code.isNotEmpty && name.isNotEmpty) {
//       return "$code - $name";
//     }
//
//     if (code.isNotEmpty) return code;
//     if (name.isNotEmpty) return name;
//
//     return inventoryItemId.toString();
//   }
// }
//
// class OpmC11Screen extends StatelessWidget {
//   const OpmC11Screen({
//     super.key,
//     required this.fromName,
//   });
//
//   static const String routeName = "OPM-C-11-SCREEN";
//   static const String routePath = "/OPM-C-11-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return _OpmC11Body(fromName: fromName);
//   }
// }
//
// class _OpmC11Body extends StatefulWidget {
//   const _OpmC11Body({
//     required this.fromName,
//   });
//
//   final String fromName;
//
//   @override
//   State<_OpmC11Body> createState() => _OpmC11BodyState();
// }
//
// class _OpmC11BodyState extends State<_OpmC11Body> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   final TextEditingController _shiftController = TextEditingController();
//   final TextEditingController _hrController = TextEditingController();
//   final TextEditingController _sublineController = TextEditingController();
//
//   // Manual entry controllers.
//   final TextEditingController _manualJobOrderNoController = TextEditingController();
//   final TextEditingController _manualOrgCodeController = TextEditingController();
//   final TextEditingController _manualItemCodeController = TextEditingController();
//   final TextEditingController _manualItemNameController = TextEditingController();
//   final TextEditingController _manualQtyController = TextEditingController();
//   final TextEditingController _manualUomController = TextEditingController();
//
//   // Organization + organization-wise item dropdown state.
//   List<_OrganizationOption> _organizationList = [];
//   _OrganizationOption? _selectedOrganization;
//   bool _isLoadingOrganizations = false;
//   String? _organizationErrorMessage;
//
//   List<_OrgItemOption> _organizationItems = [];
//   _OrgItemOption? _selectedOrganizationItem;
//   bool _isLoadingItems = false;
//   String? _itemErrorMessage;
//
//   UserInfoModel? loggedUser;
//
//   late final AppConfig _config;
//   late final String _baseUrl;
//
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
//       await _fetchOrganizationList();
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
//     _manualJobOrderNoController.dispose();
//     _manualOrgCodeController.dispose();
//     _manualItemCodeController.dispose();
//     _manualItemNameController.dispose();
//     _manualQtyController.dispose();
//     _manualUomController.dispose();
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
//   String get _activeJobOrderNo => _manualJobOrderNoController.text.trim();
//
//   String get _activeOrgCode => _manualOrgCodeController.text.trim();
//
//   String get _activeItemCode => _manualItemCodeController.text.trim();
//
//   String get _activeBatchSize => _cleanQtyText(_manualQtyController.text);
//
//   void _resetRecipeAndFpoState() {
//     _recipeList = [];
//     _recipeErrorMessage = null;
//     _recipeSuccessMessage = null;
//     _fpoCreateSuccessMessage = null;
//     _fpoCreateErrorMessage = null;
//   }
//
//   void _onManualJobOrderFieldChanged() {
//     setState(() {
//       _resetRecipeAndFpoState();
//     });
//   }
//
//   String _normalizeKey(String value) {
//     return value
//         .toLowerCase()
//         .replaceAll(RegExp(r'[^a-z0-9]'), '');
//   }
//
//   dynamic _readAnyValue(
//       Map<String, dynamic> map,
//       List<String> candidates,
//       ) {
//     final Map<String, dynamic> normalized = {};
//
//     for (final entry in map.entries) {
//       normalized[_normalizeKey(entry.key)] = entry.value;
//     }
//
//     for (final String candidate in candidates) {
//       final String key = _normalizeKey(candidate);
//
//       if (normalized.containsKey(key)) {
//         return normalized[key];
//       }
//     }
//
//     return null;
//   }
//
//   String _readStringValue(
//       Map<String, dynamic> map,
//       List<String> candidates,
//       ) {
//     final dynamic value = _readAnyValue(map, candidates);
//     return value?.toString().trim() ?? '';
//   }
//
//   int? _readIntValue(
//       Map<String, dynamic> map,
//       List<String> candidates,
//       ) {
//     final dynamic value = _readAnyValue(map, candidates);
//
//     if (value == null) return null;
//     if (value is int) return value;
//
//     return int.tryParse(value.toString().trim());
//   }
//
//   List<dynamic> _extractListFromResponse(
//       dynamic decoded,
//       List<String> preferredKeys,
//       ) {
//     if (decoded is List) {
//       return List<dynamic>.from(decoded);
//     }
//
//     if (decoded is! Map) {
//       return <dynamic>[];
//     }
//
//     final Map<String, dynamic> map =
//     Map<String, dynamic>.from(decoded);
//
//     for (final String key in preferredKeys) {
//       final dynamic value = _readAnyValue(
//         map,
//         <String>[key],
//       );
//
//       if (value is List) {
//         return List<dynamic>.from(value);
//       }
//     }
//
//     for (final dynamic value in map.values) {
//       if (value is List) {
//         return List<dynamic>.from(value);
//       }
//     }
//
//     return <dynamic>[];
//   }
//
//   Future<void> _fetchOrganizationList() async {
//     if (_isLoadingOrganizations) return;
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
//         _organizationList = [];
//         _selectedOrganization = null;
//         _isLoadingOrganizations = false;
//         _organizationErrorMessage =
//         "User information not found. Please login again.";
//       });
//
//       return;
//     }
//
//     if (!mounted) return;
//
//     setState(() {
//       _isLoadingOrganizations = true;
//       _organizationErrorMessage = null;
//       _organizationList = [];
//       _selectedOrganization = null;
//
//       _organizationItems = [];
//       _selectedOrganizationItem = null;
//       _itemErrorMessage = null;
//
//       _manualOrgCodeController.clear();
//       _manualItemCodeController.clear();
//       _manualItemNameController.clear();
//       _manualUomController.clear();
//     });
//
//     try {
//       final http.Response response = await http.post(
//         _u('/ords/rpro/batch/userorgs'),
//         headers: const {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: jsonEncode({
//           'userid': user.userId.toString(),
//         }),
//       );
//
//       if (response.statusCode < 200 || response.statusCode >= 300) {
//         throw Exception(
//           "Organization API failed. HTTP ${response.statusCode}",
//         );
//       }
//
//       final dynamic decoded = jsonDecode(response.body);
//
//       final List<dynamic> rawList = _extractListFromResponse(
//         decoded,
//         const [
//           'user_orgs',
//           'userOrgs',
//           'organizations',
//           'items',
//           'data',
//         ],
//       );
//
//       final List<_OrganizationOption> organizations = [];
//       final Set<int> seenIds = <int>{};
//
//       for (final dynamic raw in rawList) {
//         if (raw is! Map) continue;
//
//         final Map<String, dynamic> map =
//         Map<String, dynamic>.from(raw);
//
//         final int? organizationId = _readIntValue(
//           map,
//           const [
//             'organization_id',
//             'organizationId',
//             'org_id',
//             'ORG_ID',
//           ],
//         );
//
//         if (organizationId == null ||
//             seenIds.contains(organizationId)) {
//           continue;
//         }
//
//         final String organizationCode = _readStringValue(
//           map,
//           const [
//             'organization_code',
//             'organizationCode',
//             'org_code',
//             'ORG_CODE',
//           ],
//         );
//
//         final String organizationName = _readStringValue(
//           map,
//           const [
//             'organization_name',
//             'organizationName',
//             'org_name',
//             'ORG_NAME',
//             'name',
//           ],
//         );
//
//         seenIds.add(organizationId);
//
//         organizations.add(
//           _OrganizationOption(
//             organizationId: organizationId,
//             organizationCode: organizationCode,
//             organizationName: organizationName,
//           ),
//         );
//       }
//
//       organizations.sort(
//             (a, b) => a.label
//             .toLowerCase()
//             .compareTo(b.label.toLowerCase()),
//       );
//
//       if (!mounted) return;
//
//       setState(() {
//         _organizationList = organizations;
//         _isLoadingOrganizations = false;
//         _organizationErrorMessage = organizations.isEmpty
//             ? "No organization found for this user."
//             : null;
//       });
//     } catch (e) {
//       if (!mounted) return;
//
//       setState(() {
//         _organizationList = [];
//         _selectedOrganization = null;
//         _isLoadingOrganizations = false;
//         _organizationErrorMessage =
//             e.toString().replaceFirst("Exception: ", "");
//       });
//     }
//   }
//
//   Future<void> _fetchOrganizationItems(
//       _OrganizationOption organization,
//       ) async {
//     if (!mounted) return;
//
//     setState(() {
//       _isLoadingItems = true;
//       _itemErrorMessage = null;
//       _organizationItems = [];
//       _selectedOrganizationItem = null;
//
//       _manualItemCodeController.clear();
//       _manualItemNameController.clear();
//       _manualUomController.clear();
//     });
//
//     try {
//       final Uri url = _u(
//         '/ords/rpro/invtran/OrgWiseStock',
//         query: {
//           'orgId': organization.organizationId,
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
//       if (response.statusCode < 200 || response.statusCode >= 300) {
//         throw Exception(
//           "Item API failed. HTTP ${response.statusCode}",
//         );
//       }
//
//       final dynamic decoded = jsonDecode(response.body);
//
//       final List<dynamic> rawList = _extractListFromResponse(
//         decoded,
//         const [
//           'item_stock',
//           'itemStock',
//           'item_stock_list',
//           'stock_list',
//           'ORG_WISE_STOCK',
//           'items',
//           'data',
//           'rows',
//           'result',
//         ],
//       );
//
//       final List<_OrgItemOption> items = [];
//       final Set<int> seenIds = <int>{};
//
//       for (final dynamic raw in rawList) {
//         if (raw is! Map) continue;
//
//         final Map<String, dynamic> map =
//         Map<String, dynamic>.from(raw);
//
//         final int? inventoryItemId = _readIntValue(
//           map,
//           const [
//             'inventoryItemId',
//             'INVENTORY_ITEM_ID',
//             'inventory_item_id',
//             'itemId',
//             'ITEM_ID',
//           ],
//         );
//
//         if (inventoryItemId == null ||
//             seenIds.contains(inventoryItemId)) {
//           continue;
//         }
//
//         final String itemCode = _readStringValue(
//           map,
//           const [
//             'itemCode',
//             'ITEM_CODE',
//             'item_code',
//             'segment1',
//             'SEGMENT1',
//             'item',
//             'ITEM',
//             'ITEM_NUMBER',
//             'item_number',
//           ],
//         );
//
//         final String itemName = _readStringValue(
//           map,
//           const [
//             'itemName',
//             'ITEM_NAME',
//             'item_name',
//             'itemDescription',
//             'ITEM_DESCRIPTION',
//             'description',
//             'DESCRIPTION',
//           ],
//         );
//
//         final String uom = _readStringValue(
//           map,
//           const [
//             'uom',
//             'UOM',
//             'primary_uom_code',
//             'PRIMARY_UOM_CODE',
//             'primaryUom',
//             'PRIMARY_UOM',
//           ],
//         );
//
//         seenIds.add(inventoryItemId);
//
//         items.add(
//           _OrgItemOption(
//             inventoryItemId: inventoryItemId,
//             itemCode: itemCode,
//             itemName: itemName,
//             uom: uom,
//           ),
//         );
//       }
//
//       items.sort(
//             (a, b) => a.label
//             .toLowerCase()
//             .compareTo(b.label.toLowerCase()),
//       );
//
//       if (!mounted) return;
//
//       // Ignore stale API response if another organization was selected.
//       if (_selectedOrganization?.organizationId !=
//           organization.organizationId) {
//         return;
//       }
//
//       setState(() {
//         _organizationItems = items;
//         _isLoadingItems = false;
//         _itemErrorMessage = items.isEmpty
//             ? "No item found for ${organization.label}."
//             : null;
//       });
//     } catch (e) {
//       if (!mounted) return;
//
//       if (_selectedOrganization?.organizationId !=
//           organization.organizationId) {
//         return;
//       }
//
//       setState(() {
//         _organizationItems = [];
//         _selectedOrganizationItem = null;
//         _isLoadingItems = false;
//         _itemErrorMessage =
//             e.toString().replaceFirst("Exception: ", "");
//       });
//     }
//   }
//
//   Future<void> _onOrganizationSelected(
//       _OrganizationOption? organization,
//       ) async {
//     if (organization == null) return;
//
//     setState(() {
//       _selectedOrganization = organization;
//
//       // Recipe API uses organization code.
//       _manualOrgCodeController.text =
//           organization.organizationCode.trim();
//
//       _organizationItems = [];
//       _selectedOrganizationItem = null;
//       _itemErrorMessage = null;
//
//       _manualItemCodeController.clear();
//       _manualItemNameController.clear();
//       _manualUomController.clear();
//
//       _sublineList = [];
//       _selectedSubline = null;
//       _sublineErrorMessage = null;
//       _sublineController.clear();
//
//       _resetRecipeAndFpoState();
//     });
//
//     await _fetchOrganizationItems(organization);
//
//     if (_isPranCompany &&
//         organization.organizationCode.trim().isNotEmpty) {
//       await _getSublineList(
//         organizationCode: organization.organizationCode.trim(),
//       );
//     }
//   }
//
//   void _onOrganizationItemSelected(
//       _OrgItemOption? item,
//       ) {
//     if (item == null) return;
//
//     setState(() {
//       _selectedOrganizationItem = item;
//
//       _manualItemCodeController.text = item.itemCode.trim();
//       _manualItemNameController.text = item.itemName.trim();
//       _manualUomController.text = item.uom.trim();
//
//       _resetRecipeAndFpoState();
//     });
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
//     (organizationCode ?? _activeOrgCode).trim();
//
//     if (selectedOrganizationCode.isEmpty) {
//       if (!mounted) return;
//
//       setState(() {
//         _isSublineLoading = false;
//         _sublineList = [];
//         _selectedSubline = null;
//         _sublineErrorMessage =
//         "Please enter Organization Code first to load subline.";
//         _sublineController.clear();
//       });
//
//       _showSnackBar("Please enter Organization Code first to load subline.");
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
//     final String orgCode = _activeOrgCode;
//     final String itemCode = _activeItemCode;
//
//     if (orgCode.isEmpty || itemCode.isEmpty) {
//       _showSnackBar("Please select Organization and Item Code.");
//       return;
//     }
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
//       'P_ITEM_CODE': itemCode,
//       'P_ORG_CODE': orgCode,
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
//     final String jobOrderNo = _activeJobOrderNo;
//     final String batchSize = _activeBatchSize;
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
//       jobOrderNo: jobOrderNo,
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
//         'p_attribute10': shift,
//         'p_attribute11': hr,
//         'p_attribute21': isPranCompany ? subline : 'null',
//       };
//
//       // JO No optional: blank hole p_attribute20 parameter pathano hobe na.
//       if (jobOrderNo.isNotEmpty) {
//         fpoQueryParams['p_attribute20'] = jobOrderNo;
//       }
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
//       message.isNotEmpty ? message : "Batch created successfully.";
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
//                 // JO No optional. Blank hole confirm dialog-e row show hobe na.
//                 if (jobOrderNo.trim().isNotEmpty)
//                   _infoRow("JO No", jobOrderNo),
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
//   Widget _manualJobOrderForm() {
//     final _OrganizationOption? currentOrganization =
//     _selectedOrganization != null &&
//         _organizationList.contains(_selectedOrganization)
//         ? _selectedOrganization
//         : null;
//
//     final _OrgItemOption? currentItem =
//     _selectedOrganizationItem != null &&
//         _organizationItems.contains(_selectedOrganizationItem)
//         ? _selectedOrganizationItem
//         : null;
//
//     return Card(
//       elevation: 2,
//       margin: EdgeInsets.zero,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(10),
//         side: BorderSide(color: Colors.blue.shade100),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Row(
//               children: [
//                 Icon(Icons.edit_note, color: Colors.blue),
//                 SizedBox(width: 8),
//                 Text(
//                   "Job Order Entry",
//                   style: TextStyle(
//                     fontSize: 15,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.blue,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//
//             // JO No is optional.
//             TextFormField(
//               controller: _manualJobOrderNoController,
//               textInputAction: TextInputAction.next,
//               decoration: _inputDecoration(
//                 label: "JO No (Optional)",
//                 hintText: "Enter Job Order No if available",
//               ),
//               onChanged: (_) => _onManualJobOrderFieldChanged(),
//             ),
//
//             const SizedBox(height: 12),
//
//             DropdownButtonFormField<_OrganizationOption>(
//               value: currentOrganization,
//               isExpanded: true,
//               itemHeight: null,
//               menuMaxHeight: 350,
//               decoration: _inputDecoration(
//                 label: "Organization",
//                 hintText: _isLoadingOrganizations
//                     ? "Loading organizations..."
//                     : "Select Organization",
//               ).copyWith(
//                 suffixIcon: _isLoadingOrganizations
//                     ? const Padding(
//                   padding: EdgeInsets.all(12),
//                   child: SizedBox(
//                     width: 18,
//                     height: 18,
//                     child: CircularProgressIndicator(strokeWidth: 2),
//                   ),
//                 )
//                     : null,
//               ),
//               selectedItemBuilder: (BuildContext context) {
//                 return _organizationList.map((organization) {
//                   return Align(
//                     alignment: Alignment.centerLeft,
//                     child: Text(
//                       organization.label,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         fontSize: 13,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   );
//                 }).toList();
//               },
//               items: _organizationList.map((organization) {
//                 return DropdownMenuItem<_OrganizationOption>(
//                   value: organization,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Text(
//                         organization.label,
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: const TextStyle(
//                           fontSize: 13,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                       Text(
//                         "Org ID: ${organization.organizationId}",
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: const TextStyle(
//                           fontSize: 11,
//                           color: Colors.blueGrey,
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               }).toList(),
//               onChanged: _isLoadingOrganizations
//                   ? null
//                   : (value) {
//                 _onOrganizationSelected(value);
//               },
//               validator: (value) {
//                 if (value == null ||
//                     value.organizationCode.trim().isEmpty) {
//                   return "Please select Organization";
//                 }
//                 return null;
//               },
//             ),
//
//             if (_organizationErrorMessage != null) ...[
//               const SizedBox(height: 8),
//               Text(
//                 _organizationErrorMessage!,
//                 style: const TextStyle(
//                   color: Colors.red,
//                   fontSize: 12,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ],
//
//             const SizedBox(height: 12),
//
//             DropdownButtonFormField<_OrgItemOption>(
//               value: currentItem,
//               isExpanded: true,
//               itemHeight: null,
//               menuMaxHeight: 380,
//               decoration: _inputDecoration(
//                 label: "Item Code",
//                 hintText: _selectedOrganization == null
//                     ? "Select Organization first"
//                     : _isLoadingItems
//                     ? "Loading items..."
//                     : "Select Item Code",
//               ).copyWith(
//                 suffixIcon: _isLoadingItems
//                     ? const Padding(
//                   padding: EdgeInsets.all(12),
//                   child: SizedBox(
//                     width: 18,
//                     height: 18,
//                     child: CircularProgressIndicator(strokeWidth: 2),
//                   ),
//                 )
//                     : null,
//               ),
//               selectedItemBuilder: (BuildContext context) {
//                 return _organizationItems.map((item) {
//                   return Align(
//                     alignment: Alignment.centerLeft,
//                     child: Text(
//                       item.itemCode.trim().isEmpty ? item.label : item.itemCode,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         fontSize: 13,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   );
//                 }).toList();
//               },
//               items: _organizationItems.map((item) {
//                 return DropdownMenuItem<_OrgItemOption>(
//                   value: item,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Text(
//                         item.itemCode.trim().isEmpty
//                             ? item.label
//                             : item.itemCode,
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: const TextStyle(
//                           fontSize: 13,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                       if (item.itemName.trim().isNotEmpty)
//                         Text(
//                           item.itemName,
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                           style: const TextStyle(
//                             fontSize: 11,
//                             color: Colors.blueGrey,
//                           ),
//                         ),
//                     ],
//                   ),
//                 );
//               }).toList(),
//               onChanged: _selectedOrganization == null || _isLoadingItems
//                   ? null
//                   : _onOrganizationItemSelected,
//               validator: (value) {
//                 if (value == null || value.itemCode.trim().isEmpty) {
//                   return "Please select Item Code";
//                 }
//                 return null;
//               },
//             ),
//
//             if (_itemErrorMessage != null) ...[
//               const SizedBox(height: 8),
//               Text(
//                 _itemErrorMessage!,
//                 style: const TextStyle(
//                   color: Colors.red,
//                   fontSize: 12,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ],
//
//             const SizedBox(height: 12),
//
//             TextFormField(
//               controller: _manualItemNameController,
//               readOnly: true,
//               enableInteractiveSelection: true,
//               decoration: _inputDecoration(
//                 label: "Item Name",
//                 hintText: "Auto fill after item selection",
//               ).copyWith(
//                 filled: true,
//                 fillColor: Colors.grey.shade100,
//               ),
//             ),
//
//             const SizedBox(height: 12),
//
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Expanded(
//                   flex: 2,
//                   child: TextFormField(
//                     controller: _manualQtyController,
//                     keyboardType:
//                     const TextInputType.numberWithOptions(decimal: true),
//                     textInputAction: TextInputAction.next,
//                     decoration: _inputDecoration(
//                       label: "Quantity",
//                       hintText: "Enter Quantity",
//                     ),
//                     onChanged: (_) => _onManualJobOrderFieldChanged(),
//                     validator: (value) {
//                       final String qty = _cleanQtyText(value ?? '');
//                       final num? parsedQty = num.tryParse(qty);
//
//                       if (qty.isEmpty ||
//                           parsedQty == null ||
//                           parsedQty <= 0) {
//                         return "Enter valid quantity";
//                       }
//
//                       return null;
//                     },
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: TextFormField(
//                     controller: _manualUomController,
//                     readOnly: true,
//                     enableInteractiveSelection: true,
//                     decoration: _inputDecoration(
//                       label: "UOM",
//                       hintText: "Auto",
//                     ).copyWith(
//                       filled: true,
//                       fillColor: Colors.grey.shade100,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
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
//           itemHeight: null,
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
//                 : null,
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
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       appBar: CommonAppBar(appBartitle: 'opm11'+widget.fromName),
//       body: SafeArea(
//         child: Form(
//           key: _formKey,
//           child: ListView(
//             padding: const EdgeInsets.all(16),
//             children: [
//               const SizedBox(height: 12),
//               _manualJobOrderForm(),
//               const SizedBox(height: 16),
//               _selectedItemDetails(),
//               _recipeResultWidget(),
//             ],
//           ),
//         ),
//       ),
//       bottomNavigationBar: const UserDetailsWidget(),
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


class _OrganizationOption {
  const _OrganizationOption({
    required this.organizationId,
    required this.organizationCode,
    required this.organizationName,
  });

  final int organizationId;
  final String organizationCode;
  final String organizationName;

  String get label {
    final String code = organizationCode.trim();
    final String name = organizationName.trim();

    if (code.isNotEmpty && name.isNotEmpty) {
      return "$code - $name";
    }

    if (code.isNotEmpty) return code;
    if (name.isNotEmpty) return name;

    return organizationId.toString();
  }
}

class _OrgItemOption {
  const _OrgItemOption({
    required this.inventoryItemId,
    required this.itemCode,
    required this.itemName,
    required this.uom,
  });

  final int inventoryItemId;
  final String itemCode;
  final String itemName;
  final String uom;

  String get label {
    final String code = itemCode.trim();
    final String name = itemName.trim();

    if (code.isNotEmpty && name.isNotEmpty) {
      return "$code - $name";
    }

    if (code.isNotEmpty) return code;
    if (name.isNotEmpty) return name;

    return inventoryItemId.toString();
  }
}

class OpmC11Screen extends StatelessWidget {
  const OpmC11Screen({
    super.key,
    required this.fromName,
  });

  static const String routeName = "OPM-C-11-SCREEN";
  static const String routePath = "/OPM-C-11-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return _OpmC11Body(fromName: fromName);
  }
}

class _OpmC11Body extends StatefulWidget {
  const _OpmC11Body({
    required this.fromName,
  });

  final String fromName;

  @override
  State<_OpmC11Body> createState() => _OpmC11BodyState();
}

class _OpmC11BodyState extends State<_OpmC11Body> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _shiftController = TextEditingController();
  final TextEditingController _hrController = TextEditingController();
  final TextEditingController _sublineController = TextEditingController();

  // Manual entry controllers.
  final TextEditingController _manualJobOrderNoController = TextEditingController();
  final TextEditingController _manualOrgCodeController = TextEditingController();
  final TextEditingController _manualItemCodeController = TextEditingController();
  final TextEditingController _manualItemNameController = TextEditingController();
  final TextEditingController _manualQtyController = TextEditingController();
  final TextEditingController _manualUomController = TextEditingController();

  // Organization + organization-wise item dropdown state.
  List<_OrganizationOption> _organizationList = [];
  _OrganizationOption? _selectedOrganization;
  bool _isLoadingOrganizations = false;
  String? _organizationErrorMessage;

  List<_OrgItemOption> _organizationItems = [];
  _OrgItemOption? _selectedOrganizationItem;
  bool _isLoadingItems = false;
  String? _itemErrorMessage;

  UserInfoModel? loggedUser;

  late final AppConfig _config;
  late final String _baseUrl;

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
      await _fetchOrganizationList();

      if (!mounted) return;
      await _getShiftList();
    });
  }

  @override
  void dispose() {
    _shiftController.dispose();
    _hrController.dispose();
    _sublineController.dispose();
    _manualJobOrderNoController.dispose();
    _manualOrgCodeController.dispose();
    _manualItemCodeController.dispose();
    _manualItemNameController.dispose();
    _manualQtyController.dispose();
    _manualUomController.dispose();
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

  String get _activeJobOrderNo => _manualJobOrderNoController.text.trim();

  String get _activeOrgCode => _manualOrgCodeController.text.trim();

  String get _activeItemCode => _manualItemCodeController.text.trim();

  String get _activeBatchSize => _cleanQtyText(_manualQtyController.text);

  void _resetRecipeAndFpoState() {
    _recipeList = [];
    _recipeErrorMessage = null;
    _recipeSuccessMessage = null;
    _fpoCreateSuccessMessage = null;
    _fpoCreateErrorMessage = null;
  }

  void _onManualJobOrderFieldChanged() {
    setState(() {
      _resetRecipeAndFpoState();
    });
  }

  String _normalizeKey(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  dynamic _readAnyValue(
      Map<String, dynamic> map,
      List<String> candidates,
      ) {
    final Map<String, dynamic> normalized = {};

    for (final entry in map.entries) {
      normalized[_normalizeKey(entry.key)] = entry.value;
    }

    for (final String candidate in candidates) {
      final String key = _normalizeKey(candidate);

      if (normalized.containsKey(key)) {
        return normalized[key];
      }
    }

    return null;
  }

  String _readStringValue(
      Map<String, dynamic> map,
      List<String> candidates,
      ) {
    final dynamic value = _readAnyValue(map, candidates);
    return value?.toString().trim() ?? '';
  }

  int? _readIntValue(
      Map<String, dynamic> map,
      List<String> candidates,
      ) {
    final dynamic value = _readAnyValue(map, candidates);

    if (value == null) return null;
    if (value is int) return value;

    return int.tryParse(value.toString().trim());
  }

  List<dynamic> _extractListFromResponse(
      dynamic decoded,
      List<String> preferredKeys,
      ) {
    if (decoded is List) {
      return List<dynamic>.from(decoded);
    }

    if (decoded is! Map) {
      return <dynamic>[];
    }

    final Map<String, dynamic> map =
    Map<String, dynamic>.from(decoded);

    for (final String key in preferredKeys) {
      final dynamic value = _readAnyValue(
        map,
        <String>[key],
      );

      if (value is List) {
        return List<dynamic>.from(value);
      }
    }

    for (final dynamic value in map.values) {
      if (value is List) {
        return List<dynamic>.from(value);
      }
    }

    return <dynamic>[];
  }

  Future<void> _fetchOrganizationList() async {
    if (_isLoadingOrganizations) return;

    final UserInfoModel? user =
        loggedUser ?? context.read<LoggedUserInfoCubit>().state.userInfoModel;

    loggedUser = user;

    if (user == null) {
      if (!mounted) return;

      setState(() {
        _organizationList = [];
        _selectedOrganization = null;
        _isLoadingOrganizations = false;
        _organizationErrorMessage =
        "User information not found. Please login again.";
      });

      return;
    }

    if (!mounted) return;

    setState(() {
      _isLoadingOrganizations = true;
      _organizationErrorMessage = null;
      _organizationList = [];
      _selectedOrganization = null;

      _organizationItems = [];
      _selectedOrganizationItem = null;
      _itemErrorMessage = null;

      _manualOrgCodeController.clear();
      _manualItemCodeController.clear();
      _manualItemNameController.clear();
      _manualUomController.clear();
    });

    try {
      final http.Response response = await http.post(
        _u('/ords/rpro/batch/userorgs'),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'userid': user.userId.toString(),
        }),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          "Organization API failed. HTTP ${response.statusCode}",
        );
      }

      final dynamic decoded = jsonDecode(response.body);

      final List<dynamic> rawList = _extractListFromResponse(
        decoded,
        const [
          'user_orgs',
          'userOrgs',
          'organizations',
          'items',
          'data',
        ],
      );

      final List<_OrganizationOption> organizations = [];
      final Set<int> seenIds = <int>{};

      for (final dynamic raw in rawList) {
        if (raw is! Map) continue;

        final Map<String, dynamic> map =
        Map<String, dynamic>.from(raw);

        final int? organizationId = _readIntValue(
          map,
          const [
            'organization_id',
            'organizationId',
            'org_id',
            'ORG_ID',
          ],
        );

        if (organizationId == null ||
            seenIds.contains(organizationId)) {
          continue;
        }

        final String organizationCode = _readStringValue(
          map,
          const [
            'organization_code',
            'organizationCode',
            'org_code',
            'ORG_CODE',
          ],
        );

        final String organizationName = _readStringValue(
          map,
          const [
            'organization_name',
            'organizationName',
            'org_name',
            'ORG_NAME',
            'name',
          ],
        );

        seenIds.add(organizationId);

        organizations.add(
          _OrganizationOption(
            organizationId: organizationId,
            organizationCode: organizationCode,
            organizationName: organizationName,
          ),
        );
      }

      organizations.sort(
            (a, b) => a.label
            .toLowerCase()
            .compareTo(b.label.toLowerCase()),
      );

      if (!mounted) return;

      setState(() {
        _organizationList = organizations;
        _isLoadingOrganizations = false;
        _organizationErrorMessage = organizations.isEmpty
            ? "No organization found for this user."
            : null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _organizationList = [];
        _selectedOrganization = null;
        _isLoadingOrganizations = false;
        _organizationErrorMessage =
            e.toString().replaceFirst("Exception: ", "");
      });
    }
  }

  Future<void> _fetchOrganizationItems(
      _OrganizationOption organization,
      ) async {
    if (!mounted) return;

    setState(() {
      _isLoadingItems = true;
      _itemErrorMessage = null;
      _organizationItems = [];
      _selectedOrganizationItem = null;

      _manualItemCodeController.clear();
      _manualItemNameController.clear();
      _manualUomController.clear();
    });

    try {
      final Uri url = _u(
        '/ords/rpro/invtran/OrgWiseStock',
        query: {
          'orgId': organization.organizationId,
        },
      );

      final http.Response response = await http.delete(
        url,
        headers: const {
          'Accept': 'application/json',
        },
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          "Item API failed. HTTP ${response.statusCode}",
        );
      }

      final dynamic decoded = jsonDecode(response.body);

      final List<dynamic> rawList = _extractListFromResponse(
        decoded,
        const [
          'item_stock',
          'itemStock',
          'item_stock_list',
          'stock_list',
          'ORG_WISE_STOCK',
          'items',
          'data',
          'rows',
          'result',
        ],
      );

      final List<_OrgItemOption> items = [];
      final Set<int> seenIds = <int>{};

      for (final dynamic raw in rawList) {
        if (raw is! Map) continue;

        final Map<String, dynamic> map =
        Map<String, dynamic>.from(raw);

        final int? inventoryItemId = _readIntValue(
          map,
          const [
            'inventoryItemId',
            'INVENTORY_ITEM_ID',
            'inventory_item_id',
            'itemId',
            'ITEM_ID',
          ],
        );

        if (inventoryItemId == null ||
            seenIds.contains(inventoryItemId)) {
          continue;
        }

        final String itemCode = _readStringValue(
          map,
          const [
            'itemCode',
            'ITEM_CODE',
            'item_code',
            'segment1',
            'SEGMENT1',
            'item',
            'ITEM',
            'ITEM_NUMBER',
            'item_number',
          ],
        );

        final String itemName = _readStringValue(
          map,
          const [
            'itemName',
            'ITEM_NAME',
            'item_name',
            'itemDescription',
            'ITEM_DESCRIPTION',
            'description',
            'DESCRIPTION',
          ],
        );

        final String uom = _readStringValue(
          map,
          const [
            'uom',
            'UOM',
            'primary_uom_code',
            'PRIMARY_UOM_CODE',
            'primaryUom',
            'PRIMARY_UOM',
          ],
        );

        seenIds.add(inventoryItemId);

        items.add(
          _OrgItemOption(
            inventoryItemId: inventoryItemId,
            itemCode: itemCode,
            itemName: itemName,
            uom: uom,
          ),
        );
      }

      items.sort(
            (a, b) => a.label
            .toLowerCase()
            .compareTo(b.label.toLowerCase()),
      );

      if (!mounted) return;

      // Ignore stale API response if another organization was selected.
      if (_selectedOrganization?.organizationId !=
          organization.organizationId) {
        return;
      }

      setState(() {
        _organizationItems = items;
        _isLoadingItems = false;
        _itemErrorMessage = items.isEmpty
            ? "No item found for ${organization.label}."
            : null;
      });
    } catch (e) {
      if (!mounted) return;

      if (_selectedOrganization?.organizationId !=
          organization.organizationId) {
        return;
      }

      setState(() {
        _organizationItems = [];
        _selectedOrganizationItem = null;
        _isLoadingItems = false;
        _itemErrorMessage =
            e.toString().replaceFirst("Exception: ", "");
      });
    }
  }

  Future<void> _onOrganizationSelected(
      _OrganizationOption? organization,
      ) async {
    if (organization == null) return;

    setState(() {
      _selectedOrganization = organization;

      // Recipe API uses organization code.
      _manualOrgCodeController.text =
          organization.organizationCode.trim();

      _organizationItems = [];
      _selectedOrganizationItem = null;
      _itemErrorMessage = null;

      _manualItemCodeController.clear();
      _manualItemNameController.clear();
      _manualUomController.clear();

      _sublineList = [];
      _selectedSubline = null;
      _sublineErrorMessage = null;
      _sublineController.clear();

      _resetRecipeAndFpoState();
    });

    await _fetchOrganizationItems(organization);

    if (_isPranCompany &&
        organization.organizationCode.trim().isNotEmpty) {
      await _getSublineList(
        organizationCode: organization.organizationCode.trim(),
      );
    }
  }

  void _onOrganizationItemSelected(
      _OrgItemOption? item,
      ) {
    if (item == null) return;

    setState(() {
      _selectedOrganizationItem = item;

      _manualItemCodeController.text = item.itemCode.trim();
      _manualItemNameController.text = item.itemName.trim();
      _manualUomController.text = item.uom.trim();

      _resetRecipeAndFpoState();
    });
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
    (organizationCode ?? _activeOrgCode).trim();

    if (selectedOrganizationCode.isEmpty) {
      if (!mounted) return;

      setState(() {
        _isSublineLoading = false;
        _sublineList = [];
        _selectedSubline = null;
        _sublineErrorMessage =
        "Please enter Organization Code first to load subline.";
        _sublineController.clear();
      });

      _showSnackBar("Please enter Organization Code first to load subline.");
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

    final String orgCode = _activeOrgCode;
    final String itemCode = _activeItemCode;

    if (orgCode.isEmpty || itemCode.isEmpty) {
      _showSnackBar("Please select Organization and Item Code.");
      return;
    }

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

    if (isPranCompany && sublineSlno.isEmpty) {
      _showSnackBar("Please select valid subline.");
      return;
    }

    final Map<String, dynamic> queryParams = {
      'p_hr': hr,
      'P_ITEM_CODE': itemCode,
      'P_ORG_CODE': orgCode,
      'p_shift': shift,
    };

    if (isPranCompany) {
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

    final String jobOrderNo = _activeJobOrderNo;
    final String batchSize = _activeBatchSize;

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

    // FPO create er jonno-o subline field-e SLNO rakha hocche.
    final String subline = recipe.pSubline.trim().isNotEmpty
        ? recipe.pSubline.trim()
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

    if (isPranCompany && subline.isEmpty) {
      _showSnackBar("Subline not found.");
      return;
    }

    // API te subline-er SLNO pathano hoy, but UI te actual subline number Job No hisebe show korte hobe.
    // Example: selected subline = 10106260332, SLNO = 320.
    final String pranJobDisplayNo = isPranCompany
        ? ((_selectedSubline?.displayName ?? '').trim().isNotEmpty
        ? _selectedSubline!.displayName.trim()
        : (recipe.pSubline.trim().isNotEmpty ? recipe.pSubline.trim() : subline))
        : "";

    if (!mounted) return;

    _isFpoConfirmDialogOpen = true;

    final bool isConfirmed = await _showFpoCreateConfirmDialog(
      jobOrderNo: jobOrderNo,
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
        'p_attribute10': shift,
        'p_attribute11': hr,
        'p_attribute21': isPranCompany ? subline : 'null',
        'TYPE': 'GENERAL',

      };

      // JO No optional: blank hole p_attribute20 parameter pathano hobe na.
      if (jobOrderNo.isNotEmpty) {
        fpoQueryParams['p_attribute20'] = jobOrderNo;
      }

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
      message.isNotEmpty ? message : "Batch created successfully.";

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
                // JO No optional. Blank hole confirm dialog-e row show hobe na.
                if (jobOrderNo.trim().isNotEmpty)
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

  // Searchable picker used only by Organization and Item Code.
  // No additional package or API request is required while filtering.
  Future<T?> _showSearchableSelection<T>({
    required String title,
    required List<T> options,
    required T? selectedValue,
    required String Function(T) titleOf,
    required String Function(T) subtitleOf,
    required String Function(T) searchTextOf,
  }) async {
    String keyword = '';

    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            final String normalized = keyword.trim().toLowerCase();
            final List<T> filtered = normalized.isEmpty
                ? options
                : options.where((T option) {
              return searchTextOf(option)
                  .toLowerCase()
                  .contains(normalized);
            }).toList(growable: false);

            final double screenHeight = MediaQuery.sizeOf(sheetContext).height;
            final double keyboardHeight =
                MediaQuery.viewInsetsOf(sheetContext).bottom;
            final double availableHeight = screenHeight - keyboardHeight;

            return Padding(
              padding: EdgeInsets.only(bottom: keyboardHeight),
              child: SizedBox(
                height: availableHeight * 0.76,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        autofocus: true,
                        textInputAction: TextInputAction.search,
                        onChanged: (String value) {
                          setSheetState(() => keyword = value);
                        },
                        decoration: InputDecoration(
                          hintText: 'Search ${title.toLowerCase()}...',
                          prefixIcon: const Icon(Icons.search),
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        '${filtered.length} of ${options.length} found',
                        style: const TextStyle(
                          color: Colors.blueGrey,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: filtered.isEmpty
                          ? const Center(child: Text('No matching result found'))
                          : ListView.separated(
                        keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) =>
                        const Divider(height: 1),
                        itemBuilder: (BuildContext context, int index) {
                          final T option = filtered[index];
                          final String subtitle = subtitleOf(option);
                          return ListTile(
                            dense: true,
                            title: Text(
                              titleOf(option),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: subtitle.isEmpty
                                ? null
                                : Text(
                              subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: option == selectedValue
                                ? const Icon(Icons.check,
                                color: Colors.green)
                                : null,
                            onTap: () =>
                                Navigator.of(sheetContext).pop(option),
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

  // Preserves Form.validate() and the original dropdown outline/label.
  Widget _searchableDropdownField<T>({
    required String label,
    required String hint,
    required T? selectedValue,
    required List<T> options,
    required bool enabled,
    required bool isLoading,
    required String Function(T) optionTitle,
    required String Function(T) optionSubtitle,
    required String Function(T) searchText,
    required String Function(T) selectedText,
    required void Function(T) onSelected,
    required String? Function(T?) validator,
  }) {
    return FormField<T>(
      key: ValueKey<String>(
        'searchable_${label}_${selectedValue == null ? 'none' : identityHashCode(selectedValue)}',
      ),
      initialValue: selectedValue,
      validator: validator,
      builder: (FormFieldState<T> field) {
        return InkWell(
          borderRadius: BorderRadius.circular(4),
          onTap: !enabled
              ? null
              : () async {
            FocusScope.of(context).unfocus();
            final T? chosen = await _showSearchableSelection<T>(
              title: label,
              options: options,
              selectedValue: selectedValue,
              titleOf: optionTitle,
              subtitleOf: optionSubtitle,
              searchTextOf: searchText,
            );
            if (!mounted || chosen == null) return;
            field.didChange(chosen);
            onSelected(chosen);
          },
          child: InputDecorator(
            isEmpty: false,
            decoration: _inputDecoration(
              label: label,
            ).copyWith(
              floatingLabelBehavior: FloatingLabelBehavior.always,
              errorText: field.errorText,
              suffixIcon: isLoading
                  ? const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
                  : Icon(
                Icons.arrow_drop_down,
                color: enabled ? Colors.black87 : Colors.grey,
              ),
            ),
            child: Text(
              selectedValue == null ? hint : selectedText(selectedValue),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selectedValue == null
                    ? Colors.grey.shade600
                    : Colors.black87,
                fontSize: 13,
                fontWeight: selectedValue == null
                    ? FontWeight.normal
                    : FontWeight.w600,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _manualJobOrderForm() {
    final _OrganizationOption? currentOrganization =
    _selectedOrganization != null &&
        _organizationList.contains(_selectedOrganization)
        ? _selectedOrganization
        : null;

    final _OrgItemOption? currentItem =
    _selectedOrganizationItem != null &&
        _organizationItems.contains(_selectedOrganizationItem)
        ? _selectedOrganizationItem
        : null;

    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.blue.shade100),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.edit_note, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  "Job Order Entry",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // JO No is optional.
            TextFormField(
              controller: _manualJobOrderNoController,
              textInputAction: TextInputAction.next,
              decoration: _inputDecoration(
                label: "JO No (Optional)",
                hintText: "Enter Job Order No if available",
              ),
              onChanged: (_) => _onManualJobOrderFieldChanged(),
            ),

            const SizedBox(height: 12),

            _searchableDropdownField<_OrganizationOption>(
              label: 'Organization',
              hint: _isLoadingOrganizations
                  ? 'Loading organizations...'
                  : 'Select Organization',
              selectedValue: currentOrganization,
              options: _organizationList,
              enabled: !_isLoadingOrganizations && _organizationList.isNotEmpty,
              isLoading: _isLoadingOrganizations,
              optionTitle: (org) => org.label,
              optionSubtitle: (org) => 'Org ID: ${org.organizationId}',
              searchText: (org) =>
              '${org.organizationCode} ${org.organizationName} ${org.organizationId}',
              selectedText: (org) => org.label,
              onSelected: (org) {
                _onOrganizationSelected(org);
              },
              validator: (org) {
                if (org == null || org.organizationCode.trim().isEmpty) {
                  return 'Please select Organization';
                }
                return null;
              },
            ),

            if (_organizationErrorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _organizationErrorMessage!,
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],

            const SizedBox(height: 12),

            _searchableDropdownField<_OrgItemOption>(
              label: 'Item Code',
              hint: _selectedOrganization == null
                  ? 'Select Organization first'
                  : _isLoadingItems
                  ? 'Loading items...'
                  : 'Select Item Code',
              selectedValue: currentItem,
              options: _organizationItems,
              enabled: _selectedOrganization != null &&
                  !_isLoadingItems &&
                  _organizationItems.isNotEmpty,
              isLoading: _isLoadingItems,
              optionTitle: (item) =>
              item.itemCode.trim().isEmpty ? item.label : item.itemCode,
              optionSubtitle: (item) => item.itemName,
              searchText: (item) =>
              '${item.itemCode} ${item.itemName} ${item.inventoryItemId}',
              selectedText: (item) =>
              item.itemCode.trim().isEmpty ? item.label : item.itemCode,
              onSelected: _onOrganizationItemSelected,
              validator: (item) {
                if (item == null || item.itemCode.trim().isEmpty) {
                  return 'Please select Item Code';
                }
                return null;
              },
            ),

            if (_itemErrorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _itemErrorMessage!,
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],

            const SizedBox(height: 12),

            TextFormField(
              controller: _manualItemNameController,
              readOnly: true,
              enableInteractiveSelection: true,
              decoration: _inputDecoration(
                label: "Item Name",
                hintText: "Auto fill after item selection",
              ).copyWith(
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
            ),

            const SizedBox(height: 12),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _manualQtyController,
                    keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.next,
                    decoration: _inputDecoration(
                      label: "Quantity",
                      hintText: "Enter Quantity",
                    ),
                    onChanged: (_) => _onManualJobOrderFieldChanged(),
                    validator: (value) {
                      final String qty = _cleanQtyText(value ?? '');
                      final num? parsedQty = num.tryParse(qty);

                      if (qty.isEmpty ||
                          parsedQty == null ||
                          parsedQty <= 0) {
                        return "Enter valid quantity";
                      }

                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _manualUomController,
                    readOnly: true,
                    enableInteractiveSelection: true,
                    decoration: _inputDecoration(
                      label: "UOM",
                      hintText: "Auto",
                    ).copyWith(
                      filled: true,
                      fillColor: Colors.grey.shade100,
                    ),
                  ),
                ),
              ],
            ),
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
          value: currentValue,
          isExpanded: true,
          itemHeight: null,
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
                : null,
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
            if (!_isPranCompany) return null;

            final String selectedValue =
            (value?.slnoText ?? _sublineController.text).trim();

            if (selectedValue.isEmpty) {
              return "Please select valid subline";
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: 'opm11'+widget.fromName),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SizedBox(height: 12),
              _manualJobOrderForm(),
              const SizedBox(height: 16),
              _selectedItemDetails(),
              _recipeResultWidget(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const UserDetailsWidget(),
    );
  }
}

