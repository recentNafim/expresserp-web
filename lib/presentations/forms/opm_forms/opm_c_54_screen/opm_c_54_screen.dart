import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';

class OpmC54Screen extends StatefulWidget {
  const OpmC54Screen({super.key, required this.fromName});

  static const String routeName = 'OPM-C-54-SCREEN';
  static const String routePath = '/OPM-C-54-SCREEN';

  final String fromName;

  @override
  State<OpmC54Screen> createState() => _OpmC54ScreenState();
}

Map<String, dynamic> _lowerKeys(Map row) => row.map(
      (key, value) => MapEntry(key.toString().toLowerCase(), value),
);

String _text(dynamic value, [String fallback = '']) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty || text.toLowerCase() == 'null' ? fallback : text;
}

int? _int(dynamic value) => int.tryParse(_text(value));

// The API may omit nullable fields rather than return explicit nulls.
// Keep item codes as strings so leading zeroes are never lost.
String _qcCode(Map<String, dynamic> row) =>
    _text(row['qc_status_code']).toUpperCase();

String _qcStatusLabel(String code, [String apiLabel = '']) {
  return switch (code.trim().toUpperCase()) {
    '0RT' => 'Retain',
    '1P' => 'Pending',
    '2I' => 'In Progress',
    '3C' => 'Complete',
    '4A' => 'Accepted',
    '5AV' => 'Accepted with Variance',
    '6RJ' => 'Rejected',
    '7CN' => 'Cancelled',
    _ => _text(apiLabel, _text(code, 'No Disposition')),
  };
}

Color _qcStatusColor(String code, ColorScheme colors) {
  return switch (code.trim().toUpperCase()) {
    '4A' => Colors.green.shade700,
    '6RJ' || '7CN' => colors.error,
    '1P' || '5AV' => Colors.orange.shade800,
    '2I' => Colors.blue.shade700,
    '3C' => colors.primary,
    _ => colors.onSurfaceVariant,
  };
}

String _qcItemDescription(Map<String, dynamic> row) =>
    _text(row['item_description'], _text(row['item_name'], 'N/A'));

String _qcQuantity(Map<String, dynamic> row) {
  final quantity = _text(row['sample_qty']);
  final uom = _text(row['sample_qty_uom']);
  if (quantity.isEmpty) return uom.isEmpty ? 'N/A' : 'N/A ($uom)';
  return uom.isEmpty ? quantity : '$quantity $uom';
}

class _QcOrganization {
  const _QcOrganization(this.id, this.name);

  final int id;
  final String name;

  @override
  String toString() => name;
}

class _OpmC54ScreenState extends State<OpmC54Screen> {
  static const String _baseUrl =
      'https://e501.sihirbox.com:8071/ords/rpro/quality_management';
  static const String _organizationApiUrl = '$_baseUrl/org_management';
  static const String _statusApiUrl = '$_baseUrl/item_management';

