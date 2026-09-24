import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/app_data/models/sub_inv_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
// import 'package:pran_rfl_erp/core/config/app_config.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/sys_admin_forms/sys_admin_c_8_screen/bloc/locator_create_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/sys_admin_forms/sys_admin_c_8_screen/bloc/org_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/sys_admin_forms/sys_admin_c_8_screen/bloc/sub_inv_bloc.dart';

import '../../../../config/app_config.dart';

class SysAdminC8Screen extends StatelessWidget {
  const SysAdminC8Screen({
    super.key,
    required this.fromName,
  });

  static const String routeName =
      "SYSTEM-ADMINISTRATOR-C-8-SCREEN";

  static const String routePath =
      "/SYSTEM-ADMINISTRATOR-C-8-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => OrgBloc(getService()),
        ),
        BlocProvider(
          create: (context) => SubInvBloc(getService()),
        ),
        BlocProvider(
          create: (context) => LocatorBloc(getService()),
        ),
        BlocProvider(
          create: (context) =>
              VariableStateHandlerCubit<UserOrg>(),
        ),
        BlocProvider(
          create: (context) =>
              VariableStateHandlerCubit<SubInvData>(),
        ),
        BlocProvider(
          create: (context) =>
          VariableStateHandlerCubit<List<String>>()
            ..update(
              List<String>.filled(4, ""),
            ),
        ),
      ],
      child: SysAdminC8ScreenBody(
        fromName: fromName,
      ),
    );
  }
}

class SysAdminC8ScreenBody extends StatefulWidget {
  const SysAdminC8ScreenBody({
    super.key,
    required this.fromName,
  });

  final String fromName;

  @override
  State<SysAdminC8ScreenBody> createState() =>
      _SysAdminC8ScreenBodyState();
}

