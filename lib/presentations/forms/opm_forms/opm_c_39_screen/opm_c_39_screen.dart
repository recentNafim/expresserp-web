
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';

class OpmC39Screen extends StatelessWidget {
  const OpmC39Screen({super.key, required this.fromName});

  static const String routeName = "OPM-C-39-SCREEN";
  static const String routePath = "/OPM-C-39-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return _OpmC39Body(fromName: fromName);
  }
}

class _OpmC39Body extends StatefulWidget {
  const _OpmC39Body({required this.fromName});

  final String fromName;

  @override
  State<_OpmC39Body> createState() => _OpmC39BodyState();
}

class _OpmC39BodyState extends State<_OpmC39Body> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  static const String _surveyTypeApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/survay-type";

  static const String _surveyTypeFieldApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/survay-type";

  final List<_SurveyType> _surveyTypeList = [];
  final List<_SurveyTypeField> _surveyFieldList = [];

  final Map<String, TextEditingController> _dynamicControllers = {};

  String? _selectedSurveyTypeId;

  bool _isLoadingSurveyType = false;
  bool _isLoadingSurveyField = false;
  bool _isSaving = false;

  String? _surveyTypeError;
  String? _surveyFieldError;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _getSurveyTypeList();
    });
  }

  @override
  void dispose() {
    _disposeDynamicControllers();
    super.dispose();
  }

  void _disposeDynamicControllers() {
    for (final controller in _dynamicControllers.values) {
      controller.dispose();
    }
    _dynamicControllers.clear();
  }

  void _clearSurveyFields() {
    _surveyFieldList.clear();
    _disposeDynamicControllers();
  }

  Future<void> _getSurveyTypeList() async {
    if (_isLoadingSurveyType) return;

    setState(() {
      _isLoadingSurveyType = true;
      _surveyTypeError = null;
      _surveyFieldError = null;
      _selectedSurveyTypeId = null;
      _surveyTypeList.clear();
      _clearSurveyFields();
    });

    try {
      debugPrint("========== SURVEY TYPE GET API START ==========");
      debugPrint("GET URL: $_surveyTypeApiUrl");

      final response = await http
          .get(
        Uri.parse(_surveyTypeApiUrl),
        headers: const {
          "Accept": "application/json",
        },
      )
          .timeout(const Duration(seconds: 30));

      debugPrint("Survey Type Status Code: ${response.statusCode}");
      debugPrint("Survey Type Response Body: ${response.body}");
      debugPrint("========== SURVEY TYPE GET API END ==========");

      if (response.statusCode != 200) {
        throw Exception(
          "Survey type API failed. Status: ${response.statusCode}",
        );
      }

      if (response.body.trim().isEmpty) {
        throw Exception("Survey type API returned empty response.");
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid survey type API response format.");
      }

      final apiStatusCode = decoded["status_code"]?.toString();

      if (apiStatusCode != "200") {
        throw Exception(
          decoded["error_message"]?.toString() ??
              decoded["message"]?.toString() ??
              "Survey type load failed.",
        );
      }

      final rawList = decoded["survey_type_list"];

      if (rawList is! List) {
        throw Exception("survey_type_list not found in API response.");
      }

      final surveyTypes = rawList
          .where((item) => item is Map)
          .map((item) {
        return _SurveyType.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      })
          .where(
            (item) =>
        item.surveyTypeId.trim().isNotEmpty &&
            item.surveyTypeName.trim().isNotEmpty,
      )
          .toList();

      surveyTypes.sort(
            (a, b) => a.surveyTypeIdAsNumber.compareTo(b.surveyTypeIdAsNumber),
      );

      if (!mounted) return;

      setState(() {
        _surveyTypeList
          ..clear()
          ..addAll(surveyTypes);

        _isLoadingSurveyType = false;
      });

      debugPrint("Loaded Survey Type Count: ${_surveyTypeList.length}");
    } catch (e, s) {
      debugPrint("Survey type API error: $e");
      debugPrint("$s");

      if (!mounted) return;

      setState(() {
        _isLoadingSurveyType = false;
        _surveyTypeError = "Survey type load failed: $e";
      });
    }
  }

  Future<void> _getSurveyTypeFieldList({
    required String surveyTypeId,
  }) async {
    if (_isLoadingSurveyField) return;

    setState(() {
      _isLoadingSurveyField = true;
      _surveyFieldError = null;
      _clearSurveyFields();
    });

    final body = {
      "SURVEY_TYPE_ID": surveyTypeId,
    };

    try {
      debugPrint("========== SURVEY TYPE FIELD POST API START ==========");
      debugPrint("POST URL: $_surveyTypeFieldApiUrl");
      debugPrint("POST Body: ${jsonEncode(body)}");

      final response = await http
          .post(
        Uri.parse(_surveyTypeFieldApiUrl),
        headers: const {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(body),
      )
          .timeout(const Duration(seconds: 30));

      debugPrint("Survey Field Status Code: ${response.statusCode}");
      debugPrint("Survey Field Response Body: ${response.body}");
      debugPrint("========== SURVEY TYPE FIELD POST API END ==========");

      if (response.statusCode != 200) {
        throw Exception(
          "Survey field API failed. Status: ${response.statusCode}",
        );
      }

      if (response.body.trim().isEmpty) {
        throw Exception("Survey field API returned empty response.");
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid survey field API response format.");
      }

      final apiStatusCode = decoded["status_code"]?.toString();

      if (apiStatusCode != "200") {
        throw Exception(
          decoded["error_message"]?.toString() ??
              decoded["message"]?.toString() ??
              "Survey field load failed.",
        );
      }

      final rawList = decoded["survey_type_field_list"];

      if (rawList is! List) {
        throw Exception("survey_type_field_list not found in API response.");
      }

      final fields = rawList
          .where((item) => item is Map)
          .map((item) {
        return _SurveyTypeField.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      })
          .where(
            (item) =>
        item.id.trim().isNotEmpty &&
            item.labelName.trim().isNotEmpty &&
            item.fieldName.trim().isNotEmpty,
      )
          .toList();

      fields.sort((a, b) => a.sequenceNo.compareTo(b.sequenceNo));

      for (final field in fields) {
        _dynamicControllers[field.fieldKey] = TextEditingController();
      }

      if (!mounted) return;

      setState(() {
        _surveyFieldList
          ..clear()
          ..addAll(fields);

        _isLoadingSurveyField = false;
      });

      debugPrint("Loaded Survey Field Count: ${_surveyFieldList.length}");
    } catch (e, s) {
      debugPrint("Survey field API error: $e");
      debugPrint("$s");

      if (!mounted) return;

      setState(() {
        _isLoadingSurveyField = false;
        _surveyFieldError = "Survey field load failed: $e";
      });
    }
  }

  _SurveyType? _getSelectedSurveyType() {
    if (_selectedSurveyTypeId == null) return null;

    for (final item in _surveyTypeList) {
      if (item.surveyTypeId == _selectedSurveyTypeId) {
        return item;
      }
    }

    return null;
  }

  TextEditingController _getController(_SurveyTypeField field) {
    final existingController = _dynamicControllers[field.fieldKey];

    if (existingController != null) {
      return existingController;
    }

    final controller = TextEditingController();
    _dynamicControllers[field.fieldKey] = controller;
    return controller;
  }

  Future<void> _saveData() async {
    if (_isSaving) return;

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final selectedSurveyType = _getSelectedSurveyType();

    if (selectedSurveyType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select survey type."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final fieldValues = _surveyFieldList.map((field) {
      final controller = _getController(field);

      return {
        "ID": field.id,
        "SURVEY_TYPE_ID": field.surveyTypeId,
        "SEQN_NO": field.sequenceNo,
        "LABEL_NAME": field.labelName,
        "FIELD_NAME": field.fieldName,
        "FIELD_TYPE": field.fieldType,
        "FIELD_API_NAME": field.fieldApiName,
        "VALUE": controller.text.trim(),
      };
    }).toList();

    final body = {
      "SURVEY_TYPE_ID": selectedSurveyType.surveyTypeId,
      "SURVEY_TYPE_NAME": selectedSurveyType.surveyTypeName,
      "FIELD_VALUES": fieldValues,
    };

    debugPrint("========== SURVEY SAVE BODY START ==========");
    debugPrint(const JsonEncoder.withIndent("  ").convert(body));
    debugPrint("========== SURVEY SAVE BODY END ==========");

    setState(() {
      _isSaving = true;
    });

    try {
      if (!mounted) return;

      FocusScope.of(context).unfocus();

      await showDialog(
        context: context,
        builder: (_) {
          return AlertDialog(
            title: const Text("Data Ready"),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Text(
                  const JsonEncoder.withIndent("  ").convert(body),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("OK"),
              ),
            ],
          );
        },
      );
    } catch (e, s) {
      debugPrint("Survey save error: $e");
      debugPrint("$s");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Save failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _clearDynamicFieldValues() {
    for (final controller in _dynamicControllers.values) {
      controller.clear();
    }

    FocusScope.of(context).unfocus();
  }

  bool get _isPageBusy {
    return _isLoadingSurveyType || _isLoadingSurveyField || _isSaving;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: RefreshIndicator(
            onRefresh: _getSurveyTypeList,
            child: ListView(
              padding: const EdgeInsets.all(16),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                _buildSurveyTypeDropdown(),
                const SizedBox(height: 16),
                _buildDynamicFieldSection(),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: (_isPageBusy || _surveyFieldList.isEmpty)
                            ? null
                            : _clearDynamicFieldValues,
                        icon: const Icon(Icons.clear),
                        label: const Text("Clear"),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: (_isPageBusy ||
                            _selectedSurveyTypeId == null ||
                            _surveyFieldList.isEmpty)
                            ? null
                            : _saveData,
                        icon: _isSaving
                            ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : const Icon(Icons.save),
                        label: Text(_isSaving ? "Saving..." : "Save"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSurveyTypeDropdown() {
    if (_isLoadingSurveyType) {
      return const InputDecorator(
        decoration: InputDecoration(
          labelText: "Survey Type",
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Text("Survey type loading..."),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          value: _selectedSurveyTypeId,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: "Survey Type",
            hintText: "Select survey type",
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
          items: _surveyTypeList.map((surveyType) {
            return DropdownMenuItem<String>(
              value: surveyType.surveyTypeId,
              child: Text(
                surveyType.surveyTypeName,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: _surveyTypeList.isEmpty || _isLoadingSurveyField
              ? null
              : (value) async {
            if (value == null) return;

            setState(() {
              _selectedSurveyTypeId = value;
              _surveyFieldError = null;
              _clearSurveyFields();
            });

            final selectedSurveyType = _getSelectedSurveyType();

            debugPrint(
              "Selected Survey Type ID: ${selectedSurveyType?.surveyTypeId}",
            );
            debugPrint(
              "Selected Survey Type Name: ${selectedSurveyType?.surveyTypeName}",
            );

            await _getSurveyTypeFieldList(surveyTypeId: value);
          },
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return "Survey type is required.";
            }

            return null;
          },
        ),
        if (_surveyTypeError != null) ...[
          const SizedBox(height: 6),
          Text(
            _surveyTypeError!,
            style: const TextStyle(
              color: Colors.red,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _isLoadingSurveyType ? null : _getSurveyTypeList,
            icon: const Icon(Icons.refresh),
            label: const Text("Retry"),
          ),
        ],
      ],
    );
  }

  Widget _buildDynamicFieldSection() {
    if (_selectedSurveyTypeId == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text("Please select a survey type first."),
        ),
      );
    }

    if (_isLoadingSurveyField) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 12),
              Text("Survey fields loading..."),
            ],
          ),
        ),
      );
    }

    if (_surveyFieldError != null) {
      return Card(
        color: Colors.red.shade50,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error_outline, color: Colors.red.shade700),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _surveyFieldError!,
                  style: TextStyle(
                    color: Colors.red.shade800,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_surveyFieldList.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text("No survey fields found for this survey type."),
        ),
      );
    }

    return Column(
      children: List.generate(_surveyFieldList.length, (index) {
        final field = _surveyFieldList[index];

        return Padding(
          padding: EdgeInsets.only(
            bottom: index == _surveyFieldList.length - 1 ? 0 : 12,
          ),
          child: _buildDynamicTextField(field),
        );
      }),
    );
  }

  Widget _buildDynamicTextField(_SurveyTypeField field) {
    final controller = _getController(field);

    final label = field.labelName.trim().isEmpty
        ? field.fieldName
        : field.labelName;

    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        hintText: "Enter $label",
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
      validator: (value) {
        final text = value?.trim() ?? "";

        if (text.isEmpty) {
          return "$label is required.";
        }

        return null;
      },
    );
  }
}

