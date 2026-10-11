// part of 'opm_c_36_screen.dart';
//
// extension _OpmC36CardViewExtension on _OpmC36BodyState {
//   Widget _buildMaterialCard(
//       BatchMaterial item,
//       int index,
//       ) {
//     final bool isIngredient =
//         item.lineType == -1;
//
//     final bool qtyEdited =
//         item.materialDetailId != null &&
//             _hasPendingQtyChange(
//               item.materialDetailId!,
//             );
//
//     final bool productEdited =
//         item.materialDetailId != null &&
//             _hasPendingProductUpdate(
//               item.materialDetailId!,
//             );
//
//     final List<ProductReplacement>?
//     productChange =
//     item.materialDetailId == null
//         ? null
//         : _pendingProductChanges[
//     item.materialDetailId!];
//
//     return Card(
//       margin:
//       EdgeInsets.zero,
//
//       elevation:
//       1,
//
//       shape:
//       RoundedRectangleBorder(
//         borderRadius:
//         BorderRadius.circular(
//           12,
//         ),
//
//         side:
//         BorderSide(
//           color: qtyEdited ||
//               productEdited ||
//               productChange !=
//                   null
//               ? _primaryColor
//               .withOpacity(
//             0.40,
//           )
//               : Colors
//               .grey.shade200,
//         ),
//       ),
//
//       child:
//       InkWell(
//         onTap: !_isSubmitting
//             ? () {
//           _editQuantity(
//             item,
//           );
//         }
//             : null,
//         borderRadius:
//         BorderRadius.circular(
//           12,
//         ),
//         child:
//         Padding(
//           padding:
//           const EdgeInsets.all(
//             13,
//           ),
//
//           child:
//           Column(
//             crossAxisAlignment:
//             CrossAxisAlignment.start,
//             children: [
//               // ==================================================
//               // HEADER
//               // ==================================================
//
//               Row(
//                 crossAxisAlignment:
//                 CrossAxisAlignment.start,
//                 children: [
//                   Expanded(
//                     child:
//                     Column(
//                       crossAxisAlignment:
//                       CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           isIngredient
//                               ? (item.itemDescription.isEmpty
//                               ? '-'
//                               : item.itemDescription)
//                               : [
//                             if (item.itemCode.trim().isNotEmpty)
//                               item.itemCode.trim(),
//                             if (item.itemDescription.trim().isNotEmpty)
//                               item.itemDescription.trim(),
//                           ].join(' - ').isEmpty
//                               ? '-'
//                               : [
//                             if (item.itemCode.trim().isNotEmpty)
//                               item.itemCode.trim(),
//                             if (item.itemDescription.trim().isNotEmpty)
//                               item.itemDescription.trim(),
//                           ].join(' - '),
//
//                           style:
//                           const TextStyle(
//                             fontSize:
//                             15,
//                             fontWeight:
//                             FontWeight.w700,
//                             height:
//                             1.3,
//                           ),
//                         ),
//
//                         if (qtyEdited) ...[
//                           const SizedBox(
//                             height:
//                             6,
//                           ),
//
//                           _buildPendingBadge(
//                             'Quantity Edited',
//                           ),
//                         ],
//
//                         if (productEdited) ...[
//                           const SizedBox(
//                             height:
//                             6,
//                           ),
//
//                           _buildPendingBadge(
//                             'Product Qty / Cost Allocation Edited',
//                           ),
//                         ],
//
//                         if (productChange !=
//                             null) ...[
//                           const SizedBox(
//                             height:
//                             6,
//                           ),
//
//                           _buildPendingBadge(
//                             'Product Change Pending (${productChange.length})',
//                           ),
//                         ],
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//
//               const SizedBox(
//                 height: 12,
//               ),
//
//               Divider(
//                 height:
//                 1,
//                 color:
//                 Colors.grey.shade200,
//               ),
//
//               const SizedBox(
//                 height: 12,
//               ),
//
//               // ==================================================
//               // PLAN / ACTUAL
//               // ==================================================
//
//               Row(
//                 children: [
//                   Expanded(
//                     child:
//                     _buildInfoItem(
//                       title:
//                       'Plan Qty',
//
//                       value:
//                       '${_formatNumber(item.planQty)} ${item.uom}',
//
//                       icon:
//                       Icons.assignment_outlined,
//                     ),
//                   ),
//
//                   const SizedBox(
//                     width: 10,
//                   ),
//
//                   Expanded(
//                     child:
//                     _buildInfoItem(
//                       title:
//                       'Actual Qty',
//
//                       value:
//                       '${_formatNumber(item.actualQty)} ${item.uom}',
//
//                       icon:
//                       Icons.check_circle_outline,
//                     ),
//                   ),
//                 ],
//               ),
//
//               const SizedBox(
//                 height: 10,
//               ),
//
//               // ==================================================
//               // STOCK / ITEM CODE
//               // ==================================================
//
//               Row(
//                 children: [
//                   Expanded(
//                     child:
//                     _buildInfoItem(
//                       title:
//                       'Current Stock',
//
//                       value:
//                       '${_formatNumber(item.currentStock)} ${item.primaryUom}',
//
//                       icon:
//                       Icons.inventory_outlined,
//                     ),
//                   ),
//
//                   const SizedBox(
//                     width: 10,
//                   ),
//
//                   Expanded(
//                     child:
//                     _buildInfoItem(
//                       title:
//                       isIngredient
//                           ? 'Item Code'
//                           : 'Cost Allocation',
//
//                       value:
//                       isIngredient
//                           ? (item.itemCode.isEmpty
//                           ? '-'
//                           : item.itemCode)
//                           : _formatNumber(item.costAlloc),
//
//                       icon:
//                       isIngredient
//                           ? Icons.qr_code
//                           : Icons.account_balance_wallet_outlined,
//                     ),
//                   ),
//                 ],
//               ),
//
//               // ==================================================
//               // PRODUCT CARD
//               // Ingredient tap: Edit Qty
//               // Product tap: Edit Plan Qty + Cost Allocation
//               // ==================================================
//
//               // ==================================================
//               // UNDO PRODUCT CHANGE
//               // ==================================================
//
//               if (productChange != null) ...[
//                 const SizedBox(
//                   height: 5,
//                 ),
//
//                 SizedBox(
//                   width:
//                   double.infinity,
//                   child:
//                   TextButton.icon(
//                     onPressed: () {
//                       _undoProductChange(
//                         item.materialDetailId!,
//                       );
//                     },
//
//                     icon:
//                     const Icon(
//                       Icons.undo,
//                     ),
//
//                     label:
//                     const Text(
//                       'Undo Product Change',
//                     ),
//                   ),
//                 ),
//               ],
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ============================================================
//   // PENDING INGREDIENT CARD
//   // ============================================================
//
//   Widget _buildPendingIngredientCard(
//       PendingIngredient item,
//       ) {
//     return Container(
//       padding:
//       const EdgeInsets.all(
//         12,
//       ),
//
//       decoration:
//       BoxDecoration(
//         color:
//         Colors.orange.withOpacity(
//           0.06,
//         ),
//
//         borderRadius:
//         BorderRadius.circular(
//           10,
//         ),
//
//         border:
//         Border.all(
//           color:
//           Colors.orange.withOpacity(
//             0.30,
//           ),
//         ),
//       ),
//
//       child:
//       Row(
//         children: [
//           const Icon(
//             Icons.add_circle_outline,
//             color:
//             Colors.orange,
//           ),
//
//           const SizedBox(
//             width: 10,
//           ),
//
//           Expanded(
//             child:
//             Column(
//               crossAxisAlignment:
//               CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   item.itemCode.isEmpty
//                       ? 'Pending Ingredient'
//                       : 'Item Code: ${item.itemCode}',
//                   style:
//                   const TextStyle(
//                     fontWeight:
//                     FontWeight.w700,
//                   ),
//                 ),
//
//                 const SizedBox(
//                   height: 3,
//                 ),
//
//                 Text(
//                   'Plan Qty: ${_formatNumber(item.planQty)} ${item.uom}',
//                 ),
//               ],
//             ),
//           ),
//
//           IconButton(
//             tooltip:
//             'Remove',
//
//             onPressed: () {
//               _removePendingIngredient(
//                 item.inventoryItemId,
//               );
//             },
//
//             icon:
//             const Icon(
//               Icons.delete_outline,
//               color:
//               Colors.red,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//
//
//
// }




