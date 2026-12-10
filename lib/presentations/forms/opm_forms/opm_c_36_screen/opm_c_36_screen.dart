
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_46_screen/opm_c_46_screen.dart';


const Color _primaryColor = Color(0xFF0D5CBD);

// Sorting changes only the ingredient presentation, not the API list.
enum _IngredientSort {
  ascending('Ascending'),
  descending('Descending'),
  shortOnHandFirst('Short On-hand First'),
  shortOnHandLast('Short On-hand Last'),
  AsPerRecipe('As per recipe');

  const _IngredientSort(this.label);
  final String label;
}

class OpmC36Screen extends StatelessWidget {
  const OpmC36Screen({
    super.key,
    required this.fromName,
    this.initialOrganizationId,
    this.initialOrganizationCode,
    this.initialBatchNo,
  });

  static const String routeName = "OPM-C-36-SCREEN";
  static const String routePath = "/OPM-C-36-SCREEN";

  final String fromName;
  final int? initialOrganizationId;
  final String? initialOrganizationCode;
  final String? initialBatchNo;

  @override
  Widget build(BuildContext context) {
    return _OpmC36Body(
      fromName: fromName,
      initialOrganizationId: initialOrganizationId,
      initialOrganizationCode: initialOrganizationCode,
      initialBatchNo: initialBatchNo,
    );
  }
}

class _OpmC36Body extends StatefulWidget {
  const _OpmC36Body({
    required this.fromName,
    this.initialOrganizationId,
    this.initialOrganizationCode,
    this.initialBatchNo,
  });

  final String fromName;
  final int? initialOrganizationId;
  final String? initialOrganizationCode;
  final String? initialBatchNo;

  @override
  State<_OpmC36Body> createState() => _OpmC36BodyState();
}

class _OpmC36BodyState extends State<_OpmC36Body> {
  late final AppConfig _config;
  late final String _baseUrl;

  Uri _u(String path, {Map<String, dynamic>? query}) {
    final safePath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse("$_baseUrl$safePath");

    log('BASE URL: $_baseUrl');
    log('REQUEST URI: $uri');

    if (query == null) {
      return uri;
    }

    return uri.replace(
      queryParameters: query.map(
            (key, value) => MapEntry(key, value.toString()),
      ),
    );
  }

  // ============================================================
  // SEARCH CONTROLLERS
  // ============================================================

  final TextEditingController _organizationController =
  TextEditingController();

  final TextEditingController _batchNoController =
  TextEditingController();

  final TextEditingController _ingredientSearchController =
  TextEditingController();

  final TextEditingController _productSearchController =
  TextEditingController();

  final TextEditingController _byProductSearchController =
  TextEditingController();

  // ============================================================
  // ORGANIZATION + ORGANIZATION-WISE ITEM STATE
  // ============================================================

  List<_OrganizationOption> _organizationList = [];
  _OrganizationOption? _selectedOrganization;
  bool _isLoadingOrganizations = false;
  String? _organizationError;

  List<_OrgItemOption> _organizationItems = [];
  bool _isLoadingItems = false;
  String? _itemError;
  int? _itemsForOrganizationId;

  // Keep the original stock-item source for other item pickers.
  List<_OrgItemOption> _legacyOrganizationItems = [];
  String? _legacyItemError;
  int? _legacyItemsForOrganizationId;

  // ============================================================
  // PENDING BATCH STATE
  // ============================================================

  List<String> _pendingBatchList = [];
  bool _isLoadingPendingBatches = false;
  String? _pendingBatchError;
  int? _batchesForOrganizationId;

  // ============================================================
  // STATE
  // ============================================================

  bool _isLoading = false;
  bool _isSubmitting = false;

  String? _errorMessage;

  Map<String, dynamic>? _batchData;
  // Batch number for the material list successfully loaded on this screen.
  String? _loadedBatchNo;

  List<BatchMaterial> _ingredients = [];
  List<BatchMaterial> _products = [];
  List<BatchMaterial> _byProducts = [];

  // Ingredient page supports both the existing card view and a compact table.
  // View choice stays in this screen's State; data and save actions are shared.
  bool _ingredientTableView = false;
  _IngredientSort _ingredientSort = _IngredientSort.AsPerRecipe;

  // ============================================================
  // PENDING ACTIONS
  // ============================================================

  final List<Map<String, dynamic>> _pendingActions = [];

  final Map<int, PendingIngredient> _pendingAddedIngredients = {};

  // Products added via ADD_PRODUCT are only staged locally until Save.
  final Map<int, PendingProduct> _pendingAddedProducts = {};

  // By Products use their own drafts and line_type=2 server actions.
  final Map<int, PendingProduct> _pendingAddedByProducts = {};

  final Map<int, List<ProductReplacement>> _pendingProductChanges = {};

  // One-time deep-link handoff from OPM-C-51 FPOcreate.
  bool _initialOrganizationSelectionTried = false;
  bool _initialBatchSelectionTried = false;
  String? _initialBatchSelectionWarning;

  String _userName = '';

  bool get _hasBatchData => _batchData != null;

  // Show Release only when the selected batch's material list is visible.
  bool get _canGoToRelease =>
      _hasBatchData &&
          !_isLoading &&
          _errorMessage == null &&
          _loadedBatchNo == _batchNoController.text.trim();

  bool get _hasPendingChanges => _pendingActions.isNotEmpty;

  int get _pendingChangeCount => _pendingActions.length;

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    try {
      _config = getService<AppConfig>();
    } catch (_) {
      _config = AppConfigImplRfl.instance;
    }

    _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');
    log('OPM-C-36 FINAL BASE URL FROM CONFIG: $_baseUrl');

    _userName = _getLoggedUserId();

    log('OPM-C-36 Logged User: $_userName');

    WidgetsBinding.instance.addPostFrameCallback(
          (_) {
        if (mounted) {
          _fetchOrganizationList();
        }
      },
    );
  }

  @override
  void dispose() {
    _organizationController.dispose();
    _batchNoController.dispose();
    _ingredientSearchController.dispose();
    _productSearchController.dispose();
    _byProductSearchController.dispose();

    super.dispose();
  }


  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        resizeToAvoidBottomInset:
        true,

        appBar:
        CommonAppBar(
          appBartitle:
          "opm36${widget.fromName}",
        ),

        body:
        SafeArea(
          child:
          Column(
            children: [
              // ================================================
              // SEARCH
              // ================================================

              _buildSearchSection(),

              if (_isLoading)
                const LinearProgressIndicator(),

              // ================================================
              // TABS
              // ================================================

              if (_hasBatchData)
                _buildTabBar(),

              // ================================================
              // LIST
              // ================================================

              Expanded(
                child:
                _buildBody(),
              ),
            ],
          ),
        ),

        // OPM-C-36 -> OPM-C-46 (Batch Release).
        // Keep OPM-C-36 alive so Back returns with current selections intact.
        floatingActionButton: _canGoToRelease
            ? FloatingActionButton.extended(
          heroTag: 'opm36_batch_release_fab',
          tooltip: 'Go to Release',
          backgroundColor: const Color(0xFF188038),
          foregroundColor: Colors.white,
          onPressed: _isSubmitting
              ? null
              : () {
            Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) => OpmC46Screen(
                  fromName: 'Batch Release',
                  initialBatchNo: _batchNoController.text.trim(),
                ),
              ),
            );
          },
          label: const Text(
            'Go to Release',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        )
            : null,

        // ======================================================
        // SAVE / DISCARD BAR
        // ======================================================

        bottomNavigationBar:
        _hasPendingChanges
            ? _buildSaveBar()
            : null,
      ),
    );
  }
}

// ============================================================================
// Inlined from opm_c_36_core.dart
// ============================================================================
extension _OpmC36CoreExtension on _OpmC36BodyState {
  // ============================================================
  // SAFE BOTTOM SHEET CLOSE
  //
  // IMPORTANT:
  // This prevents:
  //
  // RenderEditable._scheduleShowCaretOnScreen
  // Failed assertion: 'attached': is not true
  // ============================================================

  Future<void> _safeCloseBottomSheet<T>(
      BuildContext sheetContext,
      T result,
      ) async {
    FocusManager.instance.primaryFocus?.unfocus();

    // Let Flutter finish the focus/caret update first.
    await WidgetsBinding.instance.endOfFrame;

    if (!mounted) {
      return;
    }

    if (!sheetContext.mounted) {
      return;
    }

    Navigator.of(sheetContext).pop<T>(
      result,
    );
  }

  // ============================================================
  // SAFE CONTROLLER DISPOSE
  // ============================================================

  void _disposeControllersLater(
      List<TextEditingController> controllers,
      ) {
    WidgetsBinding.instance.addPostFrameCallback(
          (_) {
        Future.delayed(
          const Duration(
            milliseconds: 350,
          ),
              () {
            for (final controller in controllers) {
              try {
                controller.dispose();
              } catch (_) {}
            }
          },
        );
      },
    );
  }

  // ============================================================
  // LOGGED USER ID
  // ============================================================

  String _getLoggedUserId() {
    try {
      final dynamic user = context
          .read<LoggedUserInfoCubit>()
          .state
          .userInfoModel;

      if (user == null) {
        return '';
      }

      // --------------------------------------------------------
      // TRY JSON
      // --------------------------------------------------------

      try {
        final dynamic rawJson = user.toJson();

        if (rawJson is Map) {
          final Map<String, dynamic> json =
          Map<String, dynamic>.from(
            rawJson,
          );

          const possibleKeys = [
            'user_id',
            'USER_ID',
            'userId',
            'userid',
            'USERID',
          ];

          for (final key in possibleKeys) {
            final value = json[key];

            if (value != null &&
                value.toString().trim().isNotEmpty) {
              return value.toString().trim();
            }
          }
        }
      } catch (_) {}

      // --------------------------------------------------------
      // TRY PROPERTY
      // --------------------------------------------------------

      try {
        final dynamic value = user.userId;

        if (value != null &&
            value.toString().trim().isNotEmpty) {
          return value.toString().trim();
        }
      } catch (_) {}

      return '';
    } catch (e) {
      log(
        'Unable to resolve logged user ID',
        error: e,
      );

      return '';
    }
  }

  // ============================================================
  // ORGANIZATION + ITEM HELPERS
  // ============================================================

  String _normalizeKey(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  dynamic _readAnyValue(
      Map<String, dynamic> map,
      List<String> candidates,
      ) {
    final Map<String, dynamic> normalized = {};

    for (final entry in map.entries) {
      normalized[_normalizeKey(entry.key)] = entry.value;
    }

    for (final candidate in candidates) {
      final key = _normalizeKey(candidate);

      if (normalized.containsKey(key)) {
        return normalized[key];
      }
    }

    return null;
  }

  String _readStringValue(
      Map<String, dynamic> map,
      List<String> candidates,
      ) {
    final dynamic value = _readAnyValue(
      map,
      candidates,
    );

    return value?.toString().trim() ?? '';
  }

  // Active_item returns the exact uppercase key UOM.
  // Ignore blank/null aliases rather than stopping at the first match.
  String _readItemUom(Map<String, dynamic> map) {
    String clean(dynamic value) {
      if (value == null || value is! String) return '';
      final text = value.trim();
      return text.isEmpty || text.toLowerCase() == 'null'
          ? ''
          : text.toUpperCase();
    }

    const keys = [
      'UOM',
      'uom',
      'primary_uom_code',
      'primary_uom',
      'primaryUom',
      'unit_of_measure',
      'uom_code',
    ];

    for (final key in keys) {
      final value = clean(map[key]);
      if (value.isNotEmpty) return value;
      final normalized = _normalizeKey(key);
      for (final entry in map.entries) {
        if (_normalizeKey(entry.key) == normalized) {
          final aliasValue = clean(entry.value);
          if (aliasValue.isNotEmpty) return aliasValue;
        }
      }
    }
    return '';
  }

  int? _readIntValue(
      Map<String, dynamic> map,
      List<String> candidates,
      ) {
    return _toInt(
      _readAnyValue(
        map,
        candidates,
      ),
    );
  }

  List<dynamic> _extractListFromResponse(
      dynamic decoded,
      List<String> preferredKeys,
      ) {
    if (decoded is List) {
      return List<dynamic>.from(decoded);
    }

    if (decoded is! Map) {
      return <dynamic>[];
    }

    final Map<String, dynamic> map =
    Map<String, dynamic>.from(decoded);

    for (final key in preferredKeys) {
      final dynamic value = _readAnyValue(
        map,
        <String>[key],
      );

      if (value is List) {
        return List<dynamic>.from(value);
      }
    }

    for (final value in map.values) {
      if (value is List) {
        return List<dynamic>.from(value);
      }
    }

    return <dynamic>[];
  }

  // ============================================================
  // BLUE BUTTON STYLE
  // ============================================================

  ButtonStyle _blueButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor:
      _primaryColor,

      foregroundColor:
      Colors.white,

      disabledBackgroundColor:
      Colors.grey.shade300,

      disabledForegroundColor:
      Colors.grey.shade600,

      elevation:
      2,

      shape:
      RoundedRectangleBorder(
        borderRadius:
        BorderRadius.circular(
          10,
        ),
      ),
    );
  }

  // ============================================================
  // PENDING QTY CHECK
  // ============================================================

  bool _hasPendingQtyChange(
      int materialDetailId,
      ) {
    return _pendingActions.any(
          (action) =>
      action['action'] == 'UPDATE_QTY' &&
          _toInt(
            action[
            'material_detail_id'],
          ) ==
              materialDetailId,
    );
  }


  // ============================================================
  // PENDING PRODUCT UPDATE CHECK
  // ============================================================

  bool _hasPendingProductUpdate(
      int materialDetailId,
      ) {
    return _pendingActions.any(
          (action) =>
      (action['action'] == 'UPDATE_PRODUCT' ||
          action['action'] == 'UPDATE_BYPRODUCT') &&
          _toInt(
            action[
            'material_detail_id'],
          ) ==
              materialDetailId,
    );
  }

  // ============================================================
  // SNACKBAR
  // ============================================================

  void _showMessage(
      String message,
      ) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content:
          Text(
            message,
          ),
        ),
      );
  }

  // ============================================================
  // NUMBER FORMAT
  // ============================================================

  String _formatNumber(
      num? value,
      ) {
    if (value == null) {
      return '0';
    }

    if (value ==
        value.roundToDouble()) {
      return value
          .toInt()
          .toString();
    }

    String result =
    value.toStringAsFixed(
      5,
    );

    result =
        result.replaceFirst(
          RegExp(
            r'0+$',
          ),
          '',
        );

    result =
        result.replaceFirst(
          RegExp(
            r'\.$',
          ),
          '',
        );

    return result;
  }

  // ============================================================
  // INT PARSER
  // ============================================================

  String _formatItemStock(_OrgItemOption? item) {
    final num? stock = item?.onHandStock;
    if (stock == null || !stock.isFinite) return 'Unavailable';
    return '${_formatNumber(stock)} ${item?.uom ?? ''}'.trim();
  }

  int? _toInt(
      dynamic value,
      ) {
    if (value == null) {
      return null;
    }

    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
      value.toString(),
    );
  }
}

// ============================================================================
// Inlined from opm_c_36_data.dart
// ============================================================================
extension _OpmC36DataExtension on _OpmC36BodyState {
  Future<void> _fetchOrganizationList() async {
    if (_isLoadingOrganizations) {
      return;
    }

    if (_userName.trim().isEmpty) {
      setState(() {
        _organizationError = 'Logged User ID not found';
      });

      return;
    }

    setState(() {
      _isLoadingOrganizations = true;
      _organizationError = null;
    });

    try {
      final http.Response response = await http.post(
        _u('/ords/rpro/batch/userorgs'),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'userid': _userName,
        }),
      );

