// part of 'opm_c_36_screen.dart';
//
// extension _OpmC36IngredientActionExtension on _OpmC36BodyState {
//   // ============================================================
//   // EDIT INGREDIENT QTY
//   // ============================================================
//
//   Future<void> _editQuantity(
//       BatchMaterial item,
//       ) async {
//     // Product uses the new UPDATE_PRODUCT contract because Cost Allocation
//     // must travel together with Plan Qty.
//     if (item.lineType == 1) {
//       await _editProduct(item);
//       return;
//     }
//
//     final int? materialDetailId =
//         item.materialDetailId;
//
//     if (materialDetailId == null) {
//       _showMessage(
//         'Material Detail ID not found',
//       );
//       return;
//     }
//
//     final TextEditingController qtyController =
//     TextEditingController(
//       text: _formatNumber(
//         item.planQty,
//       ),
//     );
//
//     String? error;
//
//     final num? newQty =
//     await showModalBottomSheet<num>(
//       context: context,
//       isScrollControlled: true,
//       showDragHandle: true,
//       builder: (BuildContext sheetContext) {
//         return StatefulBuilder(
//           builder: (
//               BuildContext context,
//               StateSetter setModalState,
//               ) {
//             return Padding(
//               padding: EdgeInsets.fromLTRB(
//                 20,
//                 10,
//                 20,
//                 MediaQuery.of(context)
//                     .viewInsets
//                     .bottom +
//                     20,
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment:
//                 CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     item.itemDescription,
//                     style: const TextStyle(
//                       fontSize: 18,
//                       fontWeight:
//                       FontWeight.w700,
//                     ),
//                   ),
//
//                   const SizedBox(
//                     height: 5,
//                   ),
//
//                   Text(
//                     item.itemCode,
//                     style: TextStyle(
//                       color:
//                       Colors.grey.shade600,
//                     ),
//                   ),
//
//                   const SizedBox(
//                     height: 20,
//                   ),
//
//                   TextField(
//                     controller: qtyController,
//                     keyboardType:
//                     const TextInputType
//                         .numberWithOptions(
//                       decimal: true,
//                     ),
//                     decoration:
//                     InputDecoration(
//                       labelText:
//                       'Plan Quantity',
//                       suffixText:
//                       item.uom,
//                       errorText: error,
//                       border:
//                       const OutlineInputBorder(),
//                     ),
//                   ),
//
//                   const SizedBox(
//                     height: 16,
//                   ),
//
//                   SizedBox(
//                     width:
//                     double.infinity,
//                     height: 48,
//                     child:
//                     ElevatedButton.icon(
//                       style:
//                       _blueButtonStyle(),
//                       onPressed: () async {
//                         final num? qty =
//                         num.tryParse(
//                           qtyController.text
//                               .trim(),
//                         );
//
//                         if (qty == null) {
//                           setModalState(
//                                 () {
//                               error =
//                               'Enter valid quantity';
//                             },
//                           );
//                           return;
//                         }
//
//                         if (qty < 0) {
//                           setModalState(
//                                 () {
//                               error =
//                               'Quantity cannot be negative';
//                             },
//                           );
//                           return;
//                         }
//
//                         await _safeCloseBottomSheet<num>(
//                           sheetContext,
//                           qty,
//                         );
//                       },
//                       icon:
//                       const Icon(
//                         Icons.check,
//                         color:
//                         Colors.white,
//                       ),
//                       label:
//                       const Text(
//                         'Apply Change',
//                         style:
//                         TextStyle(
//                           color:
//                           Colors.white,
//                           fontWeight:
//                           FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),
//
//                   const SizedBox(height: 40),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//
//     _disposeControllersLater(
//       [
//         qtyController,
//       ],
//     );
//
//     if (newQty == null) {
//       return;
//     }
//
//     _setUpdateQtyAction(
//       item: item,
//       newQty: newQty,
//     );
//   }
//
//   // ============================================================
//   // EDIT PRODUCT: PLAN QTY + COST ALLOCATION
//   // ============================================================
//
//   Future<void> _editProduct(
//       BatchMaterial item,
//       ) async {
//     final int? materialDetailId =
//         item.materialDetailId;
//
//     if (materialDetailId == null) {
//       _showMessage(
//         'Material Detail ID not found',
//       );
//       return;
//     }
//
//     final TextEditingController qtyController =
//     TextEditingController(
//       text: _formatNumber(
//         item.planQty,
//       ),
//     );
//
//     final TextEditingController costAllocController =
//     TextEditingController(
//       text: _formatNumber(
//         item.costAlloc,
//       ),
//     );
//
//     String? error;
//
//     final Map<String, num>? result =
//     await showModalBottomSheet<Map<String, num>>(
//       context: context,
//       isScrollControlled: true,
//       showDragHandle: true,
//       builder: (BuildContext sheetContext) {
//         return StatefulBuilder(
//           builder: (
//               BuildContext context,
//               StateSetter setModalState,
//               ) {
//             return Padding(
//               padding: EdgeInsets.fromLTRB(
//                 20,
//                 10,
//                 20,
//                 MediaQuery.of(context)
//                     .viewInsets
//                     .bottom +
//                     20,
//               ),
//               child: SingleChildScrollView(
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment:
//                   CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Edit Product',
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight:
//                         FontWeight.w700,
//                       ),
//                     ),
//
//                     const SizedBox(height: 6),
//
//                     Text(
//                       item.itemDescription.isEmpty
//                           ? '-'
//                           : item.itemDescription,
//                       style: const TextStyle(
//                         fontSize: 14,
//                         fontWeight:
//                         FontWeight.w600,
//                       ),
//                     ),
//
//                     const SizedBox(height: 3),
//
//                     Text(
//                       'Item Code: ${item.itemCode.isEmpty ? '-' : item.itemCode}',
//                       style: TextStyle(
//                         color:
//                         Colors.grey.shade600,
//                         fontSize: 12,
//                       ),
//                     ),
//
//                     const SizedBox(height: 20),
//
//                     TextField(
//                       controller: qtyController,
//                       keyboardType:
//                       const TextInputType
//                           .numberWithOptions(
//                         decimal: true,
//                       ),
//                       textInputAction:
//                       TextInputAction.next,
//                       decoration: InputDecoration(
//                         labelText:
//                         'Plan Quantity',
//                         suffixText:
//                         item.uom,
//                         border:
//                         const OutlineInputBorder(),
//                       ),
//                     ),
//
//                     const SizedBox(height: 12),
//
//                     TextField(
//                       controller:
//                       costAllocController,
//                       keyboardType:
//                       const TextInputType
//                           .numberWithOptions(
//                         decimal: true,
//                       ),
//                       textInputAction:
//                       TextInputAction.done,
//                       decoration:
//                       const InputDecoration(
//                         labelText:
//                         'Cost Allocation',
//                         hintText:
//                         'Example: 0.9256',
//                         border:
//                         OutlineInputBorder(),
//                       ),
//                     ),
//
//                     if (error != null) ...[
//                       const SizedBox(height: 10),
//                       Text(
//                         error!,
//                         style:
//                         const TextStyle(
//                           color: Colors.red,
//                           fontSize: 12,
//                         ),
//                       ),
//                     ],
//
//                     const SizedBox(height: 18),
//
//                     SizedBox(
//                       width: double.infinity,
//                       height: 48,
//                       child: ElevatedButton.icon(
//                         style:
//                         _blueButtonStyle(),
//                         onPressed: () async {
//                           final num? qty =
//                           num.tryParse(
//                             qtyController.text
//                                 .trim(),
//                           );
//
//                           final double? costAlloc =
//                           double.tryParse(
//                             costAllocController.text
//                                 .trim(),
//                           );
//
//                           if (qty == null || qty < 0) {
//                             setModalState(
//                                   () {
//                                 error =
//                                 'Enter valid Plan Quantity.';
//                               },
//                             );
//                             return;
//                           }
//
//                           if (costAlloc == null ||
//                               costAlloc < 0 ||
//                               costAlloc > 1) {
//                             setModalState(
//                                   () {
//                                 error =
//                                 'Cost Allocation must be between 0 and 1.';
//                               },
//                             );
//                             return;
//                           }
//
//                           await _safeCloseBottomSheet<Map<String, num>>(
//                             sheetContext,
//                             <String, num>{
//                               'plan_qty': qty,
//                               'cost_alloc': costAlloc,
//                             },
//                           );
//                         },
//                         icon:
//                         const Icon(
//                           Icons.check,
//                           color:
//                           Colors.white,
//                         ),
//                         label:
//                         const Text(
//                           'Apply Product Change',
//                           style: TextStyle(
//                             color:
//                             Colors.white,
//                             fontWeight:
//                             FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     ),
//
//                     const SizedBox(height: 40),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//
//     _disposeControllersLater(
//       [
//         qtyController,
//         costAllocController,
//       ],
//     );
//
//     if (result == null) {
//       return;
//     }
//
//     _setUpdateProductAction(
//       item: item,
//       newQty: result['plan_qty']!,
//       newCostAlloc:
//       result['cost_alloc']!,
//     );
//   }
//
//   // ============================================================
//   // UPDATE_QTY ACTION - INGREDIENT ONLY
//   // ============================================================
//
//   void _setUpdateQtyAction({
//     required BatchMaterial item,
//     required num newQty,
//   }) {
//     final int? materialDetailId =
//         item.materialDetailId;
//
//     if (materialDetailId == null) {
//       return;
//     }
//
//     // Product must use UPDATE_PRODUCT in the new API.
//     if (item.lineType == 1) {
//       return;
//     }
//
//     _pendingActions.removeWhere(
//           (action) =>
//       action['action'] ==
//           'UPDATE_QTY' &&
//           _toInt(
//             action[
//             'material_detail_id'],
//           ) ==
//               materialDetailId,
//     );
//
//     _pendingActions.add({
//       'action': 'UPDATE_QTY',
//       'material_detail_id':
//       materialDetailId,
//       'plan_qty': newQty,
//     });
//
//     final int ingredientIndex =
//     _ingredients.indexWhere(
//           (element) =>
//       element.materialDetailId ==
//           materialDetailId,
//     );
//
//     setState(() {
//       if (ingredientIndex >= 0) {
//         _ingredients[ingredientIndex] =
//             _ingredients[
//             ingredientIndex]
//                 .copyWith(
//               planQty: newQty,
//             );
//       }
//     });
//   }
//
//   // ============================================================
//   // UPDATE_PRODUCT ACTION - NEW API CONTRACT
//   // ============================================================
//
//   void _setUpdateProductAction({
//     required BatchMaterial item,
//     required num newQty,
//     required num newCostAlloc,
//   }) {
//     final int? materialDetailId =
//         item.materialDetailId;
//
//     if (materialDetailId == null) {
//       return;
//     }
//
//     // Remove any old action for this product so only the latest values go
//     // to the API. Also removes legacy PRODUCT_CHANGE if it somehow exists.
//     _pendingActions.removeWhere(
//           (action) {
//         final String actionType =
//             action['action']
//                 ?.toString() ??
//                 '';
//
//         if ((actionType == 'UPDATE_PRODUCT' ||
//             actionType == 'UPDATE_QTY') &&
//             _toInt(
//               action['material_detail_id'],
//             ) ==
//                 materialDetailId) {
//           return true;
//         }
//
//         if (actionType == 'PRODUCT_CHANGE' &&
//             _toInt(
//               action['old_material_detail_id'],
//             ) ==
//                 materialDetailId) {
//           return true;
//         }
//
//         return false;
//       },
//     );
//
//     _pendingActions.add({
//       'action': 'UPDATE_PRODUCT',
//       'material_detail_id':
//       materialDetailId,
//       'plan_qty': newQty,
//       'cost_alloc': newCostAlloc,
//     });
//
//     final int productIndex =
//     _products.indexWhere(
//           (element) =>
//       element.materialDetailId ==
//           materialDetailId,
//     );
//
//     setState(() {
//       if (productIndex >= 0) {
//         _products[productIndex] =
//             _products[productIndex]
//                 .copyWith(
//               planQty: newQty,
//               costAlloc:
//               newCostAlloc,
//             );
//       }
//     });
//   }
//
//   // ============================================================
//   // ADD INGREDIENT
//   // ============================================================
//
//   Future<void>
//   _showAddIngredientSheet() async {
//     if (_selectedOrganization == null) {
//       _showMessage('Please select Organization first');
//       return;
//     }
//
//     final bool itemsReady =
//     await _ensureOrganizationItemsLoaded();
//
//     if (!itemsReady || !mounted) {
//       return;
//     }
//
//     _OrgItemOption? selectedItem;
//
//     final TextEditingController qtyController =
//     TextEditingController();
//
//     String? error;
//
//     final PendingIngredient? result =
//     await showModalBottomSheet<PendingIngredient>(
//       context: context,
//       isScrollControlled: true,
//       showDragHandle: true,
//       builder: (BuildContext sheetContext) {
//         return StatefulBuilder(
//           builder: (
//               BuildContext context,
//               StateSetter setModalState,
//               ) {
//             final String selectedUom =
//                 selectedItem?.uom.trim().toUpperCase() ?? '';
//
//             return Padding(
//               padding: EdgeInsets.fromLTRB(
//                 20,
//                 5,
//                 20,
//                 MediaQuery.of(context).viewInsets.bottom + 20,
//               ),
//               child: SingleChildScrollView(
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Add Ingredient',
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.w700,
//                       ),
//                     ),
//
//                     const SizedBox(height: 6),
//
//                     Text(
//                       _selectedOrganization!.label,
//                       style: TextStyle(
//                         color: Colors.grey.shade600,
//                         fontSize: 12,
//                       ),
//                     ),
//
//                     const SizedBox(height: 18),
//
//                     _buildSelectionField(
//                       labelText: 'Ingredient Item',
//                       hintText: '',
//                       icon: Icons.inventory_2_outlined,
//                       valueText: selectedItem?.label,
//                       helperText: selectedItem == null
//                           ? null
//                           : 'Inventory Item ID: ${selectedItem!.inventoryItemId}',
//                       onTap: () async {
//                         final _OrgItemOption? item =
//                         await _showItemPicker(
//                           title: 'Select Ingredient',
//                         );
//
//                         if (item == null ||
//                             !sheetContext.mounted) {
//                           return;
//                         }
//
//                         setModalState(() {
//                           selectedItem = item;
//                           error = null;
//                         });
//                       },
//                     ),
//
//                     const SizedBox(height: 12),
//
//                     Row(
//                       children: [
//                         Expanded(
//                           child: TextField(
//                             controller: qtyController,
//                             keyboardType:
//                             const TextInputType.numberWithOptions(
//                               decimal: true,
//                             ),
//                             textInputAction: TextInputAction.done,
//                             decoration: const InputDecoration(
//                               labelText: 'Plan Qty',
//                               border: OutlineInputBorder(),
//                             ),
//                           ),
//                         ),
//
//                         const SizedBox(width: 10),
//
//                         Expanded(
//                           child: InputDecorator(
//                             decoration: const InputDecoration(
//                               labelText: 'UOM',
//                               border: OutlineInputBorder(),
//                               isDense: true,
//                               contentPadding: EdgeInsets.symmetric(
//                                 horizontal: 12,
//                                 vertical: 16,
//                               ),
//                             ),
//                             child: Text(
//                               selectedUom.isEmpty
//                                   ? '-'
//                                   : selectedUom,
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                               style: TextStyle(
//                                 color: selectedUom.isEmpty
//                                     ? Colors.grey.shade600
//                                     : Theme.of(context)
//                                     .textTheme
//                                     .bodyMedium
//                                     ?.color,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//
//                     if (error != null) ...[
//                       const SizedBox(height: 10),
//                       Text(
//                         error!,
//                         style: const TextStyle(
//                           color: Colors.red,
//                           fontSize: 12,
//                         ),
//                       ),
//                     ],
//
//                     const SizedBox(height: 18),
//
//                     SizedBox(
//                       width: double.infinity,
//                       height: 48,
//                       child: ElevatedButton.icon(
//                         style: _blueButtonStyle(),
//                         onPressed: () async {
//                           final int? inventoryId =
//                               selectedItem?.inventoryItemId;
//
//                           final num? qty = num.tryParse(
//                             qtyController.text.trim(),
//                           );
//
//                           final String uom =
//                               selectedItem?.uom
//                                   .trim()
//                                   .toUpperCase() ??
//                                   '';
//
//                           if (inventoryId == null) {
//                             setModalState(() {
//                               error = 'Please select an Ingredient Item.';
//                             });
//                             return;
//                           }
//
//                           if (qty == null || qty < 0) {
//                             setModalState(() {
//                               error = 'Enter valid Plan Qty.';
//                             });
//                             return;
//                           }
//
//                           if (uom.isEmpty) {
//                             setModalState(() {
//                               error =
//                               'UOM not found for the selected item.';
//                             });
//                             return;
//                           }
//
//                           await _safeCloseBottomSheet<
//                               PendingIngredient>(
//                             sheetContext,
//                             PendingIngredient(
//                               inventoryItemId: inventoryId,
//                               planQty: qty,
//                               uom: uom,
//                               itemCode:
//                               selectedItem?.itemCode ?? '',
//                             ),
//                           );
//                         },
//                         icon: const Icon(
//                           Icons.add,
//                           color: Colors.white,
//                         ),
//                         label: const Text(
//                           'Add Ingredient',
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//
//     // Only Qty controller needs disposal now.
//     _disposeControllersLater(
//       [
//         qtyController,
//       ],
//     );
//
//     if (result == null) {
//       return;
//     }
//
//     _setAddIngredientAction(
//       result,
//     );
//   }
//
//   // ============================================================
//   // ADD INGREDIENT ACTION
//   // ============================================================
//
//   void _setAddIngredientAction(
//       PendingIngredient ingredient,
//       ) {
//     _pendingActions.removeWhere(
//           (action) =>
//       action['action'] ==
//           'ADD_INGREDIENT' &&
//           _toInt(
//             action[
//             'inventory_item_id'],
//           ) ==
//               ingredient.inventoryItemId,
//     );
//
//     _pendingActions.add({
//       'action':
//       'ADD_INGREDIENT',
//       'inventory_item_id':
//       ingredient.inventoryItemId,
//       'plan_qty':
//       ingredient.planQty,
//       'uom':
//       ingredient.uom,
//     });
//
//     setState(() {
//       _pendingAddedIngredients[
//       ingredient.inventoryItemId] =
//           ingredient;
//     });
//   }
//
//   // ============================================================
//   // REMOVE PENDING INGREDIENT
//   // ============================================================
//
//   void _removePendingIngredient(
//       int inventoryItemId,
//       ) {
//     _pendingActions.removeWhere(
//           (action) =>
//       action['action'] ==
//           'ADD_INGREDIENT' &&
//           _toInt(
//             action[
//             'inventory_item_id'],
//           ) ==
//               inventoryItemId,
//     );
//
//     setState(() {
//       _pendingAddedIngredients.remove(
//         inventoryItemId,
//       );
//     });
//   }
//
//   // ============================================================
//   // PRODUCT CHANGE SHEET
//   // ============================================================
//
// }




part of 'opm_c_36_screen.dart';

extension _OpmC36IngredientActionExtension on _OpmC36BodyState {
  // Do not allow entering a Plan Qty greater than available stock.
  // An already-loaded over-stock Plan Qty may be progressively reduced.
  TextInputFormatter _stockQuantityFormatter(num maxStock) {
    return TextInputFormatter.withFunction((oldValue, newValue) {
      final String input = newValue.text.trim();
      if (input.isEmpty || input == '.') return newValue;
      if (!RegExp(r'^\d*\.?\d*$').hasMatch(input)) return oldValue;

      final num? newQty = num.tryParse(input);
      if (newQty == null) return oldValue;
      if (newQty <= maxStock) return newValue;

      // Existing plan might already be higher than stock.
      // Permit intermediate edits that move it towards the maximum.
      final num? oldQty = num.tryParse(oldValue.text.trim());
      if (oldQty != null &&
          oldQty > maxStock &&
          newQty < oldQty &&
          newValue.text.length < oldValue.text.length) {
        // A deletion can temporarily remain above max, but cannot
        // introduce another larger-than-stock value.
        return newValue;
      }
      return oldValue;
    });
  }

  String _stockLimitMessage(BatchMaterial item) {
    return 'Plan Quantity cannot exceed Current Stock '
        '(${_formatNumber(item.currentStock)} ${item.primaryUom}).';
  }

  bool _validateStockQuantity(BatchMaterial item, num quantity) {
    if (quantity < 0 || quantity > item.currentStock) {
      _showMessage(_stockLimitMessage(item));
      return false;
    }
    return true;
  }
  // ============================================================
  // EDIT INGREDIENT QTY
  // ============================================================

  Future<void> _editQuantity(
      BatchMaterial item,
      ) async {
    // Product uses the new UPDATE_PRODUCT contract because Cost Allocation
    // must travel together with Plan Qty.
    if (item.lineType == 1) {
      await _editProduct(item);
      return;
    }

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

                    TextField(
                      controller: qtyController,
                      inputFormatters: [
                        _stockQuantityFormatter(item.currentStock),
                      ],
                      onChanged: (_) {
                        if (error != null) {
                          setModalState(() => error = null);
                        }
                      },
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
                        helperText:
                        'Maximum: ${_formatNumber(item.currentStock)} ${item.primaryUom}',
                        helperMaxLines: 2,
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

                          if (qty > item.currentStock) {
                            setModalState(() => error = _stockLimitMessage(item));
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

    if (newQty == null) {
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
        item.costAlloc,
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
                    const Text(
                      'Edit Product',
                      style: TextStyle(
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
                      inputFormatters: [
                        _stockQuantityFormatter(item.currentStock),
                      ],
                      onChanged: (_) {
                        if (error != null) {
                          setModalState(() => error = null);
                        }
                      },
                      keyboardType:
                      const TextInputType
                          .numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction:
                      TextInputAction.next,
                      decoration: InputDecoration(
                        labelText:
                        'Plan Quantity',
                        suffixText:
                        item.uom,
                        helperText:
                        'Maximum: ${_formatNumber(item.currentStock)} ${item.primaryUom}',
                        helperMaxLines: 2,
                        border:
                        const OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller:
                      costAllocController,
                      keyboardType:
                      const TextInputType
                          .numberWithOptions(
                        decimal: true,
                      ),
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
                          double.tryParse(
                            costAllocController.text
                                .trim(),
                          );

                          if (qty == null || qty < 0) {
                            setModalState(
                                  () {
                                error =
                                'Enter valid Plan Quantity.';
                              },
                            );
                            return;
                          }

                          if (qty > item.currentStock) {
                            setModalState(() => error = _stockLimitMessage(item));
                            return;
                          }

                          if (costAlloc == null ||
                              costAlloc < 0 ||
                              costAlloc > 1) {
                            setModalState(
                                  () {
                                error =
                                'Cost Allocation must be between 0 and 1.';
                              },
                            );
                            return;
                          }

                          await _safeCloseBottomSheet<Map<String, num>>(
                            sheetContext,
                            <String, num>{
                              'plan_qty': qty,
                              'cost_alloc': costAlloc,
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
                        const Text(
                          'Apply Product Change',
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
    if (!_validateStockQuantity(item, newQty)) return;

    final int? materialDetailId =
        item.materialDetailId;

    if (materialDetailId == null) {
      return;
    }

    // Product must use UPDATE_PRODUCT in the new API.
    if (item.lineType == 1) {
      return;
    }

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
    if (!_validateStockQuantity(item, newQty)) return;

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
      'material_detail_id':
      materialDetailId,
      'plan_qty': newQty,
      'cost_alloc': newCostAlloc,
    });

    final int productIndex =
    _products.indexWhere(
          (element) =>
      element.materialDetailId ==
          materialDetailId,
    );

    setState(() {
      if (productIndex >= 0) {
        _products[productIndex] =
            _products[productIndex]
                .copyWith(
              planQty: newQty,
              costAlloc:
              newCostAlloc,
            );
      }
    });
  }

  // ============================================================
  // ADD INGREDIENT
  // ============================================================

  Future<void>
  _showAddIngredientSheet() async {
    if (_selectedOrganization == null) {
      _showMessage('Please select Organization first');
      return;
    }

    final bool itemsReady =
    await _ensureOrganizationItemsLoaded();

    if (!itemsReady || !mounted) {
      return;
    }

    _OrgItemOption? selectedItem;

    final TextEditingController qtyController =
    TextEditingController();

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
                    const Text(
                      'Add Ingredient',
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
                      onTap: () async {
                        final _OrgItemOption? item =
                        await _showItemPicker(
                          title: 'Select Ingredient',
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

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: qtyController,
                            keyboardType:
                            const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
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

                          if (qty == null || qty < 0) {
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
                        icon: const Icon(
                          Icons.add,
                          color: Colors.white,
                        ),
                        label: const Text(
                          'Add Ingredient',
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
