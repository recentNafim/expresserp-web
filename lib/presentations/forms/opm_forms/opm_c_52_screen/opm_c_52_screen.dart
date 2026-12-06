// import 'dart:async';
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
//
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/config/app_config.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
//
//
//
// enum SampleType {
//   inventory,
//   batch,
//   supplier,
// }
//
// extension SampleTypeExtension on SampleType {
//   String get apiValue => switch (this) {
//     SampleType.inventory => 'INVENTORY',
//     SampleType.batch => 'BATCH',
//     SampleType.supplier => 'SUPPLIER',
//   };
//
//   // item_management supports INVENTORY and BATCH only.
//   // Supplier sample creation still uses sample_type=SUPPLIER, but selects
//   // an inventory item (and a PO) instead of calling p_type=SUPPLIER.
//   String get itemListApiType =>
//       this == SampleType.batch ? 'BATCH' : 'INVENTORY';
// }
//
// // =====================================================
// // FORM FIELD MODEL
// // =====================================================
//
// class _SampleField {
//   const _SampleField(
//       this.key,
//       this.label, {
//         this.numeric = false,
//         this.decimal = false,
//         this.required = true,
//       });
//
//   final String key;
//   final String label;
//   final bool numeric;
//   final bool decimal;
//   final bool required;
// }
//
// // Organization list comes from quality_management/org_management.
// // API data: D = dropdown label, R = organization_id.
// class _OpmC52Organization {
//   const _OpmC52Organization({
//     required this.organizationId,
//     required this.description,
//   });
//
//   final int organizationId;
//   final String description;
//
//   factory _OpmC52Organization.fromJson(Map<dynamic, dynamic> json) {
//     return _OpmC52Organization(
//       organizationId: int.tryParse('${json['R'] ?? ''}') ?? 0,
//       description: (json['D'] ?? '').toString().trim(),
//     );
//   }
//
//   @override
//   String toString() => description;
// }
//
// // item_management uses different meanings for R depending on p_type:
// // INVENTORY: R = inventory_item_id, D = item_code
// // BATCH:     R = batch_id,         D = batch_no
// // BATCH also returns inventory_item_id, step/operation information separately.
// class _OpmC52Item {
//   const _OpmC52Item({
//     required this.itemCode,
//     required this.itemName,
//     this.inventoryItemId,
//     this.uom,
//     this.batchId,
//     this.batchNo,
//     this.stepId,
//     this.stepNo,
//     this.operationId,
//     this.operationName,
//   });
//
//   final String itemCode;
//   final String itemName;
//   final int? inventoryItemId;
//   final String? uom;
//   final int? batchId;
//   final String? batchNo;
//   final int? stepId;
//   final int? stepNo;
//   final int? operationId;
//   final String? operationName;
//
//   String get displayText {
//     final itemText = itemName.isEmpty ? itemCode : '$itemCode — $itemName';
//     if (batchId != null) {
//       final stepText = stepNo == null ? '' : ' • Step $stepNo';
//       return '${batchNo ?? ''} — $itemText$stepText';
//     }
//     return '$itemText${uom?.isNotEmpty == true ? ' ($uom)' : ''}';
//   }
//
//   String get batchDetailsText {
//     final stepText = stepNo == null ? '' : ' • Step $stepNo';
//     final operationText = operationName?.isNotEmpty == true
//         ? ' • $operationName'
//         : '';
//     return '$itemCode — $itemName$stepText$operationText';
//   }
//
//   factory _OpmC52Item.fromJson(
//       Map<dynamic, dynamic> json, {
//         required SampleType type,
//       }) {
//     final values = <String, dynamic>{};
//     json.forEach((key, value) => values[key.toString().toLowerCase()] = value);
//
//     String read(List<String> keys) {
//       for (final key in keys) {
//         final value = values[key.toLowerCase()];
//         if (value != null &&
//             value.toString().trim().isNotEmpty &&
//             value.toString().trim().toLowerCase() != 'null') {
//           return value.toString().trim();
//         }
//       }
//       return '';
//     }
//
//     final isBatch = type == SampleType.batch;
//     return _OpmC52Item(
//       itemCode: read(const ['item_code', 'itemcode', 'code', 'd']),
//       itemName: read(const ['item_name', 'itemname', 'description']),
//       // Never use R as inventory_item_id for BATCH: R is batch_id there.
//       inventoryItemId: int.tryParse(isBatch
//           ? read(const ['inventory_item_id'])
//           : read(const ['inventory_item_id', 'inventoryitemid', 'item_id', 'r'])),
//       uom: read(const [
//         'uom', 'uom_code', 'item_uom', 'primary_uom_code',
//         'primary_uom', 'unit_of_measure',
//       ]),
//       batchId: isBatch ? int.tryParse(read(const ['r', 'batch_id'])) : null,
//       batchNo: isBatch ? read(const ['d', 'batch_no']) : null,
//       stepId: isBatch ? int.tryParse(read(const ['step_id'])) : null,
//       stepNo: isBatch ? int.tryParse(read(const ['step_no'])) : null,
//       operationId: isBatch ? int.tryParse(read(const ['oprn_id'])) : null,
//       operationName: isBatch ? read(const ['operation_name', 'oprn_no']) : null,
//     );
//   }
// }
//
// // =====================================================
// // PO HEADER MODEL (same API fields as PO-C-8)
// // =====================================================
//
// class _OpmC52PoHeader {
//   const _OpmC52PoHeader({
//     required this.poHeaderId,
//     required this.poNumber,
//     required this.supplier,
//   });
//
//   final int poHeaderId;
//   final String poNumber;
//   final String supplier;
//
//   factory _OpmC52PoHeader.fromJson(Map<dynamic, dynamic> json) {
//     // PO-C-8 returns po_header_id, po_number and Supplier/supplier.
//     final fields = <String, dynamic>{};
//     json.forEach((key, value) => fields[key.toString().toLowerCase()] = value);
//
//     return _OpmC52PoHeader(
//       poHeaderId: int.tryParse('${fields['po_header_id'] ?? ''}') ?? 0,
//       poNumber: (fields['po_number'] ?? '').toString().trim(),
//       supplier: (fields['supplier'] ?? fields['supplier_name'] ?? '')
//           .toString()
//           .trim(),
//     );
//   }
//
//   @override
//   String toString() => supplier.isEmpty ? poNumber : '$poNumber - $supplier';
// }
//
// // =====================================================
// // MAIN SCREEN
// // =====================================================
//
// class OpmC52Screen extends StatefulWidget {
//   const OpmC52Screen({
//     super.key,
//     required this.fromName,
//   });
//
//   static const String routeName = "OPM-C-52-SCREEN";
//   static const String routePath = "/OPM-C-52-SCREEN";
//
//   final String fromName;
//
//   @override
//   State<OpmC52Screen> createState() =>
//       _OpmC52ScreenState();
// }
//
// class _OpmC52ScreenState extends State<OpmC52Screen>
//     with SingleTickerProviderStateMixin {
//   late final TabController _tabController;
//
//   late final AppConfig _config;
//   late final String _baseUrl;
//   late final UserInfoModel? loggedUser;
//
//   // Sample POST must use the exact deployed endpoint in the supplied cURL.
//   // Keep this independent of AppConfig used by other APIs on this screen.
//   static const String _sampleCreateApiUrl =
//       'https://e501.sihirbox.com:8071/ords/rpro/quality_management/quality_management';
//
//   // Organization list is fetched from the requested GET endpoint.
//   static const String _organizationApiUrl =
//       'https://e501.sihirbox.com:8071/ords/rpro/quality_management/org_management';
//
//   // Item API: dynamic p_organization_id and p_type (INVENTORY/BATCH).
//   static const String _itemApiUrl =
//       'https://e501.sihirbox.com:8071/ords/rpro/quality_management/item_management';
//
//   bool _loading = false;
//
//   // =====================================================
//   // COMMON FIELDS
//   // =====================================================
//
//   static const List<_SampleField> _commonFields = [
//     _SampleField(
//       'sample_qty',
//       'Sample Quantity',
//       decimal: true,
//     ),
//     _SampleField(
//       'sample_qty_uom',
//       'Sample Quantity UOM', // Auto-filled from selected item.
//     ),
//     _SampleField(
//       'inventory_item_id',
//       'Inventory Item ID',
//       numeric: true,
//     ),
//     _SampleField(
//       'organization_id',
//       'Organization ID',
//       numeric: true,
//     ),
//   ];
//
//   // =====================================================
//   // BATCH FIELDS
//   // =====================================================
//
//   static const List<_SampleField> _batchFields = [
//     // Source is hidden and always sent as W for BATCH sample creation.
//     _SampleField(
//       'source',
//       'Source (Optional)',
//       required: false,
//     ),
//     _SampleField(
//       'batch_id',
//       'Batch ID',
//       numeric: true,
//     ),
//     _SampleField(
//       'step_no',
//       'Step No',
//       numeric: true,
//       required: false,
//     ),
//     _SampleField(
//       'step_id',
//       'Step ID',
//       numeric: true,
//       required: false,
//     ),
//     _SampleField(
//       'oprn_id',
//       'Operation ID',
//       numeric: true,
//       required: false,
//     ),
//   ];
//
//   // =====================================================
//   // SUPPLIER FIELDS
//   // =====================================================
//
//   static const List<_SampleField> _supplierFields = [
//     _SampleField(
//       'po_number',
//       'PO Number',
//     ),
//     _SampleField(
//       'po_line_id',
//       'PO Line ID (Optional if unique)',
//       numeric: true,
//       required: false,
//     ),
//     _SampleField(
//       'receipt_number',
//       'Receipt Number (Optional if unique)',
//       required: false,
//     ),
//     _SampleField(
//       'receipt_line_id',
//       'Receipt Line ID (Optional if unique)',
//       numeric: true,
//       required: false,
//     ),
//   ];
//
//   late final Map<
//       SampleType,
//       Map<String, TextEditingController>> _controllers;
//
//   late final Map<SampleType, GlobalKey<FormState>>
//   _formKeys;
//
//   final Map<SampleType, Map<String, dynamic>> _results = {};
//
//   // Each tab receives its own organization list from org_management?p_type=...
//   late final Map<SampleType, _OpmC52Organization?> _selectedOrganizations;
//   late final Map<SampleType, List<_OpmC52Organization>> _organizationsByType;
//   late final Map<SampleType, bool> _organizationLoading;
//   late final Map<SampleType, String?> _organizationErrors;
//   late final Map<SampleType, int> _organizationRequestVersion;
//   late final Map<SampleType, List<_OpmC52Item>> _itemLists;
//   late final Map<SampleType, _OpmC52Item?> _selectedItems;
//   late final Map<SampleType, bool> _itemLoading;
//   late final Map<SampleType, String?> _itemErrors;
//   late final Map<SampleType, int> _itemRequestVersion;
//
//   // Supplier tab PO list is loaded automatically after organization selection.
//   List<_OpmC52PoHeader> _poHeaderList = [];
//   _OpmC52PoHeader? _selectedPoHeader;
//   bool _poHeaderLoading = false;
//   String? _poHeaderError;
//   int _poRequestVersion = 0;
//
//
//   // =====================================================
//   // GET FIELDS BASED ON SELECTED SAMPLE TYPE
//   // =====================================================
//
//   List<_SampleField> _fieldsFor(SampleType type) {
//     return switch (type) {
//       SampleType.inventory => _commonFields,
//       SampleType.batch => [
//         ..._commonFields,
//         ..._batchFields,
//       ],
//       SampleType.supplier => [
//         ..._commonFields,
//         ..._supplierFields,
//       ],
//     };
//   }
//
//   // =====================================================
//   // INIT STATE
//   // =====================================================
//
//   @override
//   void initState() {
//     super.initState();
//
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel;
//
//     _tabController = TabController(
//       length: SampleType.values.length,
//       vsync: this,
//     );
//
//     try {
//       _config = getService<AppConfig>();
//     } catch (_) {
//       _config = AppConfigImplRfl.instance;
//     }
//
//     _baseUrl = _config.baseUrl.replaceFirst(
//       RegExp(r'/$'),
//       '',
//     );
//
//     // Independent form data for each tab.
//     _controllers = {
//       for (final type in SampleType.values)
//         type: {
//           for (final field in _fieldsFor(type))
//             field.key: TextEditingController(),
//         },
//     };
//
//     _formKeys = {
//       for (final type in SampleType.values)
//         type: GlobalKey<FormState>(),
//     };
//
//     _selectedOrganizations = {for (final type in SampleType.values) type: null};
//     _organizationsByType = {
//       for (final type in SampleType.values) type: <_OpmC52Organization>[],
//     };
//     _organizationLoading = {for (final type in SampleType.values) type: false};
//     _organizationErrors = {for (final type in SampleType.values) type: null};
//     _organizationRequestVersion = {for (final type in SampleType.values) type: 0};
//     _itemLists = {for (final type in SampleType.values) type: <_OpmC52Item>[]};
//     _selectedItems = {for (final type in SampleType.values) type: null};
//     _itemLoading = {for (final type in SampleType.values) type: false};
//     _itemErrors = {for (final type in SampleType.values) type: null};
//     _itemRequestVersion = {for (final type in SampleType.values) type: 0};
//
//     // Fetch each tab independently so switching tabs requires no extra button.
//     for (final type in SampleType.values) {
//       _loadOrganizations(type);
//     }
//   }
//
//   @override
//   void dispose() {
//     _tabController.dispose();
//
//     for (final group in _controllers.values) {
//       for (final controller in group.values) {
//         controller.dispose();
//       }
//     }
//
//     super.dispose();
//   }
//
//   // =====================================================
//   // VALIDATION
//   // =====================================================
//
//   String? _validate(
//       String? value,
//       _SampleField field,
//       ) {
//     final text = value?.trim() ?? '';
//
//     if (text.isEmpty) {
//       return field.required
//           ? 'This field is required'
//           : null;
//     }
//
//     if (field.numeric) {
//       final number = int.tryParse(text);
//
//       if (number == null || number <= 0) {
//         return 'Enter a valid ID';
//       }
//     }
//
//     if (field.decimal) {
//       final number = double.tryParse(text);
//
//       if (number == null ||
//           !number.isFinite ||
//           number <= 0) {
//         return 'Enter a valid quantity';
//       }
//     }
//
//     return null;
//   }
//
//   // =====================================================
//   // TEXT FIELD
//   // =====================================================
//
//   // Input hint remains; separate label above the field is removed.
//   Widget _buildField(
//       SampleType type,
//       _SampleField field,
//       ) {
//     final colors = Theme.of(context).colorScheme;
//
//     final bool isQuantity = field.key == 'sample_qty';
//     final bool isUom = field.key == 'sample_qty_uom';
//     final bool isBatchIdField = type == SampleType.batch &&
//         const {'batch_id', 'step_no', 'step_id', 'oprn_id'}.contains(field.key);
//     final bool hasItem = _selectedItems[type] != null;
//
//     return TextFormField(
//       controller: _controllers[type]![field.key],
//       enabled: !_loading && (!isQuantity || hasItem),
//       readOnly: isUom || isBatchIdField, // From the selected API record.
//       validator: (value) {
//         if (isUom && (value?.trim().isEmpty ?? true)) {
//           return 'UOM unavailable for selected item';
//         }
//         return _validate(value, field);
//       },
//       keyboardType: field.numeric || field.decimal
//           ? TextInputType.numberWithOptions(
//         decimal: field.decimal,
//       )
//           : TextInputType.text,
//       textInputAction: TextInputAction.next,
//       style: TextStyle(
//         fontSize: 13,
//         color: colors.onSurface,
//       ),
//       cursorColor: colors.primary,
//       decoration: InputDecoration(
//         hintText: isUom && !hasItem
//             ? 'UOM (select item first)'
//             : field.label,
//         suffixIcon: isUom || isBatchIdField
//             ? const Icon(Icons.lock_outline, size: 18)
//             : null,
//         hintStyle: TextStyle(
//           color: colors.onSurfaceVariant,
//           fontSize: 13,
//         ),
//         filled: true,
//         fillColor: colors.surface,
//         isDense: true,
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 14,
//           vertical: 13,
//         ),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(20),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(20),
//           borderSide: BorderSide(
//             color: colors.outlineVariant,
//           ),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(20),
//           borderSide: BorderSide(
//             color: colors.primary,
//             width: 1.5,
//           ),
//         ),
//         errorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(20),
//           borderSide: BorderSide(
//             color: colors.error,
//           ),
//         ),
//         focusedErrorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(20),
//           borderSide: BorderSide(
//             color: colors.error,
//             width: 1.5,
//           ),
//         ),
//       ),
//     );
//   }
//
//   // =====================================================
//   // TAB-WISE ORGANIZATION LIST - GET /quality_management/org_management
//   // p_type=INVENTORY / BATCH / SUPPLIER
//   // =====================================================
//
//   Future<void> _loadOrganizations(SampleType type) async {
//     if (!mounted) return;
//
//     final requestVersion = (_organizationRequestVersion[type] ?? 0) + 1;
//     _organizationRequestVersion[type] = requestVersion;
//     setState(() {
//       _organizationLoading[type] = true;
//       _organizationErrors[type] = null;
//     });
//
//     bool isCurrent() => mounted &&
//         _organizationRequestVersion[type] == requestVersion;
//
//     final uri = Uri.parse(_organizationApiUrl).replace(
//       queryParameters: {'p_type': type.apiValue},
//     );
//     debugPrint('[OPM-C-52][ORG] GET $uri');
//
//     try {
//       final response = await http.get(
//         uri,
//         headers: const {
//           'Accept': 'application/json',
//           'Cache-Control': 'no-cache',
//           'Pragma': 'no-cache',
//         },
//       ).timeout(const Duration(seconds: 30));
//
//       if (!isCurrent()) return;
//       if (response.statusCode < 200 || response.statusCode >= 300) {
//         throw Exception(
//           'Organization API failed (HTTP ${response.statusCode}).',
//         );
//       }
//
//       final body = utf8.decode(response.bodyBytes).trim();
//       if (body.isEmpty) {
//         throw Exception('Organization API returned an empty response.');
//       }
//
//       final decoded = jsonDecode(body);
//       if (decoded is! Map<String, dynamic>) {
//         throw Exception('Invalid organization API response format.');
//       }
//
//       final statusCode = int.tryParse('${decoded['status_code'] ?? ''}');
//       if (statusCode != 200) {
//         throw Exception(
//           (decoded['error_message'] ?? decoded['message'] ??
//               'Unable to load organizations.').toString(),
//         );
//       }
//
//       final rawData = decoded['data'];
//       if (rawData is! List) {
//         throw Exception('Organization data array was not found.');
//       }
//
//       final organizations = rawData
//           .whereType<Map>()
//           .map(_OpmC52Organization.fromJson)
//           .where((org) => org.organizationId > 0 && org.description.isNotEmpty)
//           .toList();
//
//       if (rawData.isNotEmpty && organizations.isEmpty) {
//         throw Exception('Organization D/R fields could not be parsed.');
//       }
//
//       debugPrint('[OPM-C-52][ORG] type=${type.apiValue} '
//           'count=${decoded['count']}, parsed=${organizations.length}');
//
//       if (!isCurrent()) return;
//       setState(() {
//         _organizationsByType[type] = organizations;
//         _organizationErrors[type] = organizations.isEmpty
//             ? 'No organizations found for ${type.apiValue}.'
//             : null;
//       });
//     } catch (error) {
//       if (!isCurrent()) return;
//       debugPrint('[OPM-C-52][ORG] type=${type.apiValue} ERROR: $error');
//       setState(() {
//         _organizationErrors[type] =
//             error.toString().replaceFirst('Exception: ', '');
//       });
//     } finally {
//       if (isCurrent()) {
//         setState(() => _organizationLoading[type] = false);
//       }
//     }
//   }
//
//   Widget _buildOrganizationDropdown(SampleType type) {
//     final organizations = _organizationsByType[type] ?? [];
//     final isLoading = _organizationLoading[type] ?? false;
//     final error = _organizationErrors[type];
//
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         CustomDropdownSearch<_OpmC52Organization>(
//           hintText: isLoading ? 'Loading Orgs...' : 'Select Org',
//           value: _selectedOrganizations[type],
//           enabled: !_loading && !isLoading && organizations.isNotEmpty,
//           items: organizations,
//           onChanged: (value) => _onOrganizationChanged(type, value),
//           validator: (value) =>
//           value == null ? 'Please Select Organization' : null,
//         ),
//         if (isLoading)
//           const Padding(
//             padding: EdgeInsets.only(top: 6),
//             child: LinearProgressIndicator(minHeight: 2),
//           ),
//         if (error != null && !isLoading)
//           Padding(
//             padding: const EdgeInsets.only(top: 6),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Text(
//                     error,
//                     style: TextStyle(
//                       fontSize: 12,
//                       color: Theme.of(context).colorScheme.error,
//                     ),
//                   ),
//                 ),
//                 IconButton(
//                   tooltip: 'Retry loading ${type.apiValue} organizations',
//                   icon: const Icon(Icons.refresh, size: 19),
//                   onPressed: () => _loadOrganizations(type),
//                 ),
//               ],
//             ),
//           ),
//       ],
//     );
//   }
//
//   // One organization change invalidates its previously selected item.
//   Future<void> _onOrganizationChanged(
//       SampleType type,
//       _OpmC52Organization? value,
//       ) async {
//     if (_loading) return;
//
//     final request = (_itemRequestVersion[type] ?? 0) + 1;
//     _itemRequestVersion[type] = request;
//     // Invalidate any in-flight Supplier PO request before changing org.
//     if (type == SampleType.supplier) _poRequestVersion++;
//
//     setState(() {
//       _selectedOrganizations[type] = value;
//       _controllers[type]!['organization_id']!.text =
//           value?.organizationId?.toString() ?? '';
//       _controllers[type]!['inventory_item_id']!.clear();
//       _controllers[type]!['sample_qty_uom']!.clear();
//       _controllers[type]!['sample_qty']!.clear();
//       // Batch selection belongs to the previous organization: reset all IDs.
//       if (type == SampleType.batch) {
//         for (final key in const ['batch_id', 'step_no', 'step_id', 'oprn_id']) {
//           _controllers[type]![key]!.clear();
//         }
//       }
//       _selectedItems[type] = null;
//       _itemLists[type] = [];
//       _itemErrors[type] = null;
//       _itemLoading[type] = false;
//       if (type == SampleType.supplier) {
//         // Changing org must also invalidate previously selected PO.
//         _poHeaderList = [];
//         _selectedPoHeader = null;
//         _poHeaderError = null;
//         _poHeaderLoading = false;
//         _controllers[type]!['po_number']!.clear();
//         for (final key in const [
//           'po_line_id', 'receipt_number', 'receipt_line_id',
//         ]) {
//           _controllers[type]![key]!.clear();
//         }
//       }
//       _results.remove(type);
//     });
//
//     final organizationId = value?.organizationId;
//     if (organizationId == null || organizationId <= 0) return;
//
//     final pendingLoads = <Future<void>>[
//       _loadItemsForOrganization(type, organizationId, request),
//     ];
//     if (type == SampleType.supplier) {
//       pendingLoads.add(
//         _loadPoHeadersForOrganization(organizationId, _poRequestVersion),
//       );
//     }
//     await Future.wait(pendingLoads);
//   }
//
//   // Load the selected organization's items from quality_management/item_management.
//   // INVENTORY: R=inventory_item_id; BATCH: R=batch_id (separate inventory_item_id).
//   Future<void> _loadItemsForOrganization(
//       SampleType type,
//       int organizationId,
//       int request,
//       ) async {
//     if (!mounted) return;
//     setState(() {
//       // Never keep a previous organization's item list visible.
//       _itemLists[type] = [];
//       _selectedItems[type] = null;
//       _itemErrors[type] = null;
//       _itemLoading[type] = true;
//     });
//
//     final uri = Uri.parse(_itemApiUrl).replace(
//       queryParameters: {
//         'p_organization_id': organizationId.toString(),
//         'p_type': type.itemListApiType,
//       },
//     );
//     debugPrint('[OPM-C-52][ITEM] GET $uri | tab=${type.apiValue}');
//
//     bool isCurrent() => mounted &&
//         _itemRequestVersion[type] == request &&
//         _selectedOrganizations[type]?.organizationId == organizationId;
//
//     try {
//       final response = await http.get(
//         uri,
//         headers: const {
//           'Accept': 'application/json',
//           'Cache-Control': 'no-cache',
//           'Pragma': 'no-cache',
//         },
//       ).timeout(const Duration(seconds: 30));
//
//       final responseBody = utf8.decode(response.bodyBytes).trim();
//       final responsePreview = responseBody.length > 600
//           ? '${responseBody.substring(0, 600)}...'
//           : responseBody;
//       debugPrint('[OPM-C-52][ITEM] HTTP ${response.statusCode}, '
//           'org=$organizationId, body=$responsePreview');
//
//       if (responseBody.isEmpty) {
//         throw Exception('Item API returned an empty response (HTTP ${response.statusCode}).');
//       }
//
//       // Decode even on an HTTP error so ORDS error_message reaches the UI.
//       dynamic decoded;
//       try {
//         decoded = jsonDecode(responseBody);
//       } on FormatException {
//         throw Exception('Invalid item API JSON (HTTP ${response.statusCode}).');
//       }
//       if (decoded is! Map<String, dynamic>) {
//         throw Exception('Invalid item API response format.');
//       }
//
//       final statusCode = int.tryParse('${decoded['status_code'] ?? ''}');
//       if (response.statusCode < 200 ||
//           response.statusCode >= 300 ||
//           statusCode != 200) {
//         final apiError = (decoded['error_message'] ?? decoded['message'] ?? '')
//             .toString()
//             .trim();
//         throw Exception(apiError.isNotEmpty
//             ? apiError
//             : 'Item API failed (HTTP ${response.statusCode}).');
//       }
//
//       final rawItems = decoded['data'];
//       if (rawItems is! List) {
//         throw Exception('Item API data array was not found in response.');
//       }
//
//       final declaredCount = int.tryParse('${decoded['count'] ?? ''}');
//       if (declaredCount == 0 && rawItems.isNotEmpty) {
//         throw Exception('Item API returned count=0 with non-empty data.');
//       }
//
//       final items = rawItems
//           .whereType<Map>()
//           .map((row) => _OpmC52Item.fromJson(row, type: type))
//           .where((item) =>
//       item.itemCode.isNotEmpty &&
//           (item.inventoryItemId ?? 0) > 0 &&
//           (type != SampleType.batch ||
//               ((item.batchId ?? 0) > 0 &&
//                   (item.batchNo?.isNotEmpty ?? false))))
//           .toList();
//
//       debugPrint('[OPM-C-52][ITEM] org=$organizationId '
//           'API-count=$declaredCount, data-length=${rawItems.length}, '
//           'parsed-items=${items.length}');
//
//       if (rawItems.isNotEmpty && items.isEmpty) {
//         throw Exception(type == SampleType.batch
//             ? 'Batch fields (R, D, inventory_item_id) could not be parsed.'
//             : 'Item D/R fields could not be parsed.');
//       }
//
//       // Discard responses from an outdated org request or another tab state.
//       if (!isCurrent()) {
//         debugPrint('[OPM-C-52][ITEM] Ignoring stale response: '
//             'requested org=$organizationId');
//         return;
//       }
//       setState(() {
//         _itemLists[type] = items;
//         _itemErrors[type] = items.isEmpty
//             ? (type == SampleType.batch
//             ? 'No eligible batches found for this organization.'
//             : 'No matching active items found for this organization.')
//             : null;
//       });
//     } catch (error) {
//       debugPrint('[OPM-C-52][ITEM] org=$organizationId ERROR: $error');
//       if (!isCurrent()) return;
//       setState(() {
//         _itemLists[type] = [];
//         _selectedItems[type] = null;
//         _itemErrors[type] =
//             error.toString().replaceFirst('Exception: ', '');
//       });
//     } finally {
//       if (isCurrent()) {
//         setState(() => _itemLoading[type] = false);
//       }
//     }
//   }
//
//   // =====================================================
//   // SUPPLIER PO NUMBER LIST (same DELETE endpoint as PO-C-8)
//   // =====================================================
//
//   Future<void> _loadPoHeadersForOrganization(
//       int organizationId,
//       int requestVersion,
//       ) async {
//     bool isCurrent() => mounted &&
//         requestVersion == _poRequestVersion &&
//         _selectedOrganizations[SampleType.supplier]?.organizationId ==
//             organizationId;
//
//     if (!isCurrent()) return;
//     setState(() {
//       _poHeaderLoading = true;
//       _poHeaderError = null;
//       _poHeaderList = [];
//       _selectedPoHeader = null;
//       _controllers[SampleType.supplier]!['po_number']!.clear();
//     });
//
//     try {
//       // AppConfig can contain just the host or already end with /ords/rpro.
//       final poBaseUrl = _baseUrl.toLowerCase().endsWith('/ords/rpro')
//           ? _baseUrl
//           : '$_baseUrl/ords/rpro';
//       final uri = Uri.parse('$poBaseUrl/po/Multiple_Item_GRN_List').replace(
//         queryParameters: {
//           'p_organization_id': organizationId.toString(),
//         },
//       );
//
//       debugPrint('OPM-C-52 Supplier PO list DELETE: $uri');
//       final response = await http.delete(
//         uri,
//         headers: const {'Accept': 'application/json'},
//       ).timeout(const Duration(seconds: 30));
//
//       if (!isCurrent()) return;
//       final body = utf8.decode(response.bodyBytes).trim();
//       if (response.statusCode < 200 || response.statusCode >= 300) {
//         throw Exception(
//           'PO list API failed (HTTP ${response.statusCode}): '
//               '${body.length > 240 ? body.substring(0, 240) : body}',
//         );
//       }
//       if (body.isEmpty) throw Exception('PO list API returned an empty response.');
//
//       final decoded = jsonDecode(body);
//       if (decoded is! Map<String, dynamic>) {
//         throw Exception('Invalid PO list response format.');
//       }
//
//       final statusCode = int.tryParse('${decoded['status_code'] ?? ''}');
//       final returnStatus =
//       (decoded['return_status'] ?? '').toString().trim().toUpperCase();
//       if (statusCode != 200 ||
//           (returnStatus.isNotEmpty && returnStatus != 'S')) {
//         throw Exception(
//           (decoded['error_message'] ?? decoded['message'] ??
//               'Unable to load PO list.')
//               .toString(),
//         );
//       }
//
//       final rawItems = decoded['items'];
//       if (rawItems is! List) {
//         throw Exception('PO list items array was not found in response.');
//       }
//
//       final poHeaders = rawItems
//           .whereType<Map>()
//           .map(_OpmC52PoHeader.fromJson)
//           .where((po) => po.poHeaderId > 0 && po.poNumber.isNotEmpty)
//           .toList()
//         ..sort((a, b) => a.poNumber.compareTo(b.poNumber));
//
//       debugPrint('OPM-C-52 Supplier PO: org=$organizationId, '
//           'raw=${rawItems.length}, parsed=${poHeaders.length}');
//
//       if (rawItems.isNotEmpty && poHeaders.isEmpty) {
//         throw Exception('PO records found, but po_header_id / po_number could not be parsed.');
//       }
//       if (!isCurrent()) return;
//       setState(() {
//         _poHeaderList = poHeaders;
//         // _poHeaderError = poHeaders.isEmpty
//         //     ? 'No PO found for selected organization.'
//         //     : null;
//       });
//     } catch (error) {
//       if (!isCurrent()) return;
//       setState(() {
//         _poHeaderList = [];
//         _selectedPoHeader = null;
//         _controllers[SampleType.supplier]!['po_number']!.clear();
//         _poHeaderError = error.toString().replaceFirst('Exception: ', '');
//       });
//     } finally {
//       if (isCurrent()) {
//         setState(() => _poHeaderLoading = false);
//       }
//     }
//   }
//
//   Widget _buildPoNumberDropdown() {
//     final type = SampleType.supplier;
//     final organizationId = _selectedOrganizations[type]?.organizationId;
//     final hasOrganization = (organizationId ?? 0) > 0;
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         KeyedSubtree(
//           key: ValueKey('supplier_po_$organizationId'),
//           child: CustomDropdownSearch<_OpmC52PoHeader>(
//             hintText: !hasOrganization
//                 ? 'Select Org First'
//                 : _poHeaderLoading
//                 ? 'Loading PO numbers...'
//                 : 'Select PO Number',
//             value: _selectedPoHeader,
//             enabled: !_loading &&
//                 hasOrganization &&
//                 !_poHeaderLoading &&
//                 _poHeaderList.isNotEmpty,
//             items: _poHeaderList,
//             onChanged: (value) {
//               setState(() {
//                 _selectedPoHeader = value;
//                 // Keep the existing Supplier POST payload: po_number only.
//                 _controllers[type]!['po_number']!.text = value?.poNumber ?? '';
//                 // Receipt IDs for an old PO must not be submitted with a new PO.
//                 for (final key in const [
//                   'po_line_id', 'receipt_number', 'receipt_line_id',
//                 ]) {
//                   _controllers[type]![key]!.clear();
//                 }
//                 _results.remove(type);
//               });
//             },
//             validator: (_) {
//               if (!hasOrganization) return 'Select Organization first';
//               if (_selectedPoHeader == null) return 'Please Select PO Number';
//               return null;
//             },
//           ),
//         ),
//         if (_poHeaderLoading)
//           const Padding(
//             padding: EdgeInsets.only(top: 6),
//             child: Row(
//               children: [
//                 SizedBox(
//                   width: 14,
//                   height: 14,
//                   child: CircularProgressIndicator(strokeWidth: 2),
//                 ),
//                 SizedBox(width: 8),
//                 Flexible(
//                   child: Text('Loading PO numbers...',
//                       style: TextStyle(fontSize: 12)),
//                 ),
//               ],
//             ),
//           ),
//         if (_poHeaderError != null && !_poHeaderLoading)
//           Padding(
//             padding: const EdgeInsets.only(top: 6),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Text(
//                     _poHeaderError!,
//                     style: TextStyle(
//                       fontSize: 12,
//                       color: Theme.of(context).colorScheme.error,
//                     ),
//                   ),
//                 ),
//                 // if (hasOrganization)
//                 //   IconButton(
//                 //     tooltip: 'Retry loading PO numbers',
//                 //     icon: const Icon(Icons.refresh, size: 19),
//                 //     onPressed: _loading
//                 //         ? null
//                 //         : () {
//                 //       final newVersion = ++_poRequestVersion;
//                 //       _loadPoHeadersForOrganization(
//                 //         organizationId!,
//                 //         newVersion,
//                 //       );
//                 //     },
//                 //   ),
//               ],
//             ),
//           ),
//       ],
//     );
//   }
//
//   // =====================================================
//   // SEARCHABLE ITEM SELECTOR (same dialog flow as OPM-C-51)
//   // =====================================================
//
//   Widget _buildItemDropdown(SampleType type) {
//     final colors = Theme.of(context).colorScheme;
//     final items = _itemLists[type] ?? [];
//     final isBatch = type == SampleType.batch;
//     final isLoading = _itemLoading[type] ?? false;
//     final hasOrganization =
//         (_selectedOrganizations[type]?.organizationId ?? 0) > 0;
//     // Item is selectable only after an org is picked AND its items loaded.
//     final canSelectItem =
//         !_loading && hasOrganization && !isLoading && items.isNotEmpty;
//
//     return FormField<_OpmC52Item>(
//       key: ValueKey('item_${type.apiValue}_${_selectedOrganizations[type]?.organizationId}'),
//       initialValue: _selectedItems[type],
//       validator: (_) {
//         if (_selectedOrganizations[type] == null) {
//           return 'Select Organization first';
//         }
//         if (_selectedItems[type]?.inventoryItemId == null ||
//             (isBatch && _selectedItems[type]?.batchId == null)) {
//           return isBatch ? 'Please Select Batch' : 'Please Select Item';
//         }
//         return null;
//       },
//       builder: (field) {
//         return InkWell(
//           borderRadius: BorderRadius.circular(20),
//           onTap: canSelectItem
//               ? () async {
//             String searchQuery = '';
//             final picked = await showDialog<_OpmC52Item>(
//               context: context,
//               builder: (dialogContext) => StatefulBuilder(
//                 builder: (dialogContext, setDialogState) {
//                   final query = searchQuery.trim().toLowerCase();
//                   final filtered = items
//                       .where((item) =>
//                       item.displayText.toLowerCase().contains(query))
//                       .toList();
//                   final dialogHeight =
//                   (MediaQuery.of(dialogContext).size.height * 0.4)
//                       .clamp(220.0, 340.0)
//                       .toDouble();
//
//                   return AlertDialog(
//                     title: Text(isBatch ? 'Select Batch' : 'Select Item'),
//                     content: SizedBox(
//                       width: double.maxFinite,
//                       height: dialogHeight,
//                       child: Column(
//                         children: [
//                           TextField(
//                             autofocus: true,
//                             decoration: InputDecoration(
//                               hintText: isBatch
//                                   ? 'Search batch no, item or step'
//                                   : 'Search item code or name',
//                               prefixIcon: const Icon(Icons.search),
//                               border: const OutlineInputBorder(),
//                             ),
//                             onChanged: (v) => setDialogState(
//                                   () => searchQuery = v,
//                             ),
//                           ),
//                           const SizedBox(height: 8),
//                           Expanded(
//                             child: filtered.isEmpty
//                                 ? const Center(child: Text('No matching items'))
//                                 : ListView.builder(
//                               itemCount: filtered.length,
//                               itemBuilder: (_, index) {
//                                 final item = filtered[index];
//                                 return ListTile(
//                                   title: Text(isBatch
//                                       ? (item.batchNo ?? '')
//                                       : item.itemCode),
//                                   subtitle: Text(isBatch
//                                       ? item.batchDetailsText
//                                       : item.itemName),
//                                   trailing: item.uom?.isNotEmpty == true
//                                       ? Text(item.uom!)
//                                       : null,
//                                   onTap: () => Navigator.pop(
//                                     dialogContext, item,
//                                   ),
//                                 );
//                               },
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             );
//
//             if (!mounted || picked == null) return;
//             // Do not apply a result from a dialog opened for an old org.
//             final currentItems = _itemLists[type] ?? [];
//             if (!currentItems.contains(picked)) return;
//             setState(() {
//               _selectedItems[type] = picked;
//               _controllers[type]!['inventory_item_id']!.text =
//                   picked.inventoryItemId.toString();
//               if (isBatch) {
//                 // These belong to the same batch/step record as the selected row.
//                 final batchFields = <String, int?>{
//                   'batch_id': picked.batchId,
//                   'step_no': picked.stepNo,
//                   'step_id': picked.stepId,
//                   'oprn_id': picked.operationId,
//                 };
//                 for (final entry in batchFields.entries) {
//                   _controllers[type]![entry.key]!.text =
//                       entry.value?.toString() ?? '';
//                 }
//               }
//               // The item API provides the UOM; users cannot edit it.
//               _controllers[type]!['sample_qty_uom']!.text =
//                   picked.uom?.trim() ?? '';
//               // Item/UOM changes invalidate the previously entered qty.
//               _controllers[type]!['sample_qty']!.clear();
//               if (type == SampleType.supplier) {
//                 // PO line / receipt selections belong to a specific item.
//                 for (final key in const [
//                   'po_line_id', 'receipt_number', 'receipt_line_id',
//                 ]) {
//                   _controllers[type]![key]!.clear();
//                 }
//               }
//               _results.remove(type);
//             });
//             field.didChange(picked);
//           }
//               : null,
//           child: InputDecorator(
//             isEmpty: _selectedItems[type] == null,
//             decoration: InputDecoration(
//               filled: true,
//               fillColor: colors.surface,
//               contentPadding: const EdgeInsets.symmetric(
//                 horizontal: 14,
//                 vertical: 13,
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(20),
//                 borderSide: BorderSide(color: colors.outlineVariant),
//               ),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               errorText: field.errorText ?? (isLoading ? null : _itemErrors[type]),
//               suffixIcon: isLoading
//                   ? const Padding(
//                 padding: EdgeInsets.all(12),
//                 child: SizedBox(
//                   width: 17,
//                   height: 17,
//                   child: CircularProgressIndicator(strokeWidth: 2),
//                 ),
//               )
//                   : Icon(
//                 hasOrganization
//                     ? Icons.arrow_drop_down
//                     : Icons.lock_outline,
//               ),
//             ),
//             child: Text(
//               _selectedItems[type]?.displayText ??
//                   (!hasOrganization
//                       ? 'Select Org First'
//                       : isLoading
//                       ? (isBatch ? 'Loading batches...' : 'Loading items...')
//                       : items.isEmpty
//                       ? (isBatch ? 'No Batches Available' : 'No Items Available')
//                       : (isBatch ? 'Select Batch' : 'Select Item')),
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//               style: TextStyle(
//                 fontSize: 13,
//                 color: _selectedItems[type] == null
//                     ? colors.onSurfaceVariant
//                     : colors.onSurface,
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   // =====================================================
//   // FORM LAYOUT
//   // =====================================================
//
//   Widget _buildFields(SampleType type) {
//     // Batch IDs / step / operation are supplied by item_management when a
//     // batch row is selected. Source is always W when submitting BATCH.
//     // Keep controllers and submit payload keys, hide the marked inputs.
//     const autoFilledBatchFields = {
//       'source', 'batch_id', 'step_no', 'step_id', 'oprn_id',
//     };
//     final otherFields = _fieldsFor(type).where((field) =>
//     field.key != 'sample_qty' &&
//         field.key != 'sample_qty_uom' &&
//         field.key != 'inventory_item_id' &&
//         field.key != 'organization_id' &&
//         !(type == SampleType.batch &&
//             autoFilledBatchFields.contains(field.key))).toList();
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // STEP 1: Organization, STEP 2: Item (enabled after org items load).
//         Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Expanded(child: _buildOrganizationDropdown(type)),
//             const SizedBox(width: 12),
//             Expanded(child: _buildItemDropdown(type)),
//           ],
//         ),
//         const SizedBox(height: 16),
//         // STEP 3: Enter Quantity; UOM is read-only and filled from item API.
//         Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Expanded(child: _buildField(type, _commonFields[0])),
//             const SizedBox(width: 12),
//             Expanded(child: _buildField(type, _commonFields[1])),
//           ],
//         ),
//         if (type == SampleType.supplier) ...[
//           const SizedBox(height: 10),
//           Text(
//             'PO Line ID, Receipt Number and Receipt Line ID can be left blank '
//                 'only when the selected PO and item match exactly one receipt line. '
//                 'Otherwise, enter the correct receipt identifiers.',
//             style: TextStyle(
//               fontSize: 12,
//               color: Theme.of(context).colorScheme.onSurfaceVariant,
//             ),
//           ),
//         ],
//         if (otherFields.isNotEmpty) const SizedBox(height: 16),
//         if (otherFields.isNotEmpty)
//           LayoutBuilder(
//             builder: (context, constraints) {
//               final width = constraints.maxWidth >= 550
//                   ? (constraints.maxWidth - 12) / 2
//                   : constraints.maxWidth;
//               return Wrap(
//                 spacing: 12,
//                 runSpacing: 16,
//                 children: otherFields.map((field) => SizedBox(
//                   width: width,
//                   child: type == SampleType.supplier && field.key == 'po_number'
//                       ? _buildPoNumberDropdown()
//                       : _buildField(type, field),
//                 )).toList(),
//               );
//             },
//           ),
//       ],
//     );
//   }
//
//   // =====================================================
//   // BUILD API PAYLOAD
//   // =====================================================
//
//   Map<String, dynamic> _buildPayload(SampleType type) {
//     final organizationId = _selectedOrganizations[type]!.organizationId;
//     final inventoryItemId = _selectedItems[type]!.inventoryItemId!;
//
//     final payload = <String, dynamic>{
//       'sample_type': type.apiValue,
//       // The POST creates a sample; this must be the JSON boolean false.
//       'validate_only': false,
//       'sampler_id': loggedUser!.userId.toString(),
//       'organization_id': organizationId,
//       'inventory_item_id': inventoryItemId,
//       'sample_qty_uom': _selectedItems[type]!.uom!.trim(),
//     };
//
//     for (final field in _fieldsFor(type)) {
//       if (field.key == 'organization_id' ||
//           field.key == 'inventory_item_id' ||
//           field.key == 'sample_qty_uom') continue;
//
//       final text = _controllers[type]![field.key]!.text.trim();
//       if (text.isEmpty) {
//         payload[field.key] = null;
//       } else if (field.numeric) {
//         payload[field.key] = int.parse(text);
//       } else if (field.decimal) {
//         final number = double.parse(text);
//         // JSON will send 1 instead of 1.0 for whole sample quantities.
//         payload[field.key] = number == number.truncateToDouble()
//             ? number.toInt()
//             : number;
//       } else {
//         payload[field.key] = text;
//       }
//     }
//
//     if (type == SampleType.batch) {
//       // Directly use the selected BATCH API record for hidden submit fields.
//       // R means batch_id for BATCH; inventory_item_id is a separate API field.
//       final selected = _selectedItems[type]!;
//       payload['source'] = 'W';
//       payload['batch_id'] = selected.batchId;
//       payload['step_no'] = selected.stepNo;
//       payload['step_id'] = selected.stepId;
//       payload['oprn_id'] = selected.operationId;
//     }
//
//     return payload;
//   }
//
//   // =====================================================
//   // COMMON API CALL
//   // =====================================================
//
//   Future<void> _createSample(SampleType type) async {
//     if (_loading) return;
//
//     final samplerId = loggedUser?.userId.toString().trim() ?? '';
//     if (samplerId.isEmpty || samplerId.toLowerCase() == 'null') {
//       _setError(type, 'Logged-in user ID not found. Please log in again.');
//       return;
//     }
//
//     final formState = _formKeys[type]!.currentState;
//
//     if (formState?.validate() != true) {
//       return;
//     }
//
//     if (type == SampleType.supplier && _selectedPoHeader == null) {
//       _setError(type, 'Please select a PO Number.');
//       return;
//     }
//
//     if (_selectedOrganizations[type]?.organizationId == null) {
//       _setError(type, 'Please select Organization.');
//       return;
//     }
//     if (_selectedItems[type]?.inventoryItemId == null) {
//       _setError(type, 'Please select an Item with a valid Inventory Item ID.');
//       return;
//     }
//     if (type == SampleType.batch) {
//       final batch = _selectedItems[type];
//       if ((batch?.batchId ?? 0) <= 0) {
//         _setError(type, 'Selected batch has no valid Batch ID.');
//         return;
//       }
//       // The W-source BATCH POST requires a valid step and operation record.
//       if ((batch?.stepNo ?? 0) <= 0 ||
//           (batch?.stepId ?? 0) <= 0 ||
//           (batch?.operationId ?? 0) <= 0) {
//         _setError(type, 'Selected batch has missing Step No, Step ID or Operation ID in the item API response.');
//         return;
//       }
//     }
//     final itemUom = _selectedItems[type]?.uom?.trim() ?? '';
//     if (itemUom.isEmpty) {
//       _setError(type, 'Selected item has no UOM in the item API response.');
//       return;
//     }
//     // Avoid sending an outdated or manually supplied UOM.
//     _controllers[type]!['sample_qty_uom']!.text = itemUom;
//
//     FocusScope.of(context).unfocus();
//
//     setState(() {
//       _loading = true;
//       _results.remove(type);
//     });
//
//     try {
//       final uri = Uri.parse(_sampleCreateApiUrl);
//
//       final payload = _buildPayload(type);
//       debugPrint('[OPM-C-52][SAMPLE] POST $uri | type=${type.apiValue}');
//       debugPrint('[OPM-C-52][SAMPLE] payload=${jsonEncode(payload)}');
//
//       final response = await http
//           .post(
//         uri,
//         headers: const {
//           'Content-Type': 'application/json',
//           'Accept': 'application/json',
//         },
//         body: jsonEncode(payload),
//       )
//           .timeout(const Duration(seconds: 60));
//
//       final responseText = utf8.decode(response.bodyBytes).trim();
//       debugPrint('[OPM-C-52][SAMPLE] HTTP ${response.statusCode} '
//           '| response=${responseText.length > 1500 ? responseText.substring(0, 1500) : responseText}');
//       Map<String, dynamic> data = {};
//
//       try {
//         final decoded = jsonDecode(responseText);
//
//         if (decoded is Map) {
//           data = Map<String, dynamic>.from(decoded);
//         }
//       } catch (_) {
//         // Invalid JSON response is handled as failure.
//       }
//
//       final statusCode = int.tryParse(
//         '${data['status_code'] ?? response.statusCode}',
//       ) ??
//           response.statusCode;
//
//       final status =
//       '${data['status'] ?? ''}'.trim().toUpperCase();
//       final returnStatus =
//       '${data['return_status'] ?? ''}'.trim().toUpperCase();
//       final sampleCreated =
//       '${data['sample_created'] ?? ''}'.trim().toUpperCase();
//
//       String clean(dynamic value) {
//         if (value == null) return '';
//
//         final text = value.toString().trim();
//
//         if (text.toLowerCase() == 'null') {
//           return '';
//         }
//
//         return text;
//       }
//
//       final errorMessage = clean(data['error_message']);
//       final hasSampleIdentity = clean(data['sample_id']).isNotEmpty &&
//           clean(data['sample_no']).isNotEmpty;
//       final rawPreview = responseText.length > 250
//           ? responseText.substring(0, 250)
//           : responseText;
//       final apiFallback = rawPreview.isEmpty
//           ? 'API Error: HTTP ${response.statusCode}'
//           : 'API Error: HTTP ${response.statusCode} - $rawPreview';
//
//       final success =
//           response.statusCode >= 200 &&
//               response.statusCode < 300 &&
//               statusCode >= 200 &&
//               statusCode < 300 &&
//               data.isNotEmpty &&
//               status != 'E' &&
//               status != 'ERROR' &&
//               returnStatus != 'E' &&
//               returnStatus != 'ERROR' &&
//               sampleCreated != 'N' &&
//               errorMessage.isEmpty &&
//               hasSampleIdentity;
//
//       final message = success
//           ? (clean(data['message']).isNotEmpty
//           ? clean(data['message'])
//           : 'Sample created successfully')
//           : (errorMessage.isNotEmpty
//           ? errorMessage
//           : (clean(data['message']).isNotEmpty &&
//           clean(data['message']).toLowerCase() != 'success'
//           ? clean(data['message'])
//           : (!hasSampleIdentity &&
//           response.statusCode >= 200 &&
//           response.statusCode < 300
//           ? 'API did not return a valid Sample ID and Sample No.'
//           : apiFallback)));
//
//       if (!mounted) return;
//
//       setState(() {
//         _results[type] = {
//           'success': success,
//           'message': message,
//           'sample_no': data['sample_no'],
//         };
//       });
//
//       if (success) {
//         // Show both Sample ID and Sample No in the success dialog.
//         await _showSampleIdDialog(
//           sampleId: data['sample_id'],
//           sampleNo: data['sample_no'],
//         );
//       } else {
//         ScaffoldMessenger.of(context)
//           ..hideCurrentSnackBar()
//           ..showSnackBar(
//             SnackBar(
//               content: Text(message),
//               backgroundColor: Colors.red.shade700,
//               behavior: SnackBarBehavior.floating,
//             ),
//           );
//       }
//     } on TimeoutException {
//       _setError(
//         type,
//         'API request timed out',
//       );
//     } catch (e) {
//       _setError(
//         type,
//         'API request failed: $e',
//       );
//     } finally {
//       if (mounted) {
//         setState(() {
//           _loading = false;
//         });
//       }
//     }
//   }
//
//   // =====================================================
//   // SUCCESS ALERT: SAMPLE ID AND SAMPLE NO
//   // =====================================================
//
//   Future<void> _showSampleIdDialog({
//     required dynamic sampleId,
//     required dynamic sampleNo,
//   }) async {
//     if (!mounted) return;
//
//     final colors = Theme.of(context).colorScheme;
//     final idText = sampleId?.toString().trim() ?? '';
//     final noText = sampleNo?.toString().trim() ?? '';
//
//     await showDialog<void>(
//       context: context,
//       builder: (dialogContext) => AlertDialog(
//         title: const Row(
//           children: [
//             Icon(Icons.check_circle, color: Colors.green),
//             SizedBox(width: 10),
//             Expanded(child: Text('Sample Created Successfully')),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // const Text('Sample ID'),
//             // const SizedBox(height: 8),
//             // SelectableText(
//             //   idText.isEmpty ? '-' : idText,
//             //   style: TextStyle(
//             //     color: colors.primary,
//             //     fontSize: 25,
//             //     fontWeight: FontWeight.bold,
//             //   ),
//             // ),
//             // const SizedBox(height: 16),
//             const Text('Sample No : '),
//             const SizedBox(height: 8),
//             SelectableText(
//               noText.isEmpty ? '-' : noText,
//               style: TextStyle(
//                 color: colors.primary,
//                 fontSize: 25,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           FilledButton(
//             onPressed: () => Navigator.of(dialogContext).pop(),
//             child: const Text('OK'),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // =====================================================
//   // ERROR HANDLING
//   // =====================================================
//
//   void _setError(
//       SampleType type,
//       String message,
//       ) {
//     if (!mounted) return;
//
//     setState(() {
//       _results[type] = {
//         'success': false,
//         'message': message,
//       };
//     });
//
//     ScaffoldMessenger.of(context)
//       ..hideCurrentSnackBar()
//       ..showSnackBar(
//         SnackBar(
//           content: Text(message),
//           backgroundColor: Colors.red.shade700,
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//   }
//
//   // =====================================================
//   // API RESULT
//   // ONLY SAMPLE NO, NO SAMPLE ID
//   // =====================================================
//
//   Widget _buildResult(SampleType type) {
//     final result = _results[type];
//
//     if (result == null) {
//       return const SizedBox.shrink();
//     }
//
//     final colors = Theme.of(context).colorScheme;
//     final success = result['success'] == true;
//
//     final color = success
//         ? Colors.green.shade700
//         : colors.error;
//
//     final sampleNo = result['sample_no'];
//
//     return Container(
//       width: double.infinity,
//       margin: const EdgeInsets.only(top: 18),
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: color.withValues(alpha: 0.07),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(
//           color: color.withValues(alpha: 0.3),
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Icon(
//                 success
//                     ? Icons.check_circle_outline
//                     : Icons.error_outline,
//                 color: color,
//                 size: 21,
//               ),
//
//               const SizedBox(width: 9),
//
//               Expanded(
//                 child: Text(
//                   '${result['message']}',
//                   style: TextStyle(
//                     color: colors.onSurface,
//                     fontWeight: FontWeight.w500,
//                     fontSize: 13,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//
//           if (success && sampleNo != null) ...[
//             const SizedBox(height: 10),
//
//             Text(
//               'Sample No: $sampleNo',
//               style: TextStyle(
//                 color: colors.onSurface,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }
//
//   // =====================================================
//   // CREATE SAMPLE BUTTON
//   // CLEAR BUTTON REMOVED
//   // =====================================================
//
//   Widget _buildActions(SampleType type) {
//     return SizedBox(
//       width: double.infinity,
//       child: FilledButton.icon(
//         onPressed: _loading
//             ? null
//             : () => _createSample(type),
//
//         icon: _loading
//             ? const SizedBox(
//           width: 18,
//           height: 18,
//           child: CircularProgressIndicator(
//             strokeWidth: 2,
//           ),
//         )
//             : const Icon(
//           Icons.save_outlined,
//           size: 19,
//         ),
//
//         label: Text(
//           _loading
//               ? 'Creating Sample...'
//               : 'Create Sample',
//         ),
//
//         style: FilledButton.styleFrom(
//           minimumSize: const Size.fromHeight(48),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//         ),
//       ),
//     );
//   }
//
//   // =====================================================
//   // INDIVIDUAL TAB FORM
//   // =====================================================
//
//   Widget _buildForm(SampleType type) {
//     return SingleChildScrollView(
//       key: PageStorageKey(type.apiValue),
//       padding: const EdgeInsets.fromLTRB(
//         14,
//         18,
//         14,
//         28,
//       ),
//       child: Center(
//         child: ConstrainedBox(
//           constraints: const BoxConstraints(
//             maxWidth: 950,
//           ),
//           child: Form(
//             key: _formKeys[type],
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Fields start directly below tabs.
//                 _buildFields(type),
//
//                 const SizedBox(height: 25),
//
//                 // Only Create Sample button.
//                 _buildActions(type),
//
//                 // Only message and Sample No.
//                 _buildResult(type),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   // =====================================================
//   // MAIN UI
//   // =====================================================
//
//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//
//       backgroundColor: colors.surface,
//
//       appBar: CommonAppBar(
//         appBartitle: "opm52${widget.fromName}",
//       ),
//
//       body: SafeArea(
//         child: Center(
//           child: ConstrainedBox(
//             constraints: const BoxConstraints(
//               maxWidth: 1000,
//             ),
//             child: Column(
//               children: [
//                 // ===================================
//                 // PAGE HEADER
//                 // ===================================
//
//
//
//                 // ===================================
//                 // THREE EQUAL WIDTH TABS
//                 // ===================================
//
//                 TabBar(
//                   controller: _tabController,
//
//                   isScrollable: false,
//
//                   indicatorSize: TabBarIndicatorSize.tab,
//                   indicatorColor: colors.primary,
//                   indicatorWeight: 3,
//
//                   indicatorPadding:
//                   const EdgeInsets.symmetric(
//                     horizontal: 3,
//                   ),
//
//                   dividerColor: colors.outlineVariant,
//
//                   labelColor: colors.primary,
//
//                   unselectedLabelColor:
//                   colors.onSurfaceVariant,
//
//                   labelStyle: const TextStyle(
//                     fontSize: 13,
//                     fontWeight: FontWeight.w600,
//                   ),
//
//                   unselectedLabelStyle: const TextStyle(
//                     fontSize: 13,
//                     fontWeight: FontWeight.w400,
//                   ),
//
//                   labelPadding: EdgeInsets.zero,
//
//                   tabs: const [
//                     Tab(
//                       text: 'Inventory / PSI',
//                     ),
//                     Tab(
//                       text: 'Batch',
//                     ),
//                     Tab(
//                       text: 'Supplier',
//                     ),
//                   ],
//                 ),
//
//                 // ===================================
//                 // TAB BAR VIEW
//                 // ===================================
//
//                 Expanded(
//                   child: TabBarView(
//                     controller: _tabController,
//                     physics: const NeverScrollableScrollPhysics(),
//                     children: [
//                       _buildForm(
//                         SampleType.inventory,
//                       ),
//
//                       _buildForm(
//                         SampleType.batch,
//                       ),
//
//                       _buildForm(
//                         SampleType.supplier,
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }




import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';



enum SampleType {
  inventory,
  batch,
  supplier,
}

extension SampleTypeExtension on SampleType {
  String get apiValue => switch (this) {
    SampleType.inventory => 'INVENTORY',
    SampleType.batch => 'BATCH',
    SampleType.supplier => 'SUPPLIER',
  };

  String get itemListApiType => apiValue;
}

// =====================================================
// FORM FIELD MODEL
// =====================================================

class _SampleField {
  const _SampleField(
      this.key,
      this.label, {
        this.numeric = false,
        this.decimal = false,
        this.required = true,
      });

  final String key;
  final String label;
  final bool numeric;
  final bool decimal;
  final bool required;
}

// Organization list comes from quality_management/org_management.
// API data: D = dropdown label, R = organization_id.
class _OpmC52Organization {
  const _OpmC52Organization({
    required this.organizationId,
    required this.description,
  });

  final int organizationId;
  final String description;

  factory _OpmC52Organization.fromJson(Map<dynamic, dynamic> json) {
    return _OpmC52Organization(
      organizationId: int.tryParse('${json['R'] ?? ''}') ?? 0,
      description: (json['D'] ?? '').toString().trim(),
    );
  }

  @override
  String toString() => description;
}

// item_management uses different meanings for R depending on p_type:
// INVENTORY: R = inventory_item_id, D = item_code
// BATCH:     R = batch_id,         D = batch_no
// BATCH also returns inventory_item_id, step/operation information separately.
class _OpmC52Item {
  const _OpmC52Item({
    required this.itemCode,
    required this.itemName,
    this.inventoryItemId,
    this.uom,
    this.batchId,
    this.batchNo,
    this.stepId,
    this.stepNo,
    this.operationId,
    this.operationName,
  });

  final String itemCode;
  final String itemName;
  final int? inventoryItemId;
  final String? uom;
  final int? batchId;
  final String? batchNo;
  final int? stepId;
  final int? stepNo;
  final int? operationId;
  final String? operationName;

  String get displayText {
    final itemText = itemName.isEmpty ? itemCode : '$itemCode — $itemName';
    if (batchId != null) {
      final stepText = stepNo == null ? '' : ' • Step $stepNo';
      return '${batchNo ?? ''} — $itemText$stepText';
    }
    return '$itemText${uom?.isNotEmpty == true ? ' ($uom)' : ''}';
  }

  String get batchDetailsText {
    final stepText = stepNo == null ? '' : ' • Step $stepNo';
    final operationText = operationName?.isNotEmpty == true
        ? ' • $operationName'
        : '';
    return '$itemCode — $itemName$stepText$operationText';
  }

  factory _OpmC52Item.fromJson(
      Map<dynamic, dynamic> json, {
        required SampleType type,
      }) {
    final values = <String, dynamic>{};
    json.forEach((key, value) => values[key.toString().toLowerCase()] = value);

    String read(List<String> keys) {
      for (final key in keys) {
        final value = values[key.toLowerCase()];
        if (value != null &&
            value.toString().trim().isNotEmpty &&
            value.toString().trim().toLowerCase() != 'null') {
          return value.toString().trim();
        }
      }
      return '';
    }

    final isBatch = type == SampleType.batch;
    return _OpmC52Item(
      itemCode: read(const ['item_code', 'itemcode', 'code', 'd']),
      itemName: read(const ['item_name', 'itemname', 'description']),
      // Never use R as inventory_item_id for BATCH: R is batch_id there.
      inventoryItemId: int.tryParse(isBatch
          ? read(const ['inventory_item_id'])
          : read(const ['inventory_item_id', 'inventoryitemid', 'item_id', 'r'])),
      uom: read(const [
        'uom', 'uom_code', 'item_uom', 'primary_uom_code',
        'primary_uom', 'unit_of_measure',
      ]),
      batchId: isBatch ? int.tryParse(read(const ['r', 'batch_id'])) : null,
      batchNo: isBatch ? read(const ['d', 'batch_no']) : null,
      stepId: isBatch ? int.tryParse(read(const ['step_id'])) : null,
      stepNo: isBatch ? int.tryParse(read(const ['step_no'])) : null,
      operationId: isBatch ? int.tryParse(read(const ['oprn_id'])) : null,
      operationName: isBatch ? read(const ['operation_name', 'oprn_no']) : null,
    );
  }
}

// =====================================================
// SUPPLIER PO MODEL (item_management?p_type=SUPPLIER)
// =====================================================

class _OpmC52PoHeader {
  const _OpmC52PoHeader({required this.poNumber});

  final String poNumber;

  factory _OpmC52PoHeader.fromJson(Map<dynamic, dynamic> json) {
    final fields = <String, dynamic>{};
    json.forEach((key, value) => fields[key.toString().toLowerCase()] = value);
    return _OpmC52PoHeader(
      poNumber: (fields['po_number'] ?? fields['r'] ?? fields['d'] ?? '')
          .toString().trim(),
    );
  }

  @override
  String toString() => poNumber;
}

// A receipt choice identifies a specific shipment line, not just a receipt number.
class _OpmC52Receipt {
  const _OpmC52Receipt({
    required this.organizationId,
    required this.inventoryItemId,
    required this.poNumber,
    required this.poLineId,
    required this.poLineNumber,
    required this.receiptNumber,
    required this.receiptLineId,
  });

  final int organizationId;
  final int inventoryItemId;
  final String poNumber;
  final int poLineId;
  final String poLineNumber;
  final String receiptNumber;
  final int receiptLineId;

  factory _OpmC52Receipt.fromJson(Map<dynamic, dynamic> json) {
    final fields = <String, dynamic>{};
    json.forEach((key, value) => fields[key.toString().toLowerCase()] = value);
    String read(String key) => (fields[key] ?? '').toString().trim();
    int id(String key) => int.tryParse(read(key)) ?? 0;
    return _OpmC52Receipt(
      organizationId: id('organization_id'),
      inventoryItemId: id('inventory_item_id'),
      poNumber: read('po_number'),
      poLineId: id('po_line_id'),
      poLineNumber: read('po_line_number'),
      receiptNumber: read('receipt_number'),
      receiptLineId: id('receipt_line_id'),
    );
  }

  bool matches(int orgId, String po, int itemId) =>
      organizationId == orgId && inventoryItemId == itemId &&
          poNumber == po && poLineId > 0 && receiptLineId > 0 &&
          receiptNumber.isNotEmpty && receiptNumber.toLowerCase() != 'null';

  @override
  String toString() => '$receiptNumber — PO Line $poLineNumber (Receipt line $receiptLineId)';
}

// =====================================================
// MAIN SCREEN
// =====================================================

class OpmC52Screen extends StatefulWidget {
  const OpmC52Screen({
    super.key,
    required this.fromName,
  });

  static const String routeName = "OPM-C-52-SCREEN";
  static const String routePath = "/OPM-C-52-SCREEN";

  final String fromName;

  @override
  State<OpmC52Screen> createState() =>
      _OpmC52ScreenState();
}

class _OpmC52ScreenState extends State<OpmC52Screen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  late final UserInfoModel? loggedUser;

  // Sample POST uses the existing deployed endpoint.
  static const String _sampleCreateApiUrl =
      'https://e501.sihirbox.com:8071/ords/rpro/quality_management/quality_management';

  // Organization list is fetched from the requested GET endpoint.
  static const String _organizationApiUrl =
      'https://e501.sihirbox.com:8071/ords/rpro/quality_management/org_management';

  // Item/PO API: p_organization_id, p_type and optional p_po_number.
  static const String _itemApiUrl =
      'https://e501.sihirbox.com:8071/ords/rpro/quality_management/item_management';

  bool _loading = false;

  // =====================================================
  // COMMON FIELDS
  // =====================================================

  static const List<_SampleField> _commonFields = [
    _SampleField(
      'sample_qty',
      'Sample Quantity',
      decimal: true,
    ),
    _SampleField(
      'sample_qty_uom',
      'Sample Quantity UOM', // Auto-filled from selected item.
    ),
    _SampleField(
      'inventory_item_id',
      'Inventory Item ID',
      numeric: true,
    ),
    _SampleField(
      'organization_id',
      'Organization ID',
      numeric: true,
    ),
  ];

  // =====================================================
  // BATCH FIELDS
  // =====================================================

  static const List<_SampleField> _batchFields = [
    // Source is hidden and always sent as W for BATCH sample creation.
    _SampleField(
      'source',
      'Source (Optional)',
      required: false,
    ),
    _SampleField(
      'batch_id',
      'Batch ID',
      numeric: true,
    ),
    _SampleField(
      'step_no',
      'Step No',
      numeric: true,
      required: false,
    ),
    _SampleField(
      'step_id',
      'Step ID',
      numeric: true,
      required: false,
    ),
    _SampleField(
      'oprn_id',
      'Operation ID',
      numeric: true,
      required: false,
    ),
  ];

  // =====================================================
  // SUPPLIER FIELDS
  // =====================================================

  static const List<_SampleField> _supplierFields = [
    _SampleField(
      'po_number',
      'PO Number',
    ),
    _SampleField(
      'po_line_id',
      'PO Line ID (Optional if unique)',
      numeric: true,
      required: false,
    ),
    _SampleField(
      'receipt_number',
      'Receipt Number (Optional if unique)',
      required: false,
    ),
    _SampleField(
      'receipt_line_id',
      'Receipt Line ID (Optional if unique)',
      numeric: true,
      required: false,
    ),
  ];

  late final Map<
      SampleType,
      Map<String, TextEditingController>> _controllers;

  late final Map<SampleType, GlobalKey<FormState>>
  _formKeys;

  final Map<SampleType, Map<String, dynamic>> _results = {};

  // Each tab receives its own organization list from org_management?p_type=...
  late final Map<SampleType, _OpmC52Organization?> _selectedOrganizations;
  late final Map<SampleType, List<_OpmC52Organization>> _organizationsByType;
  late final Map<SampleType, bool> _organizationLoading;
  late final Map<SampleType, String?> _organizationErrors;
  late final Map<SampleType, int> _organizationRequestVersion;
  late final Map<SampleType, List<_OpmC52Item>> _itemLists;
  late final Map<SampleType, _OpmC52Item?> _selectedItems;
  late final Map<SampleType, bool> _itemLoading;
  late final Map<SampleType, String?> _itemErrors;
  late final Map<SampleType, int> _itemRequestVersion;

  // Supplier tab PO list is loaded automatically after organization selection.
  List<_OpmC52PoHeader> _poHeaderList = [];
  _OpmC52PoHeader? _selectedPoHeader;
  bool _poHeaderLoading = false;
  String? _poHeaderError;
  int _poRequestVersion = 0;

  List<_OpmC52Receipt> _receiptList = [];
  _OpmC52Receipt? _selectedReceipt;
  bool _receiptLoading = false;
  String? _receiptError;
  int _receiptRequestVersion = 0;

  // Call inside setState when organization, PO or item changes.
  void _resetReceipts() {
    _receiptRequestVersion++;
    _receiptList = [];
    _selectedReceipt = null;
    _receiptLoading = false;
    _receiptError = null;
    _fillReceiptControllers(null);
  }

  void _fillReceiptControllers(_OpmC52Receipt? receipt) {
    final fields = _controllers[SampleType.supplier]!;
    fields['po_line_id']!.text = receipt?.poLineId.toString() ?? '';
    fields['receipt_number']!.text = receipt?.receiptNumber ?? '';
    fields['receipt_line_id']!.text = receipt?.receiptLineId.toString() ?? '';
  }

  bool get _hasValidReceipt {
    final receipt = _selectedReceipt;
    final type = SampleType.supplier;
    final orgId = _selectedOrganizations[type]?.organizationId;
    final itemId = _selectedItems[type]?.inventoryItemId;
    final po = _selectedPoHeader?.poNumber;
    return !_receiptLoading && receipt != null &&
        orgId != null && itemId != null && po != null &&
        _receiptList.contains(receipt) && receipt.matches(orgId, po, itemId);
  }

  Future<void> _loadSupplierReceipts() async {
    if (!mounted || _loading) return;
    const type = SampleType.supplier;
    final orgId = _selectedOrganizations[type]?.organizationId;
    final itemId = _selectedItems[type]?.inventoryItemId;
    final po = _selectedPoHeader?.poNumber;
    if (orgId == null || itemId == null || po == null) return;

    setState(() {
      _resetReceipts();
      _receiptLoading = true;
      _results.remove(type);
    });
    final request = _receiptRequestVersion;
    bool isCurrent() => mounted && request == _receiptRequestVersion &&
        _selectedOrganizations[type]?.organizationId == orgId &&
        _selectedItems[type]?.inventoryItemId == itemId &&
        _selectedPoHeader?.poNumber == po;

    final uri = Uri.parse(_itemApiUrl).replace(queryParameters: {
      'p_type': 'RECEIPT',
      'p_organization_id': orgId.toString(),
      'p_po_number': po,
      'p_inventory_item_id': itemId.toString(),
    });
    try {
      debugPrint('[OPM-C-52][RECEIPT] GET $uri');
      final response = await http.get(uri, headers: const {
        'Accept': 'application/json',
        'Cache-Control': 'no-cache',
        'Pragma': 'no-cache',
      }).timeout(const Duration(seconds: 30));
      if (!isCurrent()) return;
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Invalid receipt response');
      }
      if (response.statusCode < 200 || response.statusCode >= 300 ||
          int.tryParse('${decoded['status_code']}') != 200) {
        throw Exception(decoded['error_message'] ?? decoded['message'] ??
            'Receipt API failed (HTTP ${response.statusCode})');
      }
      final raw = decoded['data'];
      if (raw is! List) throw const FormatException('Receipt data is missing');
      final byLine = <int, _OpmC52Receipt>{};
      for (final row in raw) {
        if (row is! Map) throw const FormatException('Invalid receipt record');
        final receipt = _OpmC52Receipt.fromJson(row);
        if (!receipt.matches(orgId, po, itemId)) {
          throw const FormatException('Receipt record does not match selected PO/item');
        }
        final old = byLine[receipt.receiptLineId];
        if (old != null && (old.poLineId != receipt.poLineId ||
            old.receiptNumber != receipt.receiptNumber)) {
          throw const FormatException('Conflicting receipt records');
        }
        byLine[receipt.receiptLineId] = receipt;
      }
      final receipts = byLine.values.toList();
      if (!isCurrent()) return;
      setState(() {
        _receiptList = receipts;
        _receiptError = receipts.isEmpty ? 'No eligible receipts found.' : null;
        if (receipts.length == 1) {
          _selectedReceipt = receipts.single;
          _fillReceiptControllers(_selectedReceipt);
        }
      });
    } catch (error) {
      if (!isCurrent()) return;
      setState(() {
        _receiptList = [];
        _selectedReceipt = null;
        _fillReceiptControllers(null);
        _receiptError = error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (isCurrent()) setState(() => _receiptLoading = false);
    }
  }

  Widget _buildReceiptDropdown() {
    const type = SampleType.supplier;
    final hasItem = _selectedItems[type]?.inventoryItemId != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KeyedSubtree(
          key: ValueKey('supplier_receipt_$_receiptRequestVersion'),
          child: CustomDropdownSearch<_OpmC52Receipt>(
            hintText: !hasItem ? 'Select Item First' :
            _receiptLoading ? 'Loading Receipts...' : 'Select Receipt Number',
            value: _selectedReceipt,
            enabled: !_loading && hasItem && !_receiptLoading && _receiptList.isNotEmpty,
            items: _receiptList,
            onChanged: (value) {
              if (_loading || _receiptLoading ||
                  (value != null && !_receiptList.contains(value))) return;
              setState(() {
                _selectedReceipt = value;
                _fillReceiptControllers(value);
                _results.remove(type);
              });
            },
            validator: (_) => _hasValidReceipt ? null : 'Please Select Receipt',
          ),
        ),
        if (_receiptLoading)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: LinearProgressIndicator(minHeight: 2),
          ),
        if (_receiptError != null && !_receiptLoading)
          Row(children: [
            Expanded(child: Text(_receiptError!, style: TextStyle(
              fontSize: 12, color: Theme.of(context).colorScheme.error,
            ))),
            IconButton(
              tooltip: 'Retry loading receipts',
              onPressed: _loading || !hasItem ? null : () => _loadSupplierReceipts(),
              icon: const Icon(Icons.refresh),
            ),
          ]),
      ],
    );
  }


  // =====================================================
  // GET FIELDS BASED ON SELECTED SAMPLE TYPE
  // =====================================================

  List<_SampleField> _fieldsFor(SampleType type) {
    return switch (type) {
      SampleType.inventory => _commonFields,
      SampleType.batch => [
        ..._commonFields,
        ..._batchFields,
      ],
      SampleType.supplier => [
        ..._commonFields,
        ..._supplierFields,
      ],
    };
  }

  // =====================================================
  // INIT STATE
  // =====================================================

  @override
  void initState() {
    super.initState();

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel;

    _tabController = TabController(
      length: SampleType.values.length,
      vsync: this,
    );

    // Independent form data for each tab.
    _controllers = {
      for (final type in SampleType.values)
        type: {
          for (final field in _fieldsFor(type))
            field.key: TextEditingController(),
        },
    };

    _formKeys = {
      for (final type in SampleType.values)
        type: GlobalKey<FormState>(),
    };

    _selectedOrganizations = {for (final type in SampleType.values) type: null};
    _organizationsByType = {
      for (final type in SampleType.values) type: <_OpmC52Organization>[],
    };
    _organizationLoading = {for (final type in SampleType.values) type: false};
    _organizationErrors = {for (final type in SampleType.values) type: null};
    _organizationRequestVersion = {for (final type in SampleType.values) type: 0};
    _itemLists = {for (final type in SampleType.values) type: <_OpmC52Item>[]};
    _selectedItems = {for (final type in SampleType.values) type: null};
    _itemLoading = {for (final type in SampleType.values) type: false};
    _itemErrors = {for (final type in SampleType.values) type: null};
    _itemRequestVersion = {for (final type in SampleType.values) type: 0};

    // Fetch each tab independently so switching tabs requires no extra button.
    for (final type in SampleType.values) {
      _loadOrganizations(type);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();

    for (final group in _controllers.values) {
      for (final controller in group.values) {
        controller.dispose();
      }
    }

    super.dispose();
  }

  // =====================================================
  // VALIDATION
  // =====================================================

  String? _validate(
      String? value,
      _SampleField field,
      ) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return field.required
          ? 'This field is required'
          : null;
    }

    if (field.numeric) {
      final number = int.tryParse(text);

      if (number == null || number <= 0) {
        return 'Enter a valid ID';
      }
    }

    if (field.decimal) {
      final number = double.tryParse(text);

      if (number == null ||
          !number.isFinite ||
          number <= 0) {
        return 'Enter a valid quantity';
      }
    }

    return null;
  }

  // =====================================================
  // TEXT FIELD
  // =====================================================

  // Input hint remains; separate label above the field is removed.
  Widget _buildField(
      SampleType type,
      _SampleField field,
      ) {
    final colors = Theme.of(context).colorScheme;

    final bool isQuantity = field.key == 'sample_qty';
    final bool isUom = field.key == 'sample_qty_uom';
    final bool isBatchIdField = type == SampleType.batch &&
        const {'batch_id', 'step_no', 'step_id', 'oprn_id'}.contains(field.key);
    final bool hasItem = _selectedItems[type] != null;

    return TextFormField(
      controller: _controllers[type]![field.key],
      enabled: !_loading && (!isQuantity || hasItem),
      readOnly: isUom || isBatchIdField, // From the selected API record.
      validator: (value) {
        if (isUom && (value?.trim().isEmpty ?? true)) {
          return 'UOM unavailable for selected item';
        }
        return _validate(value, field);
      },
      keyboardType: field.numeric || field.decimal
          ? TextInputType.numberWithOptions(
        decimal: field.decimal,
      )
          : TextInputType.text,
      textInputAction: TextInputAction.next,
      style: TextStyle(
        fontSize: 13,
        color: colors.onSurface,
      ),
      cursorColor: colors.primary,
      decoration: InputDecoration(
        hintText: isUom && !hasItem
            ? 'UOM (select item first)'
            : field.label,
        suffixIcon: isUom || isBatchIdField
            ? const Icon(Icons.lock_outline, size: 18)
            : null,
        hintStyle: TextStyle(
          color: colors.onSurfaceVariant,
          fontSize: 13,
        ),
        filled: true,
        fillColor: colors.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(
            color: colors.outlineVariant,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(
            color: colors.primary,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(
            color: colors.error,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(
            color: colors.error,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  // =====================================================
  // TAB-WISE ORGANIZATION LIST - GET /quality_management/org_management
  // p_type=INVENTORY / BATCH / SUPPLIER
  // =====================================================

  Future<void> _loadOrganizations(SampleType type) async {
    if (!mounted) return;

    final requestVersion = (_organizationRequestVersion[type] ?? 0) + 1;
    _organizationRequestVersion[type] = requestVersion;
    setState(() {
      _organizationLoading[type] = true;
      _organizationErrors[type] = null;
    });

    bool isCurrent() => mounted &&
        _organizationRequestVersion[type] == requestVersion;

    final uri = Uri.parse(_organizationApiUrl).replace(
      queryParameters: {'p_type': type.apiValue},
    );
    debugPrint('[OPM-C-52][ORG] GET $uri');

    try {
      final response = await http.get(
        uri,
        headers: const {
          'Accept': 'application/json',
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
        },
      ).timeout(const Duration(seconds: 30));

      if (!isCurrent()) return;
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          'Organization API failed (HTTP ${response.statusCode}).',
        );
      }

      final body = utf8.decode(response.bodyBytes).trim();
      if (body.isEmpty) {
        throw Exception('Organization API returned an empty response.');
      }

      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid organization API response format.');
      }

      final statusCode = int.tryParse('${decoded['status_code'] ?? ''}');
      if (statusCode != 200) {
        throw Exception(
          (decoded['error_message'] ?? decoded['message'] ??
              'Unable to load organizations.').toString(),
        );
      }

      final rawData = decoded['data'];
      if (rawData is! List) {
        throw Exception('Organization data array was not found.');
      }

      final organizations = rawData
          .whereType<Map>()
          .map(_OpmC52Organization.fromJson)
          .where((org) => org.organizationId > 0 && org.description.isNotEmpty)
          .toList();

      if (rawData.isNotEmpty && organizations.isEmpty) {
        throw Exception('Organization D/R fields could not be parsed.');
      }

      debugPrint('[OPM-C-52][ORG] type=${type.apiValue} '
          'count=${decoded['count']}, parsed=${organizations.length}');

      if (!isCurrent()) return;
      setState(() {
        _organizationsByType[type] = organizations;
        _organizationErrors[type] = organizations.isEmpty
            ? 'No organizations found for ${type.apiValue}.'
            : null;
      });
    } catch (error) {
      if (!isCurrent()) return;
      debugPrint('[OPM-C-52][ORG] type=${type.apiValue} ERROR: $error');
      setState(() {
        _organizationErrors[type] =
            error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (isCurrent()) {
        setState(() => _organizationLoading[type] = false);
      }
    }
  }

  Widget _buildOrganizationDropdown(SampleType type) {
    final organizations = _organizationsByType[type] ?? [];
    final isLoading = _organizationLoading[type] ?? false;
    final error = _organizationErrors[type];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomDropdownSearch<_OpmC52Organization>(
          hintText: isLoading ? 'Loading Orgs...' : 'Select Org',
          value: _selectedOrganizations[type],
          enabled: !_loading && !isLoading && organizations.isNotEmpty,
          items: organizations,
          onChanged: (value) => _onOrganizationChanged(type, value),
          validator: (value) =>
          value == null ? 'Please Select Organization' : null,
        ),
        if (isLoading)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: LinearProgressIndicator(minHeight: 2),
          ),
        if (error != null && !isLoading)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    error,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Retry loading ${type.apiValue} organizations',
                  icon: const Icon(Icons.refresh, size: 19),
                  onPressed: () => _loadOrganizations(type),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // One organization change invalidates its previously selected item.
  Future<void> _onOrganizationChanged(
      SampleType type,
      _OpmC52Organization? value,
      ) async {
    if (_loading) return;

    final request = (_itemRequestVersion[type] ?? 0) + 1;
    _itemRequestVersion[type] = request;
    // Invalidate any in-flight Supplier PO request before changing org.
    if (type == SampleType.supplier) _poRequestVersion++;

    setState(() {
      _selectedOrganizations[type] = value;
      _controllers[type]!['organization_id']!.text =
          value?.organizationId?.toString() ?? '';
      _controllers[type]!['inventory_item_id']!.clear();
      _controllers[type]!['sample_qty_uom']!.clear();
      _controllers[type]!['sample_qty']!.clear();
      // Batch selection belongs to the previous organization: reset all IDs.
      if (type == SampleType.batch) {
        for (final key in const ['batch_id', 'step_no', 'step_id', 'oprn_id']) {
          _controllers[type]![key]!.clear();
        }
      }
      _selectedItems[type] = null;
      _itemLists[type] = [];
      _itemErrors[type] = null;
      _itemLoading[type] = false;
      if (type == SampleType.supplier) {
        _resetReceipts();
        // Changing org must also invalidate previously selected PO.
        _poHeaderList = [];
        _selectedPoHeader = null;
        _poHeaderError = null;
        _poHeaderLoading = false;
        _controllers[type]!['po_number']!.clear();
        for (final key in const [
          'po_line_id', 'receipt_number', 'receipt_line_id',
        ]) {
          _controllers[type]![key]!.clear();
        }
      }
      _results.remove(type);
    });

    final organizationId = value?.organizationId;
    if (organizationId == null || organizationId <= 0) return;

    if (type == SampleType.supplier) {
      await _loadPoHeadersForOrganization(organizationId, _poRequestVersion);
    } else {
      await _loadItemsForOrganization(type, organizationId, request);
    }
  }

  // Load the selected organization's items from quality_management/item_management.
  // INVENTORY: R=inventory_item_id; BATCH: R=batch_id (separate inventory_item_id).
  Future<void> _loadItemsForOrganization(
      SampleType type,
      int organizationId,
      int request, {
        String? poNumber,
      }) async {
    if (!mounted || (type == SampleType.supplier &&
        (poNumber == null || poNumber.isEmpty))) return;
    setState(() {
      // Never keep a previous organization or PO's item list visible.
      _itemLists[type] = [];
      _selectedItems[type] = null;
      _itemErrors[type] = null;
      _itemLoading[type] = true;
    });

    final uri = Uri.parse(_itemApiUrl).replace(
      queryParameters: {
        'p_organization_id': organizationId.toString(),
        'p_type': type.itemListApiType,
        if (type == SampleType.supplier && poNumber != null)
          'p_po_number': poNumber,
      },
    );
    debugPrint('[OPM-C-52][ITEM] GET $uri | tab=${type.apiValue}');

    bool isCurrent() => mounted &&
        _itemRequestVersion[type] == request &&
        _selectedOrganizations[type]?.organizationId == organizationId &&
        (type != SampleType.supplier ||
            _selectedPoHeader?.poNumber == poNumber);

    try {
      final response = await http.get(
        uri,
        headers: const {
          'Accept': 'application/json',
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
        },
      ).timeout(const Duration(seconds: 30));

      final responseBody = utf8.decode(response.bodyBytes).trim();
      final responsePreview = responseBody.length > 600
          ? '${responseBody.substring(0, 600)}...'
          : responseBody;
      debugPrint('[OPM-C-52][ITEM] HTTP ${response.statusCode}, '
          'org=$organizationId, body=$responsePreview');

      if (responseBody.isEmpty) {
        throw Exception('Item API returned an empty response (HTTP ${response.statusCode}).');
      }

      // Decode even on an HTTP error so ORDS error_message reaches the UI.
      dynamic decoded;
      try {
        decoded = jsonDecode(responseBody);
      } on FormatException {
        throw Exception('Invalid item API JSON (HTTP ${response.statusCode}).');
      }
      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid item API response format.');
      }

      final statusCode = int.tryParse('${decoded['status_code'] ?? ''}');
      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          statusCode != 200) {
        final apiError = (decoded['error_message'] ?? decoded['message'] ?? '')
            .toString()
            .trim();
        throw Exception(apiError.isNotEmpty
            ? apiError
            : 'Item API failed (HTTP ${response.statusCode}).');
      }

      final rawItems = decoded['data'];
      if (rawItems is! List) {
        throw Exception('Item API data array was not found in response.');
      }

      final declaredCount = int.tryParse('${decoded['count'] ?? ''}');
      if (declaredCount == 0 && rawItems.isNotEmpty) {
        throw Exception('Item API returned count=0 with non-empty data.');
      }

      final items = rawItems
          .whereType<Map>()
          .map((row) => _OpmC52Item.fromJson(row, type: type))
          .where((item) =>
      item.itemCode.isNotEmpty &&
          (item.inventoryItemId ?? 0) > 0 &&
          (type != SampleType.batch ||
              ((item.batchId ?? 0) > 0 &&
                  (item.batchNo?.isNotEmpty ?? false))))
          .toList();

      debugPrint('[OPM-C-52][ITEM] org=$organizationId '
          'API-count=$declaredCount, data-length=${rawItems.length}, '
          'parsed-items=${items.length}');

      if (rawItems.isNotEmpty && items.isEmpty) {
        throw Exception(type == SampleType.batch
            ? 'Batch fields (R, D, inventory_item_id) could not be parsed.'
            : 'Item D/R fields could not be parsed.');
      }

      // Discard responses from an outdated org request or another tab state.
      if (!isCurrent()) {
        debugPrint('[OPM-C-52][ITEM] Ignoring stale response: '
            'requested org=$organizationId');
        return;
      }
      setState(() {
        _itemLists[type] = items;
        _itemErrors[type] = items.isEmpty
            ? (type == SampleType.batch
            ? 'No eligible batches found for this organization.'
            : type == SampleType.supplier
            ? 'No eligible items found for this PO.'
            : 'No matching active items found for this organization.')
            : null;
      });
    } catch (error) {
      debugPrint('[OPM-C-52][ITEM] org=$organizationId ERROR: $error');
      if (!isCurrent()) return;
      setState(() {
        _itemLists[type] = [];
        _selectedItems[type] = null;
        _itemErrors[type] =
            error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (isCurrent()) {
        setState(() => _itemLoading[type] = false);
      }
    }
  }

  // =====================================================
  // SUPPLIER PO NUMBER LIST (GET item_management?p_type=SUPPLIER)
  // =====================================================

  Future<void> _loadPoHeadersForOrganization(
      int organizationId,
      int requestVersion,
      ) async {
    bool isCurrent() => mounted &&
        requestVersion == _poRequestVersion &&
        _selectedOrganizations[SampleType.supplier]?.organizationId ==
            organizationId;

    if (!isCurrent()) return;
    setState(() {
      _poHeaderLoading = true;
      _poHeaderError = null;
      _poHeaderList = [];
      _selectedPoHeader = null;
      _controllers[SampleType.supplier]!['po_number']!.clear();
    });

    try {
      final uri = Uri.parse(_itemApiUrl).replace(
        queryParameters: {
          'p_organization_id': organizationId.toString(),
          'p_type': 'SUPPLIER',
        },
      );
      debugPrint('[OPM-C-52][PO] GET $uri');
      final response = await http.get(
        uri,
        headers: const {
          'Accept': 'application/json',
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
        },
      ).timeout(const Duration(seconds: 30));

      if (!isCurrent()) return;
      final body = utf8.decode(response.bodyBytes).trim();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          'PO list API failed (HTTP ${response.statusCode}): '
              '${body.length > 240 ? body.substring(0, 240) : body}',
        );
      }
      if (body.isEmpty) throw Exception('PO list API returned an empty response.');

      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid PO list response format.');
      }

      final statusCode = int.tryParse('${decoded['status_code'] ?? ''}');
      final returnStatus =
      (decoded['return_status'] ?? '').toString().trim().toUpperCase();
      if (statusCode != 200 ||
          (returnStatus.isNotEmpty && returnStatus != 'S')) {
        throw Exception(
          (decoded['error_message'] ?? decoded['message'] ??
              'Unable to load PO list.')
              .toString(),
        );
      }

      final rawItems = decoded['data'];
      if (rawItems is! List) {
        throw Exception('PO list data array was not found.');
      }

      final poHeaders = rawItems
          .whereType<Map>()
          .map(_OpmC52PoHeader.fromJson)
          .where((po) => po.poNumber.isNotEmpty &&
          po.poNumber.toLowerCase() != 'null')
          .toList(); // Preserve API's descending PO order.

      debugPrint('OPM-C-52 Supplier PO: org=$organizationId, '
          'raw=${rawItems.length}, parsed=${poHeaders.length}');

      if (rawItems.isNotEmpty && poHeaders.isEmpty) {
        throw Exception('PO records found, but D/R could not be parsed.');
      }
      if (!isCurrent()) return;
      setState(() {
        _poHeaderList = poHeaders;
        _poHeaderError = poHeaders.isEmpty
            ? 'No eligible PO found for selected organization.'
            : null;
      });
    } catch (error) {
      if (!isCurrent()) return;
      setState(() {
        _poHeaderList = [];
        _selectedPoHeader = null;
        _controllers[SampleType.supplier]!['po_number']!.clear();
        _poHeaderError = error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (isCurrent()) {
        setState(() => _poHeaderLoading = false);
      }
    }
  }

  Widget _buildPoNumberDropdown() {
    final type = SampleType.supplier;
    final organizationId = _selectedOrganizations[type]?.organizationId;
    final hasOrganization = (organizationId ?? 0) > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        KeyedSubtree(
          key: ValueKey('supplier_po_$organizationId'),
          child: CustomDropdownSearch<_OpmC52PoHeader>(
            hintText: !hasOrganization
                ? 'Select Org First'
                : _poHeaderLoading
                ? 'Loading PO numbers...'
                : 'Select PO Number',
            value: _selectedPoHeader,
            enabled: !_loading &&
                hasOrganization &&
                !_poHeaderLoading &&
                _poHeaderList.isNotEmpty,
            items: _poHeaderList,
            onChanged: (value) async {
              if (_loading || organizationId == null ||
                  _selectedOrganizations[type]?.organizationId != organizationId) return;
              if (value != null && !_poHeaderList.contains(value)) return;
              final request = (_itemRequestVersion[type] ?? 0) + 1;
              _itemRequestVersion[type] = request;
              setState(() {
                _resetReceipts();
                _selectedPoHeader = value;
                _controllers[type]!['po_number']!.text = value?.poNumber ?? '';
                _selectedItems[type] = null;
                _itemLists[type] = [];
                _itemErrors[type] = null;
                _itemLoading[type] = false;
                for (final key in const [
                  'inventory_item_id', 'sample_qty_uom', 'sample_qty',
                  'po_line_id', 'receipt_number', 'receipt_line_id',
                ]) {
                  _controllers[type]![key]!.clear();
                }
                _results.remove(type);
              });
              if (value != null) {
                await _loadItemsForOrganization(type, organizationId, request,
                    poNumber: value.poNumber);
              }
            },
            validator: (_) {
              if (!hasOrganization) return 'Select Organization first';
              if (_selectedPoHeader == null) return 'Please Select PO Number';
              return null;
            },
          ),
        ),
        if (_poHeaderLoading)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 8),
                Flexible(
                  child: Text('Loading PO numbers...',
                      style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
        if (_poHeaderError != null && !_poHeaderLoading)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _poHeaderError!,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
                // if (hasOrganization)
                //   IconButton(
                //     tooltip: 'Retry loading PO numbers',
                //     icon: const Icon(Icons.refresh, size: 19),
                //     onPressed: _loading
                //         ? null
                //         : () {
                //       final newVersion = ++_poRequestVersion;
                //       _loadPoHeadersForOrganization(
                //         organizationId!,
                //         newVersion,
                //       );
                //     },
                //   ),
              ],
            ),
          ),
      ],
    );
  }

  // =====================================================
  // SEARCHABLE ITEM SELECTOR (same dialog flow as OPM-C-51)
  // =====================================================

  Widget _buildItemDropdown(SampleType type) {
    final colors = Theme.of(context).colorScheme;
    final items = _itemLists[type] ?? [];
    final isBatch = type == SampleType.batch;
    final isLoading = _itemLoading[type] ?? false;
    final hasOrganization =
        (_selectedOrganizations[type]?.organizationId ?? 0) > 0;
    final hasPo = type != SampleType.supplier || _selectedPoHeader != null;
    final canSelectItem =
        !_loading && hasOrganization && hasPo && !isLoading && items.isNotEmpty;

    return FormField<_OpmC52Item>(
      key: ValueKey('item_${type.apiValue}_${_selectedOrganizations[type]?.organizationId}_${type == SampleType.supplier ? _selectedPoHeader?.poNumber : ''}'),
      initialValue: _selectedItems[type],
      validator: (_) {
        if (_selectedOrganizations[type] == null) {
          return 'Select Organization first';
        }
        if (!hasPo) return 'Select PO Number first';
        if (_selectedItems[type]?.inventoryItemId == null ||
            (isBatch && _selectedItems[type]?.batchId == null)) {
          return isBatch ? 'Please Select Batch' : 'Please Select Item';
        }
        return null;
      },
      builder: (field) {
        return InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: canSelectItem
              ? () async {
            String searchQuery = '';
            final picked = await showDialog<_OpmC52Item>(
              context: context,
              builder: (dialogContext) => StatefulBuilder(
                builder: (dialogContext, setDialogState) {
                  final query = searchQuery.trim().toLowerCase();
                  final filtered = items
                      .where((item) =>
                      item.displayText.toLowerCase().contains(query))
                      .toList();
                  final dialogHeight =
                  (MediaQuery.of(dialogContext).size.height * 0.4)
                      .clamp(220.0, 340.0)
                      .toDouble();

                  return AlertDialog(
                    title: Text(isBatch ? 'Select Batch' : 'Select Item'),
                    content: SizedBox(
                      width: double.maxFinite,
                      height: dialogHeight,
                      child: Column(
                        children: [
                          TextField(
                            autofocus: true,
                            decoration: InputDecoration(
                              hintText: isBatch
                                  ? 'Search batch no, item or step'
                                  : 'Search item code or name',
                              prefixIcon: const Icon(Icons.search),
                              border: const OutlineInputBorder(),
                            ),
                            onChanged: (v) => setDialogState(
                                  () => searchQuery = v,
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
                                  title: Text(isBatch
                                      ? (item.batchNo ?? '')
                                      : item.itemCode),
                                  subtitle: Text(isBatch
                                      ? item.batchDetailsText
                                      : item.itemName),
                                  trailing: item.uom?.isNotEmpty == true
                                      ? Text(item.uom!)
                                      : null,
                                  onTap: () => Navigator.pop(
                                    dialogContext, item,
                                  ),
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

            if (!mounted || _loading || picked == null) return;
            // Do not apply a result from a dialog opened for an old org.
            final currentItems = _itemLists[type] ?? [];
            if (!currentItems.contains(picked)) return;
            setState(() {
              _selectedItems[type] = picked;
              _controllers[type]!['inventory_item_id']!.text =
                  picked.inventoryItemId.toString();
              if (isBatch) {
                // These belong to the same batch/step record as the selected row.
                final batchFields = <String, int?>{
                  'batch_id': picked.batchId,
                  'step_no': picked.stepNo,
                  'step_id': picked.stepId,
                  'oprn_id': picked.operationId,
                };
                for (final entry in batchFields.entries) {
                  _controllers[type]![entry.key]!.text =
                      entry.value?.toString() ?? '';
                }
              }
              // The item API provides the UOM; users cannot edit it.
              _controllers[type]!['sample_qty_uom']!.text =
                  picked.uom?.trim() ?? '';
              // Item/UOM changes invalidate the previously entered qty.
              _controllers[type]!['sample_qty']!.clear();
              if (type == SampleType.supplier) {
                _resetReceipts();
              }
              _results.remove(type);
            });
            field.didChange(picked);
            if (type == SampleType.supplier) {
              await _loadSupplierReceipts();
            }
          }
              : null,
          child: InputDecorator(
            isEmpty: _selectedItems[type] == null,
            decoration: InputDecoration(
              filled: true,
              fillColor: colors.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 13,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide(color: colors.outlineVariant),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              errorText: field.errorText ?? (isLoading ? null : _itemErrors[type]),
              suffixIcon: isLoading
                  ? const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(
                  width: 17,
                  height: 17,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
                  : Icon(
                hasOrganization
                    ? Icons.arrow_drop_down
                    : Icons.lock_outline,
              ),
            ),
            child: Text(
              _selectedItems[type]?.displayText ??
                  (!hasOrganization
                      ? 'Select Org First'
                      : !hasPo
                      ? 'Select PO Number First'
                      : isLoading
                      ? (isBatch ? 'Loading batches...' : 'Loading items...')
                      : items.isEmpty
                      ? (isBatch ? 'No Batches Available' : 'No Items Available')
                      : (isBatch ? 'Select Batch' : 'Select Item')),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                color: _selectedItems[type] == null
                    ? colors.onSurfaceVariant
                    : colors.onSurface,
              ),
            ),
          ),
        );
      },
    );
  }

  // =====================================================
  // FORM LAYOUT
  // =====================================================

  Widget _buildFields(SampleType type) {
    // Batch IDs / step / operation are supplied by item_management when a
    // batch row is selected. Source is always W when submitting BATCH.
    // Keep controllers and submit payload keys, hide the marked inputs.
    const autoFilledBatchFields = {
      'source', 'batch_id', 'step_no', 'step_id', 'oprn_id',
    };
    final otherFields = _fieldsFor(type).where((field) =>
    field.key != 'sample_qty' &&
        field.key != 'sample_qty_uom' &&
        field.key != 'inventory_item_id' &&
        field.key != 'organization_id' &&
        !(type == SampleType.supplier && const {
          'po_number', 'po_line_id', 'receipt_number', 'receipt_line_id',
        }.contains(field.key)) &&
        !(type == SampleType.batch &&
            autoFilledBatchFields.contains(field.key))).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // STEP 1: Organization, STEP 2: Item (enabled after org items load).
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildOrganizationDropdown(type)),
            const SizedBox(width: 12),
            Expanded(child: type == SampleType.supplier
                ? _buildPoNumberDropdown()
                : _buildItemDropdown(type)),
          ],
        ),
        if (type == SampleType.supplier) ...[
          const SizedBox(height: 16),
          _buildItemDropdown(type),
          const SizedBox(height: 16),
          _buildReceiptDropdown(),
        ],
        const SizedBox(height: 16),
        // Enter Quantity; UOM is read-only and filled from item API.
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildField(type, _commonFields[0])),
            const SizedBox(width: 12),
            Expanded(child: _buildField(type, _commonFields[1])),
          ],
        ),
        if (otherFields.isNotEmpty) const SizedBox(height: 16),
        if (otherFields.isNotEmpty)
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth >= 550
                  ? (constraints.maxWidth - 12) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: 12,
                runSpacing: 16,
                children: otherFields.map((field) => SizedBox(
                  width: width,
                  child: _buildField(type, field),
                )).toList(),
              );
            },
          ),
      ],
    );
  }

  // =====================================================
  // BUILD API PAYLOAD
  // =====================================================

  Map<String, dynamic> _buildPayload(SampleType type) {
    final organizationId = _selectedOrganizations[type]!.organizationId;
    final inventoryItemId = _selectedItems[type]!.inventoryItemId!;

    final payload = <String, dynamic>{
      'sample_type': type.apiValue,
      // The POST creates a sample; this must be the JSON boolean false.
      'validate_only': false,
      'sampler_id': loggedUser!.userId.toString(),
      'organization_id': organizationId,
      'inventory_item_id': inventoryItemId,
      'sample_qty_uom': _selectedItems[type]!.uom!.trim(),
    };

    for (final field in _fieldsFor(type)) {
      if (field.key == 'organization_id' ||
          field.key == 'inventory_item_id' ||
          field.key == 'sample_qty_uom') continue;

      final text = _controllers[type]![field.key]!.text.trim();
      if (text.isEmpty) {
        payload[field.key] = null;
      } else if (field.numeric) {
        payload[field.key] = int.parse(text);
      } else if (field.decimal) {
        final number = double.parse(text);
        // JSON will send 1 instead of 1.0 for whole sample quantities.
        payload[field.key] = number == number.truncateToDouble()
            ? number.toInt()
            : number;
      } else {
        payload[field.key] = text;
      }
    }

    if (type == SampleType.batch) {
      // Directly use the selected BATCH API record for hidden submit fields.
      // R means batch_id for BATCH; inventory_item_id is a separate API field.
      final selected = _selectedItems[type]!;
      payload['source'] = 'W';
      payload['batch_id'] = selected.batchId;
      payload['step_no'] = selected.stepNo;
      payload['step_id'] = selected.stepId;
      payload['oprn_id'] = selected.operationId;
    }

    if (type == SampleType.supplier) {
      // Use the same receipt row for all identifiers; never accept manual IDs.
      final receipt = _selectedReceipt!;
      payload['po_number'] = receipt.poNumber;
      payload['po_line_id'] = receipt.poLineId;
      payload['receipt_number'] = receipt.receiptNumber;
      payload['receipt_line_id'] = receipt.receiptLineId;
    }

    return payload;
  }

  // =====================================================
  // COMMON API CALL
  // =====================================================

  Future<void> _createSample(SampleType type) async {
    if (_loading) return;

    if (type == SampleType.supplier && !_hasValidReceipt) {
      _setError(type, 'Please select a valid Receipt.');
      return;
    }

    final samplerId = loggedUser?.userId.toString().trim() ?? '';
    if (samplerId.isEmpty || samplerId.toLowerCase() == 'null') {
      _setError(type, 'Logged-in user ID not found. Please log in again.');
      return;
    }

    final formState = _formKeys[type]!.currentState;

    if (formState?.validate() != true) {
      return;
    }

    if (type == SampleType.supplier && _selectedPoHeader == null) {
      _setError(type, 'Please select a PO Number.');
      return;
    }

    if (_selectedOrganizations[type]?.organizationId == null) {
      _setError(type, 'Please select Organization.');
      return;
    }
    if (_selectedItems[type]?.inventoryItemId == null) {
      _setError(type, 'Please select an Item with a valid Inventory Item ID.');
      return;
    }
    if (type == SampleType.batch) {
      final batch = _selectedItems[type];
      if ((batch?.batchId ?? 0) <= 0) {
        _setError(type, 'Selected batch has no valid Batch ID.');
        return;
      }
      // The W-source BATCH POST requires a valid step and operation record.
      if ((batch?.stepNo ?? 0) <= 0 ||
          (batch?.stepId ?? 0) <= 0 ||
          (batch?.operationId ?? 0) <= 0) {
        _setError(type, 'Selected batch has missing Step No, Step ID or Operation ID in the item API response.');
        return;
      }
    }
    final itemUom = _selectedItems[type]?.uom?.trim() ?? '';
    if (itemUom.isEmpty) {
      _setError(type, 'Selected item has no UOM in the item API response.');
      return;
    }
    // Avoid sending an outdated or manually supplied UOM.
    _controllers[type]!['sample_qty_uom']!.text = itemUom;

    FocusScope.of(context).unfocus();

    setState(() {
      _loading = true;
      _results.remove(type);
    });

    try {
      final uri = Uri.parse(_sampleCreateApiUrl);

      final payload = _buildPayload(type);
      debugPrint('[OPM-C-52][SAMPLE] POST $uri | type=${type.apiValue}');
      debugPrint('[OPM-C-52][SAMPLE] payload=${jsonEncode(payload)}');

      final response = await http
          .post(
        uri,
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(payload),
      )
          .timeout(const Duration(seconds: 60));

      final responseText = utf8.decode(response.bodyBytes).trim();
      debugPrint('[OPM-C-52][SAMPLE] HTTP ${response.statusCode} '
          '| response=${responseText.length > 1500 ? responseText.substring(0, 1500) : responseText}');
      Map<String, dynamic> data = {};

      try {
        final decoded = jsonDecode(responseText);

        if (decoded is Map) {
          data = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {
        // Invalid JSON response is handled as failure.
      }

      final statusCode = int.tryParse(
        '${data['status_code'] ?? response.statusCode}',
      ) ??
          response.statusCode;

      final status =
      '${data['status'] ?? ''}'.trim().toUpperCase();
      final returnStatus =
      '${data['return_status'] ?? ''}'.trim().toUpperCase();
      final sampleCreated =
      '${data['sample_created'] ?? ''}'.trim().toUpperCase();

      String clean(dynamic value) {
        if (value == null) return '';

        final text = value.toString().trim();

        if (text.toLowerCase() == 'null') {
          return '';
        }

        return text;
      }

      final errorMessage = clean(data['error_message']);
      final hasSampleIdentity = clean(data['sample_id']).isNotEmpty &&
          clean(data['sample_no']).isNotEmpty;
      final rawPreview = responseText.length > 250
          ? responseText.substring(0, 250)
          : responseText;
      final apiFallback = rawPreview.isEmpty
          ? 'API Error: HTTP ${response.statusCode}'
          : 'API Error: HTTP ${response.statusCode} - $rawPreview';

      final success =
          response.statusCode >= 200 &&
              response.statusCode < 300 &&
              statusCode >= 200 &&
              statusCode < 300 &&
              data.isNotEmpty &&
              status != 'E' &&
              status != 'ERROR' &&
              returnStatus != 'E' &&
              returnStatus != 'ERROR' &&
              sampleCreated != 'N' &&
              errorMessage.isEmpty &&
              hasSampleIdentity;

      final message = success
          ? (clean(data['message']).isNotEmpty
          ? clean(data['message'])
          : 'Sample created successfully')
          : (errorMessage.isNotEmpty
          ? errorMessage
          : (clean(data['message']).isNotEmpty &&
          clean(data['message']).toLowerCase() != 'success'
          ? clean(data['message'])
          : (!hasSampleIdentity &&
          response.statusCode >= 200 &&
          response.statusCode < 300
          ? 'API did not return a valid Sample ID and Sample No.'
          : apiFallback)));

      if (!mounted) return;

      setState(() {
        _results[type] = {
          'success': success,
          'message': message,
          'sample_no': data['sample_no'],
        };
      });

      if (success) {
        // Show both Sample ID and Sample No in the success dialog.
        await _showSampleIdDialog(
          sampleId: data['sample_id'],
          sampleNo: data['sample_no'],
        );
      } else {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: Colors.red.shade700,
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    } on TimeoutException {
      _setError(
        type,
        'API request timed out',
      );
    } catch (e) {
      _setError(
        type,
        'API request failed: $e',
      );
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  // =====================================================
  // SUCCESS ALERT: SAMPLE ID AND SAMPLE NO
  // =====================================================

  Future<void> _showSampleIdDialog({
    required dynamic sampleId,
    required dynamic sampleNo,
  }) async {
    if (!mounted) return;

    final colors = Theme.of(context).colorScheme;
    final idText = sampleId?.toString().trim() ?? '';
    final noText = sampleNo?.toString().trim() ?? '';

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 10),
            Expanded(child: Text('Sample Created Successfully')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // const Text('Sample ID'),
            // const SizedBox(height: 8),
            // SelectableText(
            //   idText.isEmpty ? '-' : idText,
            //   style: TextStyle(
            //     color: colors.primary,
            //     fontSize: 25,
            //     fontWeight: FontWeight.bold,
            //   ),
            // ),
            // const SizedBox(height: 16),
            const Text('Sample No : '),
            const SizedBox(height: 8),
            SelectableText(
              noText.isEmpty ? '-' : noText,
              style: TextStyle(
                color: colors.primary,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // ERROR HANDLING
  // =====================================================

  void _setError(
      SampleType type,
      String message,
      ) {
    if (!mounted) return;

    setState(() {
      _results[type] = {
        'success': false,
        'message': message,
      };
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // =====================================================
  // API RESULT
  // ONLY SAMPLE NO, NO SAMPLE ID
  // =====================================================

  Widget _buildResult(SampleType type) {
    final result = _results[type];

    if (result == null) {
      return const SizedBox.shrink();
    }

    final colors = Theme.of(context).colorScheme;
    final success = result['success'] == true;

    final color = success
        ? Colors.green.shade700
        : colors.error;

    final sampleNo = result['sample_no'];

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 18),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                success
                    ? Icons.check_circle_outline
                    : Icons.error_outline,
                color: color,
                size: 21,
              ),

              const SizedBox(width: 9),

              Expanded(
                child: Text(
                  '${result['message']}',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),

          if (success && sampleNo != null) ...[
            const SizedBox(height: 10),

            Text(
              'Sample No: $sampleNo',
              style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // =====================================================
  // CREATE SAMPLE BUTTON
  // CLEAR BUTTON REMOVED
  // =====================================================

  Widget _buildActions(SampleType type) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: _loading || (type == SampleType.supplier && !_hasValidReceipt)
            ? null
            : () => _createSample(type),

        icon: _loading
            ? const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
          ),
        )
            : const Icon(
          Icons.save_outlined,
          size: 19,
        ),

        label: Text(
          _loading
              ? 'Creating Sample...'
              : 'Create Sample',
        ),

        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  // =====================================================
  // INDIVIDUAL TAB FORM
  // =====================================================

  Widget _buildForm(SampleType type) {
    return SingleChildScrollView(
      key: PageStorageKey(type.apiValue),
      padding: const EdgeInsets.fromLTRB(
        14,
        18,
        14,
        28,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 950,
          ),
          child: Form(
            key: _formKeys[type],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Fields start directly below tabs.
                _buildFields(type),

                const SizedBox(height: 25),

                // Only Create Sample button.
                _buildActions(type),

                // Only message and Sample No.
                _buildResult(type),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =====================================================
  // MAIN UI
  // =====================================================

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      resizeToAvoidBottomInset: true,

      backgroundColor: colors.surface,

      appBar: CommonAppBar(
        appBartitle: "opm52${widget.fromName}",
      ),

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 1000,
            ),
            child: Column(
              children: [
                // ===================================
                // PAGE HEADER
                // ===================================



                // ===================================
                // THREE EQUAL WIDTH TABS
                // ===================================

                TabBar(
                  controller: _tabController,

                  isScrollable: false,

                  indicatorSize: TabBarIndicatorSize.tab,
                  indicatorColor: colors.primary,
                  indicatorWeight: 3,

                  indicatorPadding:
                  const EdgeInsets.symmetric(
                    horizontal: 3,
                  ),

                  dividerColor: colors.outlineVariant,

                  labelColor: colors.primary,

                  unselectedLabelColor:
                  colors.onSurfaceVariant,

                  labelStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),

                  unselectedLabelStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),

                  labelPadding: EdgeInsets.zero,

                  tabs: const [
                    Tab(
                      text: 'Inventory / PSI',
                    ),
                    Tab(
                      text: 'Batch',
                    ),
                    Tab(
                      text: 'Supplier',
                    ),
                  ],
                ),

                // ===================================
                // TAB BAR VIEW
                // ===================================

                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildForm(
                        SampleType.inventory,
                      ),

                      _buildForm(
                        SampleType.batch,
                      ),

                      _buildForm(
                        SampleType.supplier,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