class _SurveyType {
  final String surveyTypeId;
  final String surveyTypeName;
  final String surveyTypeDescription;
  final String active;

  const _SurveyType({
    required this.surveyTypeId,
    required this.surveyTypeName,
    required this.surveyTypeDescription,
    required this.active,
  });

  int get surveyTypeIdAsNumber {
    return int.tryParse(surveyTypeId) ?? 0;
  }

  factory _SurveyType.fromJson(Map<String, dynamic> json) {
    return _SurveyType(
      surveyTypeId: json["SURVEY_TYPE_ID"]?.toString() ??
          json["survey_type_id"]?.toString() ??
          "",
      surveyTypeName: json["SURVEY_TYPE_NAME"]?.toString() ??
          json["survey_type_name"]?.toString() ??
          "",
      surveyTypeDescription: json["SURVEY_TYPE_DESCRIPTION"]?.toString() ??
          json["survey_type_description"]?.toString() ??
          "",
      active: json["ACTIVE"]?.toString() ??
          json["active"]?.toString() ??
          "",
    );
  }
}

class _SurveyTypeField {
  final String id;
  final String surveyTypeId;
  final int sequenceNo;
  final String labelName;
  final String fieldName;
  final String fieldType;
  final String fieldApiName;
  final String active;

  const _SurveyTypeField({
    required this.id,
    required this.surveyTypeId,
    required this.sequenceNo,
    required this.labelName,
    required this.fieldName,
    required this.fieldType,
    required this.fieldApiName,
    required this.active,
  });

