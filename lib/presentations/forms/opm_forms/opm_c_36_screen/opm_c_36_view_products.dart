part of 'opm_c_36_screen.dart';

extension _OpmC36ProductViewExtension on _OpmC36BodyState {
  Widget _buildProductList() {
    final String productQuery =
    _productSearchController.text.trim().toLowerCase();

    final double totalCostAllocation =
    _products.fold<double>(
      0.0,
          (sum, item) => sum + item.costAlloc.toDouble(),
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
    // EMPTY / NO SEARCH RESULT
    // ==========================================================

    if (_products.isEmpty) {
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
