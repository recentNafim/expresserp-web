// // import 'dart:convert';
// //
// // import 'package:flutter/material.dart';
// // import 'package:flutter/services.dart';
// // import 'package:http/http.dart' as http;
// //
// // import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
// // import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// //
// // /// OPM-C-31: Quality Management result entry.
// // ///
// // /// GET /ords/rpro/quality_management/quality_management
// // /// Optional: p_sample_id, p_organization_id.
// // ///
// // /// GET results: /ords/rpro/quality_management/quality_management.
// // /// GET sample IDs/item details/test results: /ords/rpro/quality_management/quality_management.
// // /// GET organizations: /ords/rpro/quality_management/org_management?p_type=... .
// // /// PUT submit: /ords/rpro/quality_management/org_management (no query parameters).
// // /// Selected dropdown R values / numeric results are submitted via the PUT API.
// // class OpmC31Screen extends StatelessWidget {
// //   const OpmC31Screen({
// //     super.key,
// //     required this.fromName,
// //     this.appUser = '558701', // Match the provided API example; replace at call site with logged-in user.
// //   });
// //
// //   static const String routeName = 'OPM-C-31-SCREEN';
// //   static const String routePath = '/OPM-C-31-SCREEN';
// //
// //   final String fromName;
// //   final String appUser;
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return OpmC31ScreenBody(fromName: fromName, appUser: appUser);
// //   }
// // }
// //
// // class OpmC31ScreenBody extends StatefulWidget {
// //   const OpmC31ScreenBody({
// //     super.key,
// //     required this.fromName,
// //     this.appUser = '558701', // Optional for existing direct OpmC31ScreenBody call sites.
// //   });
// //
// //   final String fromName;
// //   final String appUser;
// //
// //   @override
// //   State<OpmC31ScreenBody> createState() => _OpmC31ScreenBodyState();
// // }
// //
// // class _QualityTestResult {
// //   const _QualityTestResult(this.raw);
// //
// //   final Map<String, dynamic> raw;
// //
// //   int? get resultId => _intOrNull(raw['RESULT_ID']);
// //   String get sampleId => _str(raw['SAMPLE_ID']);
// //   String get sampleNo => _str(raw['SAMPLE_NO']);
// //   String get organizationId => _str(
// //     raw['SAMPLE_ORGANIZATION_ID'] ?? raw['LAB_ORGANIZATION_ID'],
// //   );
// //   String get labOrgId => _str(raw['LAB_ORGANIZATION_ID']);
// //   String get itemCode => _str(raw['ITEM_CODE']);
// //   String get itemName => _str(raw['DESCRIPTION']);
// //   String get testId => _str(raw['TEST_ID']);
// //   String get testCode => _str(raw['TEST_CODE']);
// //   String get testName {
// //     final name = _str(raw['TEST_NAME']);
// //     return name.isNotEmpty ? name : _str(raw['TEST_DESC']);
// //   }
// //
// //   String get testType => _str(raw['TEST_TYPE']).trim().toUpperCase();
// //   String get unit => _str(raw['TEST_UNIT']);
// //   String get sampleQty => _str(raw['SAMPLE_QTY']);
// //   String get sampleQtyUom => _str(raw['SAMPLE_QTY_UOM']);
// //   String get status => _str(raw['STATUS']);
// //   String get minValue => _str(raw['MIN_VALUE_NUM']);
// //   String get maxValue => _str(raw['MAX_VALUE_NUM']);
// //   String get originalValue => testType == 'N'
// //       ? _str(raw['RESULT_VALUE_NUM'])
// //       : _str(raw['RESULT_VALUE_CHAR']);
// //
// //   // Backend stores remarks in GMD.GMD_RESULTS.ATTRIBUTE1.
// //   // GET may expose it directly as ATTRIBUTE1 or with a REMARKS alias.
// //   bool get containsRemarksField =>
// //       raw.containsKey('REMARKS') || raw.containsKey('ATTRIBUTE1') ||
// //           raw.containsKey('RESULT_REMARKS') || raw.containsKey('RESULT_COMMENT') ||
// //           raw.containsKey('remarks') || raw.containsKey('attribute1');
// //
// //   String get originalRemarks => _str(
// //     raw['REMARKS'] ?? raw['ATTRIBUTE1'] ?? raw['RESULT_REMARKS'] ??
// //         raw['RESULT_COMMENT'] ?? raw['remarks'] ?? raw['attribute1'],
// //   );
// //
// //   // The updated GET API returns [{"D": "Pass", "R": "P"}, ...]
// //   // INSIDE each result row, not as a separate root-level array.
// //   // Ignore duplicate R values to avoid DropdownButton assertions.
// //   List<_QualityTestOption> get dropdownOptions {
// //     final source = raw['dropdown_options'];
// //     if (source is! List) return const <_QualityTestOption>[];
// //
// //     final options = <_QualityTestOption>[];
// //     final seenValues = <String>{};
// //     for (final entry in source) {
// //       if (entry is! Map) continue;
// //       final value = _str(entry['R']).trim();
// //       final label = _str(entry['D']).trim();
// //       if (value.isEmpty || !seenValues.add(value)) continue;
// //       options.add(_QualityTestOption(
// //         value: value,
// //         label: label.isEmpty ? value : label,
// //       ));
// //     }
// //     return options;
// //   }
// //
// //   static String _str(Object? value) => value == null ? '' : value.toString();
// //   static int? _intOrNull(Object? value) => int.tryParse(_str(value));
// // }
// //
// // /// A single selectable value attached to a quality test.
// // /// D is the user-visible description; R is saved to RESULT_VALUE_CHAR.
// // class _QualityTestOption {
// //   const _QualityTestOption({required this.label, required this.value});
// //
// //   final String label;
// //   final String value;
// // }
// //
// // /// A single organization returned by the Quality Management org API.
// // /// API fields: D = code-name label, R = organization ID.
// // class _QualityOrganization {
// //   const _QualityOrganization({
// //     required this.organizationId,
// //     required this.displayName,
// //   });
// //
// //   final int organizationId;
// //   final String displayName;
// //
// //   @override
// //   String toString() => displayName;
// // }
// //
// // /// A distinct SAMPLE_ID returned by the Quality Management GET API.
// // /// Item details come from the same result row(s).
// // /// The null ID represents the "All Samples" dropdown option.
// // class _QualitySampleId {
// //   const _QualitySampleId(
// //       this.sampleId, {
// //         this.sampleNo = '',
// //         this.itemCode = '',
// //         this.itemName = '',
// //         this.itemQty = '',
// //         this.itemQtyUom = '',
// //       });
// //
// //   final int? sampleId;
// //   final String sampleNo;
// //   final String itemCode;
// //   final String itemName;
// //   // These values come from SAMPLE_QTY and SAMPLE_QTY_UOM in the GET response.
// //   final String itemQty;
// //   final String itemQtyUom;
// //
// //   @override
// //   String toString() {
// //     // if (sampleId == null) return 'All Samples';
// //     final quantity = itemQty.trim();
// //     final uom = itemQtyUom.trim();
// //     return [
// //       // sampleId.toString(),
// //       if (sampleNo.trim().isNotEmpty) ' ${sampleNo.trim()}: ${itemCode.trim()}',
// //       // if (itemCode.trim().isNotEmpty) itemCode.trim(),
// //       if (itemName.trim().isNotEmpty) itemName.trim(),
// //       if (quantity.isNotEmpty)
// //         'Qty: $quantity${uom.isNotEmpty ? ' $uom' : ''}',
// //     ].join(' - ');
// //   }
// // }
// //
// // class _OpmC31ScreenBodyState extends State<OpmC31ScreenBody>
// //     with SingleTickerProviderStateMixin {
// //   // Keep all Quality Management calls on the SAME Oracle E501 environment.
// //   // Mixing an AppConfig base URL with a fixed E501 submit endpoint can send
// //   // a Sample No / RESULT_ID from another database to this PUT handler.
// //   static const String _qualityBaseUrl = 'https://e501.sihirbox.com:8071';
// //   static const String _apiPath =
// //       '/ords/rpro/quality_management/quality_management';
// //   static const String _organizationApiUrl =
// //       '$_qualityBaseUrl/ords/rpro/quality_management/org_management';
// //   // GET: org_management?p_type=INVENTORY|BATCH|SUPPLIER
// //   // PUT: org_management (no query parameters).
// //   static const String _submitApiUrl = _organizationApiUrl;
// //
// //   // Separate final disposition PUT API; DO NOT replace the existing result-submit endpoint.
// //   static const String _finalSubmissionApiUrl = '$_qualityBaseUrl$_apiPath';
// //
// //   static const List<String> _organizationTypes = [
// //     'INVENTORY',
// //     'BATCH',
// //     'SUPPLIER',
// //   ];
// //   String _selectedOrganizationType = 'INVENTORY';
// //   late final TabController _organizationTabController;
// //
// //   _QualityOrganization? _selectedOrganization;
// //   _QualitySampleId? _selectedSample;
// //   List<_QualitySampleId> _sampleIds = [];
// //   bool _isSampleLoading = false;
// //   String? _sampleLoadError;
// //   int _sampleFetchToken = 0;
// //   final TextEditingController _searchController = TextEditingController();
// //
// //   // Controllers are keyed by RESULT_ID so scroll/rebuild/refresh preserves edits.
// //   final Map<int, TextEditingController> _valueControllers = {};
// //   final Map<int, String> _originalValues = {};
// //   // Each result keeps its own optional remarks while scrolling or refreshing.
// //   final Map<int, TextEditingController> _remarksControllers = {};
// //   final Map<int, String> _originalRemarks = {};
// //
// //   List<_QualityTestResult> _results = [];
// //   bool _isLoading = false;
// //   bool _isSubmitting = false;
// //   bool _isFinalSubmitting = false;
// //   int? _submittingResultId;
// //   String? _error;
// //   String? _orgLoadError;
// //   bool _isOrgLoading = false;
// //   List<_QualityOrganization> _organizations = [];
// //   String _search = '';
// //   int _totalRecords = 0;
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _organizationTabController = TabController(
// //       length: _organizationTypes.length,
// //       vsync: this,
// //       initialIndex: _organizationTypes.indexOf(_selectedOrganizationType),
// //     );
// //
// //     WidgetsBinding.instance.addPostFrameCallback((_) {
// //       if (!mounted) return;
// //       _loadOrganizationList();
// //       // No result API call on entry: user must supply at least one filter.
// //     });
// //   }
// //
// //   // Load organizations for the selected Inventory / Batch / Supplier type.
// //   // API: GET org_management?p_type=INVENTORY|BATCH|SUPPLIER
// //   Future<void> _loadOrganizationList() async {
// //     if (_isOrgLoading) return;
// //     final requestedType = _selectedOrganizationType;
// //     setState(() {
// //       _isOrgLoading = true;
// //       _orgLoadError = null;
// //     });
// //
// //     try {
// //       final uri = Uri.parse(_organizationApiUrl).replace(
// //         queryParameters: {'p_type': requestedType},
// //       );
// //       debugPrint('[OPM-C-31][ORG] GET $uri');
// //       final response = await http.get(
// //         uri,
// //         headers: const {
// //           'Accept': 'application/json',
// //           'Cache-Control': 'no-cache',
// //           'Pragma': 'no-cache',
// //         },
// //       ).timeout(const Duration(seconds: 45));
// //
// //       final body = utf8.decode(response.bodyBytes);
// //       final trimmed = body.trimLeft().toLowerCase();
// //       if (trimmed.startsWith('<!doctype') || trimmed.startsWith('<html')) {
// //         throw const FormatException('Organization API returned HTML instead of JSON.');
// //       }
// //       if (response.statusCode < 200 || response.statusCode >= 300) {
// //         throw Exception('HTTP ${response.statusCode}: ${_shortError(body)}');
// //       }
// //
// //       final decoded = jsonDecode(body);
// //       if (decoded is! Map<String, dynamic>) {
// //         throw const FormatException('Invalid organization response.');
// //       }
// //       final statusCode = int.tryParse('${decoded['status_code']}');
// //       if (statusCode != 200) {
// //         throw Exception(decoded['error_message'] ??
// //             decoded['message'] ?? 'Organization API error');
// //       }
// //       if (decoded['data'] is! List) {
// //         throw const FormatException('Organization response has no data array.');
// //       }
// //
// //       final loaded = <_QualityOrganization>[];
// //       final seenIds = <int>{};
// //       final rawOrganizations = decoded['data'] as List;
// //       for (final raw in rawOrganizations) {
// //         if (raw is! Map) continue;
// //         final id = int.tryParse('${raw['R']}');
// //         final label = (raw['D'] ?? '').toString().trim();
// //         if (id == null || id <= 0 || label.isEmpty || !seenIds.add(id)) {
// //           continue;
// //         }
// //         loaded.add(_QualityOrganization(
// //           organizationId: id,
// //           displayName: label,
// //         ));
// //       }
// //       if (rawOrganizations.isNotEmpty && loaded.isEmpty) {
// //         throw const FormatException('Organization D/R fields are invalid.');
// //       }
// //       debugPrint('[OPM-C-31][ORG] type=$requestedType, loaded=${loaded.length}');
// //
// //       if (!mounted || requestedType != _selectedOrganizationType) return;
// //       setState(() {
// //         _organizations = loaded;
// //         // Preserve the selected organization after a refresh, if it still exists.
// //         final selectedId = _selectedOrganization?.organizationId;
// //         _selectedOrganization = null;
// //         if (selectedId != null) {
// //           for (final organization in loaded) {
// //             if (organization.organizationId == selectedId) {
// //               _selectedOrganization = organization;
// //               break;
// //             }
// //           }
// //         }
// //         if (_selectedOrganization == null) {
// //           ++_sampleFetchToken;
// //           _selectedSample = null;
// //           _sampleIds = [];
// //           _sampleLoadError = null;
// //           _isSampleLoading = false;
// //           _results = [];
// //           _totalRecords = 0;
// //         }
// //       });
// //     } catch (error) {
// //       if (!mounted || requestedType != _selectedOrganizationType) return;
// //       setState(() {
// //         _orgLoadError = error.toString();
// //         _organizations = [];
// //         _selectedOrganization = null;
// //         ++_sampleFetchToken;
// //         _selectedSample = null;
// //         _sampleIds = [];
// //         _isSampleLoading = false;
// //         _sampleLoadError = null;
// //         _results = [];
// //         _totalRecords = 0;
// //       });
// //     } finally {
// //       if (mounted) setState(() => _isOrgLoading = false);
// //     }
// //   }
// //
// //   // Changing type resets org-specific selections and loads only that type.
// //   void _onOrganizationTypeChanged(String type) {
// //     if (_selectedOrganizationType == type ||
// //         !_organizationTypes.contains(type) ||
// //         _isOrgLoading ||
// //         _isLoading ||
// //         _isSubmitting ||
// //         _isSampleLoading) {
// //       return;
// //     }
// //     ++_sampleFetchToken; // Ignore any late sample-list response.
// //     setState(() {
// //       _selectedOrganizationType = type;
// //       _organizations = [];
// //       _selectedOrganization = null;
// //       _selectedSample = null;
// //       _sampleIds = [];
// //       _sampleLoadError = null;
// //       _isSampleLoading = false;
// //       _results = [];
// //       _totalRecords = 0;
// //       _error = null;
// //       _orgLoadError = null;
// //     });
// //     _loadOrganizationList();
// //   }
// //
// //   void _onOrganizationChanged(_QualityOrganization? organization) {
// //     final oldId = _selectedOrganization?.organizationId;
// //     final newId = organization?.organizationId;
// //     if (oldId == newId) return;
// //
// //     // Invalidate any sample-lookup response from the previously selected org.
// //     ++_sampleFetchToken;
// //     setState(() {
// //       _selectedOrganization = organization;
// //       _selectedSample = null;
// //       _sampleIds = [];
// //       _sampleLoadError = null;
// //       _isSampleLoading = false;
// //       _results = [];
// //       _totalRecords = 0;
// //       _error = null;
// //     });
// //
// //     if (newId != null) {
// //       _loadSampleIds(newId);
// //     }
// //   }
// //
// //   /// GET /quality_management?p_organization_id=<selected-org>
// //   /// The API returns test/result rows (e.g. 79 rows), not one row per
// //   /// sample. Deduplicate by SAMPLE_ID and collect item metadata so each
// //   /// sample appears exactly once in the dropdown.
// //   /// No DELETE request is needed to build the sample list.
// //   Future<void> _loadSampleIds(int organizationId) async {
// //     final requestToken = ++_sampleFetchToken;
// //     setState(() {
// //       _isSampleLoading = true;
// //       _sampleLoadError = null;
// //     });
// //
// //     try {
// //       final uri = Uri.parse('$_qualityBaseUrl$_apiPath').replace(
// //         queryParameters: {'p_organization_id': organizationId.toString()},
// //       );
// //       final response = await http.get(
// //         uri,
// //         headers: const {'Accept': 'application/json'},
// //       ).timeout(const Duration(seconds: 45));
// //
// //       final body = utf8.decode(response.bodyBytes);
// //       final trimmed = body.trimLeft().toLowerCase();
// //       if (trimmed.startsWith('<!doctype') || trimmed.startsWith('<html')) {
// //         throw const FormatException('Sample API returned HTML instead of JSON.');
// //       }
// //       if (response.statusCode < 200 || response.statusCode >= 300) {
// //         throw Exception('GET HTTP ${response.statusCode}: ${_shortError(body)}');
// //       }
// //
// //       final decoded = jsonDecode(body);
// //       if (decoded is! Map<String, dynamic>) {
// //         throw const FormatException('Invalid sample API response.');
// //       }
// //       if (int.tryParse('${decoded['status_code']}') != 200) {
// //         throw Exception(
// //           decoded['error_message'] ?? decoded['message'] ?? 'Sample API error',
// //         );
// //       }
// //       final rows = decoded['data'];
// //       if (rows is! List) {
// //         throw const FormatException('Sample API response has no data array.');
// //       }
// //
// //       // One sample may have many TEST_ID / RESULT_ID records.
// //       final samplesById = <int, _QualitySampleId>{};
// //       for (final row in rows) {
// //         if (row is! Map) continue;
// //         final sampleId = int.tryParse('${row['SAMPLE_ID'] ?? ''}');
// //         if (sampleId == null) continue;
// //
// //         final existing = samplesById[sampleId];
// //         final no = (row['SAMPLE_NO'] ?? '').toString().trim();
// //         final code = (row['ITEM_CODE'] ?? '').toString().trim();
// //         final name = (row['DESCRIPTION'] ?? row['ITEM_NAME'] ?? '')
// //             .toString()
// //             .trim();
// //         final qty = (row['SAMPLE_QTY'] ?? '').toString().trim();
// //         final uom = (row['SAMPLE_QTY_UOM'] ?? '').toString().trim();
// //         // If one test row lacks e.g. SAMPLE_QTY, use a later row that has it.
// //         samplesById[sampleId] = _QualitySampleId(
// //           sampleId,
// //           sampleNo: existing?.sampleNo.isNotEmpty == true ? existing!.sampleNo : no,
// //           itemCode: existing?.itemCode.isNotEmpty == true ? existing!.itemCode : code,
// //           itemName: existing?.itemName.isNotEmpty == true ? existing!.itemName : name,
// //           itemQty: existing?.itemQty.isNotEmpty == true ? existing!.itemQty : qty,
// //           itemQtyUom: existing?.itemQtyUom.isNotEmpty == true ? existing!.itemQtyUom : uom,
// //         );
// //       }
// //
// //       if (!mounted || requestToken != _sampleFetchToken ||
// //           _selectedOrganization?.organizationId != organizationId) {
// //         return;
// //       }
// //       final sampleIds = samplesById.keys.toList()..sort();
// //       final priorId = _selectedSample?.sampleId;
// //       setState(() {
// //         _sampleIds = [
// //           ...sampleIds.map((id) => samplesById[id]!),
// //         ];
// //         // Retain the selected ID when refreshing the same organization.
// //         _selectedSample = null;
// //         if (priorId != null) {
// //           for (final option in _sampleIds) {
// //             if (option.sampleId == priorId) {
// //               _selectedSample = option;
// //               break;
// //             }
// //           }
// //         }
// //       });
// //     } catch (error) {
// //       if (!mounted || requestToken != _sampleFetchToken ||
// //           _selectedOrganization?.organizationId != organizationId) {
// //         return;
// //       }
// //       setState(() {
// //         _sampleLoadError = error.toString();
// //         _sampleIds = [];
// //         _selectedSample = null;
// //       });
// //     } finally {
// //       if (mounted && requestToken == _sampleFetchToken) {
// //         setState(() => _isSampleLoading = false);
// //       }
// //     }
// //   }
// //
// //   @override
// //   void dispose() {
// //     _organizationTabController.dispose();
// //     _searchController.dispose();
// //     for (final controller in _valueControllers.values) {
// //       controller.dispose();
// //     }
// //     for (final controller in _remarksControllers.values) {
// //       controller.dispose();
// //     }
// //     super.dispose();
// //   }
// //
// //   Uri _endpoint() {
// //     final parameters = <String, String>{};
// //     final sampleId = _selectedSample?.sampleId?.toString() ?? '';
// //     final orgId = _selectedOrganization?.organizationId.toString() ?? '';
// //     if (sampleId.isNotEmpty) parameters['p_sample_id'] = sampleId;
// //     if (orgId.isNotEmpty) parameters['p_organization_id'] = orgId;
// //
// //     final uri = Uri.parse('$_qualityBaseUrl$_apiPath');
// //     return parameters.isEmpty
// //         ? uri
// //         : uri.replace(queryParameters: parameters);
// //   }
// //
// //   Future<void> _loadResults() async {
// //     if (_isLoading) return;
// //
// //     final sampleId = _selectedSample?.sampleId?.toString() ?? '';
// //     final orgId = _selectedOrganization?.organizationId.toString() ?? '';
// //
// //     // Match the GET API rule: all filters empty means no records.
// //     if (sampleId.isEmpty && orgId.isEmpty) {
// //       if (mounted) {
// //         setState(() {
// //           _results = [];
// //           _totalRecords = 0;
// //           _error = null;
// //         });
// //       }
// //       return;
// //     }
// //
// //     if ((sampleId.isNotEmpty && int.tryParse(sampleId) == null) ||
// //         (orgId.isNotEmpty && int.tryParse(orgId) == null)) {
// //       setState(() {
// //         _error = 'Invalid Sample ID or Organization ID.';
// //       });
// //       return;
// //     }
// //
// //     FocusManager.instance.primaryFocus?.unfocus();
// //     setState(() {
// //       _isLoading = true;
// //       _error = null;
// //     });
// //
// //     try {
// //       final response = await http.get(
// //         _endpoint(),
// //         headers: const {'Accept': 'application/json'},
// //       ).timeout(const Duration(seconds: 45));
// //
// //       final body = utf8.decode(response.bodyBytes);
// //       final trimmed = body.trimLeft().toLowerCase();
// //       if (trimmed.startsWith('<!doctype') || trimmed.startsWith('<html')) {
// //         throw const FormatException('Server returned HTML instead of JSON.');
// //       }
// //       if (response.statusCode < 200 || response.statusCode >= 300) {
// //         throw Exception('HTTP ${response.statusCode}: ${_shortError(body)}');
// //       }
// //
// //       final decoded = jsonDecode(body);
// //       if (decoded is! Map<String, dynamic>) {
// //         throw const FormatException('Unexpected response: JSON object expected.');
// //       }
// //       final status = int.tryParse('${decoded['status_code']}') ?? 500;
// //       if (status != 200) {
// //         throw Exception(
// //           decoded['error_message'] ?? decoded['message'] ?? 'Database error',
// //         );
// //       }
// //       if (decoded['data'] is! List) {
// //         throw const FormatException('Response does not contain a data array.');
// //       }
// //
// //       final loaded = <_QualityTestResult>[];
// //       final seenIds = <int>{};
// //       for (final record in decoded['data'] as List) {
// //         if (record is! Map) continue;
// //         final item = _QualityTestResult(Map<String, dynamic>.from(record));
// //         final id = item.resultId;
// //         if (id == null || !seenIds.add(id)) continue;
// //
// //         final controller = _valueControllers[id];
// //         if (controller == null) {
// //           _valueControllers[id] = TextEditingController(text: item.originalValue);
// //           _originalValues[id] = item.originalValue;
// //         } else if (controller.text == (_originalValues[id] ?? '')) {
// //           // Refresh values only if the user has not edited that result.
// //           controller.text = item.originalValue;
// //           _originalValues[id] = item.originalValue;
// //         }
// //
// //         final remarksController = _remarksControllers[id];
// //         if (remarksController == null) {
// //           _remarksControllers[id] =
// //               TextEditingController(text: item.originalRemarks);
// //           _originalRemarks[id] = item.originalRemarks;
// //         } else if (item.containsRemarksField &&
// //             remarksController.text == (_originalRemarks[id] ?? '')) {
// //           // Only overwrite from Oracle if GET actually includes remarks.
// //           // Otherwise keep the last successful locally-entered remarks.
// //           remarksController.text = item.originalRemarks;
// //           _originalRemarks[id] = item.originalRemarks;
// //         }
// //         loaded.add(item);
// //       }
// //
// //       if (!mounted) return;
// //       setState(() {
// //         _results = loaded;
// //         _totalRecords =
// //             int.tryParse('${decoded['total_records']}') ?? loaded.length;
// //       });
// //     } catch (e) {
// //       if (mounted) setState(() => _error = e.toString());
// //     } finally {
// //       if (mounted) setState(() => _isLoading = false);
// //     }
// //   }
// //
// //   String _shortError(String value) {
// //     return value.length > 350 ? '${value.substring(0, 350)}...' : value;
// //   }
// //
// //   List<_QualityTestResult> get _visibleResults {
// //     final query = _search.toLowerCase().trim();
// //     if (query.isEmpty) return _results;
// //     return _results.where((item) {
// //       return [
// //         item.sampleId,
// //         item.sampleNo,
// //         item.organizationId,
// //         item.itemCode,
// //         item.itemName,
// //         item.testName,
// //         item.testCode,
// //         item.testId,
// //         item.status,
// //       ].any((value) => value.toLowerCase().contains(query));
// //     }).toList();
// //   }
// //
// //   /// Submit exactly ONE result along with its optional Remarks field.
// //   /// The approved ORDS PUT handler accepts result_value_{char,num}, remarks.
// //   /// The existing APPS.XX_GMD_RESULTS_PROCEDURE is NOT modified by this page.
// //   Future<void> _submitResult(_QualityTestResult item) async {
// //     if (_isSubmitting || _isLoading) return;
// //
// //     final id = item.resultId;
// //     final resultController = id == null ? null : _valueControllers[id];
// //     if (id == null || resultController == null) return;
// //
// //     final value = resultController.text.trim();
// //     final remarks = _remarksControllers[id]?.text.trim() ?? '';
// //     final originalRemarks = (_originalRemarks[id] ?? '').trim();
// //     // Sending remarks:'' explicitly CLEARS a previously saved remark;
// //     // omitting remarks preserves the existing database value.
// //     final sendRemarks = remarks.isNotEmpty || remarks != originalRemarks;
// //
// //     void showSubmitError(String message) {
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text(message), duration: const Duration(seconds: 8)),
// //       );
// //     }
// //
// //     final orgId = int.tryParse(item.organizationId);
// //     final testId = int.tryParse(item.testId);
// //     final sampleNo = item.sampleNo.trim();
// //     if (orgId == null || orgId <= 0 || testId == null || testId <= 0 ||
// //         sampleNo.isEmpty) {
// //       showSubmitError('Missing Organization ID, Test ID, or Sample No.');
// //       return;
// //     }
// //
// //     if (sendRemarks && utf8.encode(remarks).length > 240) {
// //       showSubmitError('Remarks can contain at most 240 UTF-8 bytes. '
// //           'Bangla characters usually use multiple bytes.');
// //       return;
// //     }
// //
// //     num? numericValue;
// //     if (item.testType == 'V') {
// //       final unchangedValue =
// //           value.isNotEmpty && value == (_originalValues[id] ?? '').trim();
// //       if (!unchangedValue &&
// //           !item.dropdownOptions.any((option) => option.value == value)) {
// //         showSubmitError('Select a valid result for ${item.testName}.');
// //         return;
// //       }
// //       if (value.isEmpty) {
// //         showSubmitError('Select a result for ${item.testName}.');
// //         return;
// //       }
// //     } else if (item.testType == 'N') {
// //       if (value.isNotEmpty) {
// //         numericValue = num.tryParse(value);
// //         if (numericValue == null || !numericValue.isFinite) {
// //           showSubmitError('Enter a valid number for ${item.testName}.');
// //           return;
// //         }
// //       }
// //       // Numeric result_value_num:null is supported by this ORDS handler.
// //     } else {
// //       showSubmitError('Unsupported TEST_TYPE: ${item.testType}');
// //       return;
// //     }
// //
// //     // Exactly ONE row per swipe. SAMPLE_NO is not the numeric SAMPLE_ID.
// //     final requestBody = <String, dynamic>{
// //       'organization_id': orgId,
// //       'sample_no': sampleNo,
// //       'results': [
// //         <String, dynamic>{
// //           'result_id': id,
// //           'test_id': testId,
// //           if (item.testType == 'V') 'result_value_char': value,
// //           if (item.testType == 'N') 'result_value_num': numericValue,
// //           if (sendRemarks) 'remarks': remarks,
// //         },
// //       ],
// //     };
// //
// //     FocusManager.instance.primaryFocus?.unfocus();
// //     setState(() {
// //       _isSubmitting = true;
// //       _submittingResultId = id;
// //     });
// //
// //     try {
// //       debugPrint('[OPM-C-31][SUBMIT] PUT $_submitApiUrl');
// //       debugPrint('[OPM-C-31][SUBMIT] RESULT_ID=$id, TEST_ID=$testId, '
// //           'ORG_ID=$orgId, SAMPLE_NO=$sampleNo, remarksBytes=${utf8.encode(remarks).length}');
// //       final response = await http.put(
// //         Uri.parse(_submitApiUrl),
// //         headers: const {
// //           'Accept': 'application/json',
// //           'Content-Type': 'application/json; charset=utf-8',
// //         },
// //         body: jsonEncode(requestBody),
// //       ).timeout(const Duration(seconds: 60));
// //
// //       final body = utf8.decode(response.bodyBytes);
// //       final trimmed = body.trimLeft().toLowerCase();
// //       // ORDS-25001 returns an HTML page, not a JSON error object.
// //       if (trimmed.startsWith('<!doctype') || trimmed.startsWith('<html')) {
// //         final code = RegExp(r'ORDS-\d+').firstMatch(body)?.group(0);
// //         throw Exception('HTTP ${response.statusCode}: '
// //             '${code ?? 'Oracle ORDS error'}. '
// //             'PUT handler failed on the server; check ORDS logs and XXCUST '
// //             'database privileges.');
// //       }
// //
// //       dynamic decoded;
// //       try {
// //         decoded = jsonDecode(body);
// //       } on FormatException {
// //         throw Exception('PUT HTTP ${response.statusCode}: '
// //             'Non-JSON response: ${_shortError(body)}');
// //       }
// //       if (decoded is! Map<String, dynamic>) {
// //         throw const FormatException('Result Submit API must return a JSON object.');
// //       }
// //
// //       final status = int.tryParse('${decoded['status_code']}');
// //       if (response.statusCode < 200 || response.statusCode >= 300 ||
// //           status != 200) {
// //         final stage = decoded['stage']?.toString();
// //         final code = decoded['error_code']?.toString();
// //         final message = (decoded['error_message'] ??
// //             decoded['message'] ?? 'Unknown Oracle error').toString();
// //         throw Exception('HTTP ${response.statusCode}'
// //             '${stage == null ? '' : ' | Stage: $stage'}'
// //             '${code == null ? '' : ' | SQLCODE: $code'} | $message');
// //       }
// //
// //       final updatedRecords = int.tryParse('${decoded['updated_records']}');
// //       if (updatedRecords != 1) {
// //         throw StateError('Submit API returned updated_records='
// //             '${decoded['updated_records']} (expected 1).');
// //       }
// //
// //       // A successful response from the backend confirms ONE row updated.
// //       _originalValues[id] = value;
// //       if (sendRemarks) _originalRemarks[id] = remarks;
// //       if (!mounted) return;
// //       setState(() {});
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text('${item.testName} (Result #$id) submitted successfully.')),
// //       );
// //       // Refresh while preserving local remarks if the GET API does not expose them.
// //       await _loadResults();
// //     } catch (error) {
// //       debugPrint('[OPM-C-31][SUBMIT] ERROR: $error');
// //       showSubmitError('Submit failed for ${item.testName}: $error');
// //     } finally {
// //       if (mounted) {
// //         setState(() {
// //           _isSubmitting = false;
// //           _submittingResultId = null;
// //         });
// //       }
// //     }
// //   }
// //
// //   /// Finalize the *selected* sample using the existing quality_management PUT handler.
// //   /// Does not change the single-result swipe-to-save API.
// //   Future<void> _submitFinalDisposition() async {
// //     if (_isSubmitting || _isLoading || _isSampleLoading || _isOrgLoading) {
// //       return;
// //     }
// //
// //     final organizationId = _selectedOrganization?.organizationId;
// //     // SAMPLE_NO (displayed in the dropdown), NOT the internal SAMPLE_ID.
// //     final sampleNo = _selectedSample?.sampleNo.trim() ?? '';
// //     final appUser = widget.appUser.trim();
// //
// //     void showError(String message) {
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(context)
// //         ..hideCurrentSnackBar()
// //         ..showSnackBar(SnackBar(
// //           content: Text(message),
// //           duration: const Duration(seconds: 8),
// //         ));
// //     }
// //
// //     if (organizationId == null || organizationId <= 0 || sampleNo.isEmpty) {
// //       showError('Please select an Organization and Sample before final submission.');
// //       return;
// //     }
// //     if (appUser.isEmpty) {
// //       showError('Logged-in App User is required for final submission.');
// //       return;
// //     }
// //
// //     // Unsaved local edits are not part of this final-disposition API.
// //     // Prevent finalizing while the user still needs to swipe-save results/remarks.
// //     final unsavedResults = _results.any((item) {
// //       final id = item.resultId;
// //       if (id == null) return false;
// //       final value = _valueControllers[id]?.text.trim() ?? '';
// //       final remarks = _remarksControllers[id]?.text.trim() ?? '';
// //       return value != (_originalValues[id] ?? '').trim() ||
// //           remarks != (_originalRemarks[id] ?? '').trim();
// //     });
// //     if (unsavedResults) {
// //       showError('You have unsaved test results or remarks. Swipe to save them before Final Submission.');
// //       return;
// //     }
// //
// //     FocusManager.instance.primaryFocus?.unfocus();
// //     final confirmed = await showDialog<bool>(
// //       context: context,
// //       barrierDismissible: false,
// //       builder: (dialogContext) => AlertDialog(
// //         title: const Text('Confirm Final Submission'),
// //         content: Text(
// //           'Organization ID: $organizationId\n'
// //               'Sample No: $sampleNo\n\n'
// //               'This action will finalize the selected sample. Continue?',
// //         ),
// //         actions: [
// //           TextButton(
// //             onPressed: () => Navigator.of(dialogContext).pop(false),
// //             child: const Text('Cancel'),
// //           ),
// //           FilledButton(
// //             onPressed: () => Navigator.of(dialogContext).pop(true),
// //             child: const Text('Final Submit'),
// //           ),
// //         ],
// //       ),
// //     );
// //     if (!mounted || confirmed != true) return;
// //
// //     // Guard against any late selection change while confirmation was open.
// //     if (_selectedOrganization?.organizationId != organizationId ||
// //         _selectedSample?.sampleNo.trim() != sampleNo ||
// //         _isSubmitting) return;
// //
// //     setState(() {
// //       _isSubmitting = true;
// //       _isFinalSubmitting = true;
// //       _error = null;
// //     });
// //
// //     try {
// //       final payload = <String, dynamic>{
// //         'organization_id': organizationId,
// //         'sample_no': sampleNo,
// //         'app_user': appUser,
// //       };
// //       debugPrint('[OPM-C-31][FINAL] PUT $_finalSubmissionApiUrl');
// //       debugPrint('[OPM-C-31][FINAL] Organization=$organizationId, Sample No=$sampleNo');
// //
// //       final response = await http.put(
// //         Uri.parse(_finalSubmissionApiUrl),
// //         headers: const {
// //           'Accept': 'application/json',
// //           'Content-Type': 'application/json; charset=utf-8',
// //         },
// //         body: jsonEncode(payload),
// //       ).timeout(const Duration(seconds: 60));
// //
// //       final body = utf8.decode(response.bodyBytes);
// //       final trimmed = body.trimLeft().toLowerCase();
// //       if (trimmed.startsWith('<!doctype') || trimmed.startsWith('<html')) {
// //         final errorCode = RegExp(r'ORDS-\d+').firstMatch(body)?.group(0);
// //         throw Exception('HTTP ${response.statusCode}: '
// //             '${errorCode ?? 'Oracle ORDS returned an HTML error page'}');
// //       }
// //
// //       final dynamic decoded;
// //       try {
// //         decoded = jsonDecode(body);
// //       } on FormatException {
// //         throw Exception('HTTP ${response.statusCode}: Non-JSON response: ${_shortError(body)}');
// //       }
// //       if (decoded is! Map<String, dynamic>) {
// //         throw const FormatException('Final Submission API must return a JSON object.');
// //       }
// //
// //       final apiStatus = int.tryParse('${decoded['status_code']}');
// //       final returnStatus = (decoded['return_status'] ?? decoded['status'] ?? '')
// //           .toString().trim().toUpperCase();
// //       final disposition = (decoded['final_disposition'] ?? '').toString().trim();
// //       final message = (decoded['error_message'] ?? decoded['message'] ?? '')
// //           .toString().trim();
// //       final failed = response.statusCode < 200 || response.statusCode >= 300 ||
// //           (apiStatus != null && apiStatus != 200) ||
// //           (returnStatus.isNotEmpty && returnStatus != 'S');
// //       if (failed) {
// //         throw Exception('HTTP ${response.statusCode}'
// //             '${returnStatus.isNotEmpty ? ' | Status: $returnStatus' : ''}'
// //             ' | ${message.isEmpty ? 'Final submission was not accepted.' : message}');
// //       }
// //
// //       if (!mounted) return;
// //       await showDialog<void>(
// //         context: context,
// //         builder: (dialogContext) => AlertDialog(
// //           title: const Row(
// //             children: [
// //               Icon(Icons.check_circle_rounded, color: Colors.green),
// //               SizedBox(width: 8),
// //               Expanded(child: Text('Final Submission Successful')),
// //             ],
// //           ),
// //           content: Text(
// //             '${message.isEmpty ? 'Sample finalized successfully.' : message}'
// //                 '${disposition.isEmpty ? '' : '\nFinal Disposition: $disposition'}',
// //           ),
// //           actions: [
// //             TextButton(
// //               onPressed: () => Navigator.of(dialogContext).pop(),
// //               child: const Text('OK'),
// //             ),
// //           ],
// //         ),
// //       );
// //       if (mounted) await _loadResults();
// //     } catch (error) {
// //       debugPrint('[OPM-C-31][FINAL] ERROR: $error');
// //       showError('Final Submission failed: $error');
// //     } finally {
// //       if (mounted) {
// //         setState(() {
// //           _isSubmitting = false;
// //           _isFinalSubmitting = false;
// //         });
// //       }
// //     }
// //   }
// //
// //   // Existing GET and per-result PUT behavior remains unchanged.
// //   static const Color _ink = Color(0xFF172944);
// //   static const Color _muted = Color(0xFF71809A);
// //   static const Color _blue = Color(0xFF1664DC);
// //   static const Color _line = Color(0xFFE4EAF3);
// //   static const Color _canvas = Color(0xFFF4F7FC);
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final scheme = Theme.of(context).colorScheme;
// //     final visible = _visibleResults;
// //     final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
// //     final hasFilters = _selectedOrganization != null;
// //     final canFinalSubmit = _selectedOrganization != null &&
// //         (_selectedSample?.sampleNo.trim().isNotEmpty ?? false) &&
// //         !_isOrgLoading && !_isSampleLoading && !_isLoading && !_isSubmitting;
// //
// //     return Scaffold(
// //       backgroundColor: _canvas,
// //       resizeToAvoidBottomInset: true,
// //       // Keep the existing Express ERP app bar and navigation.
// //       appBar: CommonAppBar(appBartitle: 'opm31${widget.fromName}'),
// //       floatingActionButton: keyboardOpen
// //           ? null
// //           : FloatingActionButton.extended(
// //         heroTag: 'opm-c31-final-submission',
// //         backgroundColor: canFinalSubmit ? _blue : _muted,
// //         foregroundColor: Colors.white,
// //         onPressed: canFinalSubmit ? _submitFinalDisposition : null,
// //         icon: _isFinalSubmitting
// //             ? const SizedBox(
// //           height: 20,
// //           width: 20,
// //           child: CircularProgressIndicator(
// //             strokeWidth: 2,
// //             color: Colors.white,
// //           ),
// //         )
// //             : const Icon(Icons.verified_rounded),
// //         label: Text(_isFinalSubmitting ? 'Submitting...' : 'Final Submission'),
// //       ),
// //       body: SafeArea(
// //         child: Padding(
// //           padding: EdgeInsets.fromLTRB(14, keyboardOpen ? 6 : 12, 14, 4),
// //           child: Column(
// //             children: [
// //               // if (!keyboardOpen) ...[
// //               //   _overviewBanner(),
// //               //   const SizedBox(height: 12),
// //               // ],
// //               _filtersPanel(keyboardOpen: keyboardOpen),
// //               if (_isLoading || _isSampleLoading) ...[
// //                 const SizedBox(height: 8),
// //                 ClipRRect(
// //                   borderRadius: BorderRadius.circular(10),
// //                   child: const LinearProgressIndicator(minHeight: 3),
// //                 ),
// //               ],
// //               if (_error != null) ...[
// //                 const SizedBox(height: 9),
// //                 Container(
// //                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
// //                   decoration: BoxDecoration(
// //                     color: scheme.errorContainer,
// //                     borderRadius: BorderRadius.circular(12),
// //                   ),
// //                   child: Row(
// //                     children: [
// //                       Icon(Icons.error_outline_rounded,
// //                           color: scheme.onErrorContainer, size: 20),
// //                       const SizedBox(width: 8),
// //                       Expanded(
// //                         child: Text(
// //                           _error!,
// //                           maxLines: 2,
// //                           overflow: TextOverflow.ellipsis,
// //                           style: TextStyle(
// //                             color: scheme.onErrorContainer,
// //                             fontSize: 12,
// //                           ),
// //                         ),
// //                       ),
// //                       IconButton(
// //                         onPressed: (_isLoading || _isSubmitting)
// //                             ? null
// //                             : _loadResults,
// //                         tooltip: 'Try again',
// //                         visualDensity: VisualDensity.compact,
// //                         icon: const Icon(Icons.refresh_rounded),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //               ],
// //               // if (!keyboardOpen) ...[
// //               //   const SizedBox(height: 12),
// //               //   _resultToolbar(visible.length),
// //               //   const SizedBox(height: 9),
// //               // ] else
// //               const SizedBox(height: 8),
// //               Expanded(
// //                 child: RefreshIndicator(
// //                   color: _blue,
// //                   onRefresh: _loadResults,
// //                   child: visible.isEmpty
// //                       ? Text('')//_emptyResults(hasFilters)
// //                       : ListView.separated(
// //                     key: const PageStorageKey<String>(
// //                         'opm-c31-original-template-list'),
// //                     keyboardDismissBehavior:
// //                     ScrollViewKeyboardDismissBehavior.onDrag,
// //                     physics: const AlwaysScrollableScrollPhysics(),
// //                     padding: const EdgeInsets.only(bottom: 90),
// //                     itemCount: visible.length,
// //                     separatorBuilder: (_, __) =>
// //                     const SizedBox(height: 8),
// //                     itemBuilder: (context, index) =>
// //                         _resultCard(visible[index]),
// //                   ),
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _overviewBanner() {
// //     return Container(
// //       width: double.infinity,
// //       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
// //       decoration: BoxDecoration(
// //         gradient: const LinearGradient(
// //           begin: Alignment.topLeft,
// //           end: Alignment.bottomRight,
// //           colors: [Color(0xFF103B93), Color(0xFF1679E5)],
// //         ),
// //         borderRadius: BorderRadius.circular(18),
// //         boxShadow: const [
// //           BoxShadow(
// //             color: Color(0x241662C4),
// //             blurRadius: 15,
// //             offset: Offset(0, 6),
// //           ),
// //         ],
// //       ),
// //       child: Row(
// //         children: [
// //           Container(
// //             height: 45,
// //             width: 45,
// //             decoration: BoxDecoration(
// //               color: const Color(0x28FFFFFF),
// //               borderRadius: BorderRadius.circular(14),
// //             ),
// //             child: const Icon(Icons.fact_check_outlined,
// //                 color: Colors.white, size: 25),
// //           ),
// //           const SizedBox(width: 12),
// //           Expanded(
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 const Text(
// //                   'QUALITY INSPECTION',
// //                   style: TextStyle(
// //                     color: Color(0xFFCFDEFF),
// //                     fontSize: 10,
// //                     fontWeight: FontWeight.w800,
// //                     letterSpacing: 1.1,
// //                   ),
// //                 ),
// //                 const SizedBox(height: 3),
// //                 const Text(
// //                   'Test Result Entry',
// //                   maxLines: 1,
// //                   overflow: TextOverflow.ellipsis,
// //                   style: TextStyle(
// //                     color: Colors.white,
// //                     fontSize: 18,
// //                     fontWeight: FontWeight.w800,
// //                   ),
// //                 ),
// //                 const SizedBox(height: 2),
// //                 Text(
// //                   'Review and submit results individually',
// //                   maxLines: 1,
// //                   overflow: TextOverflow.ellipsis,
// //                   style: TextStyle(
// //                     color: Colors.white.withValues(alpha: 0.82),
// //                     fontSize: 10.5,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _filtersPanel({required bool keyboardOpen}) {
// //     return Container(
// //       padding: const EdgeInsets.all(13),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(18),
// //         border: Border.all(color: _line),
// //         boxShadow: const [
// //           BoxShadow(
// //             color: Color(0x0C274467),
// //             blurRadius: 16,
// //             offset: Offset(0, 5),
// //           ),
// //         ],
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         mainAxisSize: MainAxisSize.min,
// //         children: [
// //           // Material TabBar replaces the old ChoiceChips. It changes the
// //           // organization category; all filter and submit logic stays intact.
// //           IgnorePointer(
// //             ignoring: _isOrgLoading ||
// //                 _isLoading ||
// //                 _isSubmitting ||
// //                 _isSampleLoading,
// //             child: TabBar(
// //               controller: _organizationTabController,
// //               isScrollable: false,
// //               indicatorSize: TabBarIndicatorSize.tab,
// //               indicatorColor: _blue,
// //               indicatorWeight: 3,
// //               dividerColor: _line,
// //               labelColor: _blue,
// //               unselectedLabelColor: _muted,
// //               labelPadding: const EdgeInsets.symmetric(horizontal: 2),
// //               labelStyle: const TextStyle(
// //                 fontSize: 12.5,
// //                 fontWeight: FontWeight.w800,
// //               ),
// //               unselectedLabelStyle: const TextStyle(
// //                 fontSize: 12.5,
// //                 fontWeight: FontWeight.w500,
// //               ),
// //               onTap: (index) {
// //                 FocusManager.instance.primaryFocus?.unfocus();
// //                 _onOrganizationTypeChanged(_organizationTypes[index]);
// //               },
// //               tabs: const [
// //                 Tab(
// //                   height: 42,
// //                   child: FittedBox(
// //                     fit: BoxFit.scaleDown,
// //                     child: Text('Inventory / PSI', maxLines: 1),
// //                   ),
// //                 ),
// //                 Tab(
// //                   height: 42,
// //                   child: Text('Batch'),
// //                 ),
// //                 Tab(
// //                   height: 42,
// //                   child: Text('Supplier'),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           const SizedBox(height: 8),
// //           Column(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               // _fieldHeading('ORGANIZATION', Icons.apartment_rounded),
// //               // const SizedBox(height: 6),
// //               CustomDropdownSearch<_QualityOrganization>(
// //                 hintText: _isOrgLoading
// //                     ? 'Loading Orgs...'
// //                     : _orgLoadError != null
// //                     ? 'Org load failed'
// //                     : _organizations.isEmpty
// //                     ? 'No Orgs'
// //                     : 'Select Org',
// //                 value: _selectedOrganization,
// //                 enabled: _organizations.isNotEmpty &&
// //                     !_isOrgLoading &&
// //                     !_isLoading &&
// //                     !_isSubmitting,
// //                 items: _organizations,
// //                 onChanged: (org) {
// //                   FocusManager.instance.primaryFocus?.unfocus();
// //                   _onOrganizationChanged(org);
// //                 },
// //               ),
// //             ],
// //           ),
// //
// //           // Selecting a sample loads its test list immediately.
// //           // The separate arrow/load button is no longer needed.
// //           const SizedBox(height: 6),
// //           CustomDropdownSearch<_QualitySampleId>(
// //             hintText: _selectedOrganization == null
// //                 ? 'Select Sample No'
// //                 : _isSampleLoading
// //                 ? 'Loading...'
// //                 : _sampleLoadError != null
// //                 ? 'Load failed'
// //             // : _sampleIds.length <= 1
// //             // ? 'All Samples'
// //                 : 'Select Sample',
// //             value: _selectedSample,
// //             enabled: _selectedOrganization != null &&
// //                 _sampleIds.isNotEmpty &&
// //                 !_isSampleLoading &&
// //                 !_isLoading &&
// //                 !_isSubmitting,
// //             items: _sampleIds,
// //             onChanged: (sample) {
// //               FocusManager.instance.primaryFocus?.unfocus();
// //               setState(() {
// //                 _selectedSample = sample;
// //                 _results = [];
// //                 _totalRecords = 0;
// //                 _error = null;
// //               });
// //               // Uses the existing GET API with the newly selected sample ID.
// //               _loadResults();
// //             },
// //           ),
// //           // if (_selectedSample?.sampleId != null) ...[
// //           //   const SizedBox(height: 12),
// //           //   _selectedItemDetails(),
// //           // ],
// //           // const SizedBox(height: 12),
// //           // TextField(
// //           //   controller: _searchController,
// //           //   textInputAction: TextInputAction.search,
// //           //   onChanged: (value) => setState(() => _search = value),
// //           //   onSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus(),
// //           //   style: const TextStyle(fontSize: 13.5, color: _ink),
// //           //   decoration: InputDecoration(
// //           //     hintText: 'Search sample, item, test...',
// //           //     hintStyle: const TextStyle(fontSize: 13, color: _muted),
// //           //     prefixIcon: const Icon(Icons.search_rounded, color: _blue, size: 22),
// //           //     suffixIcon: _search.isNotEmpty
// //           //         ? IconButton(
// //           //       tooltip: 'Clear search',
// //           //       icon: const Icon(Icons.close_rounded, size: 19),
// //           //       onPressed: () {
// //           //         _searchController.clear();
// //           //         setState(() => _search = '');
// //           //       },
// //           //     )
// //           //         : null,
// //           //     filled: true,
// //           //     fillColor: _canvas,
// //           //     contentPadding: const EdgeInsets.symmetric(vertical: 12),
// //           //     isDense: true,
// //           //     border: _inputBorder(_line),
// //           //     enabledBorder: _inputBorder(_line),
// //           //     focusedBorder: _inputBorder(_blue, width: 1.5),
// //           //   ),
// //           // ),
// //
// //           if (_orgLoadError != null)
// //             _retryMessage(
// //               'Organization list failed: $_orgLoadError',
// //               _isOrgLoading ? null : _loadOrganizationList,
// //             ),
// //           if (_sampleLoadError != null && _selectedOrganization != null)
// //             _retryMessage(
// //               'Sample IDs failed: $_sampleLoadError',
// //               _isSampleLoading
// //                   ? null
// //                   : () => _loadSampleIds(_selectedOrganization!.organizationId),
// //             ),
// //           // if (_selectedOrganization != null && !keyboardOpen)
// //           //   Align(
// //           //     alignment: Alignment.centerRight,
// //           //     child: TextButton.icon(
// //           //       style: TextButton.styleFrom(
// //           //         minimumSize: const Size(0, 27),
// //           //         padding: const EdgeInsets.symmetric(horizontal: 4),
// //           //         tapTargetSize: MaterialTapTargetSize.shrinkWrap,
// //           //         foregroundColor: _muted,
// //           //       ),
// //           //       onPressed: (_isLoading || _isSubmitting)
// //           //           ? null
// //           //           : () => _onOrganizationChanged(null),
// //           //       icon: const Icon(Icons.restart_alt_rounded, size: 16),
// //           //       label: const Text('Clear filters', style: TextStyle(fontSize: 11)),
// //           //     ),
// //           //   ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   // Show the selected sample's item name, code and quantity together
// //   // in one text sentence above the search bar. Long names wrap naturally.
// //   Widget _selectedItemDetails() {
// //     final selected = _selectedSample!;
// //     _QualityTestResult? matchingResult;
// //     for (final result in _results) {
// //       if (result.sampleId == selected.sampleId.toString()) {
// //         matchingResult = result;
// //         break;
// //       }
// //     }
// //
// //     final itemName = selected.itemName.trim().isNotEmpty
// //         ? selected.itemName.trim()
// //         : (matchingResult?.itemName ?? '').trim();
// //     final itemCode = selected.itemCode.trim().isNotEmpty
// //         ? selected.itemCode.trim()
// //         : (matchingResult?.itemCode ?? '').trim();
// //     final quantity = selected.itemQty.trim().isNotEmpty
// //         ? selected.itemQty.trim()
// //         : (matchingResult?.sampleQty ?? '').trim();
// //     final quantityUom = selected.itemQtyUom.trim().isNotEmpty
// //         ? selected.itemQtyUom.trim()
// //         : (matchingResult?.sampleQtyUom ?? '').trim();
// //     final quantityText = quantity.isEmpty
// //         ? 'Not available'
// //         : quantityUom.isEmpty ? quantity : '$quantity $quantityUom';
// //
// //     final detailText = 'Selected Item: '
// //         '${itemName.isEmpty ? 'Not available' : itemName}  |  '
// //         'Item Code: ${itemCode.isEmpty ? 'Not available' : itemCode}  |  '
// //         'Quantity: $quantityText';
// //
// //     return Container(
// //       width: double.infinity,
// //       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
// //       decoration: BoxDecoration(
// //         color: _canvas,
// //         borderRadius: BorderRadius.circular(12),
// //         border: Border.all(color: _line),
// //       ),
// //       child: Row(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           const Icon(Icons.inventory_2_outlined, size: 18, color: _blue),
// //           const SizedBox(width: 8),
// //           Expanded(
// //             child: Text(
// //               detailText,
// //               softWrap: true,
// //               style: const TextStyle(
// //                 color: _ink,
// //                 fontSize: 12,
// //                 height: 1.35,
// //                 fontWeight: FontWeight.w600,
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _fieldHeading(String text, IconData icon) => Row(
// //     mainAxisSize: MainAxisSize.min,
// //     children: [
// //       Icon(icon, size: 13, color: _muted),
// //       const SizedBox(width: 4),
// //       Flexible(
// //         child: Text(
// //           text,
// //           maxLines: 1,
// //           overflow: TextOverflow.ellipsis,
// //           style: const TextStyle(
// //             fontSize: 10,
// //             fontWeight: FontWeight.w800,
// //             letterSpacing: 0.6,
// //             color: _muted,
// //           ),
// //         ),
// //       ),
// //     ],
// //   );
// //
// //   Widget _retryMessage(String message, VoidCallback? onRetry) {
// //     return Padding(
// //       padding: const EdgeInsets.only(top: 6),
// //       child: TextButton.icon(
// //         onPressed: onRetry,
// //         icon: const Icon(Icons.refresh_rounded, size: 16),
// //         label: Text(message, maxLines: 1, overflow: TextOverflow.ellipsis),
// //         style: TextButton.styleFrom(
// //           foregroundColor: const Color(0xFFB54A2D),
// //           textStyle: const TextStyle(fontSize: 11),
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _resultToolbar(int visibleCount) {
// //     return Row(
// //       children: [
// //         Container(
// //           height: 30,
// //           width: 30,
// //           decoration: BoxDecoration(
// //             color: const Color(0xFFE4EDFF),
// //             borderRadius: BorderRadius.circular(9),
// //           ),
// //           child: const Icon(Icons.format_list_bulleted_rounded,
// //               color: _blue, size: 18),
// //         ),
// //         const SizedBox(width: 8),
// //         const Text(
// //           'Test Results',
// //           style: TextStyle(
// //             fontWeight: FontWeight.w800,
// //             color: _ink,
// //             fontSize: 14,
// //           ),
// //         ),
// //         const SizedBox(width: 8),
// //         Container(
// //           padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
// //           decoration: BoxDecoration(
// //             color: const Color(0xFFE3ECFC),
// //             borderRadius: BorderRadius.circular(20),
// //           ),
// //           child: Text(
// //             '$visibleCount / $_totalRecords',
// //             style: const TextStyle(
// //               fontSize: 11,
// //               fontWeight: FontWeight.w800,
// //               color: _blue,
// //             ),
// //           ),
// //         ),
// //         const Spacer(),
// //         IconButton(
// //           tooltip: 'Refresh results',
// //           onPressed: (_isLoading || _isSubmitting) ? null : _loadResults,
// //           style: IconButton.styleFrom(
// //             backgroundColor: Colors.white,
// //             foregroundColor: _blue,
// //             side: const BorderSide(color: _line),
// //           ),
// //           icon: const Icon(Icons.refresh_rounded, size: 20),
// //         ),
// //       ],
// //     );
// //   }
// //
// //   Widget _emptyResults(bool hasFilters) {
// //     return ListView(
// //       physics: const AlwaysScrollableScrollPhysics(),
// //       children: [
// //         const SizedBox(height: 40),
// //         Center(
// //           child: Container(
// //             height: 72,
// //             width: 72,
// //             decoration: const BoxDecoration(
// //               shape: BoxShape.circle,
// //               color: Color(0xFFE7EFFC),
// //             ),
// //             child: const Icon(Icons.fact_check_outlined,
// //                 color: _blue, size: 34),
// //           ),
// //         ),
// //         const SizedBox(height: 15),
// //         Center(
// //           child: Text(
// //             _isLoading
// //                 ? 'Loading results...'
// //                 : !hasFilters
// //                 ? 'Choose an organization to begin'
// //                 : 'No test results found',
// //             style: const TextStyle(
// //               color: _ink,
// //               fontSize: 14,
// //               fontWeight: FontWeight.w700,
// //             ),
// //           ),
// //         ),
// //         const SizedBox(height: 5),
// //         Center(
// //           child: Text(
// //             !hasFilters
// //                 ? 'Select organization and sample to load tests'
// //                 : 'Try another sample or refresh the list',
// //             textAlign: TextAlign.center,
// //             style: const TextStyle(color: _muted, fontSize: 11),
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// //
// //   Widget _resultCard(_QualityTestResult item) {
// //     final id = item.resultId!;
// //     final isNumber = item.testType == 'N';
// //     final isDropdown = item.testType == 'V';
// //     final supported = isNumber || isDropdown;
// //     final currentValue = _valueControllers[id]!.text.trim();
// //     final dropdownOptions = isDropdown
// //         ? item.dropdownOptions
// //         : const <_QualityTestOption>[];
// //     // Rebuild the dropdown whenever its exact R selection changes.
// //     final String? selectedDropdownValue = isDropdown &&
// //         dropdownOptions.any((option) => option.value == currentValue)
// //         ? currentValue
// //         : null;
// //     final edited = currentValue != (_originalValues[id] ?? '').trim();
// //     final status = item.status.toLowerCase();
// //     final Color statusBg;
// //     final Color statusFg;
// //     final IconData statusIcon;
// //     if (status.contains('reject') || status.contains('cancel')) {
// //       statusBg = const Color(0xFFFFEBE9);
// //       statusFg = const Color(0xFFB83239);
// //       statusIcon = Icons.cancel_outlined;
// //     } else if (status.contains('accept') || status.contains('complete')) {
// //       statusBg = const Color(0xFFE4F6EB);
// //       statusFg = const Color(0xFF18784C);
// //       statusIcon = Icons.check_circle_outline_rounded;
// //     } else if (status.contains('progress')) {
// //       statusBg = const Color(0xFFE1EFFF);
// //       statusFg = const Color(0xFF105FC7);
// //       statusIcon = Icons.timelapse_rounded;
// //     } else {
// //       statusBg = const Color(0xFFFFF1DB);
// //       statusFg = const Color(0xFF9F6214);
// //       statusIcon = Icons.schedule_rounded;
// //     }
// //
// //     return _SwipeToSaveCard(
// //       key: ValueKey<String>('qc-swipe-card-$id'),
// //       enabled: supported && !_isSubmitting && !_isLoading,
// //       loading: _submittingResultId == id,
// //       onSave: () => _submitResult(item),
// //       child: Container(
// //         key: ValueKey<String>('qc-result-$id'),
// //         decoration: BoxDecoration(
// //           color: const Color(0xFFE6F5FF), // Restore the previous light sky blue card.
// //           borderRadius: BorderRadius.circular(14),
// //           // Always show a blue border, even when the result is unchanged.
// //           border: Border.all(color: _blue, width: 1.5),
// //           boxShadow: const [
// //             BoxShadow(
// //               color: Color(0x0F253C5A),
// //               blurRadius: 10,
// //               offset: Offset(0, 3),
// //             ),
// //           ],
// //         ),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             Padding(
// //               padding: const EdgeInsets.fromLTRB(10, 9, 10, 8),
// //               child: Row(
// //                 children: [
// //                   Container(
// //                     height: 33,
// //                     width: 33,
// //                     decoration: BoxDecoration(
// //                       color: const Color(0xFFE8F0FF),
// //                       borderRadius: BorderRadius.circular(9),
// //                     ),
// //                     child: const Icon(Icons.biotech_rounded,
// //                         color: _blue, size: 19),
// //                   ),
// //                   const SizedBox(width: 5),
// //                   Expanded(
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         Text(
// //                           item.testName.isEmpty ? item.testCode : item.testName,
// //                           //maxLines: 2,
// //                           overflow: TextOverflow.ellipsis,
// //                           style: const TextStyle(
// //                             color: _ink,
// //                             fontSize: 18, // WhatsApp-style chat title.
// //                             height: 1.2,
// //                             fontWeight: FontWeight.w700,
// //                           ),
// //                         ),
// //                         const SizedBox(height: 2),
// //                         Text(
// //                           item.status,
// //                           maxLines: 1,
// //                           overflow: TextOverflow.ellipsis,
// //                           style: const TextStyle(
// //                             color: _muted,
// //                             fontSize: 14, // WhatsApp-style chat subtitle.
// //                             height: 1.2,
// //                             fontWeight: FontWeight.w400,
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                   const SizedBox(width: 5),
// //                   if (supported && _submittingResultId == id)
// //                     const SizedBox(
// //                       width: 18,
// //                       height: 18,
// //                       child: CircularProgressIndicator(strokeWidth: 2),
// //                     )
// //                   else if (supported)
// //                     const Icon(
// //                       Icons.swipe_right_alt_rounded,
// //                       size: 24,
// //                       color: _blue,
// //                     )
// //                   else
// //                     _tag(
// //                       item.testType.isEmpty ? 'Unknown' : item.testType,
// //                       const Color(0xFFF1F2F6),
// //                       _muted,
// //                     ),
// //                 ],
// //               ),
// //             ),
// //             const Divider(height: 1, thickness: 1, color: _line),
// //             Padding(
// //               padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
// //               child: Column(
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //
// //                   const SizedBox(height: 7),
// //
// //                   if (isDropdown)
// //                     DropdownButtonFormField<String>(
// //                       key: ValueKey<String>(
// //                           'qc-dropdown-$id-${selectedDropdownValue ?? 'none'}'),
// //                       initialValue: selectedDropdownValue,
// //                       isExpanded: true,
// //                       icon: const Icon(Icons.keyboard_arrow_down_rounded,
// //                           color: _blue),
// //                       items: dropdownOptions.map((option) {
// //                         return DropdownMenuItem<String>(
// //                           value: option.value,
// //                           child: Text(option.label,
// //                               maxLines: 1,
// //                               overflow: TextOverflow.ellipsis,
// //                               style: const TextStyle(color: _ink, fontSize: 16, fontWeight: FontWeight.w600)),
// //                         );
// //                       }).toList(),
// //                       onChanged: (dropdownOptions.isEmpty || _isSubmitting)
// //                           ? null
// //                           : (String? value) {
// //                         if (value == null) return;
// //                         setState(() =>
// //                         _valueControllers[id]!.text = value);
// //                       },
// //                       hint: const Text('Choose test result',
// //                           style: TextStyle(color: _muted, fontSize: 16)),
// //                       decoration: InputDecoration(
// //                         isDense: true,
// //                         filled: true,
// //                         fillColor: const Color(0xFFF8FAFE),
// //                         prefixIcon: const Icon(Icons.fact_check_outlined,
// //                             color: _blue, size: 18),
// //                         suffixIcon: currentValue.isNotEmpty && !_isSubmitting
// //                             ? IconButton(
// //                           tooltip: 'Clear test result',
// //                           icon: const Icon(Icons.close_rounded, size: 16),
// //                           onPressed: () => setState(() =>
// //                               _valueControllers[id]!.clear()),
// //                         )
// //                             : null,
// //                         contentPadding: const EdgeInsets.symmetric(
// //                             horizontal: 10, vertical: 9),
// //                         prefixIconConstraints: const BoxConstraints(
// //                             minWidth: 36, minHeight: 36),
// //                         suffixIconConstraints: const BoxConstraints(
// //                             minWidth: 36, minHeight: 36),
// //                         border: _inputBorder(_line),
// //                         enabledBorder: _inputBorder(_line),
// //                         focusedBorder: _inputBorder(_blue, width: 1.5),
// //                         // helperText: dropdownOptions.isEmpty
// //                         //     ? 'No options returned for Test ID ${item.testId}'
// //                         //     : currentValue.isNotEmpty &&
// //                         //     selectedDropdownValue == null
// //                         //     ? 'Current value "$currentValue" is not in the options'
// //                         //     : null,
// //                         // helperMaxLines: 2,
// //                       ),
// //                     )
// //                   else
// //                     TextField(
// //                       key: ValueKey<String>('qc-input-$id'),
// //                       controller: _valueControllers[id],
// //                       enabled: isNumber && !_isSubmitting,
// //                       keyboardType: isNumber
// //                           ? const TextInputType.numberWithOptions(
// //                           decimal: true, signed: true)
// //                           : TextInputType.text,
// //                       inputFormatters: isNumber
// //                           ? [
// //                         TextInputFormatter.withFunction(
// //                                 (oldValue, newValue) {
// //                               return RegExp(r'^-?\d*(\.\d*)?$')
// //                                   .hasMatch(newValue.text)
// //                                   ? newValue
// //                                   : oldValue;
// //                             }),
// //                       ]
// //                           : null,
// //                       onChanged: (_) => setState(() {}),
// //                       style: const TextStyle(color: _ink, fontSize: 12),
// //                       decoration: InputDecoration(
// //                         labelText: isNumber ? 'Numeric Result' : 'Result',
// //                         labelStyle: const TextStyle(color: _muted),
// //                         hintText: isNumber
// //                             ? 'Enter a number'
// //                             : 'Unsupported test type',
// //                         isDense: true,
// //                         filled: true,
// //                         fillColor: const Color(0xFFF8FAFE),
// //                         prefixIcon: Icon(
// //                             isNumber ? Icons.pin_outlined : Icons.edit_note_rounded,
// //                             color: _blue),
// //                         suffixIcon: edited
// //                             ? const Icon(Icons.edit_rounded, color: _blue, size: 17)
// //                             : null,
// //                         contentPadding: const EdgeInsets.symmetric(
// //                             horizontal: 10, vertical: 9),
// //                         prefixIconConstraints: const BoxConstraints(
// //                             minWidth: 36, minHeight: 36),
// //                         suffixIconConstraints: const BoxConstraints(
// //                             minWidth: 36, minHeight: 36),
// //                         border: _inputBorder(_line),
// //                         enabledBorder: _inputBorder(_line),
// //                         focusedBorder: _inputBorder(_blue, width: 1.5),
// //                         helperText: !supported
// //                             ? 'Unsupported TEST_TYPE: ${item.testType}'
// //                             : isNumber &&
// //                             (item.minValue.isNotEmpty ||
// //                                 item.maxValue.isNotEmpty)
// //                             ? 'Specification: ${item.minValue.isEmpty ? '—' : item.minValue} '
// //                             'to ${item.maxValue.isEmpty ? '—' : item.maxValue}'
// //                             '${item.unit.isEmpty ? '' : ' ${item.unit}'}'
// //                             : null,
// //                       ),
// //                     ),
// //                   const SizedBox(height: 10),
// //                   TextField(
// //                     key: ValueKey<String>('qc-remarks-$id'),
// //                     controller: _remarksControllers[id],
// //                     enabled: !_isSubmitting,
// //                     minLines: 1,
// //                     maxLines: 3,
// //                     textCapitalization: TextCapitalization.sentences,
// //                     textInputAction: TextInputAction.newline,
// //                     style: const TextStyle(color: _ink, fontSize: 13),
// //                     decoration: InputDecoration(
// //                       labelText: 'Remarks (Optional)',
// //                       hintText: 'Enter remarks for this test',
// //                       labelStyle: const TextStyle(color: _muted),
// //                       hintStyle: const TextStyle(color: _muted, fontSize: 12),
// //                       prefixIcon: const Icon(Icons.edit_note_rounded,
// //                           color: _blue, size: 20),
// //                       isDense: true,
// //                       filled: true,
// //                       fillColor: const Color(0xFFF8FAFE),
// //                       contentPadding: const EdgeInsets.symmetric(
// //                           horizontal: 10, vertical: 12),
// //                       border: _inputBorder(_line),
// //                       enabledBorder: _inputBorder(_line),
// //                       focusedBorder: _inputBorder(_blue, width: 1.5),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// //
// //   static OutlineInputBorder _inputBorder(Color color, {double width = 1}) =>
// //       OutlineInputBorder(
// //         borderRadius: BorderRadius.circular(12),
// //         borderSide: BorderSide(color: color, width: width),
// //       );
// //
// //   Widget _tag(String label, Color background, Color foreground,
// //       {IconData? icon}) {
// //     return Container(
// //       padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
// //       decoration: BoxDecoration(
// //         color: background,
// //         borderRadius: BorderRadius.circular(8),
// //       ),
// //       child: Row(
// //         mainAxisSize: MainAxisSize.min,
// //         children: [
// //           if (icon != null) ...[
// //             Icon(icon, size: 11.5, color: foreground),
// //             const SizedBox(width: 4),
// //           ],
// //           Text(
// //             label,
// //             style: TextStyle(
// //               color: foreground,
// //               fontSize: 10,
// //               fontWeight: FontWeight.w700,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// //
// // /// Drag the ENTIRE test-result card from left to right to save a single result.
// // /// No separate slider or submit button is rendered.
// // class _SwipeToSaveCard extends StatefulWidget {
// //   const _SwipeToSaveCard({
// //     super.key,
// //     required this.child,
// //     required this.enabled,
// //     required this.loading,
// //     required this.onSave,
// //   });
// //
// //   final Widget child;
// //   final bool enabled;
// //   final bool loading;
// //   final Future<void> Function() onSave;
// //
// //   @override
// //   State<_SwipeToSaveCard> createState() => _SwipeToSaveCardState();
// // }
// //
// // class _SwipeToSaveCardState extends State<_SwipeToSaveCard> {
// //   double _offset = 0;
// //   bool _isDragging = false;
// //   bool _saving = false;
// //
// //   bool get _canSwipe => widget.enabled && !widget.loading && !_saving;
// //
// //   @override
// //   void didUpdateWidget(covariant _SwipeToSaveCard oldWidget) {
// //     super.didUpdateWidget(oldWidget);
// //     if (!widget.enabled || widget.loading) {
// //       _offset = 0;
// //       _isDragging = false;
// //     }
// //   }
// //
// //   void _dragStart(DragStartDetails details) {
// //     if (!_canSwipe) return;
// //     setState(() => _isDragging = true);
// //   }
// //
// //   void _dragUpdate(DragUpdateDetails details, double width) {
// //     if (!_canSwipe || !_isDragging) return;
// //     setState(() {
// //       // Let the card itself slide; no track/thumb is involved.
// //       _offset = (_offset + details.delta.dx)
// //           .clamp(0.0, width * 0.85)
// //           .toDouble();
// //     });
// //   }
// //
// //   Future<void> _dragEnd(DragEndDetails details, double width) async {
// //     if (!_isDragging) return;
// //     // Require a deliberate swipe of most of the card's width.
// //     final shouldSave = _canSwipe && _offset >= width * 0.60;
// //     setState(() {
// //       _isDragging = false;
// //       _offset = 0; // Animate the whole card back to its starting position.
// //       if (shouldSave) _saving = true;
// //     });
// //     if (!shouldSave) return;
// //
// //     try {
// //       await widget.onSave(); // Existing per-result PUT API and validation.
// //     } finally {
// //       if (mounted) setState(() => _saving = false);
// //     }
// //   }
// //
// //   void _dragCancel() {
// //     if (!mounted) return;
// //     setState(() {
// //       _isDragging = false;
// //       _offset = 0;
// //     });
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     const amberInk = Color(0xFF9A6100);
// //     final canSwipe = _canSwipe;
// //
// //     return LayoutBuilder(
// //       builder: (context, constraints) {
// //         final width = constraints.maxWidth;
// //         final progress = width <= 0 ? 0.0 : (_offset / width).clamp(0.0, 1.0);
// //         return Column(
// //           mainAxisSize: MainAxisSize.min,
// //           children: [
// //             ClipRRect(
// //               borderRadius: BorderRadius.circular(14),
// //               child: Stack(
// //                 children: [
// //                   // Revealed when the whole card moves to the right.
// //                   Positioned.fill(
// //                     child: DecoratedBox(
// //                       decoration: BoxDecoration(
// //                         color: canSwipe
// //                             ? const Color(0xFFFFF0CF) // Light amber behind the card.
// //                             : const Color(0xFFFFF8EA),
// //                       ),
// //                       child: Align(
// //                         alignment: Alignment.centerLeft,
// //                         child: Padding(
// //                           padding: const EdgeInsets.symmetric(horizontal: 16),
// //                           child: Column(
// //                             mainAxisSize: MainAxisSize.min,
// //                             children: [
// //                               Icon(
// //                                 progress >= 0.60
// //                                     ? Icons.check_circle_rounded
// //                                     : Icons.save_outlined,
// //                                 color: amberInk,
// //                                 size: 27,
// //                               ),
// //                               const SizedBox(height: 3),
// //                               Text(
// //                                 progress >= 0.60 ? 'Release' : 'Save',
// //                                 style: const TextStyle(
// //                                   color: amberInk,
// //                                   fontSize: 11,
// //                                   fontWeight: FontWeight.w700,
// //                                 ),
// //                               ),
// //                             ],
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                   GestureDetector(
// //                     behavior: HitTestBehavior.translucent,
// //                     onHorizontalDragStart: canSwipe ? _dragStart : null,
// //                     onHorizontalDragUpdate:
// //                     canSwipe ? (d) => _dragUpdate(d, width) : null,
// //                     onHorizontalDragEnd:
// //                     canSwipe ? (d) => _dragEnd(d, width) : null,
// //                     onHorizontalDragCancel: canSwipe ? _dragCancel : null,
// //                     child: AnimatedContainer(
// //                       duration: _isDragging
// //                           ? Duration.zero
// //                           : const Duration(milliseconds: 220),
// //                       curve: Curves.easeOutCubic,
// //                       transform: Matrix4.translationValues(_offset, 0, 0),
// //                       child: widget.child,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ],
// //         );
// //       },
// //     );
// //   }
// // }
//
//
//
//
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:http/http.dart' as http;
//
// import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
//
// /// OPM-C-31: Quality Management result entry.
// ///
// /// GET /ords/rpro/quality_management/quality_management
// /// Optional: p_sample_id, p_organization_id; p_type defaults to INVENTORY.
// ///
// /// GET results: /ords/rpro/quality_management/quality_management.
// /// GET sample IDs/item details/test results: /ords/rpro/quality_management/quality_management.
// /// GET organizations: /ords/rpro/quality_management/org_management?p_type=... .
// /// PUT submit: /ords/rpro/quality_management/org_management (no query parameters).
// /// Selected dropdown R values / numeric results are submitted via the PUT API.
// class OpmC31Screen extends StatelessWidget {
//   const OpmC31Screen({
//     super.key,
//     required this.fromName,
//     this.appUser = '558701', // Match the provided API example; replace at call site with logged-in user.
//   });
//
//   static const String routeName = 'OPM-C-31-SCREEN';
//   static const String routePath = '/OPM-C-31-SCREEN';
//
//   final String fromName;
//   final String appUser;
//
//   @override
//   Widget build(BuildContext context) {
//     return OpmC31ScreenBody(fromName: fromName, appUser: appUser);
//   }
// }
//
// class OpmC31ScreenBody extends StatefulWidget {
//   const OpmC31ScreenBody({
//     super.key,
//     required this.fromName,
//     this.appUser = '558701', // Optional for existing direct OpmC31ScreenBody call sites.
//   });
//
//   final String fromName;
//   final String appUser;
//
//   @override
//   State<OpmC31ScreenBody> createState() => _OpmC31ScreenBodyState();
// }
//
// class _QualityTestResult {
//   const _QualityTestResult(this.raw);
//
//   final Map<String, dynamic> raw;
//
//   int? get resultId => _intOrNull(raw['RESULT_ID']);
//   String get sampleId => _str(raw['SAMPLE_ID']);
//   String get sampleNo => _str(raw['SAMPLE_NO']);
//   String get organizationId => _str(
//     raw['SAMPLE_ORGANIZATION_ID'] ?? raw['LAB_ORGANIZATION_ID'],
//   );
//   String get labOrgId => _str(raw['LAB_ORGANIZATION_ID']);
//   String get itemCode => _str(raw['ITEM_CODE']);
//   String get itemName => _str(raw['DESCRIPTION']);
//   String get testId => _str(raw['TEST_ID']);
//   String get testCode => _str(raw['TEST_CODE']);
//   String get testName {
//     final name = _str(raw['TEST_NAME']);
//     return name.isNotEmpty ? name : _str(raw['TEST_DESC']);
//   }
//
//   String get testType => _str(raw['TEST_TYPE']).trim().toUpperCase();
//   String get unit => _str(raw['TEST_UNIT']);
//   String get sampleQty => _str(raw['SAMPLE_QTY']);
//   String get sampleQtyUom => _str(raw['SAMPLE_QTY_UOM']);
//   String get status => _str(raw['STATUS']);
//   String get minValue => _str(raw['MIN_VALUE_NUM']);
//   String get maxValue => _str(raw['MAX_VALUE_NUM']);
//   String get originalValue => testType == 'N'
//       ? _str(raw['RESULT_VALUE_NUM'])
//       : _str(raw['RESULT_VALUE_CHAR']);
//
//   // Backend stores remarks in GMD.GMD_RESULTS.ATTRIBUTE1.
//   // GET may expose it directly as ATTRIBUTE1 or with a REMARKS alias.
//   bool get containsRemarksField =>
//       raw.containsKey('REMARKS') || raw.containsKey('ATTRIBUTE1') ||
//           raw.containsKey('RESULT_REMARKS') || raw.containsKey('RESULT_COMMENT') ||
//           raw.containsKey('remarks') || raw.containsKey('attribute1');
//
//   String get originalRemarks => _str(
//     raw['REMARKS'] ?? raw['ATTRIBUTE1'] ?? raw['RESULT_REMARKS'] ??
//         raw['RESULT_COMMENT'] ?? raw['remarks'] ?? raw['attribute1'],
//   );
//
//   // The updated GET API returns [{"D": "Pass", "R": "P"}, ...]
//   // INSIDE each result row, not as a separate root-level array.
//   // Ignore duplicate R values to avoid DropdownButton assertions.
//   List<_QualityTestOption> get dropdownOptions {
//     final source = raw['dropdown_options'];
//     if (source is! List) return const <_QualityTestOption>[];
//
//     final options = <_QualityTestOption>[];
//     final seenValues = <String>{};
//     for (final entry in source) {
//       if (entry is! Map) continue;
//       final value = _str(entry['R']).trim();
//       final label = _str(entry['D']).trim();
//       if (value.isEmpty || !seenValues.add(value)) continue;
//       options.add(_QualityTestOption(
//         value: value,
//         label: label.isEmpty ? value : label,
//       ));
//     }
//     return options;
//   }
//
//   static String _str(Object? value) => value == null ? '' : value.toString();
//   static int? _intOrNull(Object? value) => int.tryParse(_str(value));
// }
//
// /// A single selectable value attached to a quality test.
// /// D is the user-visible description; R is saved to RESULT_VALUE_CHAR.
// class _QualityTestOption {
//   const _QualityTestOption({required this.label, required this.value});
//
//   final String label;
//   final String value;
// }
//
// /// A single organization returned by the Quality Management org API.
// /// API fields: D = code-name label, R = organization ID.
// class _QualityOrganization {
//   const _QualityOrganization({
//     required this.organizationId,
//     required this.displayName,
//   });
//
//   final int organizationId;
//   final String displayName;
//
//   @override
//   String toString() => displayName;
// }
//
// /// A distinct SAMPLE_ID returned by the Quality Management GET API.
// /// Item details come from the same result row(s).
// /// The null ID represents the "All Samples" dropdown option.
// class _QualitySampleId {
//   const _QualitySampleId(
//       this.sampleId, {
//         this.sampleNo = '',
//         this.itemCode = '',
//         this.itemName = '',
//         this.itemQty = '',
//         this.itemQtyUom = '',
//       });
//
//   final int? sampleId;
//   final String sampleNo;
//   final String itemCode;
//   final String itemName;
//   // These values come from SAMPLE_QTY and SAMPLE_QTY_UOM in the GET response.
//   final String itemQty;
//   final String itemQtyUom;
//
//   @override
//   String toString() {
//     // if (sampleId == null) return 'All Samples';
//     final quantity = itemQty.trim();
//     final uom = itemQtyUom.trim();
//     return [
//       // sampleId.toString(),
//       if (sampleNo.trim().isNotEmpty) ' ${sampleNo.trim()}: ${itemCode.trim()}',
//       // if (itemCode.trim().isNotEmpty) itemCode.trim(),
//       if (itemName.trim().isNotEmpty) itemName.trim(),
//       if (quantity.isNotEmpty)
//         'Qty: $quantity${uom.isNotEmpty ? ' $uom' : ''}',
//     ].join(' - ');
//   }
// }
//
// class _OpmC31ScreenBodyState extends State<OpmC31ScreenBody>
//     with SingleTickerProviderStateMixin {
//   // Keep all Quality Management calls on the SAME Oracle E501 environment.
//   // Mixing an AppConfig base URL with a fixed E501 submit endpoint can send
//   // a Sample No / RESULT_ID from another database to this PUT handler.
//   static const String _qualityBaseUrl = 'https://e501.sihirbox.com:8071';
//   static const String _apiPath =
//       '/ords/rpro/quality_management/quality_management';
//   static const String _organizationApiUrl =
//       '$_qualityBaseUrl/ords/rpro/quality_management/org_management';
//   // GET: org_management?p_type=INVENTORY|BATCH|SUPPLIER
//   // PUT: org_management (no query parameters).
//   static const String _submitApiUrl = _organizationApiUrl;
//
//   // Separate final disposition PUT API; DO NOT replace the existing result-submit endpoint.
//   static const String _finalSubmissionApiUrl = '$_qualityBaseUrl$_apiPath';
//
//   static const List<String> _organizationTypes = [
//     'INVENTORY',
//     'BATCH',
//     'SUPPLIER',
//   ];
//   String _selectedOrganizationType = 'INVENTORY';
//   late final TabController _organizationTabController;
//
//   _QualityOrganization? _selectedOrganization;
//   _QualitySampleId? _selectedSample;
//   List<_QualitySampleId> _sampleIds = [];
//   bool _isSampleLoading = false;
//   String? _sampleLoadError;
//   int _sampleFetchToken = 0;
//   final TextEditingController _searchController = TextEditingController();
//
//   // Controllers are keyed by RESULT_ID so scroll/rebuild/refresh preserves edits.
//   final Map<int, TextEditingController> _valueControllers = {};
//   final Map<int, String> _originalValues = {};
//   // Each result keeps its own optional remarks while scrolling or refreshing.
//   final Map<int, TextEditingController> _remarksControllers = {};
//   final Map<int, String> _originalRemarks = {};
//
//   List<_QualityTestResult> _results = [];
//   bool _isLoading = false;
//   bool _isSubmitting = false;
//   bool _isFinalSubmitting = false;
//   int? _submittingResultId;
//   String? _error;
//   String? _orgLoadError;
//   bool _isOrgLoading = false;
//   List<_QualityOrganization> _organizations = [];
//   String _search = '';
//   int _totalRecords = 0;
//
//   @override
//   void initState() {
//     super.initState();
//     _organizationTabController = TabController(
//       length: _organizationTypes.length,
//       vsync: this,
//       initialIndex: _organizationTypes.indexOf(_selectedOrganizationType),
//     );
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!mounted) return;
//       _loadOrganizationList();
//       // No result API call on entry: user must supply at least one filter.
//     });
//   }
//
//   // Load organizations for the selected Inventory / Batch / Supplier type.
//   // API: GET org_management?p_type=INVENTORY|BATCH|SUPPLIER
//   Future<void> _loadOrganizationList() async {
//     if (_isOrgLoading) return;
//     final requestedType = _selectedOrganizationType;
//     setState(() {
//       _isOrgLoading = true;
//       _orgLoadError = null;
//     });
//
//     try {
//       final uri = Uri.parse(_organizationApiUrl).replace(
//         queryParameters: {'p_type': requestedType},
//       );
//       debugPrint('[OPM-C-31][ORG] GET $uri');
//       final response = await http.get(
//         uri,
//         headers: const {
//           'Accept': 'application/json',
//           'Cache-Control': 'no-cache',
//           'Pragma': 'no-cache',
//         },
//       ).timeout(const Duration(seconds: 45));
//
//       final body = utf8.decode(response.bodyBytes);
//       final trimmed = body.trimLeft().toLowerCase();
//       if (trimmed.startsWith('<!doctype') || trimmed.startsWith('<html')) {
//         throw const FormatException('Organization API returned HTML instead of JSON.');
//       }
//       if (response.statusCode < 200 || response.statusCode >= 300) {
//         throw Exception('HTTP ${response.statusCode}: ${_shortError(body)}');
//       }
//
//       final decoded = jsonDecode(body);
//       if (decoded is! Map<String, dynamic>) {
//         throw const FormatException('Invalid organization response.');
//       }
//       final statusCode = int.tryParse('${decoded['status_code']}');
//       if (statusCode != 200) {
//         throw Exception(decoded['error_message'] ??
//             decoded['message'] ?? 'Organization API error');
//       }
//       if (decoded['data'] is! List) {
//         throw const FormatException('Organization response has no data array.');
//       }
//
//       final loaded = <_QualityOrganization>[];
//       final seenIds = <int>{};
//       final rawOrganizations = decoded['data'] as List;
//       for (final raw in rawOrganizations) {
//         if (raw is! Map) continue;
//         final id = int.tryParse('${raw['R']}');
//         final label = (raw['D'] ?? '').toString().trim();
//         if (id == null || id <= 0 || label.isEmpty || !seenIds.add(id)) {
//           continue;
//         }
//         loaded.add(_QualityOrganization(
//           organizationId: id,
//           displayName: label,
//         ));
//       }
//       if (rawOrganizations.isNotEmpty && loaded.isEmpty) {
//         throw const FormatException('Organization D/R fields are invalid.');
//       }
//       debugPrint('[OPM-C-31][ORG] type=$requestedType, loaded=${loaded.length}');
//
//       if (!mounted || requestedType != _selectedOrganizationType) return;
//       setState(() {
//         _organizations = loaded;
//         // Preserve the selected organization after a refresh, if it still exists.
//         final selectedId = _selectedOrganization?.organizationId;
//         _selectedOrganization = null;
//         if (selectedId != null) {
//           for (final organization in loaded) {
//             if (organization.organizationId == selectedId) {
//               _selectedOrganization = organization;
//               break;
//             }
//           }
//         }
//         if (_selectedOrganization == null) {
//           ++_sampleFetchToken;
//           _selectedSample = null;
//           _sampleIds = [];
//           _sampleLoadError = null;
//           _isSampleLoading = false;
//           _results = [];
//           _totalRecords = 0;
//         }
//       });
//     } catch (error) {
//       if (!mounted || requestedType != _selectedOrganizationType) return;
//       setState(() {
//         _orgLoadError = error.toString();
//         _organizations = [];
//         _selectedOrganization = null;
//         ++_sampleFetchToken;
//         _selectedSample = null;
//         _sampleIds = [];
//         _isSampleLoading = false;
//         _sampleLoadError = null;
//         _results = [];
//         _totalRecords = 0;
//       });
//     } finally {
//       if (mounted) setState(() => _isOrgLoading = false);
//     }
//   }
//
//   // Changing type resets org-specific selections and loads only that type.
//   void _onOrganizationTypeChanged(String type) {
//     if (_selectedOrganizationType == type ||
//         !_organizationTypes.contains(type) ||
//         _isOrgLoading ||
//         _isLoading ||
//         _isSubmitting ||
//         _isSampleLoading) {
//       return;
//     }
//     ++_sampleFetchToken; // Ignore any late sample-list response.
//     setState(() {
//       _selectedOrganizationType = type;
//       _organizations = [];
//       _selectedOrganization = null;
//       _selectedSample = null;
//       _sampleIds = [];
//       _sampleLoadError = null;
//       _isSampleLoading = false;
//       _results = [];
//       _totalRecords = 0;
//       _error = null;
//       _orgLoadError = null;
//     });
//     _loadOrganizationList();
//   }
//
//   void _onOrganizationChanged(_QualityOrganization? organization) {
//     final oldId = _selectedOrganization?.organizationId;
//     final newId = organization?.organizationId;
//     if (oldId == newId) return;
//
//     // Invalidate any sample-lookup response from the previously selected org.
//     ++_sampleFetchToken;
//     setState(() {
//       _selectedOrganization = organization;
//       _selectedSample = null;
//       _sampleIds = [];
//       _sampleLoadError = null;
//       _isSampleLoading = false;
//       _results = [];
//       _totalRecords = 0;
//       _error = null;
//     });
//
//     if (newId != null) {
//       _loadSampleIds(newId);
//     }
//   }
//
//   /// GET /quality_management?p_organization_id=<selected-org>&p_type=<selected-type>
//   /// The API returns test/result rows (e.g. 79 rows), not one row per
//   /// sample. Deduplicate by SAMPLE_ID and collect item metadata so each
//   /// sample appears exactly once in the dropdown.
//   /// No DELETE request is needed to build the sample list.
//   Future<void> _loadSampleIds(int organizationId) async {
//     final requestToken = ++_sampleFetchToken;
//     setState(() {
//       _isSampleLoading = true;
//       _sampleLoadError = null;
//     });
//
//     try {
//       final uri = Uri.parse('$_qualityBaseUrl$_apiPath').replace(
//         queryParameters: {
//           'p_organization_id': organizationId.toString(),
//           'p_type': _selectedOrganizationType,
//         },
//       );
//       final response = await http.get(
//         uri,
//         headers: const {'Accept': 'application/json'},
//       ).timeout(const Duration(seconds: 45));
//
//       final body = utf8.decode(response.bodyBytes);
//       final trimmed = body.trimLeft().toLowerCase();
//       if (trimmed.startsWith('<!doctype') || trimmed.startsWith('<html')) {
//         throw const FormatException('Sample API returned HTML instead of JSON.');
//       }
//       if (response.statusCode < 200 || response.statusCode >= 300) {
//         throw Exception('GET HTTP ${response.statusCode}: ${_shortError(body)}');
//       }
//
//       final decoded = jsonDecode(body);
//       if (decoded is! Map<String, dynamic>) {
//         throw const FormatException('Invalid sample API response.');
//       }
//       if (int.tryParse('${decoded['status_code']}') != 200) {
//         throw Exception(
//           decoded['error_message'] ?? decoded['message'] ?? 'Sample API error',
//         );
//       }
//       final rows = decoded['data'];
//       if (rows is! List) {
//         throw const FormatException('Sample API response has no data array.');
//       }
//
//       // One sample may have many TEST_ID / RESULT_ID records.
//       final samplesById = <int, _QualitySampleId>{};
//       for (final row in rows) {
//         if (row is! Map) continue;
//         final sampleId = int.tryParse('${row['SAMPLE_ID'] ?? ''}');
//         if (sampleId == null) continue;
//
//         final existing = samplesById[sampleId];
//         final no = (row['SAMPLE_NO'] ?? '').toString().trim();
//         final code = (row['ITEM_CODE'] ?? '').toString().trim();
//         final name = (row['DESCRIPTION'] ?? row['ITEM_NAME'] ?? '')
//             .toString()
//             .trim();
//         final qty = (row['SAMPLE_QTY'] ?? '').toString().trim();
//         final uom = (row['SAMPLE_QTY_UOM'] ?? '').toString().trim();
//         // If one test row lacks e.g. SAMPLE_QTY, use a later row that has it.
//         samplesById[sampleId] = _QualitySampleId(
//           sampleId,
//           sampleNo: existing?.sampleNo.isNotEmpty == true ? existing!.sampleNo : no,
//           itemCode: existing?.itemCode.isNotEmpty == true ? existing!.itemCode : code,
//           itemName: existing?.itemName.isNotEmpty == true ? existing!.itemName : name,
//           itemQty: existing?.itemQty.isNotEmpty == true ? existing!.itemQty : qty,
//           itemQtyUom: existing?.itemQtyUom.isNotEmpty == true ? existing!.itemQtyUom : uom,
//         );
//       }
//
//       if (!mounted || requestToken != _sampleFetchToken ||
//           _selectedOrganization?.organizationId != organizationId) {
//         return;
//       }
//       final sampleIds = samplesById.keys.toList()..sort();
//       final priorId = _selectedSample?.sampleId;
//       setState(() {
//         _sampleIds = [
//           ...sampleIds.map((id) => samplesById[id]!),
//         ];
//         // Retain the selected ID when refreshing the same organization.
//         _selectedSample = null;
//         if (priorId != null) {
//           for (final option in _sampleIds) {
//             if (option.sampleId == priorId) {
//               _selectedSample = option;
//               break;
//             }
//           }
//         }
//       });
//     } catch (error) {
//       if (!mounted || requestToken != _sampleFetchToken ||
//           _selectedOrganization?.organizationId != organizationId) {
//         return;
//       }
//       setState(() {
//         _sampleLoadError = error.toString();
//         _sampleIds = [];
//         _selectedSample = null;
//       });
//     } finally {
//       if (mounted && requestToken == _sampleFetchToken) {
//         setState(() => _isSampleLoading = false);
//       }
//     }
//   }
//
//   @override
//   void dispose() {
//     _organizationTabController.dispose();
//     _searchController.dispose();
//     for (final controller in _valueControllers.values) {
//       controller.dispose();
//     }
//     for (final controller in _remarksControllers.values) {
//       controller.dispose();
//     }
//     super.dispose();
//   }
//
//   Uri _endpoint() {
//     final parameters = <String, String>{
//       'p_type': _selectedOrganizationType,
//     };
//     final sampleId = _selectedSample?.sampleId?.toString() ?? '';
//     final orgId = _selectedOrganization?.organizationId.toString() ?? '';
//     if (sampleId.isNotEmpty) parameters['p_sample_id'] = sampleId;
//     if (orgId.isNotEmpty) parameters['p_organization_id'] = orgId;
//
//     return Uri.parse('$_qualityBaseUrl$_apiPath').replace(
//       queryParameters: parameters,
//     );
//   }
//
//   Future<void> _loadResults() async {
//     if (_isLoading) return;
//
//     final sampleId = _selectedSample?.sampleId?.toString() ?? '';
//     final orgId = _selectedOrganization?.organizationId.toString() ?? '';
//
//     // Match the GET API rule: all filters empty means no records.
//     if (sampleId.isEmpty && orgId.isEmpty) {
//       if (mounted) {
//         setState(() {
//           _results = [];
//           _totalRecords = 0;
//           _error = null;
//         });
//       }
//       return;
//     }
//
//     if ((sampleId.isNotEmpty && int.tryParse(sampleId) == null) ||
//         (orgId.isNotEmpty && int.tryParse(orgId) == null)) {
//       setState(() {
//         _error = 'Invalid Sample ID or Organization ID.';
//       });
//       return;
//     }
//
//     FocusManager.instance.primaryFocus?.unfocus();
//     setState(() {
//       _isLoading = true;
//       _error = null;
//     });
//
//     try {
//       final response = await http.get(
//         _endpoint(),
//         headers: const {'Accept': 'application/json'},
//       ).timeout(const Duration(seconds: 45));
//
//       final body = utf8.decode(response.bodyBytes);
//       final trimmed = body.trimLeft().toLowerCase();
//       if (trimmed.startsWith('<!doctype') || trimmed.startsWith('<html')) {
//         throw const FormatException('Server returned HTML instead of JSON.');
//       }
//       if (response.statusCode < 200 || response.statusCode >= 300) {
//         throw Exception('HTTP ${response.statusCode}: ${_shortError(body)}');
//       }
//
//       final decoded = jsonDecode(body);
//       if (decoded is! Map<String, dynamic>) {
//         throw const FormatException('Unexpected response: JSON object expected.');
//       }
//       final status = int.tryParse('${decoded['status_code']}') ?? 500;
//       if (status != 200) {
//         throw Exception(
//           decoded['error_message'] ?? decoded['message'] ?? 'Database error',
//         );
//       }
//       if (decoded['data'] is! List) {
//         throw const FormatException('Response does not contain a data array.');
//       }
//
//       final loaded = <_QualityTestResult>[];
//       final seenIds = <int>{};
//       for (final record in decoded['data'] as List) {
//         if (record is! Map) continue;
//         final item = _QualityTestResult(Map<String, dynamic>.from(record));
//         final id = item.resultId;
//         if (id == null || !seenIds.add(id)) continue;
//
//         final controller = _valueControllers[id];
//         if (controller == null) {
//           _valueControllers[id] = TextEditingController(text: item.originalValue);
//           _originalValues[id] = item.originalValue;
//         } else if (controller.text == (_originalValues[id] ?? '')) {
//           // Refresh values only if the user has not edited that result.
//           controller.text = item.originalValue;
//           _originalValues[id] = item.originalValue;
//         }
//
//         final remarksController = _remarksControllers[id];
//         if (remarksController == null) {
//           _remarksControllers[id] =
//               TextEditingController(text: item.originalRemarks);
//           _originalRemarks[id] = item.originalRemarks;
//         } else if (item.containsRemarksField &&
//             remarksController.text == (_originalRemarks[id] ?? '')) {
//           // Only overwrite from Oracle if GET actually includes remarks.
//           // Otherwise keep the last successful locally-entered remarks.
//           remarksController.text = item.originalRemarks;
//           _originalRemarks[id] = item.originalRemarks;
//         }
//         loaded.add(item);
//       }
//
//       if (!mounted) return;
//       setState(() {
//         _results = loaded;
//         _totalRecords =
//             int.tryParse('${decoded['total_records']}') ?? loaded.length;
//       });
//     } catch (e) {
//       if (mounted) setState(() => _error = e.toString());
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }
//
//   String _shortError(String value) {
//     return value.length > 350 ? '${value.substring(0, 350)}...' : value;
//   }
//
//   List<_QualityTestResult> get _visibleResults {
//     final query = _search.toLowerCase().trim();
//     if (query.isEmpty) return _results;
//     return _results.where((item) {
//       return [
//         item.sampleId,
//         item.sampleNo,
//         item.organizationId,
//         item.itemCode,
//         item.itemName,
//         item.testName,
//         item.testCode,
//         item.testId,
//         item.status,
//       ].any((value) => value.toLowerCase().contains(query));
//     }).toList();
//   }
//
//   /// Submit exactly ONE result along with its optional Remarks field.
//   /// The approved ORDS PUT handler accepts result_value_{char,num}, remarks.
//   /// The existing APPS.XX_GMD_RESULTS_PROCEDURE is NOT modified by this page.
//   Future<void> _submitResult(_QualityTestResult item) async {
//     if (_isSubmitting || _isLoading) return;
//
//     final id = item.resultId;
//     final resultController = id == null ? null : _valueControllers[id];
//     if (id == null || resultController == null) return;
//
//     final value = resultController.text.trim();
//     final remarks = _remarksControllers[id]?.text.trim() ?? '';
//     final originalRemarks = (_originalRemarks[id] ?? '').trim();
//     // Sending remarks:'' explicitly CLEARS a previously saved remark;
//     // omitting remarks preserves the existing database value.
//     final sendRemarks = remarks.isNotEmpty || remarks != originalRemarks;
//
//     void showSubmitError(String message) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(message), duration: const Duration(seconds: 8)),
//       );
//     }
//
//     final orgId = int.tryParse(item.organizationId);
//     final testId = int.tryParse(item.testId);
//     final sampleNo = item.sampleNo.trim();
//     if (orgId == null || orgId <= 0 || testId == null || testId <= 0 ||
//         sampleNo.isEmpty) {
//       showSubmitError('Missing Organization ID, Test ID, or Sample No.');
//       return;
//     }
//
//     if (sendRemarks && utf8.encode(remarks).length > 240) {
//       showSubmitError('Remarks can contain at most 240 UTF-8 bytes. '
//           'Bangla characters usually use multiple bytes.');
//       return;
//     }
//
//     num? numericValue;
//     if (item.testType == 'V') {
//       final unchangedValue =
//           value.isNotEmpty && value == (_originalValues[id] ?? '').trim();
//       if (!unchangedValue &&
//           !item.dropdownOptions.any((option) => option.value == value)) {
//         showSubmitError('Select a valid result for ${item.testName}.');
//         return;
//       }
//       if (value.isEmpty) {
//         showSubmitError('Select a result for ${item.testName}.');
//         return;
//       }
//     } else if (item.testType == 'N') {
//       if (value.isNotEmpty) {
//         numericValue = num.tryParse(value);
//         if (numericValue == null || !numericValue.isFinite) {
//           showSubmitError('Enter a valid number for ${item.testName}.');
//           return;
//         }
//       }
//       // Numeric result_value_num:null is supported by this ORDS handler.
//     } else {
//       showSubmitError('Unsupported TEST_TYPE: ${item.testType}');
//       return;
//     }
//
//     // Exactly ONE row per swipe. SAMPLE_NO is not the numeric SAMPLE_ID.
//     final requestBody = <String, dynamic>{
//       'organization_id': orgId,
//       'sample_no': sampleNo,
//       'results': [
//         <String, dynamic>{
//           'result_id': id,
//           'test_id': testId,
//           if (item.testType == 'V') 'result_value_char': value,
//           if (item.testType == 'N') 'result_value_num': numericValue,
//           if (sendRemarks) 'remarks': remarks,
//         },
//       ],
//     };
//
//     FocusManager.instance.primaryFocus?.unfocus();
//     setState(() {
//       _isSubmitting = true;
//       _submittingResultId = id;
//     });
//
//     try {
//       debugPrint('[OPM-C-31][SUBMIT] PUT $_submitApiUrl');
//       debugPrint('[OPM-C-31][SUBMIT] RESULT_ID=$id, TEST_ID=$testId, '
//           'ORG_ID=$orgId, SAMPLE_NO=$sampleNo, remarksBytes=${utf8.encode(remarks).length}');
//       final response = await http.put(
//         Uri.parse(_submitApiUrl),
//         headers: const {
//           'Accept': 'application/json',
//           'Content-Type': 'application/json; charset=utf-8',
//         },
//         body: jsonEncode(requestBody),
//       ).timeout(const Duration(seconds: 60));
//
//       final body = utf8.decode(response.bodyBytes);
//       final trimmed = body.trimLeft().toLowerCase();
//       // ORDS-25001 returns an HTML page, not a JSON error object.
//       if (trimmed.startsWith('<!doctype') || trimmed.startsWith('<html')) {
//         final code = RegExp(r'ORDS-\d+').firstMatch(body)?.group(0);
//         throw Exception('HTTP ${response.statusCode}: '
//             '${code ?? 'Oracle ORDS error'}. '
//             'PUT handler failed on the server; check ORDS logs and XXCUST '
//             'database privileges.');
//       }
//
//       dynamic decoded;
//       try {
//         decoded = jsonDecode(body);
//       } on FormatException {
//         throw Exception('PUT HTTP ${response.statusCode}: '
//             'Non-JSON response: ${_shortError(body)}');
//       }
//       if (decoded is! Map<String, dynamic>) {
//         throw const FormatException('Result Submit API must return a JSON object.');
//       }
//
//       final status = int.tryParse('${decoded['status_code']}');
//       if (response.statusCode < 200 || response.statusCode >= 300 ||
//           status != 200) {
//         final stage = decoded['stage']?.toString();
//         final code = decoded['error_code']?.toString();
//         final message = (decoded['error_message'] ??
//             decoded['message'] ?? 'Unknown Oracle error').toString();
//         throw Exception('HTTP ${response.statusCode}'
//             '${stage == null ? '' : ' | Stage: $stage'}'
//             '${code == null ? '' : ' | SQLCODE: $code'} | $message');
//       }
//
//       final updatedRecords = int.tryParse('${decoded['updated_records']}');
//       if (updatedRecords != 1) {
//         throw StateError('Submit API returned updated_records='
//             '${decoded['updated_records']} (expected 1).');
//       }
//
//       // A successful response from the backend confirms ONE row updated.
//       _originalValues[id] = value;
//       if (sendRemarks) _originalRemarks[id] = remarks;
//       if (!mounted) return;
//       setState(() {});
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('${item.testName} (Result #$id) submitted successfully.')),
//       );
//       // Refresh while preserving local remarks if the GET API does not expose them.
//       await _loadResults();
//     } catch (error) {
//       debugPrint('[OPM-C-31][SUBMIT] ERROR: $error');
//       showSubmitError('Submit failed for ${item.testName}: $error');
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isSubmitting = false;
//           _submittingResultId = null;
//         });
//       }
//     }
//   }
//
//   /// Finalize the *selected* sample using the existing quality_management PUT handler.
//   /// Does not change the single-result swipe-to-save API.
//   Future<void> _submitFinalDisposition() async {
//     if (_isSubmitting || _isLoading || _isSampleLoading || _isOrgLoading) {
//       return;
//     }
//
//     final organizationId = _selectedOrganization?.organizationId;
//     // SAMPLE_NO (displayed in the dropdown), NOT the internal SAMPLE_ID.
//     final sampleNo = _selectedSample?.sampleNo.trim() ?? '';
//     final appUser = widget.appUser.trim();
//
//     void showError(String message) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context)
//         ..hideCurrentSnackBar()
//         ..showSnackBar(SnackBar(
//           content: Text(message),
//           duration: const Duration(seconds: 8),
//         ));
//     }
//
//     if (organizationId == null || organizationId <= 0 || sampleNo.isEmpty) {
//       showError('Please select an Organization and Sample before final submission.');
//       return;
//     }
//     if (appUser.isEmpty) {
//       showError('Logged-in App User is required for final submission.');
//       return;
//     }
//
//     // Unsaved local edits are not part of this final-disposition API.
//     // Prevent finalizing while the user still needs to swipe-save results/remarks.
//     final unsavedResults = _results.any((item) {
//       final id = item.resultId;
//       if (id == null) return false;
//       final value = _valueControllers[id]?.text.trim() ?? '';
//       final remarks = _remarksControllers[id]?.text.trim() ?? '';
//       return value != (_originalValues[id] ?? '').trim() ||
//           remarks != (_originalRemarks[id] ?? '').trim();
//     });
//     if (unsavedResults) {
//       showError('You have unsaved test results or remarks. Swipe to save them before Final Submission.');
//       return;
//     }
//
//     FocusManager.instance.primaryFocus?.unfocus();
//     final confirmed = await showDialog<bool>(
//       context: context,
//       barrierDismissible: false,
//       builder: (dialogContext) => AlertDialog(
//         title: const Text('Confirm Final Submission'),
//         content: Text(
//           'Organization ID: $organizationId\n'
//               'Sample No: $sampleNo\n\n'
//               'This action will finalize the selected sample. Continue?',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(dialogContext).pop(false),
//             child: const Text('Cancel'),
//           ),
//           FilledButton(
//             onPressed: () => Navigator.of(dialogContext).pop(true),
//             child: const Text('Final Submit'),
//           ),
//         ],
//       ),
//     );
//     if (!mounted || confirmed != true) return;
//
//     // Guard against any late selection change while confirmation was open.
//     if (_selectedOrganization?.organizationId != organizationId ||
//         _selectedSample?.sampleNo.trim() != sampleNo ||
//         _isSubmitting) return;
//
//     setState(() {
//       _isSubmitting = true;
//       _isFinalSubmitting = true;
//       _error = null;
//     });
//
//     try {
//       final payload = <String, dynamic>{
//         'organization_id': organizationId,
//         'sample_no': sampleNo,
//         'app_user': appUser,
//       };
//       debugPrint('[OPM-C-31][FINAL] PUT $_finalSubmissionApiUrl');
//       debugPrint('[OPM-C-31][FINAL] Organization=$organizationId, Sample No=$sampleNo');
//
//       final response = await http.put(
//         Uri.parse(_finalSubmissionApiUrl),
//         headers: const {
//           'Accept': 'application/json',
//           'Content-Type': 'application/json; charset=utf-8',
//         },
//         body: jsonEncode(payload),
//       ).timeout(const Duration(seconds: 60));
//
//       final body = utf8.decode(response.bodyBytes);
//       final trimmed = body.trimLeft().toLowerCase();
//       if (trimmed.startsWith('<!doctype') || trimmed.startsWith('<html')) {
//         final errorCode = RegExp(r'ORDS-\d+').firstMatch(body)?.group(0);
//         throw Exception('HTTP ${response.statusCode}: '
//             '${errorCode ?? 'Oracle ORDS returned an HTML error page'}');
//       }
//
//       final dynamic decoded;
//       try {
//         decoded = jsonDecode(body);
//       } on FormatException {
//         throw Exception('HTTP ${response.statusCode}: Non-JSON response: ${_shortError(body)}');
//       }
//       if (decoded is! Map<String, dynamic>) {
//         throw const FormatException('Final Submission API must return a JSON object.');
//       }
//
//       final apiStatus = int.tryParse('${decoded['status_code']}');
//       final returnStatus = (decoded['return_status'] ?? decoded['status'] ?? '')
//           .toString().trim().toUpperCase();
//       final disposition = (decoded['final_disposition'] ?? '').toString().trim();
//       final message = (decoded['error_message'] ?? decoded['message'] ?? '')
//           .toString().trim();
//       final failed = response.statusCode < 200 || response.statusCode >= 300 ||
//           (apiStatus != null && apiStatus != 200) ||
//           (returnStatus.isNotEmpty && returnStatus != 'S');
//       if (failed) {
//         throw Exception('HTTP ${response.statusCode}'
//             '${returnStatus.isNotEmpty ? ' | Status: $returnStatus' : ''}'
//             ' | ${message.isEmpty ? 'Final submission was not accepted.' : message}');
//       }
//
//       if (!mounted) return;
//       await showDialog<void>(
//         context: context,
//         builder: (dialogContext) => AlertDialog(
//           title: const Row(
//             children: [
//               Icon(Icons.check_circle_rounded, color: Colors.green),
//               SizedBox(width: 8),
//               Expanded(child: Text('Final Submission Successful')),
//             ],
//           ),
//           content: Text(
//             '${message.isEmpty ? 'Sample finalized successfully.' : message}'
//                 '${disposition.isEmpty ? '' : '\nFinal Disposition: $disposition'}',
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(dialogContext).pop(),
//               child: const Text('OK'),
//             ),
//           ],
//         ),
//       );
//       if (mounted) await _loadResults();
//     } catch (error) {
//       debugPrint('[OPM-C-31][FINAL] ERROR: $error');
//       showError('Final Submission failed: $error');
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isSubmitting = false;
//           _isFinalSubmitting = false;
//         });
//       }
//     }
//   }
//
//   // Existing GET and per-result PUT behavior remains unchanged.
//   static const Color _ink = Color(0xFF172944);
//   static const Color _muted = Color(0xFF71809A);
//   static const Color _blue = Color(0xFF1664DC);
//   static const Color _line = Color(0xFFE4EAF3);
//   static const Color _canvas = Color(0xFFF4F7FC);
//
//   @override
//   Widget build(BuildContext context) {
//     final scheme = Theme.of(context).colorScheme;
//     final visible = _visibleResults;
//     final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
//     final hasFilters = _selectedOrganization != null;
//     final canFinalSubmit = _selectedOrganization != null &&
//         (_selectedSample?.sampleNo.trim().isNotEmpty ?? false) &&
//         !_isOrgLoading && !_isSampleLoading && !_isLoading && !_isSubmitting;
//
//     return Scaffold(
//       backgroundColor: _canvas,
//       resizeToAvoidBottomInset: true,
//       // Keep the existing Express ERP app bar and navigation.
//       appBar: CommonAppBar(appBartitle: 'opm31${widget.fromName}'),
//       floatingActionButton: keyboardOpen
//           ? null
//           : FloatingActionButton.extended(
//         heroTag: 'opm-c31-final-submission',
//         backgroundColor: canFinalSubmit ? _blue : _muted,
//         foregroundColor: Colors.white,
//         onPressed: canFinalSubmit ? _submitFinalDisposition : null,
//         icon: _isFinalSubmitting
//             ? const SizedBox(
//           height: 20,
//           width: 20,
//           child: CircularProgressIndicator(
//             strokeWidth: 2,
//             color: Colors.white,
//           ),
//         )
//             : const Icon(Icons.verified_rounded),
//         label: Text(_isFinalSubmitting ? 'Submitting...' : 'Final Submission'),
//       ),
//       body: SafeArea(
//         child: Padding(
//           padding: EdgeInsets.fromLTRB(14, keyboardOpen ? 6 : 12, 14, 4),
//           child: Column(
//             children: [
//               // if (!keyboardOpen) ...[
//               //   _overviewBanner(),
//               //   const SizedBox(height: 12),
//               // ],
//               _filtersPanel(keyboardOpen: keyboardOpen),
//               if (_isLoading || _isSampleLoading) ...[
//                 const SizedBox(height: 8),
//                 ClipRRect(
//                   borderRadius: BorderRadius.circular(10),
//                   child: const LinearProgressIndicator(minHeight: 3),
//                 ),
//               ],
//               if (_error != null) ...[
//                 const SizedBox(height: 9),
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//                   decoration: BoxDecoration(
//                     color: scheme.errorContainer,
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Row(
//                     children: [
//                       Icon(Icons.error_outline_rounded,
//                           color: scheme.onErrorContainer, size: 20),
//                       const SizedBox(width: 8),
//                       Expanded(
//                         child: Text(
//                           _error!,
//                           maxLines: 2,
//                           overflow: TextOverflow.ellipsis,
//                           style: TextStyle(
//                             color: scheme.onErrorContainer,
//                             fontSize: 12,
//                           ),
//                         ),
//                       ),
//                       IconButton(
//                         onPressed: (_isLoading || _isSubmitting)
//                             ? null
//                             : _loadResults,
//                         tooltip: 'Try again',
//                         visualDensity: VisualDensity.compact,
//                         icon: const Icon(Icons.refresh_rounded),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//               // if (!keyboardOpen) ...[
//               //   const SizedBox(height: 12),
//               //   _resultToolbar(visible.length),
//               //   const SizedBox(height: 9),
//               // ] else
//               const SizedBox(height: 8),
//               Expanded(
//                 child: RefreshIndicator(
//                   color: _blue,
//                   onRefresh: _loadResults,
//                   child: visible.isEmpty
//                       ? Text('')//_emptyResults(hasFilters)
//                       : ListView.separated(
//                     key: const PageStorageKey<String>(
//                         'opm-c31-original-template-list'),
//                     keyboardDismissBehavior:
//                     ScrollViewKeyboardDismissBehavior.onDrag,
//                     physics: const AlwaysScrollableScrollPhysics(),
//                     padding: const EdgeInsets.only(bottom: 90),
//                     itemCount: visible.length,
//                     separatorBuilder: (_, __) =>
//                     const SizedBox(height: 8),
//                     itemBuilder: (context, index) =>
//                         _resultCard(visible[index]),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _overviewBanner() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
//       decoration: BoxDecoration(
//         gradient: const LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [Color(0xFF103B93), Color(0xFF1679E5)],
//         ),
//         borderRadius: BorderRadius.circular(18),
//         boxShadow: const [
//           BoxShadow(
//             color: Color(0x241662C4),
//             blurRadius: 15,
//             offset: Offset(0, 6),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Container(
//             height: 45,
//             width: 45,
//             decoration: BoxDecoration(
//               color: const Color(0x28FFFFFF),
//               borderRadius: BorderRadius.circular(14),
//             ),
//             child: const Icon(Icons.fact_check_outlined,
//                 color: Colors.white, size: 25),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   'QUALITY INSPECTION',
//                   style: TextStyle(
//                     color: Color(0xFFCFDEFF),
//                     fontSize: 10,
//                     fontWeight: FontWeight.w800,
//                     letterSpacing: 1.1,
//                   ),
//                 ),
//                 const SizedBox(height: 3),
//                 const Text(
//                   'Test Result Entry',
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 18,
//                     fontWeight: FontWeight.w800,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   'Review and submit results individually',
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: TextStyle(
//                     color: Colors.white.withValues(alpha: 0.82),
//                     fontSize: 10.5,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _filtersPanel({required bool keyboardOpen}) {
//     return Container(
//       padding: const EdgeInsets.all(13),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(18),
//         border: Border.all(color: _line),
//         boxShadow: const [
//           BoxShadow(
//             color: Color(0x0C274467),
//             blurRadius: 16,
//             offset: Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           // Material TabBar replaces the old ChoiceChips. It changes the
//           // organization category; all filter and submit logic stays intact.
//           IgnorePointer(
//             ignoring: _isOrgLoading ||
//                 _isLoading ||
//                 _isSubmitting ||
//                 _isSampleLoading,
//             child: TabBar(
//               controller: _organizationTabController,
//               isScrollable: false,
//               indicatorSize: TabBarIndicatorSize.tab,
//               indicatorColor: _blue,
//               indicatorWeight: 3,
//               dividerColor: _line,
//               labelColor: _blue,
//               unselectedLabelColor: _muted,
//               labelPadding: const EdgeInsets.symmetric(horizontal: 2),
//               labelStyle: const TextStyle(
//                 fontSize: 12.5,
//                 fontWeight: FontWeight.w800,
//               ),
//               unselectedLabelStyle: const TextStyle(
//                 fontSize: 12.5,
//                 fontWeight: FontWeight.w500,
//               ),
//               onTap: (index) {
//                 FocusManager.instance.primaryFocus?.unfocus();
//                 _onOrganizationTypeChanged(_organizationTypes[index]);
//               },
//               tabs: const [
//                 Tab(
//                   height: 42,
//                   child: FittedBox(
//                     fit: BoxFit.scaleDown,
//                     child: Text('Inventory / PSI', maxLines: 1),
//                   ),
//                 ),
//                 Tab(
//                   height: 42,
//                   child: Text('Batch'),
//                 ),
//                 Tab(
//                   height: 42,
//                   child: Text('Supplier'),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 8),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // _fieldHeading('ORGANIZATION', Icons.apartment_rounded),
//               // const SizedBox(height: 6),
//               CustomDropdownSearch<_QualityOrganization>(
//                 hintText: _isOrgLoading
//                     ? 'Loading Orgs...'
//                     : _orgLoadError != null
//                     ? 'Org load failed'
//                     : _organizations.isEmpty
//                     ? 'No Orgs'
//                     : 'Select Org',
//                 value: _selectedOrganization,
//                 enabled: _organizations.isNotEmpty &&
//                     !_isOrgLoading &&
//                     !_isLoading &&
//                     !_isSubmitting,
//                 items: _organizations,
//                 onChanged: (org) {
//                   FocusManager.instance.primaryFocus?.unfocus();
//                   _onOrganizationChanged(org);
//                 },
//               ),
//             ],
//           ),
//
//           // Selecting a sample loads its test list immediately.
//           // The separate arrow/load button is no longer needed.
//           const SizedBox(height: 6),
//           CustomDropdownSearch<_QualitySampleId>(
//             hintText: _selectedOrganization == null
//                 ? 'Select Sample No'
//                 : _isSampleLoading
//                 ? 'Loading...'
//                 : _sampleLoadError != null
//                 ? 'Load failed'
//             // : _sampleIds.length <= 1
//             // ? 'All Samples'
//                 : 'Select Sample',
//             value: _selectedSample,
//             enabled: _selectedOrganization != null &&
//                 _sampleIds.isNotEmpty &&
//                 !_isSampleLoading &&
//                 !_isLoading &&
//                 !_isSubmitting,
//             items: _sampleIds,
//             onChanged: (sample) {
//               FocusManager.instance.primaryFocus?.unfocus();
//               setState(() {
//                 _selectedSample = sample;
//                 _results = [];
//                 _totalRecords = 0;
//                 _error = null;
//               });
//               // Uses the existing GET API with the newly selected sample ID.
//               _loadResults();
//             },
//           ),
//           // if (_selectedSample?.sampleId != null) ...[
//           //   const SizedBox(height: 12),
//           //   _selectedItemDetails(),
//           // ],
//           // const SizedBox(height: 12),
//           // TextField(
//           //   controller: _searchController,
//           //   textInputAction: TextInputAction.search,
//           //   onChanged: (value) => setState(() => _search = value),
//           //   onSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus(),
//           //   style: const TextStyle(fontSize: 13.5, color: _ink),
//           //   decoration: InputDecoration(
//           //     hintText: 'Search sample, item, test...',
//           //     hintStyle: const TextStyle(fontSize: 13, color: _muted),
//           //     prefixIcon: const Icon(Icons.search_rounded, color: _blue, size: 22),
//           //     suffixIcon: _search.isNotEmpty
//           //         ? IconButton(
//           //       tooltip: 'Clear search',
//           //       icon: const Icon(Icons.close_rounded, size: 19),
//           //       onPressed: () {
//           //         _searchController.clear();
//           //         setState(() => _search = '');
//           //       },
//           //     )
//           //         : null,
//           //     filled: true,
//           //     fillColor: _canvas,
//           //     contentPadding: const EdgeInsets.symmetric(vertical: 12),
//           //     isDense: true,
//           //     border: _inputBorder(_line),
//           //     enabledBorder: _inputBorder(_line),
//           //     focusedBorder: _inputBorder(_blue, width: 1.5),
//           //   ),
//           // ),
//
//           if (_orgLoadError != null)
//             _retryMessage(
//               'Organization list failed: $_orgLoadError',
//               _isOrgLoading ? null : _loadOrganizationList,
//             ),
//           if (_sampleLoadError != null && _selectedOrganization != null)
//             _retryMessage(
//               'Sample IDs failed: $_sampleLoadError',
//               _isSampleLoading
//                   ? null
//                   : () => _loadSampleIds(_selectedOrganization!.organizationId),
//             ),
//           // if (_selectedOrganization != null && !keyboardOpen)
//           //   Align(
//           //     alignment: Alignment.centerRight,
//           //     child: TextButton.icon(
//           //       style: TextButton.styleFrom(
//           //         minimumSize: const Size(0, 27),
//           //         padding: const EdgeInsets.symmetric(horizontal: 4),
//           //         tapTargetSize: MaterialTapTargetSize.shrinkWrap,
//           //         foregroundColor: _muted,
//           //       ),
//           //       onPressed: (_isLoading || _isSubmitting)
//           //           ? null
//           //           : () => _onOrganizationChanged(null),
//           //       icon: const Icon(Icons.restart_alt_rounded, size: 16),
//           //       label: const Text('Clear filters', style: TextStyle(fontSize: 11)),
//           //     ),
//           //   ),
//         ],
//       ),
//     );
//   }
//
//   // Show the selected sample's item name, code and quantity together
//   // in one text sentence above the search bar. Long names wrap naturally.
//   Widget _selectedItemDetails() {
//     final selected = _selectedSample!;
//     _QualityTestResult? matchingResult;
//     for (final result in _results) {
//       if (result.sampleId == selected.sampleId.toString()) {
//         matchingResult = result;
//         break;
//       }
//     }
//
//     final itemName = selected.itemName.trim().isNotEmpty
//         ? selected.itemName.trim()
//         : (matchingResult?.itemName ?? '').trim();
//     final itemCode = selected.itemCode.trim().isNotEmpty
//         ? selected.itemCode.trim()
//         : (matchingResult?.itemCode ?? '').trim();
//     final quantity = selected.itemQty.trim().isNotEmpty
//         ? selected.itemQty.trim()
//         : (matchingResult?.sampleQty ?? '').trim();
//     final quantityUom = selected.itemQtyUom.trim().isNotEmpty
//         ? selected.itemQtyUom.trim()
//         : (matchingResult?.sampleQtyUom ?? '').trim();
//     final quantityText = quantity.isEmpty
//         ? 'Not available'
//         : quantityUom.isEmpty ? quantity : '$quantity $quantityUom';
//
//     final detailText = 'Selected Item: '
//         '${itemName.isEmpty ? 'Not available' : itemName}  |  '
//         'Item Code: ${itemCode.isEmpty ? 'Not available' : itemCode}  |  '
//         'Quantity: $quantityText';
//
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//       decoration: BoxDecoration(
//         color: _canvas,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: _line),
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Icon(Icons.inventory_2_outlined, size: 18, color: _blue),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Text(
//               detailText,
//               softWrap: true,
//               style: const TextStyle(
//                 color: _ink,
//                 fontSize: 12,
//                 height: 1.35,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _fieldHeading(String text, IconData icon) => Row(
//     mainAxisSize: MainAxisSize.min,
//     children: [
//       Icon(icon, size: 13, color: _muted),
//       const SizedBox(width: 4),
//       Flexible(
//         child: Text(
//           text,
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//           style: const TextStyle(
//             fontSize: 10,
//             fontWeight: FontWeight.w800,
//             letterSpacing: 0.6,
//             color: _muted,
//           ),
//         ),
//       ),
//     ],
//   );
//
//   Widget _retryMessage(String message, VoidCallback? onRetry) {
//     return Padding(
//       padding: const EdgeInsets.only(top: 6),
//       child: TextButton.icon(
//         onPressed: onRetry,
//         icon: const Icon(Icons.refresh_rounded, size: 16),
//         label: Text(message, maxLines: 1, overflow: TextOverflow.ellipsis),
//         style: TextButton.styleFrom(
//           foregroundColor: const Color(0xFFB54A2D),
//           textStyle: const TextStyle(fontSize: 11),
//         ),
//       ),
//     );
//   }
//
//   Widget _resultToolbar(int visibleCount) {
//     return Row(
//       children: [
//         Container(
//           height: 30,
//           width: 30,
//           decoration: BoxDecoration(
//             color: const Color(0xFFE4EDFF),
//             borderRadius: BorderRadius.circular(9),
//           ),
//           child: const Icon(Icons.format_list_bulleted_rounded,
//               color: _blue, size: 18),
//         ),
//         const SizedBox(width: 8),
//         const Text(
//           'Test Results',
//           style: TextStyle(
//             fontWeight: FontWeight.w800,
//             color: _ink,
//             fontSize: 14,
//           ),
//         ),
//         const SizedBox(width: 8),
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//           decoration: BoxDecoration(
//             color: const Color(0xFFE3ECFC),
//             borderRadius: BorderRadius.circular(20),
//           ),
//           child: Text(
//             '$visibleCount / $_totalRecords',
//             style: const TextStyle(
//               fontSize: 11,
//               fontWeight: FontWeight.w800,
//               color: _blue,
//             ),
//           ),
//         ),
//         const Spacer(),
//         IconButton(
//           tooltip: 'Refresh results',
//           onPressed: (_isLoading || _isSubmitting) ? null : _loadResults,
//           style: IconButton.styleFrom(
//             backgroundColor: Colors.white,
//             foregroundColor: _blue,
//             side: const BorderSide(color: _line),
//           ),
//           icon: const Icon(Icons.refresh_rounded, size: 20),
//         ),
//       ],
//     );
//   }
//
//   Widget _emptyResults(bool hasFilters) {
//     return ListView(
//       physics: const AlwaysScrollableScrollPhysics(),
//       children: [
//         const SizedBox(height: 40),
//         Center(
//           child: Container(
//             height: 72,
//             width: 72,
//             decoration: const BoxDecoration(
//               shape: BoxShape.circle,
//               color: Color(0xFFE7EFFC),
//             ),
//             child: const Icon(Icons.fact_check_outlined,
//                 color: _blue, size: 34),
//           ),
//         ),
//         const SizedBox(height: 15),
//         Center(
//           child: Text(
//             _isLoading
//                 ? 'Loading results...'
//                 : !hasFilters
//                 ? 'Choose an organization to begin'
//                 : 'No test results found',
//             style: const TextStyle(
//               color: _ink,
//               fontSize: 14,
//               fontWeight: FontWeight.w700,
//             ),
//           ),
//         ),
//         const SizedBox(height: 5),
//         Center(
//           child: Text(
//             !hasFilters
//                 ? 'Select organization and sample to load tests'
//                 : 'Try another sample or refresh the list',
//             textAlign: TextAlign.center,
//             style: const TextStyle(color: _muted, fontSize: 11),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _resultCard(_QualityTestResult item) {
//     final id = item.resultId!;
//     final isNumber = item.testType == 'N';
//     final isDropdown = item.testType == 'V';
//     final supported = isNumber || isDropdown;
//     final currentValue = _valueControllers[id]!.text.trim();
//     final dropdownOptions = isDropdown
//         ? item.dropdownOptions
//         : const <_QualityTestOption>[];
//     // Rebuild the dropdown whenever its exact R selection changes.
//     final String? selectedDropdownValue = isDropdown &&
//         dropdownOptions.any((option) => option.value == currentValue)
//         ? currentValue
//         : null;
//     final edited = currentValue != (_originalValues[id] ?? '').trim();
//     final status = item.status.toLowerCase();
//     final Color statusBg;
//     final Color statusFg;
//     final IconData statusIcon;
//     if (status.contains('reject') || status.contains('cancel')) {
//       statusBg = const Color(0xFFFFEBE9);
//       statusFg = const Color(0xFFB83239);
//       statusIcon = Icons.cancel_outlined;
//     } else if (status.contains('accept') || status.contains('complete')) {
//       statusBg = const Color(0xFFE4F6EB);
//       statusFg = const Color(0xFF18784C);
//       statusIcon = Icons.check_circle_outline_rounded;
//     } else if (status.contains('progress')) {
//       statusBg = const Color(0xFFE1EFFF);
//       statusFg = const Color(0xFF105FC7);
//       statusIcon = Icons.timelapse_rounded;
//     } else {
//       statusBg = const Color(0xFFFFF1DB);
//       statusFg = const Color(0xFF9F6214);
//       statusIcon = Icons.schedule_rounded;
//     }
//
//     return _SwipeToSaveCard(
//       key: ValueKey<String>('qc-swipe-card-$id'),
//       enabled: supported && !_isSubmitting && !_isLoading,
//       loading: _submittingResultId == id,
//       onSave: () => _submitResult(item),
//       child: Container(
//         key: ValueKey<String>('qc-result-$id'),
//         decoration: BoxDecoration(
//           color: const Color(0xFFE6F5FF), // Restore the previous light sky blue card.
//           borderRadius: BorderRadius.circular(14),
//           // Always show a blue border, even when the result is unchanged.
//           border: Border.all(color: _blue, width: 1.5),
//           boxShadow: const [
//             BoxShadow(
//               color: Color(0x0F253C5A),
//               blurRadius: 10,
//               offset: Offset(0, 3),
//             ),
//           ],
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Padding(
//               padding: const EdgeInsets.fromLTRB(10, 9, 10, 8),
//               child: Row(
//                 children: [
//                   Container(
//                     height: 33,
//                     width: 33,
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFE8F0FF),
//                       borderRadius: BorderRadius.circular(9),
//                     ),
//                     child: const Icon(Icons.biotech_rounded,
//                         color: _blue, size: 19),
//                   ),
//                   const SizedBox(width: 5),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           item.testName.isEmpty ? item.testCode : item.testName,
//                           //maxLines: 2,
//                           overflow: TextOverflow.ellipsis,
//                           style: const TextStyle(
//                             color: _ink,
//                             fontSize: 18, // WhatsApp-style chat title.
//                             height: 1.2,
//                             fontWeight: FontWeight.w700,
//                           ),
//                         ),
//                         const SizedBox(height: 2),
//                         Text(
//                           item.status,
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                           style: const TextStyle(
//                             color: _muted,
//                             fontSize: 14, // WhatsApp-style chat subtitle.
//                             height: 1.2,
//                             fontWeight: FontWeight.w400,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(width: 5),
//                   if (supported && _submittingResultId == id)
//                     const SizedBox(
//                       width: 18,
//                       height: 18,
//                       child: CircularProgressIndicator(strokeWidth: 2),
//                     )
//                   else if (supported)
//                     const Icon(
//                       Icons.swipe_right_alt_rounded,
//                       size: 24,
//                       color: _blue,
//                     )
//                   else
//                     _tag(
//                       item.testType.isEmpty ? 'Unknown' : item.testType,
//                       const Color(0xFFF1F2F6),
//                       _muted,
//                     ),
//                 ],
//               ),
//             ),
//             const Divider(height: 1, thickness: 1, color: _line),
//             Padding(
//               padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//
//                   const SizedBox(height: 7),
//
//                   if (isDropdown)
//                     DropdownButtonFormField<String>(
//                       key: ValueKey<String>(
//                           'qc-dropdown-$id-${selectedDropdownValue ?? 'none'}'),
//                       initialValue: selectedDropdownValue,
//                       isExpanded: true,
//                       icon: const Icon(Icons.keyboard_arrow_down_rounded,
//                           color: _blue),
//                       items: dropdownOptions.map((option) {
//                         return DropdownMenuItem<String>(
//                           value: option.value,
//                           child: Text(option.label,
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                               style: const TextStyle(color: _ink, fontSize: 16, fontWeight: FontWeight.w600)),
//                         );
//                       }).toList(),
//                       onChanged: (dropdownOptions.isEmpty || _isSubmitting)
//                           ? null
//                           : (String? value) {
//                         if (value == null) return;
//                         setState(() =>
//                         _valueControllers[id]!.text = value);
//                       },
//                       hint: const Text('Choose test result',
//                           style: TextStyle(color: _muted, fontSize: 16)),
//                       decoration: InputDecoration(
//                         isDense: true,
//                         filled: true,
//                         fillColor: const Color(0xFFF8FAFE),
//                         prefixIcon: const Icon(Icons.fact_check_outlined,
//                             color: _blue, size: 18),
//                         suffixIcon: currentValue.isNotEmpty && !_isSubmitting
//                             ? IconButton(
//                           tooltip: 'Clear test result',
//                           icon: const Icon(Icons.close_rounded, size: 16),
//                           onPressed: () => setState(() =>
//                               _valueControllers[id]!.clear()),
//                         )
//                             : null,
//                         contentPadding: const EdgeInsets.symmetric(
//                             horizontal: 10, vertical: 9),
//                         prefixIconConstraints: const BoxConstraints(
//                             minWidth: 36, minHeight: 36),
//                         suffixIconConstraints: const BoxConstraints(
//                             minWidth: 36, minHeight: 36),
//                         border: _inputBorder(_line),
//                         enabledBorder: _inputBorder(_line),
//                         focusedBorder: _inputBorder(_blue, width: 1.5),
//                         // helperText: dropdownOptions.isEmpty
//                         //     ? 'No options returned for Test ID ${item.testId}'
//                         //     : currentValue.isNotEmpty &&
//                         //     selectedDropdownValue == null
//                         //     ? 'Current value "$currentValue" is not in the options'
//                         //     : null,
//                         // helperMaxLines: 2,
//                       ),
//                     )
//                   else
//                     TextField(
//                       key: ValueKey<String>('qc-input-$id'),
//                       controller: _valueControllers[id],
//                       enabled: isNumber && !_isSubmitting,
//                       keyboardType: isNumber
//                           ? const TextInputType.numberWithOptions(
//                           decimal: true, signed: true)
//                           : TextInputType.text,
//                       inputFormatters: isNumber
//                           ? [
//                         TextInputFormatter.withFunction(
//                                 (oldValue, newValue) {
//                               return RegExp(r'^-?\d*(\.\d*)?$')
//                                   .hasMatch(newValue.text)
//                                   ? newValue
//                                   : oldValue;
//                             }),
//                       ]
//                           : null,
//                       onChanged: (_) => setState(() {}),
//                       style: const TextStyle(color: _ink, fontSize: 12),
//                       decoration: InputDecoration(
//                         labelText: isNumber ? 'Numeric Result' : 'Result',
//                         labelStyle: const TextStyle(color: _muted),
//                         hintText: isNumber
//                             ? 'Enter a number'
//                             : 'Unsupported test type',
//                         isDense: true,
//                         filled: true,
//                         fillColor: const Color(0xFFF8FAFE),
//                         prefixIcon: Icon(
//                             isNumber ? Icons.pin_outlined : Icons.edit_note_rounded,
//                             color: _blue),
//                         suffixIcon: edited
//                             ? const Icon(Icons.edit_rounded, color: _blue, size: 17)
//                             : null,
//                         contentPadding: const EdgeInsets.symmetric(
//                             horizontal: 10, vertical: 9),
//                         prefixIconConstraints: const BoxConstraints(
//                             minWidth: 36, minHeight: 36),
//                         suffixIconConstraints: const BoxConstraints(
//                             minWidth: 36, minHeight: 36),
//                         border: _inputBorder(_line),
//                         enabledBorder: _inputBorder(_line),
//                         focusedBorder: _inputBorder(_blue, width: 1.5),
//                         helperText: !supported
//                             ? 'Unsupported TEST_TYPE: ${item.testType}'
//                             : isNumber &&
//                             (item.minValue.isNotEmpty ||
//                                 item.maxValue.isNotEmpty)
//                             ? 'Specification: ${item.minValue.isEmpty ? '—' : item.minValue} '
//                             'to ${item.maxValue.isEmpty ? '—' : item.maxValue}'
//                             '${item.unit.isEmpty ? '' : ' ${item.unit}'}'
//                             : null,
//                       ),
//                     ),
//                   const SizedBox(height: 10),
//                   TextField(
//                     key: ValueKey<String>('qc-remarks-$id'),
//                     controller: _remarksControllers[id],
//                     enabled: !_isSubmitting,
//                     minLines: 1,
//                     maxLines: 3,
//                     textCapitalization: TextCapitalization.sentences,
//                     textInputAction: TextInputAction.newline,
//                     style: const TextStyle(color: _ink, fontSize: 13),
//                     decoration: InputDecoration(
//                       labelText: 'Remarks (Optional)',
//                       hintText: 'Enter remarks for this test',
//                       labelStyle: const TextStyle(color: _muted),
//                       hintStyle: const TextStyle(color: _muted, fontSize: 12),
//                       prefixIcon: const Icon(Icons.edit_note_rounded,
//                           color: _blue, size: 20),
//                       isDense: true,
//                       filled: true,
//                       fillColor: const Color(0xFFF8FAFE),
//                       contentPadding: const EdgeInsets.symmetric(
//                           horizontal: 10, vertical: 12),
//                       border: _inputBorder(_line),
//                       enabledBorder: _inputBorder(_line),
//                       focusedBorder: _inputBorder(_blue, width: 1.5),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   static OutlineInputBorder _inputBorder(Color color, {double width = 1}) =>
//       OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: BorderSide(color: color, width: width),
//       );
//
//   Widget _tag(String label, Color background, Color foreground,
//       {IconData? icon}) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
//       decoration: BoxDecoration(
//         color: background,
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           if (icon != null) ...[
//             Icon(icon, size: 11.5, color: foreground),
//             const SizedBox(width: 4),
//           ],
//           Text(
//             label,
//             style: TextStyle(
//               color: foreground,
//               fontSize: 10,
//               fontWeight: FontWeight.w700,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// /// Drag the ENTIRE test-result card from left to right to save a single result.
// /// No separate slider or submit button is rendered.
// class _SwipeToSaveCard extends StatefulWidget {
//   const _SwipeToSaveCard({
//     super.key,
//     required this.child,
//     required this.enabled,
//     required this.loading,
//     required this.onSave,
//   });
//
//   final Widget child;
//   final bool enabled;
//   final bool loading;
//   final Future<void> Function() onSave;
//
//   @override
//   State<_SwipeToSaveCard> createState() => _SwipeToSaveCardState();
// }
//
// class _SwipeToSaveCardState extends State<_SwipeToSaveCard> {
//   double _offset = 0;
//   bool _isDragging = false;
//   bool _saving = false;
//
//   bool get _canSwipe => widget.enabled && !widget.loading && !_saving;
//
//   @override
//   void didUpdateWidget(covariant _SwipeToSaveCard oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (!widget.enabled || widget.loading) {
//       _offset = 0;
//       _isDragging = false;
//     }
//   }
//
//   void _dragStart(DragStartDetails details) {
//     if (!_canSwipe) return;
//     setState(() => _isDragging = true);
//   }
//
//   void _dragUpdate(DragUpdateDetails details, double width) {
//     if (!_canSwipe || !_isDragging) return;
//     setState(() {
//       // Let the card itself slide; no track/thumb is involved.
//       _offset = (_offset + details.delta.dx)
//           .clamp(0.0, width * 0.85)
//           .toDouble();
//     });
//   }
//
//   Future<void> _dragEnd(DragEndDetails details, double width) async {
//     if (!_isDragging) return;
//     // Require a deliberate swipe of most of the card's width.
//     final shouldSave = _canSwipe && _offset >= width * 0.60;
//     setState(() {
//       _isDragging = false;
//       _offset = 0; // Animate the whole card back to its starting position.
//       if (shouldSave) _saving = true;
//     });
//     if (!shouldSave) return;
//
//     try {
//       await widget.onSave(); // Existing per-result PUT API and validation.
//     } finally {
//       if (mounted) setState(() => _saving = false);
//     }
//   }
//
//   void _dragCancel() {
//     if (!mounted) return;
//     setState(() {
//       _isDragging = false;
//       _offset = 0;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     const amberInk = Color(0xFF9A6100);
//     final canSwipe = _canSwipe;
//
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final width = constraints.maxWidth;
//         final progress = width <= 0 ? 0.0 : (_offset / width).clamp(0.0, 1.0);
//         return Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             ClipRRect(
//               borderRadius: BorderRadius.circular(14),
//               child: Stack(
//                 children: [
//                   // Revealed when the whole card moves to the right.
//                   Positioned.fill(
//                     child: DecoratedBox(
//                       decoration: BoxDecoration(
//                         color: canSwipe
//                             ? const Color(0xFFFFF0CF) // Light amber behind the card.
//                             : const Color(0xFFFFF8EA),
//                       ),
//                       child: Align(
//                         alignment: Alignment.centerLeft,
//                         child: Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 16),
//                           child: Column(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               Icon(
//                                 progress >= 0.60
//                                     ? Icons.check_circle_rounded
//                                     : Icons.save_outlined,
//                                 color: amberInk,
//                                 size: 27,
//                               ),
//                               const SizedBox(height: 3),
//                               Text(
//                                 progress >= 0.60 ? 'Release' : 'Save',
//                                 style: const TextStyle(
//                                   color: amberInk,
//                                   fontSize: 11,
//                                   fontWeight: FontWeight.w700,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                   GestureDetector(
//                     behavior: HitTestBehavior.translucent,
//                     onHorizontalDragStart: canSwipe ? _dragStart : null,
//                     onHorizontalDragUpdate:
//                     canSwipe ? (d) => _dragUpdate(d, width) : null,
//                     onHorizontalDragEnd:
//                     canSwipe ? (d) => _dragEnd(d, width) : null,
//                     onHorizontalDragCancel: canSwipe ? _dragCancel : null,
//                     child: AnimatedContainer(
//                       duration: _isDragging
//                           ? Duration.zero
//                           : const Duration(milliseconds: 220),
//                       curve: Curves.easeOutCubic,
//                       transform: Matrix4.translationValues(_offset, 0, 0),
//                       child: widget.child,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }



import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';

/// OPM-C-31: Quality Management result entry.
///
/// GET /ords/rpro/quality_management/quality_management
/// Optional: p_sample_id, p_organization_id; p_type defaults to INVENTORY.
///
/// GET results: /ords/rpro/quality_management/quality_management.
/// GET sample IDs/item details/test results: /ords/rpro/quality_management/quality_management.
/// GET organizations: /ords/rpro/quality_management/org_management?p_type=... .
/// PUT submit: /ords/rpro/quality_management/org_management (no query parameters).
/// Selected dropdown R values / numeric results are submitted via the PUT API.
class OpmC31Screen extends StatelessWidget {
  const OpmC31Screen({
    super.key,
    required this.fromName,
    this.appUser = '558701', // Match the provided API example; replace at call site with logged-in user.
  });

  static const String routeName = 'OPM-C-31-SCREEN';
  static const String routePath = '/OPM-C-31-SCREEN';

  final String fromName;
  final String appUser;

  @override
  Widget build(BuildContext context) {
    return OpmC31ScreenBody(fromName: fromName, appUser: appUser);
  }
}

class OpmC31ScreenBody extends StatefulWidget {
  const OpmC31ScreenBody({
    super.key,
    required this.fromName,
    this.appUser = '558701', // Optional for existing direct OpmC31ScreenBody call sites.
  });

  final String fromName;
  final String appUser;

  @override
  State<OpmC31ScreenBody> createState() => _OpmC31ScreenBodyState();
}

class _QualityTestResult {
  const _QualityTestResult(this.raw);

  final Map<String, dynamic> raw;

  int? get resultId => _intOrNull(raw['RESULT_ID']);
  String get sampleId => _str(raw['SAMPLE_ID']);
  String get sampleNo => _str(raw['SAMPLE_NO']);
  String get organizationId => _str(
    raw['SAMPLE_ORGANIZATION_ID'] ?? raw['LAB_ORGANIZATION_ID'],
  );
  String get labOrgId => _str(raw['LAB_ORGANIZATION_ID']);
  String get itemCode => _str(raw['ITEM_CODE']);
  String get itemName => _str(raw['DESCRIPTION']);
  String get testId => _str(raw['TEST_ID']);
  String get testCode => _str(raw['TEST_CODE']);
  String get testName {
    final name = _str(raw['TEST_NAME']);
    return name.isNotEmpty ? name : _str(raw['TEST_DESC']);
  }

  String get testType => _str(raw['TEST_TYPE']).trim().toUpperCase();
  String get unit => _str(raw['TEST_UNIT']);
  String get sampleQty => _str(raw['SAMPLE_QTY']);
  String get sampleQtyUom => _str(raw['SAMPLE_QTY_UOM']);
  String get status => _str(raw['STATUS']);
  String get minValue => _str(raw['MIN_VALUE_NUM']);
  String get maxValue => _str(raw['MAX_VALUE_NUM']);
  String get originalValue => testType == 'N'
      ? _str(raw['RESULT_VALUE_NUM'])
      : _str(raw['RESULT_VALUE_CHAR']);

  // Backend stores remarks in GMD.GMD_RESULTS.ATTRIBUTE1.
  // GET may expose it directly as ATTRIBUTE1 or with a REMARKS alias.
  bool get containsRemarksField =>
      raw.containsKey('REMARKS') || raw.containsKey('ATTRIBUTE1') ||
          raw.containsKey('RESULT_REMARKS') || raw.containsKey('RESULT_COMMENT') ||
          raw.containsKey('remarks') || raw.containsKey('attribute1');

  String get originalRemarks => _str(
    raw['REMARKS'] ?? raw['ATTRIBUTE1'] ?? raw['RESULT_REMARKS'] ??
        raw['RESULT_COMMENT'] ?? raw['remarks'] ?? raw['attribute1'],
  );

  // The updated GET API returns [{"D": "Pass", "R": "P"}, ...]
  // INSIDE each result row, not as a separate root-level array.
  // Ignore duplicate R values to avoid DropdownButton assertions.
  List<_QualityTestOption> get dropdownOptions {
    final source = raw['dropdown_options'];
    if (source is! List) return const <_QualityTestOption>[];

    final options = <_QualityTestOption>[];
    final seenValues = <String>{};
    for (final entry in source) {
      if (entry is! Map) continue;
      final value = _str(entry['R']).trim();
      final label = _str(entry['D']).trim();
      if (value.isEmpty || !seenValues.add(value)) continue;
      options.add(_QualityTestOption(
        value: value,
        label: label.isEmpty ? value : label,
      ));
    }
    return options;
  }

  static String _str(Object? value) => value == null ? '' : value.toString();
  static int? _intOrNull(Object? value) => int.tryParse(_str(value));
}

/// A single selectable value attached to a quality test.
/// D is the user-visible description; R is saved to RESULT_VALUE_CHAR.
class _QualityTestOption {
  const _QualityTestOption({required this.label, required this.value});

  final String label;
  final String value;
}

/// A single organization returned by the Quality Management org API.
/// API fields: D = code-name label, R = organization ID.
class _QualityOrganization {
  const _QualityOrganization({
    required this.organizationId,
    required this.displayName,
  });

  final int organizationId;
  final String displayName;

  @override
  String toString() => displayName;
}

/// A distinct SAMPLE_ID returned by the Quality Management GET API.
/// Item details come from the same result row(s).
/// The null ID represents the "All Samples" dropdown option.
class _QualitySampleId {
  const _QualitySampleId(
      this.sampleId, {
        this.sampleNo = '',
        this.itemCode = '',
        this.itemName = '',
        this.itemQty = '',
        this.itemQtyUom = '',
      });

  final int? sampleId;
  final String sampleNo;
  final String itemCode;
  final String itemName;
  // These values come from SAMPLE_QTY and SAMPLE_QTY_UOM in the GET response.
  final String itemQty;
  final String itemQtyUom;

  @override
  String toString() {
    // if (sampleId == null) return 'All Samples';
    final quantity = itemQty.trim();
    final uom = itemQtyUom.trim();
    return [
      // sampleId.toString(),
      if (sampleNo.trim().isNotEmpty) ' ${sampleNo.trim()}: ${itemCode.trim()}',
      // if (itemCode.trim().isNotEmpty) itemCode.trim(),
      if (itemName.trim().isNotEmpty) itemName.trim(),
      if (quantity.isNotEmpty)
        'Qty: $quantity${uom.isNotEmpty ? ' $uom' : ''}',
    ].join(' - ');
  }
}

class _OpmC31ScreenBodyState extends State<OpmC31ScreenBody>
    with SingleTickerProviderStateMixin {
  // Keep all Quality Management calls on the SAME Oracle E501 environment.
  // Mixing an AppConfig base URL with a fixed E501 submit endpoint can send
  // a Sample No / RESULT_ID from another database to this PUT handler.
  static const String _qualityBaseUrl = 'https://e501.sihirbox.com:8071';
  static const String _apiPath =
      '/ords/rpro/quality_management/quality_management';
  static const String _organizationApiUrl =
      '$_qualityBaseUrl/ords/rpro/quality_management/org_management';
  // GET: org_management?p_type=INVENTORY|BATCH|SUPPLIER
  // PUT: org_management (no query parameters).
  static const String _submitApiUrl = _organizationApiUrl;

  // Separate final disposition PUT API; DO NOT replace the existing result-submit endpoint.
  static const String _finalSubmissionApiUrl = '$_qualityBaseUrl$_apiPath';

  static const List<String> _organizationTypes = [
    'INVENTORY',
    'BATCH',
    'SUPPLIER',
  ];
  String _selectedOrganizationType = 'INVENTORY';
  late final TabController _organizationTabController;

  _QualityOrganization? _selectedOrganization;
  _QualitySampleId? _selectedSample;
  List<_QualitySampleId> _sampleIds = [];
  bool _isSampleLoading = false;
  String? _sampleLoadError;
  int _sampleFetchToken = 0;
  final TextEditingController _searchController = TextEditingController();

  // Controllers are keyed by RESULT_ID so scroll/rebuild/refresh preserves edits.
  final Map<int, TextEditingController> _valueControllers = {};
  final Map<int, String> _originalValues = {};
  // Each result keeps its own optional remarks while scrolling or refreshing.
  final Map<int, TextEditingController> _remarksControllers = {};
  final Map<int, String> _originalRemarks = {};

  List<_QualityTestResult> _results = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  bool _isFinalSubmitting = false;
  int? _submittingResultId;
  String? _error;
  String? _orgLoadError;
  bool _isOrgLoading = false;
  List<_QualityOrganization> _organizations = [];
  String _search = '';
  int _totalRecords = 0;

  @override
  void initState() {
    super.initState();
    _organizationTabController = TabController(
      length: _organizationTypes.length,
      vsync: this,
      initialIndex: _organizationTypes.indexOf(_selectedOrganizationType),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadOrganizationList();
      // No result API call on entry: user must supply at least one filter.
    });
  }

  // Load organizations for the selected Inventory / Batch / Supplier type.
  // API: GET org_management?p_type=INVENTORY|BATCH|SUPPLIER
  Future<void> _loadOrganizationList() async {
    if (_isOrgLoading) return;
    final requestedType = _selectedOrganizationType;
    setState(() {
      _isOrgLoading = true;
      _orgLoadError = null;
    });

    try {
      final uri = Uri.parse(_organizationApiUrl).replace(
        queryParameters: {'p_type': requestedType},
      );
      debugPrint('[OPM-C-31][ORG] GET $uri');
      final response = await http.get(
        uri,
        headers: const {
          'Accept': 'application/json',
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
        },
      ).timeout(const Duration(seconds: 45));

      final body = utf8.decode(response.bodyBytes);
      final trimmed = body.trimLeft().toLowerCase();
      if (trimmed.startsWith('<!doctype') || trimmed.startsWith('<html')) {
        throw const FormatException('Organization API returned HTML instead of JSON.');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('HTTP ${response.statusCode}: ${_shortError(body)}');
      }

      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Invalid organization response.');
      }
      final statusCode = int.tryParse('${decoded['status_code']}');
      if (statusCode != 200) {
        throw Exception(decoded['error_message'] ??
            decoded['message'] ?? 'Organization API error');
      }
      if (decoded['data'] is! List) {
        throw const FormatException('Organization response has no data array.');
      }

      final loaded = <_QualityOrganization>[];
      final seenIds = <int>{};
      final rawOrganizations = decoded['data'] as List;
      for (final raw in rawOrganizations) {
        if (raw is! Map) continue;
        final id = int.tryParse('${raw['R']}');
        final label = (raw['D'] ?? '').toString().trim();
        if (id == null || id <= 0 || label.isEmpty || !seenIds.add(id)) {
          continue;
        }
        loaded.add(_QualityOrganization(
          organizationId: id,
          displayName: label,
        ));
      }
      if (rawOrganizations.isNotEmpty && loaded.isEmpty) {
        throw const FormatException('Organization D/R fields are invalid.');
      }
      debugPrint('[OPM-C-31][ORG] type=$requestedType, loaded=${loaded.length}');

      if (!mounted || requestedType != _selectedOrganizationType) return;
      setState(() {
        _organizations = loaded;
        // Preserve the selected organization after a refresh, if it still exists.
        final selectedId = _selectedOrganization?.organizationId;
        _selectedOrganization = null;
        if (selectedId != null) {
          for (final organization in loaded) {
            if (organization.organizationId == selectedId) {
              _selectedOrganization = organization;
              break;
            }
          }
        }
        if (_selectedOrganization == null) {
          ++_sampleFetchToken;
          _selectedSample = null;
          _sampleIds = [];
          _sampleLoadError = null;
          _isSampleLoading = false;
          _results = [];
          _totalRecords = 0;
        }
      });
    } catch (error) {
      if (!mounted || requestedType != _selectedOrganizationType) return;
      setState(() {
        _orgLoadError = error.toString();
        _organizations = [];
        _selectedOrganization = null;
        ++_sampleFetchToken;
        _selectedSample = null;
        _sampleIds = [];
        _isSampleLoading = false;
        _sampleLoadError = null;
        _results = [];
        _totalRecords = 0;
      });
    } finally {
      if (mounted) setState(() => _isOrgLoading = false);
    }
  }

  // Changing type resets org-specific selections and loads only that type.
  void _onOrganizationTypeChanged(String type) {
    if (_selectedOrganizationType == type ||
        !_organizationTypes.contains(type) ||
        _isOrgLoading ||
        _isLoading ||
        _isSubmitting ||
        _isSampleLoading) {
      return;
    }
    ++_sampleFetchToken; // Ignore any late sample-list response.
    setState(() {
      _selectedOrganizationType = type;
      _organizations = [];
      _selectedOrganization = null;
      _selectedSample = null;
      _sampleIds = [];
      _sampleLoadError = null;
      _isSampleLoading = false;
      _results = [];
      _totalRecords = 0;
      _error = null;
      _orgLoadError = null;
    });
    _loadOrganizationList();
  }

  void _onOrganizationChanged(_QualityOrganization? organization) {
    final oldId = _selectedOrganization?.organizationId;
    final newId = organization?.organizationId;
    if (oldId == newId) return;

    // Invalidate any sample-lookup response from the previously selected org.
    ++_sampleFetchToken;
    setState(() {
      _selectedOrganization = organization;
      _selectedSample = null;
      _sampleIds = [];
      _sampleLoadError = null;
      _isSampleLoading = false;
      _results = [];
      _totalRecords = 0;
      _error = null;
    });

    if (newId != null) {
      _loadSampleIds(newId);
    }
  }

  /// GET /quality_management?p_organization_id=<selected-org>&p_type=<selected-type>
  /// The API returns test/result rows (e.g. 79 rows), not one row per
  /// sample. Deduplicate by SAMPLE_ID and collect item metadata so each
  /// sample appears exactly once in the dropdown.
  /// No DELETE request is needed to build the sample list.
  Future<void> _loadSampleIds(int organizationId) async {
    final requestToken = ++_sampleFetchToken;
    setState(() {
      _isSampleLoading = true;
      _sampleLoadError = null;
    });

    try {
      final uri = Uri.parse('$_qualityBaseUrl$_apiPath').replace(
        queryParameters: {
          'p_organization_id': organizationId.toString(),
          'p_type': _selectedOrganizationType,
        },
      );
      final response = await http.get(
        uri,
        headers: const {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 45));

      final body = utf8.decode(response.bodyBytes);
      final trimmed = body.trimLeft().toLowerCase();
      if (trimmed.startsWith('<!doctype') || trimmed.startsWith('<html')) {
        throw const FormatException('Sample API returned HTML instead of JSON.');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('GET HTTP ${response.statusCode}: ${_shortError(body)}');
      }

      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Invalid sample API response.');
      }
      if (int.tryParse('${decoded['status_code']}') != 200) {
        throw Exception(
          decoded['error_message'] ?? decoded['message'] ?? 'Sample API error',
        );
      }
      final rows = decoded['data'];
      if (rows is! List) {
        throw const FormatException('Sample API response has no data array.');
      }

      // One sample may have many TEST_ID / RESULT_ID records.
      final samplesById = <int, _QualitySampleId>{};
      for (final row in rows) {
        if (row is! Map) continue;
        final sampleId = int.tryParse('${row['SAMPLE_ID'] ?? ''}');
        if (sampleId == null) continue;

        final existing = samplesById[sampleId];
        final no = (row['SAMPLE_NO'] ?? '').toString().trim();
        final code = (row['ITEM_CODE'] ?? '').toString().trim();
        final name = (row['DESCRIPTION'] ?? row['ITEM_NAME'] ?? '')
            .toString()
            .trim();
        final qty = (row['SAMPLE_QTY'] ?? '').toString().trim();
        final uom = (row['SAMPLE_QTY_UOM'] ?? '').toString().trim();
        // If one test row lacks e.g. SAMPLE_QTY, use a later row that has it.
        samplesById[sampleId] = _QualitySampleId(
          sampleId,
          sampleNo: existing?.sampleNo.isNotEmpty == true ? existing!.sampleNo : no,
          itemCode: existing?.itemCode.isNotEmpty == true ? existing!.itemCode : code,
          itemName: existing?.itemName.isNotEmpty == true ? existing!.itemName : name,
          itemQty: existing?.itemQty.isNotEmpty == true ? existing!.itemQty : qty,
          itemQtyUom: existing?.itemQtyUom.isNotEmpty == true ? existing!.itemQtyUom : uom,
        );
      }

      if (!mounted || requestToken != _sampleFetchToken ||
          _selectedOrganization?.organizationId != organizationId) {
        return;
      }
      final sampleIds = samplesById.keys.toList()..sort();
      final priorId = _selectedSample?.sampleId;
      setState(() {
        _sampleIds = [
          ...sampleIds.map((id) => samplesById[id]!),
        ];
        // Retain the selected ID when refreshing the same organization.
        _selectedSample = null;
        if (priorId != null) {
          for (final option in _sampleIds) {
            if (option.sampleId == priorId) {
              _selectedSample = option;
              break;
            }
          }
        }
      });
    } catch (error) {
      if (!mounted || requestToken != _sampleFetchToken ||
          _selectedOrganization?.organizationId != organizationId) {
        return;
      }
      setState(() {
        _sampleLoadError = error.toString();
        _sampleIds = [];
        _selectedSample = null;
      });
    } finally {
      if (mounted && requestToken == _sampleFetchToken) {
        setState(() => _isSampleLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _organizationTabController.dispose();
    _searchController.dispose();
    for (final controller in _valueControllers.values) {
      controller.dispose();
    }
    for (final controller in _remarksControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Uri _endpoint() {
    final parameters = <String, String>{
      'p_type': _selectedOrganizationType,
    };
    final sampleId = _selectedSample?.sampleId?.toString() ?? '';
    final orgId = _selectedOrganization?.organizationId.toString() ?? '';
    if (sampleId.isNotEmpty) parameters['p_sample_id'] = sampleId;
    if (orgId.isNotEmpty) parameters['p_organization_id'] = orgId;

    return Uri.parse('$_qualityBaseUrl$_apiPath').replace(
      queryParameters: parameters,
    );
  }

  Future<void> _loadResults() async {
    if (_isLoading) return;

    final sampleId = _selectedSample?.sampleId?.toString() ?? '';
    final orgId = _selectedOrganization?.organizationId.toString() ?? '';

    // Match the GET API rule: all filters empty means no records.
    if (sampleId.isEmpty && orgId.isEmpty) {
      if (mounted) {
        setState(() {
          _results = [];
          _totalRecords = 0;
          _error = null;
        });
      }
      return;
    }

    if ((sampleId.isNotEmpty && int.tryParse(sampleId) == null) ||
        (orgId.isNotEmpty && int.tryParse(orgId) == null)) {
      setState(() {
        _error = 'Invalid Sample ID or Organization ID.';
      });
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await http.get(
        _endpoint(),
        headers: const {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 45));

      final body = utf8.decode(response.bodyBytes);
      final trimmed = body.trimLeft().toLowerCase();
      if (trimmed.startsWith('<!doctype') || trimmed.startsWith('<html')) {
        throw const FormatException('Server returned HTML instead of JSON.');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('HTTP ${response.statusCode}: ${_shortError(body)}');
      }

      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Unexpected response: JSON object expected.');
      }
      final status = int.tryParse('${decoded['status_code']}') ?? 500;
      if (status != 200) {
        throw Exception(
          decoded['error_message'] ?? decoded['message'] ?? 'Database error',
        );
      }
      if (decoded['data'] is! List) {
        throw const FormatException('Response does not contain a data array.');
      }

      final loaded = <_QualityTestResult>[];
      final seenIds = <int>{};
      for (final record in decoded['data'] as List) {
        if (record is! Map) continue;
        final item = _QualityTestResult(Map<String, dynamic>.from(record));
        final id = item.resultId;
        if (id == null || !seenIds.add(id)) continue;

        final controller = _valueControllers[id];
        if (controller == null) {
          _valueControllers[id] = TextEditingController(text: item.originalValue);
          _originalValues[id] = item.originalValue;
        } else if (controller.text == (_originalValues[id] ?? '')) {
          // Refresh values only if the user has not edited that result.
          controller.text = item.originalValue;
          _originalValues[id] = item.originalValue;
        }

        final remarksController = _remarksControllers[id];
        if (remarksController == null) {
          _remarksControllers[id] =
              TextEditingController(text: item.originalRemarks);
          _originalRemarks[id] = item.originalRemarks;
        } else if (item.containsRemarksField &&
            remarksController.text == (_originalRemarks[id] ?? '')) {
          // Only overwrite from Oracle if GET actually includes remarks.
          // Otherwise keep the last successful locally-entered remarks.
          remarksController.text = item.originalRemarks;
          _originalRemarks[id] = item.originalRemarks;
        }
        loaded.add(item);
      }

      if (!mounted) return;
      setState(() {
        _results = loaded;
        _totalRecords =
            int.tryParse('${decoded['total_records']}') ?? loaded.length;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _shortError(String value) {
    return value.length > 350 ? '${value.substring(0, 350)}...' : value;
  }

  List<_QualityTestResult> get _visibleResults {
    final query = _search.toLowerCase().trim();
    if (query.isEmpty) return _results;
    return _results.where((item) {
      return [
        item.sampleId,
        item.sampleNo,
        item.organizationId,
        item.itemCode,
        item.itemName,
        item.testName,
        item.testCode,
        item.testId,
        item.status,
      ].any((value) => value.toLowerCase().contains(query));
    }).toList();
  }

  /// Submit exactly ONE result along with its optional Remarks field.
  /// The approved ORDS PUT handler accepts result_value_{char,num}, remarks.
  /// The existing APPS.XX_GMD_RESULTS_PROCEDURE is NOT modified by this page.
  Future<void> _submitResult(_QualityTestResult item) async {
    if (_isSubmitting || _isLoading) return;

    final id = item.resultId;
    final resultController = id == null ? null : _valueControllers[id];
    if (id == null || resultController == null) return;

    final value = resultController.text.trim();
    final remarks = _remarksControllers[id]?.text.trim() ?? '';
    final originalRemarks = (_originalRemarks[id] ?? '').trim();
    // Sending remarks:'' explicitly CLEARS a previously saved remark;
    // omitting remarks preserves the existing database value.
    final sendRemarks = remarks.isNotEmpty || remarks != originalRemarks;

    void showSubmitError(String message) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 8)),
      );
    }

    final orgId = int.tryParse(item.organizationId);
    final testId = int.tryParse(item.testId);
    final sampleNo = item.sampleNo.trim();
    if (orgId == null || orgId <= 0 || testId == null || testId <= 0 ||
        sampleNo.isEmpty) {
      showSubmitError('Missing Organization ID, Test ID, or Sample No.');
      return;
    }

    if (sendRemarks && utf8.encode(remarks).length > 240) {
      showSubmitError('Remarks can contain at most 240 UTF-8 bytes. '
          'Bangla characters usually use multiple bytes.');
      return;
    }

    num? numericValue;
    if (item.testType == 'V') {
      final unchangedValue =
          value.isNotEmpty && value == (_originalValues[id] ?? '').trim();
      if (!unchangedValue &&
          !item.dropdownOptions.any((option) => option.value == value)) {
        showSubmitError('Select a valid result for ${item.testName}.');
        return;
      }
      if (value.isEmpty) {
        showSubmitError('Select a result for ${item.testName}.');
        return;
      }
    } else if (item.testType == 'N') {
      if (value.isNotEmpty) {
        numericValue = num.tryParse(value);
        if (numericValue == null || !numericValue.isFinite) {
          showSubmitError('Enter a valid number for ${item.testName}.');
          return;
        }
      }
      // Numeric result_value_num:null is supported by this ORDS handler.
    } else {
      showSubmitError('Unsupported TEST_TYPE: ${item.testType}');
      return;
    }

    // Exactly ONE row per swipe. SAMPLE_NO is not the numeric SAMPLE_ID.
    final requestBody = <String, dynamic>{
      'organization_id': orgId,
      'sample_no': sampleNo,
      'results': [
        <String, dynamic>{
          'result_id': id,
          'test_id': testId,
          if (item.testType == 'V') 'result_value_char': value,
          if (item.testType == 'N') 'result_value_num': numericValue,
          if (sendRemarks) 'remarks': remarks,
        },
      ],
    };

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _isSubmitting = true;
      _submittingResultId = id;
    });

    try {
      debugPrint('[OPM-C-31][SUBMIT] PUT $_submitApiUrl');
      debugPrint('[OPM-C-31][SUBMIT] RESULT_ID=$id, TEST_ID=$testId, '
          'ORG_ID=$orgId, SAMPLE_NO=$sampleNo, remarksBytes=${utf8.encode(remarks).length}');
      final response = await http.put(
        Uri.parse(_submitApiUrl),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json; charset=utf-8',
        },
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 60));

      final body = utf8.decode(response.bodyBytes);
      final trimmed = body.trimLeft().toLowerCase();
      // ORDS-25001 returns an HTML page, not a JSON error object.
      if (trimmed.startsWith('<!doctype') || trimmed.startsWith('<html')) {
        final code = RegExp(r'ORDS-\d+').firstMatch(body)?.group(0);
        throw Exception('HTTP ${response.statusCode}: '
            '${code ?? 'Oracle ORDS error'}. '
            'PUT handler failed on the server; check ORDS logs and XXCUST '
            'database privileges.');
      }

      dynamic decoded;
      try {
        decoded = jsonDecode(body);
      } on FormatException {
        throw Exception('PUT HTTP ${response.statusCode}: '
            'Non-JSON response: ${_shortError(body)}');
      }
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Result Submit API must return a JSON object.');
      }

      final status = int.tryParse('${decoded['status_code']}');
      if (response.statusCode < 200 || response.statusCode >= 300 ||
          status != 200) {
        final stage = decoded['stage']?.toString();
        final code = decoded['error_code']?.toString();
        final message = (decoded['error_message'] ??
            decoded['message'] ?? 'Unknown Oracle error').toString();
        throw Exception('HTTP ${response.statusCode}'
            '${stage == null ? '' : ' | Stage: $stage'}'
            '${code == null ? '' : ' | SQLCODE: $code'} | $message');
      }

      final updatedRecords = int.tryParse('${decoded['updated_records']}');
      if (updatedRecords != 1) {
        throw StateError('Submit API returned updated_records='
            '${decoded['updated_records']} (expected 1).');
      }

      // A successful response from the backend confirms ONE row updated.
      _originalValues[id] = value;
      if (sendRemarks) _originalRemarks[id] = remarks;
      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${item.testName} (Result #$id) submitted successfully.')),
      );
      // Refresh while preserving local remarks if the GET API does not expose them.
      await _loadResults();
    } catch (error) {
      debugPrint('[OPM-C-31][SUBMIT] ERROR: $error');
      showSubmitError('Submit failed for ${item.testName}: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _submittingResultId = null;
        });
      }
    }
  }

  /// Finalize the *selected* sample using the existing quality_management PUT handler.
  /// Does not change the single-result swipe-to-save API.
  Future<void> _submitFinalDisposition() async {
    if (_isSubmitting || _isLoading || _isSampleLoading || _isOrgLoading) {
      return;
    }

    final organizationId = _selectedOrganization?.organizationId;
    // SAMPLE_NO (displayed in the dropdown), NOT the internal SAMPLE_ID.
    final sampleNo = _selectedSample?.sampleNo.trim() ?? '';
    final appUser = widget.appUser.trim();

    void showError(String message) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 8),
        ));
    }

    if (organizationId == null || organizationId <= 0 || sampleNo.isEmpty) {
      showError('Please select an Organization and Sample before final submission.');
      return;
    }
    if (appUser.isEmpty) {
      showError('Logged-in App User is required for final submission.');
      return;
    }

    // Unsaved local edits are not part of this final-disposition API.
    // Prevent finalizing while the user still needs to swipe-save results/remarks.
    final unsavedResults = _results.any((item) {
      final id = item.resultId;
      if (id == null) return false;
      final value = _valueControllers[id]?.text.trim() ?? '';
      final remarks = _remarksControllers[id]?.text.trim() ?? '';
      return value != (_originalValues[id] ?? '').trim() ||
          remarks != (_originalRemarks[id] ?? '').trim();
    });
    if (unsavedResults) {
      showError('You have unsaved test results or remarks. Swipe to save them before Final Submission.');
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm Final Submission'),
        content: Text(
          'Organization ID: $organizationId\n'
              'Sample No: $sampleNo\n\n'
              'This action will finalize the selected sample. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Final Submit'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;

    // Guard against any late selection change while confirmation was open.
    if (_selectedOrganization?.organizationId != organizationId ||
        _selectedSample?.sampleNo.trim() != sampleNo ||
        _isSubmitting) return;

    setState(() {
      _isSubmitting = true;
      _isFinalSubmitting = true;
      _error = null;
    });

    try {
      final payload = <String, dynamic>{
        'organization_id': organizationId,
        'sample_no': sampleNo,
        'app_user': appUser,
      };
      debugPrint('[OPM-C-31][FINAL] PUT $_finalSubmissionApiUrl');
      debugPrint('[OPM-C-31][FINAL] Organization=$organizationId, Sample No=$sampleNo');

      final response = await http.put(
        Uri.parse(_finalSubmissionApiUrl),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json; charset=utf-8',
        },
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 60));

      final body = utf8.decode(response.bodyBytes);
      final trimmed = body.trimLeft().toLowerCase();
      if (trimmed.startsWith('<!doctype') || trimmed.startsWith('<html')) {
        final errorCode = RegExp(r'ORDS-\d+').firstMatch(body)?.group(0);
        throw Exception('HTTP ${response.statusCode}: '
            '${errorCode ?? 'Oracle ORDS returned an HTML error page'}');
      }

      final dynamic decoded;
      try {
        decoded = jsonDecode(body);
      } on FormatException {
        throw Exception('HTTP ${response.statusCode}: Non-JSON response: ${_shortError(body)}');
      }
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Final Submission API must return a JSON object.');
      }

      final apiStatus = int.tryParse('${decoded['status_code']}');
      final returnStatus = (decoded['return_status'] ?? decoded['status'] ?? '')
          .toString().trim().toUpperCase();
      final disposition = (decoded['final_disposition'] ?? '').toString().trim();
      final message = (decoded['error_message'] ?? decoded['message'] ?? '')
          .toString().trim();
      final failed = response.statusCode < 200 || response.statusCode >= 300 ||
          (apiStatus != null && apiStatus != 200) ||
          (returnStatus.isNotEmpty && returnStatus != 'S');
      if (failed) {
        throw Exception('HTTP ${response.statusCode}'
            '${returnStatus.isNotEmpty ? ' | Status: $returnStatus' : ''}'
            ' | ${message.isEmpty ? 'Final submission was not accepted.' : message}');
      }

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.green),
              SizedBox(width: 8),
              Expanded(child: Text('Final Submission Successful')),
            ],
          ),
          content: Text(
            '${message.isEmpty ? 'Sample finalized successfully.' : message}'
                '${disposition.isEmpty ? '' : '\nFinal Disposition: $disposition'}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      if (mounted) await _loadResults();
    } catch (error) {
      debugPrint('[OPM-C-31][FINAL] ERROR: $error');
      showError('Final Submission failed: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _isFinalSubmitting = false;
        });
      }
    }
  }

  // Existing GET and per-result PUT behavior remains unchanged.
  static const Color _ink = Color(0xFF172944);
  static const Color _muted = Color(0xFF71809A);
  static const Color _blue = Color(0xFF1664DC);
  static const Color _line = Color(0xFFE4EAF3);
  static const Color _canvas = Color(0xFFF4F7FC);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final visible = _visibleResults;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final hasFilters = _selectedOrganization != null;
    final canFinalSubmit = _selectedOrganization != null &&
        (_selectedSample?.sampleNo.trim().isNotEmpty ?? false) &&
        !_isOrgLoading && !_isSampleLoading && !_isLoading && !_isSubmitting;

    return Scaffold(
      backgroundColor: _canvas,
      resizeToAvoidBottomInset: true,
      // Keep the existing Express ERP app bar and navigation.
      appBar: CommonAppBar(appBartitle: 'opm31${widget.fromName}'),
      floatingActionButton: keyboardOpen
          ? null
          : FloatingActionButton.extended(
        heroTag: 'opm-c31-final-submission',
        backgroundColor: canFinalSubmit ? _blue : _muted,
        foregroundColor: Colors.white,
        onPressed: canFinalSubmit ? _submitFinalDisposition : null,
        icon: _isFinalSubmitting
            ? const SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        )
            : const Icon(Icons.verified_rounded),
        label: Text(_isFinalSubmitting ? 'Submitting...' : 'Final Submission'),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(14, keyboardOpen ? 6 : 12, 14, 4),
          child: Column(
            children: [
              // if (!keyboardOpen) ...[
              //   _overviewBanner(),
              //   const SizedBox(height: 12),
              // ],
              _filtersPanel(keyboardOpen: keyboardOpen),
              if (_isLoading || _isSampleLoading) ...[
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: const LinearProgressIndicator(minHeight: 3),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 9),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline_rounded,
                          color: scheme.onErrorContainer, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _error!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: scheme.onErrorContainer,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: (_isLoading || _isSubmitting)
                            ? null
                            : _loadResults,
                        tooltip: 'Try again',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                    ],
                  ),
                ),
              ],
              // if (!keyboardOpen) ...[
              //   const SizedBox(height: 12),
              //   _resultToolbar(visible.length),
              //   const SizedBox(height: 9),
              // ] else
              const SizedBox(height: 8),
              Expanded(
                child: RefreshIndicator(
                  color: _blue,
                  onRefresh: _loadResults,
                  child: visible.isEmpty
                      ? Text('')//_emptyResults(hasFilters)
                      : ListView.separated(
                    key: const PageStorageKey<String>(
                        'opm-c31-original-template-list'),
                    keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 90),
                    itemCount: visible.length,
                    separatorBuilder: (_, __) =>
                    const SizedBox(height: 8),
                    itemBuilder: (context, index) =>
                        _resultCard(visible[index]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _overviewBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF103B93), Color(0xFF1679E5)],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x241662C4),
            blurRadius: 15,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 45,
            width: 45,
            decoration: BoxDecoration(
              color: const Color(0x28FFFFFF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.fact_check_outlined,
                color: Colors.white, size: 25),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'QUALITY INSPECTION',
                  style: TextStyle(
                    color: Color(0xFFCFDEFF),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Test Result Entry',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Review and submit results individually',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filtersPanel({required bool keyboardOpen}) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C274467),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Material TabBar replaces the old ChoiceChips. It changes the
          // organization category; all filter and submit logic stays intact.
          IgnorePointer(
            ignoring: _isOrgLoading ||
                _isLoading ||
                _isSubmitting ||
                _isSampleLoading,
            child: TabBar(
              controller: _organizationTabController,
              isScrollable: false,
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorColor: _blue,
              indicatorWeight: 3,
              dividerColor: _line,
              labelColor: _blue,
              unselectedLabelColor: _muted,
              labelPadding: const EdgeInsets.symmetric(horizontal: 2),
              labelStyle: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
              onTap: (index) {
                FocusManager.instance.primaryFocus?.unfocus();
                _onOrganizationTypeChanged(_organizationTypes[index]);
              },
              tabs: const [
                Tab(
                  height: 42,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Inventory / PSI', maxLines: 1),
                  ),
                ),
                Tab(
                  height: 42,
                  child: Text('Batch'),
                ),
                Tab(
                  height: 42,
                  child: Text('Supplier'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // _fieldHeading('ORGANIZATION', Icons.apartment_rounded),
              // const SizedBox(height: 6),
              CustomDropdownSearch<_QualityOrganization>(
                hintText: _isOrgLoading
                    ? 'Loading Orgs...'
                    : _orgLoadError != null
                    ? 'Org load failed'
                    : _organizations.isEmpty
                    ? 'No Orgs'
                    : 'Select Org',
                value: _selectedOrganization,
                enabled: _organizations.isNotEmpty &&
                    !_isOrgLoading &&
                    !_isLoading &&
                    !_isSubmitting,
                items: _organizations,
                onChanged: (org) {
                  FocusManager.instance.primaryFocus?.unfocus();
                  _onOrganizationChanged(org);
                },
              ),
            ],
          ),

          // Selecting a sample loads its test list immediately.
          // The separate arrow/load button is no longer needed.
          const SizedBox(height: 6),
          CustomDropdownSearch<_QualitySampleId>(
            hintText: _selectedOrganization == null
                ? 'Select Sample No'
                : _isSampleLoading
                ? 'Loading...'
                : _sampleLoadError != null
                ? 'Load failed'
            // : _sampleIds.length <= 1
            // ? 'All Samples'
                : 'Select Sample',
            value: _selectedSample,
            enabled: _selectedOrganization != null &&
                _sampleIds.isNotEmpty &&
                !_isSampleLoading &&
                !_isLoading &&
                !_isSubmitting,
            items: _sampleIds,
            onChanged: (sample) {
              FocusManager.instance.primaryFocus?.unfocus();
              setState(() {
                _selectedSample = sample;
                _results = [];
                _totalRecords = 0;
                _error = null;
              });
              // Uses the existing GET API with the newly selected sample ID.
              _loadResults();
            },
          ),
          // if (_selectedSample?.sampleId != null) ...[
          //   const SizedBox(height: 12),
          //   _selectedItemDetails(),
          // ],
          // const SizedBox(height: 12),
          // TextField(
          //   controller: _searchController,
          //   textInputAction: TextInputAction.search,
          //   onChanged: (value) => setState(() => _search = value),
          //   onSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          //   style: const TextStyle(fontSize: 13.5, color: _ink),
          //   decoration: InputDecoration(
          //     hintText: 'Search sample, item, test...',
          //     hintStyle: const TextStyle(fontSize: 13, color: _muted),
          //     prefixIcon: const Icon(Icons.search_rounded, color: _blue, size: 22),
          //     suffixIcon: _search.isNotEmpty
          //         ? IconButton(
          //       tooltip: 'Clear search',
          //       icon: const Icon(Icons.close_rounded, size: 19),
          //       onPressed: () {
          //         _searchController.clear();
          //         setState(() => _search = '');
          //       },
          //     )
          //         : null,
          //     filled: true,
          //     fillColor: _canvas,
          //     contentPadding: const EdgeInsets.symmetric(vertical: 12),
          //     isDense: true,
          //     border: _inputBorder(_line),
          //     enabledBorder: _inputBorder(_line),
          //     focusedBorder: _inputBorder(_blue, width: 1.5),
          //   ),
          // ),

          if (_orgLoadError != null)
            _retryMessage(
              'Organization list failed: $_orgLoadError',
              _isOrgLoading ? null : _loadOrganizationList,
            ),
          if (_sampleLoadError != null && _selectedOrganization != null)
            _retryMessage(
              'Sample IDs failed: $_sampleLoadError',
              _isSampleLoading
                  ? null
                  : () => _loadSampleIds(_selectedOrganization!.organizationId),
            ),
          // if (_selectedOrganization != null && !keyboardOpen)
          //   Align(
          //     alignment: Alignment.centerRight,
          //     child: TextButton.icon(
          //       style: TextButton.styleFrom(
          //         minimumSize: const Size(0, 27),
          //         padding: const EdgeInsets.symmetric(horizontal: 4),
          //         tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          //         foregroundColor: _muted,
          //       ),
          //       onPressed: (_isLoading || _isSubmitting)
          //           ? null
          //           : () => _onOrganizationChanged(null),
          //       icon: const Icon(Icons.restart_alt_rounded, size: 16),
          //       label: const Text('Clear filters', style: TextStyle(fontSize: 11)),
          //     ),
          //   ),
        ],
      ),
    );
  }

  // Show the selected sample's item name, code and quantity together
  // in one text sentence above the search bar. Long names wrap naturally.
  Widget _selectedItemDetails() {
    final selected = _selectedSample!;
    _QualityTestResult? matchingResult;
    for (final result in _results) {
      if (result.sampleId == selected.sampleId.toString()) {
        matchingResult = result;
        break;
      }
    }

    final itemName = selected.itemName.trim().isNotEmpty
        ? selected.itemName.trim()
        : (matchingResult?.itemName ?? '').trim();
    final itemCode = selected.itemCode.trim().isNotEmpty
        ? selected.itemCode.trim()
        : (matchingResult?.itemCode ?? '').trim();
    final quantity = selected.itemQty.trim().isNotEmpty
        ? selected.itemQty.trim()
        : (matchingResult?.sampleQty ?? '').trim();
    final quantityUom = selected.itemQtyUom.trim().isNotEmpty
        ? selected.itemQtyUom.trim()
        : (matchingResult?.sampleQtyUom ?? '').trim();
    final quantityText = quantity.isEmpty
        ? 'Not available'
        : quantityUom.isEmpty ? quantity : '$quantity $quantityUom';

    final detailText = 'Selected Item: '
        '${itemName.isEmpty ? 'Not available' : itemName}  |  '
        'Item Code: ${itemCode.isEmpty ? 'Not available' : itemCode}  |  '
        'Quantity: $quantityText';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: _canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.inventory_2_outlined, size: 18, color: _blue),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              detailText,
              softWrap: true,
              style: const TextStyle(
                color: _ink,
                fontSize: 12,
                height: 1.35,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldHeading(String text, IconData icon) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 13, color: _muted),
      const SizedBox(width: 4),
      Flexible(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
            color: _muted,
          ),
        ),
      ),
    ],
  );

  Widget _retryMessage(String message, VoidCallback? onRetry) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: TextButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh_rounded, size: 16),
        label: Text(message, maxLines: 1, overflow: TextOverflow.ellipsis),
        style: TextButton.styleFrom(
          foregroundColor: const Color(0xFFB54A2D),
          textStyle: const TextStyle(fontSize: 11),
        ),
      ),
    );
  }

  Widget _resultToolbar(int visibleCount) {
    return Row(
      children: [
        Container(
          height: 30,
          width: 30,
          decoration: BoxDecoration(
            color: const Color(0xFFE4EDFF),
            borderRadius: BorderRadius.circular(9),
          ),
          child: const Icon(Icons.format_list_bulleted_rounded,
              color: _blue, size: 18),
        ),
        const SizedBox(width: 8),
        const Text(
          'Test Results',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: _ink,
            fontSize: 14,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFE3ECFC),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$visibleCount / $_totalRecords',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: _blue,
            ),
          ),
        ),
        const Spacer(),
        IconButton(
          tooltip: 'Refresh results',
          onPressed: (_isLoading || _isSubmitting) ? null : _loadResults,
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: _blue,
            side: const BorderSide(color: _line),
          ),
          icon: const Icon(Icons.refresh_rounded, size: 20),
        ),
      ],
    );
  }

  Widget _emptyResults(bool hasFilters) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 40),
        Center(
          child: Container(
            height: 72,
            width: 72,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFE7EFFC),
            ),
            child: const Icon(Icons.fact_check_outlined,
                color: _blue, size: 34),
          ),
        ),
        const SizedBox(height: 15),
        Center(
          child: Text(
            _isLoading
                ? 'Loading results...'
                : !hasFilters
                ? 'Choose an organization to begin'
                : 'No test results found',
            style: const TextStyle(
              color: _ink,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 5),
        Center(
          child: Text(
            !hasFilters
                ? 'Select organization and sample to load tests'
                : 'Try another sample or refresh the list',
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 11),
          ),
        ),
      ],
    );
  }

  Widget _resultCard(_QualityTestResult item) {
    final id = item.resultId!;
    final isNumber = item.testType == 'N';
    final isDropdown = item.testType == 'V';
    final supported = isNumber || isDropdown;
    final currentValue = _valueControllers[id]!.text.trim();
    final dropdownOptions = isDropdown
        ? item.dropdownOptions
        : const <_QualityTestOption>[];
    // Rebuild the dropdown whenever its exact R selection changes.
    final String? selectedDropdownValue = isDropdown &&
        dropdownOptions.any((option) => option.value == currentValue)
        ? currentValue
        : null;
    final edited = currentValue != (_originalValues[id] ?? '').trim();
    final status = item.status.toLowerCase();
    final Color statusBg;
    final Color statusFg;
    final IconData statusIcon;
    if (status.contains('reject') || status.contains('cancel')) {
      statusBg = const Color(0xFFFFEBE9);
      statusFg = const Color(0xFFB83239);
      statusIcon = Icons.cancel_outlined;
    } else if (status.contains('accept') || status.contains('complete')) {
      statusBg = const Color(0xFFE4F6EB);
      statusFg = const Color(0xFF18784C);
      statusIcon = Icons.check_circle_outline_rounded;
    } else if (status.contains('progress')) {
      statusBg = const Color(0xFFE1EFFF);
      statusFg = const Color(0xFF105FC7);
      statusIcon = Icons.timelapse_rounded;
    } else {
      statusBg = const Color(0xFFFFF1DB);
      statusFg = const Color(0xFF9F6214);
      statusIcon = Icons.schedule_rounded;
    }

    return _SwipeToSaveCard(
      key: ValueKey<String>('qc-swipe-card-$id'),
      enabled: supported && !_isSubmitting && !_isLoading,
      loading: _submittingResultId == id,
      onSave: () => _submitResult(item),
      child: Container(
        key: ValueKey<String>('qc-result-$id'),
        decoration: BoxDecoration(
          color: const Color(0xFFE6F5FF), // Restore the previous light sky blue card.
          borderRadius: BorderRadius.circular(14),
          // Always show a blue border, even when the result is unchanged.
          border: Border.all(color: _blue, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F253C5A),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 8),
              child: Row(
                children: [
                  Container(
                    height: 33,
                    width: 33,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F0FF),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(Icons.biotech_rounded,
                        color: _blue, size: 19),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.testName.isEmpty ? item.testCode : item.testName,
                          //maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 18, // WhatsApp-style chat title.
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.status,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 14, // WhatsApp-style chat subtitle.
                            height: 1.2,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 5),
                  if (supported && _submittingResultId == id)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else if (supported)
                    const Icon(
                      Icons.swipe_right_alt_rounded,
                      size: 24,
                      color: _blue,
                    )
                  else
                    _tag(
                      item.testType.isEmpty ? 'Unknown' : item.testType,
                      const Color(0xFFF1F2F6),
                      _muted,
                    ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1, color: _line),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const SizedBox(height: 7),

                  if (isDropdown)
                    DropdownButtonFormField<String>(
                      key: ValueKey<String>(
                          'qc-dropdown-$id-${selectedDropdownValue ?? 'none'}'),
                      initialValue: selectedDropdownValue,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded,
                          color: _blue),
                      items: dropdownOptions.map((option) {
                        return DropdownMenuItem<String>(
                          value: option.value,
                          child: Text(option.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: _ink, fontSize: 16, fontWeight: FontWeight.w600)),
                        );
                      }).toList(),
                      onChanged: (dropdownOptions.isEmpty || _isSubmitting)
                          ? null
                          : (String? value) {
                        if (value == null) return;
                        setState(() =>
                        _valueControllers[id]!.text = value);
                      },
                      hint: const Text('Choose test result',
                          style: TextStyle(color: _muted, fontSize: 16)),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: const Color(0xFFF8FAFE),
                        prefixIcon: const Icon(Icons.fact_check_outlined,
                            color: _blue, size: 18),
                        suffixIcon: currentValue.isNotEmpty && !_isSubmitting
                            ? IconButton(
                          tooltip: 'Clear test result',
                          icon: const Icon(Icons.close_rounded, size: 16),
                          onPressed: () => setState(() =>
                              _valueControllers[id]!.clear()),
                        )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 9),
                        prefixIconConstraints: const BoxConstraints(
                            minWidth: 36, minHeight: 36),
                        suffixIconConstraints: const BoxConstraints(
                            minWidth: 36, minHeight: 36),
                        border: _inputBorder(_line),
                        enabledBorder: _inputBorder(_line),
                        focusedBorder: _inputBorder(_blue, width: 1.5),
                        // helperText: dropdownOptions.isEmpty
                        //     ? 'No options returned for Test ID ${item.testId}'
                        //     : currentValue.isNotEmpty &&
                        //     selectedDropdownValue == null
                        //     ? 'Current value "$currentValue" is not in the options'
                        //     : null,
                        // helperMaxLines: 2,
                      ),
                    )
                  else
                    TextField(
                      key: ValueKey<String>('qc-input-$id'),
                      controller: _valueControllers[id],
                      enabled: isNumber && !_isSubmitting,
                      keyboardType: isNumber
                          ? const TextInputType.numberWithOptions(
                          decimal: true, signed: true)
                          : TextInputType.text,
                      inputFormatters: isNumber
                          ? [
                        TextInputFormatter.withFunction(
                                (oldValue, newValue) {
                              return RegExp(r'^-?\d*(\.\d*)?$')
                                  .hasMatch(newValue.text)
                                  ? newValue
                                  : oldValue;
                            }),
                      ]
                          : null,
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(color: _ink, fontSize: 12),
                      decoration: InputDecoration(
                        labelText: isNumber ? 'Numeric Result' : 'Result',
                        labelStyle: const TextStyle(color: _muted),
                        hintText: isNumber
                            ? 'Enter a number'
                            : 'Unsupported test type',
                        isDense: true,
                        filled: true,
                        fillColor: const Color(0xFFF8FAFE),
                        prefixIcon: Icon(
                            isNumber ? Icons.pin_outlined : Icons.edit_note_rounded,
                            color: _blue),
                        suffixIcon: edited
                            ? const Icon(Icons.edit_rounded, color: _blue, size: 17)
                            : null,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 9),
                        prefixIconConstraints: const BoxConstraints(
                            minWidth: 36, minHeight: 36),
                        suffixIconConstraints: const BoxConstraints(
                            minWidth: 36, minHeight: 36),
                        border: _inputBorder(_line),
                        enabledBorder: _inputBorder(_line),
                        focusedBorder: _inputBorder(_blue, width: 1.5),
                        helperText: !supported
                            ? 'Unsupported TEST_TYPE: ${item.testType}'
                            : isNumber &&
                            (item.minValue.isNotEmpty ||
                                item.maxValue.isNotEmpty)
                            ? 'Specification: ${item.minValue.isEmpty ? '—' : item.minValue} '
                            'to ${item.maxValue.isEmpty ? '—' : item.maxValue}'
                            '${item.unit.isEmpty ? '' : ' ${item.unit}'}'
                            : null,
                      ),
                    ),
                  const SizedBox(height: 10),
                  TextField(
                    key: ValueKey<String>('qc-remarks-$id'),
                    controller: _remarksControllers[id],
                    enabled: !_isSubmitting,
                    minLines: 1,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.newline,
                    style: const TextStyle(color: _ink, fontSize: 13),
                    decoration: InputDecoration(
                      labelText: 'Remarks (Optional)',
                      hintText: 'Enter remarks for this test',
                      labelStyle: const TextStyle(color: _muted),
                      hintStyle: const TextStyle(color: _muted, fontSize: 12),
                      prefixIcon: const Icon(Icons.edit_note_rounded,
                          color: _blue, size: 20),
                      isDense: true,
                      filled: true,
                      fillColor: const Color(0xFFF8FAFE),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 12),
                      border: _inputBorder(_line),
                      enabledBorder: _inputBorder(_line),
                      focusedBorder: _inputBorder(_blue, width: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  Widget _tag(String label, Color background, Color foreground,
      {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11.5, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Swipe the entire test-result card from left to right to save one result.
/// The card is never dismissed from the list.
class _SwipeToSaveCard extends StatefulWidget {
  const _SwipeToSaveCard({
    super.key,
    required this.child,
    required this.enabled,
    required this.loading,
    required this.onSave,
  });

  final Widget child;
  final bool enabled;
  final bool loading;
  final Future<void> Function() onSave;

  @override
  State<_SwipeToSaveCard> createState() => _SwipeToSaveCardState();
}

class _SwipeToSaveCardState extends State<_SwipeToSaveCard> {
  bool _saving = false;

  bool get _canSwipe => widget.enabled && !widget.loading && !_saving;

  @override
  Widget build(BuildContext context) {
    final isSaving = _saving || widget.loading;
    const saveColor = Color(0xFF9A6100);

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Dismissible(
        key: ValueKey<Key?>(widget.key),
        // Keep the horizontal direction during confirmation so the card
        // and the revealed background animate on the same axis.
        direction: (_canSwipe || isSaving)
            ? DismissDirection.startToEnd
            : DismissDirection.none,
        dismissThresholds: const {
          DismissDirection.startToEnd: 0.60,
        },
        movementDuration: const Duration(milliseconds: 220),
        resizeDuration: null,
        background: Container(
          color: const Color(0xFFFFF0CF),
          alignment: AlignmentDirectional.centerStart,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isSaving)
                const SizedBox(
                  width: 27,
                  height: 27,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: saveColor,
                  ),
                )
              else
                const Icon(Icons.save_outlined, color: saveColor, size: 27),
              const SizedBox(height: 4),
              Text(
                isSaving ? 'Saving...' : 'Save',
                style: const TextStyle(
                  color: saveColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        confirmDismiss: (direction) async {
          if (!_canSwipe || direction != DismissDirection.startToEnd) {
            return false;
          }

          setState(() => _saving = true);
          try {
            await widget.onSave(); // Existing single-result PUT API.
          } finally {
            if (mounted) setState(() => _saving = false);
          }

          // Saving is not deletion: always restore the card after the API.
          return false;
        },
        child: widget.child,
      ),
    );
  }
}

