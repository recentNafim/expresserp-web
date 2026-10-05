part of 'opm_c_36_screen.dart';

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
            !_isSubmitting &&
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
                child: DropdownButtonFormField<String>(
                  value: _pendingBatchList.contains(
                    _batchNoController.text.trim(),
                  )
                      ? _batchNoController.text.trim()
                      : null,
                  isExpanded: true,
                  menuMaxHeight: 320,
                  icon: const Icon(
                    Icons.arrow_drop_down,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Batch No',
                    hintText: _selectedOrganization == null
                        ? 'Select Organization first'
                        : _isLoadingPendingBatches
                        ? 'Loading...'
                        : 'Select Batch No',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                  ),
                  items: _pendingBatchList
                      .map(
                        (batchNo) => DropdownMenuItem<String>(
                      value: batchNo,
                      child: Text(
                        batchNo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                      .toList(),
                  onChanged: (_isSubmitting ||
                      _isLoadingPendingBatches ||
                      _selectedOrganization == null)
                      ? null
                      : (String? value) {
                    if (value == null) {
                      return;
                    }

                    setState(() {
                      _batchNoController.text = value;
                      _errorMessage = null;
                    });
                  },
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

}
