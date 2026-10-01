part of 'opm_c_36_screen.dart';

extension _OpmC36CoreExtension on _OpmC36BodyState {
  // ============================================================
  // SAFE BOTTOM SHEET CLOSE
  //
  // IMPORTANT:
  // This prevents:
  //
  // RenderEditable._scheduleShowCaretOnScreen
  // Failed assertion: 'attached': is not true
  // ============================================================

  Future<void> _safeCloseBottomSheet<T>(
      BuildContext sheetContext,
      T result,
      ) async {
    FocusManager.instance.primaryFocus?.unfocus();

    // Let Flutter finish the focus/caret update first.
    await WidgetsBinding.instance.endOfFrame;

    if (!mounted) {
      return;
    }

    if (!sheetContext.mounted) {
      return;
    }

    Navigator.of(sheetContext).pop<T>(
      result,
    );
  }

  // ============================================================
  // SAFE CONTROLLER DISPOSE
  // ============================================================

  void _disposeControllersLater(
      List<TextEditingController> controllers,
      ) {
    WidgetsBinding.instance.addPostFrameCallback(
          (_) {
        Future.delayed(
          const Duration(
            milliseconds: 350,
          ),
              () {
            for (final controller in controllers) {
              try {
                controller.dispose();
              } catch (_) {}
            }
          },
        );
      },
    );
  }

  // ============================================================
  // LOGGED USER ID
  // ============================================================

  String _getLoggedUserId() {
    try {
      final dynamic user = context
          .read<LoggedUserInfoCubit>()
          .state
          .userInfoModel;

      if (user == null) {
        return '';
      }

      // --------------------------------------------------------
      // TRY JSON
      // --------------------------------------------------------

      try {
        final dynamic rawJson = user.toJson();

        if (rawJson is Map) {
          final Map<String, dynamic> json =
          Map<String, dynamic>.from(
            rawJson,
          );

          const possibleKeys = [
            'user_id',
            'USER_ID',
            'userId',
            'userid',
            'USERID',
          ];

          for (final key in possibleKeys) {
            final value = json[key];

            if (value != null &&
                value.toString().trim().isNotEmpty) {
              return value.toString().trim();
            }
          }
        }
      } catch (_) {}

      // --------------------------------------------------------
      // TRY PROPERTY
      // --------------------------------------------------------

      try {
        final dynamic value = user.userId;

        if (value != null &&
            value.toString().trim().isNotEmpty) {
          return value.toString().trim();
        }
      } catch (_) {}

      return '';
    } catch (e) {
      log(
        'Unable to resolve logged user ID',
        error: e,
      );

      return '';
    }
  }

  // ============================================================
  // ORGANIZATION + ITEM HELPERS
  // ============================================================

  String _normalizeKey(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  dynamic _readAnyValue(
      Map<String, dynamic> map,
      List<String> candidates,
      ) {
    final Map<String, dynamic> normalized = {};

    for (final entry in map.entries) {
      normalized[_normalizeKey(entry.key)] = entry.value;
    }

    for (final candidate in candidates) {
      final key = _normalizeKey(candidate);

      if (normalized.containsKey(key)) {
        return normalized[key];
      }
    }

    return null;
  }

  String _readStringValue(
      Map<String, dynamic> map,
      List<String> candidates,
      ) {
    final dynamic value = _readAnyValue(
      map,
      candidates,
    );

    return value?.toString().trim() ?? '';
  }

  int? _readIntValue(
      Map<String, dynamic> map,
      List<String> candidates,
      ) {
    return _toInt(
      _readAnyValue(
        map,
        candidates,
      ),
    );
  }

  List<dynamic> _extractListFromResponse(
      dynamic decoded,
      List<String> preferredKeys,
      ) {
    if (decoded is List) {
      return List<dynamic>.from(decoded);
    }

    if (decoded is! Map) {
      return <dynamic>[];
    }

    final Map<String, dynamic> map =
    Map<String, dynamic>.from(decoded);

    for (final key in preferredKeys) {
      final dynamic value = _readAnyValue(
        map,
        <String>[key],
      );

      if (value is List) {
        return List<dynamic>.from(value);
      }
    }

    for (final value in map.values) {
      if (value is List) {
        return List<dynamic>.from(value);
      }
    }

    return <dynamic>[];
  }

  // ============================================================
  // BLUE BUTTON STYLE
  // ============================================================

  ButtonStyle _blueButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor:
      _primaryColor,

      foregroundColor:
      Colors.white,

      disabledBackgroundColor:
      Colors.grey.shade300,

      disabledForegroundColor:
      Colors.grey.shade600,

      elevation:
      2,

      shape:
      RoundedRectangleBorder(
        borderRadius:
        BorderRadius.circular(
          10,
        ),
      ),
    );
  }

  // ============================================================
  // PENDING QTY CHECK
  // ============================================================

  bool _hasPendingQtyChange(
      int materialDetailId,
      ) {
    return _pendingActions.any(
          (action) =>
      action['action'] ==
          'UPDATE_QTY' &&
          _toInt(
            action[
            'material_detail_id'],
          ) ==
              materialDetailId,
    );
  }


  // ============================================================
  // PENDING PRODUCT UPDATE CHECK
  // ============================================================

  bool _hasPendingProductUpdate(
      int materialDetailId,
      ) {
    return _pendingActions.any(
          (action) =>
      action['action'] ==
          'UPDATE_PRODUCT' &&
          _toInt(
            action[
            'material_detail_id'],
          ) ==
              materialDetailId,
    );
  }

  // ============================================================
  // SNACKBAR
  // ============================================================

  void _showMessage(
      String message,
      ) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content:
          Text(
            message,
          ),
        ),
      );
  }

  // ============================================================
  // NUMBER FORMAT
  // ============================================================

  String _formatNumber(
      num? value,
      ) {
    if (value == null) {
      return '0';
    }

    if (value ==
        value.roundToDouble()) {
      return value
          .toInt()
          .toString();
    }

    String result =
    value.toStringAsFixed(
      5,
    );

    result =
        result.replaceFirst(
          RegExp(
            r'0+$',
          ),
          '',
        );

    result =
        result.replaceFirst(
          RegExp(
            r'\.$',
          ),
          '',
        );

    return result;
  }

  // ============================================================
  // INT PARSER
  // ============================================================

  int? _toInt(
      dynamic value,
      ) {
    if (value == null) {
      return null;
    }

    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
      value.toString(),
    );
  }
}
