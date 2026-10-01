part of 'opm_c_36_screen.dart';

extension _OpmC36IngredientViewExtension on _OpmC36BodyState {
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
    index < filteredIngredients.length;
    index++) {
      final BatchMaterial item =
      filteredIngredients[index];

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
                      horizontal: 12,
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
            ],
          ),
        ),

        // ======================================================
        // ONLY THIS SECTION SCROLLS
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
  // PRODUCT LIST
  // ============================================================

}
