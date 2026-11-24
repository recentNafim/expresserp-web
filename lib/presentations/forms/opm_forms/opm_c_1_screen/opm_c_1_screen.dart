import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:http/http.dart' as http;
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_36_screen/opm_c_36_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_49_screen/opm_c_49_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_9_screen/opm_c_9_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_10_screen/opm_c_10_screen.dart';


class OpmC1Screen extends StatelessWidget {
  const OpmC1Screen({
    super.key,
    required this.fromName,
  });

  static const String routeName = 'OPM-C-1-SCREEN';
  static const String routePath = '/OPM-C-1-SCREEN';

  final String fromName;

  @override
  Widget build(BuildContext context) {
    // Use the same logged-in user's permitted organizations as other ERP pages.
    return BlocProvider<UserOrgBloc>(
      create: (_) => UserOrgBloc(getService()),
      child: ProductionScreenBody(fromName: fromName),
    );
  }
}

class ProductionScreenBody extends StatelessWidget {
  const ProductionScreenBody({
    super.key,
    required this.fromName,
  });

  final String fromName;

  @override
  Widget build(BuildContext context) {
    final title = fromName.trim();
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppBar(
        appBartitle: title.isEmpty ? 'Batch Status' : title,
      ),
      body: const SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(15, 15, 15, 10),
          child: _OrgBatchStatusPanel(),
        ),
      ),
      bottomNavigationBar: const SafeArea(
        top: false,
        child: UserDetailsWidget(),
      ),
    );
  }
}

class _OrgBatchStatusPanel extends StatefulWidget {
  const _OrgBatchStatusPanel();

  @override
  State<_OrgBatchStatusPanel> createState() => _OrgBatchStatusPanelState();
}

class _OrgBatchStatusPanelState extends State<_OrgBatchStatusPanel> {

  // Resolve the currently selected company's URL at request time.
  // This uses the same AppConfig registered by DIContainer.
  Uri _batchStatusUri(String orgId) {
    final baseUrl = getService<AppConfig>()
        .baseUrl
        .trim()
        .replaceFirst(RegExp(r'/+$'), '');

    if (baseUrl.isEmpty) {
      throw StateError('Company base URL is not configured.');
    }

    return Uri.parse('$baseUrl/ords/rpro/batch/batch_status').replace(
      queryParameters: <String, String>{
        'p_organization_id': orgId,
      },
    );
  }

  final TextEditingController _searchController = TextEditingController();
  String? _selectedOrgId;
  String? _orgAccessError;

  bool _isLoading = false;
  String? _error;
  String? _loadedOrgId;
  int _requestId = 0;

  List<_BatchRecord> _batches = <_BatchRecord>[];
  _BatchSummary _summary = const _BatchSummary();
  String _statusFilter = 'all';

  @override
  void initState() {
    super.initState();
    final user = context.read<LoggedUserInfoCubit>().state.userInfoModel;
    if (user == null || user.userId.trim().isEmpty) {
      _orgAccessError = 'Unable to identify the logged-in user.';
    } else {
      context.read<UserOrgBloc>().add(
        UserOrgGet(userId: user.userId, orgType: 'prod'),
      );
    }
  }

  void _reloadOrganizations() {
    final user = context.read<LoggedUserInfoCubit>().state.userInfoModel;
    if (user == null || user.userId.trim().isEmpty) return;
    context.read<UserOrgBloc>().add(
      UserOrgGet(userId: user.userId, orgType: 'prod'),
    );
  }

