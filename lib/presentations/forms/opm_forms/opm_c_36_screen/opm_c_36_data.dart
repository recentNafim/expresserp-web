part of 'opm_c_36_screen.dart';

extension _OpmC36DataExtension on _OpmC36BodyState {
  Future<void> _fetchOrganizationList() async {
    if (_isLoadingOrganizations) {
      return;
    }

    if (_userName.trim().isEmpty) {
      setState(() {
        _organizationError = 'Logged User ID not found';
      });

      return;
    }

    setState(() {
      _isLoadingOrganizations = true;
      _organizationError = null;
    });

    try {
      final http.Response response = await http.post(
        _u('/ords/rpro/batch/userorgs'),
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'userid': _userName,
        }),
      );

      log('ORGANIZATION STATUS: ${response.statusCode}');
      log('ORGANIZATION RESPONSE: ${response.body}');

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw Exception(
          'Organization API failed. HTTP ${response.statusCode}',
        );
      }

      final dynamic decoded = jsonDecode(response.body);

      final List<dynamic> rawList = _extractListFromResponse(
        decoded,
        const [
          'user_orgs',
          'userOrgs',
          'organizations',
          'items',
          'data',
        ],
      );

      final List<_OrganizationOption> organizations = [];
      final Set<int> seenIds = <int>{};

      for (final dynamic raw in rawList) {
        if (raw is! Map) {
          continue;
        }

        final Map<String, dynamic> map =
        Map<String, dynamic>.from(raw);

        final int? organizationId = _readIntValue(
          map,
          const [
            'organization_id',
            'organizationId',
            'org_id',
            'ORG_ID',
          ],
        );

        if (organizationId == null ||
            seenIds.contains(organizationId)) {
          continue;
        }

        final String organizationCode = _readStringValue(
          map,
          const [
            'organization_code',
            'organizationCode',
            'org_code',
            'ORG_CODE',
          ],
        );

        final String organizationName = _readStringValue(
          map,
          const [
            'organization_name',
            'organizationName',
            'org_name',
            'ORG_NAME',
            'name',
          ],
        );

        seenIds.add(organizationId);

        organizations.add(
          _OrganizationOption(
            organizationId: organizationId,
            organizationCode: organizationCode,
            organizationName: organizationName,
          ),
        );
      }

      organizations.sort(
            (a, b) => a.label
            .toLowerCase()
            .compareTo(b.label.toLowerCase()),
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _organizationList = organizations;
        _isLoadingOrganizations = false;
        _organizationError = organizations.isEmpty
            ? 'No organization found for this user.'
            : null;
      });
    } catch (e, stackTrace) {
      log(
        'ORGANIZATION LIST ERROR',
        error: e,
        stackTrace: stackTrace,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _organizationList = [];
        _isLoadingOrganizations = false;
        _organizationError = e
            .toString()
            .replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _fetchOrganizationItems({
    bool force = false,
  }) async {
    final _OrganizationOption? organization =
        _selectedOrganization;

    if (organization == null) {
      return;
    }

    if (!force &&
        _itemsForOrganizationId == organization.organizationId &&
        _organizationItems.isNotEmpty) {
      return;
    }

    setState(() {
      _isLoadingItems = true;
      _itemError = null;
    });

    try {
      final Uri uri = _u(
        '/ords/rpro/invtran/OrgWiseStock',
        query: {
          'orgId': organization.organizationId,
        },
      );

      log('============================================');
      log('ORGANIZATION-WISE ITEM DELETE');
      log('URL: $uri');
      log('============================================');

      final http.Response response = await http.delete(
        uri,
        headers: const {
          'Accept': 'application/json',
        },
      );

      log('ITEM STATUS: ${response.statusCode}');
      log('ITEM RESPONSE: ${response.body}');

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw Exception(
          'Item API failed. HTTP ${response.statusCode}',
        );
      }

      final dynamic decoded = jsonDecode(response.body);

      final List<dynamic> rawList = _extractListFromResponse(
        decoded,
        const [
          'item_stock',
          'itemStock',
          'item_stock_list',
          'stock_list',
          'ORG_WISE_STOCK',
          'items',
          'data',
          'rows',
          'result',
        ],
      );

      final List<_OrgItemOption> items = [];
      final Set<int> seenIds = <int>{};

      for (final dynamic raw in rawList) {
        if (raw is! Map) {
          continue;
        }

        final Map<String, dynamic> map =
        Map<String, dynamic>.from(raw);

        final int? inventoryItemId = _readIntValue(
          map,
          const [
            'inventoryItemId',
            'INVENTORY_ITEM_ID',
            'inventory_item_id',
            'itemId',
            'ITEM_ID',
          ],
        );

        if (inventoryItemId == null ||
            seenIds.contains(inventoryItemId)) {
          continue;
        }

        final String itemCode = _readStringValue(
          map,
          const [
            'itemCode',
            'ITEM_CODE',
            'item_code',
            'segment1',
            'SEGMENT1',
            'item',
            'ITEM',
            'ITEM_NUMBER',
            'item_number',
          ],
        );

        final String itemName = _readStringValue(
          map,
          const [
            'itemName',
            'ITEM_NAME',
            'item_name',
            'itemDescription',
            'ITEM_DESCRIPTION',
            'description',
            'DESCRIPTION',
          ],
        );

        final String uom = _readStringValue(
          map,
          const [
            'uom',
            'UOM',
            'primary_uom_code',
            'PRIMARY_UOM_CODE',
            'primaryUom',
            'PRIMARY_UOM',
          ],
        );

        seenIds.add(inventoryItemId);

        items.add(
          _OrgItemOption(
            inventoryItemId: inventoryItemId,
            itemCode: itemCode,
            itemName: itemName,
            uom: uom,
          ),
        );
      }

      items.sort(
            (a, b) => a.label
            .toLowerCase()
            .compareTo(b.label.toLowerCase()),
      );

      if (!mounted) {
        return;
      }

      // Do not put an old organization response into a newly selected org.
      if (_selectedOrganization?.organizationId !=
          organization.organizationId) {
        return;
      }

      setState(() {
        _organizationItems = items;
        _itemsForOrganizationId = organization.organizationId;
        _isLoadingItems = false;
        _itemError = items.isEmpty
            ? 'No item found for ${organization.label}.'
            : null;
      });
    } catch (e, stackTrace) {
      log(
        'ORGANIZATION ITEM ERROR',
        error: e,
        stackTrace: stackTrace,
      );

      if (!mounted) {
        return;
      }

      if (_selectedOrganization?.organizationId !=
          organization.organizationId) {
        return;
      }

      setState(() {
        _organizationItems = [];
        _itemsForOrganizationId = organization.organizationId;
        _isLoadingItems = false;
        _itemError = e
            .toString()
            .replaceFirst('Exception: ', '');
      });
    }
  }

  // ============================================================
  // PENDING BATCH LIST
  // ptype=PENDING_BATCH is always constant for this request.
  // ============================================================

  Future<void> _fetchPendingBatchList({
    bool force = false,
  }) async {
    final _OrganizationOption? organization =
        _selectedOrganization;

    if (organization == null) {
      return;
    }

    if (!force &&
        _batchesForOrganizationId == organization.organizationId &&
        _pendingBatchList.isNotEmpty) {
      return;
    }

    setState(() {
      _isLoadingPendingBatches = true;
      _pendingBatchError = null;
    });

    try {
      final Uri uri = _u(
        '/ords/rpro/batch/batch_update',
        query: {
          'p_organization_id':
          organization.organizationId,

          // For PENDING_BATCH the backend uses ptype to select
          // the batch-list branch. Keep p_batch_no in the request
          // contract; before a selection it is sent as blank.
          'p_batch_no':
          _batchNoController.text.trim(),

          'ptype':
          'PENDING_BATCH',
        },
      );

      log('============================================');
      log('OPM-C-36 PENDING BATCH GET');
      log('URL: $uri');
      log('============================================');

      final http.Response response =
      await http.get(
        uri,
        headers: const {
          'Accept': 'application/json',
        },
      );

      log(
        'PENDING BATCH STATUS: ${response.statusCode}',
      );

      log(
        'PENDING BATCH RESPONSE: ${response.body}',
      );

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw Exception(
          'Pending Batch API failed. HTTP ${response.statusCode}',
        );
      }

      final dynamic decoded =
      jsonDecode(response.body);

      if (decoded is! Map) {
        throw Exception(
          'Invalid Pending Batch response',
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
              'Unable to load pending batch list';

      if (statusCode != 200 ||
          returnStatus.toUpperCase() != 'S') {
        throw Exception(
          message,
        );
      }

      final List<dynamic> rawBatches =
      data['batches'] is List
          ? List<dynamic>.from(
        data['batches'],
      )
          : <dynamic>[];

      final List<String> batches = [];
      final Set<String> seen = <String>{};

      for (final dynamic raw in rawBatches) {
        if (raw is! Map) {
          continue;
        }

        final Map<String, dynamic> map =
        Map<String, dynamic>.from(raw);

        final String batchNo =
        _readStringValue(
          map,
          const [
            'batch_no',
            'batchNo',
            'BATCH_NO',
          ],
        );

        if (batchNo.isEmpty ||
            seen.contains(batchNo)) {
          continue;
        }

        seen.add(batchNo);
        batches.add(batchNo);
      }

      if (!mounted) {
        return;
      }

      // Ignore an old response if organization changed meanwhile.
      if (_selectedOrganization?.organizationId !=
          organization.organizationId) {
        return;
      }

      setState(() {
        _pendingBatchList = batches;
        _batchesForOrganizationId =
            organization.organizationId;
        _isLoadingPendingBatches = false;
        _pendingBatchError = batches.isEmpty
            ? 'No pending batch found for ${organization.label}.'
            : null;

        final String currentBatch =
        _batchNoController.text.trim();

        if (currentBatch.isNotEmpty &&
            !batches.contains(currentBatch)) {
          _batchNoController.clear();
        }
      });
    } catch (e, stackTrace) {
      log(
        'PENDING BATCH LIST ERROR',
        error: e,
        stackTrace: stackTrace,
      );

      if (!mounted) {
        return;
      }

      if (_selectedOrganization?.organizationId !=
          organization.organizationId) {
        return;
      }

      setState(() {
        _pendingBatchList = [];
        _batchesForOrganizationId =
            organization.organizationId;
        _isLoadingPendingBatches = false;
        _pendingBatchError = e
            .toString()
            .replaceFirst(
          'Exception: ',
          '',
        );
      });
    }
  }

  Future<bool> _ensureOrganizationItemsLoaded() async {
    if (_selectedOrganization == null) {
      _showMessage('Please select Organization first');
      return false;
    }

    if (_itemsForOrganizationId !=
        _selectedOrganization!.organizationId ||
        _organizationItems.isEmpty) {
      await _fetchOrganizationItems(
        force: true,
      );
    }

    if (_organizationItems.isEmpty) {
      _showMessage(
        _itemError ?? 'No item found for selected Organization',
      );
      return false;
    }

    return true;
  }

  _OrgItemOption? _findOrganizationItemById(
      int? inventoryItemId,
      ) {
    if (inventoryItemId == null) {
      return null;
    }

    for (final item in _organizationItems) {
      if (item.inventoryItemId == inventoryItemId) {
        return item;
      }
    }

    return null;
  }

  Future<void> _applyOrganizationSelection(
      _OrganizationOption organization,
      ) async {
    if (_selectedOrganization?.organizationId ==
        organization.organizationId) {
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

    if (!mounted) {
      return;
    }

    setState(() {
      _selectedOrganization = organization;
      _organizationController.text =
          organization.organizationId.toString();

      _batchData = null;
      _ingredients = [];
      _products = [];
      _errorMessage = null;

      _organizationItems = [];
      _itemsForOrganizationId = null;
      _itemError = null;

      _batchNoController.clear();
      _pendingBatchList = [];
      _batchesForOrganizationId = null;
      _pendingBatchError = null;
    });

    await Future.wait([
      _fetchOrganizationItems(
        force: true,
      ),
      _fetchPendingBatchList(
        force: true,
      ),
    ]);
  }

}
