import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import '../../../../config/app_config.dart';

/// OPM-C-31: Quality Management result entry.
///
/// GET /ords/rpro/quality_management/quality_management
/// Optional: p_sample_id, p_organization_id.
///
/// GET results: /ords/rpro/quality_management/quality_management.
/// GET organizations + DELETE sample IDs + PUT submit:
/// /ords/rpro/quality_management/org_management.
/// Selected dropdown R values / numeric results are submitted via the PUT API.
class OpmC31Screen extends StatelessWidget {
  const OpmC31Screen({super.key, required this.fromName});

  static const String routeName = 'OPM-C-31-SCREEN';
  static const String routePath = '/OPM-C-31-SCREEN';

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return OpmC31ScreenBody(fromName: fromName);
  }
}

class OpmC31ScreenBody extends StatefulWidget {
  const OpmC31ScreenBody({super.key, required this.fromName});

  final String fromName;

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

/// A sample ID returned by the DELETE endpoint.
/// The null ID represents the "All Samples" dropdown option.
class _QualitySampleId {
  const _QualitySampleId(this.sampleId);

  final int? sampleId;

  @override
  String toString() => sampleId == null ? 'All Samples' : sampleId.toString();
}

class _OpmC31ScreenBodyState extends State<OpmC31ScreenBody> {
  static const String _apiPath =
      '/ords/rpro/quality_management/quality_management';
  static const String _organizationApiUrl =
      'https://e501.sihirbox.com:8071/ords/rpro/quality_management/org_management';
  // The same resource handles GET (orgs), DELETE (sample IDs), PUT (submit).
  static const String _sampleIdsApiUrl = _organizationApiUrl;
  static const String _submitApiUrl = _organizationApiUrl;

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

  late final String _baseUrl;
  List<_QualityTestResult> _results = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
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

