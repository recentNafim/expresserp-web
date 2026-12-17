import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

class OpmC53Screen extends StatefulWidget {
  const OpmC53Screen({super.key, required this.fromName});

  static const String routeName = 'OPM-C-53-SCREEN';
  static const String routePath = '/OPM-C-53-SCREEN';

  final String fromName;

  @override
  State<OpmC53Screen> createState() => _OpmC53ScreenState();
}

class _OpmC53ScreenState extends State<OpmC53Screen> {
  late final UserInfoModel? loggedUser;
  late final String _baseUrl;
  final http.Client _client = http.Client();
  final TextEditingController _searchController = TextEditingController();

  List<_Organization> _organizations = [];
  List<_StockItem> _items = [];
  int? _selectedOrganizationId;
  String? _selectedSubinventory;
  String _searchQuery = '';
  bool _loadingOrganizations = false;
  bool _loadingStock = false;
  String? _organizationError;
  String? _stockError;
  int _stockRequestId = 0;

  @override
  void initState() {
    super.initState();
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel;
    // Use the same company configuration as OPM-C-36.
    AppConfig config;
    try {
      config = getService<AppConfig>();
    } catch (_) {
      config = AppConfigImplRfl.instance;
    }
    _baseUrl = config.baseUrl.replaceFirst(RegExp(r'/+$'), '');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fetchOrganizations();
    });
  }

  @override
  void dispose() {
    _client.close();
    _searchController.dispose();
    super.dispose();
  }

  String _loggedUserId() {
    final dynamic user = loggedUser;
    if (user == null) return '';
    try {
      final dynamic data = user.toJson();
      if (data is Map) {
        for (final entry in data.entries) {
          if (entry.key.toString().toLowerCase().replaceAll('_', '') == 'userid') {
            final value = entry.value?.toString().trim() ?? '';
            if (value.isNotEmpty) return value;
          }
        }
      }
    } catch (_) {}
    try {
      return user.userId?.toString().trim() ?? '';
    } catch (_) {
      return '';
    }
  }

  Future<dynamic> _post(String path, Map<String, dynamic> body) async {
    final response = await _client.post(
      Uri.parse('$_baseUrl$path'),
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(body),
    ).timeout(const Duration(seconds: 45));

    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw Exception('Invalid API response (HTTP ${response.statusCode}).');
    }

    final code = decoded is Map ? _field(decoded, ['status_code']) : null;
    if (response.statusCode < 200 || response.statusCode >= 300 ||
        (code != null && code.toString() != '200')) {
      final message = decoded is Map ? _field(decoded, ['message']) : null;
      throw Exception(message ?? 'Request failed (HTTP ${response.statusCode}).');
    }
    return decoded;
  }

  Future<void> _fetchOrganizations() async {
    if (_loadingOrganizations) return;
    setState(() {
      _loadingOrganizations = true;
      _organizationError = null;
    });
    try {
      final userId = _loggedUserId();
      if (userId.isEmpty) throw Exception('Logged User ID not found.');
      final data = await _post('/ords/rpro/batch/userorgs', {'userid': userId});
      final rows = _readList(data, ['user_orgs', 'userOrgs', 'organizations', 'items', 'data']);
      final organizations = <int, _Organization>{};
      for (final row in rows) {
        if (row is! Map) continue;
        final org = _Organization.fromJson(row);
        if (org.id > 0) organizations[org.id] = org;
      }
      final list = organizations.values.toList()
        ..sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));
      if (!mounted) return;
      setState(() {
        _organizations = list;
        _loadingOrganizations = false;
        if (list.isEmpty) _organizationError = 'No organization found for this user.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingOrganizations = false;
        _organizationError = _errorText(e);
      });
    }
  }

  Future<void> _selectOrganization(int? id) async {
    if (id == null || id == _selectedOrganizationId) return;
    setState(() {
      _selectedOrganizationId = id;
      _selectedSubinventory = null;
      _items = [];
      _stockError = null;
      _searchQuery = '';
      _searchController.clear();
    });
    await _fetchStock();
  }

  Future<void> _fetchStock() async {
    final organizationId = _selectedOrganizationId;
    if (organizationId == null) return;
    final requestId = ++_stockRequestId;
    setState(() {
      _loadingStock = true;
      _stockError = null;
      _items = [];
    });
    try {
      final data = await _post('/ords/rpro/invtran/orgwise_item', {
        'organization_id': organizationId,
      });
      final rows = _readList(data, ['itemStock'], allowFallback: false);
      final items = <_StockItem>[];
      for (final row in rows) {
        if (row is! Map) throw const FormatException('Invalid stock row.');
        final item = _StockItem.fromJson(row);
        if (item.organizationId != organizationId) {
          throw const FormatException('Stock response contains a different organization.');
        }
        items.add(item);
      }
      items.sort((a, b) {
        final byCode = a.code.compareTo(b.code);
        return byCode != 0 ? byCode : a.subinventory.compareTo(b.subinventory);
      });
      if (!mounted || requestId != _stockRequestId) return;
      setState(() {
        _items = items;
        if (!_items.any((item) => item.subinventory == _selectedSubinventory)) {
          _selectedSubinventory = null;
        }
        _loadingStock = false;
      });
    } catch (e) {
      if (!mounted || requestId != _stockRequestId) return;
      setState(() {
        _loadingStock = false;
        _stockError = _errorText(e);
        _selectedSubinventory = null;
      });
    }
  }

  List<String> get _subinventories => _items
      .map((item) => item.subinventory)
      .where((value) => value.isNotEmpty)
      .toSet().toList()..sort();

  List<_StockItem> get _filteredItems {
    final q = _searchQuery.trim().toLowerCase();
    return _items.where((item) {
      if (_selectedSubinventory != null && item.subinventory != _selectedSubinventory) {
        return false;
      }
      return q.isEmpty || item.code.toLowerCase().contains(q) ||
          item.name.toLowerCase().contains(q) ||
          item.inventoryItemId.toString().contains(q) ||
          item.subinventory.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final filtered = _filteredItems;
    final subinventories = _subinventories;
    final uniqueItemCount = filtered.map((item) => item.inventoryItemId).toSet().length;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: colors.surface,
      appBar: CommonAppBar(appBartitle: 'opm53${widget.fromName}'),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              isExpanded: true,
                              value: _selectedOrganizationId,
                              decoration: InputDecoration(
                                labelText: 'Organization',
                                prefixIcon: const Icon(Icons.business_outlined),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                isDense: true,
                              ),
                              hint: Text(_loadingOrganizations ? 'Loading organizations...' : 'Select Organization'),
                              items: _organizations.map((org) => DropdownMenuItem<int>(
                                value: org.id,
                                child: Text(org.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                              )).toList(),
                              onChanged: _loadingOrganizations || _organizations.isEmpty ? null : _selectOrganization,
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: 'Refresh stock',
                            onPressed: _selectedOrganizationId == null || _loadingStock ? null : _fetchStock,
                            icon: const Icon(Icons.refresh),
                          ),
                        ],
                      ),
                      if (_organizationError != null) ...[
                        const SizedBox(height: 8),
                        Text(_organizationError!, style: TextStyle(color: colors.error)),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(onPressed: _fetchOrganizations, child: const Text('Retry organizations')),
                        ),
                      ],
                      const SizedBox(height: 10),
                      TextField(
                        controller: _searchController,
                        enabled: !_loadingStock && _items.isNotEmpty,
                        onChanged: (value) => setState(() => _searchQuery = value),
                        decoration: InputDecoration(
                          labelText: 'Search Item',
                          hintText: 'Item code, name, ID or subinventory',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchQuery.isEmpty ? null : IconButton(
                            tooltip: 'Clear search',
                            onPressed: () => setState(() {
                              _searchController.clear();
                              _searchQuery = '';
                            }),
                            icon: const Icon(Icons.close),
                          ),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        // Recreate the form field when the data/filter changes.
                        key: ValueKey<String>('${_selectedOrganizationId}_${_selectedSubinventory ?? ''}_${subinventories.join('|')}'),
                        isExpanded: true,
                        value: subinventories.contains(_selectedSubinventory) ? _selectedSubinventory : '',
                        decoration: InputDecoration(
                          labelText: 'Subinventory',
                          prefixIcon: const Icon(Icons.warehouse_outlined),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          isDense: true,
                        ),
                        items: [
                          const DropdownMenuItem(value: '', child: Text('All Subinventories')),
                          ...subinventories.map((code) => DropdownMenuItem(value: code, child: Text(code))),
                        ],
                        onChanged: _loadingStock || subinventories.isEmpty ? null : (value) {
                          setState(() => _selectedSubinventory = value == null || value.isEmpty ? null : value);
                        },
                      ),
                      if (_selectedOrganizationId != null && !_loadingStock && _stockError == null) ...[
                        const SizedBox(height: 10),
                        Text('$uniqueItemCount unique item(s) • ${filtered.length} of ${_items.length} stock rows',
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ],
                  ),
                ),
                if (_loadingOrganizations || _loadingStock) const LinearProgressIndicator(),
                Expanded(child: _buildResults(filtered)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResults(List<_StockItem> filtered) {
    if (_loadingOrganizations || _loadingStock) {
      return Center(child: Text(_loadingOrganizations ? 'Loading organizations...' : 'Loading on-hand stock...'));
    }
    if (_selectedOrganizationId == null) {
      return const Center(child: Text('Please select an organization.'));
    }
    if (_stockError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_stockError!, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              OutlinedButton(onPressed: _fetchStock, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    if (filtered.isEmpty) {
      return Center(child: Text(_items.isEmpty ? 'No on-hand stock records found.' : 'No matching item found.'));
    }
    return RefreshIndicator(
      onRefresh: _fetchStock,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        itemCount: filtered.length,
        itemBuilder: (context, index) => _buildStockCard(filtered[index]),
      ),
    );
  }

  Widget _buildStockCard(_StockItem item) {
    final theme = Theme.of(context);
    final quantity = _formatQuantity(item.onhandStock);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${item.code} — ${item.name}', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            // const SizedBox(height: 4),
            // Text('Item ID: ${item.inventoryItemId}', style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                Text('Subinventory: ${item.subinventory.isEmpty ? "—" : item.subinventory}'),
                Text('UOM: ${item.uom.isEmpty ? "—" : item.uom}'),
              ],
            ),
            const Divider(height: 20),
            Row(
              children: [
                const Expanded(child: Text('On-hand Stock')),
                Flexible(
                  child: Text('$quantity ${item.uom}'.trim(),
                      textAlign: TextAlign.end,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Normalize case and underscores for the existing ORDS response aliases.
String _normalizedKey(Object? key) => key.toString().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

dynamic _field(Map data, List<String> aliases) {
  for (final alias in aliases) {
    for (final entry in data.entries) {
      if (_normalizedKey(entry.key) == _normalizedKey(alias) && entry.value != null) return entry.value;
    }
  }
  return null;
}

String _stringField(Map data, List<String> aliases) => _field(data, aliases)?.toString().trim() ?? '';
int _intField(Map data, List<String> aliases) => int.tryParse(_stringField(data, aliases)) ?? 0;

List<dynamic> _readList(dynamic data, List<String> aliases, {bool allowFallback = true}) {
  if (data is List && allowFallback) return data;
  if (data is Map) {
    final value = _field(data, aliases);
    if (value is List) return value;
    if (allowFallback) {
      for (final entry in data.values) {
        if (entry is List) return entry;
      }
    }
  }
  throw const FormatException('API response does not contain the expected list.');
}

String _errorText(Object error) {
  if (error is TimeoutException) return 'Request timed out. Please try again.';
  return error.toString().replaceFirst(RegExp(r'^(Exception|FormatException):\s*'), '');
}

String _formatQuantity(num value) {
  final text = value.toString();
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

class _Organization {
  const _Organization({required this.id, required this.code, required this.name});
  final int id;
  final String code;
  final String name;

  factory _Organization.fromJson(Map json) => _Organization(
    id: _intField(json, ['organization_id', 'org_id', 'r']),
    code: _stringField(json, ['organization_code', 'org_code', 'code']),
    name: _stringField(json, ['organization_name', 'org_name', 'name', 'd']),
  );

  String get label => [if (code.isNotEmpty) code, if (name.isNotEmpty) name].isEmpty
      ? id.toString() : [if (code.isNotEmpty) code, if (name.isNotEmpty) name].join(' - ');
}

class _StockItem {
  const _StockItem({required this.organizationId, required this.inventoryItemId,
    required this.code, required this.name, required this.uom, required this.subinventory,
    required this.onhandStock});

  final int organizationId;
  final int inventoryItemId;
  final String code;
  final String name;
  final String uom;
  final String subinventory;
  final num onhandStock;

  factory _StockItem.fromJson(Map json) {
    final raw = _field(json, ['ONHAND_STOCK']);
    final quantity = raw is num ? raw : num.tryParse(raw?.toString() ?? '');
    if (quantity == null || !quantity.isFinite) {
      throw const FormatException('Invalid or missing ONHAND_STOCK.');
    }
    final organizationId = _intField(json, ['ORGANIZATION_ID']);
    final inventoryItemId = _intField(json, ['INVENTORY_ITEM_ID']);
    if (organizationId <= 0 || inventoryItemId <= 0) {
      throw const FormatException('Invalid organization or inventory item ID.');
    }
    return _StockItem(
      organizationId: organizationId,
      inventoryItemId: inventoryItemId,
      code: _stringField(json, ['ITEM_CODE']),
      name: _stringField(json, ['ITEM_NAME', 'DESCRIPTION']),
      uom: _stringField(json, ['UOM']),
      subinventory: _stringField(json, ['SUBINVENTORY_CODE']),
      onhandStock: quantity,
    );
  }
}
