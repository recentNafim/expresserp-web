// import 'dart:convert';
// import 'dart:developer';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
//
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/config/app_config.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
//
// part 'opm_c_36_core.dart';
// part 'opm_c_36_data.dart';
// part 'opm_c_36_pickers.dart';
// part 'opm_c_36_batch_actions.dart';
// part 'opm_c_36_ingredient_actions.dart';
// part 'opm_c_36_product_actions.dart';
// part 'opm_c_36_submit_actions.dart';
// part 'opm_c_36_view_shell.dart';
// part 'opm_c_36_view_ingredients.dart';
// part 'opm_c_36_view_products.dart';
// part 'opm_c_36_view_cards.dart';
// part 'opm_c_36_view_states.dart';
// part 'opm_c_36_models.dart';
//
// const Color _primaryColor = Color(0xFF0D5CBD);
//
// class OpmC36Screen extends StatelessWidget {
//   const OpmC36Screen({
//     super.key,
//     required this.fromName,
//   });
//
//   static const String routeName = "OPM-C-36-SCREEN";
//   static const String routePath = "/OPM-C-36-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return _OpmC36Body(
//       fromName: fromName,
//     );
//   }
// }
//
// class _OpmC36Body extends StatefulWidget {
//   const _OpmC36Body({
//     required this.fromName,
//   });
//
//   final String fromName;
//
//   @override
//   State<_OpmC36Body> createState() => _OpmC36BodyState();
// }
//
// class _OpmC36BodyState extends State<_OpmC36Body> {
//   late final AppConfig _config;
//   late final String _baseUrl;
//
//   Uri _u(String path, {Map<String, dynamic>? query}) {
//     final safePath = path.startsWith('/') ? path : '/$path';
//     final uri = Uri.parse("$_baseUrl$safePath");
//
//     log('BASE URL: $_baseUrl');
//     log('REQUEST URI: $uri');
//
//     if (query == null) {
//       return uri;
//     }
//
//     return uri.replace(
//       queryParameters: query.map(
//             (key, value) => MapEntry(key, value.toString()),
//       ),
//     );
//   }
//
//   // ============================================================
//   // SEARCH CONTROLLERS
//   // ============================================================
//
//   final TextEditingController _organizationController =
//   TextEditingController();
//
//   final TextEditingController _batchNoController =
//   TextEditingController();
//
//   final TextEditingController _ingredientSearchController =
//   TextEditingController();
//
//   final TextEditingController _productSearchController =
//   TextEditingController();
//
//   // ============================================================
//   // ORGANIZATION + ORGANIZATION-WISE ITEM STATE
//   // ============================================================
//
//   List<_OrganizationOption> _organizationList = [];
//   _OrganizationOption? _selectedOrganization;
//   bool _isLoadingOrganizations = false;
//   String? _organizationError;
//
//   List<_OrgItemOption> _organizationItems = [];
//   bool _isLoadingItems = false;
//   String? _itemError;
//   int? _itemsForOrganizationId;
//
//   // ============================================================
//   // PENDING BATCH STATE
//   // ============================================================
//
//   List<String> _pendingBatchList = [];
//   bool _isLoadingPendingBatches = false;
//   String? _pendingBatchError;
//   int? _batchesForOrganizationId;
//
//   // ============================================================
//   // STATE
//   // ============================================================
//
//   bool _isLoading = false;
//   bool _isSubmitting = false;
//
//   String? _errorMessage;
//
//   Map<String, dynamic>? _batchData;
//
//   List<BatchMaterial> _ingredients = [];
//   List<BatchMaterial> _products = [];
//
//   // ============================================================
//   // PENDING ACTIONS
//   // ============================================================
//
//   final List<Map<String, dynamic>> _pendingActions = [];
//
//   final Map<int, PendingIngredient> _pendingAddedIngredients = {};
//
//   final Map<int, List<ProductReplacement>> _pendingProductChanges = {};
//
//   String _userName = '';
//
//   bool get _hasBatchData => _batchData != null;
//
//   bool get _hasPendingChanges => _pendingActions.isNotEmpty;
//
//   int get _pendingChangeCount => _pendingActions.length;
//
//   // ============================================================
//   // INIT
//   // ============================================================
//
//   @override
//   void initState() {
//     super.initState();
//
//     try {
//       _config = getService<AppConfig>();
//     } catch (_) {
//       _config = AppConfigImplRfl.instance;
//     }
//
//     _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');
//     log('OPM-C-36 FINAL BASE URL FROM CONFIG: $_baseUrl');
//
//     _userName = _getLoggedUserId();
//
//     log('OPM-C-36 Logged User: $_userName');
//
//     WidgetsBinding.instance.addPostFrameCallback(
//           (_) {
//         if (mounted) {
//           _fetchOrganizationList();
//         }
//       },
//     );
//   }
//
//   @override
//   void dispose() {
//     _organizationController.dispose();
//     _batchNoController.dispose();
//     _ingredientSearchController.dispose();
//     _productSearchController.dispose();
//
//     super.dispose();
//   }
//
//
//   // ============================================================
//   // BUILD
//   // ============================================================
//
//   @override
//   Widget build(BuildContext context) {
//     return DefaultTabController(
//       length: 2,
//       child: Scaffold(
//         resizeToAvoidBottomInset:
//         true,
//
//         appBar:
//         CommonAppBar(
//           appBartitle:
//           "opm36${widget.fromName}",
//         ),
//
//         body:
//         SafeArea(
//           child:
//           Column(
//             children: [
//               // ================================================
//               // SEARCH
//               // ================================================
//
//               _buildSearchSection(),
//
//               if (_isLoading)
//                 const LinearProgressIndicator(),
//
//               // ================================================
//               // TABS
//               // ================================================
//
//               if (_hasBatchData)
//                 _buildTabBar(),
//
//               // ================================================
//               // LIST
//               // ================================================
//
//               Expanded(
//                 child:
//                 _buildBody(),
//               ),
//             ],
//           ),
//         ),
//
//         // ======================================================
//         // SAVE / DISCARD BAR
//         // ======================================================
//
//         bottomNavigationBar:
//         _hasPendingChanges
//             ? _buildSaveBar()
//             : null,
//       ),
//     );
//   }
// }



