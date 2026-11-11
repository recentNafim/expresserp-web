import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import '../../../../config/app_config.dart';

/// OPM-C-31: Quality Management result entry.
///
/// GET /ords/rpro/quality_management/quality_management
/// Optional: p_sample_id, p_organization_id.
///
/// Result entries remain LOCAL DRAFTS. No save-to-database endpoint
/// has been provided yet; Copy draft exports the prepared update JSON.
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

  static String _str(Object? value) => value == null ? '' : value.toString();
  static int? _intOrNull(Object? value) => int.tryParse(_str(value));
}

class _OpmC31ScreenBodyState extends State<OpmC31ScreenBody> {
  static const String _apiPath =
      '/ords/rpro/quality_management/quality_management';

  final TextEditingController _sampleIdFilter = TextEditingController();
  UserOrg? _selectedOrganization;
  final TextEditingController _searchController = TextEditingController();

  // Controllers are keyed by RESULT_ID so scroll/rebuild/refresh preserves edits.
  final Map<int, TextEditingController> _valueControllers = {};
  final Map<int, String> _originalValues = {};
  final Map<int, _QualityTestResult> _seenResults = {};

  late final String _baseUrl;
  List<_QualityTestResult> _results = [];
  bool _isLoading = false;
  String? _error;
  String? _orgLoadError;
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

  // Retrieve the logged-in user's production organizations whenever this
  // screen opens. The shared bloc may already have a UserOrgSuccess state
  // cached by a different screen/company, so checking only Initial/Error
  // could leave this page with an empty or outdated organization list.
  void _loadOrganizationList() {
    final loggedUser =
        context.read<LoggedUserInfoCubit>().state.userInfoModel;
    if (loggedUser == null) {
      if (mounted) {
        setState(() => _orgLoadError =
        'Logged-in user not found. Please log in again.');
      }
      return;
    }

    if (mounted && _orgLoadError != null) {
      setState(() => _orgLoadError = null);
    }

    context.read<UserOrgBloc>().add(UserOrgGet(
      userId: loggedUser.userId,
      orgType: 'prod',
    ));
  }