  @override
  void dispose() {
    _requestId++;
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadBatchStatus() async {
    final orgId = _selectedOrgId?.trim() ?? '';
    final parsed = int.tryParse(orgId);

    if (parsed == null || parsed <= 0) {
      setState(() {
        _error = 'Please select a valid organization.';
        _loadedOrgId = null;
        _batches = <_BatchRecord>[];
        _summary = const _BatchSummary();
      });
      return;
    }

    FocusScope.of(context).unfocus();
    final thisRequest = ++_requestId;
    setState(() {
      _isLoading = true;
      _error = null;
      _loadedOrgId = null;
      _batches = <_BatchRecord>[];
      _summary = const _BatchSummary();
      _statusFilter = 'all';
      _searchController.clear();
    });

    try {
      final uri = _batchStatusUri(orgId);

      final response = await http.get(
        uri,
        headers: const <String, String>{
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 45));

      if (!mounted || thisRequest != _requestId) return;

      dynamic decoded;
      try {
        decoded = jsonDecode(utf8.decode(response.bodyBytes));
      } on FormatException {
        throw const FormatException(
          'The server did not return valid JSON. '
              'Check the ORDS handler or HTTP 555 error.',
        );
      }

      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Unexpected API response format.');
      }

      final apiStatus = int.tryParse('${decoded['status_code'] ?? ''}');
      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          (apiStatus != null && apiStatus != 200)) {
        final apiMessage = (decoded['message'] ??
            decoded['error_message'] ??
            decoded['error'] ??
            'Request failed')
            .toString();
        final errorCode = decoded['error_code'];
        throw Exception(
          '$apiMessage${errorCode == null ? '' : ' (Code: $errorCode)'}',
        );
      }

      final rawBatches = decoded['batches'];
      if (rawBatches is! List) {
        throw const FormatException('API response is missing the batches list.');
      }

      final records = rawBatches.map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Invalid batch record in response.');
        }
        return _BatchRecord.fromJson(item);
      }).toList(growable: false);

      final rawSummary = decoded['status_summary'];
      final summary = rawSummary is Map<String, dynamic>
          ? _BatchSummary.fromJson(rawSummary, records.length)
          : _BatchSummary.fromBatches(records);

      setState(() {
        _batches = records;
        _summary = summary;
        _loadedOrgId = orgId;
        _isLoading = false;
      });
    } on TimeoutException {
      if (!mounted || thisRequest != _requestId) return;
      setState(() {
        _isLoading = false;
        _error = 'Request timed out. Check your connection and try again.';
      });
    } catch (error) {
      if (!mounted || thisRequest != _requestId) return;
      setState(() {
        _isLoading = false;
        _error = error.toString()
            .replaceFirst('Exception: ', '')
            .replaceFirst('FormatException: ', '');
      });
    }
  }

  List<_BatchRecord> get _visibleBatches {
    final search = _searchController.text.trim().toLowerCase();
    return _batches.where((record) {
      final matchesStatus = _statusFilter == 'all' ||
          (_statusFilter == 'other'
              ? !<int>{1, 2, 3, 4, -1}.contains(record.statusCode)
              : record.statusCode.toString() == _statusFilter);
      final matchesSearch = search.isEmpty ||
          record.batchNo.toLowerCase().contains(search) ||
          record.batchId.toLowerCase().contains(search) ||
          record.statusName.toLowerCase().contains(search);
      return matchesStatus && matchesSearch;
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _organizationInput(),
        if (_isLoading) ...[
          const SizedBox(height: 8),
          const LinearProgressIndicator(),
        ],
        const SizedBox(height: 8),
        Expanded(child: _resultBody()),
      ],
    );
  }

  Future<void> _showOrganizationPicker(
      Map<String, UserOrg> organizations,
      String Function(UserOrg) displayOrg,
      ) async {
    FocusScope.of(context).unfocus();
    String query = '';

    final selectedId = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: FractionallySizedBox(
            heightFactor: 0.85,
            child: SafeArea(
              top: false,
              child: StatefulBuilder(
                builder: (context, setModalState) {
                  final search = query.trim().toLowerCase();
                  final filtered = organizations.entries.where((entry) {
                    final org = entry.value;
                    return search.isEmpty ||
                        entry.key.toLowerCase().contains(search) ||
                        (org.organizationCode ?? '')
                            .toLowerCase()
                            .contains(search) ||
                        (org.organizationName ?? '')
                            .toLowerCase()
                            .contains(search) ||
                        displayOrg(org).toLowerCase().contains(search);
                  }).toList(growable: false);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        child: Text(
                          'Select Organization',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        child: TextField(
                          autofocus: false,
                          onChanged: (value) {
                            setModalState(() => query = value);
                          },
                          decoration: InputDecoration(
                            hintText: 'Search by organization code, name or ID',
                            prefixIcon: const Icon(Icons.search),
                            isDense: true,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: filtered.isEmpty
                            ? const Center(
                          child: Text('No matching organization found'),
                        )
                            : ListView.separated(
                          keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) =>
                          const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final entry = filtered[index];
                            return ListTile(
                              leading: const Icon(Icons.business_outlined),
                              title: Text(displayOrg(entry.value)),
                              trailing: entry.key == _selectedOrgId
                                  ? const Icon(Icons.check_circle)
                                  : null,
                              onTap: () {
                                FocusScope.of(sheetContext).unfocus();
                                Navigator.of(sheetContext).pop(entry.key);
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );

    if (!mounted || selectedId == null || selectedId == _selectedOrgId) {
      return;
    }

    // Only accept organizations still available to the logged-in user.
    final orgState = context.read<UserOrgBloc>().state;
    if (orgState is! UserOrgSuccess ||
        !orgState.userOrg.any(
              (org) => org.organizationId.toString() == selectedId,
        )) {
      return;
    }

    setState(() => _selectedOrgId = selectedId);
    // Preserve the existing automatic batch status API call.
    _loadBatchStatus();
  }

  Widget _organizationInput() {
    return BlocBuilder<UserOrgBloc, UserOrgState>(
      builder: (context, orgState) {
        final loaded = orgState is UserOrgSuccess;
        final organizations = loaded
            ? orgState.userOrg.where((org) =>
        org.organizationId != null && org.organizationId! > 0).toList()
            : <UserOrg>[];

        // The server can occasionally return duplicate organization entries.
        final uniqueOrgs = <String, UserOrg>{};
        for (final org in organizations) {
          uniqueOrgs.putIfAbsent(org.organizationId.toString(), () => org);
        }
        final selected = uniqueOrgs.containsKey(_selectedOrgId)
            ? _selectedOrgId
            : null;

        String displayOrg(UserOrg org) {
          final code = (org.organizationCode ?? '').trim();
          final name = (org.organizationName ?? '').trim();
          final label = <String>[
            if (code.isNotEmpty) code,
            if (name.isNotEmpty) name,
          ].join(' - ');
          return label.isEmpty
              ? 'Organization ${org.organizationId}'
              : '$label (${org.organizationId})';
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: loaded && uniqueOrgs.isNotEmpty
                  ? () => _showOrganizationPicker(uniqueOrgs, displayOrg)
                  : null,
              child: InputDecorator(
                isEmpty: selected == null,
                decoration: InputDecoration(
                  // labelText: 'Organization',
                  prefixIcon: const Icon(Icons.business_outlined),
                  suffixIcon: const Icon(Icons.arrow_drop_down),
                  enabled: loaded && uniqueOrgs.isNotEmpty,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  isDense: true,
                ),
                child: Text(
                  selected != null
                      ? displayOrg(uniqueOrgs[selected]!)
                      : orgState is UserOrgLoading
                      ? 'Loading organizations...'
                      : 'Select organization',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: selected == null
                      ? TextStyle(color: Theme.of(context).hintColor)
                      : null,
                ),
              ),
            ),
            if (orgState is UserOrgLoading) ...[
              const SizedBox(height: 5),
              const LinearProgressIndicator(minHeight: 2),
            ],
            if (orgState is UserOrgError || _orgAccessError != null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _orgAccessError ??
                          'Could not load organizations: ${orgState is UserOrgError ? orgState.error : ''}',
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ),
                  if (_orgAccessError == null)
                    TextButton(
                      onPressed: _reloadOrganizations,
                      child: const Text('Retry'),
                    ),
                ],
              ),
            ] else if (loaded && uniqueOrgs.isEmpty) ...[
              const SizedBox(height: 6),
              const Text('No organizations are available for this user.'),
            ],
          ],
        );
      },
    );
  }

  Widget _resultBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return _StatusMessage(
        icon: Icons.error_outline,
        title: 'Unable to load batch status',
        message: _error!,
        actionLabel: 'Retry',
        onPressed: _loadBatchStatus,
      );
    }

    if (_loadedOrgId == null) {
      return const _StatusMessage(
        icon: Icons.inventory_2_outlined,
        title: 'Batch Status',
        message: 'Select an organization above to load its batches automatically.',
      );
    }

    if (_batches.isEmpty) {
      return _StatusMessage(
        icon: Icons.inbox_outlined,
        title: 'No batches found',
        message: 'No batch data was returned for Organization $_loadedOrgId.',
        actionLabel: 'Refresh',
        onPressed: _loadBatchStatus,
      );
    }

    final visible = _visibleBatches;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _filterChip('all', 'All', _summary.total),
              _filterChip('1', 'Pending', _summary.pending),
              _filterChip('2', 'WIP', _summary.wip),
              _filterChip('3', 'Completed', _summary.completed),
              _filterChip('4', 'Closed', _summary.closed),
              _filterChip('-1', 'Cancelled', _summary.cancelled),
              _filterChip('other', 'Other', _summary.other),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search by batch no, ID or status',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
              onPressed: () {
                _searchController.clear();
                setState(() {});
              },
              icon: const Icon(Icons.close),
            ),
            isDense: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),

        const SizedBox(height: 8),
        Expanded(
          child: visible.isEmpty
              ? const Center(child: Text('No batches match your filter.'))
              : ListView.separated(
            keyboardDismissBehavior:
            ScrollViewKeyboardDismissBehavior.onDrag,
            itemCount: visible.length,
            separatorBuilder: (_, __) => const SizedBox(height: 6),
            itemBuilder: (context, index) => _batchTile(visible[index]),
          ),
        ),
      ],
    );
  }

  Widget _filterChip(String key, String label, int count) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        selected: _statusFilter == key,
        onSelected: (_) => setState(() => _statusFilter = key),
        label: Text('$label ($count)'),
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  Color _statusColor(int status, ColorScheme scheme) {
    switch (status) {
      case 1:
        return Colors.orange.shade800;
      case 2:
        return Colors.blue.shade700;
      case 3:
        return Colors.green.shade700;
      case 4:
        return Colors.teal.shade700;
      case -1:
        return scheme.error;
      default:
        return scheme.onSurfaceVariant;
    }
  }

  Widget _batchTile(_BatchRecord batch) {
    final theme = Theme.of(context);
    final color = _statusColor(batch.statusCode, theme.colorScheme);

    return Material(
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: theme.dividerColor),
        borderRadius: BorderRadius.circular(10),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => _showDetails(batch),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Batch: ${batch.batchNo}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right, size: 18),
                ],
              ),
              const SizedBox(height: 13),
              _batchProgress(batch),
            ],
          ),
        ),
      ),
    );
  }

  // Open the corresponding ERP page for the tapped progress node.
  // Pass the selected batch so target screens can preselect it when available.
  void _openBatchStage(_BatchRecord batch, int stepIndex) {
    final organizationId = int.tryParse(batch.organizationId.trim());
    final batchNumber = batch.batchNo.trim();
    final initialBatchNo = batchNumber.isEmpty ? null : batchNumber;

    late final Widget destination;
    switch (stepIndex) {
      case 0: // Pending
        destination = OpmC36Screen(
          fromName: 'Batch ingredient Change',
          initialOrganizationId: organizationId,
          initialBatchNo: initialBatchNo,
        );
        break;
      case 1: // WIP
        destination = OpmC49Screen(
          fromName: 'New production(No Lot)',
          initialOrganizationId: organizationId,
          initialBatchNo: initialBatchNo,
        );
        break;
      case 2: // Completed
        destination = OpmC9Screen(
          fromName: 'Batch Completion',
          initialBatchNo: initialBatchNo,
        );
        break;
      case 3: // Closed
        destination = OpmC10Screen(
          fromName: 'Batch Close',
          initialBatchNo: initialBatchNo,
        );
        break;
      default:
        return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => destination),
    );
  }

  /// Parcel-tracking style, representing the current batch lifecycle stage.
  /// The API supplies a current status, not a full timestamped event history.
  Widget _batchProgress(_BatchRecord batch) {
    final scheme = Theme.of(context).colorScheme;
    const stepNames = <String>['Pending', 'WIP', 'Completed', 'Closed'];
    final currentIndex = batch.statusCode >= 1 && batch.statusCode <= 4
        ? batch.statusCode - 1
        : -1;

    // Cancellation and special statuses are NOT ordinary forward progress.
    if (currentIndex < 0) {
      final warningColor = _statusColor(batch.statusCode, scheme);
      return Row(
        children: [
          Icon(
            batch.statusCode == -1 ? Icons.cancel_outlined : Icons.info_outline,
            color: warningColor,
            size: 18,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              batch.statusCode == -1
                  ? 'Batch cancelled — normal progress stopped'
                  : 'Current status: ${batch.statusName}',
              style: TextStyle(
                color: warningColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );
    }

    final currentColor = _statusColor(batch.statusCode, scheme);
    final completedColor = Colors.green.shade700;
    final inactiveColor = scheme.outlineVariant;

    // The connector is continuous from the centre of the first circle to
    // the centre of the last circle.  The coloured part ends at the
    // currently reached step, just like a parcel-delivery tracker.
    return Column(
      children: [
        SizedBox(
          height: 28,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final stepWidth = constraints.maxWidth / stepNames.length;
              final connectorStart = stepWidth / 2;
              final connectorLength =
              (constraints.maxWidth - stepWidth)
                  .clamp(0.0, double.infinity)
                  .toDouble();
              final completedLength = connectorLength *
                  (currentIndex / (stepNames.length - 1));

              return Stack(
                alignment: Alignment.center,
                children: [
                  // Unreached part: thin grey connector across all steps.
                  Positioned(
                    top: 12,
                    left: connectorStart,
                    right: connectorStart,
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: inactiveColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  // Reached part: solid green connector up to current node.
                  Positioned(
                    top: 12,
                    left: connectorStart,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      width: completedLength,
                      height: 4,
                      decoration: BoxDecoration(
                        color: completedColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  // Circles render in front of the connector.
                  Row(
                    children: List<Widget>.generate(stepNames.length, (index) {
                      final isDone = index < currentIndex;
                      final isCurrent = index == currentIndex;
                      final nodeColor = isDone
                          ? completedColor
                          : isCurrent
                          ? currentColor
                          : inactiveColor;
                      return Expanded(
                        child: Center(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _openBatchStage(batch, index),
                            child: SizedBox(
                              width: 40,
                              height: 28,
                              child: Center(
                                child: Container(
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    color: isDone || isCurrent
                                        ? nodeColor
                                        : scheme.surface,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: nodeColor, width: 2),
                                  ),
                                  child: isDone
                                      ? const Icon(Icons.check,
                                      size: 16, color: Colors.white)
                                      : isCurrent
                                      ? const Icon(Icons.circle,
                                      size: 9, color: Colors.white)
                                      : null,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: List<Widget>.generate(stepNames.length, (index) {
            final reached = index <= currentIndex;
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _openBatchStage(batch, index),
                child: Text(
                  stepNames[index],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: index == currentIndex
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: index == currentIndex
                        ? currentColor
                        : reached
                        ? completedColor
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  String _shortDate(String value) {
    if (value.isEmpty) return '-';
    return value.length >= 10 ? value.substring(0, 10) : value;
  }

  void _showDetails(_BatchRecord batch) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Batch ${batch.batchNo}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                _batchProgress(batch),
                const Divider(height: 24),
                _detailRow('Batch ID', batch.batchId),
                _detailRow('Organization ID', batch.organizationId),
                _detailRow('Batch Status',
                    '${batch.statusName} (${batch.statusCode})'),
                _detailRow('Batch Type', batch.batchType),
                _detailRow('Delete Mark', batch.deleteMark),
                _detailRow('Terminated Ind.', batch.terminatedInd),
                const Divider(height: 24),
                _detailRow('Plan Start', batch.planStartDate),
                _detailRow('Actual Start', batch.actualStartDate),
                _detailRow('Plan Complete', batch.planCompleteDate),
                _detailRow('Actual Complete', batch.actualCompleteDate),
                _detailRow('Batch Close', batch.batchCloseDate),
                _detailRow('Created', batch.creationDate),
                _detailRow('Last Updated', batch.lastUpdateDate),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: SelectableText(value.isEmpty ? '-' : value)),
        ],
      ),
    );
  }
}

class _BatchRecord {
  const _BatchRecord({
    required this.batchId,
    required this.batchNo,
    required this.organizationId,
    required this.statusCode,
    required this.statusName,
    required this.batchType,
    required this.deleteMark,
    required this.terminatedInd,
    required this.planStartDate,
    required this.actualStartDate,
    required this.planCompleteDate,
    required this.actualCompleteDate,
    required this.batchCloseDate,
    required this.creationDate,
    required this.lastUpdateDate,
  });

  final String batchId;
  final String batchNo;
  final String organizationId;
  final int statusCode;
  final String statusName;
  final String batchType;
  final String deleteMark;
  final String terminatedInd;
  final String planStartDate;
  final String actualStartDate;
  final String planCompleteDate;
  final String actualCompleteDate;
  final String batchCloseDate;
  final String creationDate;
  final String lastUpdateDate;

  static String _field(Map<String, dynamic> json, String key) =>
      json[key]?.toString() ?? '';

  factory _BatchRecord.fromJson(Map<String, dynamic> json) {
    final code = int.tryParse(_field(json, 'batch_status')) ?? 0;
    const fallbackNames = <int, String>{
      -3: 'Converted FPO',
      -1: 'Cancelled',
      1: 'Pending',
      2: 'WIP',
      3: 'Completed',
      4: 'Closed',
    };
    return _BatchRecord(
      batchId: _field(json, 'batch_id'),
      batchNo: _field(json, 'batch_no'),
      organizationId: _field(json, 'organization_id'),
      statusCode: code,
      statusName: _field(json, 'status_name').isNotEmpty
          ? _field(json, 'status_name')
          : (fallbackNames[code] ?? 'Unknown'),
      batchType: _field(json, 'batch_type'),
      deleteMark: _field(json, 'delete_mark'),
      terminatedInd: _field(json, 'terminated_ind'),
      planStartDate: _field(json, 'plan_start_date'),
      actualStartDate: _field(json, 'actual_start_date'),
      planCompleteDate: _field(json, 'plan_cmplt_date'),
      actualCompleteDate: _field(json, 'actual_cmplt_date'),
      batchCloseDate: _field(json, 'batch_close_date'),
      creationDate: _field(json, 'creation_date'),
      lastUpdateDate: _field(json, 'last_update_date'),
    );
  }
}

class _BatchSummary {
  const _BatchSummary({
    this.total = 0,
    this.pending = 0,
    this.wip = 0,
    this.completed = 0,
    this.closed = 0,
    this.cancelled = 0,
    this.other = 0,
  });

  final int total;
  final int pending;
  final int wip;
  final int completed;
  final int closed;
  final int cancelled;
  final int other;

  static int _value(Map<String, dynamic> json, String field) =>
      int.tryParse('${json[field] ?? 0}') ?? 0;

  factory _BatchSummary.fromJson(Map<String, dynamic> json, int total) {
    return _BatchSummary(
      total: total,
      pending: _value(json, 'pending'),
      wip: _value(json, 'wip'),
      completed: _value(json, 'completed'),
      closed: _value(json, 'closed'),
      cancelled: _value(json, 'cancelled'),
      other: _value(json, 'other'),
    );
  }

  factory _BatchSummary.fromBatches(List<_BatchRecord> batches) {
    int count(int status) =>
        batches.where((batch) => batch.statusCode == status).length;
    return _BatchSummary(
      total: batches.length,
      pending: count(1),
      wip: count(2),
      completed: count(3),
      closed: count(4),
      cancelled: count(-1),
      other: batches
          .where((batch) =>
      !<int>{1, 2, 3, 4, -1}.contains(batch.statusCode))
          .length,
    );
  }
}

class _StatusMessage extends StatelessWidget {
  const _StatusMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onPressed,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 52, color: theme.colorScheme.outline),
              const SizedBox(height: 12),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center),
              if (actionLabel != null && onPressed != null) ...[
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: onPressed,
                  icon: const Icon(Icons.refresh),
                  label: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