import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

part 'opm_c_36_core.dart';
part 'opm_c_36_data.dart';
part 'opm_c_36_pickers.dart';
part 'opm_c_36_batch_actions.dart';
part 'opm_c_36_ingredient_actions.dart';
part 'opm_c_36_product_actions.dart';
part 'opm_c_36_submit_actions.dart';
part 'opm_c_36_view_shell.dart';
part 'opm_c_36_view_ingredients.dart';
part 'opm_c_36_view_products.dart';
part 'opm_c_36_view_cards.dart';
part 'opm_c_36_view_states.dart';
part 'opm_c_36_models.dart';

const Color _primaryColor = Color(0xFF0D5CBD);

class OpmC36Screen extends StatelessWidget {
  const OpmC36Screen({
    super.key,
    required this.fromName,
  });

  static const String routeName = "OPM-C-36-SCREEN";
  static const String routePath = "/OPM-C-36-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return _OpmC36Body(
      fromName: fromName,
    );
  }
}

class _OpmC36Body extends StatefulWidget {
  const _OpmC36Body({
    required this.fromName,
  });

  final String fromName;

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

  List<BatchMaterial> _ingredients = [];
  List<BatchMaterial> _products = [];

  // ============================================================
  // PENDING ACTIONS
  // ============================================================

  final List<Map<String, dynamic>> _pendingActions = [];

  final Map<int, PendingIngredient> _pendingAddedIngredients = {};

  final Map<int, List<ProductReplacement>> _pendingProductChanges = {};

  String _userName = '';

  bool get _hasBatchData => _batchData != null;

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

    super.dispose();
  }


  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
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
