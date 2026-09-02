

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';

import '../../../../config/app_config.dart';

class SysAdminC9Screen extends StatelessWidget {
  const SysAdminC9Screen({
    super.key,
    required this.fromName,
  });

  static const String routeName =
      'SYSTEM-ADMINISTRATOR-C-9-SCREEN';

  static const String routePath =
      '/SYSTEM-ADMINISTRATOR-C-9-SCREEN';

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return SysAdminC9ScreenBody(
      fromName: fromName,
    );
  }
}

class SysAdminC9ScreenBody extends StatefulWidget {
  const SysAdminC9ScreenBody({
    super.key,
    required this.fromName,
  });

  final String fromName;

  @override
  State<SysAdminC9ScreenBody> createState() =>
      _SysAdminC9ScreenBodyState();
}

class _SysAdminC9ScreenBodyState
    extends State<SysAdminC9ScreenBody> {
  // ============================================================
  // FORM / CONTROLLERS
  // ============================================================

  final GlobalKey<FormState> formKey =
  GlobalKey<FormState>();

  final TextEditingController _userIdController =
  TextEditingController();

  // ============================================================
  // DYNAMIC BASE URL
  // ============================================================

  late final AppConfig _config;
  late final String _baseUrl;

  // এই page-এ শুধু GET এবং PUT এর জন্য এই endpoint ব্যবহার হবে।
  static const String _orgAccessPath =
      '/ords/rpro/sysadmin/OrgAccessCreation';

  // ============================================================
  // STATE
  // ============================================================

  bool _isLoadingAccess = false;

  String? _removingOrgId;

  bool _hasSearched = false;

  String _loadedUserId = '';
  String _loadedUserName = '';

  List<_OrgAccessModel> _orgAccessList = [];

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    // ==========================================================
    // GET DYNAMIC BASE URL
    // ==========================================================

    _config = getService<AppConfig>();

    _baseUrl = _config.baseUrl
        .trim()
        .replaceAll(
      RegExp(r'/$'),
      '',
    );

    debugPrint(
      '===========================================',
    );
    debugPrint(
      'SYS ADMIN BASE URL => $_baseUrl',
    );
    debugPrint(
      '===========================================',
    );

  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _userIdController.dispose();

    super.dispose();
  }

  // ============================================================
  // URI BUILDER
  // ============================================================

  Uri _u(
      String path, {
        Map<String, dynamic>? query,
      }) {
    final String normalizedPath =
    path.startsWith('/') ? path : '/$path';

    String finalUrl;

    // ----------------------------------------------------------
    // baseUrl যদি already /ords/rpro পর্যন্ত থাকে,
    // duplicate /ords/rpro prevent করবে।
    // ----------------------------------------------------------

    const String ordsPrefix = '/ords/rpro';

    if (_baseUrl
        .toLowerCase()
        .endsWith(ordsPrefix) &&
        normalizedPath
            .toLowerCase()
            .startsWith('$ordsPrefix/')) {
      finalUrl =
      '$_baseUrl${normalizedPath.substring(ordsPrefix.length)}';
    } else {
      finalUrl = '$_baseUrl$normalizedPath';
    }

    Uri uri = Uri.parse(finalUrl);

    if (query != null && query.isNotEmpty) {
      uri = uri.replace(
        queryParameters: query.map(
              (key, value) => MapEntry(
            key,
            value?.toString() ?? '',
          ),
        ),
      );
    }

    return uri;
  }

  // ============================================================
  // RESPONSE DECODER
  // ============================================================

  Map<String, dynamic> _decodeResponse(
      http.Response response,
      ) {
    try {
      if (response.body.trim().isEmpty) {
        return {};
      }

      final dynamic decoded =
      jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      if (decoded is Map) {
        return Map<String, dynamic>.from(
          decoded,
        );
      }

      return {};
    } catch (e) {
      debugPrint(
        'JSON DECODE ERROR => $e',
      );

      return {};
    }
  }

  // ============================================================
  // API SUCCESS CHECK
  // ============================================================

  bool _isApiSuccess(
      http.Response response,
      Map<String, dynamic> body,
      ) {
    final bool httpSuccess =
        response.statusCode >= 200 &&
            response.statusCode < 300;

    if (!httpSuccess) {
      return false;
    }

    final int? apiStatusCode = int.tryParse(
      body['status_code']?.toString() ?? '',
    );

    // Body-তে status_code না থাকলে HTTP success-ই ধরা হবে।
    if (apiStatusCode == null) {
      return true;
    }

    return apiStatusCode == 200;
  }

  // ============================================================
  // GET API MESSAGE
  // ============================================================

  String _getApiMessage(
      Map<String, dynamic> body, {
        String defaultMessage = 'Something went wrong.',
      }) {
    final String message =
        body['message']?.toString().trim() ?? '';

    final String errorMessage =
        body['error_message']?.toString().trim() ?? '';

    final String error =
        body['error']?.toString().trim() ?? '';

    if (errorMessage.isNotEmpty) {
      return errorMessage;
    }

    if (message.isNotEmpty) {
      return message;
    }

    if (error.isNotEmpty) {
      return error;
    }

    return defaultMessage;
  }

  // ============================================================
  // CHECK WHETHER ACCESS ROW IS ACTIVE
  // ============================================================

  bool _isActiveAccess(_OrgAccessModel access) {
    final String allocate =
    access.allocate.trim().toUpperCase();

    final String transact =
    access.transact.trim().toUpperCase();

    final String tripFlag =
    access.tripUserFlag.trim().toUpperCase();

    // পুরোনো GET response-এ permission flags না থাকলেও
    // record-টাকে active ধরে দেখানো হবে।
    if (allocate.isEmpty &&
        transact.isEmpty &&
        tripFlag.isEmpty) {
      return true;
    }

    return allocate == 'Y' ||
        transact == 'Y' ||
        tripFlag == 'Y';
  }

  // ============================================================
  // GET - USER ORGANIZATION ACCESS
  //
  // GET
  // /OrgAccessCreation?userid=506618
  // ============================================================

  Future<void> _getUserOrgAccess({
    bool showSuccessMessage = false,
  }) async {
    final String userId =
    _userIdController.text.trim();

    if (userId.isEmpty) {
      _showMessage(
        'Please enter User ID first.',
        isError: true,
      );
      return;
    }

    FocusScope.of(context).unfocus();

    if (!mounted) return;

    setState(() {
      _isLoadingAccess = true;
      _hasSearched = true;
      _loadedUserId = userId;
      _loadedUserName = '';
      _orgAccessList = [];
    });

    try {
      final Uri uri = _u(
        _orgAccessPath,
        query: {
          'userid': userId,
        },
      );

      debugPrint(
        '===========================================',
      );
      debugPrint(
        'GET USER ORG ACCESS',
      );
      debugPrint(
        'URL => $uri',
      );
      debugPrint(
        'USER ID => $userId',
      );
      debugPrint(
        '===========================================',
      );

      final http.Response response =
      await http.get(
        uri,
        headers: const {
          'Accept': 'application/json',
        },
      );

      debugPrint(
        'GET STATUS CODE => ${response.statusCode}',
      );
      debugPrint(
        'GET RESPONSE => ${response.body}',
      );

      final Map<String, dynamic> body =
      _decodeResponse(response);

      // ========================================================
      // API ERROR
      // ========================================================

      if (!_isApiSuccess(response, body)) {
        if (!mounted) return;

        setState(() {
          _orgAccessList = [];
        });

        _showMessage(
          _getApiMessage(
            body,
            defaultMessage:
            'Failed to load organization access.',
          ),
          isError: true,
        );

        return;
      }

      // ========================================================
      // ORG_ACCESS_DATA ARRAY
      // ========================================================

      final dynamic rawAccessData =
          body['ORG_ACCESS_DATA'] ??
              body['org_access_data'];

      final List<_OrgAccessModel> loadedList = [];

      if (rawAccessData is List) {
        for (final dynamic item in rawAccessData) {
          if (item is! Map) {
            continue;
          }

          final _OrgAccessModel access =
          _OrgAccessModel.fromJson(
            Map<String, dynamic>.from(item),
          );

          // PUT revoke API ALLOCATE / TRANSACT / TRIP_USER_FLAG = N
          // করে। তাই শুধু active access list-এ দেখাবো।
          if (_isActiveAccess(access)) {
            loadedList.add(access);
          }
        }
      }

      // Org code -> Org name sort
      loadedList.sort(
            (_OrgAccessModel a, _OrgAccessModel b) {
          final int codeCompare =
          a.organizationCode
              .toLowerCase()
              .compareTo(
            b.organizationCode
                .toLowerCase(),
          );

          if (codeCompare != 0) {
            return codeCompare;
          }

          return a.organizationName
              .toLowerCase()
              .compareTo(
            b.organizationName.toLowerCase(),
          );
        },
      );

      if (!mounted) return;

      setState(() {
        _loadedUserId =
            body['user_id']?.toString().trim() ??
                userId;

        _loadedUserName =
            body['user_name']?.toString().trim() ??
                '';

        _orgAccessList = loadedList;
      });

      debugPrint(
        '===========================================',
      );
      debugPrint(
        'ACTIVE ORG ACCESS => ${_orgAccessList.length}',
      );
      debugPrint(
        '===========================================',
      );

      if (showSuccessMessage) {
        _showMessage(
          'Organization access loaded successfully.',
        );
      }
    } catch (e, stackTrace) {
      debugPrint(
        'GET ORG ACCESS ERROR => $e',
      );
      debugPrint(
        'STACK TRACE => $stackTrace',
      );

      if (!mounted) return;

      setState(() {
        _orgAccessList = [];
      });

      _showMessage(
        'Failed to load organization access: $e',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingAccess = false;
        });
      }
    }
  }

  // ============================================================
  // PUT - REMOVE / REVOKE ORGANIZATION ACCESS
  //
  // PUT
  // /OrgAccessCreation?userid=TARGET_USER&orgid=ORG_ID
  // ============================================================

  Future<void> _removeOrgAccess({
    required _OrgAccessModel access,
  }) async {
    final String userId =
    _userIdController.text.trim();

    final String orgId =
    access.organizationId.trim();

    if (userId.isEmpty) {
      _showMessage(
        'User ID not found.',
        isError: true,
      );
      return;
    }

    if (orgId.isEmpty) {
      _showMessage(
        'Organization ID not found.',
        isError: true,
      );
      return;
    }

    final String orgTitle =
    access.organizationName.isNotEmpty
        ? access.organizationName
        : access.organizationCode.isNotEmpty
        ? access.organizationCode
        : 'Organization $orgId';

    // ==========================================================
    // CONFIRM REMOVE
    // ==========================================================

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text(
            'Remove Organization Access',
          ),
          content: Text(
            'Are you sure you want to remove '
                '"$orgTitle" access from User ID $userId?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child: const Text(
                'Cancel',
              ),
            ),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              icon: const Icon(
                Icons.delete_outline,
              ),
              label: const Text(
                'Remove',
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    if (!mounted) return;

    setState(() {
      _removingOrgId = orgId;
    });

    try {
      final Uri uri = _u(
        _orgAccessPath,
        query: {
          'userid': userId,
          'orgid': orgId,
        },
      );

      debugPrint(
        '===========================================',
      );
      debugPrint(
        'PUT REMOVE ORG ACCESS',
      );
      debugPrint(
        'URL => $uri',
      );
      debugPrint(
        'USER ID => $userId',
      );
      debugPrint(
        'ORG ID => $orgId',
      );
      debugPrint(
        'ORG CODE => ${access.organizationCode}',
      );
      debugPrint(
        'ORG NAME => ${access.organizationName}',
      );
      debugPrint(
        '===========================================',
      );

      final http.Response response =
      await http.put(
        uri,
        headers: const {
          'Accept': 'application/json',
        },
      );

      debugPrint(
        'PUT STATUS CODE => ${response.statusCode}',
      );
      debugPrint(
        'PUT RESPONSE => ${response.body}',
      );

      final Map<String, dynamic> body =
      _decodeResponse(response);

      if (!_isApiSuccess(response, body)) {
        if (!mounted) return;

        _showMessage(
          _getApiMessage(
            body,
            defaultMessage:
            'Failed to remove organization access.',
          ),
          isError: true,
        );

        return;
      }

      if (!mounted) return;

      _showMessage(
        _getApiMessage(
          body,
          defaultMessage:
          'Organization access removed successfully.',
        ),
      );

      // PUT success হলে current list reload.
      await _getUserOrgAccess();
    } catch (e, stackTrace) {
      debugPrint(
        'REMOVE ORG ACCESS ERROR => $e',
      );
      debugPrint(
        'STACK TRACE => $stackTrace',
      );

      if (!mounted) return;

      _showMessage(
        'Failed to remove organization access: $e',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _removingOrgId = null;
        });
      }
    }
  }

  // ============================================================
  // MESSAGE
  // ============================================================

  void _showMessage(
      String message, {
        bool isError = false,
      }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError
              ? Colors.red.shade700
              : Colors.green.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppBar(
        appBartitle: widget.fromName,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          child: Form(
            key: formKey,
            child: Column(
              children: [
                // =============================================
                // USER SEARCH
                // =============================================

                Card(
                  margin: EdgeInsets.zero,
                  elevation: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.business_outlined,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'User Organization Access',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight:
                                  FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _userIdController,
                          keyboardType:
                          TextInputType.number,
                          textInputAction:
                          TextInputAction.search,
                          inputFormatters: [
                            FilteringTextInputFormatter
                                .digitsOnly,
                          ],
                          decoration:
                          const InputDecoration(
                            labelText: 'User ID',
                            hintText: 'Enter User ID',
                            prefixIcon: Icon(
                              Icons.person_outline,
                            ),
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (String value) {
                            // অন্য user ID লিখলে previous list clear।
                            if (_loadedUserId.isNotEmpty &&
                                value.trim() !=
                                    _loadedUserId) {
                              setState(() {
                                _hasSearched = false;
                                _loadedUserId = '';
                                _loadedUserName = '';
                                _orgAccessList = [];
                              });
                            }
                          },
                          onFieldSubmitted: (_) {
                            _getUserOrgAccess();
                          },
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: ElevatedButton.icon(
                            onPressed: _isLoadingAccess
                                ? null
                                : _getUserOrgAccess,
                            icon: _isLoadingAccess
                                ? const SizedBox(
                              width: 18,
                              height: 18,
                              child:
                              CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                                : const Icon(
                              Icons.search,
                              color: Colors.white,
                            ),
                            label: Text(
                              _isLoadingAccess
                                  ? 'Loading...'
                                  : 'Search Organization Access',
                              style: const TextStyle(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // const SizedBox(height: 12),

                // =============================================
                // USER SUMMARY
                // =============================================

                // if (_hasSearched)
                //   Card(
                //     margin: EdgeInsets.zero,
                //     elevation: 1,
                //     child: Padding(
                //       padding: const EdgeInsets.symmetric(
                //         horizontal: 14,
                //         vertical: 11,
                //       ),
                //       child: Row(
                //         children: [
                //           const CircleAvatar(
                //             child: Icon(
                //               Icons.person_outline,
                //             ),
                //           ),
                //           // const SizedBox(width: 10),
                //           // Expanded(
                //           //   child: Column(
                //           //     crossAxisAlignment:
                //           //     CrossAxisAlignment.start,
                //           //     children: [
                //           //       Text(
                //           //         _loadedUserName.isNotEmpty
                //           //             ? _loadedUserName
                //           //             : 'User',
                //           //         maxLines: 1,
                //           //         overflow:
                //           //         TextOverflow.ellipsis,
                //           //         style: const TextStyle(
                //           //           fontSize: 15,
                //           //           fontWeight:
                //           //           FontWeight.w600,
                //           //         ),
                //           //       ),
                //           //       const SizedBox(height: 2),
                //           //       Text(
                //           //         'User ID: ${_loadedUserId.isNotEmpty ? _loadedUserId : _userIdController.text.trim()}',
                //           //         style: TextStyle(
                //           //           fontSize: 13,
                //           //           color:
                //           //           Colors.grey.shade600,
                //           //         ),
                //           //       ),
                //           //     ],
                //           //   ),
                //           // ),
                //           Container(
                //             padding:
                //             const EdgeInsets.symmetric(
                //               horizontal: 10,
                //               vertical: 5,
                //             ),
                //             decoration: BoxDecoration(
                //               color: Theme.of(context)
                //                   .colorScheme
                //                   .primaryContainer,
                //               borderRadius:
                //               BorderRadius.circular(20),
                //             ),
                //             child: Text(
                //               '${_orgAccessList.length} Org',
                //               style: const TextStyle(
                //                 fontWeight: FontWeight.bold,
                //               ),
                //             ),
                //           ),
                //         ],
                //       ),
                //     ),
                //   ),

                // if (_hasSearched)
                //   const SizedBox(height: 12),

                // const SizedBox(height: 14),

                // =============================================
                // HEADER
                // =============================================

                Row(
                  children: [
                    const Icon(
                      Icons.apartment_outlined,
                      size: 21,
                    ),
                    const SizedBox(width: 7),
                    const Expanded(
                      child: Text(
                        'Active Organization Access',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (_hasSearched)
                      IconButton(
                        tooltip: 'Refresh',
                        onPressed: _isLoadingAccess
                            ? null
                            : () {
                          _getUserOrgAccess();
                        },
                        icon: const Icon(
                          Icons.refresh,
                        ),
                      ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .primaryContainer,
                        borderRadius:
                        BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_orgAccessList.length}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // =============================================
                // LIST
                // =============================================

                Expanded(
                  child: _buildOrgAccessList(),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar:
      const UserDetailsWidget(),
    );
  }

  // ============================================================
  // ORGANIZATION ACCESS LIST
  // ============================================================

  Widget _buildOrgAccessList() {
    if (_isLoadingAccess) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    // ==========================================================
    // EMPTY STATE
    // ==========================================================

    if (_orgAccessList.isEmpty) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.business_outlined,
                        size: 52,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        !_hasSearched
                            ? 'Enter a User ID and load organization access'
                            : 'No active organization access found',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    // ==========================================================
    // ACCESS LIST
    // ==========================================================

    return RefreshIndicator(
      onRefresh: _getUserOrgAccess,
      child: ListView.separated(
        physics:
        const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(
          bottom: 12,
        ),
        itemCount: _orgAccessList.length,
        separatorBuilder: (
            context,
            index,
            ) {
          return const SizedBox(height: 7);
        },
        itemBuilder: (
            context,
            index,
            ) {
          final _OrgAccessModel access =
          _orgAccessList[index];

          final bool isRemoving =
              _removingOrgId ==
                  access.organizationId;

          return Card(
            margin: EdgeInsets.zero,
            elevation: 1,
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: CircleAvatar(
                child: Text(
                  access.organizationCode.isNotEmpty
                      ? access.organizationCode[0]
                      .toUpperCase()
                      : 'O',
                ),
              ),
              title: Text(
                access.organizationName.isNotEmpty
                    ? access.organizationName
                    : access.organizationCode.isNotEmpty
                    ? access.organizationCode
                    : 'Organization',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Org ID: ${access.organizationId.isNotEmpty ? access.organizationId : '-'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (access.organizationCode.isNotEmpty)
                      Text(
                        'Code: ${access.organizationCode}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    const SizedBox(height: 5),
                    Wrap(
                      spacing: 5,
                      runSpacing: 4,
                      children: [
                        _buildPermissionChip(
                          label: 'Allocate',
                          value: access.allocate,
                        ),
                        _buildPermissionChip(
                          label: 'Transact',
                          value: access.transact,
                        ),
                        _buildPermissionChip(
                          label: 'Trip',
                          value: access.tripUserFlag,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              trailing: IconButton(
                tooltip: 'Remove Access',
                onPressed: isRemoving
                    ? null
                    : () {
                  _removeOrgAccess(
                    access: access,
                  );
                },
                icon: isRemoving
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child:
                  CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
              ),
              contentPadding:
              const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 6,
              ),
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // PERMISSION CHIP
  // ============================================================

  Widget _buildPermissionChip({
    required String label,
    required String value,
  }) {
    final String normalized =
    value.trim().toUpperCase();

    // API field না দিলে chip unknown দেখাবে।
    final bool hasValue = normalized.isNotEmpty;
    final bool enabled = normalized == 'Y';

    final Color color = !hasValue
        ? Colors.grey
        : enabled
        ? Colors.green
        : Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.25),
        ),
      ),
      child: Text(
        '$label: ${hasValue ? normalized : '-'}',
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

// =================================================================
// ORGANIZATION ACCESS MODEL
// =================================================================

class _OrgAccessModel {
  final String organizationId;
  final String organizationCode;
  final String organizationName;

  final String userId;
  final String userName;
  final String lastName;

  final String allocate;
  final String transact;
  final String tripUserFlag;

  final String createdBy;

  const _OrgAccessModel({
    required this.organizationId,
    required this.organizationCode,
    required this.organizationName,
    required this.userId,
    required this.userName,
    required this.lastName,
    required this.allocate,
    required this.transact,
    required this.tripUserFlag,
    required this.createdBy,
  });

  factory _OrgAccessModel.fromJson(
      Map<String, dynamic> json,
      ) {
    String getValue(
        String lowerCaseKey,
        String upperCaseKey,
        ) {
      final dynamic value =
          json[lowerCaseKey] ??
              json[upperCaseKey];

      if (value == null) {
        return '';
      }

      return value.toString().trim();
    }

    return _OrgAccessModel(
      organizationId: getValue(
        'organization_id',
        'ORGANIZATION_ID',
      ),
      organizationCode: getValue(
        'organization_code',
        'ORGANIZATION_CODE',
      ),
      organizationName: getValue(
        'organization_name',
        'ORGANIZATION_NAME',
      ),
      userId: getValue(
        'user_id',
        'USER_ID',
      ),
      userName: getValue(
        'user_name',
        'USER_NAME',
      ),
      lastName: getValue(
        'last_name',
        'LAST_NAME',
      ),
      allocate: getValue(
        'allocate',
        'ALLOCATE',
      ),
      transact: getValue(
        'transact',
        'TRANSACT',
      ),
      tripUserFlag: getValue(
        'trip_user_flag',
        'TRIP_USER_FLAG',
      ),
      createdBy: getValue(
        'created_by',
        'CREATED_BY',
      ),
    );
  }
}
