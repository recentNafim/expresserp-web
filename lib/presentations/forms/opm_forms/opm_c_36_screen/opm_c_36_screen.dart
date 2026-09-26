import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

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
  static const Color _primaryColor = Color(0xFF0D5CBD);

  static const String _apiUrl =
      'https://e102.ideolive.com:8020/ords/rpro/batch/batch_update';

  // ============================================================
  // SEARCH CONTROLLERS
  // ============================================================

  final TextEditingController _organizationController =
  TextEditingController();

  final TextEditingController _batchNoController =
  TextEditingController();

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

    _userName = _getLoggedUserId();

    log('OPM-C-36 Logged User: $_userName');
  }

  @override
  void dispose() {
    _organizationController.dispose();
    _batchNoController.dispose();

    super.dispose();
  }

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
  // VALIDATE SEARCH
  // ============================================================

  bool _validateSearchFields() {
    final String organizationText =
    _organizationController.text.trim();

    final String batchNo =
    _batchNoController.text.trim();

    if (organizationText.isEmpty) {
      _showMessage(
        'Please enter Organization ID',
      );

      return false;
    }

    if (int.tryParse(organizationText) == null) {
      _showMessage(
        'Organization ID must be numeric',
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
      final Uri uri = Uri.parse(
        _apiUrl,
      ).replace(
        queryParameters: {
          'p_organization_id':
          organizationId.toString(),
          'p_batch_no': batchNo,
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

      if (!mounted) {
        return;
      }

      setState(() {
        _batchData = data;

        _ingredients = ingredients;
        _products = products;

        _isLoading = false;
        _errorMessage = null;
      });

      log(
        'Ingredients: ${ingredients.length}',
      );

      log(
        'Products: ${products.length}',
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

        _ingredients = [];
        _products = [];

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

  // ============================================================
  // EDIT QTY
  // ============================================================

  Future<void> _editQuantity(
      BatchMaterial item,
      ) async {
    final int? materialDetailId =
        item.materialDetailId;

    if (materialDetailId == null) {
      _showMessage(
        'Material Detail ID not found',
      );

      return;
    }

    // Product already replaced.
    if (item.lineType == 1 &&
        _pendingProductChanges.containsKey(
          materialDetailId,
        )) {
      _showMessage(
        'Product Change is already pending for this product.',
      );

      return;
    }

    final TextEditingController qtyController =
    TextEditingController(
      text: _formatNumber(
        item.planQty,
      ),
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

                  TextField(
                    controller: qtyController,

                    // IMPORTANT:
                    // No autofocus here.
                    keyboardType:
                    const TextInputType
                        .numberWithOptions(
                      decimal: true,
                    ),

                    decoration:
                    InputDecoration(
                      labelText:
                      'Plan Quantity',
                      suffixText:
                      item.uom,
                      errorText: error,
                      border:
                      const OutlineInputBorder(),
                    ),
                  ),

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

                        if (qty == null) {
                          setModalState(
                                () {
                              error =
                              'Enter valid quantity';
                            },
                          );

                          return;
                        }

                        if (qty < 0) {
                          setModalState(
                                () {
                              error =
                              'Quantity cannot be negative';
                            },
                          );

                          return;
                        }

                        await _safeCloseBottomSheet<num>(
                          sheetContext,
                          qty,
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
                ],
              ),
            );
          },
        );
      },
    );

    // IMPORTANT:
    // Don't immediately dispose after BottomSheet closes.
    _disposeControllersLater(
      [
        qtyController,
      ],
    );

    if (newQty == null) {
      return;
    }

    _setUpdateQtyAction(
      item: item,
      newQty: newQty,
    );
  }

  // ============================================================
  // UPDATE_QTY ACTION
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

    // Remove previous UPDATE_QTY for same item.
    _pendingActions.removeWhere(
          (action) =>
      action['action'] ==
          'UPDATE_QTY' &&
          _toInt(
            action[
            'material_detail_id'],
          ) ==
              materialDetailId,
    );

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

    final int productIndex =
    _products.indexWhere(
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

      if (productIndex >= 0) {
        _products[productIndex] =
            _products[
            productIndex]
                .copyWith(
              planQty: newQty,
            );
      }
    });
  }

  // ============================================================
  // ADD INGREDIENT
  // ============================================================

  Future<void>
  _showAddIngredientSheet() async {
    final TextEditingController
    inventoryController =
    TextEditingController();

    final TextEditingController
    qtyController =
    TextEditingController();

    final TextEditingController
    uomController =
    TextEditingController(
      text: 'KG',
    );

    String? error;

    final PendingIngredient? result =
    await showModalBottomSheet<
        PendingIngredient>(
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
                5,
                20,
                MediaQuery.of(context)
                    .viewInsets
                    .bottom +
                    20,
              ),
              child:
              SingleChildScrollView(
                child: Column(
                  mainAxisSize:
                  MainAxisSize.min,
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Add Ingredient',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight:
                        FontWeight.w700,
                      ),
                    ),

                    const SizedBox(
                      height: 20,
                    ),

                    TextField(
                      controller:
                      inventoryController,
                      keyboardType:
                      TextInputType.number,
                      textInputAction:
                      TextInputAction.next,
                      decoration:
                      const InputDecoration(
                        labelText:
                        'Inventory Item ID',
                        hintText:
                        'Example: 331996',
                        prefixIcon: Icon(
                          Icons
                              .inventory_2_outlined,
                        ),
                        border:
                        OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    Row(
                      children: [
                        Expanded(
                          child:
                          TextField(
                            controller:
                            qtyController,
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
                            uomController,
                            textCapitalization:
                            TextCapitalization
                                .characters,
                            decoration:
                            const InputDecoration(
                              labelText:
                              'UOM',
                              border:
                              OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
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

                    SizedBox(
                      width:
                      double.infinity,
                      height: 48,
                      child:
                      ElevatedButton.icon(
                        style:
                        _blueButtonStyle(),

                        onPressed: () async {
                          final int?
                          inventoryId =
                          int.tryParse(
                            inventoryController
                                .text
                                .trim(),
                          );

                          final num? qty =
                          num.tryParse(
                            qtyController
                                .text
                                .trim(),
                          );

                          final String uom =
                          uomController
                              .text
                              .trim()
                              .toUpperCase();

                          if (inventoryId ==
                              null ||
                              qty == null ||
                              qty < 0 ||
                              uom.isEmpty) {
                            setModalState(
                                  () {
                                error =
                                'Enter valid Inventory Item ID, Qty and UOM.';
                              },
                            );

                            return;
                          }

                          await _safeCloseBottomSheet<
                              PendingIngredient>(
                            sheetContext,
                            PendingIngredient(
                              inventoryItemId:
                              inventoryId,
                              planQty:
                              qty,
                              uom: uom,
                            ),
                          );
                        },

                        icon:
                        const Icon(
                          Icons.add,
                          color:
                          Colors.white,
                        ),

                        label:
                        const Text(
                          'Add Ingredient',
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

    // IMPORTANT:
    // Delayed dispose to avoid detached RenderEditable.
    _disposeControllersLater(
      [
        inventoryController,
        qtyController,
        uomController,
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

                            TextField(
                              controller:
                              rows[index]
                                  .inventoryItemId,
                              keyboardType:
                              TextInputType
                                  .number,
                              textInputAction:
                              TextInputAction
                                  .next,
                              decoration:
                              const InputDecoration(
                                labelText:
                                'Inventory Item ID',
                                hintText:
                                'Example: 321429',
                                border:
                                OutlineInputBorder(),
                              ),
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
                                qty < 0 ||
                                costAlloc ==
                                    null ||
                                costAlloc <
                                    0) {
                              setModalState(
                                    () {
                                  error =
                                  'Enter valid Inventory Item ID, Plan Qty and Cost Allocation for every product.';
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
                          // VALIDATE TOTAL COST ALLOCATION
                          // --------------------------------------

                          final double total =
                          replacements
                              .fold<
                              double>(
                            0,
                                (
                                sum,
                                product,
                                ) =>
                            sum +
                                product
                                    .costAlloc,
                          );

                          if ((total - 1.0)
                              .abs() >
                              0.0001) {
                            setModalState(
                                  () {
                                error =
                                'Total Cost Allocation must be 1.00';
                              },
                            );

                            return;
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
  // SUBMIT POST
  // ============================================================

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

    if (_isSubmitting) {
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
      final Map<String, dynamic> body = {
        'organization_id':
        organizationId,
        'batch_no':
        batchNo,
        'user_name':
        _userName,
        'actions':
        _pendingActions,
      };

      log('============================================');
      log('OPM-C-36 POST');
      log('URL: $_apiUrl');
      log(
        'BODY: ${jsonEncode(body)}',
      );
      log('============================================');

      final http.Response response =
      await http.post(
        Uri.parse(
          _apiUrl,
        ),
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

      _showMessage(
        'Batch updated successfully',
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
            'All unsaved Ingredient and Product changes will be removed.',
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
          Row(
            children: [
              // ================================================
              // ORGANIZATION
              // ================================================

              Expanded(
                child:
                TextField(
                  controller:
                  _organizationController,

                  enabled:
                  !_isSubmitting,

                  keyboardType:
                  TextInputType.number,

                  textInputAction:
                  TextInputAction.next,

                  decoration:
                  InputDecoration(
                    labelText:
                    'Organization ID',

                    prefixIcon:
                    const Icon(
                      Icons
                          .business_outlined,
                    ),

                    border:
                    OutlineInputBorder(
                      borderRadius:
                      BorderRadius
                          .circular(
                        10,
                      ),
                    ),

                    isDense:
                    true,
                  ),
                ),
              ),

              const SizedBox(
                width: 10,
              ),

              // ================================================
              // BATCH
              // ================================================

              Expanded(
                child:
                TextField(
                  controller:
                  _batchNoController,

                  enabled:
                  !_isSubmitting,

                  textInputAction:
                  TextInputAction.search,

                  onSubmitted:
                      (_) {
                    _searchBatch();
                  },

                  decoration:
                  InputDecoration(
                    labelText:
                    'Batch No',

                    prefixIcon:
                    const Icon(
                      Icons.numbers,
                    ),

                    border:
                    OutlineInputBorder(
                      borderRadius:
                      BorderRadius
                          .circular(
                        10,
                      ),
                    ),

                    isDense:
                    true,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 10,
          ),

          // ====================================================
          // SEARCH BUTTON
          // ====================================================

          SizedBox(
            width:
            double.infinity,
            height: 48,
            child:
            ElevatedButton.icon(
              onPressed:
              (_isLoading ||
                  _isSubmitting)
                  ? null
                  : _searchBatch,

              style:
              _blueButtonStyle(),

              icon:
              const Icon(
                Icons.search,
                color:
                Colors.white,
              ),

              label:
              const Text(
                'Search Batch',
                style:
                TextStyle(
                  color:
                  Colors.white,
                  fontSize:
                  15,
                  fontWeight:
                  FontWeight.w600,
                ),
              ),
            ),
          ),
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

                    Flexible(
                      child:
                      Text(
                        'Ingredients (${_ingredients.length})',
                        maxLines:
                        1,
                        overflow:
                        TextOverflow
                            .ellipsis,
                      ),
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

                    Flexible(
                      child:
                      Text(
                        'Products (${_products.length})',
                        maxLines:
                        1,
                        overflow:
                        TextOverflow
                            .ellipsis,
                      ),
                    ),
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
      ],
    );
  }

  // ============================================================
  // INGREDIENT LIST
  // ============================================================

  Widget _buildIngredientList() {
    final List<Widget> widgets =
    [];

    // ==========================================================
    // ADD INGREDIENT BUTTON
    // ==========================================================

    widgets.add(
      SizedBox(
        width:
        double.infinity,
        height: 46,
        child:
        OutlinedButton.icon(
          onPressed:
          _isSubmitting
              ? null
              : _showAddIngredientSheet,

          icon:
          const Icon(
            Icons.add,
          ),

          label:
          const Text(
            'Add Ingredient',
          ),
        ),
      ),
    );

    // ==========================================================
    // PENDING NEW INGREDIENTS
    // ==========================================================

    if (_pendingAddedIngredients
        .isNotEmpty) {
      widgets.add(
        const SizedBox(
          height: 12,
        ),
      );

      widgets.add(
        const Text(
          'Pending New Ingredients',
          style:
          TextStyle(
            fontSize:
            13,
            fontWeight:
            FontWeight.w700,
          ),
        ),
      );

      widgets.add(
        const SizedBox(
          height: 8,
        ),
      );

      for (final PendingIngredient item
      in _pendingAddedIngredients
          .values) {
        widgets.add(
          _buildPendingIngredientCard(
            item,
          ),
        );

        widgets.add(
          const SizedBox(
            height: 8,
          ),
        );
      }
    }

    // ==========================================================
    // EMPTY
    // ==========================================================

    if (_ingredients.isEmpty) {
      widgets.add(
        const SizedBox(
          height: 100,
        ),
      );

      widgets.add(
        Center(
          child:
          Text(
            'No ingredient found',
            style:
            TextStyle(
              color: Colors
                  .grey.shade600,
            ),
          ),
        ),
      );
    }

    // ==========================================================
    // INGREDIENT CARDS
    // ==========================================================

    for (int index = 0;
    index < _ingredients.length;
    index++) {
      widgets.add(
        _buildMaterialCard(
          _ingredients[index],
          index,
        ),
      );

      widgets.add(
        const SizedBox(
          height: 9,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh:
      _refreshBatchData,
      child:
      ListView(
        physics:
        const AlwaysScrollableScrollPhysics(),

        padding:
        const EdgeInsets.fromLTRB(
          12,
          12,
          12,
          30,
        ),

        children:
        widgets,
      ),
    );
  }

  // ============================================================
  // PRODUCT LIST
  // ============================================================

  Widget _buildProductList() {
    if (_products.isEmpty) {
      return RefreshIndicator(
        onRefresh:
        _refreshBatchData,
        child:
        ListView(
          physics:
          const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height:
              300,
              child:
              Center(
                child:
                Text(
                  'No product found',
                  style:
                  TextStyle(
                    color:
                    Colors.grey.shade600,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh:
      _refreshBatchData,
      child:
      ListView.separated(
        physics:
        const AlwaysScrollableScrollPhysics(),

        padding:
        const EdgeInsets.fromLTRB(
          12,
          12,
          12,
          30,
        ),

        itemCount:
        _products.length,

        separatorBuilder:
            (
            context,
            index,
            ) {
          return const SizedBox(
            height:
            9,
          );
        },

        itemBuilder:
            (
            context,
            index,
            ) {
          return _buildMaterialCard(
            _products[index],
            index,
          );
        },
      ),
    );
  }

  // ============================================================
  // MATERIAL CARD
  // ============================================================

  Widget _buildMaterialCard(
      BatchMaterial item,
      int index,
      ) {
    final bool isIngredient =
        item.lineType == -1;

    final bool qtyEdited =
        item.materialDetailId != null &&
            _hasPendingQtyChange(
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
                Container(
                  width:
                  40,
                  height:
                  40,
                  alignment:
                  Alignment.center,

                  decoration:
                  BoxDecoration(
                    color: isIngredient
                        ? Colors.orange
                        .withOpacity(
                      0.10,
                    )
                        : Colors.green
                        .withOpacity(
                      0.10,
                    ),

                    borderRadius:
                    BorderRadius.circular(
                      10,
                    ),
                  ),

                  child:
                  Text(
                    item.lineNo
                        ?.toString() ??
                        '${index + 1}',

                    style:
                    TextStyle(
                      fontWeight:
                      FontWeight.bold,

                      color: isIngredient
                          ? Colors.orange
                          .shade800
                          : Colors.green
                          .shade700,
                    ),
                  ),
                ),

                const SizedBox(
                  width: 11,
                ),

                Expanded(
                  child:
                  Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.itemDescription
                            .isEmpty
                            ? '-'
                            : item.itemDescription,

                        style:
                        const TextStyle(
                          fontSize:
                          15,
                          fontWeight:
                          FontWeight.w700,
                          height:
                          1.3,
                        ),
                      ),

                      const SizedBox(
                        height: 5,
                      ),

                      Row(
                        children: [
                          Icon(
                            Icons.qr_code,
                            size:
                            15,
                            color:
                            Colors.grey.shade500,
                          ),

                          const SizedBox(
                            width:
                            6,
                          ),

                          Expanded(
                            child:
                            Text(
                              item.itemCode
                                  .isEmpty
                                  ? '-'
                                  : item.itemCode,

                              style:
                              TextStyle(
                                fontSize:
                                13,
                                color: Colors
                                    .grey.shade600,
                              ),
                            ),
                          ),
                        ],
                      ),

                      if (qtyEdited) ...[
                        const SizedBox(
                          height:
                          6,
                        ),

                        _buildPendingBadge(
                          'Quantity Edited',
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
                    title:
                    'Actual Qty',

                    value:
                    '${_formatNumber(item.actualQty)} ${item.uom}',

                    icon:
                    Icons.check_circle_outline,
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 10,
            ),

            // ==================================================
            // STOCK / UOM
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
                  ),
                ),

                const SizedBox(
                  width: 10,
                ),

                Expanded(
                  child:
                  _buildInfoItem(
                    title:
                    'UOM',

                    value:
                    item.uom.isEmpty
                        ? '-'
                        : item.uom,

                    icon:
                    Icons.straighten,
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 12,
            ),

            // ==================================================
            // IDs
            // ==================================================

            Row(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Expanded(
                  child:
                  _buildSmallText(
                    title:
                    'Inventory Item ID',

                    value:
                    item.inventoryItemId
                        ?.toString() ??
                        '-',
                  ),
                ),

                const SizedBox(
                  width: 8,
                ),

                Expanded(
                  child:
                  _buildSmallText(
                    title:
                    'Material Detail ID',

                    value:
                    item.materialDetailId
                        ?.toString() ??
                        '-',
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 14,
            ),

            // ==================================================
            // INGREDIENT ACTION
            // ==================================================

            if (isIngredient)
              SizedBox(
                width:
                double.infinity,
                height:
                48,
                child:
                OutlinedButton.icon(
                  onPressed:
                  _isSubmitting
                      ? null
                      : () {
                    _editQuantity(
                      item,
                    );
                  },

                  icon:
                  const Icon(
                    Icons.edit_outlined,
                  ),

                  label:
                  const Text(
                    'Edit Quantity',
                  ),
                ),
              )

            // ==================================================
            // PRODUCT ACTIONS
            // ==================================================
            else
              Row(
                children: [
                  Expanded(
                    child:
                    SizedBox(
                      height:
                      48,
                      child:
                      OutlinedButton.icon(
                        onPressed:
                        _isSubmitting
                            ? null
                            : () {
                          _editQuantity(
                            item,
                          );
                        },

                        icon:
                        const Icon(
                          Icons.edit_outlined,
                        ),

                        label:
                        const Text(
                          'Edit Qty',
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(
                    width:
                    8,
                  ),

                  Expanded(
                    child:
                    SizedBox(
                      height:
                      48,
                      child:
                      ElevatedButton.icon(
                        onPressed:
                        _isSubmitting
                            ? null
                            : () {
                          _showProductChangeSheet(
                            item,
                          );
                        },

                        style:
                        _blueButtonStyle(),

                        icon:
                        const Icon(
                          Icons.swap_horiz,
                          color:
                          Colors.white,
                        ),

                        label:
                        const Text(
                          'Change',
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
                  ),
                ],
              ),

            // ==================================================
            // UNDO PRODUCT CHANGE
            // ==================================================

            if (productChange != null) ...[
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
                  'Inventory Item ID: ${item.inventoryItemId}',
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
    return Center(
      child:
      Column(
        mainAxisSize:
        MainAxisSize.min,
        children: [
          Icon(
            Icons.manage_search,
            size:
            65,
            color:
            Colors.grey.shade400,
          ),

          const SizedBox(
            height: 12,
          ),

          const Text(
            'Search Batch',
            style:
            TextStyle(
              fontSize:
              18,
              fontWeight:
              FontWeight.w600,
            ),
          ),

          const SizedBox(
            height: 6,
          ),

          Text(
            'Enter Organization ID and Batch No',
            style:
            TextStyle(
              fontSize:
              13,
              color:
              Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ERROR VIEW
  // ============================================================

  Widget _buildErrorView() {
    return Center(
      child:
      Padding(
        padding:
        const EdgeInsets.all(
          24,
        ),

        child:
        Column(
          mainAxisSize:
          MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size:
              55,
              color:
              Colors.red.shade400,
            ),

            const SizedBox(
              height: 12,
            ),

            Text(
              _errorMessage ??
                  'Something went wrong',
              textAlign:
              TextAlign.center,
            ),

            const SizedBox(
              height: 15,
            ),

            ElevatedButton.icon(
              style:
              _blueButtonStyle(),

              onPressed:
              _loadBatchData,

              icon:
              const Icon(
                Icons.refresh,
                color:
                Colors.white,
              ),

              label:
              const Text(
                'Retry',
                style:
                TextStyle(
                  color:
                  Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // INFO ITEM
  // ============================================================

  Widget _buildInfoItem({
    required String title,
    required String value,
    required IconData icon,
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
        color:
        Colors.grey.shade50,

        borderRadius:
        BorderRadius.circular(
          8,
        ),

        border:
        Border.all(
          color:
          Colors.grey.shade200,
        ),
      ),

      child:
      Row(
        children: [
          Icon(
            icon,
            size:
            17,
            color:
            Colors.grey.shade600,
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
                    color:
                    Colors.grey.shade600,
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
                  style:
                  const TextStyle(
                    fontSize:
                    12,
                    fontWeight:
                    FontWeight.w600,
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
      action['action'] ==
          'UPDATE_QTY' &&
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

  final String uom;
  final String primaryUom;

  final num currentStock;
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
    required this.uom,
    required this.primaryUom,
    required this.currentStock,
    required this.costAlloc,
    required this.releaseType,
    required this.yieldType,
    required this.contributeYield,
    required this.contributeStepQty,
  });

  factory BatchMaterial.fromJson(
      Map<String, dynamic> json,
      ) {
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

      actualQty:
      _parseNum(
        json['actual_qty'],
      ),

      uom:
      json['uom']
          ?.toString() ??
          '',

      primaryUom:
      json['primary_uom']
          ?.toString() ??
          '',

      currentStock:
      _parseNum(
        json['current_stock'],
      ),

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

      actualQty:
      actualQty,

      uom:
      uom,

      primaryUom:
      primaryUom,

      currentStock:
      currentStock,

      costAlloc:
      costAlloc,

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

  const PendingIngredient({
    required this.inventoryItemId,
    required this.planQty,
    required this.uom,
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