  final http.Client _client = http.Client();
  List<_QcOrganization> _organizations = [];
  _QcOrganization? _selectedOrganization;
  List<Map<String, dynamic>> _samples = [];
  int _totalSamples = 0;
  int _totalRecords = 0;
  bool _loadingOrganizations = true;
  bool _loadingStatus = false;
  String? _organizationError;
  String? _statusError;
  int _orgRequest = 0;
  int _statusRequest = 0;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _loadOrganizations();
  }

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    if (response.statusCode == 555) {
      throw Exception('ORDS resource error (HTTP 555).');
    }
    dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw Exception('Invalid API response (HTTP ${response.statusCode}).');
    }
    if (decoded is! Map) {
      throw const FormatException('Expected a JSON object.');
    }
    final data = _lowerKeys(decoded);
    final code = _int(data['status_code']) ?? response.statusCode;
    final status = _text(data['status'] ?? data['return_status']).toUpperCase();
    if (response.statusCode < 200 || response.statusCode >= 300 ||
        code != 200 || status == 'E' || status == 'ERROR') {
      throw Exception(_text(data['error_message'],
          _text(data['message'], 'API failed (HTTP ${response.statusCode}).')));
    }
    return data;
  }

  String _errorText(Object error) {
    if (error is TimeoutException) return 'Request timed out. Please retry.';
    if (error is http.ClientException) return 'Network error. Please retry.';
    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<List<_QcOrganization>> _fetchOrganizations(String type) async {
    final uri = Uri.parse(_organizationApiUrl).replace(
      queryParameters: {'p_type': type},
    );
    final response = await _client.get(uri, headers: const {
      'Accept': 'application/json',
    }).timeout(const Duration(seconds: 30));
    final data = _decodeResponse(response);
    final rows = data['data'];
    if (rows is! List) {
      throw const FormatException('Organization data array is missing.');
    }
    return rows.map((row) {
      if (row is! Map) {
        throw const FormatException('Invalid organization record.');
      }
      final fields = _lowerKeys(row);
      final id = _int(fields['r']);
      final name = _text(fields['d']);
      if (id == null || id <= 0 || name.isEmpty) {
        throw const FormatException('Invalid organization D/R values.');
      }
      return _QcOrganization(id, name);
    }).toList();
  }

  Future<void> _loadOrganizations() async {
    final request = ++_orgRequest;
    ++_statusRequest;
    setState(() {
      _loadingOrganizations = true;
      _organizationError = null;
      _organizations = [];
      _selectedOrganization = null;
      _samples = [];
      _totalSamples = 0;
      _totalRecords = 0;
      _loadingStatus = false;
      _statusError = null;
      _search = '';
    });
    try {
      final groups = await Future.wait([
        _fetchOrganizations('INVENTORY'),
        _fetchOrganizations('BATCH'),
        _fetchOrganizations('SUPPLIER'),
      ]);
      final byId = <int, _QcOrganization>{};
      for (final group in groups) {
        for (final org in group) {
          byId.putIfAbsent(org.id, () => org);
        }
      }
      final organizations = byId.values.toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      if (!mounted || request != _orgRequest) return;
      setState(() => _organizations = organizations);
    } catch (error) {
      if (!mounted || request != _orgRequest) return;
      setState(() => _organizationError = _errorText(error));
    } finally {
      if (mounted && request == _orgRequest) {
        setState(() => _loadingOrganizations = false);
      }
    }
  }

  Future<void> _selectOrganization(_QcOrganization? organization) async {
    ++_statusRequest;
    setState(() {
      _selectedOrganization = organization;
      _samples = [];
      _totalSamples = 0;
      _totalRecords = 0;
      _statusError = null;
      _loadingStatus = false;
      _search = '';
    });
    if (organization != null) await _loadQcStatus();
  }

  Future<void> _loadQcStatus() async {
    final organization = _selectedOrganization;
    if (organization == null) return;
    final request = ++_statusRequest;
    bool isCurrent() => mounted && request == _statusRequest &&
        _selectedOrganization?.id == organization.id;

    setState(() {
      _loadingStatus = true;
      _statusError = null;
      _samples = [];
      _totalSamples = 0;
      _totalRecords = 0;
    });
    try {
      final response = await _client.post(
        Uri.parse(_statusApiUrl),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'organization_id': organization.id}),
      ).timeout(const Duration(seconds: 60));
      if (!isCurrent()) return;
      final data = _decodeResponse(response);
      if (_text(data['status']).toUpperCase() != 'S') {
        throw Exception(_text(data['message'], 'QC Status API failed.'));
      }
      if (_int(data['organization_id']) != organization.id) {
        throw const FormatException('Unexpected organization in QC response.');
      }
      final raw = data['items'];
      if (raw is! List) {
        throw const FormatException('QC items array is missing.');
      }
      final rows = raw.map((row) {
        if (row is! Map) throw const FormatException('Invalid QC record.');
        final fields = _lowerKeys(row);
        if (_int(fields['organization_id']) != organization.id ||
            (_int(fields['sample_id']) ?? 0) <= 0) {
          throw const FormatException('Invalid sample or organization ID.');
        }
        return fields;
      }).toList();
      final uniqueCount = rows.map((row) => _int(row['sample_id'])).toSet().length;
      if (!isCurrent()) return;
      setState(() {
        _samples = rows;
        _totalSamples = _int(data['total_samples']) ?? uniqueCount;
        _totalRecords = _int(data['total_records']) ?? rows.length;
      });
    } catch (error) {
      if (isCurrent()) setState(() => _statusError = _errorText(error));
    } finally {
      if (isCurrent()) setState(() => _loadingStatus = false);
    }
  }

  Widget _errorView(String message, VoidCallback onRetry) => Center(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    ),
  );

  Widget _sampleCard(Map<String, dynamic> row) {
    final colors = Theme.of(context).colorScheme;
    final code = _qcCode(row);
    final status = _qcStatusLabel(code, _text(row['qc_status']));
    final color = _qcStatusColor(code, colors);
    final String itemCode = _text(row['item_code'], 'N/A');
    final String itemDescription = _qcItemDescription(row);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Sample No: ${_text(row['sample_no'], '—')}',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                // Chip(
                //   visualDensity: VisualDensity.compact,
                //   backgroundColor: color.withAlpha(24),
                //   side: BorderSide.none,
                //   label: Text(status, style: TextStyle(color: color)),
                // ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '$itemCode- $itemDescription',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              softWrap: true,
            ),
            // Text('Item Code: $itemCode',
            //     style: TextStyle(color: colors.onSurfaceVariant)),
            const SizedBox(height: 12),
            _QcStatusProgress(code: code, status: status),
            // const SizedBox(height: 12),
            // Text('Sample ID: ${_text(row['sample_id'], '—')}'),
            // Text('Item ID: ${_text(row['inventory_item_id'], 'N/A')}'),
            // Text('Quantity: ${_qcQuantity(row)}'),
            // if (_text(row['batch_id']).isNotEmpty)
            //   Text('Batch ID: ${row['batch_id']}'),
            // if (_text(row['supplier_id']).isNotEmpty)
            //   Text('Supplier ID: ${row['supplier_id']}'),
            // if (_text(row['po_header_id']).isNotEmpty)
            //   Text('PO Header ID: ${row['po_header_id']}'),
            // if (_text(row['receipt_id']).isNotEmpty)
            //   Text('Receipt ID: ${row['receipt_id']}'),
            // if (code.isNotEmpty) Text('Status Code: $code'),
            // if (_text(row['event_spec_disp_id']).isNotEmpty)
            //   Text('Event Spec ID: ${row['event_spec_disp_id']}'),
            // if (_text(row['source']).isNotEmpty)
            //   Text('Source: ${row['source']}'),
            // if (_text(row['sample_type']).isNotEmpty)
            //   Text('Sample Type: ${row['sample_type']}'),
            if (_text(row['creation_date']).isNotEmpty)
              Text('Created: ${row['creation_date']}'),
            if (_text(row['last_update_date']).isNotEmpty)
              Text('Updated: ${row['last_update_date']}'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBody() {
    if (_loadingOrganizations || _loadingStatus) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_organizationError != null) {
      return _errorView(_organizationError!, _loadOrganizations);
    }
    if (_organizations.isEmpty) {
      return _errorView('No organizations found.', _loadOrganizations);
    }
    if (_selectedOrganization == null) {
      return const Center(child: Text('Select an organization to view QC status.'));
    }
    if (_statusError != null) return _errorView(_statusError!, _loadQcStatus);
    if (_samples.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadQcStatus,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 60),
            Center(child: Text('No QC samples found.')),
          ],
        ),
      );
    }
    final query = _search.trim().toLowerCase();
    final rows = query.isEmpty ? _samples : _samples.where((row) {
      final code = _qcCode(row);
      final displayStatus = _qcStatusLabel(code, _text(row['qc_status']));
      return displayStatus.toLowerCase().contains(query) ||
          const ['sample_no', 'sample_id', 'inventory_item_id', 'item_code',
            'item_description', 'item_name', 'batch_id', 'qc_status',
            'qc_status_code'].any((key) =>
              _text(row[key]).toLowerCase().contains(query));
    }).toList();
    return RefreshIndicator(
      onRefresh: _loadQcStatus,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
        itemCount: rows.isEmpty ? 1 : rows.length,
        itemBuilder: (context, index) => rows.isEmpty
            ? const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: Text('No matching samples.')),
        )
            : _sampleCard(rows[index]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: 'opm54${widget.fromName}'),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: CustomDropdownSearch<_QcOrganization>(
                              hintText: _loadingOrganizations
                                  ? 'Loading Organizations...'
                                  : 'Select Organization',
                              value: _selectedOrganization,
                              enabled: !_loadingOrganizations && _organizations.isNotEmpty,
                              items: _organizations,
                              onChanged: _selectOrganization,
                              validator: (value) => value == null
                                  ? 'Please Select Organization' : null,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Refresh QC status',
                            onPressed: _loadingOrganizations || _loadingStatus
                                ? null
                                : _selectedOrganization == null
                                ? _loadOrganizations : _loadQcStatus,
                            icon: const Icon(Icons.refresh),
                          ),
                        ],
                      ),
                      if (_selectedOrganization != null) ...[
                        // const SizedBox(height: 10),
                        // Text('Organization ID: ${_selectedOrganization!.id}'),
                        // if (!_loadingStatus && _statusError == null) ...[
                        //   const SizedBox(height: 6),
                        //   Text('Total Samples: $_totalSamples   |   Total Records: $_totalRecords',
                        //       style: const TextStyle(fontWeight: FontWeight.w600)),
                        // ],
                        const SizedBox(height: 10),
                        TextField(
                          key: ValueKey(_selectedOrganization!.id),
                          onChanged: (value) => setState(() => _search = value),
                          decoration: const InputDecoration(
                            hintText: 'Search sample, item name/code, batch or status',
                            prefixIcon: Icon(Icons.search),
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(child: _buildStatusBody()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


// Shows the current disposition as a workflow, not a historical audit trail.
class _QcStatusProgress extends StatelessWidget {
  const _QcStatusProgress({required this.code, required this.status});

  final String code;
  final String status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final normalized = code.trim().toUpperCase();
    final current = switch (normalized) {
      '1P' => 0,
      '2I' => 1,
      '3C' => 2,
      '4A' || '5AV' || '6RJ' => 3,
      _ => -1,
    };
    final activeColor = _qcStatusColor(normalized, colors);
    final completedColor = Colors.green.shade700;
    final inactiveColor = colors.outlineVariant;
    final finalLabel = current == 3 ? _qcStatusLabel(normalized) : 'Decision';
    final labels = ['Pending', 'In Progress', 'Complete', finalLabel];
    final finalIcon = switch (normalized) {
      '4A' => Icons.check_rounded,
      '5AV' => Icons.warning_amber_rounded,
      '6RJ' => Icons.close_rounded,
      _ => Icons.flag_outlined,
    };
    final icons = [
      Icons.schedule_rounded,
      Icons.science_outlined,
      Icons.assignment_turned_in_outlined,
      finalIcon,
    ];

    // Retain and Cancel are not normal linear stages. The API does not
    // provide their preceding history, so do not mark any steps complete.
    if (current < 0) {
      final isCancel = normalized == '7CN';
      final isRetain = normalized == '0RT';
      final label = _qcStatusLabel(normalized, status);
      final color = _qcStatusColor(normalized, colors);
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withAlpha(16),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(isCancel ? Icons.cancel_outlined : isRetain
                ? Icons.inventory_2_outlined : Icons.info_outline,
                color: color, size: 22),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: TextStyle(
              color: color, fontWeight: FontWeight.w600,
            ))),
          ],
        ),
      );
    }

    return Semantics(
      container: true,
      label: 'QC workflow. Current status: $status',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        // decoration: BoxDecoration(
        //   color: colors.surface,
        //   borderRadius: BorderRadius.circular(12),
        //   border: Border.all(color: colors.outlineVariant),
        // ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(labels.length, (index) {
            final isPast = index < current;
            final isCurrent = index == current;
            final nodeColor = isPast ? completedColor : isCurrent
                ? activeColor : inactiveColor;
            final leftColor = index <= current ? completedColor : inactiveColor;
            final rightColor = index < current ? completedColor : inactiveColor;
            return Expanded(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: Container(height: 3,
                          color: index == 0 ? Colors.transparent : leftColor)),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isPast || isCurrent ? nodeColor : colors.surface,
                          border: Border.all(color: nodeColor, width: 2),
                        ),
                        child: Icon(
                          isPast ? Icons.check_rounded : icons[index],
                          size: 17,
                          color: isPast || isCurrent ? Colors.white
                              : colors.onSurfaceVariant,
                        ),
                      ),
                      Expanded(child: Container(height: 3,
                          color: index == labels.length - 1
                              ? Colors.transparent : rightColor)),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Text(
                      labels[index],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.2,
                        fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                        color: isPast || isCurrent ? nodeColor : colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}