  @override
  void dispose() {
    _sampleIdFilter.dispose();
    _searchController.dispose();
    for (final controller in _valueControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Uri _endpoint() {
    final parameters = <String, String>{};
    final sampleId = _sampleIdFilter.text.trim();
    final orgId = _selectedOrganization?.organizationId?.toString() ?? '';
    if (sampleId.isNotEmpty) parameters['p_sample_id'] = sampleId;
    if (orgId.isNotEmpty) parameters['p_organization_id'] = orgId;

    final uri = Uri.parse('$_baseUrl$_apiPath');
    return parameters.isEmpty
        ? uri
        : uri.replace(queryParameters: parameters);
  }

  Future<void> _loadResults() async {
    if (_isLoading) return;

    final sampleId = _sampleIdFilter.text.trim();
    final orgId = _selectedOrganization?.organizationId?.toString() ?? '';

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
        _seenResults[id] = item;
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

  List<_QualityTestResult> get _editedResults {
    return _seenResults.values.where((item) {
      final id = item.resultId;
      if (id == null || (item.testType != 'V' && item.testType != 'N')) {
        return false;
      }
      return _valueControllers[id]?.text.trim() !=
          (_originalValues[id] ?? '').trim();
    }).toList();
  }

  Future<void> _copyDraftJson() async {
    final edited = _editedResults;
    if (edited.isEmpty) return;

    final updates = <Map<String, dynamic>>[];
    for (final item in edited) {
      final value = _valueControllers[item.resultId]!.text.trim();
      final number = value.isEmpty ? null : num.tryParse(value);
      if (item.testType == 'N' && value.isNotEmpty && number == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Invalid number for ${item.testName}.')),
        );
        return;
      }

      updates.add({
        'RESULT_ID': item.resultId,
        'SAMPLE_ID': int.tryParse(item.sampleId),
        'TEST_ID': int.tryParse(item.testId),
        'LAB_ORGANIZATION_ID': int.tryParse(item.labOrgId),
        'TEST_TYPE': item.testType,
        'RESULT_VALUE_NUM': item.testType == 'N' ? number : null,
        'RESULT_VALUE_CHAR': item.testType == 'V' && value.isNotEmpty
            ? value
            : null,
      });
    }

    final draft = const JsonEncoder.withIndent('  ').convert({'data': updates});
    await Clipboard.setData(ClipboardData(text: draft));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${updates.length} draft entries copied. Not saved to Oracle.',
        ),
      ),
    );
  }

  // Original OPM-C-31 template: CommonAppBar, top search, and a
  // vertically scrolling, separated list. Only the data source/card content
  // is updated for Quality Management results.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final visible = _visibleResults;
    final editedCount = _editedResults.length;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final hasFilters = _sampleIdFilter.text.trim().isNotEmpty ||
        _selectedOrganization != null;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: 'opm31${widget.fromName}'),
      body: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          margin: EdgeInsets.fromLTRB(0, 8, 0, keyboardOpen ? 0 : 12),
          child: Column(
            children: [
              const SizedBox(height: 10),
              // Restored top search layout from the earlier page.
              TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onChanged: (value) => setState(() => _search = value),
                onSubmitted: (_) => FocusScope.of(context).unfocus(),
                decoration: InputDecoration(
                  hintText: 'Search sample, item, test...',
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_search.isNotEmpty)
                        IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _search = '');
                          },
                        ),
                      IconButton(
                        tooltip: 'Search results',
                        icon: const Icon(Icons.search),
                        onPressed: () {
                          FocusScope.of(context).unfocus();
                          setState(() => _search = _searchController.text.trim());
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Org dropdown + Sample ID in ONE row, matching OPM-C-49.
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: BlocBuilder<UserOrgBloc, UserOrgState>(
                      builder: (context, state) {
                        final orgs = state is UserOrgSuccess
                            ? state.userOrg
                            : <UserOrg>[];
                        final hint = _orgLoadError != null
                            ? 'Org unavailable'
                            : state is UserOrgError
                            ? 'Org load failed'
                            : state is UserOrgSuccess
                            ? (orgs.isEmpty ? 'No Orgs Available' : 'Select Org')
                            : 'Loading Orgs...';

                        return CustomDropdownSearch<UserOrg>(
                          hintText: hint,
                          value: _selectedOrganization,
                          enabled: orgs.isNotEmpty && !_isLoading,
                          items: orgs,
                          onChanged: (org) {
                            FocusManager.instance.primaryFocus?.unfocus();
                            setState(() => _selectedOrganization = org);
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _sampleIdFilter,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.search,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) => _loadResults(),
                      decoration: InputDecoration(
                        labelText: 'Sample ID',
                        hintText: 'All samples',
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Load filtered results',
                    onPressed: _isLoading ? null : _loadResults,
                    icon: const Icon(Icons.search),
                  ),
                ],
              ),
              BlocBuilder<UserOrgBloc, UserOrgState>(
                builder: (context, state) {
                  if (state is! UserOrgError && _orgLoadError == null) {
                    return const SizedBox.shrink();
                  }
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _loadOrganizationList,
                      icon: const Icon(Icons.refresh, size: 17),
                      label: Text(_orgLoadError ?? 'Retry loading Org list'),
                    ),
                  );
                },
              ),
              // if (hasFilters && !keyboardOpen)
              //   Align(
              //     alignment: Alignment.centerRight,
              //     child: TextButton.icon(
              //       onPressed: _isLoading
              //           ? null
              //           : () {
              //         _sampleIdFilter.clear();
              //         setState(() => _selectedOrganization = null);
              //         _loadResults();
              //       },
              //       icon: const Icon(Icons.clear_all, size: 17),
              //       label: const Text('Clear filters'),
              //     ),
              //   ),
              const SizedBox(height: 10),
              if (_isLoading) const LinearProgressIndicator(minHeight: 3),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Material(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: scheme.onErrorContainer),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _error!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: scheme.onErrorContainer),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.refresh),
                          tooltip: 'Retry',
                          onPressed: _isLoading ? null : _loadResults,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              // if (!keyboardOpen)
              //   Padding(
              //     padding: const EdgeInsets.symmetric(vertical: 5),
              //     child: Row(
              //       children: [
              //         Expanded(
              //           child: Text(
              //             '${visible.length} shown • $_totalRecords API rows',
              //             maxLines: 1,
              //             overflow: TextOverflow.ellipsis,
              //             style: Theme.of(context).textTheme.bodySmall,
              //           ),
              //         ),
              //         IconButton(
              //           tooltip: 'Refresh',
              //           onPressed: _isLoading ? null : _loadResults,
              //           icon: const Icon(Icons.refresh),
              //         ),
              //       ],
              //     ),
              //   ),
              // Expanded absorbs the remaining height when the keyboard opens.
              // The list itself scrolls, so the page never needs a rigid card height.
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _loadResults,
                  child: visible.isEmpty
                      ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 80),
                      Icon(Icons.fact_check_outlined,
                          size: 52, color: scheme.outline),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(_isLoading
                            ? 'Loading results...'
                            : !hasFilters
                            ? 'Select Org or enter Sample ID to load results'
                            : 'No results found'),
                      ),
                    ],
                  )
                      : ListView.separated(
                    key: const PageStorageKey<String>(
                        'opm-c31-original-template-list'),
                    keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 12),
                    itemCount: visible.length,
                    separatorBuilder: (_, __) =>
                    const SizedBox(height: 10),
                    itemBuilder: (context, index) =>
                        _resultCard(visible[index]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      // Avoid a second fixed-height Column while the input keyboard is visible.
      // bottomNavigationBar: keyboardOpen
      //     ? null
      //     : SafeArea(
      //   top: false,
      //   child: _buildDraftBar(context, editedCount),
      // ),
    );
  }

  Widget _buildDraftBar(BuildContext context, int editedCount) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      child: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final summary = Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$editedCount unsaved ${editedCount == 1 ? 'entry' : 'entries'}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  'Draft only • not saved to Oracle',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            );
            final button = OutlinedButton.icon(
              onPressed: editedCount == 0 ? null : _copyDraftJson,
              icon: const Icon(Icons.copy_all_outlined, size: 18),
              label: const Text('Copy draft'),
            );
            if (constraints.maxWidth < 310) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  summary,
                  const SizedBox(height: 6),
                  button,
                ],
              );
            }
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: summary),
                const SizedBox(width: 8),
                button,
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _resultCard(_QualityTestResult item) {
    final scheme = Theme.of(context).colorScheme;
    final id = item.resultId!;
    final isNumber = item.testType == 'N';
    final isText = item.testType == 'V';
    final supported = isNumber || isText;
    final edited = _valueControllers[id]!.text.trim() !=
        (_originalValues[id] ?? '').trim();

    return Card(
      key: ValueKey<String>('qc-result-$id'),
      margin: EdgeInsets.zero,
      elevation: 0,
      color: const Color(0xFFF1F7FF),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: edited ? scheme.primary : const Color(0xFFD6E6F8),
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item.testName.isEmpty ? item.testCode : item.testName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _tag(
                  isNumber
                      ? 'Number (N)'
                      : isText
                      ? 'Text (V)'
                      : (item.testType.isEmpty ? 'Unknown' : item.testType),
                  scheme.secondaryContainer,
                  scheme.onSecondaryContainer,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${item.testCode} • Result #$id',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _tag(
                  'Sample ${item.sampleNo} (ID ${item.sampleId})',
                  scheme.surfaceContainerHighest,
                  scheme.onSurface,
                ),
                if (item.organizationId.isNotEmpty)
                  _tag(
                    'Org ${item.organizationId}',
                    scheme.surfaceContainerHighest,
                    scheme.onSurface,
                  ),
                if (item.status.isNotEmpty)
                  _tag(
                    item.status,
                    scheme.tertiaryContainer,
                    scheme.onTertiaryContainer,
                  ),
              ],
            ),
            const SizedBox(height: 9),
            Text(
              '${item.itemCode} • ${item.itemName}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (item.sampleQty.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(
                  'Sample Qty: ${item.sampleQty} ${item.sampleQtyUom}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 13),
            TextField(
              key: ValueKey<String>('qc-input-$id'),
              controller: _valueControllers[id],
              enabled: supported,
              keyboardType: isNumber
                  ? const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              )
                  : TextInputType.text,
              inputFormatters: isNumber
                  ? [
                TextInputFormatter.withFunction((oldValue, newValue) {
                  return RegExp(r'^-?\d*(\.\d*)?$')
                      .hasMatch(newValue.text)
                      ? newValue
                      : oldValue;
                }),
              ]
                  : null,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: isNumber ? 'Numeric Result' : 'Text Result',
                hintText: isNumber ? 'Enter a number' : 'Enter test result',
                border: const OutlineInputBorder(),
                isDense: true,
                prefixIcon:
                Icon(isNumber ? Icons.pin_outlined : Icons.edit_note),
                suffixIcon: edited
                    ? Icon(Icons.edit, color: scheme.primary, size: 18)
                    : null,
                helperText: !supported
                    ? 'Unsupported TEST_TYPE: ${item.testType}'
                    : isNumber &&
                    (item.minValue.isNotEmpty ||
                        item.maxValue.isNotEmpty)
                    ? 'Specification: ${item.minValue.isEmpty ? '—' : item.minValue} to ${item.maxValue.isEmpty ? '—' : item.maxValue}${item.unit.isEmpty ? '' : ' ${item.unit}'}'
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tag(String label, Color background, Color foreground) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          label,
          style: TextStyle(
            color: foreground,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}