  String get fieldKey {
    if (id.trim().isNotEmpty) {
      return id;
    }

    if (fieldName.trim().isNotEmpty) {
      return fieldName;
    }

    return sequenceNo.toString();
  }

  factory _SurveyTypeField.fromJson(Map<String, dynamic> json) {
    final seqnNoText = json["SEQN_NO"]?.toString() ??
        json["seqn_no"]?.toString() ??
        "0";

    return _SurveyTypeField(
      id: json["ID"]?.toString() ??
          json["id"]?.toString() ??
          "",
      surveyTypeId: json["SURVEY_TYPE_ID"]?.toString() ??
          json["survey_type_id"]?.toString() ??
          "",
      sequenceNo: int.tryParse(seqnNoText) ?? 0,
      labelName: json["LABEL_NAME"]?.toString() ??
          json["label_name"]?.toString() ??
          "",
      fieldName: json["FIELD_NAME"]?.toString() ??
          json["field_name"]?.toString() ??
          "",
      fieldType: json["FIELD_TYPE"]?.toString() ??
          json["field_type"]?.toString() ??
          "text",
      fieldApiName: json["FIELD_API_NAME"]?.toString() ??
          json["field_api_name"]?.toString() ??
          "",
      active: json["ACTIVE"]?.toString() ??
          json["active"]?.toString() ??
          "",
    );
  }
}