    AppConfig config;
    try {
      config = getService<AppConfig>();
    } catch (_) {
      config = AppConfigImplRfl.instance;
    }
    _baseUrl = config.baseUrl.replaceFirst(RegExp(r'/+$'), '');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadOrganizationList();
      // No result API call on entry: user must supply at least one filter.
    });
  }

  // Load the Quality Management organizations directly from the new GET API.
  // This endpoint needs no user ID, body, or query parameters.
  Future<void> _loadOrganizationList() async {
    if (_isOrgLoading) return;
    setState(() {
      _isOrgLoading = true;
      _orgLoadError = null;
    });

    try {
      final response = await http.get(
        Uri.parse(_organizationApiUrl),
        headers: const {'Accept': 'application/json'},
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
      for (final raw in decoded['data'] as List) {
        if (raw is! Map) continue;
        final id = int.tryParse('${raw['R']}');
        final label = (raw['D'] ?? '').toString().trim();
        if (id == null || label.isEmpty) continue;
        loaded.add(_QualityOrganization(
          organizationId: id,
          displayName: label,
        ));
      }

      if (!mounted) return;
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
      if (!mounted) return;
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

  void _onOrganizationChanged(_QualityOrganization? organization) {
    final oldId = _selectedOrganization?.organizationId;
    final newId = organization?.organizationId;
    if (oldId == newId) return;

    // Invalidate any DELETE response from the previously selected org.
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

  /// DELETE /org_management?p_organization_id=<selected-org>
  /// This server handler returns IDs; it does not delete samples.
  Future<void> _loadSampleIds(int organizationId) async {
    final requestToken = ++_sampleFetchToken;
    setState(() {
      _isSampleLoading = true;
      _sampleLoadError = null;
    });

    try {
      final uri = Uri.parse(_sampleIdsApiUrl).replace(
        queryParameters: {'p_organization_id': organizationId.toString()},
      );
      final response = await http.delete(
        uri,
        headers: const {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 45));

      final body = utf8.decode(response.bodyBytes);
      final trimmed = body.trimLeft().toLowerCase();
      if (trimmed.startsWith('<!doctype') || trimmed.startsWith('<html')) {
        throw const FormatException('Sample ID API returned HTML instead of JSON.');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('DELETE HTTP ${response.statusCode}: ${_shortError(body)}');
      }

      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Invalid sample ID response.');
      }
      if (int.tryParse('${decoded['status_code']}') != 200) {
        throw Exception(decoded['error_message'] ?? decoded['message'] ?? 'Sample ID API error');
      }
      final rawIds = decoded['sample_ids'];
      if (rawIds is! List) {
        throw const FormatException('Sample ID response has no sample_ids array.');
      }

      final ids = <int>{};
      for (final rawId in rawIds) {
        final id = int.tryParse('$rawId');
        if (id != null) ids.add(id);
      }
      final sortedIds = ids.toList()..sort();
      if (!mounted || requestToken != _sampleFetchToken ||
          _selectedOrganization?.organizationId != organizationId) {
        return;
      }
      setState(() {
        _sampleIds = [
          const _QualitySampleId(null),
          ...sortedIds.map(_QualitySampleId.new),
        ];
        // Preserve selection when reloading this same organization's IDs.
        final priorId = _selectedSample?.sampleId;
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
    _searchController.dispose();
    for (final controller in _valueControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Uri _endpoint() {
    final parameters = <String, String>{};
    final sampleId = _selectedSample?.sampleId?.toString() ?? '';
    final orgId = _selectedOrganization?.organizationId.toString() ?? '';
    if (sampleId.isNotEmpty) parameters['p_sample_id'] = sampleId;
    if (orgId.isNotEmpty) parameters['p_organization_id'] = orgId;

    final uri = Uri.parse('$_baseUrl$_apiPath');
    return parameters.isEmpty
        ? uri
        : uri.replace(queryParameters: parameters);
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

  /// Submit exactly one test result from the card that was tapped.
  /// Unsubmitted changes in other cards are kept as they are.
  Future<void> _submitResult(_QualityTestResult item) async {
    if (_isSubmitting || _isLoading) return;

    final id = item.resultId;
    if (id == null) return;

    final controller = _valueControllers[id];
    if (controller == null) return;
    final value = controller.text.trim();
    if (value == (_originalValues[id] ?? '').trim()) return;

    final orgId = int.tryParse(item.organizationId);
    final testId = int.tryParse(item.testId);
    if (orgId == null || testId == null || item.sampleNo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Missing test, org or sample number for ${item.testName}.')),
      );
      return;
    }

    if (item.testType == 'V') {
      if (!item.dropdownOptions.any((option) => option.value == value)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Select a valid option for ${item.testName}.')),
        );
        return;
      }
    } else if (item.testType == 'N') {
      if (value.isNotEmpty && num.tryParse(value) == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Invalid numeric result for ${item.testName}.')),
        );
        return;
      }
    } else {
      return;
    }

    // The results list contains ONLY the row whose Submit button was tapped.
    final requestBody = <String, dynamic>{
      'organization_id': orgId,
      // The procedure expects SAMPLE_NO, not SAMPLE_ID.
      'sample_no': item.sampleNo,
      'results': [
        <String, dynamic>{
          'result_id': id,
          'test_id': testId,
          if (item.testType == 'V') 'result_value_char': value,
          if (item.testType == 'N')
            'result_value_num': value.isEmpty ? null : num.parse(value),
        },
      ],
    };

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _isSubmitting = true;
      _submittingResultId = id;
    });

    try {
      final response = await http.put(
        Uri.parse(_submitApiUrl),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 60));

      final body = utf8.decode(response.bodyBytes);
      dynamic decoded;
      try {
        decoded = jsonDecode(body);
      } on FormatException {
        throw Exception(
          'PUT HTTP ${response.statusCode}: ${_shortError(body)}',
        );
      }
      if (decoded is! Map<String, dynamic>) {
        throw FormatException(
          'Invalid PUT response (HTTP ${response.statusCode}): ${_shortError(body)}',
        );
      }
      final status = int.tryParse('${decoded['status_code']}');
      if (response.statusCode < 200 || response.statusCode >= 300 ||
          status != 200) {
        throw Exception(
          'PUT HTTP ${response.statusCode}: '
              '${decoded['error_message'] ?? decoded['message'] ?? _shortError(body)}',
        );
      }

      final updated = int.tryParse('${decoded['updated_records']}');
      if (updated != 1) {
        throw StateError(
          'Updated ${updated ?? 0} of 1 result for ${item.testName} '
              '(Result #$id).',
        );
      }

      // Clear the unsaved indicator for ONLY the submitted card.
      _originalValues[id] = value;
      if (!mounted) return;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${item.testName} (Result #$id) submitted successfully.')),
      );
      // Refresh from Oracle while preserving drafts in other cards.
      await _loadResults();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Submit failed for ${item.testName}: $e'),
          duration: const Duration(seconds: 7),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _submittingResultId = null;
        });
      }
    }
  }

  // Visual-only redesign: existing GET/DELETE/PUT behavior remains unchanged.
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

    return Scaffold(
      backgroundColor: _canvas,
      resizeToAvoidBottomInset: true,
      // Keep the existing Express ERP app bar and navigation.
      appBar: CommonAppBar(appBartitle: 'opm31${widget.fromName}'),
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
                      ? _emptyResults(hasFilters)
                      : ListView.separated(
                    key: const PageStorageKey<String>(
                        'opm-c31-original-template-list'),
                    keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 20),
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
          TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onChanged: (value) => setState(() => _search = value),
            onSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            style: const TextStyle(fontSize: 13.5, color: _ink),
            decoration: InputDecoration(
              hintText: 'Search sample, item, test...',
              hintStyle: const TextStyle(fontSize: 13, color: _muted),
              prefixIcon: const Icon(Icons.search_rounded, color: _blue, size: 22),
              suffixIcon: _search.isNotEmpty
                  ? IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close_rounded, size: 19),
                onPressed: () {
                  _searchController.clear();
                  setState(() => _search = '');
                },
              )
                  : null,
              filled: true,
              fillColor: _canvas,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              isDense: true,
              border: _inputBorder(_line),
              enabledBorder: _inputBorder(_line),
              focusedBorder: _inputBorder(_blue, width: 1.5),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldHeading('ORGANIZATION', Icons.apartment_rounded),
                    const SizedBox(height: 6),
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
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldHeading('SAMPLE ID', Icons.science_outlined),
                    const SizedBox(height: 6),
                    CustomDropdownSearch<_QualitySampleId>(
                      hintText: _selectedOrganization == null
                          ? 'Select Org first'
                          : _isSampleLoading
                          ? 'Loading...'
                          : _sampleLoadError != null
                          ? 'Load failed'
                          : _sampleIds.length <= 1
                          ? 'All Samples'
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
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                height: 48,
                width: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x271D66DA),
                      blurRadius: 9,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: IconButton.filled(
                  tooltip: 'Load test results',
                  style: IconButton.styleFrom(
                    backgroundColor: _blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  onPressed: (_isLoading || _isSubmitting ||
                      _selectedOrganization == null)
                      ? null
                      : _loadResults,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 23),
                ),
              ),
            ],
          ),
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
          if (_selectedOrganization != null && !keyboardOpen)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 27),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: _muted,
                ),
                onPressed: (_isLoading || _isSubmitting)
                    ? null
                    : () => _onOrganizationChanged(null),
                icon: const Icon(Icons.restart_alt_rounded, size: 16),
                label: const Text('Clear filters', style: TextStyle(fontSize: 11)),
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
                ? 'Select Org and Sample ID, then tap the arrow'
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

    return Container(
      key: ValueKey<String>('qc-result-$id'),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: edited ? _blue : _line,
            width: edited ? 1.5 : 1),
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
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 14,
                          height: 1.1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.testCode}   ·   Result #$id',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: _muted, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 5),
                if (supported)
                  FilledButton.icon(
                    onPressed: edited && !_isSubmitting && !_isLoading
                        ? () => _submitResult(item)
                        : null,
                    icon: _submittingResultId == id
                        ? const SizedBox(
                      width: 13,
                      height: 13,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : const Icon(Icons.cloud_upload_outlined, size: 15),
                    label: Text(
                      _submittingResultId == id ? 'Saving' : 'Submit',
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w800),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: _blue,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFFE7EDF5),
                      disabledForegroundColor: const Color(0xFF929FB1),
                      minimumSize: const Size(0, 30),
                      padding: const EdgeInsets.symmetric(horizontal: 9),
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9)),
                    ),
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
                Wrap(
                  spacing: 5,
                  runSpacing: 4,
                  children: [
                    _tag('Sample ${item.sampleNo}  ·  ID ${item.sampleId}',
                        const Color(0xFFF1F4F9), _ink,
                        icon: Icons.layers_outlined),
                    if (item.organizationId.isNotEmpty)
                      _tag('Org ${item.organizationId}',
                          const Color(0xFFF1F4F9), _ink,
                          icon: Icons.apartment_outlined),
                    if (item.status.isNotEmpty)
                      _tag(item.status, statusBg, statusFg, icon: statusIcon),
                  ],
                ),
                const SizedBox(height: 7),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F9FD),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.inventory_2_outlined,
                          color: _blue, size: 16),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.itemCode}  ·  ${item.itemName}',
                              style: const TextStyle(
                                color: _ink,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                height: 1.25,
                              ),
                            ),
                            if (item.sampleQty.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Sample Qty: ${item.sampleQty} ${item.sampleQtyUom}',
                                style: const TextStyle(
                                  color: _muted,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(Icons.edit_note_rounded, color: _blue, size: 16),
                    const SizedBox(width: 5),
                    const Text(
                      'TEST RESULT',
                      style: TextStyle(
                        color: _ink,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        fontSize: 10,
                      ),
                    ),
                    const Spacer(),
                    if (edited)
                      const Text(
                        'UNSAVED CHANGE',
                        style: TextStyle(
                          color: Color(0xFFB97820),
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 5),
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
                            style: const TextStyle(color: _ink, fontSize: 12)),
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
                        style: TextStyle(color: _muted, fontSize: 12)),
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
                      helperText: dropdownOptions.isEmpty
                          ? 'No options returned for Test ID ${item.testId}'
                          : currentValue.isNotEmpty &&
                          selectedDropdownValue == null
                          ? 'Current value "$currentValue" is not in the options'
                          : null,
                      helperMaxLines: 2,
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
              ],
            ),
          ),
        ],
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
