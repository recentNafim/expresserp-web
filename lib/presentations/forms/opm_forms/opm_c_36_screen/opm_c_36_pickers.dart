part of 'opm_c_36_screen.dart';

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
    if (_isSubmitting ||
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

    if (_pendingBatchList.isEmpty) {
      _showMessage(
        _pendingBatchError ??
            'No pending batch found',
      );
      return;
    }

    String query = '';

    final String? selected =
    await showModalBottomSheet<String>(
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
                          autofocus: false,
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

                    Expanded(
                      child: filtered.isEmpty
                          ? const Center(
                        child: Text(
                          'No matching batch found',
                        ),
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

    if (selected == null ||
        !mounted) {
      return;
    }

    setState(() {
      _batchNoController.text =
          selected;
      _errorMessage = null;
    });
  }

  Future<_OrgItemOption?> _showItemPicker({
    String title = 'Select Item',
  }) async {
    final bool ready =
    await _ensureOrganizationItemsLoaded();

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
            _organizationItems.where((item) {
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
                          final item = filtered[index];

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
                                  '${item.uom.isNotEmpty ? ' • UOM: ${item.uom}' : ''}',
                            ),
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
