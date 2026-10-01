part of 'opm_c_36_screen.dart';

extension _OpmC36BatchActionExtension on _OpmC36BodyState {
  // ============================================================
  // VALIDATE SEARCH
  // ============================================================

  bool _validateSearchFields() {
    final String organizationText =
    _organizationController.text.trim();

    final String batchNo =
    _batchNoController.text.trim();

    if (_selectedOrganization == null ||
        organizationText.isEmpty) {
      _showMessage(
        'Please select Organization',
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
      final Uri uri = _u(
        '/ords/rpro/batch/batch_update',
        query: {
          'p_organization_id':
          organizationId,
          'p_batch_no':
          batchNo,
          'ptype':
          'MATERIAL',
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

}
