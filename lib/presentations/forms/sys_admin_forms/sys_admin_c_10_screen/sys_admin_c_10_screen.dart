import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/config/app_config.dart';

class SysAdminC10Screen extends StatelessWidget {
  const SysAdminC10Screen({super.key, required this.fromName});

  static const String routeName = 'SYSTEM-ADMINISTRATOR-C-10-SCREEN';
  static const String routePath = '/SYSTEM-ADMINISTRATOR-C-10-SCREEN';

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return SysAdminC10ScreenBody(fromName: fromName);
  }
}

class SysAdminC10ScreenBody extends StatefulWidget {
  const SysAdminC10ScreenBody({super.key, required this.fromName});

  final String fromName;

  @override
  State<SysAdminC10ScreenBody> createState() => _SysAdminC10ScreenBodyState();
}

class _SysAdminC10ScreenBodyState extends State<SysAdminC10ScreenBody> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController _userIdController = TextEditingController();
  final http.Client _client = http.Client();

  static const String _apiPath = '/ords/rpro/sysadmin/usercreation';
  static const Duration _timeout = Duration(seconds: 30);
  static const Map<String, String> _fieldLabels = {
    'user_name': 'User Name',
    'app_user_id': 'App User ID',
    'app_user_name': 'App User Name',
    'mobile_no': 'Mobile Number',
    'user_desg': 'Designation',
    'user_dept': 'Department',
    'user_type': 'User Type',
    'smtp_addr': 'Email Address',
    'data_view_type': 'Data View Type',
  };

  late final Map<String, TextEditingController> _controllers;
  Map<String, dynamic>? _user;
  Map<String, String> _original = {};
  Uri? _loadedUri;
  String? _loadedUserId;
  String _active = '';
  String? _error;
  String? _operation;
  bool get isLoading => _operation != null;

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final key in _fieldLabels.keys) key: TextEditingController(),
    };
  }

  @override
  void dispose() {
    _client.close();
    _userIdController.dispose();
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  // Resolve the currently selected company/server at request time.
  Uri _userUri(String userId) {
    final config = getService<AppConfig>();
    var baseUrl = config.baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (baseUrl.isEmpty) {
      throw const _ApiException('Server URL is not configured.');
    }
    if (baseUrl.toLowerCase().endsWith('/ords/rpro')) {
      baseUrl = baseUrl.substring(0, baseUrl.length - '/ords/rpro'.length);
    }
    final uri = Uri.parse('$baseUrl$_apiPath');
    if (!uri.hasAuthority || !['https', 'http'].contains(uri.scheme)) {
      throw const _ApiException('Invalid server URL.');
    }
    return uri.replace(queryParameters: {'user_id': userId});
  }

  // Add the existing application's authorization headers here if required.
  Map<String, String> get _headers => const {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  Map<String, dynamic> _decodeResponse(http.Response response) {
    final successful = response.statusCode >= 200 && response.statusCode < 300;
    final raw = utf8.decode(response.bodyBytes, allowMalformed: true).trim();
    Map<String, dynamic> data = {};
    if (raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          data = decoded.map((key, value) =>
              MapEntry(key.toString().toLowerCase(), value));
        } else if (decoded is List) {
          data = {'items': decoded};
        } else if (successful) {
          throw const _ApiException('Unexpected API response.');
        }
      } on FormatException {
        if (successful) {
          throw const _ApiException('Server did not return valid JSON.');
        }
      }
    }
    final bodyCode = int.tryParse('${data['status_code'] ?? ''}');
    final status = '${data['return_status'] ?? ''}'.trim().toUpperCase();
    if (!successful ||
        (bodyCode != null && (bodyCode < 200 || bodyCode >= 300)) ||
        (status.isNotEmpty && status != 'S' && status != 'SUCCESS')) {
      final message = data['message']?.toString().trim();
      final code = !successful ? response.statusCode : bodyCode ?? response.statusCode;
      throw _ApiException(
        message != null && message.isNotEmpty
            ? '$message (HTTP/API $code)'
            : 'Request failed (HTTP/API $code).',
      );
    }
    if (raw.isEmpty && response.statusCode != 204) {
      throw const _ApiException('Empty API response. Verify the operation before retrying.');
    }
    return data;
  }

  String _asText(dynamic value) => value?.toString() ?? '';

  String _canonicalId(String value) =>
      BigInt.tryParse(value.trim())?.toString() ?? value.trim();

  Map<String, dynamic> _extractUser(Map<String, dynamic> body, String id) {
    final dynamic items = body['items'];
    dynamic record;
    if (items is List) {
      if (items.isEmpty) {
        throw const _ApiException('User not found.');
      }
      if (items.length != 1) {
        throw const _ApiException('Multiple user records found. Cannot edit safely.');
      }
      record = items.first;
    } else if (body['data'] is Map) {
      record = body['data'];
    } else if (body.containsKey('user_id')) {
      record = body;
    }
    if (record is! Map) {
      throw const _ApiException('User details were not returned by the API.');
    }
    final user = record.map<String, dynamic>(
          (key, value) => MapEntry(key.toString().toLowerCase(), value),
    );
    if (user['user_id'] == null ||
        _canonicalId(_asText(user['user_id'])) != _canonicalId(id)) {
      throw const _ApiException('Returned User ID does not match the requested User ID.');
    }
    return user;
  }

  void _populate(Map<String, dynamic> user, Uri uri) {
    _user = user;
    _loadedUserId = _asText(user['user_id']);
    _loadedUri = uri;
    _active = _asText(user['active']).trim().toUpperCase();
    _original = {
      for (final key in _fieldLabels.keys) key: _asText(user[key]).trim(),
      'active': _active,
    };
    for (final entry in _controllers.entries) {
      entry.value.text = _asText(user[entry.key]);
    }
  }

  void _clearUser() {
    _user = null;
    _loadedUserId = null;
    _loadedUri = null;
    _active = '';
    _original = {};
    for (final controller in _controllers.values) {
      controller.clear();
    }
  }

  Map<String, dynamic> _changedFields() {
    final changes = <String, dynamic>{};
    for (final entry in _controllers.entries) {
      final value = entry.value.text.trim();
      if (value != _original[entry.key]) {
        changes[entry.key] = value.isEmpty ? null : value;
      }
    }
    if (_active != _original['active']) {
      changes['active'] = _active;
    }
    return changes;
  }

  Uri _mutationUri() {
    final id = _loadedUserId;
    final loadedUri = _loadedUri;
    if (id == null || loadedUri == null) {
      throw const _ApiException('Search for a user first.');
    }
    final currentUri = _userUri(id);
    if (currentUri != loadedUri) {
      throw const _ApiException('Server changed. Search for the user again.');
    }
    return currentUri;
  }

  void _notify(String message, {bool error = false}) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? Theme.of(context).colorScheme.error : null,
      behavior: SnackBarBehavior.floating,
    ));
  }

  String _errorText(Object error, {bool mutation = false}) {
    if (error is _ApiException) return error.message;
    if (error is TimeoutException) {
      return mutation
          ? 'Request timed out. Search again to verify the result before retrying.'
          : 'Request timed out. Please try again.';
    }
    if (error is http.ClientException) {
      return mutation
          ? 'Connection failed. Verify the user details before retrying.'
          : 'Could not connect to the server.';
    }
    return mutation
        ? 'Could not confirm the operation. Search again before retrying.'
        : 'Unable to load user details.';
  }

  Future<void> _searchUser() async {
    if (isLoading) return;
    final id = _canonicalId(_userIdController.text);
    if (!RegExp(r'^[0-9]{1,38}$').hasMatch(id) || id == '0') {
      _notify('Enter a valid User ID.', error: true);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _clearUser();
      _error = null;
      _operation = 'Searching user...';
    });
    try {
      final uri = _userUri(id);
      final response = await _client.get(uri, headers: _headers).timeout(_timeout);
      final user = _extractUser(_decodeResponse(response), id);
      if (!mounted) return;
      if (_userUri(id) != uri) {
        throw const _ApiException('Server changed. Please search again.');
      }
      setState(() {
        _userIdController.text = id;
        _populate(user, uri);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = _errorText(error));
    } finally {
      if (mounted) setState(() => _operation = null);
    }
  }

  Future<void> _updateUser() async {
    if (isLoading || _user == null) return;
    if (!(formKey.currentState?.validate() ?? false)) return;
    final changes = _changedFields();
    if (changes.isEmpty) {
      _notify('No changes to update.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _operation = 'Updating user...';
      _error = null;
    });
    try {
      final uri = _mutationUri();
      final response = await _client.put(
        uri,
        headers: _headers,
        body: jsonEncode(changes),
      ).timeout(_timeout);
      final result = _decodeResponse(response);
      if (!mounted) return;
      // Refresh from the database after the update; never retry a write automatically.
      try {
        final refreshed = await _client.get(uri, headers: _headers).timeout(_timeout);
        final user = _extractUser(_decodeResponse(refreshed), _loadedUserId!);
        if (!mounted) return;
        if (_userUri(_loadedUserId!) != uri) {
          throw const _ApiException('Server changed.');
        }
        setState(() => _populate(user, uri));
        _notify(result['message']?.toString() ?? 'User updated successfully.');
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _clearUser();
          _error = 'Update succeeded, but details could not be refreshed. Search again.';
        });
        _notify('User updated. Search again to refresh.');
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = _errorText(error, mutation: true));
      _notify(_error!, error: true);
    } finally {
      if (mounted) setState(() => _operation = null);
    }
  }

  Future<void> _deleteUser() async {
    if (isLoading || _user == null) return;
    final id = _loadedUserId!;
    final name = _asText(_user!['user_name']);
    final targetUri = _loadedUri;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(Icons.warning_amber_rounded,
            color: Theme.of(dialogContext).colorScheme.error),
        title: const Text('Delete User?'),
        content: Text('User ID: $id\nUser Name: $name\n\n'
            'This may permanently delete the user. Do you want to continue?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true || isLoading || _loadedUri != targetUri) return;
    setState(() {
      _operation = 'Deleting user...';
      _error = null;
    });
    try {
      final response = await _client.delete(_mutationUri(), headers: _headers).timeout(_timeout);
      final result = _decodeResponse(response);
      if (!mounted) return;
      setState(() {
        _clearUser();
        _userIdController.clear();
      });
      _notify(result['message']?.toString() ?? 'User deleted successfully.');
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = _errorText(error, mutation: true));
      _notify(_error!, error: true);
    } finally {
      if (mounted) setState(() => _operation = null);
    }
  }

  Widget _field(String key, String label) {
    return TextFormField(
      controller: _controllers[key],
      enabled: !isLoading,
      keyboardType: switch (key) {
        'mobile_no' => TextInputType.phone,
        'smtp_addr' => TextInputType.emailAddress,
        _ => TextInputType.text,
      },
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _readOnlyField(String label, String value) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      child: SelectableText(value.isEmpty ? '—' : value),
    );
  }

  Widget _activeField() {
    final options = <String>{'Y', 'N', if (_active.isNotEmpty) _active};
    return InputDecorator(
      decoration: const InputDecoration(
        labelText: 'Active Status',
        border: OutlineInputBorder(),
        isDense: true,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _active.isEmpty ? null : _active,
          hint: const Text('Select status'),
          isExpanded: true,
          isDense: true,
          items: options.map((value) => DropdownMenuItem<String>(
            value: value,
            child: Text(value == 'Y' ? 'Active (Y)' : value == 'N' ? 'Inactive (N)' : value),
          )).toList(),
          onChanged: isLoading ? null : (value) {
            if (value != null) setState(() => _active = value);
          },
        ),
      ),
    );
  }

  Widget _userDetails() {
    final user = _user!;
    final colors = Theme.of(context).colorScheme;
    final name = _asText(user['user_name']);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 23,
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                  child: const Icon(Icons.person_outline),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name.isEmpty ? 'User Details' : name,
                        style: Theme.of(context).textTheme.titleMedium),
                    Text('User ID: $_loadedUserId'),
                  ],
                )),
                Chip(label: Text(_asText(user['active']).toUpperCase() == 'Y'
                    ? 'Active' : _asText(user['active']).toUpperCase() == 'N'
                    ? 'Inactive' : 'Unknown')),
              ],
            ),
            const SizedBox(height: 20),
            Text('Edit User Information', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 12),
            Form(
              key: formKey,
              child: LayoutBuilder(builder: (context, constraints) {
                final width = constraints.maxWidth >= 650
                    ? (constraints.maxWidth - 12) / 2
                    : constraints.maxWidth;
                return Wrap(
                  spacing: 12,
                  runSpacing: 16,
                  children: [
                    SizedBox(width: width, child: _readOnlyField('User ID', _loadedUserId!)),
                    for (final entry in _fieldLabels.entries)
                      SizedBox(width: width, child: _field(entry.key, entry.value)),
                    SizedBox(width: width, child: _activeField()),
                    SizedBox(width: width, child: _readOnlyField('Created By', _asText(user['created_by']))),
                    SizedBox(width: width, child: _readOnlyField('Creation Date', _asText(user['creation_date']))),
                  ],
                );
              }),
            ),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: isLoading || _changedFields().isEmpty ? null : () {
                    setState(() => _populate(user, _loadedUri!));
                  },
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Reset'),
                ),
                OutlinedButton.icon(
                  onPressed: isLoading ? null : _deleteUser,
                  style: OutlinedButton.styleFrom(foregroundColor: colors.error),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete User'),
                ),
                FilledButton.icon(
                  onPressed: isLoading || _changedFields().isEmpty ? null : _updateUser,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Update User'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Row(
                            children: [
                              Expanded(child: TextField(
                                controller: _userIdController,
                                enabled: !isLoading,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.search,
                                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                decoration: const InputDecoration(
                                  labelText: 'User ID',
                                  hintText: 'Enter User ID',
                                  prefixIcon: Icon(Icons.badge_outlined),
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                onSubmitted: (_) => _searchUser(),
                                onChanged: (value) {
                                  if (_loadedUserId != null &&
                                      _canonicalId(value) != _canonicalId(_loadedUserId!)) {
                                    setState(() {
                                      _clearUser();
                                      _error = null;
                                    });
                                  } else if (_error != null) {
                                    setState(() => _error = null);
                                  }
                                },
                              )),
                              const SizedBox(width: 10),
                              SizedBox(
                                height: 48,
                                child: FilledButton.icon(
                                  onPressed: isLoading ? null : _searchUser,
                                  icon: const Icon(Icons.search),
                                  label: const Text('Search'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (isLoading) ...[
                    const SizedBox(height: 12),
                    const LinearProgressIndicator(),
                    const SizedBox(height: 8),
                    Text(_operation!, textAlign: TextAlign.center),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
                  ],
                  const SizedBox(height: 16),
                  if (_user != null)
                    _userDetails()
                  else if (!isLoading && _error == null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 56),
                      child: Column(children: [
                        Icon(Icons.manage_accounts_outlined, size: 56,
                            color: theme.colorScheme.onSurfaceVariant),
                        const SizedBox(height: 12),
                        Text('No user selected', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        const Text('Enter a User ID to load user details.', textAlign: TextAlign.center),
                      ]),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const UserDetailsWidget(),
    );
  }
}

class _ApiException implements Exception {
  const _ApiException(this.message);
  final String message;
}
