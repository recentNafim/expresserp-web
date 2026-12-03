import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:go_router/go_router.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_9_screen/bloc/batch_comp_action_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_9_screen/opm_c_9_screen.dart';
import 'package:pran_rfl_erp/app_data/models/locator_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/prod_basic_data_response.dart';
import 'package:pran_rfl_erp/app_data/models/prod_batch_data_response.dart';
import 'package:pran_rfl_erp/app_data/models/sub_inv_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_drop_down_button_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/enums.dart';
import 'package:pran_rfl_erp/core/utils/text_input_formatters.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/locator_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/prod_batch_data_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/sub_inv_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/user_qr_print_bloc.dart';

import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_2_screen/bloc/user_basic_data_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_49_screen/user_qr_save_no_lot_bloc.dart';
import 'package:pran_rfl_erp/presentations/print_qr_screen/print_qr_screen.dart';

// All OPM-C-49 endpoints (including MATERIAL) use the active AppConfig.
// If the DI container is unavailable, follow the existing RFL fallback.

String _opmC49BaseUrl() {
  try {
    return getService<AppConfig>().baseUrl.replaceFirst(RegExp(r'/+$'), '');
  } catch (_) {
    return AppConfigImplRfl.instance.baseUrl
        .replaceFirst(RegExp(r'/+$'), '');
  }
}



// A product is now a concrete row from the selected batch's prod_batch_data.
// The Batch API returns one UserBatch per product, all sharing a batch_id.
class _Opm49BatchProduct {
  final UserBatch row;

  // Saved Byproduct lines use the same production form as Product lines.
  final Map<String, dynamic>? byProductMaterial;
  bool get isByProduct => byProductMaterial != null;

  const _Opm49BatchProduct(this.row, {this.byProductMaterial});

  String get itemCode => row.itemCode?.trim() ?? '';
  String get itemDescription => row.itemName?.trim() ?? '';
  int? _materialIdFor(List<String> keys) {
    final material = byProductMaterial;
    if (material == null) return null;
    for (final entry in material.entries) {
      final key = entry.key.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toLowerCase();
      if (!keys.contains(key)) continue;
      final value = entry.value;
      final id = value is num ? value.toInt() : int.tryParse(value?.toString() ?? '');
      if (id != null && id > 0) return id;
    }
    return null;
  }

  int? get inventoryItemId =>
      _materialIdFor(const ['inventoryitemid']) ?? row.inventoryItemId;
  int? get materialDetailId =>
      _materialIdFor(const ['materialdetailid']) ?? row.materialDetailId;
  num get previouslyProducedQty => row.totalQty ?? 0;
  num get originalQty => row.originalQty ?? 0;
  String get shiftName => row.shiftName ?? '';

  String get label {
    final parts = [itemCode, itemDescription]
        .where((part) => part.isNotEmpty);
    return parts.isEmpty ? '-' : parts.join(' - ');
  }
}

// Only the batch number appears in the search popup and selected field.
// Product/quantity details remain sourced from real UserBatch model rows.

// Product changes use the same pending-action contract as OPM-C-36.
// These draft rows are NOT production rows until the Batch Update API confirms Save.
// Production inputs are staged per individual batch product before Save All.
// The existing backend accepts one UserQrSaveWithTrnNoLot event per product.
class _Opm49ProductionEntry {
  final String productKey;
  final int inventoryItemId;
  final int batchId;
  final String goodQty;
  final String badQty;
  final String totalQty;
  final String shiftName;
  final num hr;
  final String machineName;
  final String subInventoryCode;
  final int locatorId;
  final String locatorName;

  const _Opm49ProductionEntry({
    required this.productKey,
    required this.inventoryItemId,
    required this.batchId,
    required this.goodQty,
    required this.badQty,
    required this.totalQty,
    required this.shiftName,
    required this.hr,
    required this.machineName,
    required this.subInventoryCode,
    required this.locatorId,
    required this.locatorName,
  });

}

class _Opm49OrgProductItem {
  final int inventoryItemId;
  final String itemCode;
  final String itemName;
  final String uom;

  const _Opm49OrgProductItem({
    required this.inventoryItemId,
    required this.itemCode,
    required this.itemName,
    required this.uom,
  });

  String get label => [itemCode, itemName]
      .where((part) => part.trim().isNotEmpty).join(' - ');
}

// Ingredient additions are staged independently of product cost allocation.
class _Opm49AddedIngredient {
  final _Opm49OrgProductItem item;
  final num planQty;

  const _Opm49AddedIngredient({required this.item, required this.planQty});
}

class _Opm49AddedProduct {
  final _Opm49OrgProductItem item;
  final num planQty;
  final double costAlloc;

  const _Opm49AddedProduct({
    required this.item,
    required this.planQty,
    required this.costAlloc,
  });
}

class _BatchNumberOption {
  final String number;

  const _BatchNumberOption(this.number);

  @override
  String toString() => number;

  @override
  bool operator ==(Object other) =>
      other is _BatchNumberOption && other.number == number;

  @override
  int get hashCode => number.hashCode;
}

class ShiftDataResponse {
  final int? statusCode;
  final String? message;
  final List<ShiftData> shiftData;

  const ShiftDataResponse({
    this.statusCode,
    this.message,
    this.shiftData = const <ShiftData>[],
  });

  factory ShiftDataResponse.fromJson(String source) {
    final dynamic decoded = jsonDecode(source);

    if (decoded is! Map) {
      throw const FormatException('Invalid shift API response');
    }

    return ShiftDataResponse.fromMap(
      Map<String, dynamic>.from(decoded),
    );
  }

  factory ShiftDataResponse.fromMap(Map<String, dynamic> json) {
    final dynamic rawStatusCode = json['status_code'];
    final dynamic rawShiftData = json['shift_data'];

    final List<ShiftData> shifts = <ShiftData>[];

    if (rawShiftData is List) {
      for (final dynamic item in rawShiftData) {
        if (item is Map) {
          shifts.add(
            ShiftData.fromMap(
              Map<String, dynamic>.from(item),
            ),
          );
        }
      }
    }

    return ShiftDataResponse(
      statusCode: rawStatusCode is int
          ? rawStatusCode
          : int.tryParse(rawStatusCode?.toString() ?? ''),
      message: json['message']?.toString(),
      shiftData: shifts,
    );
  }
}

class ShiftData {
  final String? shiftName;


  final String? fromShift;
  final String? toShift;

  final String? shiftDesc;
  final int totalShiftHr;

  const ShiftData({
    this.shiftName,
    this.fromShift,
    this.toShift,
    this.shiftDesc,
    this.totalShiftHr = 0,
  });

  factory ShiftData.fromMap(Map<String, dynamic> json) {
    final dynamic rawTotalShiftHr = json['TOTAL_SHIFT_HR'];

    return ShiftData(
      shiftName: json['SHIFT_NAME']?.toString(),
      fromShift: json['FROM_SHIFT']?.toString(),
      // Cat-E may not have TO_SHIFT; null is valid.
      toShift: json['TO_SHIFT']?.toString(),
      shiftDesc: json['SHIFT_DESC']?.toString(),
      totalShiftHr: rawTotalShiftHr is int
          ? rawTotalShiftHr
          : int.tryParse(rawTotalShiftHr?.toString() ?? '') ?? 0,
    );
  }

  @override
  String toString() => shiftName ?? '';
}

@immutable
sealed class ShiftDataEvent {}

final class GetShiftData extends ShiftDataEvent {
  GetShiftData();
}

final class ResetShiftData extends ShiftDataEvent {
  ResetShiftData();
}

@immutable
sealed class ShiftDataState {}

final class ShiftDataInitial extends ShiftDataState {}

final class ShiftDataLoading extends ShiftDataState {}

final class ShiftDataSuccess extends ShiftDataState {
  final List<ShiftData> shiftList;

  ShiftDataSuccess({required this.shiftList});
}

final class ShiftDataError extends ShiftDataState {
  final Object error;

  ShiftDataError({required this.error});
}

class ShiftDataBloc extends Bloc<ShiftDataEvent, ShiftDataState> {
  static String get _shiftApiUrl =>
      '${_opmC49BaseUrl()}/ords/rpro/batch/batchShift';

  ShiftDataBloc() : super(ShiftDataInitial()) {
    on<GetShiftData>(_onGetShiftData);
    on<ResetShiftData>(_onResetShiftData);
  }

  Future<void> _onGetShiftData(
      GetShiftData event,
      Emitter<ShiftDataState> emit,
      ) async {
    emit(ShiftDataLoading());

    try {
      debugPrint('==========================================');
      debugPrint('SHIFT API REQUEST');
      debugPrint('POST $_shiftApiUrl');
      debugPrint('==========================================');

      final http.Response response = await http
          .post(
        Uri.parse(_shiftApiUrl),
        headers: const <String, String>{
          'Accept': 'application/json',
        },
      )
          .timeout(const Duration(seconds: 30));

      debugPrint('SHIFT HTTP STATUS: ${response.statusCode}');
      debugPrint('SHIFT API BODY: ${response.body}');

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          'Shift API HTTP ${response.statusCode}: '
              '${response.reasonPhrase ?? 'Request failed'}',
        );
      }

      final ShiftDataResponse decoded =
      ShiftDataResponse.fromJson(response.body);

      if (decoded.statusCode != 200) {
        throw Exception(
          decoded.message ?? 'Shift API returned an unsuccessful status',
        );
      }

      if (decoded.shiftData.isEmpty) {
        throw Exception('Shift list is empty');
      }

      debugPrint('TOTAL SHIFT FOUND: ${decoded.shiftData.length}');

      for (final ShiftData shift in decoded.shiftData) {
        debugPrint(
          'SHIFT => ${shift.shiftName} | '
              'FROM=${shift.fromShift} | '
              'TO=${shift.toShift} | '
              'DESC=${shift.shiftDesc}',
        );
      }

      emit(
        ShiftDataSuccess(
          shiftList: List<ShiftData>.unmodifiable(decoded.shiftData),
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('SHIFT API ERROR: $e');
      debugPrint('$stackTrace');
      emit(ShiftDataError(error: e));
    }
  }

  Future<void> _onResetShiftData(
      ResetShiftData event,
      Emitter<ShiftDataState> emit,
      ) async {
    emit(ShiftDataInitial());
  }
}

class OpmC49Screen extends StatelessWidget {
  const OpmC49Screen({
    super.key,
    required this.fromName,
    this.initialOrganizationId,
    this.initialOrganizationCode,
    this.initialBatchNo,
  });

  static const String routeName = "OPM-C-49-SCREEN";
  static const String routePath = "/OPM-C-49-SCREEN";

  final String fromName;

  // Optional navigation handoff; existing Dashboard calls stay unchanged.
  final int? initialOrganizationId;
  final String? initialOrganizationCode;
  final String? initialBatchNo;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => UserBasicDataBloc(getService())),
        BlocProvider(create: (context) => ProdBatchDataBloc(getService())),
        BlocProvider(create: (context) => UserQrSaveBloc(getService())),
        BlocProvider(create: (context) => UserQrPrintBloc(getService())),
        BlocProvider(create: (context) => SubInvListBloc(getService())),
        BlocProvider(create: (context) => LocatorListBloc(getService())),
        BlocProvider(create: (context) => ShiftDataBloc()),
        BlocProvider(create: (context) => BatchCompActBloc(getService())),
        BlocProvider(create: (context) => VariableStateHandlerCubit<UserOrg>()),
        BlocProvider(create: (context) => VariableStateHandlerCubit<PendingJo>()),
        BlocProvider(create: (context) => VariableStateHandlerCubit<UserMachine>()),
        BlocProvider(create: (context) => VariableStateHandlerCubit<UserBatch>()),
        BlocProvider(create: (context) => VariableStateHandlerCubit<ShiftData>()),
      ],
      child: OpmC49ScreenBody(
        fromName: fromName,
        initialOrganizationId: initialOrganizationId,
        initialOrganizationCode: initialOrganizationCode,
        initialBatchNo: initialBatchNo,
      ),
    );
  }
}