      log('ORGANIZATION STATUS: ${response.statusCode}');
      log('ORGANIZATION RESPONSE: ${response.body}');

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw Exception(
          'Organization API failed. HTTP ${response.statusCode}',
        );
      }

      final dynamic decoded = jsonDecode(response.body);

      final List<dynamic> rawList = _extractListFromResponse(
        decoded,
        const [
          'user_orgs',
          'userOrgs',
          'organizations',
          'items',
          'data',
        ],
      );

      final List<_OrganizationOption> organizations = [];
      final Set<int> seenIds = <int>{};

      for (final dynamic raw in rawList) {
        if (raw is! Map) {
          continue;
        }

        final Map<String, dynamic> map =
        Map<String, dynamic>.from(raw);

        final int? organizationId = _readIntValue(
          map,
          const [
            'organization_id',
            'organizationId',
            'org_id',
            'ORG_ID',
          ],
        );

        if (organizationId == null ||
            seenIds.contains(organizationId)) {
          continue;
        }

        final String organizationCode = _readStringValue(
          map,
          const [
            'organization_code',
            'organizationCode',
            'org_code',
            'ORG_CODE',
            'code',
            'CODE',
          ],
        );

        final String organizationName = _readStringValue(
          map,
          const [
            'organization_name',
            'organizationName',
            'org_name',
            'ORG_NAME',
            'name',
          ],
        );

        seenIds.add(organizationId);

        organizations.add(
          _OrganizationOption(
            organizationId: organizationId,
            organizationCode: organizationCode,
            organizationName: organizationName,
          ),
        );
      }

      organizations.sort(
            (a, b) => a.label
            .toLowerCase()
            .compareTo(b.label.toLowerCase()),
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _organizationList = organizations;
        _isLoadingOrganizations = false;
        _organizationError = organizations.isEmpty
            ? 'No organization found for this user.'
            : null;
      });

      // Auto-select the logged-in user's matching organization only after
      // userorgs API data is loaded (not before the dropdown has items).
      if (!_initialOrganizationSelectionTried) {
        _initialOrganizationSelectionTried = true;
        final int? wantedId = widget.initialOrganizationId;
        final String wantedCode =
        (widget.initialOrganizationCode ?? '').trim().toUpperCase();

        if (wantedId != null || wantedCode.isNotEmpty) {
          _OrganizationOption? matchingOrganization;
          // Match ID first; code is a fallback for backend ID differences.
          for (final org in organizations) {
            if (wantedId != null && org.organizationId == wantedId) {
              matchingOrganization = org;
              break;
            }
          }
          if (matchingOrganization == null && wantedCode.isNotEmpty) {
            for (final org in organizations) {
              if (org.organizationCode.trim().toUpperCase() == wantedCode) {
                matchingOrganization = org;
                break;
              }
            }
          }

          if (matchingOrganization != null && mounted) {
            await _applyOrganizationSelection(matchingOrganization);
          } else if (mounted) {
            _showMessage('Created batch organization is not available '
                'in your organization list. Please select it manually.');
          }
        }
      }
    } catch (e, stackTrace) {
      log(
        'ORGANIZATION LIST ERROR',
        error: e,
        stackTrace: stackTrace,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _organizationList = [];
        _isLoadingOrganizations = false;
        _organizationError = e
            .toString()
            .replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _fetchOrganizationItems({
    bool force = false,
    bool activeOnly = true,
  }) async {
    final _OrganizationOption? organization =
        _selectedOrganization;

    if (organization == null) {
      return;
    }

    if (!force &&
        (activeOnly ? _itemsForOrganizationId : _legacyItemsForOrganizationId) ==
            organization.organizationId &&
        (activeOnly ? _organizationItems : _legacyOrganizationItems).isNotEmpty) {
      return;
    }

    setState(() {
      if (activeOnly) {
        _isLoadingItems = true;
        _itemError = null;
      } else {
        _legacyItemError = null;
      }
    });

    try {
      final Uri uri = _u(
        activeOnly
            ? '/ords/rpro/invtran/orgwise_item'
            : '/ords/rpro/invtran/OrgWiseStock',
        query: {
          if (activeOnly) 'type': 'Active_item',
          'orgId': organization.organizationId,
        },
      );

      log('============================================');
      log(activeOnly ? 'ORGANIZATION-WISE ACTIVE ITEM GET' : 'ORGANIZATION-WISE ITEM DELETE');
      log('URL: $uri');
      log('============================================');

      const headers = {'Accept': 'application/json'};
      final http.Response response = activeOnly
          ? await http.get(uri, headers: headers)
          : await http.delete(uri, headers: headers);

      log('ITEM STATUS: ${response.statusCode}');
      log('ITEM RESPONSE: ${response.body}');

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw Exception(
          'Item API failed. HTTP ${response.statusCode}',
        );
      }

      final dynamic decoded = jsonDecode(response.body);

      final List<dynamic> rawList = _extractListFromResponse(
        decoded,
        const [
          'item_stock',
          'itemStock',
          'item_stock_list',
          'stock_list',
          'ORG_WISE_STOCK',
          'items',
          'item_list',
          'orgwise_item',
          'active_items',
          'data',
          'rows',
          'result',
        ],
      );

      final List<_OrgItemOption> items = [];
      final Set<int> seenIds = <int>{};

      for (final dynamic raw in rawList) {
        if (raw is! Map) {
          continue;
        }

        final Map<String, dynamic> map =
        Map<String, dynamic>.from(raw);

        final int? inventoryItemId = _readIntValue(
          map,
          const [
            'inventoryItemId',
            'INVENTORY_ITEM_ID',
            'inventory_item_id',
            'itemId',
            'ITEM_ID',
          ],
        );

        if (inventoryItemId == null ||
            seenIds.contains(inventoryItemId)) {
          continue;
        }

        final String itemCode = _readStringValue(
          map,
          const [
            'itemCode',
            'ITEM_CODE',
            'item_code',
            'segment1',
            'SEGMENT1',
            'item',
            'ITEM',
            'ITEM_NUMBER',
            'item_number',
          ],
        );

        final String itemName = _readStringValue(
          map,
          const [
            'itemName',
            'ITEM_NAME',
            'item_name',
            'itemDescription',
            'ITEM_DESCRIPTION',
            'description',
            'DESCRIPTION',
          ],
        );

        final String uom = _readItemUom(map);
        final dynamic rawStock = _readAnyValue(
          map,
          const ['ONHAND_STOCK'],
        );
        final num? parsedStock = rawStock is num
            ? rawStock
            : num.tryParse(rawStock?.toString().trim() ?? '');
        final num? onHandStock =
        parsedStock != null && parsedStock.isFinite ? parsedStock : null;

        seenIds.add(inventoryItemId);

        items.add(
          _OrgItemOption(
            inventoryItemId: inventoryItemId,
            itemCode: itemCode,
            itemName: itemName,
            uom: uom,
            onHandStock: onHandStock,
          ),
        );
      }

      items.sort(
            (a, b) => a.label
            .toLowerCase()
            .compareTo(b.label.toLowerCase()),
      );

      if (!mounted) {
        return;
      }

      // Do not put an old organization response into a newly selected org.
      if (_selectedOrganization?.organizationId !=
          organization.organizationId) {
        return;
      }

      setState(() {
        final String? error = items.isEmpty
            ? 'No item found for ${organization.label}.'
            : null;
        if (activeOnly) {
          _organizationItems = items;
          _itemsForOrganizationId = organization.organizationId;
          _isLoadingItems = false;
          _itemError = error;
        } else {
          _legacyOrganizationItems = items;
          _legacyItemsForOrganizationId = organization.organizationId;
          _legacyItemError = error;
        }
      });
    } catch (e, stackTrace) {
      log(
        'ORGANIZATION ITEM ERROR',
        error: e,
        stackTrace: stackTrace,
      );

      if (!mounted) {
        return;
      }

      if (_selectedOrganization?.organizationId !=
          organization.organizationId) {
        return;
      }

      setState(() {
        final String error = e.toString().replaceFirst('Exception: ', '');
        if (activeOnly) {
          _organizationItems = [];
          _itemsForOrganizationId = organization.organizationId;
          _isLoadingItems = false;
          _itemError = error;
        } else {
          _legacyOrganizationItems = [];
          _legacyItemsForOrganizationId = organization.organizationId;
          _legacyItemError = error;
        }
      });
    }
  }

  // ============================================================
  // PENDING BATCH LIST
  // ptype=PENDING_BATCH is always constant for this request.
  // ============================================================

  Future<void> _fetchPendingBatchList({
    bool force = false,
  }) async {
    final _OrganizationOption? organization =
        _selectedOrganization;

    if (organization == null) {
      return;
    }

    if (!force &&
        _batchesForOrganizationId == organization.organizationId &&
        _pendingBatchList.isNotEmpty) {
      return;
    }

    setState(() {
      _isLoadingPendingBatches = true;
      _pendingBatchError = null;
    });

    try {
      final Uri uri = _u(
        '/ords/rpro/batch/batch_update',
        query: {
          'p_organization_id':
          organization.organizationId,

          // For PENDING_BATCH the backend uses ptype to select
          // the batch-list branch. Keep p_batch_no in the request
          // contract; before a selection it is sent as blank.
          'p_batch_no':
          _batchNoController.text.trim(),

          'ptype':
          'PENDING_BATCH',
        },
      );

      log('============================================');
      log('OPM-C-36 PENDING BATCH GET');
      log('URL: $uri');
      log('============================================');

      final http.Response response =
      await http.get(
        uri,
        headers: const {
          'Accept': 'application/json',
        },
      );

      log(
        'PENDING BATCH STATUS: ${response.statusCode}',
      );

      log(
        'PENDING BATCH RESPONSE: ${response.body}',
      );

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw Exception(
          'Pending Batch API failed. HTTP ${response.statusCode}',
        );
      }

      final dynamic decoded =
      jsonDecode(response.body);

      if (decoded is! Map) {
        throw Exception(
          'Invalid Pending Batch response',
        );
      }

      final Map<String, dynamic> data =
      Map<String, dynamic>.from(
        decoded,
      );

      final int statusCode =
          _toInt(
            data['status_code'],
          ) ??
              response.statusCode;

      final String returnStatus =
          data['return_status']
              ?.toString()
              .trim() ??
              '';

      final String message =
          data['message']
              ?.toString()
              .trim() ??
              'Unable to load pending batch list';

      if (statusCode != 200 ||
          returnStatus.toUpperCase() != 'S') {
        throw Exception(
          message,
        );
      }

      final List<dynamic> rawBatches =
      data['batches'] is List
          ? List<dynamic>.from(
        data['batches'],
      )
          : <dynamic>[];

      final List<String> batches = [];
      final Set<String> seen = <String>{};

      for (final dynamic raw in rawBatches) {
        if (raw is! Map) {
          continue;
        }

        final Map<String, dynamic> map =
        Map<String, dynamic>.from(raw);

        final String batchNo =
        _readStringValue(
          map,
          const [
            'batch_no',
            'batchNo',
            'BATCH_NO',
          ],
        );

        if (batchNo.isEmpty ||
            seen.contains(batchNo)) {
          continue;
        }

        seen.add(batchNo);
        batches.add(batchNo);
      }

      if (!mounted) {
        return;
      }

      // Ignore an old response if organization changed meanwhile.
      if (_selectedOrganization?.organizationId !=
          organization.organizationId) {
        return;
      }

      setState(() {
        _pendingBatchList = batches;
        _batchesForOrganizationId =
            organization.organizationId;
        _isLoadingPendingBatches = false;
        _pendingBatchError = batches.isEmpty
            ? 'No pending batch found for ${organization.label}.'
            : null;

        // Apply the batch number received from FPOcreate *after* the
        // PENDING_BATCH list arrives. Dropdown requires a real list value.
        final bool isInitialOrg =
            (widget.initialOrganizationId != null &&
                organization.organizationId == widget.initialOrganizationId) ||
                ((widget.initialOrganizationCode ?? '').trim().isNotEmpty &&
                    organization.organizationCode.trim().toUpperCase() ==
                        widget.initialOrganizationCode!.trim().toUpperCase());

        if (!_initialBatchSelectionTried && isInitialOrg) {
          final wanted = (widget.initialBatchNo ?? '').trim();
          String matched = '';
          if (wanted.isNotEmpty) {
            for (final batch in batches) {
              if (batch.toUpperCase() == wanted.toUpperCase()) {
                matched = batch;
                break;
              }
            }
          }
          if (matched.isNotEmpty) {
            _batchNoController.text = matched;
            _initialBatchSelectionTried = true;
            _initialBatchSelectionWarning = null;
          } else if (wanted.isNotEmpty) {
            _batchNoController.clear();
            // Keep retrying this handoff only when the user explicitly
            // refreshes the list. Do not claim it is a selectable batch.
            _initialBatchSelectionWarning =
            'Created batch $wanted is not in the Pending Batch list yet.';
          } else {
            _initialBatchSelectionTried = true;
          }
        }
        // Preserve manually entered batch numbers even if the list omits them.
      });
    } catch (e, stackTrace) {
      log(
        'PENDING BATCH LIST ERROR',
        error: e,
        stackTrace: stackTrace,
      );

      if (!mounted) {
        return;
      }

      if (_selectedOrganization?.organizationId !=
          organization.organizationId) {
        return;
      }

      setState(() {
        _pendingBatchList = [];
        _batchesForOrganizationId =
            organization.organizationId;
        _isLoadingPendingBatches = false;
        _pendingBatchError = e
            .toString()
            .replaceFirst(
          'Exception: ',
          '',
        );
        if (!_initialBatchSelectionTried &&
            (widget.initialBatchNo ?? '').trim().isNotEmpty) {
          _initialBatchSelectionWarning =
          'Pending Batch list could not load. Tap Reload to retry.';
        }
      });
    }
  }

  Future<bool> _ensureOrganizationItemsLoaded({
    bool activeOnly = true,
    bool refresh = false,
  }) async {
    final organization = _selectedOrganization;
    if (organization == null) {
      _showMessage('Please select Organization first');
      return false;
    }

    if (refresh ||
        (activeOnly ? _itemsForOrganizationId : _legacyItemsForOrganizationId) !=
            organization.organizationId ||
        (activeOnly ? _organizationItems : _legacyOrganizationItems).isEmpty) {
      await _fetchOrganizationItems(
        force: true,
        activeOnly: activeOnly,
      );
    }

    if (!mounted ||
        _selectedOrganization?.organizationId != organization.organizationId) {
      return false;
    }

    if ((activeOnly ? _organizationItems : _legacyOrganizationItems).isEmpty) {
      _showMessage(
        (activeOnly ? _itemError : _legacyItemError) ??
            'No item found for selected Organization',
      );
      return false;
    }

    return true;
  }

  // Preserve legacy item selection, but use the active item's UOM
  // when the same inventory item is present in the current organization.
  _OrgItemOption _withActiveItemUom(_OrgItemOption item) {
    if (_itemsForOrganizationId != _selectedOrganization?.organizationId) {
      return item;
    }
    for (final active in _organizationItems) {
      if (active.inventoryItemId == item.inventoryItemId &&
          active.uom.isNotEmpty) {
        return _OrgItemOption(
          inventoryItemId: item.inventoryItemId,
          itemCode: item.itemCode,
          itemName: item.itemName,
          uom: active.uom,
          onHandStock: item.onHandStock,
        );
      }
    }
    return item;
  }

  _OrgItemOption? _findOrganizationItemById(
      int? inventoryItemId, {
        bool activeOnly = true,
      }) {
    if (inventoryItemId == null) {
      return null;
    }

    final items = activeOnly ? _organizationItems : _legacyOrganizationItems;
    for (final item in items) {
      if (item.inventoryItemId == inventoryItemId) {
        return activeOnly ? item : _withActiveItemUom(item);
      }
    }

    return null;
  }

  Future<void> _applyOrganizationSelection(
      _OrganizationOption organization,
      ) async {
    if (_selectedOrganization?.organizationId ==
        organization.organizationId) {
      return;
    }

    if (_hasPendingChanges) {
      final bool discard =
      await _showDiscardConfirmation();

      if (!discard) {
        return;
      }

      _clearPendingChanges();
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _selectedOrganization = organization;
      _organizationController.text =
          organization.organizationId.toString();

      _batchData = null;
      _loadedBatchNo = null;
      _ingredients = [];
      _products = [];
      _byProducts = [];
      _errorMessage = null;

      _organizationItems = [];
      _itemsForOrganizationId = null;
      _itemError = null;
      _legacyOrganizationItems = [];
      _legacyItemsForOrganizationId = null;
      _legacyItemError = null;

      _batchNoController.clear();
      _initialBatchSelectionWarning = null;
      _pendingBatchList = [];
      _batchesForOrganizationId = null;
      _pendingBatchError = null;
    });

    await Future.wait([
      _fetchOrganizationItems(
        force: true,
      ),
      _fetchPendingBatchList(
        force: true,
      ),
    ]);
  }

}

