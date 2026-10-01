part of 'opm_c_36_screen.dart';

extension _OpmC36SubmitActionExtension on _OpmC36BodyState {
  bool _validateProductCostAllocationBeforeSubmit() {
    final bool hasProductUpdate =
    _pendingActions.any(
          (action) =>
      action['action'] ==
          'UPDATE_PRODUCT',
    );

    if (!hasProductUpdate) {
      return true;
    }

    if (_products.isEmpty) {
      _showMessage(
        'No product found for Cost Allocation validation.',
      );
      return false;
    }

    final double total =
    _products.fold<double>(
      0,
          (sum, product) =>
      sum + product.costAlloc.toDouble(),
    );

    if ((total - 1.0).abs() > 0.0001) {
      _showMessage(
        'Total Product Cost Allocation must be 1.0000. Current total: ${total.toStringAsFixed(4)}',
      );
      return false;
    }

    return true;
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

    if (!_validateProductCostAllocationBeforeSubmit()) {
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
      final Uri uri = _u('/ords/rpro/batch/batch_update');

      log('URL: $uri');
      log(
        'BODY: ${jsonEncode(body)}',
      );
      log('============================================');

      final http.Response response =
      await http.post(
        uri,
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

}