part of 'opm_c_36_screen.dart';

extension _OpmC36CardViewExtension on _OpmC36BodyState {
  Widget _buildMaterialCard(
      BatchMaterial item,
      int index,
      ) {
    final bool isIngredient =
        item.lineType == -1;

    // Same-unit Plan Qty is above currently available inventory.
    // The API supplies currentStock in primaryUom. When UOMs differ,
    // a business-approved conversion is required before comparison.
    final bool stockWarning = item.planQty > item.currentStock;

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
        onTap: !_isSubmitting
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
                        Text(
                          isIngredient
                              ? (item.itemDescription.isEmpty
                              ? '-'
                              : item.itemDescription)
                              : [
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

                        if (qtyEdited) ...[
                          const SizedBox(
                            height:
                            6,
                          ),

                          _buildPendingBadge(
                            'Quantity Edited',
                          ),
                        ],

                        if (productEdited) ...[
                          const SizedBox(
                            height:
                            6,
                          ),

                          _buildPendingBadge(
                            'Product Qty / Cost Allocation Edited',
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

                  const SizedBox(
                    width: 10,
                  ),

                  Expanded(
                    child:
                    _buildInfoItem(
                      title:
                      isIngredient
                          ? 'Item Code'
                          : 'Cost Allocation',

                      value:
                      isIngredient
                          ? (item.itemCode.isEmpty
                          ? '-'
                          : item.itemCode)
                          : _formatNumber(item.costAlloc),

                      icon:
                      isIngredient
                          ? Icons.qr_code
                          : Icons.account_balance_wallet_outlined,
                    ),
                  ),
                ],
              ),

              // ==================================================
              // PRODUCT CARD
              // Ingredient tap: Edit Qty
              // Product tap: Edit Plan Qty + Cost Allocation
              // ==================================================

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


}