// ============================================================================
// Inlined from opm_c_36_pickers.dart
// ============================================================================
extension _OpmC36PickerExtension on _OpmC36BodyState {
  Widget _buildSelectionField({
    required String labelText,
    required String hintText,
    IconData? icon,
    required VoidCallback? onTap,
    String? valueText,
    String? helperText,
    String? errorText,
    bool enabled = true,
  }) {
    final bool hasValue =
        valueText != null && valueText.trim().isNotEmpty;

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(10),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: labelText,
          hintText: hintText,
          prefixIcon: icon == null ? null : Icon(icon),
          suffixIcon: Icon(
            Icons.arrow_drop_down,
            color: enabled ? null : Colors.grey,
          ),
          helperText: helperText,
          errorText: errorText,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          isDense: true,
          enabled: enabled,
        ),
        isEmpty: !hasValue,
        child: Text(
          hasValue ? valueText! : hintText,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: hasValue
                ? Theme.of(context).textTheme.bodyMedium?.color
                : Colors.grey.shade600,
          ),
        ),
      ),
    );
  }

  Future<void> _showOrganizationPicker() async {
    if (_isLoadingOrganizations || _isSubmitting) {
      return;
    }

    if (_organizationList.isEmpty) {
      await _fetchOrganizationList();

      if (_organizationList.isEmpty) {
        _showMessage(
          _organizationError ?? 'No organization found',
        );
        return;
      }
    }

    String query = '';

    final _OrganizationOption? selected =
    await showModalBottomSheet<_OrganizationOption>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (
              BuildContext context,
              StateSetter setModalState,
              ) {
            final String q = query.trim().toLowerCase();

            final List<_OrganizationOption> filtered =
            _organizationList.where((org) {
              if (q.isEmpty) {
                return true;
              }

              return org.organizationId
                  .toString()
                  .toLowerCase()
                  .contains(q) ||
                  org.organizationCode
                      .toLowerCase()
                      .contains(q) ||
                  org.organizationName
                      .toLowerCase()
                      .contains(q) ||
                  org.label.toLowerCase().contains(q);
            }).toList();

            return SafeArea(
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.72,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        4,
                        16,
                        12,
                      ),
                      child: TextField(
                        autofocus: false,
                        onChanged: (value) {
                          setModalState(() {
                            query = value;
                          });
                        },
                        decoration: InputDecoration(
                          labelText: 'Search Organization',
                          hintText: 'Code / Name / Organization ID',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          isDense: true,
                        ),
                      ),
                    ),
                    Expanded(
                      child: filtered.isEmpty
                          ? const Center(
                        child: Text('No organization found'),
                      )
                          : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) =>
                        const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final org = filtered[index];

                          return ListTile(
                            leading: const Icon(
                              Icons.business_outlined,
                            ),
                            title: Text(
                              org.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            // subtitle: Text(
                            //   'Organization ID: ${org.organizationId}',
                            // ),
                            trailing: _selectedOrganization
                                ?.organizationId ==
                                org.organizationId
                                ? const Icon(
                              Icons.check_circle,
                              color: _primaryColor,
                            )
                                : null,
                            onTap: () async {
                              await _safeCloseBottomSheet<
                                  _OrganizationOption>(
                                sheetContext,
                                org,
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (selected != null) {
      await _applyOrganizationSelection(selected);
    }
  }

  // ============================================================
  // PENDING BATCH PICKER
  // ============================================================

  Future<void> _showPendingBatchPicker() async {
    if (_isSubmitting || _isLoading ||
        _isLoadingPendingBatches) {
      return;
    }

    if (_selectedOrganization == null) {
      _showMessage(
        'Please select Organization first',
      );
      return;
    }

    if (_batchesForOrganizationId !=
        _selectedOrganization!.organizationId ||
        _pendingBatchList.isEmpty) {
      await _fetchPendingBatchList(
        force: true,
      );
    }

    if (!mounted) {
      return;
    }

    // The existing list endpoint may not include WIP / Complete batches.
    // Allow an exact batch number; MATERIAL GET still verifies it on Search.
    String query = '';
    final TextEditingController batchSearchController = TextEditingController();

    final String? selected;
    try {
      selected = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (BuildContext sheetContext) {
          return StatefulBuilder(
            builder: (
                BuildContext context,
                StateSetter setModalState,
                ) {
              final String q =
              query.trim().toLowerCase();

              final List<String> filtered =
              _pendingBatchList.where((batchNo) {
                if (q.isEmpty) {
                  return true;
                }

                return batchNo
                    .toLowerCase()
                    .contains(q);
              }).toList();

              return SafeArea(
                child: SizedBox(
                  height:
                  MediaQuery.of(context)
                      .size
                      .height *
                      0.62,
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding:
                        EdgeInsets.fromLTRB(
                          16,
                          2,
                          16,
                          8,
                        ),
                        child: Text(
                          'Select Batch No',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight:
                            FontWeight.w700,
                          ),
                        ),
                      ),

                      Padding(
                        padding:
                        const EdgeInsets.fromLTRB(
                          16,
                          4,
                          16,
                          12,
                        ),
                        child: SizedBox(
                          height: 48,
                          child: TextField(
                            controller: batchSearchController,
                            autofocus: true,
                            textAlignVertical:
                            TextAlignVertical.center,
                            onChanged: (value) {
                              setModalState(() {
                                query = value;
                              });
                            },
                            decoration:
                            InputDecoration(
                              hintText:
                              'Search Batch',
                              prefixIcon:
                              const Icon(
                                Icons.search,
                                size: 20,
                              ),
                              suffixIcon: query.isEmpty
                                  ? null
                                  : IconButton(
                                tooltip: 'Clear search',
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () {
                                  batchSearchController.clear();
                                  setModalState(() => query = '');
                                },
                              ),
                              border:
                              OutlineInputBorder(
                                borderRadius:
                                BorderRadius
                                    .circular(
                                  10,
                                ),
                              ),
                              isDense: true,
                              contentPadding:
                              EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        child: Text(
                          '${filtered.length} of ${_pendingBatchList.length} batches',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      if (query.trim().isNotEmpty &&
                          !_pendingBatchList.contains(query.trim()))
                        ListTile(
                          leading: const Icon(Icons.search, color: _primaryColor),
                          title: Text('Use batch no: ${query.trim()}'),
                          subtitle: const Text('Search exact batch number (including WIP / Complete)'),
                          onTap: () async {
                            await _safeCloseBottomSheet<String>(sheetContext, query.trim());
                          },
                        ),
                      Expanded(
                        child: filtered.isEmpty
                            ? Center(
                          child: Text(_pendingBatchError ?? 'No matching batch found. Enter exact batch no.'),
                        )
                            : ListView.separated(
                          itemCount:
                          filtered.length,
                          separatorBuilder:
                              (_, __) =>
                          const Divider(
                            height: 1,
                          ),
                          itemBuilder:
                              (
                              context,
                              index,
                              ) {
                            final String batchNo =
                            filtered[index];

                            final bool isSelected =
                                _batchNoController
                                    .text
                                    .trim() ==
                                    batchNo;

                            return ListTile(
                              leading:
                              const Icon(
                                Icons
                                    .inventory_2_outlined,
                              ),
                              title: Text(
                                batchNo,
                                style:
                                const TextStyle(
                                  fontWeight:
                                  FontWeight.w600,
                                ),
                              ),
                              trailing:
                              isSelected
                                  ? const Icon(
                                Icons
                                    .check_circle,
                                color:
                                _primaryColor,
                              )
                                  : null,
                              onTap: () async {
                                await _safeCloseBottomSheet<
                                    String>(
                                  sheetContext,
                                  batchNo,
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );

    } finally {
      // Avoid disposing while Flutter is still closing the searchable sheet.
      _disposeControllersLater([batchSearchController]);
    }

    // showModalBottomSheet<String> returns String? because the user may
    // dismiss the sheet without choosing a batch. Store a non-null value
    // before using it inside setState (which takes a callback).
    final String selectedBatchNo = selected?.trim() ?? '';
    if (!mounted || selectedBatchNo.isEmpty) {
      return;
    }

    if (selectedBatchNo == _batchNoController.text.trim()) return;
    if (_hasPendingChanges) {
      final discard = await _showDiscardConfirmation();
      if (!discard || !mounted) return;
      _clearPendingChanges();
    }
    setState(() {
      _batchNoController.text = selectedBatchNo;
      // Prevent old batch materials/actions from being used for a new batch.
      _batchData = null;
      _loadedBatchNo = null;
      _ingredients = [];
      _products = [];
      _byProducts = [];
      _errorMessage = null;
      // A manual selection cancels the one-time deep-link preselection.
      _initialBatchSelectionTried = true;
      _initialBatchSelectionWarning = null;
    });
  }

  Future<_OrgItemOption?> _showItemPicker({
    String title = 'Select Item',
    bool activeOnly = true,
    bool showOnHandStock = false,
  }) async {
    final bool ready =
    await _ensureOrganizationItemsLoaded(activeOnly: activeOnly);

    if (!ready || !mounted) {
      return null;
    }

    String query = '';

    return showModalBottomSheet<_OrgItemOption>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (
              BuildContext context,
              StateSetter setModalState,
              ) {
            final String q = query.trim().toLowerCase();

            final List<_OrgItemOption> filtered =
            (activeOnly ? _organizationItems : _legacyOrganizationItems).where((item) {
              if (q.isEmpty) {
                return true;
              }

              return item.inventoryItemId
                  .toString()
                  .toLowerCase()
                  .contains(q) ||
                  item.itemCode.toLowerCase().contains(q) ||
                  item.itemName.toLowerCase().contains(q) ||
                  item.label.toLowerCase().contains(q);
            }).toList();

            return SafeArea(
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.75,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        2,
                        16,
                        8,
                      ),
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        4,
                        16,
                        12,
                      ),
                      child: TextField(
                        autofocus: false,
                        onChanged: (value) {
                          setModalState(() {
                            query = value;
                          });
                        },
                        decoration: InputDecoration(
                          labelText: 'Search Item',
                          hintText: 'Item code / name / inventory item ID',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          isDense: true,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      child: Text(
                        '${filtered.length} item(s) • ${_selectedOrganization?.label ?? ''}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: filtered.isEmpty
                          ? const Center(
                        child: Text('No matching item found'),
                      )
                          : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) =>
                        const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final item = activeOnly
                              ? filtered[index]
                              : _withActiveItemUom(filtered[index]);

                          return ListTile(
                            leading: const Icon(
                              Icons.inventory_2_outlined,
                            ),
                            title: Text(
                              item.label,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              'Inventory Item ID: ${item.inventoryItemId}'
                                  '${item.uom.isNotEmpty ? ' • UOM: ${item.uom}' : ''}'
                                  '${showOnHandStock ? '\nOn-hand Stock: ${_formatItemStock(item)}' : ''}',
                            ),
                            isThreeLine: showOnHandStock,
                            onTap: () async {
                              await _safeCloseBottomSheet<
                                  _OrgItemOption>(
                                sheetContext,
                                item,
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

}

// ============================================================================
// Inlined from opm_c_36_batch_actions.dart
// ============================================================================
extension _OpmC36BatchActionExtension on _OpmC36BodyState {
  // ============================================================
  // VALIDATE SEARCH
  // ============================================================

  bool _validateSearchFields() {
    final String organizationText =
    _organizationController.text.trim();

    final String batchNo =
    _batchNoController.text.trim();

    if (_selectedOrganization == null ||
        organizationText.isEmpty) {
      _showMessage(
        'Please select Organization',
      );

      return false;
    }

    if (batchNo.isEmpty) {
      _showMessage(
        'Please enter Batch No',
      );

      return false;
    }

    return true;
  }

  // ============================================================
  // SEARCH BATCH
  // ============================================================

  Future<void> _searchBatch() async {
    FocusManager.instance.primaryFocus?.unfocus();

    if (!_validateSearchFields()) {
      return;
    }

    if (_isLoading || _isSubmitting) {
      return;
    }

    if (_hasPendingChanges) {
      final bool discard =
      await _showDiscardConfirmation();

      if (!discard) {
        return;
      }

      _clearPendingChanges();
    }

    await _loadBatchData();
  }

  // ============================================================
  // GET API
  // ============================================================

  Future<void> _loadBatchData() async {
    final int? organizationId = int.tryParse(
      _organizationController.text.trim(),
    );

    final String batchNo =
    _batchNoController.text.trim();

    if (organizationId == null ||
        batchNo.isEmpty) {
      return;
    }

    if (_isLoading) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final Uri uri = _u(
        '/ords/rpro/batch/batch_update',
        query: {
          'p_organization_id':
          organizationId,
          'p_batch_no':
          batchNo,
          'ptype':
          'MATERIAL',
        },
      );

      log('============================================');
      log('OPM-C-36 GET');
      log('URL: $uri');
      log('============================================');

      final http.Response response =
      await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
        },
      );

      log(
        'GET STATUS: ${response.statusCode}',
      );

      log(
        'GET RESPONSE: ${response.body}',
      );

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw Exception(
          'Server error. HTTP ${response.statusCode}',
        );
      }

      final dynamic decoded =
      jsonDecode(response.body);

      if (decoded is! Map) {
        throw Exception(
          'Invalid API response',
        );
      }

      final Map<String, dynamic> data =
      Map<String, dynamic>.from(
        decoded,
      );

      final int statusCode =
          _toInt(
            data['status_code'],
          ) ??
              response.statusCode;

      final String returnStatus =
          data['return_status']
              ?.toString()
              .trim() ??
              '';

      final String message =
          data['message']
              ?.toString()
              .trim() ??
              'Unable to load batch';

      if (statusCode != 200 ||
          returnStatus.toUpperCase() != 'S') {
        throw Exception(
          message,
        );
      }

      final List<dynamic> rawMaterials =
      data['materials'] is List
          ? List<dynamic>.from(
        data['materials'],
      )
          : <dynamic>[];

      final List<BatchMaterial>
      allMaterials = [];

      for (final dynamic item
      in rawMaterials) {
        if (item is Map) {
          allMaterials.add(
            BatchMaterial.fromJson(
              Map<String, dynamic>.from(
                item,
              ),
            ),
          );
        }
      }

      final List<BatchMaterial> ingredients =
      allMaterials
          .where(
            (item) =>
        item.lineType == -1,
      )
          .toList();

      final List<BatchMaterial> products =
      allMaterials
          .where(
            (item) =>
        item.lineType == 1,
      )
          .toList();

      // By Products are returned by the same MATERIAL GET response.
      final List<BatchMaterial> byProducts =
      allMaterials
          .where((item) => item.lineType == 2)
          .toList();

      if (!mounted) {
        return;
      }

      setState(() {
        _batchData = data;
        _loadedBatchNo = batchNo;

        _ingredients = ingredients;
        _products = products;
        _byProducts = byProducts;

        _isLoading = false;
        _errorMessage = null;
      });

      log(
        'Ingredients: ${ingredients.length}',
      );

      log(
        'Products: ${products.length}',
      );
      log(
        'By Products: ${byProducts.length}',
      );
    } catch (e, stackTrace) {
      log(
        'GET BATCH ERROR',
        error: e,
        stackTrace: stackTrace,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _isLoading = false;

        _batchData = null;
        _loadedBatchNo = null;

        _ingredients = [];
        _products = [];
        _byProducts = [];

        _errorMessage = e
            .toString()
            .replaceFirst(
          'Exception: ',
          '',
        );
      });
    }
  }

  // ============================================================
  // REFRESH
  // ============================================================

  Future<void> _refreshBatchData() async {
    if (_hasPendingChanges) {
      _showMessage(
        'Please Save or Discard changes before refreshing.',
      );

      return;
    }

    await _loadBatchData();
  }

}

// ============================================================================
// Inlined from opm_c_36_ingredient_actions.dart
// ============================================================================
extension _OpmC36IngredientActionExtension on _OpmC36BodyState {
  // ============================================================
  // WIP / COMPLETE INGREDIENT ON-HAND VALIDATION
  // ============================================================

  int? _ingredientBatchStatus(Map<String, dynamic>? data) {
    if (data == null) return null;
    final raw = _readAnyValue(data, const ['batch_status', 'batchStatus']);
    final text = raw?.toString().trim().toUpperCase() ?? '';
    switch (text) {
      case 'PENDING': return 1;
      case 'WIP':
      case 'WORK IN PROCESS':
      case 'WORK IN PROGRESS': return 2;
      case 'COMPLETE':
      case 'COMPLETED': return 3;
      case 'CLOSED': return 4;
      case 'CANCELLED':
      case 'CANCELED': return -1;
      default: return int.tryParse(text);
    }
  }

  bool _requiresIngredientOnHandLimit(int? status) =>
      status == 2 || status == 3;

  // Completed ingredient edits are staged separately from Plan Qty.
  // Keep the API-loaded actualQty unchanged until the server saves/reloads.
  num? _pendingActualQty(BatchMaterial item) {
    if (item.materialDetailId == null ||
        _ingredientBatchStatus(_batchData) != 3) return null;
    for (final action in _pendingActions) {
      if (action['action'] == 'UPDATE_QTY' &&
          _toInt(action['material_detail_id']) == item.materialDetailId) {
        return num.tryParse(action['plan_qty']?.toString() ?? '');
      }
    }
    return null;
  }

  bool _ingredientStockWarning(BatchMaterial item) {
    if (item.lineType == -1 && _ingredientBatchStatus(_batchData) == 3) {
      final target = _pendingActualQty(item);
      if (target == null) return false;
      return _ingredientQuantityError(item: item, qty: target, status: 3) != null;
    }
    return item.planQty > item.currentStock;
  }

  String? _ingredientQuantityError({
    required BatchMaterial item,
    required num qty,
    required int? status,
  }) {
    if (!qty.isFinite) return 'Enter valid quantity.';
    if (item.lineType != -1) return null;
    const knownStatuses = <int>{-1, 1, 2, 3, 4};
    if (status == null || !knownStatuses.contains(status)) {
      return 'Batch status unavailable. Reload the batch and try again.';
    }
    // All other known statuses keep their existing quantity rules.
    if (!_requiresIngredientOnHandLimit(status)) return null;
    if (qty < 0) return 'Ingredient quantity cannot be negative.';
    if (!item.hasValidCurrentStock || !item.currentStock.isFinite) {
      return 'On-hand stock unavailable. Reload the batch and try again.';
    }
    final uom = item.uom.trim().toUpperCase();
    final primary = item.primaryUom.trim().toUpperCase();
    if (uom.isEmpty || primary.isEmpty || uom != primary) {
      return 'Cannot validate on-hand: quantity and stock UOM must match.';
    }
    // qty is a new total actual quantity for a Completed batch.
    // For WIP, retain the existing Plan Qty validation.
    if (status == 3) {
      if (!item.hasValidActualQty || !item.actualQty.isFinite || item.actualQty < 0) {
        return 'Actual quantity unavailable. Reload the batch and try again.';
      }
      final additionalQty = qty - item.actualQty;
      if (additionalQty < 0) {
        return 'Completed batch: only additional quantity is allowed.';
      }
      if (additionalQty > 0 && additionalQty > item.currentStock) {
        return 'Additional quantity cannot exceed On-hand Stock: '
            '${_formatNumber(item.currentStock)} ${item.primaryUom}';
      }
      return null;
    }
    if (qty > item.currentStock) {
      return 'Quantity cannot exceed On-hand Stock: '
          '${_formatNumber(item.currentStock)} ${item.primaryUom}';
    }
    return null;
  }

  // ============================================================
  // EDIT INGREDIENT QTY
  // ============================================================

  Future<void> _editQuantity(
      BatchMaterial item,
      ) async {
    // Products edit Plan Qty and Cost Allocation; By Products edit Plan Qty only.
    if (item.lineType == 1 || item.lineType == 2) {
      await _editProduct(item);
      return;
    }

    if (_isLoading || _isSubmitting ||
        _loadedBatchNo != _batchNoController.text.trim()) return;

    final int? materialDetailId = item.materialDetailId;
    if (materialDetailId == null) {
      _showMessage('Material Detail ID not found');
      return;
    }
    final int? batchStatus = _ingredientBatchStatus(_batchData);
    final bool limitOnHand = _requiresIngredientOnHandLimit(batchStatus);
    final bool isCompleted = batchStatus == 3;
    if (isCompleted && (!item.hasValidActualQty || !item.actualQty.isFinite || item.actualQty < 0)) {
      _showMessage('Actual quantity unavailable. Reload the batch and try again.');
      return;
    }
    final pendingActual = _pendingActualQty(item);
    final TextEditingController qtyController = TextEditingController(
      text: isCompleted
          ? (pendingActual == null ? '' : (pendingActual - item.actualQty).toString())
          : _formatNumber(item.planQty),
    );

    String? error;

    final num? newQty =
    await showModalBottomSheet<num>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (
              BuildContext context,
              StateSetter setModalState,
              ) {
            final enteredQty = num.tryParse(qtyController.text.trim());
            final previewActual = item.actualQty + (enteredQty ?? 0);
            final previewValid = (enteredQty == null && qtyController.text.trim().isEmpty) ||
                (enteredQty != null && enteredQty.isFinite && enteredQty >= 0 && previewActual.isFinite);
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                10,
                20,
                MediaQuery.of(context)
                    .viewInsets
                    .bottom +
                    20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.itemDescription,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight:
                        FontWeight.w700,
                      ),
                    ),

                    const SizedBox(
                      height: 5,
                    ),

                    Text(
                      item.itemCode,
                      style: TextStyle(
                        color:
                        Colors.grey.shade600,
                      ),
                    ),

                    const SizedBox(
                      height: 20,
                    ),

                    if (isCompleted) ...[
                      Text('Planned Qty: ${_formatNumber(item.planQty)} ${item.uom}'),
                      const SizedBox(height: 4),
                      Text('Current Actual Qty: ${_formatNumber(item.actualQty)} ${item.uom}'),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                      controller: qtyController,
                      onChanged: (_) {
                        if (error != null || isCompleted) {
                          setModalState(() => error = null);
                        }
                      },
                      keyboardType:
                      const TextInputType.numberWithOptions(decimal: true, signed: true),
                      decoration:
                      InputDecoration(
                        labelText: isCompleted ? 'Additional Quantity' : 'Quantity',
                        suffixText:
                        item.uom,
                        errorText: error,
                        errorMaxLines: 3,
                        helperText: limitOnHand
                            ? (item.hasValidCurrentStock
                            ? 'On-hand: ${_formatNumber(item.currentStock)} ${item.primaryUom}'
                            : 'On-hand stock unavailable')
                            : null,
                        border:
                        const OutlineInputBorder(),
                      ),
                    ),

                    if (isCompleted) ...[
                      const SizedBox(height: 8),
                      Text(
                        previewValid
                            ? 'New Actual Qty: ${_formatNumber(previewActual)} ${item.uom}'
                            : 'New Actual Qty: -',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                    const SizedBox(
                      height: 16,
                    ),

                    SizedBox(
                      width:
                      double.infinity,
                      height: 48,
                      child:
                      ElevatedButton.icon(
                        style:
                        _blueButtonStyle(),
                        onPressed: () async {
                          final num? qty =
                          num.tryParse(
                            qtyController.text
                                .trim(),
                          );

                          if (qty == null || !qty.isFinite) {
                            setModalState(
                                  () {
                                error =
                                'Enter valid quantity';
                              },
                            );
                            return;
                          }

                          if (isCompleted && qty < 0) {
                            setModalState(() => error = 'Additional quantity cannot be negative.');
                            return;
                          }
                          final targetQty = isCompleted ? item.actualQty + qty : qty;
                          final validationError = _ingredientQuantityError(
                            item: item,
                            qty: targetQty,
                            status: batchStatus,
                          );
                          if (validationError != null) {
                            setModalState(() => error = validationError);
                            return;
                          }

                          await _safeCloseBottomSheet<num>(
                            sheetContext,
                            targetQty,
                          );
                        },
                        icon:
                        const Icon(
                          Icons.check,
                          color:
                          Colors.white,
                        ),
                        label:
                        const Text(
                          'Apply Change',
                          style:
                          TextStyle(
                            color:
                            Colors.white,
                            fontWeight:
                            FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    _disposeControllersLater(
      [
        qtyController,
      ],
    );

    if (newQty == null || !mounted) {
      return;
    }

    _setUpdateQtyAction(
      item: item,
      newQty: newQty,
    );
  }

  // ============================================================
  // EDIT PRODUCT: PLAN QTY + COST ALLOCATION
  // ============================================================

  Future<void> _editProduct(
      BatchMaterial item,
      ) async {
    final bool byProduct = item.lineType == 2;
    final int? materialDetailId =
        item.materialDetailId;

    if (materialDetailId == null) {
      _showMessage(
        'Material Detail ID not found',
      );
      return;
    }

    final TextEditingController qtyController =
    TextEditingController(
      text: _formatNumber(
        item.planQty,
      ),
    );

    final TextEditingController costAllocController =
    TextEditingController(
      text: _formatNumber(
        byProduct ? 0 : item.costAlloc,
      ),
    );

    String? error;

    final Map<String, num>? result =
    await showModalBottomSheet<Map<String, num>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (
              BuildContext context,
              StateSetter setModalState,
              ) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                10,
                20,
                MediaQuery.of(context)
                    .viewInsets
                    .bottom +
                    20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.lineType == 2 ? 'Edit By Product' : 'Edit Product',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight:
                        FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      item.itemDescription.isEmpty
                          ? '-'
                          : item.itemDescription,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight:
                        FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      'Item Code: ${item.itemCode.isEmpty ? '-' : item.itemCode}',
                      style: TextStyle(
                        color:
                        Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 20),

                    TextField(
                      controller: qtyController,
                      // Product Plan Qty is not restricted by Current Stock.
                      onChanged: (_) {
                        if (error != null) {
                          setModalState(() => error = null);
                        }
                      },
                      keyboardType:
                      const TextInputType.numberWithOptions(decimal: true, signed: true),
                      textInputAction:
                      byProduct ? TextInputAction.done : TextInputAction.next,
                      decoration: InputDecoration(
                        labelText:
                        'Quantity',
                        suffixText:
                        item.uom,
                        border:
                        const OutlineInputBorder(),
                      ),
                    ),

                    if (!byProduct) ...[
                      const SizedBox(height: 12),

                      TextField(
                        controller:
                        costAllocController,
                        keyboardType:
                        const TextInputType.numberWithOptions(decimal: true, signed: true),
                        textInputAction:
                        TextInputAction.done,
                        decoration:
                        const InputDecoration(
                          labelText:
                          'Cost Allocation',
                          hintText:
                          'Example: 0.9256',
                          border:
                          OutlineInputBorder(),
                        ),
                      ),
                    ],

                    if (error != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        error!,
                        style:
                        const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                        ),
                      ),
                    ],

                    const SizedBox(height: 18),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        style:
                        _blueButtonStyle(),
                        onPressed: () async {
                          final num? qty =
                          num.tryParse(
                            qtyController.text
                                .trim(),
                          );

                          final double? costAlloc =
                          byProduct ? 0.0 : double.tryParse(
                            costAllocController.text
                                .trim(),
                          );

                          if (qty == null || !qty.isFinite) {
                            setModalState(
                                  () {
                                error =
                                'Enter valid Plan Quantity.';
                              },
                            );
                            return;
                          }

                          if (!byProduct && (costAlloc == null || !costAlloc.isFinite)) {
                            setModalState(
                                  () {
                                error =
                                'Enter a valid numeric Cost Allocation.';
                              },
                            );
                            return;
                          }

                          await _safeCloseBottomSheet<Map<String, num>>(
                            sheetContext,
                            <String, num>{
                              'plan_qty': qty,
                              'cost_alloc': byProduct ? 0.0 : costAlloc!,
                            },
                          );
                        },
                        icon:
                        const Icon(
                          Icons.check,
                          color:
                          Colors.white,
                        ),
                        label:
                        Text(
                          item.lineType == 2
                              ? 'Apply By Product Change'
                              : 'Apply Product Change',
                          style: TextStyle(
                            color:
                            Colors.white,
                            fontWeight:
                            FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    _disposeControllersLater(
      [
        qtyController,
        costAllocController,
      ],
    );

    if (result == null) {
      return;
    }

    _setUpdateProductAction(
      item: item,
      newQty: result['plan_qty']!,
      newCostAlloc:
      result['cost_alloc']!,
    );
  }

  // ============================================================
  // UPDATE_QTY ACTION - INGREDIENT ONLY
  // ============================================================

  void _setUpdateQtyAction({
    required BatchMaterial item,
    required num newQty,
  }) {

    final int? materialDetailId =
        item.materialDetailId;

    if (materialDetailId == null) {
      return;
    }

    // Only existing ingredient lines use UPDATE_QTY.
    if (item.lineType != -1 || _isSubmitting || _isLoading ||
        _loadedBatchNo != _batchNoController.text.trim()) return;

    final status = _ingredientBatchStatus(_batchData);
    final validationError = _ingredientQuantityError(
      item: item,
      qty: newQty,
      status: status,
    );
    if (validationError != null) {
      _showMessage(validationError);
      return;
    }

    _pendingActions.removeWhere(
          (action) =>
      action['action'] == 'UPDATE_QTY' &&
          _toInt(action['material_detail_id']) == materialDetailId,
    );

    if (status == 3) {
      // Preserve the existing API contract: the completed-batch handler
      // is expected to interpret plan_qty as the requested total actual qty.
      if (newQty != item.actualQty) {
        _pendingActions.add({
          'action': 'UPDATE_QTY',
          'material_detail_id': materialDetailId,
          'plan_qty': newQty,
        });
      }
      setState(() {});
      return;
    }

    _pendingActions.add({
      'action': 'UPDATE_QTY',
      'material_detail_id':
      materialDetailId,
      'plan_qty': newQty,
    });

    final int ingredientIndex =
    _ingredients.indexWhere(
          (element) =>
      element.materialDetailId ==
          materialDetailId,
    );

    setState(() {
      if (ingredientIndex >= 0) {
        _ingredients[ingredientIndex] =
            _ingredients[
            ingredientIndex]
                .copyWith(
              planQty: newQty,
            );
      }
    });
  }

  // ============================================================
  // UPDATE_PRODUCT ACTION - NEW API CONTRACT
  // ============================================================

  void _setUpdateProductAction({
    required BatchMaterial item,
    required num newQty,
    required num newCostAlloc,
  }) {
    // Product and By Product: no Current Stock restriction.
    final bool byProduct = item.lineType == 2;

    final int? materialDetailId =
        item.materialDetailId;

    if (materialDetailId == null) {
      return;
    }

    // Remove any old action for this product so only the latest values go
    // to the API. Also removes legacy PRODUCT_CHANGE if it somehow exists.
    _pendingActions.removeWhere(
          (action) {
        final String actionType =
            action['action']
                ?.toString() ??
                '';

        if ((actionType == 'UPDATE_PRODUCT' ||
            actionType == 'UPDATE_BYPRODUCT' ||
            actionType == 'UPDATE_QTY') &&
            _toInt(
              action['material_detail_id'],
            ) ==
                materialDetailId) {
          return true;
        }

        if (actionType == 'PRODUCT_CHANGE' &&
            _toInt(
              action['old_material_detail_id'],
            ) ==
                materialDetailId) {
          return true;
        }

        return false;
      },
    );

    _pendingActions.add({
      'action': 'UPDATE_PRODUCT',
      if (byProduct) 'line_type': 2,
      'material_detail_id':
      materialDetailId,
      'plan_qty': newQty,
      // Preserve the shared API contract; By Products have zero allocation.
      'cost_alloc': byProduct ? 0.0 : newCostAlloc,
    });

    final List<BatchMaterial> targetItems =
    byProduct ? _byProducts : _products;
    final int productIndex =
    targetItems.indexWhere(
          (element) =>
      element.materialDetailId ==
          materialDetailId,
    );

    setState(() {
      if (productIndex >= 0) {
        targetItems[productIndex] =
            targetItems[productIndex]
                .copyWith(
              planQty: newQty,
              costAlloc:
              byProduct ? 0.0 : newCostAlloc,
            );
      }
    });
  }

  // ============================================================
  // ADD INGREDIENT
  // ============================================================

  Future<void> _showAddIngredientSheet({
    PendingIngredient? editing,
  }) async {
    if (_selectedOrganization == null) {
      _showMessage('Please select Organization first');
      return;
    }

    // Refresh the organization-wide stock snapshot when opening this form.
    final bool itemsReady =
    await _ensureOrganizationItemsLoaded(refresh: true);

    if (!itemsReady || !mounted) {
      return;
    }

    _OrgItemOption? selectedItem = editing == null
        ? null
        : (_findOrganizationItemById(editing.inventoryItemId) ??
        _OrgItemOption(
          inventoryItemId: editing.inventoryItemId,
          itemCode: editing.itemCode,
          itemName: '',
          uom: editing.uom,
        ));

    final TextEditingController qtyController = TextEditingController(
      text: editing == null ? '' : _formatNumber(editing.planQty),
    );

    String? error;

    final PendingIngredient? result =
    await showModalBottomSheet<PendingIngredient>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (
              BuildContext context,
              StateSetter setModalState,
              ) {
            final String selectedUom =
                selectedItem?.uom.trim().toUpperCase() ?? '';

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                5,
                20,
                MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      editing == null ? 'Add Ingredient' : 'Edit Pending Ingredient',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      _selectedOrganization!.label,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 18),

                    _buildSelectionField(
                      labelText: 'Ingredient Item',
                      hintText: '',
                      icon: Icons.inventory_2_outlined,
                      valueText: selectedItem?.label,
                      helperText: selectedItem == null
                          ? null
                          : 'Inventory Item ID: ${selectedItem!.inventoryItemId}',
                      onTap: editing != null ? null : () async {
                        final _OrgItemOption? item =
                        await _showItemPicker(
                          title: 'Select Ingredient',
                          showOnHandStock: true,
                        );

                        if (item == null ||
                            !sheetContext.mounted) {
                          return;
                        }

                        setModalState(() {
                          selectedItem = item;
                          error = null;
                        });
                      },
                    ),

                    if (selectedItem != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'On-hand Stock: ${_formatItemStock(selectedItem)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: qtyController,
                            keyboardType:
                            const TextInputType.numberWithOptions(decimal: true, signed: true),
                            textInputAction: TextInputAction.done,
                            decoration: const InputDecoration(
                              labelText: 'Plan Qty',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'UOM',
                              border: OutlineInputBorder(),
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 16,
                              ),
                            ),
                            child: Text(
                              selectedUom.isEmpty
                                  ? '-'
                                  : selectedUom,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: selectedUom.isEmpty
                                    ? Colors.grey.shade600
                                    : Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.color,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (error != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        error!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                        ),
                      ),
                    ],

                    const SizedBox(height: 18),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        style: _blueButtonStyle(),
                        onPressed: () async {
                          final int? inventoryId =
                              selectedItem?.inventoryItemId;

                          final num? qty = num.tryParse(
                            qtyController.text.trim(),
                          );

                          final String uom =
                              selectedItem?.uom
                                  .trim()
                                  .toUpperCase() ??
                                  '';

                          if (inventoryId == null) {
                            setModalState(() {
                              error = 'Please select an Ingredient Item.';
                            });
                            return;
                          }

                          if (qty == null || !qty.isFinite) {
                            setModalState(() {
                              error = 'Enter valid Plan Qty.';
                            });
                            return;
                          }

                          if (uom.isEmpty) {
                            setModalState(() {
                              error =
                              'UOM not found for the selected item.';
                            });
                            return;
                          }

                          await _safeCloseBottomSheet<
                              PendingIngredient>(
                            sheetContext,
                            PendingIngredient(
                              inventoryItemId: inventoryId,
                              planQty: qty,
                              uom: uom,
                              itemCode:
                              selectedItem?.itemCode ?? '',
                            ),
                          );
                        },
                        icon: Icon(
                          editing == null ? Icons.add : Icons.check,
                          color: Colors.white,
                        ),
                        label: Text(
                          editing == null ? 'Add Ingredient' : 'Apply Change',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    // Only Qty controller needs disposal now.
    _disposeControllersLater(
      [
        qtyController,
      ],
    );

    if (result == null) {
      return;
    }

    _setAddIngredientAction(
      result,
    );
  }

  // ============================================================
  // ADD INGREDIENT ACTION
  // ============================================================

  void _setAddIngredientAction(
      PendingIngredient ingredient,
      ) {
    _pendingActions.removeWhere(
          (action) =>
      action['action'] ==
          'ADD_INGREDIENT' &&
          _toInt(
            action[
            'inventory_item_id'],
          ) ==
              ingredient.inventoryItemId,
    );

    _pendingActions.add({
      'action':
      'ADD_INGREDIENT',
      'inventory_item_id':
      ingredient.inventoryItemId,
      'plan_qty':
      ingredient.planQty,
      'uom':
      ingredient.uom,
    });

    setState(() {
      _pendingAddedIngredients[
      ingredient.inventoryItemId] =
          ingredient;
    });
  }

  // ============================================================
  // REMOVE PENDING INGREDIENT
  // ============================================================

  void _removePendingIngredient(
      int inventoryItemId,
      ) {
    _pendingActions.removeWhere(
          (action) =>
      action['action'] ==
          'ADD_INGREDIENT' &&
          _toInt(
            action[
            'inventory_item_id'],
          ) ==
              inventoryItemId,
    );

    setState(() {
      _pendingAddedIngredients.remove(
        inventoryItemId,
      );
    });
  }

// ============================================================
// PRODUCT CHANGE SHEET
// ============================================================

}

// ============================================================================
// Inlined from opm_c_36_product_actions.dart
// ============================================================================
extension _OpmC36ProductActionExtension on _OpmC36BodyState {
  // ============================================================
  // ADD / EDIT PENDING PRODUCT
  // The existing organization's item picker and batch_update POST are reused.
  // ============================================================
  Future<void> _showAddProductSheet({
    PendingProduct? editing,
    bool byProduct = false,
  }) async {
    if (_isSubmitting || !_hasBatchData) return;

    if (_selectedOrganization == null) {
      _showMessage('Please select Organization first');
      return;
    }

    // Existing ADD_PRODUCT flow permits new lines only for Pending batches.
    // By Product uses its own server action, which must be supported by ORDS.
    final int? batchStatus = _toInt(_batchData?['batch_status']);
    if (batchStatus != null && batchStatus != 1) {
      _showMessage('${byProduct ? 'By Product' : 'Product'} can only be added to a Pending Batch.');
      return;
    }

    // Product and By Product share the same active organization item list.
    final bool itemsReady = await _ensureOrganizationItemsLoaded(
      activeOnly: true,
    );
    if (!itemsReady || !mounted) return;

    _OrgItemOption? selectedItem =
    _findOrganizationItemById(editing?.inventoryItemId, activeOnly: true);
    final qtyController = TextEditingController(
      text: editing == null ? '' : _formatNumber(editing.planQty),
    );
    final costController = TextEditingController(
      text: byProduct ? '' : (editing == null ? '' : _formatNumber(editing.costAlloc)),
    );
    String? error;

    final PendingProduct? result =
    await showModalBottomSheet<PendingProduct>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext sheetBuildContext, StateSetter setModalState) {
            final String uom = selectedItem?.uom.trim().toUpperCase() ?? '';
            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  4,
                  20,
                  MediaQuery.of(sheetBuildContext).viewInsets.bottom + 20,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        editing == null
                            ? (byProduct ? 'Add By Product' : 'Add Product')
                            : (byProduct ? 'Edit Pending By Product' : 'Edit Pending Product'),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _selectedOrganization!.label,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 18),
                      _buildSelectionField(
                        labelText: byProduct ? 'Select By Product' : 'Select Product',
                        hintText: '',
                        icon: Icons.inventory_2_outlined,
                        valueText: selectedItem?.label,
                        helperText: selectedItem == null
                            ? null
                            : 'Inventory Item ID: ${selectedItem!.inventoryItemId}',
                        onTap: () async {
                          final item = await _showItemPicker(
                            title: byProduct ? 'Select By Product' : 'Select Product',
                            activeOnly: true,
                          );
                          if (item == null || !sheetContext.mounted) return;
                          setModalState(() {
                            selectedItem = item;
                            error = null;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: qtyController,
                              keyboardType:
                              const TextInputType.numberWithOptions(decimal: true, signed: true),
                              textInputAction: byProduct ? TextInputAction.done : TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Quantity',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'UOM',
                                border: OutlineInputBorder(),
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 16,
                                ),
                              ),
                              child: Text(
                                uom.isEmpty ? '-' : uom,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (!byProduct) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: costController,
                          keyboardType:
                          const TextInputType.numberWithOptions(decimal: true, signed: true),
                          textInputAction: TextInputAction.done,
                          decoration: InputDecoration(
                            labelText: 'Cost Allocation',
                            hintText: 'Example: 0.3000',
                            helperText: 'All existing and new products must total 1.0000.',
                            helperMaxLines: 2,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ],
                      if (error != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          error!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 48,
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: _blueButtonStyle(),
                          onPressed: () async {
                            final int? itemId = selectedItem?.inventoryItemId;
                            final num? qty =
                            num.tryParse(qtyController.text.trim());
                            final double? allocation =
                            byProduct ? 0.0 : double.tryParse(costController.text.trim());

                            String? validationError;
                            if (itemId == null) {
                              validationError = byProduct
                                  ? 'Please select a By Product Item.'
                                  : 'Please select a Product Item.';
                            } else if ((byProduct ? _byProducts : _products)
                                .any((product) => product.inventoryItemId == itemId)) {
                              validationError = byProduct
                                  ? 'This By Product already exists in the batch. Edit it instead.'
                                  : 'This product already exists in the batch. Edit it instead.';
                            } else if ((byProduct
                                ? _pendingAddedByProducts
                                : _pendingAddedProducts).containsKey(itemId) &&
                                itemId != editing?.inventoryItemId) {
                              validationError = byProduct
                                  ? 'This By Product is already pending.'
                                  : 'This product is already in Pending Products.';
                            } else if (qty == null || !qty.isFinite) {
                              validationError = 'Enter a valid numeric Plan Qty.';
                            } else if (uom.isEmpty) {
                              validationError = 'UOM not found for the selected product.';
                            } else if (!byProduct && (allocation == null || !allocation.isFinite)) {
                              validationError = 'Enter a valid numeric Cost Allocation.';
                            }

                            if (validationError != null) {
                              setModalState(() => error = validationError);
                              return;
                            }

                            await _safeCloseBottomSheet<PendingProduct>(
                              sheetContext,
                              PendingProduct(
                                inventoryItemId: itemId!,
                                planQty: qty!,
                                uom: uom,
                                costAlloc: byProduct ? 0.0 : allocation!,
                                itemCode: selectedItem!.itemCode,
                                itemName: selectedItem!.itemName,
                              ),
                            );
                          },
                          icon: const Icon(Icons.add, color: Colors.white),
                          label: Text(
                            editing == null
                                ? (byProduct ? 'Add By Product' : 'Add Product')
                                : (byProduct ? 'Update By Product' : 'Update Product'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    // Do not dispose while Flutter is tearing down TextFields in the sheet.
    _disposeControllersLater([qtyController, costController]);
    if (result == null || !mounted) return;

    _setAddProductAction(
      result,
      previousItemId: editing?.inventoryItemId,
      byProduct: byProduct,
    );
  }

  void _setAddProductAction(
      PendingProduct product, {
        int? previousItemId,
        bool byProduct = false,
      }) {
    // The backend handles By Products through ADD_PRODUCT with line_type = 2.
    // Standard products keep ADD_PRODUCT without a line_type override.
    const String actionType = 'ADD_PRODUCT';
    final Map<int, PendingProduct> pending =
    byProduct ? _pendingAddedByProducts : _pendingAddedProducts;

    setState(() {
      _pendingActions.removeWhere((action) {
        if (action['action'] != actionType) return false;
        // Distinguish products from By Products when the same action is used.
        final bool actionIsByProduct = _toInt(action['line_type']) == 2;
        if (actionIsByProduct != byProduct) return false;
        final int? id = _toInt(action['inventory_item_id']);
        return id == product.inventoryItemId || id == previousItemId;
      });
      if (previousItemId != null &&
          previousItemId != product.inventoryItemId) {
        pending.remove(previousItemId);
      }
      pending[product.inventoryItemId] = product;
      _pendingActions.add({
        'action': actionType,
        if (byProduct) 'line_type': 2,
        'inventory_item_id': product.inventoryItemId,
        'plan_qty': product.planQty,
        'uom': product.uom,
        'cost_alloc': byProduct ? 0.0 : product.costAlloc,
      });
    });
  }

  void _removePendingProduct(int inventoryItemId, {bool byProduct = false}) {
    const String actionType = 'ADD_PRODUCT';
    setState(() {
      _pendingActions.removeWhere(
            (action) => action['action'] == actionType &&
            (_toInt(action['line_type']) == 2) == byProduct &&
            _toInt(action['inventory_item_id']) == inventoryItemId,
      );
      if (byProduct) {
        _pendingAddedByProducts.remove(inventoryItemId);
      } else {
        _pendingAddedProducts.remove(inventoryItemId);
      }
    });
  }

  Future<void>
  _showProductChangeSheet(
      BatchMaterial oldProduct,
      ) async {
    final int? oldMaterialDetailId =
        oldProduct.materialDetailId;

    if (oldMaterialDetailId == null) {
      _showMessage(
        'Material Detail ID not found',
      );

      return;
    }

    if (_selectedOrganization == null) {
      _showMessage('Please select Organization first');
      return;
    }

    final bool itemsReady =
    await _ensureOrganizationItemsLoaded(activeOnly: false);

    if (!itemsReady || !mounted) {
      return;
    }

    final List<_ProductDraftControllers>
    rows = [];

    final List<_ProductDraftControllers>
    allCreatedRows = [];

    final List<ProductReplacement>?
    existing =
    _pendingProductChanges[
    oldMaterialDetailId];

    // ----------------------------------------------------------
    // Existing pending product change
    // ----------------------------------------------------------

    if (existing != null &&
        existing.isNotEmpty) {
      for (final product in existing) {
        final row =
        _ProductDraftControllers(
          inventoryItemId:
          product.inventoryItemId
              .toString(),
          planQty:
          _formatNumber(
            product.planQty,
          ),
          costAlloc:
          product.costAlloc.toString(),
        );

        rows.add(row);
        allCreatedRows.add(row);
      }
    } else {
      final row =
      _ProductDraftControllers();

      rows.add(row);
      allCreatedRows.add(row);
    }

    String? error;

    final List<ProductReplacement>?
    result =
    await showModalBottomSheet<
        List<ProductReplacement>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (
              BuildContext context,
              StateSetter setModalState,
              ) {
            double currentTotalAllocation =
            0;

            for (final row in rows) {
              currentTotalAllocation +=
                  double.tryParse(
                    row.costAlloc.text
                        .trim(),
                  ) ??
                      0;
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom:
                MediaQuery.of(context)
                    .viewInsets
                    .bottom,
              ),
              child:
              SingleChildScrollView(
                padding:
                const EdgeInsets.fromLTRB(
                  18,
                  0,
                  18,
                  20,
                ),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Change Product',
                      style:
                      TextStyle(
                        fontSize: 20,
                        fontWeight:
                        FontWeight.w700,
                      ),
                    ),

                    const SizedBox(
                      height: 5,
                    ),

                    Text(
                      oldProduct
                          .itemDescription,
                      style:
                      const TextStyle(
                        fontSize: 14,
                        fontWeight:
                        FontWeight.w600,
                      ),
                    ),

                    const SizedBox(
                      height: 3,
                    ),

                    Text(
                      'Item Code: ${oldProduct.itemCode}',
                      style:
                      TextStyle(
                        fontSize: 12,
                        color: Colors
                            .grey.shade600,
                      ),
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    // ============================================
                    // PRODUCT ROWS
                    // ============================================

                    for (int index = 0;
                    index <
                        rows.length;
                    index++) ...[
                      Container(
                        width:
                        double.infinity,
                        padding:
                        const EdgeInsets.all(
                          12,
                        ),
                        decoration:
                        BoxDecoration(
                          color: Colors
                              .grey.shade50,
                          borderRadius:
                          BorderRadius
                              .circular(
                            10,
                          ),
                          border:
                          Border.all(
                            color: Colors
                                .grey
                                .shade300,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child:
                                  Text(
                                    'Product ${index + 1}',
                                    style:
                                    const TextStyle(
                                      fontWeight:
                                      FontWeight
                                          .w700,
                                    ),
                                  ),
                                ),

                                if (rows.length >
                                    1)
                                  IconButton(
                                    tooltip:
                                    'Remove Product',
                                    onPressed:
                                        () async {
                                      // IMPORTANT:
                                      // Remove focus before removing
                                      // a TextField from widget tree.
                                      FocusManager
                                          .instance
                                          .primaryFocus
                                          ?.unfocus();

                                      await WidgetsBinding
                                          .instance
                                          .endOfFrame;

                                      if (!mounted ||
                                          !sheetContext
                                              .mounted) {
                                        return;
                                      }

                                      setModalState(
                                            () {
                                          rows.removeAt(
                                            index,
                                          );
                                        },
                                      );
                                    },
                                    icon:
                                    const Icon(
                                      Icons
                                          .delete_outline,
                                      color:
                                      Colors.red,
                                    ),
                                  ),
                              ],
                            ),

                            const SizedBox(
                              height: 8,
                            ),

                            _buildSelectionField(
                              labelText:
                              'Replacement Item',
                              hintText:
                              '',
                              icon:
                              Icons.inventory_2_outlined,
                              valueText:
                              _findOrganizationItemById(
                                int.tryParse(
                                  rows[index]
                                      .inventoryItemId
                                      .text
                                      .trim(),
                                ),
                                activeOnly: false,
                              )?.label ??
                                  (rows[index]
                                      .inventoryItemId
                                      .text
                                      .trim()
                                      .isNotEmpty
                                      ? 'Inventory Item ID: ${rows[index].inventoryItemId.text.trim()}'
                                      : null),
                              helperText:
                              rows[index]
                                  .inventoryItemId
                                  .text
                                  .trim()
                                  .isEmpty
                                  ? null
                                  : 'Inventory Item ID: ${rows[index].inventoryItemId.text.trim()}',
                              onTap: () async {
                                final _OrgItemOption? item =
                                await _showItemPicker(
                                  title:
                                  'Select Replacement Product',
                                  activeOnly: false,
                                );

                                if (item == null ||
                                    !sheetContext.mounted) {
                                  return;
                                }

                                setModalState(() {
                                  rows[index]
                                      .inventoryItemId
                                      .text =
                                      item.inventoryItemId
                                          .toString();

                                  error = null;
                                });
                              },
                            ),

                            const SizedBox(
                              height: 10,
                            ),

                            Row(
                              children: [
                                Expanded(
                                  child:
                                  TextField(
                                    controller:
                                    rows[index]
                                        .planQty,
                                    keyboardType:
                                    const TextInputType
                                        .numberWithOptions(
                                      decimal:
                                      true,
                                    ),
                                    textInputAction:
                                    TextInputAction
                                        .next,
                                    decoration:
                                    const InputDecoration(
                                      labelText:
                                      'Plan Qty',
                                      border:
                                      OutlineInputBorder(),
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                  width: 10,
                                ),

                                Expanded(
                                  child:
                                  TextField(
                                    controller:
                                    rows[index]
                                        .costAlloc,
                                    keyboardType:
                                    const TextInputType
                                        .numberWithOptions(
                                      decimal:
                                      true,
                                    ),
                                    onChanged:
                                        (_) {
                                      setModalState(
                                            () {},
                                      );
                                    },
                                    decoration:
                                    const InputDecoration(
                                      labelText:
                                      'Cost Alloc',
                                      hintText:
                                      '0.60',
                                      border:
                                      OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        height: 10,
                      ),
                    ],

                    // ============================================
                    // ADD ANOTHER PRODUCT
                    // ============================================

                    SizedBox(
                      width:
                      double.infinity,
                      child:
                      OutlinedButton.icon(
                        onPressed: () {
                          final row =
                          _ProductDraftControllers();

                          allCreatedRows.add(
                            row,
                          );

                          setModalState(
                                () {
                              rows.add(
                                row,
                              );
                            },
                          );
                        },
                        icon:
                        const Icon(
                          Icons.add,
                        ),
                        label:
                        const Text(
                          'Add Another Product',
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    // ============================================
                    // COST ALLOCATION TOTAL
                    // ============================================

                    Container(
                      width:
                      double.infinity,
                      padding:
                      const EdgeInsets
                          .symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration:
                      BoxDecoration(
                        color: currentTotalAllocation ==
                            1.0
                            ? Colors.green
                            .withOpacity(
                          0.07,
                        )
                            : Colors.orange
                            .withOpacity(
                          0.07,
                        ),
                        borderRadius:
                        BorderRadius
                            .circular(
                          8,
                        ),
                      ),
                      child:
                      Text(
                        'Total Cost Allocation: '
                            '${currentTotalAllocation.toStringAsFixed(2)} / 1.00',
                        style:
                        TextStyle(
                          fontWeight:
                          FontWeight.w600,
                          color: currentTotalAllocation ==
                              1.0
                              ? Colors.green
                              .shade700
                              : Colors.orange
                              .shade800,
                        ),
                      ),
                    ),

                    if (error != null) ...[
                      const SizedBox(
                        height: 10,
                      ),

                      Text(
                        error!,
                        style:
                        const TextStyle(
                          color:
                          Colors.red,
                          fontSize:
                          12,
                        ),
                      ),
                    ],

                    const SizedBox(
                      height: 18,
                    ),

                    // ============================================
                    // APPLY PRODUCT CHANGE
                    // ============================================

                    SizedBox(
                      width:
                      double.infinity,
                      height: 48,
                      child:
                      ElevatedButton.icon(
                        style:
                        _blueButtonStyle(),

                        onPressed: () async {
                          final List<
                              ProductReplacement>
                          replacements =
                          [];

                          // --------------------------------------
                          // VALIDATE EACH PRODUCT
                          // --------------------------------------

                          for (final row
                          in rows) {
                            final int?
                            inventoryId =
                            int.tryParse(
                              row.inventoryItemId
                                  .text
                                  .trim(),
                            );

                            final num? qty =
                            num.tryParse(
                              row.planQty
                                  .text
                                  .trim(),
                            );

                            final double?
                            costAlloc =
                            double.tryParse(
                              row.costAlloc
                                  .text
                                  .trim(),
                            );

                            if (inventoryId ==
                                null ||
                                qty == null ||
                                !qty.isFinite ||
                                costAlloc == null ||
                                !costAlloc.isFinite) {
                              setModalState(
                                    () {
                                  error =
                                  'Select a valid Item and enter Plan Qty and Cost Allocation for every product.';
                                },
                              );

                              return;
                            }

                            replacements.add(
                              ProductReplacement(
                                inventoryItemId:
                                inventoryId,
                                planQty:
                                qty,
                                costAlloc:
                                costAlloc,
                              ),
                            );
                          }

                          // --------------------------------------
                          // SAFE CLOSE
                          // --------------------------------------

                          await _safeCloseBottomSheet<
                              List<
                                  ProductReplacement>>(
                            sheetContext,
                            replacements,
                          );
                        },

                        icon:
                        const Icon(
                          Icons.check,
                          color:
                          Colors.white,
                        ),

                        label:
                        const Text(
                          'Apply Product Change',
                          style:
                          TextStyle(
                            color:
                            Colors.white,
                            fontWeight:
                            FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    // ==========================================================
    // IMPORTANT
    // Delayed dispose after BottomSheet is removed.
    // ==========================================================

    final List<TextEditingController>
    controllersToDispose = [];

    for (final row in allCreatedRows) {
      controllersToDispose.add(
        row.inventoryItemId,
      );

      controllersToDispose.add(
        row.planQty,
      );

      controllersToDispose.add(
        row.costAlloc,
      );
    }

    _disposeControllersLater(
      controllersToDispose,
    );

    if (result == null ||
        result.isEmpty) {
      return;
    }

    _setProductChangeAction(
      oldProduct: oldProduct,
      products: result,
    );
  }

  // ============================================================
  // PRODUCT_CHANGE ACTION
  // ============================================================

  void _setProductChangeAction({
    required BatchMaterial oldProduct,
    required List<ProductReplacement>
    products,
  }) {
    final int? oldMaterialDetailId =
        oldProduct.materialDetailId;

    if (oldMaterialDetailId == null) {
      return;
    }

    _pendingActions.removeWhere(
          (action) {
        final String actionType =
            action['action']
                ?.toString() ??
                '';

        // Existing Product Change
        if (actionType ==
            'PRODUCT_CHANGE' &&
            _toInt(
              action[
              'old_material_detail_id'],
            ) ==
                oldMaterialDetailId) {
          return true;
        }

        // Existing Quantity Update
        if (actionType ==
            'UPDATE_QTY' &&
            _toInt(
              action[
              'material_detail_id'],
            ) ==
                oldMaterialDetailId) {
          return true;
        }

        return false;
      },
    );

    _pendingActions.add({
      'action':
      'PRODUCT_CHANGE',
      'old_material_detail_id':
      oldMaterialDetailId,
      'products':
      products
          .map(
            (product) =>
            product.toJson(),
      )
          .toList(),
    });

    setState(() {
      _pendingProductChanges[
      oldMaterialDetailId] =
          products;
    });
  }

  // ============================================================
  // UNDO PRODUCT CHANGE
  // ============================================================

  void _undoProductChange(
      int oldMaterialDetailId,
      ) {
    _pendingActions.removeWhere(
          (action) =>
      action['action'] ==
          'PRODUCT_CHANGE' &&
          _toInt(
            action[
            'old_material_detail_id'],
          ) ==
              oldMaterialDetailId,
    );

    setState(() {
      _pendingProductChanges.remove(
        oldMaterialDetailId,
      );
    });
  }

// ============================================================
// VALIDATE PRODUCT COST ALLOCATION
// ============================================================

}

// ============================================================================
// Inlined from opm_c_36_submit_actions.dart
// ============================================================================
extension _OpmC36SubmitActionExtension on _OpmC36BodyState {
  // ============================================================
  // SUBMIT POST
  // ============================================================

  Future<void> _validateIngredientUpdatesBeforeSave({
    required int organizationId,
    required String batchNo,
    required List<Map<String, dynamic>> actions,
  }) async {
    final updates = actions.where((a) => a['action'] == 'UPDATE_QTY').toList();
    if (updates.isEmpty) return;

    final response = await http.get(
      _u('/ords/rpro/batch/batch_update', query: {
        'p_organization_id': organizationId,
        'p_batch_no': batchNo,
        'ptype': 'MATERIAL',
      }),
      headers: const {'Accept': 'application/json'},
    ).timeout(const Duration(seconds: 30));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Unable to verify latest ingredient stock. HTTP ${response.statusCode}');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map) throw Exception('Invalid batch validation response.');
    final data = Map<String, dynamic>.from(decoded);
    if ((_toInt(data['status_code']) ?? response.statusCode) != 200 ||
        data['return_status']?.toString().trim().toUpperCase() != 'S') {
      throw Exception(data['message']?.toString() ?? 'Unable to verify latest batch stock.');
    }
    final status = _ingredientBatchStatus(data);
    final originalStatus = _ingredientBatchStatus(_batchData);
    if ((originalStatus == 3) != (status == 3)) {
      throw Exception('Batch status changed. Discard changes and reload the batch.');
    }
    final rawMaterials = data['materials'];
    if (rawMaterials is! List) throw Exception('Latest ingredient list unavailable.');
    final materials = <int, BatchMaterial>{};
    for (final raw in rawMaterials) {
      if (raw is! Map) continue;
      final item = BatchMaterial.fromJson(Map<String, dynamic>.from(raw));
      final id = item.materialDetailId;
      if (id != null && item.lineType == -1) materials[id] = item;
    }
    final requestedByItem = <String, num>{};
    final availableByItem = <String, num>{};
    for (final action in updates) {
      final id = _toInt(action['material_detail_id']);
      final item = materials[id];
      final isActual = status == 3;
      final qty = num.tryParse(action['plan_qty']?.toString() ?? '');
      if (item == null || qty == null) {
        throw Exception('Ingredient $id changed or is unavailable. Reload the batch.');
      }
      if (isActual) {
        final original = _ingredients.where((line) => line.materialDetailId == id);
        if (!item.hasValidActualQty || original.length != 1 ||
            !original.single.hasValidActualQty ||
            original.single.actualQty != item.actualQty) {
          throw Exception('${item.itemCode}: Actual quantity changed. Discard changes and reload.');
        }
      }
      final error = _ingredientQuantityError(item: item, qty: qty, status: status);
      if (error != null) throw Exception('${item.itemCode}: $error');
      if (isActual) {
        if (item.inventoryItemId == null) {
          throw Exception('${item.itemCode}: Inventory Item ID unavailable. Reload the batch.');
        }
        final key = '${item.inventoryItemId}:${item.primaryUom.trim().toUpperCase()}';
        final total = (requestedByItem[key] ?? 0) + (qty - item.actualQty);
        requestedByItem[key] = total;
        final previous = availableByItem[key];
        final available = previous == null || item.currentStock < previous
            ? item.currentStock : previous;
        availableByItem[key] = available;
        if (total > available) {
          throw Exception('${item.itemCode}: Combined additional quantity exceeds on-hand stock.');
        }
      }
    }
  }

  Future<void> _submitChanges() async {
    FocusManager.instance.primaryFocus?.unfocus();

    if (_pendingActions.isEmpty) {
      _showMessage(
        'No changes found',
      );

      return;
    }

    final int? organizationId =
    int.tryParse(
      _organizationController.text.trim(),
    );

    final String batchNo =
    _batchNoController.text.trim();

    if (organizationId == null ||
        batchNo.isEmpty) {
      _showMessage(
        'Organization ID and Batch No are required',
      );

      return;
    }

    if (_userName.isEmpty) {
      _showMessage(
        'Logged User ID not found',
      );

      return;
    }

    if (_isSubmitting || _isLoading) return;
    if (_loadedBatchNo != batchNo || !_hasBatchData) {
      _showMessage('Search and load the selected batch before saving.');
      return;
    }

    final bool? confirmed =
    await showDialog<bool>(
      context: context,
      builder: (
          BuildContext dialogContext,
          ) {
        return AlertDialog(
          title:
          const Text(
            'Save Changes?',
          ),

          content:
          Text(
            '$_pendingChangeCount change(s) will be submitted to Batch $batchNo.',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child:
              const Text(
                'Cancel',
              ),
            ),

            ElevatedButton(
              style:
              _blueButtonStyle(),
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              child:
              const Text(
                'Save',
                style:
                TextStyle(
                  color:
                  Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final actions = _pendingActions
          .map((action) => Map<String, dynamic>.from(action))
          .toList();
      await _validateIngredientUpdatesBeforeSave(
        organizationId: organizationId,
        batchNo: batchNo,
        actions: actions,
      );
      if (!mounted) return;
      final Map<String, dynamic> body = {
        'organization_id': organizationId,
        'batch_no': batchNo,
        'user_name': _userName,
        'actions': actions,
      };

      log('============================================');
      log('OPM-C-36 POST');
      final Uri uri = _u('/ords/rpro/batch/batch_update');

      log('URL: $uri');
      log(
        'BODY: ${jsonEncode(body)}',
      );
      log('============================================');

      final http.Response response =
      await http.post(
        uri,
        headers: {
          'Content-Type':
          'application/json',
          'Accept':
          'application/json',
        },
        body:
        jsonEncode(
          body,
        ),
      );

      log(
        'POST STATUS: ${response.statusCode}',
      );

      log(
        'POST RESPONSE: ${response.body}',
      );

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw Exception(
          'Server error. HTTP ${response.statusCode}',
        );
      }

      // ========================================================
      // CHECK RESPONSE BODY
      // ========================================================

      if (response.body
          .trim()
          .isNotEmpty) {
        try {
          final dynamic decoded =
          jsonDecode(
            response.body,
          );

          if (decoded is Map) {
            final Map<String, dynamic>
            responseData =
            Map<String, dynamic>.from(
              decoded,
            );

            final String returnStatus =
                responseData[
                'return_status']
                    ?.toString()
                    .toUpperCase() ??
                    '';

            final int? statusCode =
            _toInt(
              responseData[
              'status_code'],
            );

            if (returnStatus.isNotEmpty &&
                returnStatus != 'S') {
              throw Exception(
                responseData['message']
                    ?.toString() ??
                    'Batch update failed',
              );
            }

            if (statusCode != null &&
                statusCode >= 400) {
              throw Exception(
                responseData['message']
                    ?.toString() ??
                    'Batch update failed',
              );
            }
          }
        } on FormatException {
          // HTTP success but body isn't JSON.
          // Keep it as success.
        }
      }

      if (!mounted) {
        return;
      }

      _clearPendingChanges();

      setState(() {
        _isSubmitting = false;
      });

      final actualUpdates = _ingredientBatchStatus(_batchData) == 3
          ? actions.where((a) => a['action'] == 'UPDATE_QTY').toList()
          : <Map<String, dynamic>>[];
      if (actualUpdates.isNotEmpty) {
        final originalPlans = <int?, num>{
          for (final item in _ingredients) item.materialDetailId: item.planQty,
        };
        await _loadBatchData();
        if (!mounted) return;
        final actualUpdatesConfirmed = _loadedBatchNo == batchNo &&
            _errorMessage == null && actualUpdates.every((action) {
          final id = _toInt(action['material_detail_id']);
          final target = num.tryParse(action['plan_qty']?.toString() ?? '');
          return target != null && _ingredients.any((item) =>
          item.materialDetailId == id && item.hasValidActualQty &&
              (item.actualQty - target).abs() <= 1e-9 &&
              item.planQty == originalPlans[id]);
        });
        if (!actualUpdatesConfirmed) {
          _showMessage('Actual quantity update could not be verified. Check the batch and ORDS handler before retrying.');
          return;
        }
        _showMessage('Success! Actual ingredient quantity updated.');
        return;
      }

      _showMessage(
        actions.any((action) =>
        _toInt(action['line_type']) == 2 ||
            action['action'] == 'ADD_BYPRODUCT' ||
            action['action'] == 'UPDATE_BYPRODUCT')
            ? 'Success! By Product changes saved.'
            : 'Batch updated successfully',
      );

      // Reload fresh data.
      await _loadBatchData();
    } catch (e, stackTrace) {
      log(
        'POST BATCH ERROR',
        error: e,
        stackTrace: stackTrace,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _isSubmitting = false;
      });

      _showMessage(
        e
            .toString()
            .replaceFirst(
          'Exception: ',
          '',
        ),
      );
    }
  }

  // ============================================================
  // CLEAR PENDING
  // ============================================================

  void _clearPendingChanges() {
    _pendingActions.clear();

    _pendingAddedIngredients.clear();

    _pendingAddedProducts.clear();
    _pendingAddedByProducts.clear();

    _pendingProductChanges.clear();
  }

  // ============================================================
  // DISCARD ALL
  // ============================================================

  Future<void> _discardAllChanges() async {
    if (!_hasPendingChanges) {
      return;
    }

    final bool result =
    await _showDiscardConfirmation();

    if (!result) {
      return;
    }

    _clearPendingChanges();

    if (!mounted) {
      return;
    }

    setState(() {});

    await _loadBatchData();
  }

  // ============================================================
  // DISCARD CONFIRMATION
  // ============================================================

  Future<bool>
  _showDiscardConfirmation() async {
    final bool? result =
    await showDialog<bool>(
      context: context,
      builder: (
          BuildContext dialogContext,
          ) {
        return AlertDialog(
          title:
          const Text(
            'Discard Changes?',
          ),

          content:
          const Text(
            'All unsaved Ingredient, Product and By Product changes will be removed.',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child:
              const Text(
                'Cancel',
              ),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              child:
              const Text(
                'Discard',
                style:
                TextStyle(
                  color:
                  Colors.red,
                ),
              ),
            ),
          ],
        );
      },
    );

    return result == true;
  }

}

// ============================================================================
// Inlined from opm_c_36_view_shell.dart
// ============================================================================
extension _OpmC36ViewShellExtension on _OpmC36BodyState {
  // ============================================================
  // SEARCH SECTION
  // ============================================================

  Widget _buildSearchSection() {
    return Padding(
      padding:
      const EdgeInsets.fromLTRB(
        12,
        12,
        12,
        10,
      ),
      child:
      Column(
        children: [
          // ================================================
          // ORGANIZATION
          // ================================================

          _buildSelectionField(
            labelText:
            'Organization',
            hintText:
            _isLoadingOrganizations
                ? ''
                : '',
            valueText:
            _selectedOrganization?.label,
            // helperText:
            // _selectedOrganization == null
            //     ? null
            //     : 'Organization ID: ${_selectedOrganization!.organizationId}',
            errorText:
            _organizationError,
            enabled:
            !_isSubmitting && !_isLoading &&
                !_isLoadingOrganizations,
            onTap:
            _showOrganizationPicker,
          ),

          const SizedBox(
            height: 10,
          ),

          // ================================================
          // BATCH
          // ================================================

          Row(
            children: [
              Expanded(
                child: _buildSelectionField(
                  labelText: 'Batch No',
                  hintText: _selectedOrganization == null
                      ? ''
                      : _isLoadingPendingBatches
                      ? ''
                      : '',
                  icon: Icons.search_rounded,
                  valueText: _batchNoController.text.trim().isEmpty
                      ? null
                      : _batchNoController.text.trim(),
                  enabled: !_isSubmitting && !_isLoading &&
                      !_isLoadingPendingBatches &&
                      _selectedOrganization != null,
                  onTap: _showPendingBatchPicker,
                ),
              ),

              const SizedBox(
                width: 10,
              ),

              SizedBox(
                height: 48,
                child:
                ElevatedButton.icon(
                  onPressed:
                  (_isLoading ||
                      _isSubmitting ||
                      _batchNoController.text
                          .trim()
                          .isEmpty)
                      ? null
                      : _searchBatch,

                  style:
                  _blueButtonStyle(),

                  icon:
                  const Icon(
                    Icons.search,
                    color:
                    Colors.white,
                    size: 18,
                  ),

                  label:
                  const Text(
                    'Search Batch',
                    style:
                    TextStyle(
                      color:
                      Colors.white,
                      fontSize:
                      14,
                      fontWeight:
                      FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_initialBatchSelectionWarning != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _initialBatchSelectionWarning!,
                    style: const TextStyle(
                      color: Colors.deepOrange,
                      fontSize: 12,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _isLoadingPendingBatches ||
                      _selectedOrganization == null
                      ? null
                      : () => _fetchPendingBatchList(force: true),
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Reload'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ============================================================
  // TAB BAR
  // ============================================================

  Widget _buildTabBar() {
    return Column(
      children: [
        Material(
          color:
          Colors.white,
          child:
          TabBar(
            // Three tabs do not fit reliably on narrow mobile screens.
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelPadding: const EdgeInsets.symmetric(horizontal: 14),
            labelColor:
            _primaryColor,

            unselectedLabelColor:
            Colors.grey,

            indicatorColor:
            _primaryColor,

            indicatorWeight:
            3,

            labelStyle:
            const TextStyle(
              fontSize:
              14,
              fontWeight:
              FontWeight.w700,
            ),

            unselectedLabelStyle:
            const TextStyle(
              fontSize:
              14,
              fontWeight:
              FontWeight.w600,
            ),

            tabs: [
              // ================================================
              // INGREDIENTS
              // ================================================

              Tab(
                child:
                Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment:
                  MainAxisAlignment
                      .center,
                  children: [
                    const Icon(
                      Icons
                          .inventory_2_outlined,
                      size:
                      18,
                    ),

                    const SizedBox(
                      width:
                      6,
                    ),

                    Text(
                      'Ingredients (${_ingredients.length})',
                      maxLines:
                      1,
                      overflow:
                      TextOverflow
                          .ellipsis,
                    ),
                  ],
                ),
              ),

              // ================================================
              // PRODUCTS
              // ================================================

              Tab(
                child:
                Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment:
                  MainAxisAlignment
                      .center,
                  children: [
                    const Icon(
                      Icons
                          .shopping_bag_outlined,
                      size:
                      18,
                    ),

                    const SizedBox(
                      width:
                      6,
                    ),

                    Text(
                      'Products (${_products.length})',
                      maxLines:
                      1,
                      overflow:
                      TextOverflow
                          .ellipsis,
                    ),
                  ],
                ),
              ),

              // ================================================
              // BY PRODUCT (line_type = 2)
              // ================================================
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.layers_outlined, size: 18),
                    const SizedBox(width: 6),
                    Text('By Product (${_byProducts.length})'),
                  ],
                ),
              ),
            ],
          ),
        ),

        const Divider(
          height: 1,
        ),
      ],
    );
  }

  // ============================================================
  // MAIN BODY
  // ============================================================

  Widget _buildBody() {
    if (_isLoading &&
        !_hasBatchData) {
      return const Center(
        child:
        CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return _buildErrorView();
    }

    if (!_hasBatchData) {
      return _buildInitialView();
    }

    return TabBarView(
      children: [
        _buildIngredientList(),
        _buildProductList(),
        _buildByProductList(),
      ],
    );
  }

// ============================================================
// INGREDIENT LIST
// ============================================================

}

// ============================================================================
// Inlined from opm_c_36_view_ingredients.dart
// ============================================================================
extension _OpmC36IngredientViewExtension on _OpmC36BodyState {
  // Natural item-code ordering: 2 comes before 10, RM2 before RM10.
  // Case-insensitive and deterministic for mixed numeric/alphanumeric codes.
  int _compareIngredientCodes(String first, String second) {
    final pattern = RegExp(r'[0-9]+|[^0-9]+');
    final a = pattern.allMatches(first.trim().toLowerCase()).toList();
    final b = pattern.allMatches(second.trim().toLowerCase()).toList();
    for (int i = 0; i < a.length && i < b.length; i++) {
      final left = a[i].group(0)!;
      final right = b[i].group(0)!;
      final leftNumber = BigInt.tryParse(left, radix: 10);
      final rightNumber = BigInt.tryParse(right, radix: 10);
      final result = leftNumber != null && rightNumber != null
          ? leftNumber.compareTo(rightNumber)
          : left.compareTo(right);
      if (result != 0) return result;
    }
    return a.length.compareTo(b.length);
  }

  List<BatchMaterial> _sortIngredients(List<BatchMaterial> items) {
    // Use the same shortage rule as the ingredient card/table.
    bool isShort(BatchMaterial item) => _ingredientStockWarning(item);

    switch (_ingredientSort) {
      case _IngredientSort.AsPerRecipe:
      // Filtering preserves the original API materials order.
        return items;
      case _IngredientSort.ascending:
      case _IngredientSort.descending:
      // Sort a separate indexed list so original data and edit indexes
      // remain intact. Equal item codes retain their original order.
        final indexed = items.asMap().entries.toList();
        indexed.sort((a, b) {
          final result = _ingredientSort == _IngredientSort.ascending
              ? _compareIngredientCodes(a.value.itemCode, b.value.itemCode)
              : _compareIngredientCodes(b.value.itemCode, a.value.itemCode);
          return result != 0 ? result : a.key.compareTo(b.key);
        });
        return indexed.map((entry) => entry.value).toList();
      case _IngredientSort.shortOnHandFirst:
        return [
          ...items.where(isShort),
          ...items.where((item) => !isShort(item)),
        ];
      case _IngredientSort.shortOnHandLast:
        return [
          ...items.where((item) => !isShort(item)),
          ...items.where(isShort),
        ];
    }
  }

  Widget _buildIngredientSortMenu() {
    return SizedBox(
      width: 20,
      height: 46,
      child: PopupMenuButton<_IngredientSort>(
        tooltip: 'Sort Ingredients: ${_ingredientSort.label}',
        enabled: !_isSubmitting,
        initialValue: _ingredientSort,
        padding: EdgeInsets.zero,
        icon: Icon(
          Icons.swap_vert,
          size: 24,
          color: _isSubmitting ? Colors.grey : _primaryColor,
        ),
        onSelected: (sort) {
          setState(() => _ingredientSort = sort);
        },
        itemBuilder: (context) => _IngredientSort.values.map((sort) {
          return CheckedPopupMenuItem<_IngredientSort>(
            value: sort,
            checked: sort == _ingredientSort,
            child: Text(sort.label),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildIngredientList() {
    final String ingredientQuery =
    _ingredientSearchController.text.trim().toLowerCase();

    final List<BatchMaterial> filteredIngredients =
    _ingredients.where((item) {
      if (ingredientQuery.isEmpty) {
        return true;
      }

      final String itemCode =
      item.itemCode.toLowerCase();

      final String itemDescription =
      item.itemDescription.toLowerCase();

      return itemCode.contains(ingredientQuery) ||
          itemDescription.contains(ingredientQuery);
    }).toList();

    // Search first, then apply the chosen sorting to both views.
    final List<BatchMaterial> sortedIngredients =
    _sortIngredients(filteredIngredients);

    final List<Widget> listWidgets = [];

    // ==========================================================
    // PENDING NEW INGREDIENTS
    // ==========================================================

    if (_pendingAddedIngredients.isNotEmpty) {
      listWidgets.add(
        const Text(
          'Pending New Ingredients',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      );

      listWidgets.add(
        const SizedBox(height: 8),
      );

      for (final PendingIngredient item
      in _pendingAddedIngredients.values) {
        listWidgets.add(
          _buildPendingIngredientCard(item),
        );

        listWidgets.add(
          const SizedBox(height: 8),
        );
      }
    }

    // ==========================================================
    // EMPTY / NO SEARCH RESULT
    // ==========================================================

    if (_ingredients.isEmpty) {
      listWidgets.add(
        const SizedBox(height: 100),
      );

      listWidgets.add(
        Center(
          child: Text(
            'No ingredient found',
            style: TextStyle(
              color: Colors.grey.shade600,
            ),
          ),
        ),
      );
    } else if (filteredIngredients.isEmpty) {
      listWidgets.add(
        const SizedBox(height: 80),
      );

      listWidgets.add(
        Center(
          child: Text(
            'No matching ingredient found',
            style: TextStyle(
              color: Colors.grey.shade600,
            ),
          ),
        ),
      );
    }

    // ==========================================================
    // INGREDIENT CARDS
    // ==========================================================

    for (int index = 0;
    index < sortedIngredients.length;
    index++) {
      final BatchMaterial item =
      sortedIngredients[index];

      final int originalIndex =
      _ingredients.indexOf(item);

      listWidgets.add(
        _buildMaterialCard(
          item,
          originalIndex >= 0
              ? originalIndex
              : index,
        ),
      );

      listWidgets.add(
        const SizedBox(height: 9),
      );
    }

    return Column(
      children: [
        // ======================================================
        // FIXED SEARCH + ADD INGREDIENT ROW
        // This row does NOT scroll with the ingredient list.
        // ======================================================

        Padding(
          padding:
          const EdgeInsets.fromLTRB(
            12,
            12,
            12,
            8,
          ),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: TextField(
                    controller:
                    _ingredientSearchController,
                    enabled:
                    !_isSubmitting,
                    textInputAction:
                    TextInputAction.search,
                    textAlignVertical:
                    TextAlignVertical.center,
                    style:
                    const TextStyle(
                      fontSize: 16,
                    ),
                    onChanged: (_) {
                      setState(() {});
                    },
                    decoration:
                    InputDecoration(
                      hintText:
                      'Search',
                      hintStyle:
                      TextStyle(
                        color:
                        Colors.grey.shade500,
                        fontSize:
                        16,
                      ),
                      prefixIcon:
                      const Icon(
                        Icons.search,
                        size: 20,
                      ),
                      prefixIconConstraints:
                      const BoxConstraints(
                        minWidth: 42,
                        minHeight: 46,
                      ),
                      border:
                      OutlineInputBorder(
                        borderRadius:
                        BorderRadius.circular(
                          10,
                        ),
                      ),
                      enabledBorder:
                      OutlineInputBorder(
                        borderRadius:
                        BorderRadius.circular(
                          10,
                        ),
                        borderSide:
                        BorderSide(
                          color:
                          Colors.grey.shade400,
                        ),
                      ),
                      focusedBorder:
                      OutlineInputBorder(
                        borderRadius:
                        BorderRadius.circular(
                          10,
                        ),
                        borderSide:
                        const BorderSide(
                          color:
                          _primaryColor,
                          width: 1.4,
                        ),
                      ),
                      isDense:
                      true,
                      contentPadding:
                      const EdgeInsets.only(
                        left: 0,
                        right: 10,
                        top: 0,
                        bottom: 0,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(
                width: 10,
              ),

              SizedBox(
                height: 46,
                child:
                OutlinedButton.icon(
                  onPressed:
                  _isSubmitting
                      ? null
                      : _showAddIngredientSheet,
                  style:
                  OutlinedButton.styleFrom(
                    padding:
                    const EdgeInsets.symmetric(
                      horizontal: 8,
                    ),
                  ),
                  icon:
                  const Icon(
                    Icons.add,
                    size: 20,
                  ),
                  label:
                  const Text(
                    'Add Ingredient',
                    maxLines: 1,
                  ),
                ),
              ),

              // const SizedBox(width: 4),

              // Icon-only sorting menu in the fixed search row.
              _buildIngredientSortMenu(),

              // Tap the view icon to choose Tile View or Table View.
              // This only changes presentation; data/edit/save stay shared.
              PopupMenuButton<bool>(
                tooltip: 'Change ingredient view',
                initialValue: _ingredientTableView,
                icon: Icon(
                  _ingredientTableView
                      ? Icons.table_rows_outlined
                      : Icons.view_agenda_outlined,
                  color: _primaryColor,
                ),
                onSelected: (showTable) {
                  setState(() => _ingredientTableView = showTable);
                },
                itemBuilder: (context) => [
                  CheckedPopupMenuItem<bool>(
                    value: false,
                    checked: !_ingredientTableView,
                    child: const Row(
                      children: [
                        Icon(Icons.view_agenda_outlined, size: 18),
                        SizedBox(width: 10),
                        Text('Tile View'),
                      ],
                    ),
                  ),
                  CheckedPopupMenuItem<bool>(
                    value: true,
                    checked: _ingredientTableView,
                    child: const Row(
                      children: [
                        Icon(Icons.table_rows_outlined, size: 18),
                        SizedBox(width: 10),
                        Text('Table View'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Both views use the same filtered/sorted ingredient items.
        Expanded(
          child: _ingredientTableView
              ? _buildIngredientTable(sortedIngredients)
              : RefreshIndicator(
            onRefresh: _refreshBatchData,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 30),
              children: listWidgets,
            ),
          ),
        ),
      ],
    );
  }

  // Columns are built with the same BatchMaterial values used in the cards.
  // On phones the table scrolls horizontally, while its header and rows
  // scroll together. The vertical scrolling list retains pull-to-refresh.
  Widget _buildIngredientTable(List<BatchMaterial> items) {
    const double tableWidth = 1070;
    final List<Widget> rows = [];

    for (final pending in _pendingAddedIngredients.values) {
      final _OrgItemOption? orgItem =
      _findOrganizationItemById(pending.inventoryItemId);
      rows.add(_buildIngredientTableRow(
        pending: pending,
        itemName: orgItem?.itemName ?? '',
      ));
    }

    for (final item in items) {
      rows.add(_buildIngredientTableRow(item: item));
    }

    if (rows.isEmpty) {
      rows.add(
        SizedBox(
          height: 125,
          child: Center(
            child: Text(
              _ingredients.isEmpty
                  ? 'No ingredient found'
                  : 'No matching ingredient found',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: tableWidth,
          height: constraints.maxHeight,
          child: Column(
            children: [
              // Header stays visible during vertical scrolling.
              _buildIngredientTableHeader(),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refreshBatchData,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 30),
                    itemCount: rows.length,
                    itemBuilder: (context, index) => rows[index],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ingredientTableCell(
      String value,
      double width, {
        bool header = false,
        TextAlign textAlign = TextAlign.left,
        Color? color,
        FontWeight? weight,
      }) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Align(
          alignment: textAlign == TextAlign.right
              ? Alignment.centerRight
              : Alignment.centerLeft,
          child: Tooltip(
            message: value,
            child: Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: textAlign,
              style: TextStyle(
                fontSize: header ? 12 : 12.5,
                fontWeight:
                weight ?? (header ? FontWeight.w700 : FontWeight.w400),
                color: color ?? (header ? const Color(0xFF174574) : null),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIngredientTableHeader() {
    return Container(
      height: 44,
      decoration: const BoxDecoration(
        color: Color(0xFFE7F1FF),
        border: Border(
          top: BorderSide(color: Color(0xFFBDD4F0)),
          bottom: BorderSide(color: Color(0xFFBDD4F0)),
        ),
      ),
      child: Row(
        children: [
          _ingredientTableCell('Line No', 75, header: true),
          _ingredientTableCell('Item Code', 145, header: true),
          _ingredientTableCell('Item Name', 280, header: true),
          _ingredientTableCell('Current Stock', 160, header: true,
              textAlign: TextAlign.right),
          _ingredientTableCell('Plan Qty', 120, header: true,
              textAlign: TextAlign.right),
          _ingredientTableCell('Actual Qty', 120, header: true,
              textAlign: TextAlign.right),
          _ingredientTableCell('UOM', 90, header: true),
          _ingredientTableCell('Edit', 80, header: true),
        ],
      ),
    );
  }

  // Exactly one of item and pending is supplied.
  Widget _buildIngredientTableRow({
    BatchMaterial? item,
    PendingIngredient? pending,
    String itemName = '',
  }) {
    assert((item == null) != (pending == null));

    final bool isPending = pending != null;
    final bool qtyEdited = item?.materialDetailId != null &&
        _hasPendingQtyChange(item!.materialDetailId!);
    final bool stockWarning = item != null && _ingredientStockWarning(item);
    final Color background = isPending
        ? const Color(0xFFFFF7E9)
        : qtyEdited
        ? const Color(0xFFB3E5FC)
        : Colors.white;

    final String code = item?.itemCode ?? pending!.itemCode;
    final String name = item?.itemDescription ?? itemName;
    final String lineNo = item?.lineNo?.toString() ?? '-';
    final String stock = item == null
        ? _formatItemStock(
      _findOrganizationItemById(pending?.inventoryItemId),
    )
        : '${_formatNumber(item.currentStock)} ${item.primaryUom}'.trim();
    final String planQty =
    _formatNumber(item?.planQty ?? pending!.planQty);
    final pendingActual = item == null ? null : _pendingActualQty(item);
    final String actualQty = item == null ? '-' : pendingActual == null
        ? _formatNumber(item.actualQty)
        : '${_formatNumber(item.actualQty)} → ${_formatNumber(pendingActual)}';
    final String uom = item?.uom ?? pending!.uom;

    return Material(
      color: background,
      child: InkWell(
        onTap: _isSubmitting
            ? null
            : () {
          if (item != null) {
            _editQuantity(item);
          } else {
            _showAddIngredientSheet(editing: pending);
          }
        },
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
          ),
          child: Row(
            children: [
              _ingredientTableCell(lineNo, 75),
              _ingredientTableCell(code.isEmpty ? '-' : code, 145,
                  weight: FontWeight.w600),
              _ingredientTableCell(
                  name.isEmpty ? (isPending ? 'Pending new ingredient' : '-') : name,
                  280),
              _ingredientTableCell(stock, 160,
                  textAlign: TextAlign.right,
                  weight: FontWeight.w700,
                  color: stockWarning ? Colors.amber.shade800 : null),
              _ingredientTableCell(planQty, 120,
                  textAlign: TextAlign.right,
                  weight: qtyEdited ? FontWeight.w700 : null),
              _ingredientTableCell(actualQty, 120,
                  textAlign: TextAlign.right),
              _ingredientTableCell(uom.isEmpty ? '-' : uom, 90),
              SizedBox(
                width: 80,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.edit_outlined, size: 18,
                        color: _isSubmitting ? Colors.grey : _primaryColor),
                    if (isPending)
                      IconButton(
                        tooltip: 'Remove pending ingredient',
                        constraints: const BoxConstraints(
                            minWidth: 38, minHeight: 38),
                        padding: EdgeInsets.zero,
                        onPressed: _isSubmitting
                            ? null
                            : () => _removePendingIngredient(
                            pending!.inventoryItemId),
                        icon: const Icon(Icons.close, size: 17,
                            color: Colors.redAccent),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

// ============================================================
// PRODUCT LIST
// ============================================================

}

// ============================================================================
// Inlined from opm_c_36_view_products.dart
// ============================================================================
extension _OpmC36ProductViewExtension on _OpmC36BodyState {
  Widget _buildProductList() {
    final String productQuery =
    _productSearchController.text.trim().toLowerCase();

    // Total includes unsaved ADD_PRODUCT drafts as well as edited existing lines.
    final double totalCostAllocation =
        _products.fold<double>(
          0.0,
              (sum, item) => sum + item.costAlloc.toDouble(),
        ) +
            _pendingAddedProducts.values.fold<double>(
              0.0,
                  (sum, item) => sum + item.costAlloc,
            );

    // Use the same 4-decimal value that is shown in the UI, so a tiny
    // floating-point difference does not trigger a false warning.
    final double displayedTotalCostAllocation =
    double.parse(totalCostAllocation.toStringAsFixed(4));

    final bool isTotalCostOverLimit =
        displayedTotalCostAllocation > 1.0;

    final bool isTotalCostUnderLimit =
        displayedTotalCostAllocation < 1.0;

    final bool hasTotalCostWarning =
        isTotalCostOverLimit || isTotalCostUnderLimit;

    final List<BatchMaterial> filteredProducts =
    _products.where((item) {
      if (productQuery.isEmpty) {
        return true;
      }

      final String itemCode =
      item.itemCode.toLowerCase();

      final String itemDescription =
      item.itemDescription.toLowerCase();

      return itemCode.contains(productQuery) ||
          itemDescription.contains(productQuery);
    }).toList();

    final List<Widget> listWidgets = [];

    // ==========================================================
    // PENDING NEW PRODUCTS (before the saved product list)
    // ==========================================================
    final List<PendingProduct> filteredPendingProducts =
    _pendingAddedProducts.values.where((item) {
      if (productQuery.isEmpty) return true;
      return item.itemCode.toLowerCase().contains(productQuery) ||
          item.itemName.toLowerCase().contains(productQuery) ||
          item.inventoryItemId.toString().contains(productQuery);
    }).toList();

    if (filteredPendingProducts.isNotEmpty) {
      listWidgets.add(
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text(
            'Pending New Products',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
        ),
      );
      for (final item in filteredPendingProducts) {
        listWidgets.add(_buildPendingProductCard(item));
        listWidgets.add(const SizedBox(height: 8));
      }
    }

    // ==========================================================
    // EMPTY / NO SEARCH RESULT
    // ==========================================================

    if (_products.isEmpty && filteredPendingProducts.isEmpty) {
      listWidgets.add(
        const SizedBox(
          height: 100,
        ),
      );

      listWidgets.add(
        Center(
          child: Text(
            'No product found',
            style: TextStyle(
              color: Colors.grey.shade600,
            ),
          ),
        ),
      );
    } else if (filteredProducts.isEmpty) {
      listWidgets.add(
        const SizedBox(
          height: 80,
        ),
      );

      listWidgets.add(
        Center(
          child: Text(
            'No matching product found',
            style: TextStyle(
              color: Colors.grey.shade600,
            ),
          ),
        ),
      );
    }

    // ==========================================================
    // PRODUCT CARDS
    // ==========================================================

    for (int index = 0;
    index < filteredProducts.length;
    index++) {
      final BatchMaterial item =
      filteredProducts[index];

      final int originalIndex =
      _products.indexOf(item);

      listWidgets.add(
        _buildMaterialCard(
          item,
          originalIndex >= 0
              ? originalIndex
              : index,
        ),
      );

      listWidgets.add(
        const SizedBox(
          height: 9,
        ),
      );
    }

    return Column(
      children: [
        // ======================================================
        // FIXED PRODUCT SEARCH
        // ======================================================

        Padding(
          padding:
          const EdgeInsets.fromLTRB(
            12,
            12,
            12,
            8,
          ),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: TextField(
                    controller:
                    _productSearchController,
                    enabled:
                    !_isSubmitting,
                    textInputAction:
                    TextInputAction.search,
                    textAlignVertical:
                    TextAlignVertical.center,
                    style:
                    const TextStyle(
                      fontSize: 15,
                    ),
                    onChanged: (_) {
                      setState(() {});
                    },
                    decoration:
                    InputDecoration(
                      hintText:
                      'Search',
                      hintStyle:
                      TextStyle(
                        color:
                        Colors.grey.shade500,
                        fontSize: 15,
                      ),
                      prefixIcon:
                      const Icon(
                        Icons.search,
                        size: 19,
                      ),
                      prefixIconConstraints:
                      const BoxConstraints(
                        minWidth: 40,
                        minHeight: 46,
                      ),
                      border:
                      OutlineInputBorder(
                        borderRadius:
                        BorderRadius.circular(
                          10,
                        ),
                      ),
                      enabledBorder:
                      OutlineInputBorder(
                        borderRadius:
                        BorderRadius.circular(
                          10,
                        ),
                        borderSide:
                        BorderSide(
                          color:
                          Colors.grey.shade400,
                        ),
                      ),
                      focusedBorder:
                      OutlineInputBorder(
                        borderRadius:
                        BorderRadius.circular(
                          10,
                        ),
                        borderSide:
                        const BorderSide(
                          color:
                          _primaryColor,
                          width: 1.4,
                        ),
                      ),
                      isDense:
                      true,
                      contentPadding:
                      const EdgeInsets.only(
                        left: 0,
                        right: 8,
                        top: 0,
                        bottom: 0,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(
                width: 10,
              ),

              Container(
                height: 46,
                constraints:
                const BoxConstraints(
                  minWidth: 112,
                  maxWidth: 132,
                ),
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration:
                BoxDecoration(
                  color: isTotalCostOverLimit
                      ? Colors.red.shade50
                      : isTotalCostUnderLimit
                      ? Colors.amber.shade50
                      : _primaryColor.withOpacity(0.08),
                  borderRadius:
                  BorderRadius.circular(10),
                  border:
                  Border.all(
                    color: isTotalCostOverLimit
                        ? Colors.red.shade400
                        : isTotalCostUnderLimit
                        ? Colors.amber.shade600
                        : _primaryColor.withOpacity(0.28),
                    width: hasTotalCostWarning ? 1.4 : 1.0,
                  ),
                ),
                child:
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment:
                    MainAxisAlignment.center,
                    crossAxisAlignment:
                    CrossAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (hasTotalCostWarning) ...[
                            Icon(
                              Icons.warning_amber_rounded,
                              size: 12,
                              color: isTotalCostOverLimit
                                  ? Colors.red.shade700
                                  : Colors.amber.shade800,
                            ),
                            const SizedBox(width: 3),
                          ],
                          Text(
                            'Total Cost',
                            maxLines: 1,
                            overflow:
                            TextOverflow.ellipsis,
                            style:
                            TextStyle(
                              fontSize: 10.5,
                              height: 1.0,
                              fontWeight: FontWeight.w600,
                              color: isTotalCostOverLimit
                                  ? Colors.red.shade700
                                  : isTotalCostUnderLimit
                                  ? Colors.amber.shade800
                                  : _primaryColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 2,
                      ),
                      Text(
                        displayedTotalCostAllocation.toStringAsFixed(4),
                        maxLines: 1,
                        overflow:
                        TextOverflow.ellipsis,
                        style:
                        TextStyle(
                          fontSize: 14,
                          height: 1.0,
                          fontWeight: FontWeight.w800,
                          color: isTotalCostOverLimit
                              ? Colors.red.shade700
                              : isTotalCostUnderLimit
                              ? Colors.amber.shade800
                              : _primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // ======================================================
        // ADD PRODUCT (fixed above the scrolling list)
        // ======================================================

        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: SizedBox(
            height: 44,
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isSubmitting
                  ? null
                  : () => _showAddProductSheet(),
              icon: const Icon(Icons.add, size: 20),
              label: const Text('Add Product'),
            ),
          ),
        ),

        // ======================================================
        // ONLY PRODUCT LIST SCROLLS
        // ======================================================

        Expanded(
          child:
          RefreshIndicator(
            onRefresh:
            _refreshBatchData,
            child:
            ListView(
              physics:
              const AlwaysScrollableScrollPhysics(),
              padding:
              const EdgeInsets.fromLTRB(
                12,
                4,
                12,
                30,
              ),
              children:
              listWidgets,
            ),
          ),
        ),
      ],
    );
  }

// ============================================================
// MATERIAL CARD
// ============================================================

}

// ============================================================================
// By Product tab (line_type = 2). Uses editable material cards and
// a separate queue of pending additions, isolated from regular Products.
// ============================================================================
extension _OpmC36ByProductViewExtension on _OpmC36BodyState {
  Widget _buildByProductList() {
    final String query = _byProductSearchController.text.trim().toLowerCase();
    final List<BatchMaterial> filtered = _byProducts.where((item) {
      if (query.isEmpty) return true;
      return item.itemCode.toLowerCase().contains(query) ||
          item.itemDescription.toLowerCase().contains(query) ||
          (item.lineNo?.toString().contains(query) ?? false);
    }).toList();
    final List<PendingProduct> filteredPending =
    _pendingAddedByProducts.values.where((item) {
      if (query.isEmpty) return true;
      return item.itemCode.toLowerCase().contains(query) ||
          item.itemName.toLowerCase().contains(query) ||
          item.inventoryItemId.toString().contains(query);
    }).toList();

    final List<Widget> cards = [];
    if (filteredPending.isNotEmpty) {
      cards.add(const Padding(
        padding: EdgeInsets.only(bottom: 8),
        child: Text('Pending New By Products',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
      ));
      for (final item in filteredPending) {
        cards.add(_buildPendingProductCard(item, byProduct: true));
        cards.add(const SizedBox(height: 9));
      }
    }
    for (int i = 0; i < filtered.length; i++) {
      cards.add(_buildMaterialCard(filtered[i], i));
      cards.add(const SizedBox(height: 9));
    }
    if (cards.isEmpty) {
      cards.add(Padding(
        padding: const EdgeInsets.only(top: 90),
        child: Center(
          child: Text(
            _byProducts.isEmpty && _pendingAddedByProducts.isEmpty
                ? 'No By Product found'
                : 'No matching By Product found',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
      ));
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: SizedBox(
            height: 46,
            child: TextField(
              controller: _byProductSearchController,
              textInputAction: TextInputAction.search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search By Product',
                prefixIcon: const Icon(Icons.search, size: 20),
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: SizedBox(
            height: 44,
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isSubmitting
                  ? null
                  : () => _showAddProductSheet(byProduct: true),
              icon: const Icon(Icons.add, size: 20),
              label: const Text('Add By Product'),
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refreshBatchData,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 30),
              children: cards,
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// Inlined from opm_c_36_view_cards.dart
// ============================================================================
extension _OpmC36CardViewExtension on _OpmC36BodyState {
  Widget _buildMaterialCard(
      BatchMaterial item,
      int index, {
        bool readOnly = false,
      }) {
    final bool isIngredient =
        item.lineType == -1;

    // Same-unit Plan Qty is above currently available inventory.
    // The API supplies currentStock in primaryUom. When UOMs differ,
    // a business-approved conversion is required before comparison.
    final bool stockWarning = _ingredientStockWarning(item);
    final pendingActual = isIngredient ? _pendingActualQty(item) : null;

    // Ingredient title: Item Code - Item Name (normal) - Current Stock (bold).
    final String ingredientName = [
      if (item.itemCode.trim().isNotEmpty) item.itemCode.trim(),
      if (item.itemDescription.trim().isNotEmpty)
        item.itemDescription.trim(),
    ].join(' ');
    final String ingredientStock =
    '(Current Stock: ${_formatNumber(item.currentStock)} ${item.primaryUom})'.trim();

    final bool qtyEdited =
        item.materialDetailId != null &&
            _hasPendingQtyChange(
              item.materialDetailId!,
            );

    final bool productEdited =
        item.materialDetailId != null &&
            _hasPendingProductUpdate(
              item.materialDetailId!,
            );

    final List<ProductReplacement>?
    productChange =
    item.materialDetailId == null
        ? null
        : _pendingProductChanges[
    item.materialDetailId!];

    return Card(
      margin:
      EdgeInsets.zero,

      // Highlight only ingredients whose quantity has been edited
      // and is still pending Save / Discard.
      color: isIngredient && qtyEdited
          ? const Color(0xFFB3E5FC) // Slightly deeper sky blue
          : null,

      elevation:
      1,

      shape:
      RoundedRectangleBorder(
        borderRadius:
        BorderRadius.circular(
          12,
        ),

        side:
        BorderSide(
          color: qtyEdited ||
              productEdited ||
              productChange !=
                  null
              ? _primaryColor
              .withOpacity(
            0.40,
          )
              : Colors
              .grey.shade200,
        ),
      ),

      child:
      InkWell(
        onTap: !readOnly && !_isSubmitting
            ? () {
          _editQuantity(
            item,
          );
        }
            : null,
        borderRadius:
        BorderRadius.circular(
          12,
        ),
        child:
        Padding(
          padding:
          const EdgeInsets.all(
            13,
          ),

          child:
          Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              // ==================================================
              // HEADER
              // ==================================================

              Row(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child:
                    Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        if (isIngredient)
                          Text.rich(
                            TextSpan(
                              children: [
                                if (ingredientName.isNotEmpty)
                                  TextSpan(text: '$ingredientName - '),
                                TextSpan(
                                  text: ingredientStock,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.normal,
                              height: 1.3,
                              // Keep the entire ingredient title yellow when
                              // Current Stock is less than Plan Qty.
                              color: stockWarning
                                  ? Colors.yellow.shade800
                                  : null,
                            ),
                          )
                        else
                          Text(
                            [
                              if (item.itemCode.trim().isNotEmpty)
                                item.itemCode.trim(),
                              if (item.itemDescription.trim().isNotEmpty)
                                item.itemDescription.trim(),
                            ].join(' - ').isEmpty
                                ? '-'
                                : [
                              if (item.itemCode.trim().isNotEmpty)
                                item.itemCode.trim(),
                              if (item.itemDescription.trim().isNotEmpty)
                                item.itemDescription.trim(),
                            ].join(' - '),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                          ),

                        if (productEdited) ...[
                          const SizedBox(
                            height:
                            6,
                          ),

                          _buildPendingBadge(
                            item.lineType == 2
                                ? 'By Product Qty Edited'
                                : 'Product Qty / Cost Allocation Edited',
                          ),
                        ],

                        if (productChange !=
                            null) ...[
                          const SizedBox(
                            height:
                            6,
                          ),

                          _buildPendingBadge(
                            'Product Change Pending (${productChange.length})',
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(
                height: 12,
              ),

              Divider(
                height:
                1,
                color:
                Colors.grey.shade200,
              ),

              const SizedBox(
                height: 12,
              ),

              // ==================================================
              // PLAN / ACTUAL
              // ==================================================

              Row(
                children: [
                  Expanded(
                    child:
                    _buildInfoItem(
                      title:
                      'Plan Qty',

                      value:
                      '${_formatNumber(item.planQty)} ${item.uom}',

                      icon:
                      Icons.assignment_outlined,
                    ),
                  ),

                  const SizedBox(
                    width: 10,
                  ),

                  Expanded(
                    child:
                    _buildInfoItem(
                      title: pendingActual == null ? 'Actual Qty' : 'Actual Qty (Pending)',

                      value: pendingActual == null
                          ? '${_formatNumber(item.actualQty)} ${item.uom}'
                          : '${_formatNumber(item.actualQty)} → ${_formatNumber(pendingActual)} ${item.uom}',

                      icon:
                      Icons.check_circle_outline,
                    ),
                  ),
                ],
              ),

              // Ingredients already show Item Code and Current Stock in the title.
              // Show stock for Products and By Products; cost only for Products.
              if (!isIngredient) ...[
                const SizedBox(
                  height: 10,
                ),

                // ==================================================
                // STOCK / ITEM CODE
                // ==================================================

                Row(
                  children: [
                    Expanded(
                      child:
                      _buildInfoItem(
                        title:
                        'Current Stock',

                        value:
                        '${_formatNumber(item.currentStock)} ${item.primaryUom}',

                        icon:
                        Icons.inventory_outlined,
                        warning: stockWarning,
                      ),
                    ),

                    if (item.lineType == 1) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildInfoItem(
                          title: 'Cost Allocation',
                          value: _formatNumber(item.costAlloc),
                          icon: Icons.account_balance_wallet_outlined,
                        ),
                      ),
                    ],
                  ],
                ),
              ],

              // ==================================================
              // PRODUCT CARD
              // Ingredient tap: Edit Qty
              // Product tap: Edit Plan Qty + Cost Allocation
              // ==================================================

              // ==================================================
              // UNDO PRODUCT CHANGE
              // ==================================================

              if (!readOnly && productChange != null) ...[
                const SizedBox(
                  height: 5,
                ),

                SizedBox(
                  width:
                  double.infinity,
                  child:
                  TextButton.icon(
                    onPressed: () {
                      _undoProductChange(
                        item.materialDetailId!,
                      );
                    },

                    icon:
                    const Icon(
                      Icons.undo,
                    ),

                    label:
                    const Text(
                      'Undo Product Change',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // PENDING PRODUCT CARD - edit and undo before Save
  // ============================================================
  Widget _buildPendingProductCard(PendingProduct item, {bool byProduct = false}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.orange.withOpacity(0.30)),
      ),
      child: Row(
        children: [
          const Icon(Icons.add_circle_outline, color: Colors.orange),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [item.itemCode, item.itemName]
                      .where((value) => value.trim().isNotEmpty)
                      .join(' - '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text('Plan Qty: ${_formatNumber(item.planQty)} ${item.uom}'),
                if (!byProduct)
                  Text('Cost Allocation: ${item.costAlloc.toStringAsFixed(4)}'),
              ],
            ),
          ),
          IconButton(
            tooltip: byProduct ? 'Edit pending By Product' : 'Edit pending product',
            onPressed: _isSubmitting
                ? null
                : () => _showAddProductSheet(
              editing: item,
              byProduct: byProduct,
            ),
            icon: const Icon(Icons.edit_outlined, color: _primaryColor),
          ),
          IconButton(
            tooltip: byProduct ? 'Remove pending By Product' : 'Remove pending product',
            onPressed: _isSubmitting
                ? null
                : () => _removePendingProduct(
              item.inventoryItemId,
              byProduct: byProduct,
            ),
            icon: const Icon(Icons.delete_outline, color: Colors.red),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PENDING INGREDIENT CARD
  // ============================================================

  Widget _buildPendingIngredientCard(
      PendingIngredient item,
      ) {
    return Container(
      padding:
      const EdgeInsets.all(
        12,
      ),

      decoration:
      BoxDecoration(
        color:
        Colors.orange.withOpacity(
          0.06,
        ),

        borderRadius:
        BorderRadius.circular(
          10,
        ),

        border:
        Border.all(
          color:
          Colors.orange.withOpacity(
            0.30,
          ),
        ),
      ),

      child:
      Row(
        children: [
          const Icon(
            Icons.add_circle_outline,
            color:
            Colors.orange,
          ),

          const SizedBox(
            width: 10,
          ),

          Expanded(
            child:
            Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  item.itemCode.isEmpty
                      ? 'Pending Ingredient'
                      : 'Item Code: ${item.itemCode}',
                  style:
                  const TextStyle(
                    fontWeight:
                    FontWeight.w700,
                  ),
                ),

                const SizedBox(
                  height: 3,
                ),

                Text(
                  'Plan Qty: ${_formatNumber(item.planQty)} ${item.uom}',
                ),
                Text(
                  'On-hand Stock: ${_formatItemStock(_findOrganizationItemById(item.inventoryItemId))}',
                ),
              ],
            ),
          ),

          IconButton(
            tooltip:
            'Remove',

            onPressed: () {
              _removePendingIngredient(
                item.inventoryItemId,
              );
            },

            icon:
            const Icon(
              Icons.delete_outline,
              color:
              Colors.red,
            ),
          ),
        ],
      ),
    );
  }

// ============================================================
// BOTTOM SAVE BAR
// ============================================================

// Widget _buildSaveBar() {
//   return SafeArea(
//     top:
//     false,
//
//     child:
//     Container(
//       padding:
//       const EdgeInsets.fromLTRB(
//         12,
//         8,
//         12,
//         10,
//       ),
//
//       decoration:
//       BoxDecoration(
//         color:
//         Colors.white,
//
//         boxShadow: [
//           BoxShadow(
//             color:
//             Colors.black.withOpacity(
//               0.10,
//             ),
//
//             blurRadius:
//             10,
//
//             offset:
//             const Offset(
//               0,
//               -2,
//             ),
//           ),
//         ],
//       ),
//
//       child:
//       Row(
//         children: [
//           // ==================================================
//           // DISCARD
//           // ==================================================
//
//           Expanded(
//             child:
//             SizedBox(
//               height:
//               48,
//               child:
//               OutlinedButton.icon(
//                 onPressed:
//                 _isSubmitting
//                     ? null
//                     : _discardAllChanges,
//
//                 icon:
//                 const Icon(
//                   Icons.delete_outline,
//                 ),
//
//                 label:
//                 const Text(
//                   'Discard',
//                 ),
//               ),
//             ),
//           ),
//
//           const SizedBox(
//             width: 10,
//           ),
//
//           // ==================================================
//           // SAVE
//           // ==================================================
//
//           Expanded(
//             flex:
//             2,
//             child:
//             SizedBox(
//               height:
//               48,
//
//               child:
//               ElevatedButton.icon(
//                 onPressed:
//                 _isSubmitting
//                     ? null
//                     : _submitChanges,
//
//                 style:
//                 _blueButtonStyle(),
//
//                 icon:
//                 _isSubmitting
//                     ? const SizedBox(
//                   width:
//                   18,
//                   height:
//                   18,
//                   child:
//                   CircularProgressIndicator(
//                     strokeWidth:
//                     2,
//                     color:
//                     Colors.white,
//                   ),
//                 )
//                     : const Icon(
//                   Icons.save_outlined,
//                   color:
//                   Colors.white,
//                 ),
//
//                 label:
//                 Text(
//                   _isSubmitting
//                       ? 'Saving...'
//                       : 'Save Changes ($_pendingChangeCount)',
//
//                   style:
//                   const TextStyle(
//                     color:
//                     Colors.white,
//                     fontWeight:
//                     FontWeight.w600,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }


}

// ============================================================================
// Inlined from opm_c_36_view_states.dart
// ============================================================================
extension _OpmC36StateViewExtension on _OpmC36BodyState {
  Widget _buildSaveBar() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          12,
          8,
          12,
          10,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            // ==================================================
            // DISCARD
            // ==================================================

            Expanded(
              child: SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  onPressed:
                  _isSubmitting ? null : _discardAllChanges,
                  icon: const Icon(
                    Icons.delete_outline,
                  ),
                  label: const Text(
                    'Discard',
                    maxLines: 1,
                    softWrap: false,
                  ),
                ),
              ),
            ),

            const SizedBox(
              width: 10,
            ),

            // ==================================================
            // SAVE
            // Only takes required width
            // ==================================================

            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed:
                _isSubmitting ? null : _submitChanges,
                style: _blueButtonStyle().copyWith(
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(
                      horizontal: 14,
                    ),
                  ),
                ),
                icon: _isSubmitting
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(
                  Icons.save_outlined,
                  color: Colors.white,
                  size: 20,
                ),
                label: Text(
                  _isSubmitting
                      ? 'Saving...'
                      : 'Save Changes ($_pendingChangeCount)',
                  maxLines: 1,
                  softWrap: false,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // INITIAL VIEW
  // ============================================================

  Widget _buildInitialView() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          keyboardDismissBehavior:
          ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 12,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight > 24
                  ? constraints.maxHeight - 24
                  : 0,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.manage_search,
                    size: 65,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Search Batch',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Select Organization and enter Batch No',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // ERROR VIEW
  // ============================================================

  Widget _buildErrorView() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          keyboardDismissBehavior:
          ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight > 48
                  ? constraints.maxHeight - 48
                  : 0,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 55,
                    color: Colors.red.shade400,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _errorMessage ?? 'Something went wrong',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton.icon(
                    style: _blueButtonStyle(),
                    onPressed: _loadBatchData,
                    icon: const Icon(
                      Icons.refresh,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'Retry',
                      style: TextStyle(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // INFO ITEM
  // ============================================================

  Widget _buildInfoItem({
    required String title,
    required String value,
    required IconData icon,
    bool warning = false,
  }) {
    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal:
        10,
        vertical:
        9,
      ),

      decoration:
      BoxDecoration(
        color: warning
            ? Colors.yellow.shade200
            : Colors.grey.shade50,

        borderRadius:
        BorderRadius.circular(
          8,
        ),

        border:
        Border.all(
          color: warning
              ? Colors.amber.shade600
              : Colors.grey.shade200,
        ),
      ),

      child:
      Row(
        children: [
          Icon(
            icon,
            size:
            17,
            color: warning
                ? Colors.amber.shade900
                : Colors.grey.shade600,
          ),

          const SizedBox(
            width:
            7,
          ),

          Expanded(
            child:
            Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style:
                  TextStyle(
                    fontSize:
                    10,
                    color: warning
                        ? Colors.amber.shade900
                        : Colors.grey.shade600,
                  ),
                ),

                const SizedBox(
                  height:
                  2,
                ),

                Text(
                  value,
                  maxLines:
                  1,
                  overflow:
                  TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: warning ? Colors.amber.shade900 : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SMALL TEXT
  // ============================================================

  Widget _buildSmallText({
    required String title,
    required String value,
  }) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style:
          TextStyle(
            fontSize:
            10,
            color:
            Colors.grey.shade500,
          ),
        ),

        const SizedBox(
          height:
          3,
        ),

        Text(
          value,
          style:
          TextStyle(
            fontSize:
            11,
            color:
            Colors.grey.shade700,
            fontWeight:
            FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // PENDING BADGE
  // ============================================================

  Widget _buildPendingBadge(
      String text,
      ) {
    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal:
        7,
        vertical:
        3,
      ),

      decoration:
      BoxDecoration(
        color:
        _primaryColor.withOpacity(
          0.08,
        ),

        borderRadius:
        BorderRadius.circular(
          20,
        ),
      ),

      child:
      Text(
        text,

        style:
        const TextStyle(
          fontSize:
          10,
          fontWeight:
          FontWeight.w600,
          color:
          _primaryColor,
        ),
      ),
    );
  }

}

// ============================================================================
// Inlined from opm_c_36_models.dart
// ============================================================================
// =============================================================
// ORGANIZATION OPTION MODEL
// =============================================================

class _OrganizationOption {
  final int organizationId;
  final String organizationCode;
  final String organizationName;

  const _OrganizationOption({
    required this.organizationId,
    required this.organizationCode,
    required this.organizationName,
  });

  String get label {
    final String code = organizationCode.trim();
    final String name = organizationName.trim();

    if (code.isNotEmpty && name.isNotEmpty) {
      return '$code - $name';
    }

    if (name.isNotEmpty) {
      return name;
    }

    if (code.isNotEmpty) {
      return code;
    }

    return organizationId.toString();
  }
}

// =============================================================
// ORGANIZATION-WISE ITEM OPTION MODEL
// =============================================================

class _OrgItemOption {
  final int inventoryItemId;
  final String itemCode;
  final String itemName;
  final String uom;
  final num? onHandStock;

  const _OrgItemOption({
    required this.inventoryItemId,
    required this.itemCode,
    required this.itemName,
    required this.uom,
    this.onHandStock,
  });

  String get label {
    final String code = itemCode.trim();
    final String name = itemName.trim();

    if (code.isNotEmpty && name.isNotEmpty) {
      return '$code - $name';
    }

    if (name.isNotEmpty) {
      return name;
    }

    if (code.isNotEmpty) {
      return code;
    }

    return inventoryItemId.toString();
  }
}

// =============================================================
// BATCH MATERIAL MODEL
// =============================================================

class BatchMaterial {
  final int? materialDetailId;
  final int? lineNo;
  final int? lineType;

  final String materialType;

  final int? inventoryItemId;

  final String itemCode;
  final String itemDescription;

  final num planQty;
  final num actualQty;
  final bool hasValidActualQty;

  final String uom;
  final String primaryUom;

  final num currentStock;
  final bool hasValidCurrentStock;
  final num costAlloc;

  final int? releaseType;

  final String? yieldType;

  final String contributeYield;
  final String contributeStepQty;

  const BatchMaterial({
    required this.materialDetailId,
    required this.lineNo,
    required this.lineType,
    required this.materialType,
    required this.inventoryItemId,
    required this.itemCode,
    required this.itemDescription,
    required this.planQty,
    required this.actualQty,
    this.hasValidActualQty = true,
    required this.uom,
    required this.primaryUom,
    required this.currentStock,
    this.hasValidCurrentStock = true,
    required this.costAlloc,
    required this.releaseType,
    required this.yieldType,
    required this.contributeYield,
    required this.contributeStepQty,
  });

  factory BatchMaterial.fromJson(
      Map<String, dynamic> json,
      ) {
    final rawActual = json['actual_qty'];
    final parsedActual = rawActual is num
        ? rawActual : num.tryParse(rawActual?.toString().trim() ?? '');
    final rawStock = json['current_stock'];
    final parsedStock = rawStock is num
        ? rawStock
        : num.tryParse(rawStock?.toString().trim() ?? '');
    return BatchMaterial(
      materialDetailId:
      _parseInt(
        json['material_detail_id'],
      ),

      lineNo:
      _parseInt(
        json['line_no'],
      ),

      lineType:
      _parseInt(
        json['line_type'],
      ),

      materialType:
      json['material_type']
          ?.toString() ??
          '',

      inventoryItemId:
      _parseInt(
        json['inventory_item_id'],
      ),

      itemCode:
      json['item_code']
          ?.toString() ??
          '',

      itemDescription:
      json['item_description']
          ?.toString() ??
          '',

      planQty:
      _parseNum(
        json['plan_qty'],
      ),

      actualQty: parsedActual != null && parsedActual.isFinite ? parsedActual : 0,
      hasValidActualQty: parsedActual != null && parsedActual.isFinite,

      uom:
      json['uom']
          ?.toString() ??
          '',

      primaryUom:
      json['primary_uom']
          ?.toString() ??
          '',

      currentStock: parsedStock != null && parsedStock.isFinite ? parsedStock : 0,
      hasValidCurrentStock: parsedStock != null && parsedStock.isFinite,

      costAlloc:
      _parseNum(
        json['cost_alloc'],
      ),

      releaseType:
      _parseInt(
        json['release_type'],
      ),

      yieldType:
      json['yield_type']
          ?.toString(),

      contributeYield:
      json['contribute_yield']
          ?.toString() ??
          '',

      contributeStepQty:
      json['contribute_step_qty']
          ?.toString() ??
          '',
    );
  }

  BatchMaterial copyWith({
    num? planQty,
    num? costAlloc,
  }) {
    return BatchMaterial(
      materialDetailId:
      materialDetailId,

      lineNo:
      lineNo,

      lineType:
      lineType,

      materialType:
      materialType,

      inventoryItemId:
      inventoryItemId,

      itemCode:
      itemCode,

      itemDescription:
      itemDescription,

      planQty:
      planQty ?? this.planQty,

      actualQty: actualQty,
      hasValidActualQty: hasValidActualQty,

      uom:
      uom,

      primaryUom:
      primaryUom,

      currentStock:
      currentStock,
      hasValidCurrentStock: hasValidCurrentStock,

      costAlloc:
      costAlloc ?? this.costAlloc,

      releaseType:
      releaseType,

      yieldType:
      yieldType,

      contributeYield:
      contributeYield,

      contributeStepQty:
      contributeStepQty,
    );
  }

  static int? _parseInt(
      dynamic value,
      ) {
    if (value == null) {
      return null;
    }

    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
      value.toString(),
    );
  }

  static num _parseNum(
      dynamic value,
      ) {
    if (value == null) {
      return 0;
    }

    if (value is num) {
      return value;
    }

    return num.tryParse(
      value.toString(),
    ) ??
        0;
  }
}

// =============================================================
// PENDING INGREDIENT MODEL
// =============================================================

class PendingIngredient {
  final int inventoryItemId;
  final num planQty;
  final String uom;
  final String itemCode;

  const PendingIngredient({
    required this.inventoryItemId,
    required this.planQty,
    required this.uom,
    this.itemCode = '',
  });
}

// =============================================================
// NEW PRODUCT DRAFT - saved only when batch_update POST succeeds
// =============================================================
class PendingProduct {
  final int inventoryItemId;
  final num planQty;
  final String uom;
  final double costAlloc;
  final String itemCode;
  final String itemName;

  const PendingProduct({
    required this.inventoryItemId,
    required this.planQty,
    required this.uom,
    required this.costAlloc,
    this.itemCode = '',
    this.itemName = '',
  });
}

// =============================================================
// PRODUCT REPLACEMENT MODEL
// =============================================================

class ProductReplacement {
  final int inventoryItemId;
  final num planQty;
  final double costAlloc;

  const ProductReplacement({
    required this.inventoryItemId,
    required this.planQty,
    required this.costAlloc,
  });

  Map<String, dynamic> toJson() {
    return {
      'inventory_item_id':
      inventoryItemId,

      'plan_qty':
      planQty,

      'cost_alloc':
      costAlloc,
    };
  }
}

// =============================================================
// PRODUCT CHANGE CONTROLLERS
// =============================================================

class _ProductDraftControllers {
  _ProductDraftControllers({
    String inventoryItemId = '',
    String planQty = '',
    String costAlloc = '',
  })  : inventoryItemId =
  TextEditingController(
    text:
    inventoryItemId,
  ),
        planQty =
        TextEditingController(
          text:
          planQty,
        ),
        costAlloc =
        TextEditingController(
          text:
          costAlloc,
        );

  final TextEditingController
  inventoryItemId;

  final TextEditingController
  planQty;

  final TextEditingController
  costAlloc;
}
