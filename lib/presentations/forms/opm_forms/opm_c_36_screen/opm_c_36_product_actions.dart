part of 'opm_c_36_screen.dart';

extension _OpmC36ProductActionExtension on _OpmC36BodyState {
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
    await _ensureOrganizationItemsLoaded();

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
                                qty < 0 ||
                                costAlloc ==
                                    null ||
                                costAlloc <
                                    0) {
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
  // VALIDATE PRODUCT COST ALLOCATION
  // ============================================================

}
