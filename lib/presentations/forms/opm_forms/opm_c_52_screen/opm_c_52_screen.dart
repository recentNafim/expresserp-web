
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';

// =====================================================
// SAMPLE TYPES
// =====================================================

enum SampleType {
  inventory,
  batch,
  supplier,
}

extension SampleTypeExtension on SampleType {
  String get apiValue => switch (this) {
    SampleType.inventory => 'INVENTORY',
    SampleType.batch => 'BATCH',
    SampleType.supplier => 'SUPPLIER',
  };
}

// =====================================================
// FORM FIELD MODEL
// =====================================================

class _SampleField {
  const _SampleField(
      this.key,
      this.label, {
        this.numeric = false,
        this.decimal = false,
        this.required = true,
      });

  final String key;
  final String label;
  final bool numeric;
  final bool decimal;
  final bool required;
}

// =====================================================
// MAIN SCREEN
// =====================================================

class OpmC52Screen extends StatefulWidget {
  const OpmC52Screen({
    super.key,
    required this.fromName,
  });

  static const String routeName = "OPM-C-52-SCREEN";
  static const String routePath = "/OPM-C-52-SCREEN";

  final String fromName;

  @override
  State<OpmC52Screen> createState() =>
      _OpmC52ScreenState();
}

class _OpmC52ScreenState extends State<OpmC52Screen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  late final AppConfig _config;
  late final String _baseUrl;

  // Set your deployed ORDS endpoint here.
  static const String _apiPath =
      '/ords/rpro/qc/sample_create';

  bool _loading = false;

  // =====================================================
  // COMMON FIELDS
  // =====================================================

  static const List<_SampleField> _commonFields = [
    _SampleField(
      'sample_qty',
      'Sample Quantity',
      decimal: true,
    ),
    _SampleField(
      'sample_qty_uom',
      'Sample Quantity UOM',
    ),
    _SampleField(
      'inventory_item_id',
      'Inventory Item ID',
      numeric: true,
    ),
    _SampleField(
      'organization_id',
      'Organization ID',
      numeric: true,
    ),
    _SampleField(
      'sampler_id',
      'Sampler ID',
    ),
  ];

  // =====================================================
  // BATCH FIELDS
  // =====================================================

  static const List<_SampleField> _batchFields = [
    _SampleField(
      'source',
      'Source',
    ),
    _SampleField(
      'batch_id',
      'Batch ID',
      numeric: true,
    ),
    _SampleField(
      'step_no',
      'Step No',
      numeric: true,
      required: false,
    ),
    _SampleField(
      'step_id',
      'Step ID',
      numeric: true,
      required: false,
    ),
    _SampleField(
      'oprn_id',
      'Operation ID',
      numeric: true,
      required: false,
    ),
  ];

  // =====================================================
  // SUPPLIER FIELDS
  // =====================================================

  static const List<_SampleField> _supplierFields = [
    _SampleField(
      'po_number',
      'PO Number',
    ),
    _SampleField(
      'po_line_id',
      'PO Line ID',
      numeric: true,
    ),
    _SampleField(
      'receipt_number',
      'Receipt Number',
    ),
    _SampleField(
      'receipt_line_id',
      'Receipt Line ID',
      numeric: true,
    ),
  ];

  late final Map<
      SampleType,
      Map<String, TextEditingController>> _controllers;

  late final Map<SampleType, GlobalKey<FormState>>
  _formKeys;

  final Map<SampleType, Map<String, dynamic>> _results = {};

  // =====================================================
  // GET FIELDS BASED ON SELECTED SAMPLE TYPE
  // =====================================================

  List<_SampleField> _fieldsFor(SampleType type) {
    return switch (type) {
      SampleType.inventory => _commonFields,
      SampleType.batch => [
        ..._commonFields,
        ..._batchFields,
      ],
      SampleType.supplier => [
        ..._commonFields,
        ..._supplierFields,
      ],
    };
  }

  // =====================================================
  // INIT STATE
  // =====================================================

  @override
  void initState() {
    super.initState();

    _tabController = TabController(
      length: SampleType.values.length,
      vsync: this,
    );

    try {
      _config = getService<AppConfig>();
    } catch (_) {
      _config = AppConfigImplRfl.instance;
    }

    _baseUrl = _config.baseUrl.replaceFirst(
      RegExp(r'/$'),
      '',
    );

    // Independent form data for each tab.
    _controllers = {
      for (final type in SampleType.values)
        type: {
          for (final field in _fieldsFor(type))
            field.key: TextEditingController(),
        },
    };

    _formKeys = {
      for (final type in SampleType.values)
        type: GlobalKey<FormState>(),
    };
  }

  @override
  void dispose() {
    _tabController.dispose();

    for (final group in _controllers.values) {
      for (final controller in group.values) {
        controller.dispose();
      }
    }

    super.dispose();
  }

  // =====================================================
  // VALIDATION
  // =====================================================

  String? _validate(
      String? value,
      _SampleField field,
      ) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return field.required
          ? 'This field is required'
          : null;
    }

    if (field.numeric) {
      final number = int.tryParse(text);

      if (number == null || number <= 0) {
        return 'Enter a valid ID';
      }
    }

    if (field.decimal) {
      final number = double.tryParse(text);

      if (number == null ||
          !number.isFinite ||
          number <= 0) {
        return 'Enter a valid quantity';
      }
    }

    return null;
  }

  // =====================================================
  // TEXT FIELD
  // =====================================================

  // Input hint remains; separate label above the field is removed.
  Widget _buildField(
      SampleType type,
      _SampleField field,
      ) {
    final colors = Theme.of(context).colorScheme;

    return TextFormField(
      controller: _controllers[type]![field.key],
      enabled: !_loading,
      validator: (value) => _validate(value, field),
      keyboardType: field.numeric || field.decimal
          ? TextInputType.numberWithOptions(
        decimal: field.decimal,
      )
          : TextInputType.text,
      textInputAction: TextInputAction.next,
      style: TextStyle(
        fontSize: 13,
        color: colors.onSurface,
      ),
      cursorColor: colors.primary,
      decoration: InputDecoration(
        hintText: field.label,
        hintStyle: TextStyle(
          color: colors.onSurfaceVariant,
          fontSize: 13,
        ),
        filled: true,
        fillColor: colors.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(
            color: colors.outlineVariant,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(
            color: colors.primary,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(
            color: colors.error,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(
            color: colors.error,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  // =====================================================
  // PAIRED FIELD ROW
  // =====================================================

  Widget _buildPairedRow(
      SampleType type,
      _SampleField first,
      _SampleField second,
      ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _buildField(type, first),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: _buildField(type, second),
        ),
      ],
    );
  }

  // =====================================================
  // FIELD LAYOUT
  // =====================================================

  Widget _buildFields(SampleType type) {
    final fields = _fieldsFor(type);

    _SampleField getField(String key) {
      return fields.firstWhere(
            (field) => field.key == key,
      );
    }

    final otherFields = fields.where((field) {
      return !{
        'sample_qty',
        'sample_qty_uom',
        'inventory_item_id',
        'organization_id',
      }.contains(field.key);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ===========================================
        // ROW 1: SAMPLE QTY + SAMPLE QTY UOM
        // ===========================================

        _buildPairedRow(
          type,
          getField('sample_qty'),
          getField('sample_qty_uom'),
        ),

        const SizedBox(height: 16),

        // ===========================================
        // ROW 2: ITEM ID + ORGANIZATION ID
        // ===========================================

        _buildPairedRow(
          type,
          getField('inventory_item_id'),
          getField('organization_id'),
        ),

        const SizedBox(height: 16),

        // ===========================================
        // REMAINING FIELDS
        // ===========================================

        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 550;

            final fieldWidth = isWide
                ? (constraints.maxWidth - 12) / 2
                : constraints.maxWidth;

            return Wrap(
              spacing: 12,
              runSpacing: 16,
              children: otherFields.map((field) {
                return SizedBox(
                  width: fieldWidth,
                  child: _buildField(type, field),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  // =====================================================
  // BUILD API PAYLOAD
  // =====================================================

  Map<String, dynamic> _buildPayload(
      SampleType type,
      ) {
    final payload = <String, dynamic>{
      'sample_type': type.apiValue,
    };

    for (final field in _fieldsFor(type)) {
      final text =
      _controllers[type]![field.key]!.text.trim();

      if (text.isEmpty) {
        payload[field.key] = null;
      } else if (field.numeric) {
        payload[field.key] = int.parse(text);
      } else if (field.decimal) {
        payload[field.key] = double.parse(text);
      } else {
        payload[field.key] = text;
      }
    }

    return payload;
  }

  // =====================================================
  // COMMON API CALL
  // =====================================================

  Future<void> _createSample(SampleType type) async {
    if (_loading) return;

    final formState = _formKeys[type]!.currentState;

    if (formState?.validate() != true) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _loading = true;
      _results.remove(type);
    });

    try {
      final uri = Uri.parse('$_baseUrl$_apiPath');

      final payload = _buildPayload(type);

      final response = await http
          .post(
        uri,
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(payload),
      )
          .timeout(const Duration(seconds: 60));

      Map<String, dynamic> data = {};

      try {
        final decoded = jsonDecode(response.body);

        if (decoded is Map) {
          data = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {
        // Invalid JSON response is handled as failure.
      }

      final statusCode = int.tryParse(
        '${data['status_code'] ?? response.statusCode}',
      ) ??
          response.statusCode;

      final status =
      '${data['status'] ?? ''}'.trim().toUpperCase();

      String clean(dynamic value) {
        if (value == null) return '';

        final text = value.toString().trim();

        if (text.toLowerCase() == 'null') {
          return '';
        }

        return text;
      }

      final errorMessage = clean(data['error_message']);

      final success =
          response.statusCode >= 200 &&
              response.statusCode < 300 &&
              statusCode >= 200 &&
              statusCode < 300 &&
              data.isNotEmpty &&
              status != 'E' &&
              status != 'ERROR' &&
              errorMessage.isEmpty;

      final message = success
          ? (clean(data['message']).isNotEmpty
          ? clean(data['message'])
          : 'Sample created successfully')
          : (errorMessage.isNotEmpty
          ? errorMessage
          : (clean(data['message']).isNotEmpty
          ? clean(data['message'])
          : 'API Error: HTTP ${response.statusCode}'));

      if (!mounted) return;

      setState(() {
        _results[type] = {
          'success': success,
          'message': message,
          'sample_no': data['sample_no'],
        };
      });

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: success
                ? Colors.green.shade700
                : Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
    } on TimeoutException {
      _setError(
        type,
        'API request timed out',
      );
    } catch (e) {
      _setError(
        type,
        'API request failed: $e',
      );
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  // =====================================================
  // ERROR HANDLING
  // =====================================================

  void _setError(
      SampleType type,
      String message,
      ) {
    if (!mounted) return;

    setState(() {
      _results[type] = {
        'success': false,
        'message': message,
      };
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  // =====================================================
  // API RESULT
  // ONLY SAMPLE NO, NO SAMPLE ID
  // =====================================================

  Widget _buildResult(SampleType type) {
    final result = _results[type];

    if (result == null) {
      return const SizedBox.shrink();
    }

    final colors = Theme.of(context).colorScheme;
    final success = result['success'] == true;

    final color = success
        ? Colors.green.shade700
        : colors.error;

    final sampleNo = result['sample_no'];

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 18),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                success
                    ? Icons.check_circle_outline
                    : Icons.error_outline,
                color: color,
                size: 21,
              ),

              const SizedBox(width: 9),

              Expanded(
                child: Text(
                  '${result['message']}',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),

          if (success && sampleNo != null) ...[
            const SizedBox(height: 10),

            Text(
              'Sample No: $sampleNo',
              style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // =====================================================
  // CREATE SAMPLE BUTTON
  // CLEAR BUTTON REMOVED
  // =====================================================

  Widget _buildActions(SampleType type) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: _loading
            ? null
            : () => _createSample(type),

        icon: _loading
            ? const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
          ),
        )
            : const Icon(
          Icons.save_outlined,
          size: 19,
        ),

        label: Text(
          _loading
              ? 'Creating Sample...'
              : 'Create Sample',
        ),

        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  // =====================================================
  // INDIVIDUAL TAB FORM
  // =====================================================

  Widget _buildForm(SampleType type) {
    return SingleChildScrollView(
      key: PageStorageKey(type.apiValue),
      padding: const EdgeInsets.fromLTRB(
        14,
        18,
        14,
        28,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 950,
          ),
          child: Form(
            key: _formKeys[type],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Fields start directly below tabs.
                _buildFields(type),

                const SizedBox(height: 25),

                // Only Create Sample button.
                _buildActions(type),

                // Only message and Sample No.
                _buildResult(type),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =====================================================
  // MAIN UI
  // =====================================================

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      resizeToAvoidBottomInset: true,

      backgroundColor: colors.surface,

      appBar: CommonAppBar(
        appBartitle: "opm52${widget.fromName}",
      ),

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 1000,
            ),
            child: Column(
              children: [
                // ===================================
                // PAGE HEADER
                // ===================================



                // ===================================
                // THREE EQUAL WIDTH TABS
                // ===================================

                TabBar(
                  controller: _tabController,

                  isScrollable: false,

                  indicatorSize: TabBarIndicatorSize.tab,
                  indicatorColor: colors.primary,
                  indicatorWeight: 3,

                  indicatorPadding:
                  const EdgeInsets.symmetric(
                    horizontal: 3,
                  ),

                  dividerColor: colors.outlineVariant,

                  labelColor: colors.primary,

                  unselectedLabelColor:
                  colors.onSurfaceVariant,

                  labelStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),

                  unselectedLabelStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),

                  labelPadding: EdgeInsets.zero,

                  tabs: const [
                    Tab(
                      text: 'Inventory / PSI',
                    ),
                    Tab(
                      text: 'Batch',
                    ),
                    Tab(
                      text: 'Supplier',
                    ),
                  ],
                ),

                // ===================================
                // TAB BAR VIEW
                // ===================================

                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildForm(
                        SampleType.inventory,
                      ),

                      _buildForm(
                        SampleType.batch,
                      ),

                      _buildForm(
                        SampleType.supplier,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