class OpmC49ScreenBody extends StatefulWidget {
  const OpmC49ScreenBody({
    super.key,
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
  State<OpmC49ScreenBody> createState() => _OpmC49ScreenBodyState();
}

class _OpmC49ScreenBodyState extends State<OpmC49ScreenBody>
    with SingleTickerProviderStateMixin {
  late final TabController _materialTabController;
  int _materialTabIndex = 0;
  List<Map<String, dynamic>> _batchByProducts = [];
  List<_Opm49BatchProduct> _batchByProductProductionRows = [];
  List<_Opm49BatchProduct> get _allProductionRows => [
    ..._batchProducts, ..._batchByProductProductionRows,
  ];

  // The current save event identifies a line by batch + item, not line type
  // or material_detail_id. Do not submit an ambiguous repeated output item.
  bool _hasAmbiguousOutputItem(_Opm49BatchProduct item) {
    final matches = _allProductionRows.where((p) =>
    p.inventoryItemId == item.inventoryItemId && p.row.batchId == item.row.batchId);
    return matches.length > 1 && matches.any((p) => p.isByProduct);
  }
  String? _batchByProductsError;
  bool _byProductMaterialLoaded = false;
  String _byProductQuery = '';
  final TextEditingController _byProductSearchController = TextEditingController();
  // Draft IDs are independent of item IDs so repeated Byproduct items can be staged.
  final Map<int, _Opm49AddedProduct> _pendingAddedBatchByProducts = {};
  int _nextByProductDraftId = 0;
  final Map<int, num> _pendingEditedBatchByProducts = {};

  // Parent page scrolls when QR history reaches its top/bottom edge.
  final ScrollController _pageScrollController = ScrollController();

  // Products are retrieved for the selected batch from
  // GET /ords/rpro/batch/batch_update?ptype=PRODUCTION.
  final TextEditingController _batchProductSearchController = TextEditingController();
  String _batchProductQuery = '';
  List<_Opm49BatchProduct> _batchProducts = <_Opm49BatchProduct>[];
  String? _batchProductsError;

  // Display-only metadata for product selection cards. The PRODUCTION endpoint
  // provides quantities but not stock, UOM, or cost allocation. Read these
  // from the existing MATERIAL endpoint without affecting selection or saving.
  Map<String, Map<String, dynamic>> _batchProductMaterialDetails =
  <String, Map<String, dynamic>>{};
  int _batchProductMaterialRequestId = 0;
  bool _loadingBatchProductMaterialDetails = false;

  // Only the selected batch's INGREDIENT rows (line_type = -1).
  // Kept separate from product metadata. The edit sheet requests fresh
  // stock and status when opened, and Save validates again.
  List<Map<String, dynamic>>? _batchIngredientsCache;


  // OPM-C-36 compatible Product and Ingredient staging. Save Changes
  // is separate from Save Production and uses POST batch_update.
  final List<Map<String, dynamic>> _pendingBatchProductActions = [];
  final Map<int, _Opm49AddedProduct> _pendingAddedBatchProducts = {};
  final Map<int, _Opm49AddedIngredient> _pendingAddedBatchIngredients = {};
  final Map<int, Map<String, num>> _pendingEditedBatchProducts = {};
  List<_Opm49OrgProductItem> _organizationProductItems = [];
  int? _organizationProductItemsOrgId;
  // RAM-only cache for the selected organization. Share in-flight requests.
  int _organizationItemGeneration = 0;
  Future<bool>? _organizationItemsInFlight;
  bool _savingBatchProductChanges = false;
  String? _organizationProductItemsError;
  int? _materialBatchStatus;
  bool _preserveProductionFormOnProductRefresh = false;

  bool get _hasPendingBatchProductChanges =>
      _pendingBatchProductActions.isNotEmpty;

  bool get _canModifyBatchProducts =>
      !_isSavingProduction && !_savingBatchProductChanges &&
          !_hasPartialOrUncertainSubmission &&
          _submittedProductionProductKeys.isEmpty;

  // Same PENDING_BATCH endpoint used in OPM-C-36 for Batch No dropdown.
  List<String> _pendingBatchNumbers = <String>[];
  String? _selectedPendingBatchNo;
  bool _isLoadingPendingBatches = false;
  String? _pendingBatchError;
  String? _pendingProductError;
  int? _pendingForOrganizationId;
  int _pendingBatchRequestId = 0;

  // Batch No comes from PENDING_BATCH; product rows from PRODUCTION.
  // Never use WIP prodBatchData as the source for selected-batch products.
  List<UserBatch> _resolvedPendingProductRows = <UserBatch>[];
  int _pendingProductRequestId = 0;
  String? _pendingDetailAttemptKey;
  bool _isLoadingPendingProductDetails = false;

  static const bool _showProductSearch = false; // Re-enable when needed.

  // Staged entries are keyed by actual batch/product identifiers, not by
  // the currently selected dropdown state. A saved product is never retried.
  final Map<String, _Opm49ProductionEntry> _productionEntries = {};
  // In-memory submission protection only; discarded with this screen state.
  final Set<String> _submittedProductionProductKeys = <String>{};
  _Opm49ProductionEntry? _stagedSelectionToRestore;
  String _stagedSelectionRestorePhase = '';
  String? _stagedShiftNameToRestore;
  String _bulkSubmissionProgress = '';
  bool _productionSubmissionInterrupted = false;
  bool get _hasPartialOrUncertainSubmission =>
      _productionSubmissionInterrupted ||
          _uncertainProductionProductKey != null;

  bool _guardIncompleteProductionSwitch() {
    if (!_hasPartialOrUncertainSubmission) return false;
    _showMessage('This batch has submitted or unconfirmed Products. '
        'Finish the remaining Products or check History before changing '
        'Organization/Batch to avoid duplicate submission.');
    return true;
  }


  void _cancelStagedSelectionRestoration() {
    _stagedSelectionToRestore = null;
    _stagedSelectionRestorePhase = '';
  }

  bool _entryMatchesProduct(_Opm49ProductionEntry entry,
      _Opm49BatchProduct product) =>
      entry.productKey == _singleProductionKey(product) &&
          entry.inventoryItemId == product.inventoryItemId &&
          entry.batchId == product.row.batchId;

  void _tryRestoreStagedSubInventory(SubInvListState state) {
    final entry = _stagedSelectionToRestore;
    final product = _selectedBatchProduct;
    if (!mounted || entry == null ||
        product == null || !_entryMatchesProduct(entry, product) ||
        _stagedSelectionRestorePhase != 'subinventory' ||
        !state.isSuccess || state.isLoading) return;
    final orgId = context.read<VariableStateHandlerCubit<UserOrg>>()
        .state?.organizationId;
    if (orgId == null) return;
    for (final option in state.subInvList) {
      if (option.secondaryInventory == entry.subInventoryCode &&
          (option.inventoryItemId == null ||
              option.inventoryItemId == entry.inventoryItemId) &&
          (option.organizationId == null || option.organizationId == orgId)) {
        _stagedSelectionRestorePhase = 'locator';
        context.read<SubInvListBloc>().add(
            SubInvListSelect(selectedValue: option));
        context.read<LocatorListBloc>().add(LocatorListGet(
          orgId: orgId,
          itemId: entry.inventoryItemId,
          subInvCode: entry.subInventoryCode,
        ));
        return;
      }
    }
    // Don't silently substitute another Sub Inventory if master data changed.
    _cancelStagedSelectionRestoration();
  }

  void _tryRestoreStagedLocator(LocatorListState state) {
    final entry = _stagedSelectionToRestore;
    final product = _selectedBatchProduct;
    if (!mounted || entry == null ||
        product == null || !_entryMatchesProduct(entry, product) ||
        _stagedSelectionRestorePhase != 'locator' ||
        !state.isSuccess || state.isLoading) return;
    for (final option in state.locatorList) {
      if (option.subinventoryCode == entry.subInventoryCode &&
          option.secondaryLocator == entry.locatorId &&
          option.fullLocator == entry.locatorName) {
        context.read<LocatorListBloc>().add(
            LocatorListSelect(selectedValue: option));
        _cancelStagedSelectionRestoration();
        return;
      }
    }
    // The selected locator is no longer valid; require a fresh user choice.
    _cancelStagedSelectionRestoration();
  }

  void _tryRestoreShift(ShiftDataState state) {
    if (state is ShiftDataSuccess && _stagedShiftNameToRestore != null) {
      final wantedStaged = _stagedShiftNameToRestore!.trim().toLowerCase();
      for (final shift in state.shiftList) {
        if ((shift.shiftName ?? '').trim().toLowerCase() == wantedStaged) {
          context.read<VariableStateHandlerCubit<ShiftData>>().update(shift);
          _stagedShiftNameToRestore = null;
          break;
        }
      }
    }
  }


  bool _isOpeningBatchComplete = false;

  // User configures each product first, then submits all in one action.
  // The existing save API still receives one request per product in sequence.
  _Opm49BatchProduct? _selectedBatchProduct;
  bool _isSavingProduction = false;
  // The modal is a separate route, so this also updates its PopScope on Save.
  final ValueNotifier<bool> _productionSheetSaving = ValueNotifier<bool>(false);
  final GlobalKey<ScaffoldMessengerState> _productionSheetMessageKey =
  GlobalKey<ScaffoldMessengerState>();
  // A timeout can mean the server saved an item without responding.
  String? _uncertainProductionProductKey;

  String _singleProductionKey(_Opm49BatchProduct product) {
    final orgId = context.read<VariableStateHandlerCubit<UserOrg>>()
        .state?.organizationId;
    return '$orgId::${_normalizeHandoffBatch(_selectedPendingBatchNo)}::'
        '${product.isByProduct ? 2 : 1}::'
        '${product.materialDetailId ?? 0}::${product.inventoryItemId ?? 0}';
  }

  final GlobalKey<FormState> _productionDetailsFormKey = GlobalKey<FormState>();


  // These flags affect ONLY navigation that explicitly supplies handoff data.
  // A Dashboard open passes only fromName and never triggers auto-selection.
  bool _handoffOrgApplied = false;
  bool _handoffBatchApplied = false;
  bool _handoffCancelledByUser = false;

  bool get _hasHandoffOrganization =>
      (widget.initialOrganizationId != null && widget.initialOrganizationId! > 0) ||
          (widget.initialOrganizationCode?.trim().isNotEmpty ?? false);

  bool get _hasHandoffBatch => widget.initialBatchNo?.trim().isNotEmpty ?? false;

  bool _isHandoffOrganization(UserOrg org) {
    final int? expectedId = widget.initialOrganizationId;
    final String expectedCode = (widget.initialOrganizationCode ?? '').trim().toUpperCase();
    final String actualCode = (org.organizationCode ?? '').trim().toUpperCase();

    if (expectedId != null && expectedId > 0 && org.organizationId == expectedId) {
      // Both ID and code were provided: never auto-select a conflicting org.
      return expectedCode.isEmpty || actualCode.isEmpty || actualCode == expectedCode;
    }
    // Some API responses omit org IDs, so code matching is a safe fallback.
    return expectedCode.isNotEmpty && actualCode == expectedCode;
  }

  void _tryApplyInitialOrganization(UserOrgState state) {
    if (!mounted || !_hasHandoffOrganization || _handoffOrgApplied ||
        _handoffCancelledByUser || state is! UserOrgSuccess) {
      return;
    }

    UserOrg? match;
    for (final UserOrg org in state.userOrg) {
      if (_isHandoffOrganization(org)) {
        match = org;
        break;
      }
    }
    if (match == null) {
      debugPrint('OPM49 handoff: released organization is not available in user org list');
      return;
    }

    _handoffOrgApplied = true;
    // Use the same handler as a manual selection. It loads batch data and
    // refreshes machine/QR data for the selected organization.
    _onSelectOrg(match);
  }

  // Handoff selection is optional: Dashboard opens this page without these values.
  // Batch numbers are compared against BOTH concrete model fields and safe
  // serialized/display forms. Do not replace the selected UserBatch with a
  // synthetic instance -- the dropdown must receive an item from prodBatchList.
  bool _handoffBatchUnavailable = false;

  String _normalizeHandoffBatch(dynamic value) {
    if (value == null) return '';
    var text = value.toString().trim().toUpperCase();
    if (text.isEmpty || text == 'NULL' || text == '-') return '';
    // Different ORDS endpoints may insert whitespace or separators.
    text = text.replaceAll(RegExp(r'[\s\-_./]+'), '');
    return text;
  }

  List<String> _candidateBatchNumbers(UserBatch batch) {
    final candidates = <String>{};
    void add(dynamic value) {
      if (value == null) return;
      if (value is Map || value is Iterable) return;
      final text = value.toString().trim();
      if (text.isNotEmpty && text.toLowerCase() != 'null' && text != '-') {
        candidates.add(text);
      }
    }

    final dynamic model = batch;
    // Models from different versions of prod_batch_data_response.dart may
    // expose different getters. Dynamic accesses are guarded intentionally.
    for (final dynamic Function() read in <dynamic Function()>[
          () => model.batchNo,
          () => model.batchNumber,
          () => model.batchNum,
          () => model.batchName,
          () => model.batchCode,
          () => model.batch_no,
          () => model.BATCH_NO,
          () => model.batch,
          () => model.batchNoText,
          () => model.batchNumberText,
          () => model.displayName,
          () => model.name,
    ]) {
      try { add(read()); } catch (_) { /* getter absent in this model */ }
    }

    void readMap(dynamic raw, [int depth = 0]) {
      if (depth > 2) return;
      if (raw is String && (raw.startsWith('{') || raw.startsWith('['))) {
        try { raw = jsonDecode(raw); } catch (_) { return; }
      }
      if (raw is List) {
        for (final element in raw) { readMap(element, depth + 1); }
      } else if (raw is Map) {
        for (final entry in raw.entries) {
          final key = entry.key.toString().replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toLowerCase();
          if (<String>{'batchno', 'batchnumber', 'batchnum', 'batchname', 'batchcode', 'batch'}.contains(key)) {
            add(entry.value);
          } else if (entry.value is Map || entry.value is List) {
            readMap(entry.value, depth + 1);
          }
        }
      }
    }

    try { readMap(model.toMap()); } catch (_) { /* model may omit toMap */ }
    try { readMap(model.toJson()); } catch (_) { /* model may omit toJson */ }
    // This is how many custom searchable dropdowns display their selected item.
    add(batch.toString());
    return candidates.toList(growable: false);
  }

  bool _sameHandoffBatch(String candidate, String expected) {
    final a = _normalizeHandoffBatch(candidate);
    final b = _normalizeHandoffBatch(expected);
    if (a.isEmpty || b.isEmpty) return false;
    if (a == b) return true;

    // E.g. UserBatch.toString() returns 'BATCH-260123 | ITEM-123'.
    // A bounded match won't accidentally select batch 123 from batch 1234.
    final rawCandidate = candidate.trim().toUpperCase();
    final rawExpected = expected.trim().toUpperCase();
    if (rawExpected.length < 3) return false;
    final boundaryPattern = RegExp(
      '(^|[^A-Z0-9])${RegExp.escape(rawExpected)}(\$|[^A-Z0-9])',
    );
    if (boundaryPattern.hasMatch(rawCandidate)) return true;

    // Also recognize a named Batch No inside a compound dropdown label,
    // without doing a broad substring match that could select another batch.
    final labeled = RegExp(
      r'BATCH\s*(?:NO|NUMBER|NAME)?\s*[:=#-]\s*([A-Z0-9_./-]+)',
    ).firstMatch(rawCandidate);
    if (labeled != null &&
        _normalizeHandoffBatch(labeled.group(1)) == b) {
      return true;
    }
    return false;
  }

  // Apply navigation handoff ONLY if the requested number exists in the
  // canonical pending batch API response. Never fabricate a UserBatch.
  void _tryApplyInitialBatch([ProdBatchDataState? _]) {
    if (!mounted || !_hasHandoffBatch || !_handoffOrgApplied ||
        _handoffBatchApplied || _handoffCancelledByUser) {
      return;
    }
    final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    if (org == null || !_isHandoffOrganization(org) ||
        _pendingForOrganizationId != org.organizationId ||
        _isLoadingPendingBatches) {
      return;
    }

    final expected = _cleanBatchNumber(widget.initialBatchNo);
    for (final number in _pendingBatchNumbers) {
      if (_normalizeHandoffBatch(number) == _normalizeHandoffBatch(expected)) {
        _handoffBatchApplied = true;
        _handoffBatchUnavailable = false;
        _onSelectPendingBatch(number);
        return;
      }
    }

    if (!_handoffBatchUnavailable) {
      setState(() => _handoffBatchUnavailable = true);
    }
  }

  void _reloadHandoffBatches() {
    final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    if (org == null) return;
    setState(() => _handoffBatchUnavailable = false);
    _fetchPendingBatchNumbers(force: true);
    // Product details load only after selecting a Batch, via ptype=PRODUCTION.
  }

  // OPM-C-36's Batch list API, intentionally independent from the
  // prod_batch_data WIP API, which provides products and quantities.
  Future<void> _fetchPendingBatchNumbers({bool force = false}) async {
    final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    final int? orgId = org?.organizationId;
    if (orgId == null || orgId <= 0) return;
    if (!force && _pendingForOrganizationId == orgId &&
        _pendingBatchNumbers.isNotEmpty) return;

    final int requestId = ++_pendingBatchRequestId;
    setState(() {
      _isLoadingPendingBatches = true;
      _pendingBatchError = null;
    });

    try {
      final baseUrl = _opmC49BaseUrl();
      final uri = Uri.parse('$baseUrl/ords/rpro/batch/batch_update').replace(
        queryParameters: <String, String>{
          'p_organization_id': orgId.toString(),
          'p_batch_no': '',
          'ptype': 'PRODUCTION_BATCH',//'PENDING_BATCH',
        },
      );

      log('OPM-C-49 PENDING BATCH GET: $uri');
      final response = await http.get(
        uri,
        headers: const {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 30));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Pending Batch API HTTP ${response.statusCode}');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map) {
        throw const FormatException('Invalid Pending Batch response');
      }
      final data = Map<String, dynamic>.from(decoded);
      final statusCode = int.tryParse(data['status_code']?.toString() ?? '') ??
          response.statusCode;
      final returnStatus = data['return_status']?.toString().trim().toUpperCase() ?? '';
      if (statusCode != 200 || returnStatus != 'S') {
        throw Exception(data['message']?.toString() ?? 'Unable to load pending batches');
      }

      final batches = <String>[];
      final seen = <String>{};
      final raw = data['batches'];
      if (raw is List) {
        for (final item in raw) {
          if (item is! Map) continue;
          final number = _cleanBatchNumber(
            (item['batch_no'] ?? item['batchNo'] ?? item['BATCH_NO'])?.toString(),
          );
          if (number.isNotEmpty && seen.add(number)) batches.add(number);
        }
      }

      if (!mounted || requestId != _pendingBatchRequestId ||
          context.read<VariableStateHandlerCubit<UserOrg>>().state?.organizationId != orgId) {
        return;
      }
      setState(() {
        _pendingBatchNumbers = batches;
        _pendingForOrganizationId = orgId;
        _isLoadingPendingBatches = false;
        _pendingBatchError = batches.isEmpty ? 'No pending batch found.' : null;
      });

      final selected = _selectedPendingBatchNo;
      if (selected != null && selected.trim().isNotEmpty &&
          !batches.any((b) => _normalizeHandoffBatch(b) ==
              _normalizeHandoffBatch(selected))) {
        // A successful refresh can temporarily omit a previously selected
        // batch (e.g. the batch moved to another status or the endpoint is
        // eventually consistent). Keep the current session selection.
        // The selected number remains visible; production actions still
        // require a real UserBatch/product from the PRODUCTION API.
        debugPrint('OPM49: Batch $selected absent from refreshed pending list; '
            'retaining current selection.');
      }
      _tryApplyInitialBatch();
    } catch (error, stackTrace) {
      log('OPM-C-49 PENDING BATCH ERROR', error: error, stackTrace: stackTrace);
      if (!mounted || requestId != _pendingBatchRequestId ||
          context.read<VariableStateHandlerCubit<UserOrg>>().state?.organizationId != orgId) {
        return;
      }
      setState(() {
        _isLoadingPendingBatches = false;
        _pendingBatchError = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _resetPendingDetailLookup() {
    // Invalidate late GET responses after an org or batch switch.
    ++_pendingProductRequestId;
    _pendingDetailAttemptKey = null;
    _isLoadingPendingProductDetails = false;
    _resolvedPendingProductRows = <UserBatch>[];
  }

  void _clearCurrentBatchSelection({bool clearPendingNumber = false}) {
    _resetPendingDetailLookup();
    context.read<VariableStateHandlerCubit<UserBatch>>().reset();
    context.read<VariableStateHandlerCubit<ShiftData>>().reset();
    context.read<SubInvListBloc>().add(SubInvListDeselect());
    context.read<LocatorListBloc>().add(LocatorListDeselect());
    goodQtyTextController.clear();
    badQtyTextController.clear();
    quantityTextController.clear();
    hrTextController.clear();
    _clearBatchProducts();
    if (mounted) {
      setState(() {
        _pendingProductError = null;
        if (clearPendingNumber) _selectedPendingBatchNo = null;
      });
    }
  }

  void _onSelectPendingBatch(String? number) {
    if (number == null || number.trim().isEmpty) return;
    if (_guardIncompleteProductionSwitch()) return;
    if (_hasPendingBatchProductChanges) {
      _showMessage('Save or Discard Product / Byproduct / Ingredient changes before reloading or changing Batch.');
      return;
    }
    if (_savingBatchProductChanges || _isSavingProduction) return;
    FocusManager.instance.primaryFocus?.unfocus();
    _clearCurrentBatchSelection();
    setState(() => _selectedPendingBatchNo = number.trim());
    _fetchProductionBatchProducts();
  }

  bool _isRowForSelectedBatch(UserBatch row, String batchNumber, String orgCode) {
    final rowOrg = (row.organizationCode ?? '').trim().toUpperCase();
    if (orgCode.isNotEmpty && rowOrg.isNotEmpty && rowOrg != orgCode) {
      return false;
    }
    // Some PRODUCTION responses omit BATCH_NO on each product line.
    // The request itself is already scoped by p_batch_no and organization ID.
    // Still reject any *explicitly different* batch number in the response.
    final returnedNo = _cleanBatchNumber(row.batchNo, itemCode: row.itemCode);
    return returnedNo.isEmpty ||
        _normalizeHandoffBatch(returnedNo) == _normalizeHandoffBatch(batchNumber);
  }

  void _applyResolvedPendingBatchRows(List<UserBatch> batchRows) {
    if (!mounted || batchRows.isEmpty || _selectedPendingBatchNo == null) return;
    final batchNo = _selectedPendingBatchNo!;
    final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    if (org == null || !batchRows.every((row) => _isRowForSelectedBatch(
        row, batchNo, org.organizationCode ?? ''))) return;

    // Don't allow product rows for a different selected batch to leak through.
    ++_pendingProductRequestId;
    _resolvedPendingProductRows = List<UserBatch>.unmodifiable(batchRows);
    setState(() {
      _pendingProductError = null;
      _isLoadingPendingProductDetails = false;
    });
    _onSelectBatch(batchRows.first);
  }

  // The app's ProdBatchDataResponse model reads only "prod_batch_data".
  // The PRODUCTION endpoint can return product rows inside a different list
  // wrapper or with alternate key casing. Normalize into the existing
  // UserBatch model without changing shared model/Bloc files.
  String _productionKey(String key) =>
      key.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toLowerCase();

  dynamic _productionField(Map<String, dynamic> row, List<String> names) {
    final normalized = <String, dynamic>{};
    for (final entry in row.entries) {
      normalized[_productionKey(entry.key)] = entry.value;
    }
    for (final name in names) {
      final value = normalized[_productionKey(name)];
      if (value != null && value.toString().trim().isNotEmpty &&
          value.toString().toLowerCase() != 'null') {
        return value;
      }
    }
    return null;
  }

  int? _productionInt(Map<String, dynamic> row, List<String> keys) {
    final value = _productionField(row, keys);
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  num? _productionNumber(Map<String, dynamic> row, List<String> keys) {
    final value = _productionField(row, keys);
    if (value is num) return value;
    return num.tryParse(value?.toString() ?? '');
  }

  String? _productionString(Map<String, dynamic> row, List<String> keys) {
    return _productionField(row, keys)?.toString();
  }

  List<UserBatch> _parseProductionProductRows(
      dynamic decoded,
      String requestedBatchNo,
      ) {
    final found = <UserBatch>[];
    final unique = <String>{};

    // Parent metadata (batch_id, BATCH_NO etc.) is inherited by nested rows.
    void visit(dynamic node, Map<String, dynamic> parent, int depth) {
      if (depth > 10) return;
      if (node is List) {
        for (final item in node) {
          visit(item, parent, depth + 1);
        }
        return;
      }
      if (node is! Map) return;

      final map = Map<String, dynamic>.from(node);
      final current = Map<String, dynamic>.from(parent);
      for (final entry in map.entries) {
        if (entry.value is! Map && entry.value is! List) {
          current[entry.key] = entry.value;
        }
      }

      final int? batchId = _productionInt(current,
          const ['batch_id', 'batchId', 'batch_header_id']);
      final int? itemId = _productionInt(current,
          const ['inventory_item_id', 'inventoryItemId', 'item_id']);
      final lineType = _productionString(current,
          const ['line_type', 'lineType']);
      final isProduct = lineType == null || lineType == '1' ||
          lineType.toUpperCase() == 'PRODUCT';

      if (batchId != null && batchId > 0 &&
          itemId != null && itemId > 0 && isProduct) {
        final originalBatchNo = _productionString(current,
            const ['BATCH_NO', 'batchNo', 'batch_number', 'batchNumber']);
        // Use the known URL-scoped batch number only when the row omits it.
        // Explicitly different batch numbers are rejected by the caller.
        final rowMap = <String, dynamic>{
          'ORGANIZATION_CODE': _productionString(current,
              const ['ORGANIZATION_CODE', 'org_code', 'organizationCode']),
          'ORGANIZATION_NAME': _productionString(current,
              const ['ORGANIZATION_NAME', 'organizationName']),
          'batch_id': batchId,
          'inventory_item_id': itemId,
          'material_detail_id': _productionInt(current,
              const ['material_detail_id', 'materialDetailId']),
          'BATCH_NO': originalBatchNo?.trim().isNotEmpty == true
              ? originalBatchNo : requestedBatchNo,
          'ITEM_CODE': _productionString(current,
              const ['ITEM_CODE', 'itemCode', 'item_number', 'segment1']),
          'ITEM_NAME': _productionString(current,
              const ['ITEM_NAME', 'itemName', 'item_description', 'description']),
          'ORIGINAL_QTY': _productionNumber(current,
              const ['ORIGINAL_QTY', 'originalQty', 'plan_qty']),
          'TOTAL_QTY': _productionNumber(current,
              const ['TOTAL_QTY', 'totalQty', 'actual_qty']),
          'TOTAL_PQTY': _productionNumber(current,
              const ['TOTAL_PQTY', 'totalPQty', 'pending_qty', 'remaining_qty']),
          'JOB_ORDER_NO': _productionString(current,
              const ['JOB_ORDER_NO', 'jobOrderNo']),
          'BATCH_STATUS': _productionString(current,
              const ['BATCH_STATUS', 'batchStatus']),
          'FLAG_STATUS': _productionInt(current,
              const ['FLAG_STATUS', 'flagStatus']),
          'SHIFT_NAME': _productionString(current,
              const ['SHIFT_NAME', 'shiftName']),
          'SHIFT_MAN_POWER': _productionInt(current,
              const ['SHIFT_MAN_POWER', 'shiftManPower']),
          'LOTNO': _productionString(current,
              const ['LOTNO', 'lot_no', 'lotNo']),
          'MACHINE_NAME': _productionString(current,
              const ['MACHINE_NAME', 'machineName']),
        };
        final identity = '$batchId::$itemId::'
            '${rowMap['material_detail_id'] ?? 'none'}';
        if (unique.add(identity)) {
          found.add(UserBatch.fromMap(rowMap));
        }
      }

      for (final value in map.values) {
        if (value is Map || value is List) {
          visit(value, current, depth + 1);
        }
      }
    }

    visit(decoded, <String, dynamic>{}, 0);
    return found;
  }

  // Fallback only when PRODUCTION returns an empty/invalid/unusable response.
  // MATERIAL v2 carries the verified batch_id and each PRODUCT's item ID,
  // planned quantity and actual quantity. Never build a made-up batch ID.
  Future<List<UserBatch>> _fetchProductRowsFromMaterialFallback({
    required int organizationId,
    required String batchNo,
    required String organizationCode,
  }) async {
    final uri = Uri.parse(
      '${_opmC49BaseUrl()}/ords/rpro/batch/batch_update',
    ).replace(queryParameters: <String, String>{
      'p_organization_id': organizationId.toString(),
      'p_batch_no': _cleanBatchNumber(batchNo),
      'ptype': 'MATERIAL',
    });

    log('OPM49 fallback MATERIAL GET: $uri');
    final response = await http.get(
      uri,
      headers: const <String, String>{'Accept': 'application/json'},
    ).timeout(const Duration(seconds: 30));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('MATERIAL API HTTP ${response.statusCode}');
    }
    if (response.body.trim().isEmpty) {
      throw const FormatException('MATERIAL API returned an empty response');
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const FormatException('MATERIAL API returned invalid JSON');
    }
    if (decoded is! Map) {
      throw const FormatException('MATERIAL response is not a JSON object');
    }
    final body = Map<String, dynamic>.from(decoded);
    final statusCode = int.tryParse(body['status_code']?.toString() ?? '');
    final returnStatus = (body['return_status']?.toString() ?? '')
        .trim().toUpperCase();
    if ((statusCode != null && statusCode != 200) ||
        (returnStatus.isNotEmpty && returnStatus != 'S')) {
      throw Exception(body['message']?.toString() ?? 'MATERIAL API failed');
    }

    // Validate the *actual* returned batch/org before allowing a selection.
    final fetchedOrgId = int.tryParse(body['organization_id']?.toString() ?? '');
    final fetchedBatchNo = body['batch_no']?.toString() ?? '';
    final fetchedBatchId = int.tryParse(body['batch_id']?.toString() ?? '');
    final fetchedOrgCode = body['organization_code']?.toString().trim() ?? '';
    if (fetchedOrgId != organizationId ||
        _normalizeHandoffBatch(fetchedBatchNo) !=
            _normalizeHandoffBatch(batchNo) ||
        fetchedBatchId == null || fetchedBatchId <= 0 ||
        (organizationCode.isNotEmpty && fetchedOrgCode.isNotEmpty &&
            organizationCode.toUpperCase() != fetchedOrgCode.toUpperCase())) {
      throw const FormatException('MATERIAL API returned a different or incomplete batch');
    }
    final rawMaterials = body['materials'];
    if (rawMaterials is! List) {
      throw const FormatException('MATERIAL API has no materials array');
    }

    final products = <UserBatch>[];
    final seen = <String>{};
    for (final raw in rawMaterials) {
      if (raw is! Map) continue;
      final row = Map<String, dynamic>.from(raw);
      if (_productionString(row, const ['line_type', 'lineType']) != '1') {
        continue; // Ignore INGREDIENT and BYPRODUCT lines.
      }
      final inventoryItemId = _productionInt(
          row, const ['inventory_item_id', 'inventoryItemId']);
      final materialDetailId = _productionInt(
          row, const ['material_detail_id', 'materialDetailId']);
      final planQty = _productionNumber(
          row, const ['WIP_PLAN_QTY', 'plan_qty', 'ORIGINAL_QTY']);
      final originalQty = _productionNumber(
          row, const ['ORIGINAL_QTY', 'plan_qty', 'WIP_PLAN_QTY']);
      final actualQty = _productionNumber(row, const ['actual_qty']) ?? 0;
      if (inventoryItemId == null || inventoryItemId <= 0 ||
          materialDetailId == null || materialDetailId <= 0 ||
          planQty == null || originalQty == null) {
        continue; // Do not enable Save with incomplete API identifiers.
      }
      final remainingQty = planQty - actualQty;
      // Keep products even if the remaining quantity is zero or negative.
      // A quantity greater than the pending amount is permitted for Save.
      if (!seen.add('$materialDetailId::$inventoryItemId')) continue;

      products.add(UserBatch.fromMap(<String, dynamic>{
        'batch_id': fetchedBatchId,
        'BATCH_NO': fetchedBatchNo,
        'ORGANIZATION_CODE': fetchedOrgCode,
        'inventory_item_id': inventoryItemId,
        'material_detail_id': materialDetailId,
        'ITEM_CODE': _productionString(row, const ['item_code', 'ITEM_CODE']),
        'ITEM_NAME': _productionString(
            row, const ['item_description', 'item_name', 'ITEM_NAME']),
        'ORIGINAL_QTY': originalQty,
        'TOTAL_QTY': actualQty,
        'TOTAL_PQTY': remainingQty,
        'BATCH_STATUS': body['batch_status']?.toString(),
      }));
    }
    if (products.isEmpty) {
      throw const FormatException(
          'MATERIAL API has no valid product rows');
    }
    return products;
  }

  // Same backend verified in Apidog:
  // GET /ords/rpro/batch/batch_update
  //   ?p_batch_no=41234&p_organization_id=558&ptype=PRODUCTION
  //   &p_job_order_no=null&userid=558701
  // Use the selected Org/Batch/logged user instead of hardcoded examples.
  Future<void> _fetchProductionBatchProducts() async {
    final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    final int? orgId = org?.organizationId;
    final String? batchNo = _selectedPendingBatchNo;
    if (!mounted || orgId == null || orgId <= 0 ||
        batchNo == null || batchNo.isEmpty) {
      return;
    }

    final key = '$orgId::${_normalizeHandoffBatch(batchNo)}';
    if (_pendingDetailAttemptKey == key || _isLoadingPendingProductDetails) {
      return;
    }
    _pendingDetailAttemptKey = key;
    final int requestId = ++_pendingProductRequestId;
    setState(() {
      _isLoadingPendingProductDetails = true;
      _pendingProductError = null;
    });

    try {
      // Use AppConfig so Production details follow the selected environment.
      final Uri uri = Uri.parse(
        '${_opmC49BaseUrl()}/ords/rpro/batch/batch_update',
      ).replace(queryParameters: <String, String>{
        'p_batch_no': _cleanBatchNumber(batchNo),
        'p_organization_id': orgId.toString(),
        'ptype': 'PRODUCTION',
        'p_job_order_no': 'null',
        'userid': loggedUser.userId.toString(),
      });

      log('OPM-C-49 PRODUCTION BATCH GET: $uri');
      List<UserBatch> allRows;
      try {
        final http.Response response = await http.get(
          uri,
          headers: const <String, String>{'Accept': 'application/json'},
        ).timeout(const Duration(seconds: 30));
        log('OPM-C-49 PRODUCTION BATCH HTTP: ${response.statusCode}');
        // Avoid logging an entire response with private production data.
        log('OPM-C-49 PRODUCTION BODY LENGTH: ${response.body.length}');

        // Do not bypass an explicit authorization failure via MATERIAL.
        if (response.statusCode == 401 || response.statusCode == 403) {
          throw Exception('PRODUCTION API HTTP ${response.statusCode}: access denied');
        }
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw Exception('PRODUCTION API HTTP ${response.statusCode}');
        }
        if (response.body.trim().isEmpty) {
          throw const FormatException('PRODUCTION API returned an empty response');
        }

        final dynamic decoded;
        try {
          decoded = jsonDecode(response.body);
        } on FormatException {
          throw const FormatException('PRODUCTION API returned invalid JSON');
        }
        if (decoded is! Map && decoded is! List) {
          throw const FormatException('Unexpected PRODUCTION API response');
        }
        if (decoded is Map) {
          final payload = Map<String, dynamic>.from(decoded);
          final status = _productionInt(payload, const ['status_code', 'statusCode']);
          final returnStatus = _productionString(payload,
              const ['return_status', 'returnStatus'])?.toUpperCase();
          if ((status != null && status != 200) || returnStatus == 'E') {
            throw Exception(_productionString(payload,
                const ['message', 'errmsg', 'error']) ??
                'Production Batch API returned an error');
          }
        }
        allRows = _parseProductionProductRows(
            decoded, _cleanBatchNumber(batchNo));
        if (allRows.isEmpty) {
          throw const FormatException('PRODUCTION API returned no product rows');
        }
      } catch (productionError) {
        // An empty JSON body (the reported "Unexpected end of input") is
        // handled here. The MATERIAL endpoint can return genuine product rows
        // for this same batch even when PRODUCTION has no valid JSON.
        if (productionError.toString().contains('HTTP 401') ||
            productionError.toString().contains('HTTP 403')) {
          rethrow;
        }
        log('OPM49 PRODUCTION unavailable: $productionError. '
            'Trying MATERIAL product fallback.');
        try {
          allRows = await _fetchProductRowsFromMaterialFallback(
            organizationId: orgId,
            batchNo: batchNo,
            organizationCode: org?.organizationCode ?? '',
          );
          log('OPM49 MATERIAL fallback loaded ${allRows.length} products');
        } catch (materialError) {
          throw Exception('PRODUCTION API: $productionError; '
              'MATERIAL fallback: $materialError');
        }
      }
      log('OPM49 PRODUCTION product rows parsed: ${allRows.length}');
      final List<UserBatch> matchedRows = allRows
          .where((row) => _isRowForSelectedBatch(
          row, batchNo, org?.organizationCode ?? ''))
          .toList(growable: false);
      log('OPM49 PRODUCTION rows matching Batch $batchNo: '
          '${matchedRows.length}');

      // Ignore responses for a batch or organization that the user changed.
      if (!mounted || requestId != _pendingProductRequestId ||
          context.read<VariableStateHandlerCubit<UserOrg>>()
              .state?.organizationId != orgId ||
          _normalizeHandoffBatch(_selectedPendingBatchNo) !=
              _normalizeHandoffBatch(batchNo)) {
        return;
      }

      if (matchedRows.isEmpty) {
        // Keep the current session selection for retry.
        setState(() {
          _isLoadingPendingProductDetails = false;
          _pendingProductError =
          'No usable product details for Batch $batchNo (Org $orgId). '
              'API parsed ${allRows.length} row(s), matched '
              '${matchedRows.length}. Check the PRODUCTION response fields '
              'batch_id, inventory_item_id and BATCH_NO in the debug log.';
        });
        return;
      }

      // Validate that the selected batch can safely be submitted later.
      // Save uses the selected product's real inventory_item_id and batch_id.
      final validRows = matchedRows.where((row) =>
      row.batchId != null && row.batchId! > 0 &&
          row.inventoryItemId != null && row.inventoryItemId! > 0)
          .toList(growable: false);
      if (validRows.isEmpty) {
        // Keep the current session selection for retry.
        setState(() {
          _isLoadingPendingProductDetails = false;
          _pendingProductError =
          'Production API returned products without valid batch_id '
              'and inventory_item_id for Batch $batchNo.';
        });
        return;
      }

      _applyResolvedPendingBatchRows(validRows);
    } catch (error, stackTrace) {
      log('OPM-C-49 PRODUCTION Batch API error',
          error: error, stackTrace: stackTrace);
      if (!mounted || requestId != _pendingProductRequestId ||
          context.read<VariableStateHandlerCubit<UserOrg>>()
              .state?.organizationId != orgId ||
          _normalizeHandoffBatch(_selectedPendingBatchNo) !=
              _normalizeHandoffBatch(batchNo)) {
        return;
      }
      // Keep the current session selection on network errors.
      setState(() {
        _isLoadingPendingProductDetails = false;
        _pendingProductError = 'Failed to load Batch $batchNo: '
            '${error.toString().replaceFirst('Exception: ', '')}';
      });
    }
  }

  TextEditingController quantityTextController = TextEditingController();
  FocusNode quantityFocusNode = FocusNode();

  TextEditingController goodQtyTextController = TextEditingController();
  FocusNode goodQtyFocusNode = FocusNode();

  TextEditingController badQtyTextController = TextEditingController();
  FocusNode badQtyFocusNode = FocusNode();

  TextEditingController hrTextController = TextEditingController();
  FocusNode hrFocusNode = FocusNode();

  TextEditingController qrSearchController = TextEditingController();
  String qrSearchText = "";

  List<UserMachine> machineList = [];
  GlobalKey<FormState> fromkey = GlobalKey();
  late UserInfoModel loggedUser;

  @override
  void initState() {
    super.initState();
    _materialTabController = TabController(length: 2, vsync: this);
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    // ✅ Screen open হলেই fixed batchShift API থেকে shift list load হবে.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ShiftDataBloc>().add(GetShiftData());
      final orgState = context.read<UserOrgBloc>().state;
      if (orgState is UserOrgInitial || orgState is UserOrgError) {
        context.read<UserOrgBloc>().add(UserOrgGet(
          userId: loggedUser.userId, orgType: 'prod',
        ));
      }

      // The global UserOrgBloc may already be in Success before this screen
      // builds, so check its current state in addition to listening to changes.
      if (_hasHandoffOrganization) {
        _tryApplyInitialOrganization(context.read<UserOrgBloc>().state);
      }
      if (_hasHandoffBatch) {
        _tryApplyInitialBatch(context.read<ProdBatchDataBloc>().state);
      }
    });
  }

  @override
  void dispose() {
    quantityTextController.dispose();
    goodQtyTextController.dispose();
    badQtyTextController.dispose();
    quantityFocusNode.dispose();
    goodQtyFocusNode.dispose();
    badQtyFocusNode.dispose();
    hrTextController.dispose();
    hrFocusNode.dispose();
    qrSearchController.dispose();
    _pageScrollController.dispose();
    _batchProductSearchController.dispose();
    _materialTabController.dispose();
    _byProductSearchController.dispose();
    _productionSheetSaving.dispose();
    _pendingBatchRequestId++; // Ignore a delayed response when disposed.
    _pendingProductRequestId++;
    super.dispose();
  }

  // Bad Quantity is optional: an empty field means zero, not invalid input.
  // Any nonempty value must still be a valid, nonnegative number.
  num? _parseOptionalBadQty(String value) {
    final text = value.trim();
    return text.isEmpty ? 0 : num.tryParse(text);
  }

  bool _customValidator() {
    if (_isSavingProduction || _savingBatchProductChanges) return false;
    if (_hasPendingBatchProductChanges) {
      _showMessage('Save or Discard pending Product / Byproduct / Ingredient changes before Save Production.');
      return false;
    }
    final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    final batch = context.read<VariableStateHandlerCubit<UserBatch>>().state;
    final product = _selectedBatchProduct;
    if (org == null) {
      _showMessage('Please Select Org');
      return false;
    }
    if (batch == null || (_selectedPendingBatchNo ?? '').trim().isEmpty) {
      _showMessage('Please Select Batch');
      return false;
    }
    if (product == null) {
      _showMessage('Please select one Batch Product first.');
      return false;
    }
    if (_isLoadingPendingProductDetails || !_allProductionRows.any((p) =>
        identical(p, product))) {
      _showMessage('Selected product is no longer available. Select a product again.');
      return false;
    }
    if (_hasAmbiguousOutputItem(product)) {
      _showMessage('Repeated output item: the Production API cannot distinguish these lines.');
      return false;
    }
    if (product.inventoryItemId == null || product.inventoryItemId! <= 0 ||
        product.row.batchId == null || product.row.batchId! <= 0) {
      _showMessage('Invalid identifiers for ${product.label}.');
      return false;
    }
    if (_productionDetailsFormKey.currentState?.validate() != true) {
      _showMessage('Please check the quantity fields.');
      return false;
    }
    _recalculateTotal();
    final good = num.tryParse(goodQtyTextController.text.trim());
    final bad = _parseOptionalBadQty(badQtyTextController.text);
    final total = num.tryParse(quantityTextController.text.trim());
    if (good == null || good <= 0 || bad == null || bad < 0 ||
        total == null || total <= 0) {
      _showMessage('Good/Bad quantities are invalid.');
      return false;
    }
    // Pending Quantity is information only; do not reject Production Save
    // when the quantity entered is greater than the suggested/pending amount.
    if (context.read<SubInvListBloc>().state.selectedValue == null) {
      _showMessage('Please Select Sub Inventory');
      return false;
    }
    final locator = context.read<LocatorListBloc>().state.selectedValue;
    if (locator == null || locator.secondaryLocator == null ||
        (locator.subinventoryCode ?? '').trim().isEmpty ||
        (locator.fullLocator ?? '').trim().isEmpty) {
      _showMessage('Please Select Locator');
      return false;
    }
    return true;
  }

  void _stageSelectedProduct({required BuildContext sheetContext}) {
    if (_isSavingProduction || _savingBatchProductChanges ||
        !_customValidator()) return;
    final product = _selectedBatchProduct!;
    final subInv = context.read<SubInvListBloc>().state.selectedValue!;
    final locator = context.read<LocatorListBloc>().state.selectedValue!;
    final code = subInv.secondaryInventory?.trim() ?? '';
    final orgId = context.read<VariableStateHandlerCubit<UserOrg>>().state?.organizationId;
    if ((subInv.inventoryItemId != null && subInv.inventoryItemId != product.inventoryItemId) ||
        (subInv.organizationId != null && subInv.organizationId != orgId) ||
        code.isEmpty || locator.subinventoryCode != code ||
        locator.secondaryLocator == null ||
        (locator.fullLocator ?? '').trim().isEmpty) {
      _showMessage('Please select a valid Sub Inventory and matching Locator.');
      return;
    }
    final key = _singleProductionKey(product);
    if (_submittedProductionProductKeys.contains(key)) {
      _showMessage('This product has already been submitted.');
      return;
    }
    final selectedShift = context.read<VariableStateHandlerCubit<ShiftData>>()
        .state;
    final selectedMachine = context.read<VariableStateHandlerCubit<UserMachine>>()
        .state;
    final entry = _Opm49ProductionEntry(
      productKey: key,
      inventoryItemId: product.inventoryItemId!,
      batchId: product.row.batchId!,
      goodQty: goodQtyTextController.text.trim(),
      badQty: badQtyTextController.text.trim().isEmpty
          ? '0' : badQtyTextController.text.trim(),
      totalQty: quantityTextController.text.trim(),
      shiftName: selectedShift?.shiftName ??
          _productionEntries[key]?.shiftName ?? product.shiftName,
      hr: num.tryParse(hrTextController.text.trim()) ?? 0,
      machineName: selectedMachine?.machineName ??
          _productionEntries[key]?.machineName ?? '',
      subInventoryCode: code,
      locatorId: locator.secondaryLocator!,
      locatorName: locator.fullLocator!,
    );
    setState(() => _productionEntries[key] = entry);
    if (sheetContext.mounted) Navigator.of(sheetContext).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${product.itemCode}: Sub Inventory and Locator selected.')),
    );
  }

  bool _isConfirmedProductionPending(_Opm49BatchProduct product) {
    final key = _singleProductionKey(product);
    final entry = _productionEntries[key];
    return (!_isZeroPlanProduct(product) || product.isByProduct) &&
        !_submittedProductionProductKeys.contains(key) &&
        entry != null && _entryMatchesProduct(entry, product);
  }

  // A single click runs the existing single-product API for each staged
  // product in order. No invented bulk endpoint or unsupported JSON payload.
  Future<void> _submitAllProductions() async {
    if (_isSavingProduction || _savingBatchProductChanges) return;
    if (_hasPendingBatchProductChanges) {
      _showMessage('Save or Discard Product / Byproduct / Ingredient changes before submitting Production.');
      return;
    }
    final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    final batch = context.read<VariableStateHandlerCubit<UserBatch>>().state;
    final batchNo = _selectedPendingBatchNo;
    if (org?.organizationId == null || batch == null ||
        batchNo == null || batchNo.trim().isEmpty || _batchProducts.isEmpty ||
        _isLoadingPendingProductDetails || _loadingBatchProductMaterialDetails) {
      _showMessage('Load an Organization, Batch and all its Products first.');
      return;
    }
    if (!_byProductMaterialLoaded) {
      _showMessage('Reload Byproduct details before submitting Production.');
      return;
    }
    final snapshot = List<_Opm49BatchProduct>.from(_allProductionRows);
    final skipped = snapshot.where(_isUnconfirmedZeroPlanOutput).toList();
    final pending = snapshot.where(_isConfirmedProductionPending).toList();
    if (pending.isEmpty) {
      _showMessage('Confirm at least one Product or Byproduct with Sub Inventory and Locator.');
      return;
    }
    // Validate only confirmed, unsent products. Unconfirmed rows are ignored.
    final entries = <String, _Opm49ProductionEntry>{};
    for (final product in pending) {
      final key = _singleProductionKey(product);
      final entry = _productionEntries[key]!;
      final good = num.tryParse(entry.goodQty);
      final bad = _parseOptionalBadQty(entry.badQty);
      final total = num.tryParse(entry.totalQty);
      if (_hasAmbiguousOutputItem(product) ||
          entry.inventoryItemId <= 0 || entry.batchId <= 0 ||
          good == null || !good.isFinite || good <= 0 ||
          bad == null || !bad.isFinite || bad < 0 ||
          total == null || !total.isFinite || total <= 0 ||
          (good + bad - total).abs() > 0.00001 ||
          entry.subInventoryCode.isEmpty || entry.locatorId <= 0 ||
          entry.locatorName.isEmpty) {
        _showMessage('Invalid confirmed Production data: ${product.label}.');
        return;
      }
      entries[key] = entry;
    }
    final unconfirmedCount = snapshot.where((p) =>
    !_isZeroPlanProduct(p) &&
        !_submittedProductionProductKeys.contains(_singleProductionKey(p)) &&
        !_isConfirmedProductionPending(p)).length;
    // If an earlier request timed out, require explicit history verification
    // before the user resends that exact product.
    final uncertainKey = _uncertainProductionProductKey;
    if (uncertainKey != null && !pending.any((p) =>
    _singleProductionKey(p) == uncertainKey)) {
      _showMessage('Resolve the unconfirmed previous submission before continuing.');
      return;
    }
    if (uncertainKey != null) {
      final verified = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Verify Previous Submission'),
          content: const Text('A previous product submission had an unknown '
              'outcome. Check Production & QR History to confirm that product '
              'was NOT saved before retrying, to prevent duplicates.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Verified, Retry')),
          ],
        ),
      );
      if (!mounted || verified != true) return;
    }
    final approved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Submit All Productions?'),
        content: Text('${pending.length} Product/Byproduct line(s) will be sent to the '
            'existing Production API. Each product has its own Sub Inventory '
            'and Locator. Already-submitted products will be skipped. '
            '$unconfirmedCount unconfirmed product(s) will not be sent. '
            '${skipped.length} zero-plan product(s) require no Production.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Submit All')),
        ],
      ),
    );
    if (!mounted || approved != true) return;
    // Material details may refresh while confirmation is open.
    if (_loadingBatchProductMaterialDetails || _hasPendingBatchProductChanges ||
        _savingBatchProductChanges || _isSavingProduction ||
        _selectedPendingBatchNo != batchNo ||
        context.read<VariableStateHandlerCubit<UserOrg>>().state?.organizationId !=
            org?.organizationId ||
        !_byProductMaterialLoaded ||
        _allProductionRows.length != snapshot.length ||
        !snapshot.every((p) => _allProductionRows.contains(p) &&
            _isUnconfirmedZeroPlanOutput(p) == skipped.contains(p)) ||
        !pending.every((p) => _isConfirmedProductionPending(p) &&
            identical(_productionEntries[_singleProductionKey(p)],
                entries[_singleProductionKey(p)]))) {
      _showMessage('Product details changed. Review and submit again.');
      return;
    }
    final saveBloc = context.read<UserQrSaveBloc>();
    setState(() {
      _isSavingProduction = true;
      _bulkSubmissionProgress = 'Submitting 0/${pending.length}...';
    });
    _productionSheetSaving.value = true;
    var newlySaved = 0;
    String? errorMessage;
    try {
      for (final product in pending) {
        if (!mounted) return;
        final key = _singleProductionKey(product);
        final entry = entries[key]!;
        if (_uncertainProductionProductKey == key) {
          _uncertainProductionProductKey = null;
        }
        setState(() => _bulkSubmissionProgress =
        'Submitting ${newlySaved + 1}/${pending.length}: ${product.itemCode}');
        try {
          // Subscribe BEFORE dispatch. The Bloc handles single-product POSTs.
          final resultFuture = saveBloc.stream.firstWhere((state) =>
          state is UserQrSaveSuccess || state is UserQrSaveError)
              .timeout(const Duration(seconds: 75));
          saveBloc.add(UserQrSaveWithTrnNoLot(
            userid: loggedUser.userId,
            itemid: entry.inventoryItemId.toString(),
            machine: entry.machineName,
            batchid: entry.batchId.toString(),
            orgid: org!.organizationId.toString(),
            goodQty: entry.goodQty,
            badQty: entry.badQty.trim().isEmpty ? '0' : entry.badQty,
            qty: entry.totalQty,
            shiftnm: entry.shiftName,
            shiftFromTime: _deviceClockTime(),
            subInvCode: entry.subInventoryCode,
            locId: entry.locatorId,
            locator: entry.locatorName,
            hr: entry.hr,
          ));
          final result = await resultFuture;
          if (!mounted) return;
          if (result is UserQrSaveError) {
            errorMessage = '${product.itemCode}: ${result.error}';
            break; // Do not submit remaining rows after a confirmed error.
          }
          // Only confirmed success is marked submitted in this screen session.
          _submittedProductionProductKeys.add(key);
          _productionEntries.remove(key);
          newlySaved++;
        } catch (error) {
          _uncertainProductionProductKey = key;
          errorMessage = '${product.itemCode}: $error. Result not confirmed; '
              'check Production & QR History before retrying.';
          break;
        }
      }
      if (!mounted) return;
      // Refresh history after any confirmed successful products, even if a
      // later product fails. Continue button skips these product keys.
      if (newlySaved > 0) {
        context.read<UserQrPrintBloc>().add(GetUserQrPrintData(
          userid: loggedUser.userId,
          orgid: org!.organizationId.toString(),
          type: 'NO_LOT',
        ));
      }
      if (errorMessage != null) {
        setState(() {
          _productionSubmissionInterrupted = true;
          _bulkSubmissionProgress =
          'Saved $newlySaved/${pending.length} in this attempt. '
              'Remaining confirmed products were not submitted.';
        });
        _showMessage('Submit stopped: $errorMessage');
        return;
      }
      // A successful subset is a normal outcome, not a failed bulk save.
      // Keep the batch and submitted markers if other products remain.
      final remainingCount = snapshot.where((p) =>
      !_isZeroPlanProduct(p) &&
          !_submittedProductionProductKeys.contains(_singleProductionKey(p))).length;
      _productionSubmissionInterrupted = false;
      if (remainingCount > 0) {
        quantityTextController.clear();
        goodQtyTextController.clear();
        badQtyTextController.clear();
        hrTextController.clear();
        _cancelStagedSelectionRestoration();
        _stagedShiftNameToRestore = null;
        context.read<VariableStateHandlerCubit<ShiftData>>().reset();
        context.read<SubInvListBloc>().add(SubInvListDeselect());
        context.read<LocatorListBloc>().add(LocatorListDeselect());
        setState(() {
          _selectedBatchProduct = null;
          _bulkSubmissionProgress = pending.any((p) => p.isByProduct)
              ? 'Success! $newlySaved confirmed Product/Byproduct item(s) submitted. '
              '$remainingCount product(s) not submitted.'
              : '$newlySaved confirmed product(s) submitted. '
              '$remainingCount product(s) not submitted.';
        });
        _showMessage(_bulkSubmissionProgress);
        // Do not navigate to Batch Complete for an intentional subset.
        // Refresh read-only quantities while retaining confirmed success keys.
        await _loadBatchProductMaterialDetails(
            organizationId: org!.organizationId!, batchNo: batchNo);
        return;
      }
      quantityTextController.clear();
      goodQtyTextController.clear();
      badQtyTextController.clear();
      hrTextController.clear();
      context.read<VariableStateHandlerCubit<UserMachine>>().reset();
      context.read<VariableStateHandlerCubit<UserBatch>>().reset();
      context.read<VariableStateHandlerCubit<ShiftData>>().reset();
      context.read<SubInvListBloc>().add(SubInvListDeselect());
      context.read<LocatorListBloc>().add(LocatorListDeselect());
      _clearBatchProducts();
      _resetPendingDetailLookup();
      setState(() => _selectedPendingBatchNo = null);
      _fetchPendingBatchNumbers(force: true);
      context.read<UserBasicDataBloc>().add(UserBasicDataGet2(
        userId: loggedUser.userId,
        orgid: org!.organizationId.toString(),
        orgCode: org!.organizationCode ?? '',
      ));
      ScaffoldMessenger.of(context).showSnackBar(
        CustomSnackBar.successSnackber(
            message: (snapshot.any((p) => p.isByProduct)
                ? 'Success! $newlySaved confirmed Product/Byproduct item(s) submitted. '
                : '$newlySaved confirmed product(s) submitted successfully. ') +
                'All required Products and Byproducts are now submitted.'
                    '${skipped.isEmpty ? '' : ' ${skipped.length} zero-plan product(s) skipped.'}'),
      );
      // Preserve existing post-Save Batch Complete navigation.
      _openBatchCompleteAfterSave(batchNo);
    } finally {
      if (mounted) {
        setState(() => _isSavingProduction = false);
        _productionSheetSaving.value = false;
      }
    }
  }

  // OPM-C-36 calls batch_update with the raw Batch No (e.g. 37685).
  // OPM-C-49's dropdown displays a formatted UserBatch label, such as
  // "- 37685-985131-uPVC...".  Never send that label to batch_update.
  String _cleanBatchNumber(String? raw, {String? itemCode}) {
    var value = (raw ?? '').trim();
    if (value.isEmpty || value == '-' || value.toLowerCase() == 'null') {
      return '';
    }

    value = value.replaceFirst(
      RegExp(r'^batch\s*(?:no|number)\s*[:=#-]\s*', caseSensitive: false),
      '',
    ).replaceFirst(RegExp(r'^[-–—\s]+'), '').trim();
    if (value.isEmpty) return '';

    // The PRODUCTION API may return a compound batch label, for example:
    //   BATCH_NO: "13610260427: 5 - 755"
    // while PENDING/PRODUCTION_BATCH and p_batch_no use the actual batch: 755.
    // Extract the trailing numeric batch only for this unambiguous
    // "job order: step - batch" format (not for arbitrary hyphenated batches).
    final productionLabel = RegExp(
      r'^\d+\s*:\s*\d+\s*[-–—]\s*(\d+)$',
    ).firstMatch(value);
    if (productionLabel != null) {
      return productionLabel.group(1)!;
    }

    // If a model/display value contains "batch-itemCode-itemName", remove
    // the item details using the selected item's actual code.
    final code = (itemCode ?? '').trim();
    if (code.isNotEmpty) {
      final separator = RegExp(
        r'\s*[-|]\s*' + RegExp.escape(code) + r'(?=\s*[-|]|$)',
      );
      final match = separator.firstMatch(value);
      if (match != null && match.start > 0) {
        value = value.substring(0, match.start).trim();
      }
    }

    // Some versions of the WIP dropdown show "37685-985131-...".
    // Split only when a numeric batch is followed by a numeric item code;
    // leave valid alphanumeric/hyphenated batch numbers untouched.
    final numericLabel = RegExp(r'^(\d+)\s*[-|]\s*\d{4,}(?:\s*[-|]|$)')
        .firstMatch(value);
    if (numericLabel != null) return numericLabel.group(1)!;

    return value;
  }

  String _resolveBatchProductNumber(UserBatch batch) {
    if (_handoffBatchApplied && !_handoffCancelledByUser && _hasHandoffBatch) {
      return _cleanBatchNumber(widget.initialBatchNo);
    }

    // Use the real model field first.  The dropdown's toString() is *not*
    // necessarily a valid Batch No.
    final value = _cleanBatchNumber(batch.batchNo, itemCode: batch.itemCode);
    if (value.isNotEmpty) return value;

    // Compatibility with different versions of UserBatch.
    final dynamic model = batch;
    for (final dynamic Function() read in <dynamic Function()>[
          () => model.batchNumber,
          () => model.batchNum,
          () => model.batch_no,
          () => model.BATCH_NO,
    ]) {
      try {
        final result = _cleanBatchNumber(read()?.toString(), itemCode: batch.itemCode);
        if (result.isNotEmpty) return result;
      } catch (_) { /* Optional model getter. */ }
    }

    try {
      final dynamic json = model.toMap();
      if (json is Map) {
        for (final entry in json.entries) {
          final key = entry.key.toString().replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toLowerCase();
          if (key == 'batchno' || key == 'batchnumber' || key == 'batchnum') {
            final result = _cleanBatchNumber(entry.value?.toString(), itemCode: batch.itemCode);
            if (result.isNotEmpty) return result;
          }
        }
      }
    } catch (_) { /* Optional serializer. */ }

    return _cleanBatchNumber(batch.toString(), itemCode: batch.itemCode);
  }

  // Prefer product rows from PRODUCTION. If that endpoint is empty/invalid,
  // verified MATERIAL rows can also populate the selected batch's products.
  // A separate MATERIAL request still enriches read-only card fields.
  void _clearBatchProducts() {
    _productionEntries.clear();
    _submittedProductionProductKeys.clear();
    _productionSubmissionInterrupted = false;
    _uncertainProductionProductKey = null;
    _cancelStagedSelectionRestoration();
    _stagedShiftNameToRestore = null;
    _bulkSubmissionProgress = '';
    ++_batchProductMaterialRequestId; // Ignore metadata from a previous batch.
    _loadingBatchProductMaterialDetails = false;
    // No staged edits are carried from a previous batch into a new batch.
    _clearStagedBatchProductActions();
    _batchProductSearchController.clear();
    _byProductSearchController.clear();
    if (!mounted) return;
    setState(() {
      _materialTabController.index = 0;
      _materialTabIndex = 0;
      _byProductQuery = '';
      _batchProductQuery = '';
      _batchProducts = <_Opm49BatchProduct>[];
      _batchProductsError = null;
      _batchProductMaterialDetails = <String, Map<String, dynamic>>{};
      _batchIngredientsCache = null;
      _batchByProducts = [];
      _batchByProductProductionRows = [];
      _batchByProductsError = null;
      _byProductMaterialLoaded = false;
      _materialBatchStatus = null;
      _selectedBatchProduct = null;
    });
  }

  void _loadBatchProducts(UserBatch batch) {
    if (!mounted) return;
    final previousItemId = _selectedBatchProduct?.inventoryItemId;
    final preserve = _preserveProductionFormOnProductRefresh;
    final selectedOrg = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    final selectedNo = _selectedPendingBatchNo ?? _cleanBatchNumber(batch.batchNo);
    final rows = _resolvedPendingProductRows.where((row) =>
        _isRowForSelectedBatch(row, selectedNo,
            selectedOrg?.organizationCode ?? '')).map((row) =>
        _Opm49BatchProduct(row)).toList(growable: false);
    ++_batchProductMaterialRequestId;
    setState(() {
      _loadingBatchProductMaterialDetails = false;
      _batchProducts = rows;
      _batchProductsError = rows.isEmpty
          ? 'No product rows found for the selected batch.'
          : null;
      _batchProductMaterialDetails = <String, Map<String, dynamic>>{};
      _batchIngredientsCache = null;
      _batchByProducts = [];
      _batchByProductProductionRows = [];
      _batchByProductsError = null;
      _byProductMaterialLoaded = false;
      _materialBatchStatus = null;
      _selectedBatchProduct = preserve && previousItemId != null &&
          _selectedBatchProduct?.isByProduct != true
          ? (rows.where((item) => item.inventoryItemId == previousItemId).isNotEmpty
          ? rows.firstWhere((item) => item.inventoryItemId == previousItemId)
          : null)
          : null;
    });
    // Do not select the first row automatically: user must tap a product.
    // If a Product Edit refresh removes the selected item, clear stale fields.
    if (preserve && previousItemId != null && _selectedBatchProduct == null) {
      goodQtyTextController.clear();
      badQtyTextController.clear();
      quantityTextController.clear();
      hrTextController.clear();
      context.read<VariableStateHandlerCubit<ShiftData>>().reset();
      context.read<SubInvListBloc>().add(SubInvListDeselect());
      context.read<LocatorListBloc>().add(LocatorListDeselect());
    }
    if (rows.isNotEmpty && selectedOrg?.organizationId != null &&
        selectedNo.trim().isNotEmpty) {
      _loadBatchProductMaterialDetails(
        organizationId: selectedOrg!.organizationId!,
        batchNo: selectedNo,
      );
    }
  }

  // Extra GET is read-only. It supplies the saved Plan Qty for production
  // eligibility, without changing transaction quantities or identifiers.
  Future<void> _loadBatchProductMaterialDetails({
    required int organizationId,
    required String batchNo,
  }) async {
    final requestId = ++_batchProductMaterialRequestId;
    if (!mounted) return;
    setState(() => _loadingBatchProductMaterialDetails = true);
    try {
      final uri = Uri.parse(
        '${_opmC49BaseUrl()}/ords/rpro/batch/batch_update',
      ).replace(queryParameters: <String, String>{
        'p_organization_id': organizationId.toString(),
        'p_batch_no': batchNo,
        'ptype': 'MATERIAL',
      });
      final response = await http.get(
        uri,
        headers: const <String, String>{'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 30));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Batch material details HTTP ${response.statusCode}');
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map || decoded['materials'] is! List ||
          (decoded['status_code'] != null &&
              decoded['status_code'].toString() != '200') ||
          (decoded['return_status'] != null &&
              decoded['return_status'].toString().toUpperCase() != 'S')) {
        throw const FormatException('Invalid batch material details response');
      }
      // MATERIAL v2 includes plan_qty, WIP_PLAN_QTY, ORIGINAL_QTY,
      // actual_qty, current_stock and cost_alloc. Retain the entire product
      // row so the card can use the new keys without changing UserBatch.
      final returnedOrg = int.tryParse(decoded['organization_id']?.toString() ?? '');
      final returnedBatch = decoded['batch_no']?.toString() ?? '';
      if ((returnedOrg != null && returnedOrg != organizationId) ||
          (returnedBatch.trim().isNotEmpty &&
              _normalizeHandoffBatch(returnedBatch) !=
                  _normalizeHandoffBatch(batchNo))) {
        throw const FormatException('MATERIAL API returned a different batch.');
      }
      final details = <String, Map<String, dynamic>>{};
      final ingredientRows = <Map<String, dynamic>>[];
      final byProductRows = <Map<String, dynamic>>[];
      for (final raw in decoded['materials'] as List) {
        if (raw is! Map) continue;
        final row = Map<String, dynamic>.from(raw);
        final lineType = (row['line_type'] ?? row['LINE_TYPE'])
            ?.toString().trim().toUpperCase();
        if (lineType == '-1' || lineType == 'INGREDIENT') {
          ingredientRows.add(row);
          continue;
        }
        if (_isByProductRow(row)) {
          byProductRows.add(row);
          continue;
        }
        if (lineType != '1' && lineType != 'PRODUCT') continue;
        final materialId = int.tryParse(
          (row['material_detail_id'] ?? row['MATERIAL_DETAIL_ID'])?.toString() ?? '',
        );
        final inventoryId = int.tryParse(
          (row['inventory_item_id'] ?? row['INVENTORY_ITEM_ID'])?.toString() ?? '',
        );
        if (materialId != null && materialId > 0) {
          details['m:$materialId'] = row;
        }
        if (inventoryId != null && inventoryId > 0) {
          details.putIfAbsent('i:$inventoryId', () => row);
        }
      }
      if (!mounted || requestId != _batchProductMaterialRequestId ||
          context.read<VariableStateHandlerCubit<UserOrg>>()
              .state?.organizationId != organizationId ||
          _normalizeHandoffBatch(_selectedPendingBatchNo) !=
              _normalizeHandoffBatch(batchNo)) {
        return;
      }
      final selectedBatch = context.read<VariableStateHandlerCubit<UserBatch>>().state;
      final selectedBatchId = selectedBatch?.batchId;
      final returnedBatchId = _productionInt(Map<String, dynamic>.from(decoded),
          const ['batch_id', 'batchId', 'batch_header_id']);
      if (selectedBatchId == null || selectedBatchId <= 0 ||
          (returnedBatchId != null && returnedBatchId != selectedBatchId)) {
        throw const FormatException('MATERIAL batch ID does not match selected batch.');
      }
      final byProductProductionRows = <_Opm49BatchProduct>[];
      final seenByProductIds = <int>{};
      for (final row in byProductRows) {
        final itemId = _byProductItemId(row);
        final materialId = _productionInt(row, const ['material_detail_id', 'materialDetailId']);
        final rowBatchId = _productionInt(row, const ['batch_id', 'batchId']);
        if (itemId == null || itemId <= 0 || materialId == null || materialId <= 0 ||
            (rowBatchId != null && rowBatchId != selectedBatchId)) {
          throw const FormatException('Byproduct has invalid production identifiers.');
        }
        if (!seenByProductIds.add(materialId)) continue;
        final plan = _productionNumber(row, const ['WIP_PLAN_QTY', 'plan_qty', 'ORIGINAL_QTY']);
        final actual = _productionNumber(row, const ['actual_qty', 'TOTAL_QTY']);
        byProductProductionRows.add(_Opm49BatchProduct(UserBatch.fromMap(<String, dynamic>{
          'batch_id': selectedBatchId,
          'material_detail_id': materialId,
          'inventory_item_id': itemId,
          'BATCH_NO': batchNo,
          'ORGANIZATION_CODE': selectedBatch?.organizationCode,
          'ITEM_CODE': _productionString(row, const ['item_code', 'itemCode', 'segment1']),
          'ITEM_NAME': _productionString(row, const ['item_description', 'item_name', 'itemName', 'description']),
          'ORIGINAL_QTY': plan,
          'TOTAL_QTY': actual,
          'TOTAL_PQTY': plan != null && actual != null ? plan - actual : null,
          'SHIFT_NAME': selectedBatch?.shiftName,
        }), byProductMaterial: row));
      }
      setState(() {
        _batchProductMaterialDetails = details;
        _batchByProductProductionRows = List<_Opm49BatchProduct>.unmodifiable(byProductProductionRows);
        final previous = _selectedBatchProduct;
        if (previous != null && previous.isByProduct) {
          _selectedBatchProduct = null;
          for (final item in _batchByProductProductionRows) {
            if (_singleProductionKey(item) == _singleProductionKey(previous)) {
              _selectedBatchProduct = item;
              break;
            }
          }
        }
        _batchByProducts = List<Map<String, dynamic>>.unmodifiable(byProductRows);
        _batchByProductsError = null;
        _byProductMaterialLoaded = true;
        _materialBatchStatus = _ingredientBatchStatus(Map<String, dynamic>.from(decoded));
        _batchIngredientsCache = List<Map<String, dynamic>>.unmodifiable(
          ingredientRows,
        );
      });
    } catch (error) {
      // Missing optional presentation data must NOT interrupt production.
      debugPrint('OPM49 optional product card details unavailable: $error');
      if (mounted && requestId == _batchProductMaterialRequestId) {
        setState(() {
          _batchByProductsError = error.toString();
          _byProductMaterialLoaded = false;
        });
      }
    } finally {
      if (mounted && requestId == _batchProductMaterialRequestId) {
        setState(() => _loadingBatchProductMaterialDetails = false);
      }
    }
  }

  // MATERIAL is scoped to Organization + Batch, not to a product.
  int? _ingredientBatchStatus(Map<String, dynamic> data) {
    final text = _productionString(data, const ['batch_status', 'batchStatus'])
        ?.trim().toUpperCase() ?? '';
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

  bool _requiresIngredientOnHandLimit(int? status) => status == 2 || status == 3;

  int? _ingredientMaterialId(Map<String, dynamic> row) =>
      _productionInt(row, const ['material_detail_id', 'materialDetailId']);

  bool _isIngredientRow(Map<String, dynamic> row) {
    final type = _productionString(row, const ['line_type', 'lineType'])
        ?.trim().toUpperCase();
    return type == '-1' || type == 'INGREDIENT';
  }

  num? _ingredientPlanQty(Map<String, dynamic> row) =>
      _productionNumber(row, const ['plan_qty', 'WIP_PLAN_QTY', 'ORIGINAL_QTY']);

  num? _pendingIngredientQty(int? id) {
    if (id == null) return null;
    for (final action in _pendingBatchProductActions) {
      if (action['action'] == 'UPDATE_QTY' && action['material_detail_id'] == id) {
        return action['plan_qty'] as num;
      }
    }
    return null;
  }

  bool _isCurrentIngredientBatch(int organizationId, String batchNo) =>
      mounted && context.read<VariableStateHandlerCubit<UserOrg>>()
          .state?.organizationId == organizationId &&
          _selectedPendingBatchNo == batchNo;

  String? _ingredientQuantityError({required Map<String, dynamic> row,
    required num qty, required int? status}) {
    if (!qty.isFinite) return 'Enter valid quantity.';
    if (!_isIngredientRow(row)) return 'Invalid ingredient line.';
    const knownStatuses = <int>{-1, 1, 2, 3, 4};
    if (status == null || !knownStatuses.contains(status)) {
      return 'Batch status unavailable. Reload the batch and try again.';
    }
    // Same quantity rules as OPM-C-36: limit WIP and Complete only.
    if (!_requiresIngredientOnHandLimit(status)) return null;
    if (qty < 0) return 'Ingredient quantity cannot be negative.';
    final stock = _productionNumber(row, const ['current_stock']);
    if (stock == null || !stock.isFinite) {
      return 'On-hand stock unavailable. Reload the batch and try again.';
    }
    final uom = _productionString(row, const ['uom'])?.trim().toUpperCase() ?? '';
    final primary = _productionString(row, const ['primary_uom'])?.trim().toUpperCase() ?? '';
    if (uom.isEmpty || primary.isEmpty || uom != primary) {
      return 'Cannot validate on-hand: quantity and stock UOM must match.';
    }
    if (qty > stock) {
      return 'Quantity cannot exceed On-hand Stock: $stock $primary';
    }
    return null;
  }

  Future<Map<String, dynamic>> _fetchIngredientMaterialSnapshot({
    required int organizationId, required String batchNo,
  }) async {
    final uri = Uri.parse('${_opmC49BaseUrl()}/ords/rpro/batch/batch_update')
        .replace(queryParameters: {
      'p_organization_id': organizationId.toString(),
      'p_batch_no': _cleanBatchNumber(batchNo),
      'ptype': 'MATERIAL',
    });
    final response = await http.get(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 30));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Ingredients API HTTP ${response.statusCode}');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map || decoded['materials'] is! List) {
      throw const FormatException('Ingredients data is missing in MATERIAL API');
    }
    final data = Map<String, dynamic>.from(decoded);
    final statusCode = int.tryParse(data['status_code']?.toString() ?? '200');
    final returnStatus = (data['return_status']?.toString() ?? '').trim().toUpperCase();
    if (statusCode != 200 || returnStatus != 'S') {
      throw Exception(data['message']?.toString() ?? 'Ingredients API failed');
    }
    final responseOrg = _productionInt(data, const ['organization_id']);
    final responseBatch = _productionString(data, const ['batch_no']);
    if ((responseOrg != null && responseOrg != organizationId) ||
        (responseBatch != null && responseBatch.trim().isNotEmpty &&
            _normalizeHandoffBatch(responseBatch) != _normalizeHandoffBatch(batchNo))) {
      throw const FormatException('Ingredients API returned a different batch');
    }
    return data;
  }

  List<Map<String, dynamic>> _ingredientRows(Map<String, dynamic> data) =>
      (data['materials'] as List).whereType<Map>()
          .map((raw) => Map<String, dynamic>.from(raw))
          .where(_isIngredientRow).toList(growable: false);

  Future<({List<Map<String, dynamic>> rows, int? status})> _fetchBatchIngredientsForSheet({
    required int organizationId, required String batchNo,
  }) async {
    // Always fetch fresh stock/status when opening or retrying the sheet.
    final data = await _fetchIngredientMaterialSnapshot(
        organizationId: organizationId, batchNo: batchNo);
    final ingredients = _ingredientRows(data);
    if (!_isCurrentIngredientBatch(organizationId, batchNo)) {
      throw StateError('Selected batch changed. Reopen Ingredients.');
    }
    _materialBatchStatus = _ingredientBatchStatus(data);
    _batchIngredientsCache = List<Map<String, dynamic>>.unmodifiable(ingredients);
    return (rows: _batchIngredientsCache!, status: _ingredientBatchStatus(data));
  }

  Future<void> _validateIngredientUpdatesBeforeSave({
    required int organizationId, required String batchNo,
    required List<Map<String, dynamic>> actions,
  }) async {
    final updates = actions.where((a) => a['action'] == 'UPDATE_QTY').toList();
    if (updates.isEmpty) return;
    final data = await _fetchIngredientMaterialSnapshot(
        organizationId: organizationId, batchNo: batchNo);
    final status = _ingredientBatchStatus(data);
    final rows = <int, Map<String, dynamic>>{};
    for (final row in _ingredientRows(data)) {
      final id = _ingredientMaterialId(row);
      if (id != null && id > 0) rows[id] = row;
    }
    for (final action in updates) {
      final id = action['material_detail_id'];
      final row = rows[id];
      final qty = num.tryParse(action['plan_qty']?.toString() ?? '');
      if (row == null || qty == null) {
        throw Exception('Ingredient $id changed or is unavailable. Reload the batch.');
      }
      final error = _ingredientQuantityError(row: row, qty: qty, status: status);
      if (error != null) {
        final code = _productionString(row, const ['item_code']) ?? '$id';
        throw Exception('$code: $error');
      }
    }
  }

  Future<bool> _editBatchIngredient(Map<String, dynamic> row, {
    required BuildContext parentSheetContext, required int organizationId,
    required String batchNo, required int? status,
  }) async {
    final id = _ingredientMaterialId(row);
    if (!_canModifyBatchProducts || !_isCurrentIngredientBatch(organizationId, batchNo) ||
        !_isIngredientRow(row) || id == null || id <= 0) return false;
    final controller = TextEditingController(text:
    (_pendingIngredientQty(id) ?? _ingredientPlanQty(row))?.toString() ?? '');
    final uom = _productionString(row, const ['uom']) ?? '';
    final primary = _productionString(row, const ['primary_uom']) ?? '';
    final stock = _productionNumber(row, const ['current_stock']);
    final name = _productionString(row, const ['item_description', 'item_name']) ?? 'Ingredient';
    final code = _productionString(row, const ['item_code']) ?? '';
    String? error;
    num? qty;
    try {
      qty = await showModalBottomSheet<num>(
        context: parentSheetContext, isScrollControlled: true,
        useSafeArea: true, showDragHandle: true,
        builder: (sheetContext) => StatefulBuilder(
          builder: (sheetContext, setModalState) => SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(18, 8, 18,
                  MediaQuery.of(sheetContext).viewInsets.bottom + 24),
              child: SingleChildScrollView(child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Edit Ingredient', style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(code, style: const TextStyle(color: _uiMuted)),
                  const SizedBox(height: 18),
                  TextField(
                    controller: controller,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    // No formatter: allow deleting decimal and digits in any order.
                    onChanged: (_) { if (error != null) setModalState(() => error = null); },
                    decoration: InputDecoration(
                      labelText: 'Quantity', suffixText: uom,
                      errorText: error, errorMaxLines: 4,
                      helperText: _requiresIngredientOnHandLimit(status)
                          ? (stock != null && stock.isFinite
                          ? 'On-hand: $stock $primary' : 'On-hand stock unavailable')
                          : null,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () async {
                      final value = num.tryParse(controller.text.trim());
                      final validation = value == null ? 'Enter valid quantity.' :
                      _ingredientQuantityError(row: row, qty: value, status: status);
                      if (validation != null) {
                        setModalState(() => error = validation);
                        return;
                      }
                      FocusManager.instance.primaryFocus?.unfocus();
                      await WidgetsBinding.instance.endOfFrame;
                      if (sheetContext.mounted) Navigator.of(sheetContext).pop(value);
                    },
                    icon: const Icon(Icons.check), label: const Text('Apply Change'),
                  ),
                ],
              )),
            ),
          ),
        ),
      );
    } finally {
      _disposeBatchEditControllersLater([controller]);
    }
    if (qty == null || !_canModifyBatchProducts ||
        !_isCurrentIngredientBatch(organizationId, batchNo)) return false;
    final validation = _ingredientQuantityError(row: row, qty: qty, status: status);
    if (validation != null) return false;
    final newQty = qty;
    setState(() {
      _pendingBatchProductActions.removeWhere((a) =>
      a['action'] == 'UPDATE_QTY' && a['material_detail_id'] == id);
      _pendingBatchProductActions.add({
        'action': 'UPDATE_QTY', 'material_detail_id': id, 'plan_qty': newQty,
      });
    });
    return true;
  }

  Widget _buildBatchIngredientCard(Map<String, dynamic> row, int index, {
    VoidCallback? onEdit,
  }) {
    final lineNo = _productionString(
      row, const ['line_no', 'line_num', 'line_number'],
    )?.trim();
    final itemCode = _productionString(
      row, const ['item_code', 'item_number', 'segment1'],
    )?.trim() ?? '';
    final description = _productionString(
      row, const ['item_description', 'item_name', 'description'],
    )?.trim() ?? '';
    final uom = _productionString(
      row, const ['uom', 'primary_uom', 'item_uom'],
    );
    final pendingQty = _pendingIngredientQty(_ingredientMaterialId(row));
    final planQty = pendingQty ?? _ingredientPlanQty(row);
    final actualQty = _productionNumber(
      row, const ['actual_qty', 'TOTAL_QTY'],
    );
    final stock = _productionNumber(
      row, const ['current_stock', 'onhand_qty', 'on_hand_qty'],
    );
    // Stock is neutral in the card; validation applies only to Ingredient Edit.

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _uiBorder),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9F1FF),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  'Line ${lineNo?.isNotEmpty == true ? lineNo : index + 1}',
                  style: const TextStyle(
                    color: _uiBlue, fontSize: 11, fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      itemCode.isEmpty ? (description.isEmpty ? 'Ingredient' : description)
                          : itemCode,
                      style: const TextStyle(
                        color: _uiNavy, fontSize: 13.5, fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (itemCode.isNotEmpty && description.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(description,
                          style: const TextStyle(
                            color: _uiMuted, fontSize: 12, height: 1.35,
                          )),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit Ingredient Quantity',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, color: _uiBlue),
              ),
            ],
          ),
          if (pendingQty != null)
            const Padding(
              padding: EdgeInsets.only(top: 5),
              child: Text('Pending Change', style: TextStyle(
                  color: _uiBlue, fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _productSelectionMetric(
                  title: 'Plan Qty',
                  value: _displayProductQuantity(planQty, uom),
                  icon: Icons.assignment_outlined,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _productSelectionMetric(
                  title: 'Actual Qty',
                  value: _displayProductQuantity(actualQty, uom),
                  icon: Icons.check_circle_outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          _productSelectionMetric(
            title: 'Current Stock',
            value: _displayProductQuantity(stock,
                _productionString(row, const ['primary_uom'])),
            icon: Icons.inventory_2_outlined,
            // Neutral display regardless of Current Stock vs Plan Qty.
          ),
        ],
      ),
    );
  }

  // Match OPM-C-36: ingredients use Active_item GET, not the legacy
  // OrgWiseStock DELETE endpoint used by the existing product picker.
  Future<List<_Opm49OrgProductItem>> _fetchActiveIngredientItems(int orgId) async {
    final uri = Uri.parse('${_opmC49BaseUrl()}/ords/rpro/invtran/orgwise_item')
        .replace(queryParameters: {'type': 'Active_item', 'orgId': '$orgId'});
    final response = await http.get(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 30));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Active Item API HTTP ${response.statusCode}');
    }
    final decoded = jsonDecode(response.body);
    List<dynamic>? raw;
    if (decoded is List) {
      raw = decoded;
    } else if (decoded is Map) {
      final data = Map<String, dynamic>.from(decoded);
      final status = _productionInt(data, const ['status_code']);
      final result = _productionString(data, const ['return_status'])?.trim().toUpperCase();
      if ((status != null && status != 200) || (result != null && result != 'S')) {
        throw Exception(data['message'] ?? 'Active Item API failed');
      }
      for (final key in const ['item_stock', 'itemStock', 'item_stock_list',
        'stock_list', 'ORG_WISE_STOCK', 'items', 'item_list', 'orgwise_item',
        'active_items', 'data', 'rows', 'result']) {
        final value = _productionField(data, [key]);
        if (value is List) { raw = value; break; }
      }
      if (raw == null) {
        for (final value in data.values) {
          if (value is List) { raw = value; break; }
        }
      }
    }
    if (raw == null) throw const FormatException('Invalid Active Item response');
    final items = <_Opm49OrgProductItem>[];
    final seen = <int>{};
    for (final entry in raw) {
      if (entry is! Map) continue;
      final row = Map<String, dynamic>.from(entry);
      final id = _productionInt(row, const ['inventoryItemId', 'inventory_item_id', 'itemId', 'ITEM_ID']);
      if (id == null || id <= 0 || !seen.add(id)) continue;
      // Prefer the exact UOM key, ignoring blank aliases as in OPM-C-36.
      String uom = '';
      for (final key in const ['UOM', 'uom', 'primary_uom_code', 'primary_uom',
        'primaryUom', 'unit_of_measure', 'uom_code']) {
        final exact = row[key];
        final value = exact is String && exact.trim().isNotEmpty &&
            exact.trim().toLowerCase() != 'null' ? exact : _productionField(row, [key]);
        if (value is String && value.trim().isNotEmpty && value.trim().toLowerCase() != 'null') {
          uom = value.trim().toUpperCase();
          break;
        }
      }
      items.add(_Opm49OrgProductItem(
        inventoryItemId: id,
        itemCode: _productionString(row, const ['itemCode', 'ITEM_CODE', 'segment1', 'item_number', 'item']) ?? '',
        itemName: _productionString(row, const ['itemName', 'ITEM_NAME', 'itemDescription', 'description']) ?? '',
        uom: uom,
      ));
    }
    items.sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));
    return items;
  }

  Future<_Opm49OrgProductItem?> _chooseOrganizationIngredient({
    required BuildContext parentSheetContext, required int organizationId,
  }) async {
    String query = '';
    var request = _fetchActiveIngredientItems(organizationId);
    return showModalBottomSheet<_Opm49OrgProductItem>(
      context: parentSheetContext, isScrollControlled: true,
      useSafeArea: true, showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setPickerState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
          child: SizedBox(
            height: MediaQuery.of(sheetContext).size.height * .65,
            child: Column(children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Align(alignment: Alignment.centerLeft,
                    child: Text('Select Ingredient', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  onChanged: (value) => setPickerState(() => query = value),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search Item Code / Name / ID',
                    border: OutlineInputBorder(), isDense: true,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(child: FutureBuilder<List<_Opm49OrgProductItem>>(
                future: request,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: SingleChildScrollView(child: Column(
                      mainAxisSize: MainAxisSize.min, children: [
                      Text('Could not load ingredients: ${snapshot.error}', textAlign: TextAlign.center),
                      TextButton(onPressed: () => setPickerState(() {
                        request = _fetchActiveIngredientItems(organizationId);
                      }), child: const Text('Retry')),
                    ],
                    )));
                  }
                  final term = query.trim().toLowerCase();
                  final items = (snapshot.data ?? const <_Opm49OrgProductItem>[])
                      .where((item) => term.isEmpty || item.label.toLowerCase().contains(term) ||
                      item.inventoryItemId.toString().contains(term)).toList();
                  if (items.isEmpty) return const Center(child: Text('No matching ingredients'));
                  return ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return ListTile(
                        leading: const Icon(Icons.inventory_2_outlined),
                        title: Text(item.label),
                        subtitle: Text('ID: ${item.inventoryItemId}  ·  UOM: ${item.uom}'),
                        onTap: () async {
                          FocusManager.instance.primaryFocus?.unfocus();
                          await WidgetsBinding.instance.endOfFrame;
                          if (sheetContext.mounted) Navigator.of(sheetContext).pop(item);
                        },
                      );
                    },
                  );
                },
              )),
            ]),
          ),
        ),
      ),
    );
  }

  Future<bool> _addOrEditBatchIngredient({
    required BuildContext parentSheetContext, required int organizationId,
    required String batchNo, _Opm49AddedIngredient? editing,
  }) async {
    if (!_canModifyBatchProducts || !_isCurrentIngredientBatch(organizationId, batchNo)) return false;
    _Opm49OrgProductItem? selected = editing?.item;
    final controller = TextEditingController(text: editing?.planQty.toString() ?? '');
    String? error;
    _Opm49AddedIngredient? result;
    try {
      result = await showModalBottomSheet<_Opm49AddedIngredient>(
        context: parentSheetContext, isScrollControlled: true,
        useSafeArea: true, showDragHandle: true,
        builder: (sheetContext) => StatefulBuilder(
          builder: (sheetContext, setModalState) => SafeArea(top: false, child: Padding(
            padding: EdgeInsets.fromLTRB(18, 8, 18, MediaQuery.of(sheetContext).viewInsets.bottom + 18),
            child: SingleChildScrollView(child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(editing == null ? 'Add Ingredient' : 'Edit Pending Ingredient',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text('Batch $batchNo', style: const TextStyle(color: _uiMuted)),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: editing != null ? null : () async {
                    final item = await _chooseOrganizationIngredient(
                        parentSheetContext: sheetContext, organizationId: organizationId);
                    if (item != null && sheetContext.mounted) {
                      setModalState(() { selected = item; error = null; });
                    }
                  },
                  icon: const Icon(Icons.inventory_2_outlined),
                  label: Text(selected?.label ?? 'Select Ingredient', maxLines: 2, overflow: TextOverflow.ellipsis),
                ),
                if (selected != null) Text('Inventory Item ID: ${selected!.inventoryItemId}',
                    style: const TextStyle(color: _uiMuted, fontSize: 12)),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: TextField(
                    controller: controller,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(labelText: 'Plan Qty', border: OutlineInputBorder()),
                  )),
                  const SizedBox(width: 10),
                  Expanded(child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'UOM', border: OutlineInputBorder()),
                    child: Text(selected?.uom.isNotEmpty == true ? selected!.uom : '-',
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  )),
                ]),
                if (error != null) Padding(padding: const EdgeInsets.only(top: 10),
                    child: Text(error!, style: const TextStyle(color: Colors.red))),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () async {
                    final item = selected;
                    final qty = num.tryParse(controller.text.trim());
                    // OPM-C-36 ADD_INGREDIENT validates selection, finite Qty
                    // and UOM. On-hand validation is for existing UPDATE_QTY lines.
                    if (item == null || qty == null || !qty.isFinite || item.uom.trim().isEmpty) {
                      setModalState(() => error = item == null ? 'Please select an Ingredient Item.'
                          : qty == null || !qty.isFinite ? 'Enter valid Plan Qty.'
                          : 'UOM not found for the selected item.');
                      return;
                    }
                    FocusManager.instance.primaryFocus?.unfocus();
                    await WidgetsBinding.instance.endOfFrame;
                    if (sheetContext.mounted) Navigator.of(sheetContext).pop(
                        _Opm49AddedIngredient(item: item, planQty: qty));
                  },
                  icon: Icon(editing == null ? Icons.add : Icons.check),
                  label: Text(editing == null ? 'Add Ingredient' : 'Apply Change'),
                ),
              ],
            )),
          )),
        ),
      );
    } finally {
      _disposeBatchEditControllersLater([controller]);
    }
    final added = result;
    if (added == null || !_canModifyBatchProducts ||
        !_isCurrentIngredientBatch(organizationId, batchNo)) return false;
    final id = added.item.inventoryItemId;
    setState(() {
      _pendingBatchProductActions.removeWhere((a) =>
      a['action'] == 'ADD_INGREDIENT' && a['inventory_item_id'] == id);
      _pendingAddedBatchIngredients[id] = added;
      _pendingBatchProductActions.add({
        'action': 'ADD_INGREDIENT',
        'inventory_item_id': id,
        'plan_qty': added.planQty,
        'uom': added.item.uom.trim().toUpperCase(),
      });
    });
    return true;
  }

  void _removePendingBatchIngredient(int id) {
    if (!_canModifyBatchProducts) return;
    setState(() {
      _pendingAddedBatchIngredients.remove(id);
      _pendingBatchProductActions.removeWhere((a) =>
      a['action'] == 'ADD_INGREDIENT' && a['inventory_item_id'] == id);
    });
  }

  Widget _buildPendingBatchIngredientCard(_Opm49AddedIngredient ingredient, {
    required VoidCallback? onEdit, required VoidCallback? onRemove,
  }) => Card(
    color: const Color(0xFFFFF7EB),
    child: Padding(padding: const EdgeInsets.all(10), child: Row(children: [
      const Icon(Icons.add_circle_outline, color: Color(0xFFC0761A)),
      const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(ingredient.item.label, style: const TextStyle(fontWeight: FontWeight.w700)),
        Text('Plan Qty: ${ingredient.planQty} ${ingredient.item.uom}'),
        const Text('Pending Save', style: TextStyle(color: Color(0xFFC0761A), fontSize: 11)),
      ])),
      IconButton(tooltip: 'Edit pending ingredient', onPressed: onEdit,
          icon: const Icon(Icons.edit_outlined, color: _uiBlue)),
      IconButton(tooltip: 'Remove pending ingredient', onPressed: onRemove,
          icon: const Icon(Icons.delete_outline, color: Colors.red)),
    ])),
  );

  Future<void> _showBatchIngredients(_Opm49BatchProduct product) async {
    final organizationId = context
        .read<VariableStateHandlerCubit<UserOrg>>()
        .state?.organizationId;
    final batchNo = _selectedPendingBatchNo;
    if (organizationId == null || organizationId <= 0 ||
        batchNo == null || batchNo.trim().isEmpty) {
      _showMessage('Please select an Organization and Batch first.');
      return;
    }

    // Captured parameters ensure the sheet stays on the originally tapped
    // batch even if a later refresh changes the underlying screen data.
    Future<({List<Map<String, dynamic>> rows, int? status})> request = _fetchBatchIngredientsForSheet(
      organizationId: organizationId,
      batchNo: batchNo,
    );
    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => FractionallySizedBox(
          heightFactor: 0.80,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 12, 14),
                child: Row(
                  children: [
                    const Icon(Icons.science_outlined, color: _uiBlue, size: 25),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Batch Ingredients',
                              style: TextStyle(color: _uiNavy,
                                  fontSize: 18, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text('Batch $batchNo · ${product.label}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: _uiMuted, fontSize: 12)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: _uiBorder),
              Expanded(
                child: FutureBuilder<({List<Map<String, dynamic>> rows, int? status})>(
                  future: request,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.error_outline_rounded,
                                  color: Color(0xFFB32635), size: 34),
                              const SizedBox(height: 12),
                              Text('Could not load ingredients.\n${snapshot.error}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: _uiMuted)),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: () => setSheetState(() {
                                  request = _fetchBatchIngredientsForSheet(
                                    organizationId: organizationId,
                                    batchNo: batchNo,
                                  );
                                }),
                                icon: const Icon(Icons.refresh_rounded),
                                label: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    final ingredients = snapshot.data?.rows ?? const <Map<String, dynamic>>[];
                    final ingredientStatus = snapshot.data?.status;
                    final pendingIngredients = _pendingAddedBatchIngredients.values.toList();
                    final canEdit = _canModifyBatchProducts;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 13, 18, 8),
                          child: Row(
                            children: [
                              Expanded(child: OutlinedButton.icon(
                                onPressed: !canEdit ? null : () async {
                                  final changed = await _addOrEditBatchIngredient(
                                    parentSheetContext: sheetContext,
                                    organizationId: organizationId, batchNo: batchNo,
                                  );
                                  if (changed && sheetContext.mounted) setSheetState(() {});
                                },
                                icon: const Icon(Icons.add_circle_outline),
                                label: const Text('Add Ingredient'),
                              )),
                              const SizedBox(width: 8),
                              _smallTag('${ingredients.length + pendingIngredients.length} items'),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                            itemCount: ingredients.isEmpty && pendingIngredients.isEmpty
                                ? 1 : ingredients.length + pendingIngredients.length,
                            itemBuilder: (context, index) {
                              if (ingredients.isEmpty && pendingIngredients.isEmpty) {
                                return const Padding(padding: EdgeInsets.all(24),
                                    child: Text('No ingredient lines found. Tap Add Ingredient.',
                                        textAlign: TextAlign.center, style: TextStyle(color: _uiMuted)));
                              }
                              if (index >= ingredients.length) {
                                final pending = pendingIngredients[index - ingredients.length];
                                return _buildPendingBatchIngredientCard(pending,
                                  onEdit: !canEdit ? null : () async {
                                    final changed = await _addOrEditBatchIngredient(
                                      parentSheetContext: sheetContext, organizationId: organizationId,
                                      batchNo: batchNo, editing: pending,
                                    );
                                    if (changed && sheetContext.mounted) setSheetState(() {});
                                  },
                                  onRemove: !canEdit ? null : () {
                                    _removePendingBatchIngredient(pending.item.inventoryItemId);
                                    if (sheetContext.mounted) setSheetState(() {});
                                  },
                                );
                              }
                              final row = ingredients[index];
                              final id = _ingredientMaterialId(row);
                              return _buildBatchIngredientCard(row, index,
                                onEdit: !_canModifyBatchProducts || id == null || id <= 0
                                    ? null : () async {
                                  final changed = await _editBatchIngredient(row,
                                    parentSheetContext: sheetContext,
                                    organizationId: organizationId,
                                    batchNo: batchNo,
                                    status: ingredientStatus,
                                  );
                                  if (changed && sheetContext.mounted) setSheetState(() {});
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
              if (_hasPendingBatchProductChanges && _canModifyBatchProducts)
                SafeArea(top: false, child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text('${_pendingBatchProductActions.length} unsaved material change(s)',
                        style: const TextStyle(color: _uiMuted, fontSize: 12)),
                    const SizedBox(height: 8),
                    Row(children: [
                      Expanded(child: OutlinedButton(
                        onPressed: () => Navigator.of(sheetContext).pop('discard'),
                        child: const Text('Discard'),
                      )),
                      const SizedBox(width: 10),
                      Expanded(child: FilledButton.icon(
                        onPressed: () => Navigator.of(sheetContext).pop('save'),
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Save Changes'),
                      )),
                    ]),
                  ]),
                )),
            ],
          ),
        ),
      ),
    );
    // Close the list sheet before displaying the existing confirmation/API messages.
    if (!mounted || !_isCurrentIngredientBatch(organizationId, batchNo)) return;
    if (action == 'save') await _savePendingBatchProductChanges();
    if (action == 'discard') await _discardPendingBatchProductChanges();
  }

  Map<String, dynamic>? _materialDetailsFor(_Opm49BatchProduct item) {
    if (item.isByProduct) return item.byProductMaterial;
    final materialId = item.materialDetailId;
    if (materialId != null && materialId > 0) {
      final match = _batchProductMaterialDetails['m:$materialId'];
      if (match != null) return match;
    }
    final itemId = item.inventoryItemId;
    return itemId == null ? null : _batchProductMaterialDetails['i:$itemId'];
  }

  dynamic _materialDetailField(Map<String, dynamic>? row, String key) =>
      row == null ? null : (row[key] ?? row[key.toUpperCase()]);

  num? _materialDetailNumber(Map<String, dynamic>? row, String key) {
    final raw = _materialDetailField(row, key);
    if (raw is num) return raw;
    return num.tryParse(raw?.toString() ?? '');
  }

  // Use the same saved Plan Qty for the card and production eligibility.
  // Never use remaining quantity (TOTAL_PQTY) or treat a missing value as zero.
  num? _batchProductPlanQty(_Opm49BatchProduct product) {
    final details = _materialDetailsFor(product);
    return _materialDetailNumber(details, 'WIP_PLAN_QTY') ??
        _materialDetailNumber(details, 'plan_qty') ??
        _materialDetailNumber(details, 'ORIGINAL_QTY') ??
        product.row.originalQty;
  }

  bool _isZeroPlanProduct(_Opm49BatchProduct product) =>
      _batchProductPlanQty(product) == 0;

  // Zero-plan Byproducts can still be produced if explicitly confirmed.
  // They remain optional; ordinary zero-plan Products keep the old rule.
  bool _isUnconfirmedZeroPlanOutput(_Opm49BatchProduct product) =>
      _isZeroPlanProduct(product) &&
          !_isConfirmedProductionPending(product) &&
          !_submittedProductionProductKeys.contains(_singleProductionKey(product));

  num _suggestedProductionGoodQty(_Opm49BatchProduct product) {
    final plan = _batchProductPlanQty(product);
    if (plan == 0) return 0;
    final pending = product.row.totalPQty;
    final details = _materialDetailsFor(product);
    final actual = _materialDetailNumber(details, 'actual_qty') ??
        product.row.totalQty;
    // A known fully produced line must not be prefilled with its full plan.
    if (plan != null && actual != null && plan <= actual) return 0;
    if (pending != null && pending.isFinite && pending > 0) return pending;
    // Some PRODUCTION responses omit TOTAL_PQTY or supply zero despite
    // remaining planned quantity. Use the MATERIAL plan and actual instead.
    if (plan != null && plan.isFinite && actual != null && actual.isFinite) {
      final remaining = plan - actual;
      return remaining > 0 ? remaining : 0;
    }
    // Do not guess a remaining quantity when actual production is unknown.
    return 0;
  }

  String _displayProductNumber(num? value, {int decimalPlaces = 2}) {
    if (value == null) return '—';
    final formatted = value.toStringAsFixed(decimalPlaces);
    // Keep whole-number quantities looking like the supplied reference.
    return formatted.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String _displayProductQuantity(num? value, String? uom) {
    final quantity = _displayProductNumber(value);
    if (value == null) return quantity;
    final unit = (uom ?? '').trim();
    return unit.isEmpty ? quantity : '$quantity $unit';
  }


  // ============================================================
  // OPM-C-36 equivalent Product Edit + Add + Pending Save workflow
  // ============================================================
  void _clearStagedBatchProductActions() {
    _pendingBatchProductActions.clear();
    _pendingAddedBatchIngredients.clear();
    _pendingAddedBatchProducts.clear();
    _pendingEditedBatchProducts.clear();
    _pendingAddedBatchByProducts.clear();
    _pendingEditedBatchByProducts.clear();
  }

  bool _checkProductChangeAllowed() {
    if (!_canModifyBatchProducts) {
      _showMessage('Finish or verify ongoing Production submission first.');
      return false;
    }
    final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    if (org?.organizationId == null || _selectedPendingBatchNo == null ||
        _selectedPendingBatchNo!.isEmpty) {
      _showMessage('Please select Organization and Batch first.');
      return false;
    }
    return true;
  }

  // Shared Product and Byproduct item source. Preserve the existing
  // Add Product OrgWiseStock DELETE API contract.
  Future<bool> _fetchOrganizationProductItems({bool force = false}) {
    final orgId = context.read<VariableStateHandlerCubit<UserOrg>>()
        .state?.organizationId;
    if (orgId == null || orgId <= 0) return Future.value(false);
    if (_organizationItemsInFlight != null) return _organizationItemsInFlight!;
    if (!force && _organizationProductItemsOrgId == orgId &&
        _organizationProductItems.isNotEmpty) return Future.value(true);
    final generation = _organizationItemGeneration;
    final future = _requestOrganizationProductItems(orgId, generation);
    _organizationItemsInFlight = future;
    return future.whenComplete(() {
      if (generation == _organizationItemGeneration) {
        _organizationItemsInFlight = null;
      }
    });
  }

  Future<bool> _requestOrganizationProductItems(int orgId, int generation) async {
    setState(() {
      _organizationProductItemsError = null;
    });
    try {
      final uri = Uri.parse(
        '${_opmC49BaseUrl()}/ords/rpro/invtran/OrgWiseStock',
      ).replace(queryParameters: {'orgId': '$orgId'});
      final response = await http.delete(
        uri,
        headers: const {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 30));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('OrgWiseStock HTTP ${response.statusCode}');
      }
      final decoded = jsonDecode(response.body);
      List<dynamic> raw = [];
      if (decoded is List) {
        raw = decoded;
      } else if (decoded is Map) {
        for (final key in const [
          'item_stock', 'itemStock', 'item_stock_list', 'stock_list',
          'ORG_WISE_STOCK', 'items', 'data', 'rows', 'result',
        ]) {
          final value = _productionField(Map<String, dynamic>.from(decoded), [key]);
          if (value is List) { raw = value; break; }
        }
        if (raw.isEmpty) {
          for (final value in decoded.values) {
            if (value is List) { raw = value; break; }
          }
        }
      }
      final items = <_Opm49OrgProductItem>[];
      final seen = <int>{};
      for (final entry in raw) {
        if (entry is! Map) continue;
        final row = Map<String, dynamic>.from(entry);
        final itemId = _productionInt(row, const [
          'inventory_item_id', 'inventoryItemId', 'itemId', 'ITEM_ID',
        ]);
        if (itemId == null || itemId <= 0 || !seen.add(itemId)) continue;
        items.add(_Opm49OrgProductItem(
          inventoryItemId: itemId,
          itemCode: _productionString(row, const [
            'itemCode', 'ITEM_CODE', 'segment1', 'item_number',
          ]) ?? '',
          itemName: _productionString(row, const [
            'itemName', 'ITEM_NAME', 'itemDescription', 'description',
          ]) ?? '',
          uom: _productionString(row, const [
            'uom', 'primary_uom_code', 'primaryUom', 'PRIMARY_UOM',
          ]) ?? '',
        ));
      }
      items.sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));
      if (!mounted || generation != _organizationItemGeneration ||
          context.read<VariableStateHandlerCubit<UserOrg>>()
              .state?.organizationId != orgId) return false;
      setState(() {
        _organizationProductItems = items;
        _organizationProductItemsOrgId = orgId;
        _organizationProductItemsError = items.isEmpty
            ? 'No organization products were returned.' : null;
      });
      return items.isNotEmpty;
    } catch (error) {
      if (mounted && generation == _organizationItemGeneration &&
          context.read<VariableStateHandlerCubit<UserOrg>>()
              .state?.organizationId == orgId) {
        setState(() {
          _organizationProductItemsError = error.toString();
        });
        _showMessage('Could not load product items: $error');
      }
      return false;
    }
  }

  Future<_Opm49OrgProductItem?> _chooseOrganizationProduct({bool byProduct = false}) async {
    final orgId = context.read<VariableStateHandlerCubit<UserOrg>>().state?.organizationId;
    if (orgId == null || orgId <= 0) return null;
    final generation = _organizationItemGeneration;
    if (!byProduct && (!await _fetchOrganizationProductItems() || !mounted)) return null;
    if (!mounted || generation != _organizationItemGeneration) return null;
    Future<bool> ready = _fetchOrganizationProductItems();
    String query = '';
    return showModalBottomSheet<_Opm49OrgProductItem>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => FutureBuilder<bool>(
          future: ready,
          builder: (sheetContext, snapshot) {
            final term = query.trim().toLowerCase();
            final visible = _organizationProductItems.where((item) =>
            term.isEmpty || item.label.toLowerCase().contains(term) ||
                item.inventoryItemId.toString().contains(term)).toList();
            return SizedBox(
              height: MediaQuery.of(sheetContext).size.height * .7,
              child: Column(children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                  child: Align(alignment: Alignment.centerLeft,
                      child: Text(byProduct ? 'Select Byproduct' : 'Select Product', style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800))),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    onChanged: (text) => setSheetState(() => query = text),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search_rounded),
                      hintText: 'Search Item Code / Name / ID',
                      border: OutlineInputBorder(), isDense: true,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(child: generation != _organizationItemGeneration
                    ? const Center(child: Text('Organization changed. Reopen the item picker.'))
                    : snapshot.connectionState != ConnectionState.done
                    ? const Center(child: CircularProgressIndicator())
                    : snapshot.hasError || snapshot.data != true
                    ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(_organizationProductItemsError ?? 'Unable to load items.'),
                  TextButton.icon(
                    icon: const Icon(Icons.refresh), label: const Text('Retry'),
                    onPressed: () => setSheetState(() {
                      ready = _fetchOrganizationProductItems(force: true);
                    }),
                  ),
                ]))
                    : visible.isEmpty
                    ? Center(child: Text(byProduct ? 'No matching byproducts' : 'No matching products'))
                    : ListView.separated(
                  itemCount: visible.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final item = visible[i];
                    return ListTile(
                      leading: const Icon(Icons.inventory_2_outlined),
                      title: Text(item.label),
                      subtitle: Text('ID: ${item.inventoryItemId}    UOM: ${item.uom}'),
                      onTap: () => Navigator.pop(sheetContext, item),
                    );
                  },
                )),
              ]),
            );
          },
        ),
      ),
    );
  }

  void _disposeBatchEditControllersLater(List<TextEditingController> controllers) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 350), () {
        for (final controller in controllers) { controller.dispose(); }
      });
    });
  }

  Future<void> _editExistingBatchProduct(_Opm49BatchProduct product) async {
    if (!_checkProductChangeAllowed()) return;
    final details = _materialDetailsFor(product);
    final id = product.materialDetailId ??
        (details == null ? null : _productionInt(details,
            const ['material_detail_id', 'materialDetailId']));
    if (id == null || id <= 0 || details == null) {
      _showMessage('Product material details have not loaded. Try again.');
      return;
    }
    final originalQty = _materialDetailNumber(details, 'WIP_PLAN_QTY') ??
        _materialDetailNumber(details, 'plan_qty') ??
        _materialDetailNumber(details, 'ORIGINAL_QTY') ?? product.originalQty;
    final originalCost = _materialDetailNumber(details, 'cost_alloc');
    if (originalCost == null) {
      _showMessage('Cost Allocation is missing from the MATERIAL API.');
      return;
    }
    final edited = _pendingEditedBatchProducts[id];
    final qtyController = TextEditingController(
      text: _displayProductNumber(edited?['plan_qty'] ?? originalQty, decimalPlaces: 5),
    );
    final costController = TextEditingController(
      text: _displayProductNumber(edited?['cost_alloc'] ?? originalCost, decimalPlaces: 6),
    );
    String? error;
    final result = await showModalBottomSheet<Map<String, num>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(18, 8, 18,
              MediaQuery.of(sheetContext).viewInsets.bottom + 18),
          child: SingleChildScrollView(child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Edit Product', style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(product.label, style: const TextStyle(color: _uiMuted)),
              const SizedBox(height: 18),
              TextField(
                controller: qtyController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Quantity', border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: costController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Cost Allocation', border: OutlineInputBorder(),
                ),
              ),
              if (error != null) Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(error!, style: const TextStyle(color: Colors.red)),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  final qty = num.tryParse(qtyController.text.trim());
                  final allocation = double.tryParse(costController.text.trim());
                  String? validation;
                  if (qty == null || !qty.isFinite || qty < 0) {
                    validation = 'Plan Qty must be zero or greater.';
                  } else if (allocation == null || !allocation.isFinite ||
                      allocation < 0 || allocation > 1) {
                    validation = 'Cost Allocation must be between 0 and 1.';
                  }
                  if (validation != null) {
                    setSheetState(() => error = validation);
                  } else {
                    FocusManager.instance.primaryFocus?.unfocus();
                    Navigator.pop(sheetContext, <String, num>{
                      'plan_qty': qty!, 'cost_alloc': allocation!,
                    });
                  }
                },
                icon: const Icon(Icons.save_outlined),
                label: const Text('Update Product'),
              ),
            ],
          )),
        ),
      ),
    );
    _disposeBatchEditControllersLater([qtyController, costController]);
    if (result == null || !mounted) return;
    setState(() {
      _pendingBatchProductActions.removeWhere((a) =>
      (a['action'] == 'UPDATE_PRODUCT' || a['action'] == 'PRODUCT_CHANGE') &&
          ((a['material_detail_id'] == id) || (a['old_material_detail_id'] == id)));
      _pendingEditedBatchProducts[id] = result;
      _pendingBatchProductActions.add({
        'action': 'UPDATE_PRODUCT',
        'material_detail_id': id,
        'plan_qty': result['plan_qty'],
        'cost_alloc': result['cost_alloc'],
      });
    });
  }

  Future<void> _addOrEditBatchProduct({_Opm49AddedProduct? editing,
    bool byProduct = false, int? byProductDraftId}) async {
    if (!_checkProductChangeAllowed()) return;
    final orgId = context.read<VariableStateHandlerCubit<UserOrg>>().state!.organizationId!;
    final batchNo = _selectedPendingBatchNo!;
    final productName = byProduct ? 'Byproduct' : 'Product';
    final pending = byProduct ? _pendingAddedBatchByProducts : _pendingAddedBatchProducts;
    // Only regular Products have a Pending Batch restriction.
    if (!byProduct && _materialBatchStatus != null && _materialBatchStatus != 1) {
      _showMessage('$productName can only be added to a Pending Batch (status 1).');
      return;
    }
    // Byproduct forms open immediately; both pickers use the same preloaded
    // organization item list and join the same in-flight request if needed.
    if (!byProduct && (!await _fetchOrganizationProductItems() || !mounted ||
        !_isCurrentIngredientBatch(orgId, batchNo))) return;
    if (!_isCurrentIngredientBatch(orgId, batchNo) || !_canModifyBatchProducts) return;
    _Opm49OrgProductItem? selected = editing?.item;
    final qtyController = TextEditingController(
      text: editing == null ? '' : (byProduct ? editing.planQty.toString() : _displayProductNumber(editing.planQty, decimalPlaces: 5)),
    );
    final costController = TextEditingController(
      text: editing == null ? '' : editing.costAlloc.toString(),
    );
    String? error;
    final newProduct = await showModalBottomSheet<_Opm49AddedProduct>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(18, 8, 18,
              MediaQuery.of(sheetContext).viewInsets.bottom + 18),
          child: SingleChildScrollView(child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(editing == null ? 'Add $productName' : 'Edit Pending $productName',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () async {
                  final result = await _chooseOrganizationProduct(byProduct: byProduct);
                  if (result != null && sheetContext.mounted) {
                    setSheetState(() {
                      selected = result;
                      error = null;
                    });
                  }
                },
                icon: const Icon(Icons.inventory_2_outlined),
                label: Text(selected?.label ?? 'Select $productName',
                    maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
              if (selected != null) Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('Item ID: ${selected!.inventoryItemId}  ·  UOM: ${selected!.uom}',
                    style: const TextStyle(color: _uiMuted, fontSize: 12)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: qtyController,
                keyboardType: TextInputType.numberWithOptions(decimal: true, signed: byProduct),
                decoration: InputDecoration(
                  labelText: 'Quantity', suffixText: byProduct ? selected?.uom : null, border: const OutlineInputBorder(),
                ),
              ),
              if (!byProduct) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: costController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Cost Allocation', hintText: '0.3000',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
              if (error != null) Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(error!, style: const TextStyle(color: Colors.red)),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () async {
                  final item = selected;
                  final qty = num.tryParse(qtyController.text.trim());
                  final allocation = byProduct ? 0.0 : double.tryParse(costController.text.trim());
                  String? validation;
                  if (item == null) {
                    validation = 'Please select a $productName.';
                  } else if (!byProduct &&
                      (_batchProducts.any((p) => p.inventoryItemId == item.inventoryItemId) ||
                          _batchProductMaterialDetails.values.any((row) =>
                          _productionInt(row, const ['inventory_item_id', 'inventoryItemId']) ==
                              item.inventoryItemId))) {
                    validation = '$productName exists in the batch. Edit it instead.';
                  } else if (!byProduct && pending.containsKey(item.inventoryItemId) &&
                      item.inventoryItemId != editing?.item.inventoryItemId) {
                    validation = '$productName is already pending.';
                  } else if (qty == null || !qty.isFinite || (!byProduct && qty <= 0)) {
                    validation = byProduct ? 'Enter a valid Plan Qty.' : 'Plan Qty must be greater than zero.';
                  } else if (!byProduct && item.uom.trim().isEmpty) {
                    validation = 'UOM is missing for selected $productName.';
                  } else if (allocation == null || !allocation.isFinite ||
                      allocation < 0 || allocation > 1) {
                    validation = 'Cost Allocation must be between 0 and 1.';
                  }
                  if (validation != null) {
                    setSheetState(() => error = validation);
                  } else {
                    FocusManager.instance.primaryFocus?.unfocus();
                    await WidgetsBinding.instance.endOfFrame;
                    if (!sheetContext.mounted) return;
                    Navigator.pop(sheetContext, _Opm49AddedProduct(
                      item: item!, planQty: qty!, costAlloc: allocation!,
                    ));
                  }
                },
                icon: const Icon(Icons.add_circle_outline),
                label: Text(editing == null ? 'Add $productName' : 'Update $productName'),
              ),
            ],
          )),
        ),
      ),
    );
    _disposeBatchEditControllersLater([qtyController, costController]);
    if (newProduct == null || !_isCurrentIngredientBatch(orgId, batchNo) ||
        !_canModifyBatchProducts) return;
    setState(() {
      if (byProduct) {
        final draftId = byProductDraftId ?? ++_nextByProductDraftId;
        _pendingAddedBatchByProducts[draftId] = newProduct;
        _pendingBatchProductActions.removeWhere((action) =>
        action['action'] == 'ADD_PRODUCT' && action['line_type'] == 2 &&
            action['_local_byproduct_draft_id'] == draftId);
        _pendingBatchProductActions.add({
          'action': 'ADD_PRODUCT',
          'line_type': 2,
          '_local_byproduct_draft_id': draftId,
          'inventory_item_id': newProduct.item.inventoryItemId,
          'plan_qty': newProduct.planQty,
          'uom': newProduct.item.uom.trim().toUpperCase(),
          'cost_alloc': 0.0,
        });
        return;
      }
      _pendingBatchProductActions.removeWhere((action) =>
      action['action'] == 'ADD_PRODUCT' &&
          (action['line_type'] == 2) == byProduct &&
          (action['inventory_item_id'] == editing?.item.inventoryItemId ||
              action['inventory_item_id'] == newProduct.item.inventoryItemId));
      if (editing != null) {
        pending.remove(editing.item.inventoryItemId);
      }
      pending[newProduct.item.inventoryItemId] = newProduct;
      _pendingBatchProductActions.add({
        'action': 'ADD_PRODUCT',
        if (byProduct) 'line_type': 2,
        'inventory_item_id': newProduct.item.inventoryItemId,
        'plan_qty': newProduct.planQty,
        'uom': newProduct.item.uom.trim().toUpperCase(),
        'cost_alloc': newProduct.costAlloc,
      });
    });
  }

  void _removePendingBatchProduct(int itemId, {bool byProduct = false}) {
    if (!_canModifyBatchProducts) return;
    setState(() {
      (byProduct ? _pendingAddedBatchByProducts : _pendingAddedBatchProducts).remove(itemId);
      _pendingBatchProductActions.removeWhere((action) =>
      action['action'] == 'ADD_PRODUCT' &&
          (action['line_type'] == 2) == byProduct &&
          (byProduct ? action['_local_byproduct_draft_id'] == itemId :
          action['inventory_item_id'] == itemId));
    });
  }

  Widget _buildPendingBatchProductCard(_Opm49AddedProduct item,
      {bool byProduct = false, int? byProductDraftId}) {
    return Card(
      color: const Color(0xFFFFF7EB),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(children: [
          const Icon(Icons.add_circle_outline, color: Color(0xFFC0761A)),
          const SizedBox(width: 8),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.item.label, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text('Plan Qty: ${_displayProductQuantity(item.planQty, item.item.uom)}'),
              if (!byProduct) Text('Cost Allocation: ${item.costAlloc.toStringAsFixed(4)}'),
              const Text('Pending Save', style: TextStyle(
                  color: Color(0xFFC0761A), fontSize: 11)),
            ],
          )),
          IconButton(
            tooltip: byProduct ? 'Edit pending byproduct' : 'Edit pending product',
            onPressed: _canModifyBatchProducts
                ? () => _addOrEditBatchProduct(editing: item, byProduct: byProduct,
                byProductDraftId: byProductDraftId) : null,
            icon: const Icon(Icons.edit_outlined, color: _uiBlue),
          ),
          IconButton(
            tooltip: byProduct ? 'Remove pending byproduct' : 'Remove pending product',
            onPressed: _canModifyBatchProducts
                ? () => _removePendingBatchProduct(byProductDraftId ?? item.item.inventoryItemId,
                byProduct: byProduct) : null,
            icon: const Icon(Icons.delete_outline, color: Colors.red),
          ),
        ]),
      ),
    );
  }

  bool _validateBatchProductCostAllocation() {
    if (_pendingBatchProductActions.isEmpty) return false;
    if (_batchProductMaterialDetails.isEmpty) {
      _showMessage('Load Batch MATERIAL product details before saving changes.');
      return false;
    }
    // MATERIAL contains all batch products, including finished lines omitted
    // from PRODUCTION's remaining-quantity list. Every cost share counts.
    final productRows = <Map<String, dynamic>>[];
    final seen = <String>{};
    for (final entry in _batchProductMaterialDetails.entries) {
      final row = entry.value;
      final materialId = _productionInt(row,
          const ['material_detail_id', 'materialDetailId']);
      final itemId = _productionInt(row,
          const ['inventory_item_id', 'inventoryItemId']);
      final key = materialId != null && materialId > 0
          ? 'm:$materialId' : 'i:${itemId ?? 0}';
      if (seen.add(key)) productRows.add(row);
    }
    double total = 0;
    for (final row in productRows) {
      final allocation = _materialDetailNumber(row, 'cost_alloc');
      if (allocation == null) {
        _showMessage('Cost Allocation is missing for a MATERIAL product.');
        return false;
      }
      final id = _productionInt(row, const ['material_detail_id', 'materialDetailId']);
      final edited = id == null ? null : _pendingEditedBatchProducts[id];
      total += (edited?['cost_alloc'] ?? allocation).toDouble();
    }
    for (final product in _pendingAddedBatchProducts.values) {
      total += product.costAlloc;
    }
    if (!total.isFinite || (total - 1.0).abs() > .000001) {
      _showMessage('Total Product Cost Allocation must be 1.0000. '
          'Current total: ${total.toStringAsFixed(6)}.');
      return false;
    }
    return true;
  }

  Future<void> _savePendingBatchProductChanges() async {
    if (!_checkProductChangeAllowed() || !_hasPendingBatchProductChanges) return;
    final hasProductChanges = _pendingBatchProductActions.any((a) =>
    a['line_type'] != 2 && a['action'] != 'UPDATE_QTY' && a['action'] != 'ADD_INGREDIENT');
    if (hasProductChanges && !_validateBatchProductCostAllocation()) return;
    final orgId = context.read<VariableStateHandlerCubit<UserOrg>>()
        .state?.organizationId;
    final batchNo = _selectedPendingBatchNo;
    if (orgId == null || batchNo == null) return;
    final approved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Save Material Changes?'),
        content: Text('${_pendingBatchProductActions.length} Product / Byproduct / Ingredient change(s) '
            'will be submitted to Batch $batchNo.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Save Changes')),
        ],
      ),
    );
    if (!mounted || approved != true || !_canModifyBatchProducts ||
        !_isCurrentIngredientBatch(orgId, batchNo)) return;
    setState(() => _savingBatchProductChanges = true);
    try {
      // Local draft IDs never leave the screen or enter the ORDS payload.
      final actions = _pendingBatchProductActions.map((a) =>
      Map<String, dynamic>.from(a)..remove('_local_byproduct_draft_id')).toList();
      await _validateIngredientUpdatesBeforeSave(
          organizationId: orgId, batchNo: batchNo, actions: actions);
      if (!_isCurrentIngredientBatch(orgId, batchNo)) return;
      final uri = Uri.parse('${_opmC49BaseUrl()}/ords/rpro/batch/batch_update');
      final body = <String, dynamic>{
        'organization_id': orgId,
        'batch_no': _cleanBatchNumber(batchNo),
        'user_name': loggedUser.userId.toString(),
        'actions': actions,
      };
      final response = await http.post(
        uri,
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 45));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Batch Update HTTP ${response.statusCode}');
      }
      if (response.body.trim().isEmpty) {
        throw const FormatException('Batch Update returned an empty response. Verify before retry.');
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map) {
        throw const FormatException('Batch Update returned a non-JSON-object response.');
      }
      final returnStatus = decoded['return_status']?.toString().trim().toUpperCase() ?? '';
      final statusCode = int.tryParse(decoded['status_code']?.toString() ?? '200');
      if ((actions.any((a) => a['action'] == 'UPDATE_QTY' ||
          a['action'] == 'ADD_INGREDIENT' || a['line_type'] == 2) && returnStatus != 'S') ||
          (returnStatus.isNotEmpty && returnStatus != 'S') ||
          (statusCode != null && statusCode != 200)) {
        throw Exception(decoded['message']?.toString() ?? 'Batch Update failed');
      }
      if (!mounted) return;
      setState(() { _clearStagedBatchProductActions(); });
      _showMessage(actions.any((a) => a['line_type'] == 2)
          ? 'Success! By Product changes saved. Refreshing batch...'
          : 'Material changes saved successfully. Refreshing batch...');
      if (!hasProductChanges) {
        // Ingredient/Byproduct-only saves must not reset the Production form.
        setState(() {
          _batchIngredientsCache = null;
          _materialBatchStatus = null;
        });
        await _loadBatchProductMaterialDetails(organizationId: orgId, batchNo: batchNo);
        return;
      }
      // Refresh using PRODUCTION + MATERIAL, while retaining Quantity/Shift/
      // Subinventory/Locator on the Production form whenever the first item is unchanged.
      _preserveProductionFormOnProductRefresh = true;
      _resetPendingDetailLookup();
      try { await _fetchProductionBatchProducts(); }
      finally { _preserveProductionFormOnProductRefresh = false; }
    } catch (error) {
      if (mounted) _showMessage('Material update not confirmed: $error. '
          'Check Batch before retrying.');
    } finally {
      if (mounted) setState(() => _savingBatchProductChanges = false);
    }
  }

  Future<void> _discardPendingBatchProductChanges() async {
    if (_pendingBatchProductActions.isEmpty) return;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard Material Changes?'),
        content: const Text('All unsaved Product, Byproduct and Ingredient changes will be removed.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Discard')),
        ],
      ),
    );
    if (discard == true && mounted) {
      setState(() => _clearStagedBatchProductActions());
    }
  }

  // Current local wall-clock time supplied by the device, not the server.
  String _deviceClockTime() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}';
  }

  void _onSelectProduct(_Opm49BatchProduct product) {
    FocusManager.instance.primaryFocus?.unfocus();
    final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
    final batch = context.read<VariableStateHandlerCubit<UserBatch>>().state;
    if (org == null || batch == null) return;

    final existing = _productionEntries[_singleProductionKey(product)];
    final validExisting = existing != null &&
        _entryMatchesProduct(existing, product) ? existing : null;
    goodQtyTextController.text = validExisting?.goodQty ??
        _suggestedProductionGoodQty(product).toString();
    badQtyTextController.text = validExisting?.badQty ?? '0';
    _recalculateTotal();
    hrTextController.text = validExisting?.hr.toString() ?? '';
    context.read<VariableStateHandlerCubit<ShiftData>>().reset();
    context.read<SubInvListBloc>().add(SubInvListDeselect());
    context.read<LocatorListBloc>().add(LocatorListDeselect());
    _cancelStagedSelectionRestoration();
    _stagedShiftNameToRestore = validExisting?.shiftName;

    setState(() => _selectedBatchProduct = product);
    if (validExisting != null) {
      _stagedSelectionToRestore = validExisting;
      _stagedSelectionRestorePhase = 'subinventory';
      _tryRestoreShift(context.read<ShiftDataBloc>().state);
    }
    final productItemId = product.inventoryItemId;
    if (org.organizationId != null && productItemId != null &&
        productItemId > 0) {
      context.read<SubInvListBloc>().add(
        SubInvListGet(orgId: org.organizationId!, itemId: productItemId),
      );
    } else {
      _showMessage('Selected product has no valid inventory item ID.');
    }
  }

  void _selectAndOpenProductionSheet(_Opm49BatchProduct product) {
    if (_isSavingProduction || _savingBatchProductChanges ||
        _loadingBatchProductMaterialDetails) return;
    // Byproducts can open the form for inspection even for ambiguous IDs.
    // Confirmation and submission still reject ambiguous output lines.
    if (!product.isByProduct && _hasAmbiguousOutputItem(product)) {
      _showMessage('Repeated output item: the Production API cannot distinguish these lines.');
      return;
    }
    if (!product.isByProduct && _isZeroPlanProduct(product)) {
      _showMessage('Plan Qty is zero. Production, Sub Inventory and Locator are not required.');
      return;
    }
    if (_submittedProductionProductKeys.contains(_singleProductionKey(product))) {
      _showMessage('${product.itemCode} has already been submitted.');
      return;
    }
    _onSelectProduct(product);
    if (!mounted || !identical(_selectedBatchProduct, product)) return;
    _showProductionEntrySheet();
  }

  Future<void> _showProductionEntrySheet() async {
    final product = _selectedBatchProduct;
    if (product == null || !mounted) return;

    // A modal bottom sheet is hosted by the Navigator, above the page's
    // MultiBlocProvider. Pass through the SAME Bloc instances, not new Blocs.
    final subInvBloc = context.read<SubInvListBloc>();
    final locatorBloc = context.read<LocatorListBloc>();
    // Locator selection needs the current Organization inside this modal route.
    final userOrgCubit = context.read<VariableStateHandlerCubit<UserOrg>>();
    final saveBloc = context.read<UserQrSaveBloc>();
    final shiftBloc = context.read<ShiftDataBloc>();
    final selectedShiftCubit =
    context.read<VariableStateHandlerCubit<ShiftData>>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: _uiBackground,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) => MultiBlocProvider(
        providers: [
          BlocProvider<SubInvListBloc>.value(value: subInvBloc),
          BlocProvider<LocatorListBloc>.value(value: locatorBloc),
          BlocProvider<VariableStateHandlerCubit<UserOrg>>.value(
            value: userOrgCubit,
          ),
          BlocProvider<UserQrSaveBloc>.value(value: saveBloc),
          BlocProvider<ShiftDataBloc>.value(value: shiftBloc),
          BlocProvider<VariableStateHandlerCubit<ShiftData>>.value(
            value: selectedShiftCubit,
          ),
        ],
        child: ValueListenableBuilder<bool>(
          valueListenable: _productionSheetSaving,
          builder: (context, saving, _) => PopScope(
            canPop: !saving,
            child: AnimatedPadding(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
              ),
              child: FractionallySizedBox(
                heightFactor: 0.90,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: ScaffoldMessenger(
                      key: _productionSheetMessageKey,
                      child: Scaffold(
                        backgroundColor: _uiBackground,
                        resizeToAvoidBottomInset: false,
                        body: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 11),
                            Center(
                              child: Container(
                                width: 42,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: _uiBorder,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(18, 12, 8, 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(product.isByProduct ? 'New Byproduct Production' : 'New Production',
                                          style: const TextStyle(
                                            color: _uiNavy,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 19,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(product.label,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: _uiMuted, fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Close Production Entry',
                                    onPressed: saving ? null : () {
                                      FocusManager.instance.primaryFocus?.unfocus();
                                      Navigator.of(sheetContext).pop();
                                    },
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                                ],
                              ),
                            ),
                            const Divider(height: 1),
                            if (_hasPendingBatchProductChanges)
                              _noticeBanner(
                                text: 'Save or discard pending Product / Ingredient '
                                    'changes before saving Production.',
                                color: const Color(0xFFB65B15),
                              ),
                            _buildProductionDetails(),
                            Container(
                              color: Colors.white,
                              padding: const EdgeInsets.fromLTRB(14, 5, 14, 14),
                              child: _buildSaveProductionButton(sheetContext),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _recalculateTotal() {
    final good = num.tryParse(goodQtyTextController.text) ?? 0;
    final bad = num.tryParse(badQtyTextController.text) ?? 0;
    quantityTextController.text = (good + bad).toString();
  }

  void _showMessage(String message) {
    // Validation and API errors must be visible on top of the modal sheet,
    // rather than in the obscured Scaffold underneath it.
    final messenger = _productionSheetMessageKey.currentState ??
        ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  // OPM-C-49 design tokens. These affect presentation only.
  static const Color _uiNavy = Color(0xFF152C50);
  static const Color _uiBlue = Color(0xFF2563EB);
  static const Color _uiTeal = Color(0xFF0D9488);
  static const Color _uiMuted = Color(0xFF69788F);
  static const Color _uiBorder = Color(0xFFE3EAF3);
  static const Color _uiBackground = Color(0xFFF4F7FB);

  Widget _sectionCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _uiBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A1B3768),
            blurRadius: 20,
            offset: Offset(0, 7),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionHeading({
    required IconData icon,
    required String title,
    Widget? trailing,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFFE9F1FF),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: _uiBlue, size: 21),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                    color: _uiNavy,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  )),
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 7),
          trailing,
        ],
      ],
    );
  }

  Widget _smallTag(String text, {Color color = _uiBlue}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(text,
          style: TextStyle(
            fontSize: 10.5,
            color: color,
            fontWeight: FontWeight.w700,
          )),
    );
  }

  Widget _noticeBanner({
    required String text,
    required Color color,
    IconData icon = Icons.info_outline_rounded,
    Widget? action,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        border: Border.all(color: color.withOpacity(0.20)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 9),
          Expanded(
            child: Text(text,
                style: TextStyle(color: color, fontSize: 12, height: 1.4)),
          ),
          if (action != null) action,
        ],
      ),
    );
  }

  Widget _buildBatchSelectionSection() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [



          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: BlocBuilder<UserOrgBloc, UserOrgState>(
                  builder: (context, state) => CustomDropdownSearch<UserOrg>(
                    hintText: 'Select Org',
                    value: context.watch<VariableStateHandlerCubit<UserOrg>>().state,
                    enabled: state is UserOrgSuccess && state.userOrg.isNotEmpty,
                    items: state is UserOrgSuccess ? state.userOrg : <UserOrg>[],
                    onChanged: (value) {
                      setState(() {
                        _handoffCancelledByUser = true;
                        _handoffBatchUnavailable = false;
                      });
                      _onSelectOrg(value);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CustomDropdownSearch<_BatchNumberOption>(
                  hintText: _isLoadingPendingBatches
                      ? 'Loading Batch...' : 'Select Batch',
                  value: _selectedPendingBatchNo == null
                      ? null : _BatchNumberOption(_selectedPendingBatchNo!),
                  enabled: !_isLoadingPendingBatches &&
                      _pendingBatchNumbers.isNotEmpty,
                  items: _pendingBatchNumbers
                      .map((number) => _BatchNumberOption(number))
                      .toList(growable: false),
                  onChanged: (option) {
                    setState(() {
                      _handoffCancelledByUser = true;
                      _handoffBatchUnavailable = false;
                    });
                    _onSelectPendingBatch(option?.number);
                  },
                ),
              ),
            ],
          ),

          if (_hasHandoffBatch && !_handoffBatchApplied &&
              _handoffBatchUnavailable && !_handoffCancelledByUser)
            _noticeBanner(
              text: 'Batch ${widget.initialBatchNo} is not in the Pending Batch list.',
              color: const Color(0xFFB65B15),
              action: IconButton(
                tooltip: 'Reload Batch',
                onPressed: _reloadHandoffBatches,
                icon: const Icon(Icons.refresh_rounded, size: 19),
              ),
            ),
          if (_pendingBatchError != null)
            _noticeBanner(
              text: _pendingBatchError!, color: const Color(0xFFB32635),
              icon: Icons.error_outline_rounded,
              action: IconButton(
                tooltip: 'Retry Batch List',
                onPressed: () => _fetchPendingBatchNumbers(force: true),
                icon: const Icon(Icons.refresh_rounded, size: 19),
              ),
            ),
          if (_selectedPendingBatchNo != null &&
              context.watch<VariableStateHandlerCubit<UserBatch>>().state == null)
            _noticeBanner(
              text: _pendingProductError ?? 'Loading product details...',
              color: _pendingProductError == null
                  ? _uiBlue : const Color(0xFFB65B15),
              icon: _pendingProductError == null
                  ? Icons.hourglass_top_rounded : Icons.error_outline_rounded,
              action: _pendingProductError == null
                  ? (_isLoadingPendingProductDetails
                  ? const SizedBox(
                width: 16, height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ) : null)
                  : IconButton(
                tooltip: 'Retry loading batch products',
                icon: const Icon(Icons.refresh_rounded, size: 19),
                onPressed: () {
                  _pendingDetailAttemptKey = null;
                  _fetchProductionBatchProducts();
                },
              ),
            ),

          _buildProductionShiftAndHr(),
        ],
      ),
    );
  }

  // Copied from OPM-C-36 _buildInfoItem (product card metric tile).
  // Only the method/parameter names are kept compatible with OPM-C-49.
  Widget _productSelectionMetric({
    required String title,
    required String value,
    required IconData icon,
    bool highlightStock = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: highlightStock ? Colors.yellow.shade200 : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: highlightStock ? Colors.amber.shade600 : Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 17,
            color: highlightStock
                ? Colors.amber.shade900
                : Colors.grey.shade600,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 10,
                    color: highlightStock
                        ? Colors.amber.shade900
                        : Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: highlightStock ? Colors.amber.shade900 : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Card structure and metrics copied from OPM-C-36 _buildMaterialCard.
  // The only OPM-C-49-specific parts are product selection and data bindings.
  Widget _buildProductSelectionCard(_Opm49BatchProduct item) {
    final details = _materialDetailsFor(item);
    final uom = item.isByProduct ? _byProductUom(item.byProductMaterial!) :
    _materialDetailField(details, 'uom')?.toString();
    final stockUom =
        _materialDetailField(details, 'primary_uom')?.toString() ?? uom;
    final num? planQty = _batchProductPlanQty(item);
    final bool zeroPlan = _isZeroPlanProduct(item);
    final bool blockedZeroPlan = zeroPlan && !item.isByProduct;
    final bool ambiguousOutput = _hasAmbiguousOutputItem(item);
    final num actualQty = _materialDetailNumber(details, 'actual_qty') ??
        item.previouslyProducedQty;
    // Display-only: current stock does not affect editing or production.
    final stock = _materialDetailNumber(details, 'current_stock');
    final allocation = _materialDetailNumber(details, 'cost_alloc');
    final effectiveDetailId = item.materialDetailId ?? (details == null
        ? null : _productionInt(details,
        const ['material_detail_id', 'materialDetailId']));
    final staged = effectiveDetailId == null
        ? null : item.isByProduct
        ? (_pendingEditedBatchByProducts.containsKey(effectiveDetailId)
        ? <String, num>{'plan_qty': _pendingEditedBatchByProducts[effectiveDetailId]!} : null)
        : _pendingEditedBatchProducts[effectiveDetailId];
    final shownAllocation = staged?['cost_alloc'] ?? allocation;
    // Resolve the nullable map lookup separately from the ternary expression.
    final num? stagedPlanQty = staged?['plan_qty'];
    final num? shownPlanQty = item.isByProduct
        ? (stagedPlanQty ?? planQty)
        : planQty;
    final bool isSelected = _selectedBatchProduct != null &&
        _singleProductionKey(_selectedBatchProduct!) == _singleProductionKey(item);
    final key = _singleProductionKey(item);
    final stagedProduction = _productionEntries[key];
    final wasSubmitted = _submittedProductionProductKeys.contains(key);

    return Padding(
      key: ValueKey<String>('production:$key'),
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected ? _uiTeal :
            (staged == null ? Colors.grey.shade200 : _uiBlue),
            width: isSelected || staged != null ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: (_isSavingProduction || _savingBatchProductChanges ||
              _loadingBatchProductMaterialDetails || blockedZeroPlan || wasSubmitted)
              ? null : () => _selectAndOpenProductionSheet(item),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // OPM-C-36 product title.
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8E1), // Light amber: title area only
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.label,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                height: 1.3,
                              ),
                            ),
                            if (zeroPlan || isSelected || staged != null ||
                                stagedProduction != null || wasSubmitted) ...[
                              const SizedBox(height: 4),
                              Text(
                                wasSubmitted ? 'Submitted' :
                                stagedProduction != null
                                    ? 'Ready · ${stagedProduction.subInventoryCode} / '
                                    '${stagedProduction.locatorName}'
                                    : staged != null ? 'Pending Edit'
                                    : blockedZeroPlan ? 'Not required · Plan Qty 0'
                                    : zeroPlan ? 'Optional production · Plan Qty 0'
                                    : 'Selected',
                                style: TextStyle(
                                  color: blockedZeroPlan ? _uiMuted :
                                  wasSubmitted || stagedProduction != null
                                      ? _uiTeal : _uiBlue,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                            if (ambiguousOutput)
                              const Text(
                                'Repeated item ID: submission requires a unique output line.',
                                style: TextStyle(fontSize: 11, color: Color(0xFFB65B15)),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: item.isByProduct ? 'Edit Byproduct' : 'Edit Product Qty & Cost Allocation',
                        onPressed: _canModifyBatchProducts
                            ? () {
                          if (item.isByProduct) {
                            _editExistingBatchByProduct(item.byProductMaterial!);
                          } else {
                            _editExistingBatchProduct(item);
                          }
                        } : null,
                        icon: const Icon(Icons.edit_outlined, color: _uiBlue),
                      ),
                      // Icon(isSelected ? Icons.check_circle_rounded :
                      // Icons.radio_button_unchecked_rounded,
                      //     color: isSelected ? _uiTeal : _uiMuted),
                    ],
                  ),
                ),

                // Divider(height: 1, color: Colors.grey.shade200),
                // const SizedBox(height: 12),
                // OPM-C-36 first row: Plan / Actual.
                Row(
                  children: [
                    Expanded(
                      child: _productSelectionMetric(
                        title: 'Plan Qty',
                        value: _displayProductQuantity(shownPlanQty, uom),
                        icon: Icons.assignment_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _productSelectionMetric(
                        title: 'Actual Qty',
                        value: _displayProductQuantity(actualQty, uom),
                        icon: Icons.check_circle_outline,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Current Stock is informational only: no stock warnings.
                Row(
                  children: [
                    Expanded(
                      child: _productSelectionMetric(
                        title: 'Current Stock',
                        value: _displayProductQuantity(stock, stockUom),
                        icon: Icons.inventory_outlined,
                      ),
                    ),
                    if (!item.isByProduct) const SizedBox(width: 10),
                    if (!item.isByProduct) Expanded(
                      child: _productSelectionMetric(
                        title: 'Cost Allocation',
                        value: _displayProductNumber(
                          shownAllocation,
                          decimalPlaces: 5,
                        ),
                        icon: Icons.account_balance_wallet_outlined,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Use the same effective Cost Allocation shown on the Batch Product card.
  // Unsaved edits should immediately affect display order, not the saved API data.
  num? _batchProductShownCostAllocation(_Opm49BatchProduct item) {
    final details = _materialDetailsFor(item);
    final effectiveDetailId = item.materialDetailId ?? (details == null
        ? null : _productionInt(details,
        const ['material_detail_id', 'materialDetailId']));
    final staged = effectiveDetailId == null
        ? null : _pendingEditedBatchProducts[effectiveDetailId];
    final allocation = staged?['cost_alloc'] ??
        _materialDetailNumber(details, 'cost_alloc');
    return allocation != null && allocation.toDouble().isFinite
        ? allocation : null;
  }

  // Saved Byproducts can be selected for production; pending additions must be saved first.
  bool _isByProductRow(Map<String, dynamic> row) {
    final type = _productionString(row, const ['line_type', 'lineType'])
        ?.trim().toUpperCase();
    return type == '2' || type?.replaceAll(RegExp(r'[ _-]'), '') == 'BYPRODUCT';
  }

  int? _byProductItemId(Map<String, dynamic> row) =>
      _productionInt(row, const ['inventory_item_id', 'inventoryItemId']);

  String _byProductLabel(Map<String, dynamic> row) {
    final code = _productionString(row, const ['item_code', 'itemCode', 'segment1']) ?? '';
    final name = _productionString(row, const ['item_description', 'item_name', 'itemName', 'description']) ?? '';
    final label = [code, name].where((v) => v.trim().isNotEmpty).join(' - ');
    return label.isEmpty ? 'Item ${_byProductItemId(row) ?? "-"}' : label;
  }

  String _byProductUom(Map<String, dynamic> row) =>
      (_productionString(row, const ['UOM', 'uom_code', 'primary_uom_code', 'primary_uom', 'unit_of_measure']) ?? '').trim().toUpperCase();

  Future<void> _editExistingBatchByProduct(Map<String, dynamic> row) async {
    if (!_checkProductChangeAllowed()) return;
    final orgId = context.read<VariableStateHandlerCubit<UserOrg>>().state!.organizationId!;
    final batchNo = _selectedPendingBatchNo!;
    final id = _productionInt(row, const ['material_detail_id', 'materialDetailId']);
    if (id == null || id <= 0) {
      _showMessage('Byproduct Material Detail ID not found.');
      return;
    }
    final oldQty = _pendingEditedBatchByProducts[id] ??
        _productionNumber(row, const ['WIP_PLAN_QTY', 'plan_qty', 'ORIGINAL_QTY']);
    final qtyController = TextEditingController(text: oldQty == null ? '' : oldQty.toString());
    String? error;
    final qty = await showModalBottomSheet<num>(
      context: context, isScrollControlled: true, useSafeArea: true, showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(builder: (sheetContext, setSheetState) =>
          Padding(padding: EdgeInsets.fromLTRB(18, 8, 18, MediaQuery.of(sheetContext).viewInsets.bottom + 18),
            child: SingleChildScrollView(child: Column(
              mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Edit Byproduct', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(_byProductLabel(row)),
                const SizedBox(height: 16),
                TextField(controller: qtyController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    onChanged: (_) { if (error != null) setSheetState(() => error = null); },
                    decoration: InputDecoration(labelText: 'Quantity', suffixText: _byProductUom(row),
                        border: const OutlineInputBorder(), errorText: error)),
                const SizedBox(height: 16),
                FilledButton.icon(icon: const Icon(Icons.check), label: const Text('Update Byproduct'),
                    onPressed: () async {
                      final value = num.tryParse(qtyController.text.trim());
                      if (value == null || !value.isFinite) {
                        setSheetState(() => error = 'Enter a valid Plan Qty.');
                        return;
                      }
                      FocusManager.instance.primaryFocus?.unfocus();
                      await WidgetsBinding.instance.endOfFrame;
                      if (sheetContext.mounted) Navigator.pop(sheetContext, value);
                    }),
              ],
            )),
          )),
    );
    _disposeBatchEditControllersLater([qtyController]);
    if (qty == null || !_isCurrentIngredientBatch(orgId, batchNo) || !_canModifyBatchProducts) return;
    setState(() {
      _pendingEditedBatchByProducts[id] = qty;
      _pendingBatchProductActions.removeWhere((a) =>
      a['action'] == 'UPDATE_PRODUCT' && a['line_type'] == 2 && a['material_detail_id'] == id);
      _pendingBatchProductActions.add({
        'action': 'UPDATE_PRODUCT', 'line_type': 2,
        'material_detail_id': id, 'plan_qty': qty, 'cost_alloc': 0.0,
      });
    });
  }

  Widget _buildByProductList() {
    final orgId = context.watch<VariableStateHandlerCubit<UserOrg>>().state?.organizationId;
    final batchNo = _selectedPendingBatchNo;
    final term = _byProductQuery.trim().toLowerCase();
    final rows = _batchByProducts.where((row) =>
    term.isEmpty || _byProductLabel(row).toLowerCase().contains(term) ||
        (_byProductItemId(row)?.toString() ?? '').contains(term)).toList();
    final canEdit = _canModifyBatchProducts && orgId != null && batchNo != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeading(icon: Icons.inventory_2_outlined, title: 'Byproduct'),
        const SizedBox(height: 10),
        OutlinedButton.icon(onPressed: canEdit ? () => _addOrEditBatchProduct(byProduct: true) : null,
            icon: const Icon(Icons.add), label: const Text('Add Byproduct')),
        const SizedBox(height: 10),
        TextField(key: ValueKey('byproduct-search:$orgId:$batchNo'),
            controller: _byProductSearchController, onChanged: (value) => setState(() => _byProductQuery = value),
            decoration: const InputDecoration(hintText: 'Search Byproduct code or name',
                prefixIcon: Icon(Icons.search), border: OutlineInputBorder(), isDense: true)),
        const SizedBox(height: 10),
        if (_pendingAddedBatchByProducts.isNotEmpty) ...[
          const Text('Pending Added Byproducts', style: TextStyle(fontWeight: FontWeight.w700)),
          for (final entry in _pendingAddedBatchByProducts.entries)
            _buildPendingBatchProductCard(entry.value, byProduct: true,
                byProductDraftId: entry.key),
        ],
        if (_loadingBatchProductMaterialDetails)
          const Center(child: CircularProgressIndicator())
        else if (_batchByProductsError != null || !_byProductMaterialLoaded) ...[
          Text(_batchByProductsError ?? 'Byproduct details have not loaded.'),
          TextButton.icon(icon: const Icon(Icons.refresh), label: const Text('Reload Byproduct'),
              onPressed: orgId == null || batchNo == null || _isSavingProduction ||
                  _savingBatchProductChanges ? null :
                  () => _loadBatchProductMaterialDetails(organizationId: orgId, batchNo: batchNo)),
        ] else if (rows.isEmpty)
          Padding(padding: const EdgeInsets.all(12), child: Text(
              term.isEmpty ? 'No Byproduct found in this batch.' : 'No matching Byproduct.'))
        else for (final row in rows) _buildByProductCard(row),
      ],
    );
  }

  Widget _buildByProductCard(Map<String, dynamic> row) {
    for (final item in _batchByProductProductionRows) {
      if (identical(item.byProductMaterial, row)) {
        return _buildProductSelectionCard(item);
      }
    }
    return ListTile(title: Text(_byProductLabel(row)),
        subtitle: const Text('Production details unavailable. Reload Byproduct.'));
  }

  // The page already owns its vertical scroll; avoid an unbounded TabBarView.
  Widget _buildBatchMaterialTabs() {
    final selectedOrg = context.watch<VariableStateHandlerCubit<UserOrg>>().state;
    final selectedBatch = context.watch<VariableStateHandlerCubit<UserBatch>>().state;
    if (selectedOrg == null || selectedBatch == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 15),
      child: _sectionCard(child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionHeading(
            icon: Icons.widgets_outlined,
            title: 'Products',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'View / Edit Ingredients',
                  onPressed: _batchProducts.isNotEmpty
                      ? () => _showBatchIngredients(_batchProducts.first)
                      : null,
                  icon: const Icon(Icons.menu_book_outlined, color: _uiTeal),
                ),
                if (_materialTabIndex == 0)
                  IconButton(
                    tooltip: 'Add Batch Product',
                    onPressed: _canModifyBatchProducts
                        ? () => _addOrEditBatchProduct() : null,
                    icon: const Icon(Icons.add_circle_outline_rounded),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          TabBar(controller: _materialTabController,
              onTap: (index) => setState(() => _materialTabIndex = index),
              tabs: const [Tab(text: 'Product'), Tab(text: 'Byproduct')]),
          const SizedBox(height: 10),
          if (_hasPendingBatchProductChanges) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(11)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('${_pendingBatchProductActions.length} unsaved material change(s)',
                      style: const TextStyle(color: _uiMuted, fontSize: 12)),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: OutlinedButton(
                      onPressed: _savingBatchProductChanges
                          ? null : _discardPendingBatchProductChanges,
                      child: const Text('Discard'),
                    )),
                    const SizedBox(width: 9),
                    Expanded(child: FilledButton.icon(
                      onPressed: _savingBatchProductChanges
                          ? null : _savePendingBatchProductChanges,
                      icon: _savingBatchProductChanges
                          ? const SizedBox(width: 16, height: 16,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.save_outlined, size: 18),
                      label: const Text('Save Changes'),
                    )),
                  ]),
                ],
              ),
            ),
          ],
          if (_materialTabIndex == 0)
            _buildBatchProductList()
          else
            _buildByProductList(),
          if (_batchProducts.isNotEmpty) ...[
            const SizedBox(height: 12),
            if (_materialTabIndex == 0 && !_byProductMaterialLoaded &&
                !_loadingBatchProductMaterialDetails)
              Builder(builder: (context) {
                final orgId = context.read<VariableStateHandlerCubit<UserOrg>>()
                    .state?.organizationId;
                final batchNo = _selectedPendingBatchNo;
                return TextButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reload Byproduct details before submitting'),
                  onPressed: orgId == null || batchNo == null || _isSavingProduction ||
                      _savingBatchProductChanges ? null : () =>
                      _loadBatchProductMaterialDetails(organizationId: orgId, batchNo: batchNo),
                );
              }),
            Builder(builder: (context) {
              final requiredProducts = _allProductionRows.where((product) =>
              !_isUnconfirmedZeroPlanOutput(product)).toList();
              final skippedCount = _allProductionRows.length - requiredProducts.length;
              final confirmedCount = requiredProducts
                  .where(_isConfirmedProductionPending).length;
              final submittedCount = requiredProducts.where((product) =>
                  _submittedProductionProductKeys.contains(_singleProductionKey(product))).length;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Confirmed: $confirmedCount · Submitted: $submittedCount / ${requiredProducts.length}',
                      style: const TextStyle(fontSize: 12,
                          fontWeight: FontWeight.w700, color: _uiNavy)),
                  if (skippedCount > 0)
                    Text('$skippedCount zero-plan product(s) not required',
                        style: const TextStyle(fontSize: 12, color: _uiMuted)),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: confirmedCount == 0 || !_byProductMaterialLoaded || _loadingBatchProductMaterialDetails ||
                        _isLoadingPendingProductDetails ||
                        _isSavingProduction || _savingBatchProductChanges ||
                        _hasPendingBatchProductChanges
                        ? null : _submitAllProductions,
                    icon: _isSavingProduction
                        ? const SizedBox(width: 17, height: 17,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.cloud_upload_outlined),
                    label: Text(_isSavingProduction
                        ? _bulkSubmissionProgress
                        : 'Submit All Products / Byproducts'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      backgroundColor: _uiBlue,
                    ),
                  ),
                  if (_bulkSubmissionProgress.isNotEmpty &&
                      !_isSavingProduction)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(_bulkSubmissionProgress,
                          style: const TextStyle(color: _uiMuted,
                              fontSize: 12)),
                    ),
                ],
              );
            }),
          ],
        ],
      )),
    );
  }

  Widget _buildBatchProductList() {
    final selectedOrg = context.watch<VariableStateHandlerCubit<UserOrg>>().state;
    final selectedBatch = context.watch<VariableStateHandlerCubit<UserBatch>>().state;
    if (selectedOrg == null || selectedBatch == null) {
      return const SizedBox.shrink();
    }

    final query = _showProductSearch ? _batchProductQuery.trim().toLowerCase() : '';
    final filtered = _batchProducts.where((item) =>
    query.isEmpty ||
        item.itemCode.toLowerCase().contains(query) ||
        item.itemDescription.toLowerCase().contains(query)).toList();

    // Highest Cost Allocation first; missing MATERIAL values stay at the end.
    // Keep the API order for equal values, and never reorder _batchProducts
    // itself (selection, Save Production and API payloads stay unchanged).
    final originalOrder = <_Opm49BatchProduct, int>{
      for (var i = 0; i < filtered.length; i++) filtered[i]: i,
    };
    filtered.sort((a, b) {
      final aCost = _batchProductShownCostAllocation(a);
      final bCost = _batchProductShownCostAllocation(b);
      if (aCost == null && bCost != null) return 1;
      if (aCost != null && bCost == null) return -1;
      if (aCost != null && bCost != null) {
        final difference = bCost.compareTo(aCost);
        if (difference != 0) return difference;
      }
      return originalOrder[a]!.compareTo(originalOrder[b]!);
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_organizationProductItemsError != null)
          Padding(padding: const EdgeInsets.only(top: 7),
              child: Text(_organizationProductItemsError!,
                  style: const TextStyle(color: _uiMuted, fontSize: 11))),
        if (_pendingAddedBatchProducts.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Text('Pending Added Products', style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.w700, color: _uiNavy)),
          const SizedBox(height: 7),
          for (final item in (_pendingAddedBatchProducts.values.toList()
            ..sort((a, b) => b.costAlloc.compareTo(a.costAlloc))))
            _buildPendingBatchProductCard(item),
        ],
        const SizedBox(height: 14),
        if (_batchProductsError != null)
          _noticeBanner(
            text: _batchProductsError!,
            color: const Color(0xFFB32635),
            icon: Icons.error_outline_rounded,
          )
        else if (_batchProducts.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 13),
            child: Text('No products found in selected batch.',
                style: TextStyle(color: _uiMuted)),
          )
        else ...[
            if (_showProductSearch) ...[
              TextField(
                controller: _batchProductSearchController,
                onChanged: (value) => setState(() => _batchProductQuery = value),
                decoration: InputDecoration(
                  hintText: 'Search product code or name',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _batchProductQuery.isEmpty ? null : IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _batchProductSearchController.clear();
                      setState(() => _batchProductQuery = '');
                    },
                  ),
                  filled: true,
                  fillColor: _uiBackground,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: _uiBorder),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            for (final item in filtered)
              _buildProductSelectionCard(item),
            if (filtered.isEmpty)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text('No matching product found.'),
              ),
            const SizedBox(height: 12),

          ],
      ],
    );
  }

  dynamic _onSelectOrg(UserOrg? value) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_guardIncompleteProductionSwitch()) return;

    if (_hasPendingBatchProductChanges) {
      _showMessage('Save or Discard Product / Byproduct / Ingredient changes before changing Organization.');
      return;
    }
    if (_savingBatchProductChanges || _isSavingProduction) return;
    if (value == null) {
      return;
    }

    // ✅ Org change হলে previous search clear হবে
    qrSearchController.clear();
    qrSearchText = "";

    // ✅ Previous dependent selections/data clear
    context.read<VariableStateHandlerCubit<UserMachine>>().reset();
    context.read<VariableStateHandlerCubit<UserBatch>>().reset();
    context.read<VariableStateHandlerCubit<PendingJo>>().reset();
    context.read<VariableStateHandlerCubit<ShiftData>>().reset();
    context.read<ProdBatchDataBloc>().add(ProdBatchDataReset());

    context.read<SubInvListBloc>().add(SubInvListDeselect());
    context.read<LocatorListBloc>().add(LocatorListDeselect());

    goodQtyTextController.clear();
    badQtyTextController.clear();
    quantityTextController.clear();
    hrTextController.clear();

    // Discard any request/selection belonging to the previous Org.
    ++_pendingBatchRequestId;
    _resetPendingDetailLookup();
    _clearBatchProducts();
    setState(() {
      _pendingBatchNumbers = <String>[];
      _selectedPendingBatchNo = null;
      _pendingBatchError = null;
      _pendingProductError = null;
      _pendingForOrganizationId = null;
      _isLoadingPendingBatches = false;
    });

    // Reset only when the organization changes (including A -> B -> A).
    final previousOrgId = context.read<VariableStateHandlerCubit<UserOrg>>()
        .state?.organizationId;
    if (previousOrgId != value.organizationId) {
      ++_organizationItemGeneration;
      _organizationItemsInFlight = null;
      _organizationProductItems = [];
      _organizationProductItemsOrgId = null;
      _organizationProductItemsError = null;
    }
    // First update selected Org, then preload the shared item list without blocking UI.
    context.read<VariableStateHandlerCubit<UserOrg>>().update(value);
    final orgId = value.organizationId;
    if (orgId != null && orgId > 0) {
      _fetchOrganizationProductItems();
    }

    // ✅ Shift list fixed API থেকে refresh হবে.
    context.read<ShiftDataBloc>().add(GetShiftData());

    // Batch selector: SAME PENDING_BATCH list API used by OPM-C-36.
    _fetchPendingBatchNumbers(force: true);

    // Products/quantities load on demand with ptype=PRODUCTION.

    context.read<UserQrPrintBloc>().add(
      GetUserQrPrintData(
        userid: loggedUser.userId,
        orgid: value.organizationId?.toString() ?? "", type: 'NO_LOT',
      ),
    );

    // ✅ Machine + optional JO list load হবে আগের মতোই.
    context.read<UserBasicDataBloc>().add(
      UserBasicDataGet2(
        userId: loggedUser.userId,
        orgid: value.organizationId?.toString() ?? "",
        orgCode: value.organizationCode ?? "",
      ),
    );
  }

  // ✅ Machine optional: null হলে reset হবে, না হলে update
  dynamic _onSelectMachine(UserMachine? value) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (value == null) {
      context.read<VariableStateHandlerCubit<UserMachine>>().reset();
      return;
    }
    context.read<VariableStateHandlerCubit<UserMachine>>().update(value);
  }

  dynamic _onSelectJO(PendingJo? value) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_guardIncompleteProductionSwitch()) return;
    if (_savingBatchProductChanges || _isSavingProduction) return;
    if (_hasPendingBatchProductChanges) {
      _showMessage('Save or Discard Product / Byproduct / Ingredient changes first.');
      return;
    }

    final selectedOrg =
        context.read<VariableStateHandlerCubit<UserOrg>>().state;

    if (selectedOrg == null) {
      return;
    }

    _clearBatchProducts();
    _resetPendingDetailLookup();
    setState(() => _selectedPendingBatchNo = null);

    // ✅ JO optional:
    // JO clear/null হলে আবার selected Org-এর ALL Batch load হবে.
    if (value == null) {
      context.read<VariableStateHandlerCubit<PendingJo>>().reset();
      context.read<VariableStateHandlerCubit<UserBatch>>().reset();
      context.read<VariableStateHandlerCubit<ShiftData>>().reset();
      context.read<SubInvListBloc>().add(SubInvListDeselect());
      context.read<LocatorListBloc>().add(LocatorListDeselect());

      goodQtyTextController.clear();
      badQtyTextController.clear();
      quantityTextController.clear();
      hrTextController.clear();

      context.read<ProdBatchDataBloc>().add(
        ProdBatchWipDataGet(
          userId: loggedUser.userId,
          orgid: selectedOrg.organizationId?.toString() ?? "",
          jobOrderNo: "",
        ),
      );
      return;
    }

    context.read<VariableStateHandlerCubit<PendingJo>>().update(value);

    // ✅ JO select করলে শুধু ওই JO-এর Batch দেখাবে.
    context.read<VariableStateHandlerCubit<ShiftData>>().reset();
    context.read<VariableStateHandlerCubit<UserBatch>>().reset();
    context.read<SubInvListBloc>().add(SubInvListDeselect());
    context.read<LocatorListBloc>().add(LocatorListDeselect());

    goodQtyTextController.clear();
    badQtyTextController.clear();
    quantityTextController.clear();
    hrTextController.clear();

    // ✅ Fresh shift list fixed batchShift API থেকে load
    context.read<ShiftDataBloc>().add(GetShiftData());

    context.read<ProdBatchDataBloc>().add(
      ProdBatchWipDataGet(
        userId: loggedUser.userId,
        orgid: selectedOrg.organizationId?.toString() ?? "",
        jobOrderNo: value.jobOrderNo ?? "",
      ),
    );
  }

  dynamic _onSelectBatch(UserBatch? value) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (value == null) return;
    if (_preserveProductionFormOnProductRefresh) {
      context.read<VariableStateHandlerCubit<UserBatch>>().update(value);
      _loadBatchProducts(value);
      return;
    }
    context.read<VariableStateHandlerCubit<UserBatch>>().update(value);
    context.read<VariableStateHandlerCubit<ShiftData>>().reset();
    context.read<ShiftDataBloc>().add(GetShiftData());
    context.read<SubInvListBloc>().add(SubInvListDeselect());
    context.read<LocatorListBloc>().add(LocatorListDeselect());
    goodQtyTextController.clear();
    badQtyTextController.clear();
    quantityTextController.clear();
    hrTextController.clear();
    _batchProductSearchController.clear();
    _batchProductQuery = '';
    // Show all rows of this batch, including ones sharing its batch_id.
    _loadBatchProducts(value);
  }

  // Complete the currently selected batch; no separate batch list is needed.
  Future<void> _completeSelectedBatch() async {
    if (_isSavingProduction || _savingBatchProductChanges) return;
    if (_hasPendingBatchProductChanges) {
      _showMessage('Save or Discard Product / Byproduct / Ingredient changes before Batch Complete.');
      return;
    }
    if (_productionEntries.isNotEmpty ||
        _submittedProductionProductKeys.isNotEmpty ||
        _uncertainProductionProductKey != null) {
      _showMessage('Submit all configured Products before Batch Complete. '
          'If a submission timed out, check Production & QR History.');
      return;
    }
    final selectedOrg =
        context.read<VariableStateHandlerCubit<UserOrg>>().state;
    final selectedBatch =
        context.read<VariableStateHandlerCubit<UserBatch>>().state;

    // Both selections are required for this action.
    if (selectedOrg == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please Select Org first.')),
      );
      return;
    }

    if (selectedBatch == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please Select Batch first.')),
      );
      return;
    }

    final int? batchId = int.tryParse(selectedBatch.batchId.toString());
    if (batchId == null || batchId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid Batch ID.')),
      );
      return;
    }

    if (context.read<BatchCompActBloc>().state.saveStatus ==
        RequestStatus.loading) {
      return;
    }

    final bool? confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Batch Complete'),
        content: const Text('Do you want to complete the batch?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    // Do not complete a stale selection if it changed while dialog was open.
    final currentOrg =
        context.read<VariableStateHandlerCubit<UserOrg>>().state;
    final currentBatch =
        context.read<VariableStateHandlerCubit<UserBatch>>().state;
    if (currentOrg == null || currentBatch == null ||
        currentOrg.organizationId != selectedOrg.organizationId ||
        int.tryParse(currentBatch.batchId.toString()) != batchId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selection changed. Please try again.')),
      );
      return;
    }

    if (context.read<BatchCompActBloc>().state.saveStatus ==
        RequestStatus.loading) return;

    context.read<BatchCompActBloc>().add(
      CompleteBatch(userId: loggedUser.userId, batchId: batchId),
    );
  }

  // Run only on a successful response from the existing completeBatch API.
  void _onSelectedBatchCompleted() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Batch completed successfully.')),
    );

    final selectedOrg =
        context.read<VariableStateHandlerCubit<UserOrg>>().state;
    final selectedJo =
        context.read<VariableStateHandlerCubit<PendingJo>>().state;

    // Clear previously selected batch and its dependent fields.
    context.read<VariableStateHandlerCubit<UserBatch>>().reset();
    context.read<VariableStateHandlerCubit<ShiftData>>().reset();
    _clearBatchProducts();
    _resetPendingDetailLookup();
    setState(() => _selectedPendingBatchNo = null);
    context.read<SubInvListBloc>().add(SubInvListDeselect());
    context.read<LocatorListBloc>().add(LocatorListDeselect());

    quantityTextController.clear();
    goodQtyTextController.clear();
    badQtyTextController.clear();
    hrTextController.clear();

    if (selectedOrg == null) return;

    _fetchPendingBatchNumbers(force: true);
    context.read<ProdBatchDataBloc>().add(
      ProdBatchWipDataGet(
        userId: loggedUser.userId,
        orgid: selectedOrg.organizationId?.toString() ?? '',
        jobOrderNo: selectedJo?.jobOrderNo ?? '',
      ),
    );
    context.read<UserQrPrintBloc>().add(
      GetUserQrPrintData(
        userid: loggedUser.userId,
        orgid: selectedOrg.organizationId?.toString() ?? '',
        type: 'NO_LOT',
      ),
    );
  }

  void _addSearchValue(List<String> values, dynamic value) {
    if (value == null) return;

    if (value is Map) {
      for (final item in value.values) {
        _addSearchValue(values, item);
      }
      return;
    }

    if (value is Iterable && value is! String) {
      for (final item in value) {
        _addSearchValue(values, item);
      }
      return;
    }

    final text = value.toString().trim().toLowerCase();
    if (text.isNotEmpty && text != "null") {
      values.add(text);
    }
  }

  void _addSafeSearchValue(
      List<String> values,
      dynamic Function() getter,
      ) {
    try {
      _addSearchValue(values, getter());
    } catch (_) {
      // Ignore missing model fields safely.
    }
  }

  String _qrSearchableText(dynamic data) {
    final values = <String>[];

    // ✅ These are the exact fields used inside UserQrPrintWidget.
    _addSafeSearchValue(values, () => data.jobno);
    _addSafeSearchValue(values, () => data.itemname);
    _addSafeSearchValue(values, () => data.goodQty);
    _addSafeSearchValue(values, () => data.locLocator);

    // ✅ Extra fallback: also search all toJson() values if available.
    try {
      _addSearchValue(values, data.toJson());
    } catch (_) {
      _addSearchValue(values, data.toString());
    }

    return values.toSet().join(" ");
  }

  // Open Batch Complete only after New Production save is successful.
  // Prevent duplicate navigations if the save-success state is emitted again.
  // Capture the real selected batch number BEFORE clearing the selection
  // following a successful New Production save. Dashboard calls still work.
  String _batchNoForCompleteHandoff(UserBatch? selectedBatch) {
    if (selectedBatch == null) return '';

    // If Batch Release supplied and auto-selected this exact batch, use the
    // original API batch number rather than a potentially formatted label.
    if (_handoffBatchApplied && !_handoffCancelledByUser && _hasHandoffBatch) {
      return widget.initialBatchNo!.trim();
    }

    final number = _resolveBatchProductNumber(selectedBatch);
    if (number.isNotEmpty && !number.startsWith('Instance of ')) return number;

    debugPrint('OPM49: Could not read Batch No from the selected UserBatch');
    return '';
  }

  Future<void> _openBatchCompleteAfterSave(String savedBatchNo) async {
    if (!mounted || _isOpeningBatchComplete) return;

    _isOpeningBatchComplete = true;
    try {
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => OpmC9Screen(
            fromName: 'Batch Complete',
            initialBatchNo: savedBatchNo.isEmpty ? null : savedBatchNo,
          ),
        ),
      );
    } finally {
      _isOpeningBatchComplete = false;
    }
  }

  // New form presentation; quantity values are not capped by Pending Quantity.
  Widget _quantityField({
    required String label,
    required TextEditingController controller,
    required FocusNode focusNode,
    required Color accent,
    required String? Function(String?) validator,
    bool readOnly = false,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
              color: _uiNavy, fontWeight: FontWeight.w700, fontSize: 12,
            )),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          readOnly: readOnly,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: readOnly ? null : [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
          ],
          validator: validator,
          onChanged: onChanged,
          style: TextStyle(
            color: readOnly ? _uiNavy : accent,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: readOnly ? const Color(0xFFEAF3FF) : _uiBackground,
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 13, vertical: 14),
            hintText: '0',
            hintStyle: const TextStyle(color: _uiMuted),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _uiBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: accent, width: 1.6),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            errorMaxLines: 3,
          ),
        ),
      ],
    );
  }

  // DropdownButtonFormField requires its value to be an item from its
  // *current* items list. ShiftData has identity-based equality, so a Shift
  // selected during an earlier batchShift GET cannot be passed directly
  // after the API creates new ShiftData instances for the same Shift name.
  ShiftData? _findAvailableShift(
      List<ShiftData> shifts,
      ShiftData? selected,
      ) {
    if (selected == null) return null;
    for (final shift in shifts) {
      if (identical(shift, selected)) return shift;
    }
    final name = (selected.shiftName ?? '').trim().toLowerCase();
    if (name.isEmpty) return null;
    for (final shift in shifts) {
      if ((shift.shiftName ?? '').trim().toLowerCase() == name) {
        return shift;
      }
    }
    return null;
  }

  // Keep the chosen Shift linked to the current API list. This preserves
  // Shift/HR when the shifts are re-fetched; if the Shift no longer exists,
  // require a fresh selection instead of silently submitting an old value.
  void _reconcileShiftSelection(ShiftDataState shiftState) {
    if (shiftState is! ShiftDataSuccess) return;
    final cubit = context.read<VariableStateHandlerCubit<ShiftData>>();
    final selected = cubit.state;
    if (selected == null) return;
    final current = _findAvailableShift(shiftState.shiftList, selected);
    if (current == null) {
      cubit.reset();
    } else if (!identical(current, selected)) {
      cubit.update(current);
    }
  }

  // Shift and HR are product-specific production inputs, not Batch filters.
  Widget _buildProductionShiftAndHr() {
    return BlocBuilder<ShiftDataBloc, ShiftDataState>(
      builder: (context, state) {
        // Guard against duplicate identical API objects, and only
        // use a ShiftData instance that belongs to this item list.
        final shiftList = state is ShiftDataSuccess
            ? state.shiftList.toSet().toList(growable: false)
            : <ShiftData>[];
        final selectedShift =
            context.watch<VariableStateHandlerCubit<ShiftData>>().state;
        final dropdownShift =
        _findAvailableShift(shiftList, selectedShift);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // const Text('CHANGE SHIFT',
                  //     style: TextStyle(color: _uiMuted,
                  //         fontSize: 10, fontWeight: FontWeight.w800,
                  //         letterSpacing: 0.5)),
                  const SizedBox(height: 7),
                  // Recreate the inner FormField when the matching
                  // item changes; it may otherwise cache an old value.
                  KeyedSubtree(
                    key: ValueKey<ShiftData?>(dropdownShift),
                    child: CommonDropdownButton<ShiftData>(
                      hintText: state is ShiftDataLoading
                          ? 'Loading...'
                          : state is ShiftDataError
                          ? 'Unavailable' : 'Shift',
                      value: dropdownShift,
                      items: shiftList,
                      onChanged: (value) {
                        if (value == null) return;
                        _stagedShiftNameToRestore = null;
                        context.read<VariableStateHandlerCubit<ShiftData>>()
                            .update(value);
                        hrTextController.clear();
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // const Text('ENTER HR',
                  //     style: TextStyle(color: _uiMuted,
                  //         fontSize: 10, fontWeight: FontWeight.w800,
                  //         letterSpacing: 0.5)),
                  const SizedBox(height: 7),
                  TextFormField(
                    controller: hrTextController,
                    focusNode: hrFocusNode,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(color: _uiNavy,
                        fontSize: 14, fontWeight: FontWeight.w700),
                    decoration: InputDecoration(
                      hintText: 'HR',
                      isDense: true,
                      filled: true,
                      fillColor: _uiBackground,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _uiBorder),
                      ),
                    ),
                  ),

                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // const Text('ENTER HR',
                  //     style: TextStyle(color: _uiMuted,
                  //         fontSize: 10, fontWeight: FontWeight.w800,
                  //         letterSpacing: 0.5)),
                  const SizedBox(height: 7),
                  TextFormField(

                    // focusNode: hrFocusNode,
                    // keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(color: _uiNavy,
                        fontSize: 14, fontWeight: FontWeight.w700),
                    decoration: InputDecoration(
                      hintText: 'Machine',
                      isDense: true,
                      filled: true,
                      fillColor: _uiBackground,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _uiBorder),
                      ),
                    ),
                  ),

                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // Production fields appear only after the user selects one product.
  Widget _buildProductionDetails() {
    final batch = context.watch<VariableStateHandlerCubit<UserBatch>>().state;
    final selectedProduct = _selectedBatchProduct;
    if (selectedProduct == null || batch == null) {
      return const SizedBox.shrink();
    }

    // No max quantity based on Pending Quantity or Current Stock.
    return Padding(
      padding: const EdgeInsets.only(top: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _sectionHeading(
                  icon: Icons.tune_rounded,
                  title: 'Production Details',
                ),
                const SizedBox(height: 14),
                Form(
                  key: _productionDetailsFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _quantityField(
                              label: 'Good Quantity',
                              controller: goodQtyTextController,
                              focusNode: goodQtyFocusNode,
                              accent: _uiTeal,
                              validator: (value) {
                                final qty = num.tryParse(value?.trim() ?? '');
                                if (qty == null) return 'Please Enter Good Quantity';
                                if (qty <= 0) return 'Good Quantity must be greater than zero';
                                return null;
                              },
                              onChanged: (_) => _recalculateTotal(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _quantityField(
                              label: 'Bad Quantity',
                              controller: badQtyTextController,
                              focusNode: badQtyFocusNode,
                              accent: const Color(0xFFE27B35),
                              validator: (value) {
                                final qty = _parseOptionalBadQty(value ?? '');
                                if (qty == null) return 'Enter a valid Bad Quantity';
                                if (qty < 0) return 'Bad Quantity cannot be negative';
                                return null;
                              },
                              onChanged: (_) => _recalculateTotal(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _quantityField(
                              label: 'Total',
                              controller: quantityTextController,
                              focusNode: quantityFocusNode,
                              accent: _uiBlue,
                              readOnly: true,
                              validator: (value) {
                                final qty = num.tryParse(value?.trim() ?? '');
                                if (qty == null || qty <= 0) {
                                  return 'Total Quantity must be greater than zero';
                                }
                                return null;
                              },
                            ),
                          )
                        ],
                      ),
                      // const SizedBox(height: 15),
                      // _buildProductionShiftAndHr(),
                    ],
                  ),
                ),
                // Keep inventory selection inside the same Production Details card.
                const SizedBox(height: 18),
                _buildInventorySelectors(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Sub Inventory and Locator belong to the Production Details card.
  // Locator remains dependent on the selected Sub Inventory.
  Widget _buildInventorySelectors() {
    if (_selectedBatchProduct == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // const Row(children: [
        //   Expanded(child: Text('SUB INVENTORY', style: TextStyle(
        //       color: _uiMuted, fontSize: 10, fontWeight: FontWeight.w800,
        //       letterSpacing: 0.4))),
        //   SizedBox(width: 10),
        //   Expanded(child: Text('LOCATOR', style: TextStyle(
        //       color: _uiMuted, fontSize: 10, fontWeight: FontWeight.w800,
        //       letterSpacing: 0.4))),
        // ]),
        // const SizedBox(height: 7),
        Form(
          key: fromkey,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: BlocBuilder<SubInvListBloc, SubInvListState>(
                  builder: (context, state) => CustomDropdownSearch<SubInventory>(
                    enabled: state.isSuccess && state.subInvList.isNotEmpty,
                    value: state.selectedValue,
                    hintText: 'Sub Inventory',
                    items: state.subInvList,
                    onChanged: (value) {
                      _cancelStagedSelectionRestoration();
                      context.read<LocatorListBloc>().add(LocatorListDeselect());
                      if (value == null) {
                        context.read<SubInvListBloc>().add(SubInvListDeselect());
                        return;
                      }
                      context.read<SubInvListBloc>().add(
                        SubInvListSelect(selectedValue: value),
                      );
                      final org = context.read<VariableStateHandlerCubit<UserOrg>>().state;
                      final product = _selectedBatchProduct;
                      if (org?.organizationId == null ||
                          product?.inventoryItemId == null) return;
                      context.read<LocatorListBloc>().add(
                        LocatorListGet(
                          orgId: org!.organizationId!,
                          itemId: product!.inventoryItemId!,
                          subInvCode: value.secondaryInventory ?? '',
                        ),
                      );
                    },
                    validator: (value) =>
                    value == null ? 'Please Select Sub Inventory' : null,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BlocBuilder<LocatorListBloc, LocatorListState>(
                  builder: (context, state) => CustomDropdownSearch<Locator>(
                    enabled: state.isSuccess && state.locatorList.isNotEmpty,
                    value: state.selectedValue,
                    hintText: 'Inventory Locator',
                    items: state.locatorList,
                    onChanged: (value) {
                      _cancelStagedSelectionRestoration();
                      if (value == null) {
                        context.read<LocatorListBloc>().add(LocatorListDeselect());
                      } else {
                        context.read<LocatorListBloc>().add(
                          LocatorListSelect(selectedValue: value),
                        );
                      }
                    },
                    validator: (value) => value == null
                        ? 'Please Select Inventory Locator' : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Confirm this product's fields; the bottom-of-list button submits all.
  // Explicit foreground colors prevent theme overrides from hiding the label.
  Widget _buildSaveProductionButton(BuildContext sheetContext) {
    if (_allProductionRows.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: BlocBuilder<UserQrSaveBloc, UserQrSaveState>(
        builder: (context, state) {
          final isSaving = _isSavingProduction || state is UserQrSaveLoading;
          return Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2563EB), Color(0xFF1746AA)],
              ),
              borderRadius: BorderRadius.circular(15),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x262563EB),
                  blurRadius: 14,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: ElevatedButton.icon(
              onPressed: isSaving || _selectedBatchProduct == null ||
                  _hasPendingBatchProductChanges ||
                  _savingBatchProductChanges ? null : () {
                FocusManager.instance.primaryFocus?.unfocus();
                if (fromkey.currentState?.validate() != true) {
                  _showMessage('Please select Sub Inventory and Locator.');
                  return;
                }
                _stageSelectedProduct(sheetContext: sheetContext);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.transparent,
                disabledForegroundColor: Colors.white,
                elevation: 0,
                shadowColor: Colors.transparent,
                minimumSize: const Size.fromHeight(55),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              icon: isSaving
                  ? const SizedBox(
                width: 19, height: 19,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
                  : const Icon(Icons.check_circle_outline_rounded, size: 23),
              label: Text(isSaving
                  ? 'Submitting Products...'
                  : _selectedBatchProduct == null
                  ? 'Select a Product First'
                  : 'Confirm ${_selectedBatchProduct!.isByProduct ? 'Byproduct' : 'Product'} (${_selectedBatchProduct!.itemCode})',
                  style: const TextStyle(
                      fontSize: 15.5, fontWeight: FontWeight.w800)),
            ),
          );
        },
      ),
    );
  }

  // Dedicated compact history tile: presentation only. The API data, search,
  // Print QR navigation and refresh callbacks remain unchanged.
  String _qrHistoryDisplayValue(dynamic Function() getter,
      {String fallback = '—'}) {
    try {
      final value = getter()?.toString().trim() ?? '';
      if (value.isEmpty || value.toLowerCase() == 'null') return fallback;
      return value;
    } catch (_) {
      return fallback;
    }
  }

  // QR history lists records from several batches of the selected Org.
  // Read the batch number from EACH record, never from the currently selected
  // production form batch, which could belong to a different history entry.
  String _qrHistoryRecordField(
      dynamic record, {
        required List<String> keys,
        required List<dynamic Function()> getters,
        String fallback = '—',
      }) {
    for (final getter in getters) {
      final text = _qrHistoryDisplayValue(getter, fallback: '');
      if (text.isNotEmpty && text != '—') return text;
    }

    final normalizedKeys = keys
        .map((key) => key.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), ''))
        .toSet();

    for (final getMap in <dynamic Function()>[
          () => record,
          () => record.toJson(),
          () => record.toMap(),
    ]) {
      try {
        dynamic raw = getMap();
        if (raw is String) raw = jsonDecode(raw);
        if (raw is! Map) continue;
        for (final entry in raw.entries) {
          final key = entry.key.toString().toLowerCase()
              .replaceAll(RegExp(r'[^a-z0-9]'), '');
          if (!normalizedKeys.contains(key)) continue;
          if (entry.value is Map || entry.value is List) continue;
          final value = entry.value?.toString().trim() ?? '';
          if (value.isNotEmpty && value.toLowerCase() != 'null') return value;
        }
      } catch (_) {
        // Some model versions do not implement toMap/toJson.
      }
    }
    return fallback;
  }

  // Label on the left and value on the right, as shown in the QR tile preview.
  Widget _qrHistoryInfoRow({
    required String label,
    required String value,
  }) {
    final displayValue = value.trim().isEmpty ? '—' : value;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: _uiMuted,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              displayValue,
              textAlign: TextAlign.end,
              softWrap: true,
              style: const TextStyle(
                color: _uiNavy,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Show each label and its value side-by-side in the same row:
  // ORG: PE7                 Batch No: 7912
  Widget _qrHistorySummaryField({
    required String label,
    required String value,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label: ',
          style: const TextStyle(
            color: _uiMuted,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        Flexible(
          child: Text(
            value.trim().isEmpty ? '—' : value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: _uiNavy,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEnhancedQrHistoryTile({
    required dynamic record,
    required String selectedOrgCode,
    required VoidCallback onPrint,
  }) {
    final jobNo = _qrHistoryDisplayValue(() => record.jobno, fallback: '');
    final itemName = _qrHistoryDisplayValue(
          () => record.itemname,
      fallback: 'Item name unavailable',
    );
    // Some QR-history responses already combine item code + description
    // in itemname; others expose the code in its own field.
    final itemCode = _qrHistoryDisplayValue(
          () => record.itemcode,
      fallback: _qrHistoryDisplayValue(() => record.itemCode, fallback: ''),
    );
    final itemLabel = itemCode.isEmpty ||
        itemName.toLowerCase().startsWith(itemCode.toLowerCase())
        ? itemName
        : '$itemCode - $itemName';
    final goodQty = _qrHistoryDisplayValue(() => record.goodQty);
    final batchNo = _qrHistoryRecordField(
      record,
      keys: const [
        'batch_no', 'batchNo', 'batchNumber', 'batch_num', 'batch_num_display',
      ],
      getters: [
            () => record.batchNo,
            () => record.batchno,
            () => record.batch_no,
            () => record.batchNumber,
      ],
    );
    final orgCode = _qrHistoryRecordField(
      record,
      keys: const [
        'organization_code', 'organizationCode', 'org_code', 'orgCode',
        'organization_name', 'orgName',
      ],
      getters: [
            () => record.organizationCode,
            () => record.orgCode,
            () => record.orgcode,
            () => record.organizationName,
      ],
      // The QR history request is scoped by the selected Organization.
      fallback: selectedOrgCode.trim().isEmpty ? '—' : selectedOrgCode.trim(),
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFCEDFF5), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x101B3768),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Keep the existing Item Code + Description presentation.
          // Printing is a compact action on the right, not a separate tile.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(13, 8, 10, 8),
            color: const Color(0xFFF1F6FD),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    itemLabel,
                    style: const TextStyle(
                      color: _uiNavy,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                      height: 1.35,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: _uiBlue,
                  borderRadius: BorderRadius.circular(10),
                  child: IconButton(
                    onPressed: onPrint,
                    tooltip: 'Print QR',
                    icon: const Icon(Icons.print_rounded),
                    iconSize: 21,
                    color: Colors.white,
                    constraints: const BoxConstraints(
                      minWidth: 42,
                      minHeight: 42,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 9, 14, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _qrHistorySummaryField(
                        label: 'ORG',
                        value: orgCode,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _qrHistorySummaryField(
                        label: 'Batch No',
                        value: batchNo,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFE2EAF5)),
                const SizedBox(height: 6),
                _qrHistoryInfoRow(label: 'Job Order', value: jobNo),
                _qrHistoryInfoRow(label: 'Quantity', value: goodQty),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // The QR list has its own 340px scroll area. At its scroll limits, hand
  // unused swipe distance to the parent page instead of trapping the gesture.
  bool _forwardQrHistoryOverscroll(OverscrollNotification notification) {
    if (notification.depth != 0 || !_pageScrollController.hasClients) {
      return false;
    }

    final parentPosition = _pageScrollController.position;
    if (!parentPosition.hasContentDimensions) return false;

    final nextOffset = (parentPosition.pixels + notification.overscroll)
        .clamp(parentPosition.minScrollExtent, parentPosition.maxScrollExtent)
        .toDouble();
    if ((nextOffset - parentPosition.pixels).abs() < 0.01) return false;

    _pageScrollController.jumpTo(nextOffset);
    return true; // Consume the child's edge overscroll.
  }

  // Saved Production / QR History stays visible and expanded at all times.
  // Preserve search, QR printing, and refresh-after-print behavior.
  Widget _buildQrHistory() {
    return BlocBuilder<UserQrPrintBloc, UserQrPrintState>(
      builder: (context, state) {
        final dataList = state is UserQrPrintSuccess
            ? state.userBatchQrDataList.reversed.toList() : [];
        final results = qrSearchText.isEmpty
            ? dataList
            : dataList.where((entry) =>
            _qrSearchableText(entry).contains(qrSearchText)).toList();
        final selectedOrg =
            context.watch<VariableStateHandlerCubit<UserOrg>>().state;

        return Padding(
          padding: const EdgeInsets.only(top: 15),
          child: _sectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _sectionHeading(
                  icon: Icons.history_rounded,
                  title: 'Print Queue',
                  trailing: _smallTag('${dataList.length} saved', color: _uiTeal),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: qrSearchController,
                  decoration: InputDecoration(
                    hintText: 'Search job order, item or locator',
                    hintStyle: const TextStyle(fontSize: 12.5),
                    prefixIcon: const Icon(Icons.search_rounded, color: _uiMuted),
                    suffixIcon: qrSearchText.isEmpty ? null : IconButton(
                      tooltip: 'Clear Search',
                      icon: const Icon(Icons.close_rounded, size: 19),
                      onPressed: () {
                        qrSearchController.clear();
                        setState(() => qrSearchText = '');
                      },
                    ),
                    filled: true,
                    fillColor: _uiBackground,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 13),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: const BorderSide(color: _uiBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: const BorderSide(color: _uiBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: const BorderSide(color: _uiBlue),
                    ),
                  ),
                  onChanged: (value) =>
                      setState(() => qrSearchText = value.trim().toLowerCase()),
                ),
                const SizedBox(height: 12),
                if (results.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 25),
                    decoration: BoxDecoration(
                      color: _uiBackground,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.inbox_outlined,
                            size: 29, color: _uiMuted),
                        const SizedBox(height: 8),
                        Text(
                          selectedOrg == null
                              ? 'Select Org to view saved production history.'
                              : dataList.isEmpty
                              ? 'No saved production / QR history found.'
                              : 'No matching QR history found.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: _uiMuted, fontSize: 12.5),
                        ),
                      ],
                    ),
                  )
                else
                  SizedBox(
                    height: 340,
                    child: NotificationListener<OverscrollNotification>(
                      onNotification: _forwardQrHistoryOverscroll,
                      child: ListView.separated(
                        physics: const ClampingScrollPhysics(),
                        itemCount: results.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 9),
                        itemBuilder: (context, index) {
                          final record = results[index];
                          return _buildEnhancedQrHistoryTile(
                            record: record,
                            selectedOrgCode: selectedOrg?.organizationCode ?? '',
                            onPrint: () async {
                              final selectedOrg = context
                                  .read<VariableStateHandlerCubit<UserOrg>>().state;
                              if (selectedOrg == null) return;
                              final isPrinted = await context.pushNamed<bool>(
                                PrintQrScreen.routeName,
                                extra: {
                                  'userBatchQrData': record,
                                  'userQrPrintBlocCtx': context,
                                  'userOrg': selectedOrg,
                                  'type': 'NO_LOT',
                                },
                              );
                              if (!context.mounted) return;
                              if (isPrinted == true) {
                                context.read<UserQrPrintBloc>().add(
                                  GetUserQrPrintData(
                                    userid: loggedUser.userId,
                                    orgid: selectedOrg.organizationId.toString(),
                                    type: 'NO_LOT',
                                  ),
                                );
                              }
                            },
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<UserOrgBloc, UserOrgState>(
          listener: (context, state) {
            _tryApplyInitialOrganization(state);
          },
        ),
        BlocListener<SubInvListBloc, SubInvListState>(
          listener: (context, state) {
            _tryRestoreStagedSubInventory(state);
          },
        ),
        BlocListener<LocatorListBloc, LocatorListState>(
          listener: (context, state) {
            _tryRestoreStagedLocator(state);
          },
        ),
        BlocListener<ShiftDataBloc, ShiftDataState>(
          listener: (context, state) {
            _tryRestoreShift(state);
            _reconcileShiftSelection(state);
          },
        ),
        BlocListener<ProdBatchDataBloc, ProdBatchDataState>(
          listener: (context, state) {
            _tryApplyInitialBatch(state);
          },
        ),
        // Product submissions are coordinated by _submitAllProductions.
        BlocListener<BatchCompActBloc, BatchCompActState>(
          listener: (context, state) {
            if (state.saveStatus == RequestStatus.success) {
              _onSelectedBatchCompleted();
            } else if (state.saveStatus == RequestStatus.failure) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(state.error?.toString() ?? 'Batch completion failed.'),
                backgroundColor: Colors.red,
              ));
            }
          },
        ),
      ],
      child: PopScope(
        canPop: !_isSavingProduction && !_savingBatchProductChanges,
        child: Scaffold(
          backgroundColor: _uiBackground,
          resizeToAvoidBottomInset: true,
          appBar: CommonAppBar(appBartitle: 'opm49'+widget.fromName),







          body: SafeArea(
            child: AbsorbPointer(
              absorbing: _isSavingProduction,
              child: SingleChildScrollView(
                controller: _pageScrollController,
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 22),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildBatchSelectionSection(),
                        _buildBatchMaterialTabs(),
                        _buildQrHistory(),
                        const SizedBox(height: 90),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          bottomNavigationBar: const UserDetailsWidget(),
        ),
      ),
    );
  }
}