class _SysAdminC8ScreenBodyState
    extends State<SysAdminC8ScreenBody> {
  // ============================================================
  // USER
  // ============================================================

  late UserInfoModel loggedUser;

  // ============================================================
  // FORM / CONTROLLERS
  // ============================================================

  final GlobalKey<FormState> formKey =
  GlobalKey<FormState>();

  final TextEditingController _userIdController =
  TextEditingController();

  final TextEditingController _adminUserIdController =
  TextEditingController();

  // ============================================================
  // DYNAMIC BASE URL
  // ============================================================

  late final AppConfig _config;
  late final String _baseUrl;

  static const String _menuPermissionPath =
      '/ords/rpro/sysadmin/menupermission';

  // ============================================================
  // STATE
  // ============================================================

  bool _isLoadingPermissions = false;

  String? _removingMenuId;

  List<_MenuPermissionModel> _permissions = [];

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    loggedUser = context
        .read<LoggedUserInfoCubit>()
        .state
        .userInfoModel!;

    context.read<OrgBloc>().add(OrgGet());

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

    // Logged-in user যিনি permission remove করছেন
    _adminUserIdController.text =
        _getLoggedUserId();
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _userIdController.dispose();
    _adminUserIdController.dispose();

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
    path.startsWith('/')
        ? path
        : '/$path';

    String finalUrl;

    // ----------------------------------------------------------
    // যদি baseUrl already /ords/rpro পর্যন্ত থাকে,
    // তাহলে duplicate /ords/rpro prevent করবে।
    //
    // Example:
    //
    // Base:
    // https://e501.sihirbox.com:8071/ords/rpro
    //
    // Path:
    // /ords/rpro/sysadmin/menupermission
    //
    // Final:
    // https://e501.sihirbox.com:8071/ords/rpro/sysadmin/menupermission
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
      finalUrl =
      '$_baseUrl$normalizedPath';
    }

    Uri uri = Uri.parse(finalUrl);

    if (query != null && query.isNotEmpty) {
      uri = uri.replace(
        queryParameters: query.map(
              (key, value) {
            return MapEntry(
              key,
              value?.toString() ?? '',
            );
          },
        ),
      );
    }

    return uri;
  }

  // ============================================================
  // GET LOGGED USER ID
  // ============================================================

  String _getLoggedUserId() {
    final dynamic user = loggedUser;

    try {
      final dynamic value = user.userId;

      if (value != null &&
          value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    } catch (_) {}

    try {
      final dynamic value = user.user_id;

      if (value != null &&
          value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    } catch (_) {}

    try {
      final dynamic value = user.userid;

      if (value != null &&
          value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    } catch (_) {}

    return '';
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

    final int? apiStatusCode =
    int.tryParse(
      body['status_code']?.toString() ?? '',
    );

    // body-তে status_code না থাকলে
    // HTTP status দিয়েই success ধরা হবে।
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
    return body['message']?.toString() ??
        body['error_message']?.toString() ??
        body['error']?.toString() ??
        defaultMessage;
  }

  // ============================================================
  // GET USER MENU PERMISSIONS
  // ============================================================

  Future<void> _getUserPermissions() async {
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
      _isLoadingPermissions = true;
      _permissions = [];
    });

    try {
      // ========================================================
      // GET API
      // ========================================================

      final Uri uri = _u(
        _menuPermissionPath,
        query: {
          'p_user_id': userId,
        },
      );

      debugPrint(
        '===========================================',
      );
      debugPrint(
        'GET USER MENU PERMISSION',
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
        headers: {
          'Accept': 'application/json',
        },
      );

      debugPrint(
        'GET STATUS CODE => '
            '${response.statusCode}',
      );

      debugPrint(
        'GET RESPONSE => '
            '${response.body}',
      );

      final Map<String, dynamic> body =
      _decodeResponse(response);

      // ========================================================
      // API ERROR
      // ========================================================

      if (!_isApiSuccess(response, body)) {
        if (!mounted) return;

        setState(() {
          _permissions = [];
        });

        _showMessage(
          _getApiMessage(
            body,
            defaultMessage:
            'Failed to load user permissions.',
          ),
          isError: true,
        );

        return;
      }

      // ========================================================
      // PERMISSION ARRAY
      // ========================================================

      final dynamic rawPermissions =
      body['permissions'];

      final List<_MenuPermissionModel>
      loadedPermissions = [];

      if (rawPermissions is List) {
        for (final dynamic item
        in rawPermissions) {
          if (item is! Map) {
            continue;
          }

          final _MenuPermissionModel permission =
          _MenuPermissionModel.fromJson(
            Map<String, dynamic>.from(
              item,
            ),
          );

          // ----------------------------------------------------
          // শুধু Active Permission
          // ----------------------------------------------------

          if (permission.status == null ||
              permission.status == '1') {
            loadedPermissions.add(
              permission,
            );
          }
        }
      }

      // ========================================================
      // SORT:
      // menu_route -> menu_name
      // ========================================================

      loadedPermissions.sort(
            (
            _MenuPermissionModel a,
            _MenuPermissionModel b,
            ) {
          final int routeCompare =
          a.menuRoute
              .toLowerCase()
              .compareTo(
            b.menuRoute.toLowerCase(),
          );

          if (routeCompare != 0) {
            return routeCompare;
          }

          return a.menuName
              .toLowerCase()
              .compareTo(
            b.menuName.toLowerCase(),
          );
        },
      );

      if (!mounted) return;

      setState(() {
        _permissions =
            loadedPermissions;
      });

      debugPrint(
        '===========================================',
      );
      debugPrint(
        'ACTIVE PERMISSIONS => '
            '${_permissions.length}',
      );
      debugPrint(
        '===========================================',
      );

      if (_permissions.isEmpty) {
        _showMessage(
          'No active permission found for User ID: $userId',
        );
      }
    } catch (e, stackTrace) {
      debugPrint(
        'GET PERMISSION ERROR => $e',
      );

      debugPrint(
        'STACK TRACE => $stackTrace',
      );

      if (!mounted) return;

      _showMessage(
        'Failed to load permission: $e',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingPermissions = false;
        });
      }
    }
  }

  // ============================================================
  // PUT - REMOVE PERMISSION
  // ============================================================

  Future<void> _removePermission({
    required _MenuPermissionModel permission,
  }) async {
    final String userId =
    _userIdController.text.trim();

    final String adminUserId =
    _adminUserIdController.text.trim();

    final String menuId =
    permission.menuId.trim();

    if (userId.isEmpty) {
      _showMessage(
        'User ID not found.',
        isError: true,
      );

      return;
    }

    if (menuId.isEmpty) {
      _showMessage(
        'Menu ID not found.',
        isError: true,
      );

      return;
    }

    if (adminUserId.isEmpty) {
      _showMessage(
        'Logged-in Admin User ID not found.',
        isError: true,
      );

      return;
    }

    // ==========================================================
    // CONFIRM REMOVE
    // ==========================================================

    final String menuName =
    permission.menuName.isNotEmpty
        ? permission.menuName
        : 'Selected Menu';

    final bool? confirm =
    await showDialog<bool>(
      context: context,
      builder: (
          BuildContext dialogContext,
          ) {
        return AlertDialog(
          title: const Text(
            'Remove Permission',
          ),
          content: Text(
            'Are you sure you want to remove '
                '"$menuName" permission from '
                'User ID $userId?',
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
      _removingMenuId = menuId;
    });

    try {
      // ========================================================
      // PUT API
      // ========================================================

      final Uri uri = _u(
        _menuPermissionPath,
        query: {
          'p_user_id': userId,
          'p_menu_id': menuId,
          'p_userid': adminUserId,
        },
      );

      debugPrint(
        '===========================================',
      );
      debugPrint(
        'PUT REMOVE MENU PERMISSION',
      );
      debugPrint(
        'URL => $uri',
      );
      debugPrint(
        'USER ID => $userId',
      );
      debugPrint(
        'MENU ID => $menuId',
      );
      debugPrint(
        'MENU NAME => ${permission.menuName}',
      );
      debugPrint(
        'MENU ROUTE => ${permission.menuRoute}',
      );
      debugPrint(
        'ADMIN USER ID => $adminUserId',
      );
      debugPrint(
        '===========================================',
      );

      final http.Response response =
      await http.put(
        uri,
        headers: {
          'Accept': 'application/json',
        },
      );

      debugPrint(
        'PUT STATUS CODE => '
            '${response.statusCode}',
      );

      debugPrint(
        'PUT RESPONSE => '
            '${response.body}',
      );

      final Map<String, dynamic> body =
      _decodeResponse(response);

      // ========================================================
      // REMOVE FAILED
      // ========================================================

      if (!_isApiSuccess(response, body)) {
        if (!mounted) return;

        _showMessage(
          _getApiMessage(
            body,
            defaultMessage:
            'Failed to remove menu permission.',
          ),
          isError: true,
        );

        return;
      }

      if (!mounted) return;

      // ========================================================
      // SUCCESS
      // ========================================================

      _showMessage(
        _getApiMessage(
          body,
          defaultMessage:
          'Menu permission removed successfully.',
        ),
      );

      // ========================================================
      // REFRESH PERMISSION LIST
      // ========================================================

      await _getUserPermissions();
    } catch (e, stackTrace) {
      debugPrint(
        'REMOVE PERMISSION ERROR => $e',
      );

      debugPrint(
        'STACK TRACE => $stackTrace',
      );

      if (!mounted) return;

      _showMessage(
        'Failed to remove permission: $e',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _removingMenuId = null;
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
          content: Text(
            message,
          ),
          backgroundColor:
          isError
              ? Colors.red.shade700
              : Colors.green.shade700,
          behavior:
          SnackBarBehavior.floating,
        ),
      );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        appBartitle: "admn8"+widget.fromName,
      ),
      body: BlocListener<
          LocatorBloc,
          LocatorState>(
        listener: (
            context,
            state,
            ) {},
        child: SafeArea(
          child: Padding(
            padding:
            const EdgeInsets.symmetric(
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
                      padding:
                      const EdgeInsets.all(
                        14,
                      ),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons
                                    .admin_panel_settings_outlined,
                              ),
                              SizedBox(
                                width: 8,
                              ),
                              Expanded(
                                child: Text(
                                  'User Menu Permission',
                                  style:
                                  TextStyle(
                                    fontSize: 17,
                                    fontWeight:
                                    FontWeight
                                        .w600,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                            height: 14,
                          ),

                          TextFormField(
                            controller:
                            _userIdController,
                            keyboardType:
                            TextInputType
                                .number,
                            textInputAction:
                            TextInputAction
                                .search,
                            inputFormatters: [
                              FilteringTextInputFormatter
                                  .digitsOnly,
                            ],
                            decoration:
                            const InputDecoration(
                              labelText:
                              'User ID',
                              hintText:
                              'Enter User ID',
                              prefixIcon:
                              Icon(
                                Icons
                                    .person_outline,
                              ),
                              border:
                              OutlineInputBorder(),
                            ),
                            onFieldSubmitted:
                                (_) {
                              _getUserPermissions();
                            },
                          ),

                          const SizedBox(
                            height: 12,
                          ),

                          SizedBox(
                            width:
                            double.infinity,
                            height: 46,
                            child:
                            ElevatedButton
                                .icon(
                              onPressed:
                              _isLoadingPermissions
                                  ? null
                                  : _getUserPermissions,
                              icon:
                              _isLoadingPermissions
                                  ? const SizedBox(
                                width:
                                18,
                                height:
                                18,
                                child:
                                CircularProgressIndicator(
                                  strokeWidth:
                                  2,
                                ),
                              )
                                  : const Icon(
                                Icons.search,
                                color: Colors.white,
                              ),
                              label: Text(
                                _isLoadingPermissions
                                    ? 'Loading...'
                                    : 'Search Permissions',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 14,
                  ),

                  // =============================================
                  // HEADER
                  // =============================================

                  Row(
                    children: [
                      const Icon(
                        Icons
                            .verified_user_outlined,
                        size: 21,
                      ),

                      const SizedBox(
                        width: 7,
                      ),

                      const Expanded(
                        child: Text(
                          'Active Permissions',
                          maxLines: 1,
                          overflow:
                          TextOverflow
                              .ellipsis,
                          style:
                          TextStyle(
                            fontSize: 16,
                            fontWeight:
                            FontWeight
                                .w600,
                          ),
                        ),
                      ),

                      Container(
                        padding:
                        const EdgeInsets
                            .symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration:
                        BoxDecoration(
                          color: Theme.of(
                            context,
                          )
                              .colorScheme
                              .primaryContainer,
                          borderRadius:
                          BorderRadius
                              .circular(
                            20,
                          ),
                        ),
                        child: Text(
                          '${_permissions.length}',
                          style:
                          const TextStyle(
                            fontWeight:
                            FontWeight
                                .bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  // =============================================
                  // LIST
                  // =============================================

                  Expanded(
                    child:
                    _buildPermissionList(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar:
      const UserDetailsWidget(),
    );
  }

  // ============================================================
  // PERMISSION LIST
  // ============================================================

  Widget _buildPermissionList() {
    if (_isLoadingPermissions) {
      return const Center(
        child:
        CircularProgressIndicator(),
      );
    }

    // ==========================================================
    // EMPTY STATE
    // ==========================================================

    if (_permissions.isEmpty) {
      return Center(
        child: Padding(
          padding:
          const EdgeInsets.all(
            24,
          ),
          child: Column(
            mainAxisSize:
            MainAxisSize.min,
            children: [
              Icon(
                Icons
                    .admin_panel_settings_outlined,
                size: 65,
                color:
                Colors.grey.shade400,
              ),

              const SizedBox(
                height: 12,
              ),

              Text(
                _userIdController.text
                    .trim()
                    .isEmpty
                    ? 'Enter a User ID and load permissions'
                    : 'No active permission found',
                textAlign:
                TextAlign.center,
                style:
                TextStyle(
                  color:
                  Colors.grey.shade700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // ==========================================================
    // PERMISSION LIST
    // ==========================================================

    return RefreshIndicator(
      onRefresh:
      _getUserPermissions,
      child: ListView.separated(
        physics:
        const AlwaysScrollableScrollPhysics(),
        padding:
        const EdgeInsets.only(
          bottom: 12,
        ),
        itemCount:
        _permissions.length,
        separatorBuilder:
            (
            context,
            index,
            ) {
          return const SizedBox(
            height: 7,
          );
        },
        itemBuilder:
            (
            context,
            index,
            ) {
          final _MenuPermissionModel permission =
          _permissions[index];

          final bool isRemoving =
              _removingMenuId ==
                  permission.menuId;

          return Card(
            margin:
            EdgeInsets.zero,
            elevation: 1,
            clipBehavior:
            Clip.antiAlias,
            child: ListTile(
              // ===============================================
              // ONLY MENU NAME
              // ===============================================

              title: Text(
                permission
                    .menuName
                    .isNotEmpty
                    ? permission
                    .menuName
                    : '-',
                maxLines: 2,
                overflow:
                TextOverflow
                    .ellipsis,
                style:
                const TextStyle(
                  fontSize: 15,
                  fontWeight:
                  FontWeight
                      .w600,
                ),
              ),

              // ===============================================
              // ONLY MENU ROUTE
              // ===============================================

              subtitle: Padding(
                padding:
                const EdgeInsets
                    .only(
                  top: 4,
                ),
                child: Text(
                  permission
                      .menuRoute
                      .isNotEmpty
                      ? permission
                      .menuRoute
                      : '-',
                  maxLines: 1,
                  overflow:
                  TextOverflow
                      .ellipsis,
                  style:
                  TextStyle(
                    fontSize: 13,
                    color: Colors
                        .grey
                        .shade600,
                  ),
                ),
              ),

              // ===============================================
              // REMOVE ACTION
              // ===============================================

              trailing: IconButton(
                tooltip:
                'Remove Permission',
                onPressed:
                isRemoving
                    ? null
                    : () {
                  _removePermission(
                    permission:
                    permission,
                  );
                },
                icon:
                isRemoving
                    ? const SizedBox(
                  height:
                  20,
                  width:
                  20,
                  child:
                  CircularProgressIndicator(
                    strokeWidth:
                    2,
                  ),
                )
                    : const Icon(
                  Icons
                      .delete_outline,
                  color:
                  Colors.red,
                ),
              ),

              contentPadding:
              const EdgeInsets
                  .symmetric(
                horizontal: 14,
                vertical: 5,
              ),
            ),
          );
        },
      ),
    );
  }
}

// =================================================================
// MENU PERMISSION MODEL
// =================================================================

class _MenuPermissionModel {
  // Menu ID শুধু PUT/remove API-এর জন্য।
  // UI-তে দেখানো হচ্ছে না।
  final String menuId;

  // UI-তে show হবে
  final String menuName;

  // UI-তে show হবে
  final String menuRoute;

  // Active permission filter-এর জন্য
  final String? status;

  const _MenuPermissionModel({
    required this.menuId,
    required this.menuName,
    required this.menuRoute,
    required this.status,
  });

  factory _MenuPermissionModel.fromJson(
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

      return value
          .toString()
          .trim();
    }

    return _MenuPermissionModel(
      menuId: getValue(
        'menu_id',
        'MENU_ID',
      ),
      menuName: getValue(
        'menu_name',
        'MENU_NAME',
      ),
      menuRoute: getValue(
        'menu_route',
        'MENU_ROUTE',
      ),
      status:
      json['status']?.toString() ??
          json['STATUS']?.toString(),
    );
  }
}