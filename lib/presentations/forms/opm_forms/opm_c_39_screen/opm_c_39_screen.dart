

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

  static const String _lovItemPutApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/get-category";

  final List<_SurveyType> _surveyTypeList = [];
  final List<_SurveyTypeField> _surveyFieldList = [];

  final Map<String, TextEditingController> _dynamicControllers = {};
  final Map<String, _LovItem> _selectedLovValues = {};

  final TextEditingController _addLabelNameController =
  TextEditingController();

  final TextEditingController _addFieldApiNameController =
  TextEditingController();

  final TextEditingController _addLovItemNameController =
  TextEditingController();

  String? _selectedSurveyTypeId;

  bool _isLoadingSurveyType = false;
  bool _isLoadingSurveyField = false;
  bool _isSaving = false;
  bool _isAddingField = false;
  bool _isAddingLovItem = false;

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

    _addLabelNameController.dispose();
    _addFieldApiNameController.dispose();
    _addLovItemNameController.dispose();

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
    _selectedLovValues.clear();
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
      "SURVEY_TYPE_ID": int.tryParse(surveyTypeId) ?? surveyTypeId,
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
        if (!field.isLov) {
          _dynamicControllers[field.fieldKey] = TextEditingController();
        }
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

  Future<Map<String, dynamic>> _putSurveyTypeFieldData({
    required String surveyTypeId,
    required String labelName,
    required String fieldName,
    required String fieldType,
    required String fieldApiName,
    required String active,
  }) async {
    final body = {
      "SURVEY_TYPE_ID": int.tryParse(surveyTypeId) ?? surveyTypeId,
      "LABEL_NAME": labelName,
      "FIELD_NAME": fieldName,
      "FIELD_TYPE": fieldType,
      "FIELD_API_NAME": fieldApiName,
      "ACTIVE": active,
    };

    try {
      debugPrint("========== SURVEY TYPE FIELD PUT API START ==========");
      debugPrint("PUT URL: $_surveyTypeFieldApiUrl");
      debugPrint("PUT Body: ${jsonEncode(body)}");

      final response = await http
          .put(
        Uri.parse(_surveyTypeFieldApiUrl),
        headers: const {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(body),
      )
          .timeout(const Duration(seconds: 30));

      debugPrint("PUT Status Code: ${response.statusCode}");
      debugPrint("PUT Response Body: ${response.body}");
      debugPrint("========== SURVEY TYPE FIELD PUT API END ==========");

      if (response.body.trim().isEmpty) {
        throw Exception("Server returned an empty response.");
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid server response format.");
      }

      final apiStatusCode = decoded["status_code"]?.toString();

      if (response.statusCode != 200 || apiStatusCode != "200") {
        throw Exception(
          decoded["error_message"]?.toString() ??
              decoded["message"]?.toString() ??
              "Survey field save failed.",
        );
      }

      return decoded;
    } catch (e, s) {
      debugPrint("Survey field PUT error: $e");
      debugPrint("$s");
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _putLovItemData({
    required String fieldApiName,
    required String lovItemName,
    String active = "Y",
  }) async {
    final body = {
      "FIELD_API_NAME": fieldApiName,
      "LOV_ITEM_NAME": lovItemName,
      "ACTIVE": active,
    };

    try {
      debugPrint("========== LOV ITEM PUT API START ==========");
      debugPrint("PUT URL: $_lovItemPutApiUrl");
      debugPrint("PUT Body: ${jsonEncode(body)}");

      final response = await http
          .put(
        Uri.parse(_lovItemPutApiUrl),
        headers: const {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(body),
      )
          .timeout(const Duration(seconds: 30));

      debugPrint("LOV ITEM PUT Status Code: ${response.statusCode}");
      debugPrint("LOV ITEM PUT Response Body: ${response.body}");
      debugPrint("========== LOV ITEM PUT API END ==========");

      if (response.body.trim().isEmpty) {
        throw Exception("Server returned an empty response.");
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid server response format.");
      }

      final apiStatusCode = decoded["status_code"]?.toString();

      if (response.statusCode != 200 || apiStatusCode != "200") {
        throw Exception(
          decoded["error_message"]?.toString() ??
              decoded["message"]?.toString() ??
              "LOV item save failed.",
        );
      }

      return decoded;
    } catch (e, s) {
      debugPrint("LOV item PUT error: $e");
      debugPrint("$s");
      rethrow;
    }
  }

  Future<void> _showAddLovItemDialog(_SurveyTypeField field) async {
    final selectedSurveyType = _getSelectedSurveyType();

    if (selectedSurveyType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select survey type first."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!field.isLov) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("This field is not a LOV field."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (field.fieldApiName.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("${field.labelName} FIELD_API_NAME is empty."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    _addLovItemNameController.clear();

    final dialogFormKey = GlobalKey<FormState>();
    bool dialogIsOpen = true;

    final label = field.labelName.trim().isEmpty
        ? field.fieldName
        : field.labelName;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text("Add LOV Item - $label"),
              content: Form(
                key: dialogFormKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "FIELD_API_NAME: ${field.fieldApiName}",
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _addLovItemNameController,
                        enabled: !_isAddingLovItem,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          labelText: "LOV Item Name",
                          hintText: "Example: New $label",
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "LOV item name is required.";
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: _isAddingLovItem
                      ? null
                      : () {
                    dialogIsOpen = false;
                    Navigator.pop(dialogContext);
                  },
                  child: const Text("Cancel"),
                ),
                ElevatedButton.icon(
                  onPressed: _isAddingLovItem
                      ? null
                      : () async {
                    if (!(dialogFormKey.currentState?.validate() ?? false)) {
                      return;
                    }

                    final lovItemName =
                    _addLovItemNameController.text.trim();

                    setState(() {
                      _isAddingLovItem = true;
                    });

                    setDialogState(() {});

                    try {
                      final result = await _putLovItemData(
                        fieldApiName: field.fieldApiName.trim(),
                        lovItemName: lovItemName,
                        active: "Y",
                      );

                      final message = result["message"]?.toString() ??
                          "LOV item saved successfully.";

                      if (!mounted) return;

                      dialogIsOpen = false;
                      Navigator.pop(dialogContext);

                      await _getSurveyTypeFieldList(
                        surveyTypeId: selectedSurveyType.surveyTypeId,
                      );

                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(message),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } catch (e, s) {
                      debugPrint("Add LOV item error: $e");
                      debugPrint("$s");

                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("LOV item add failed: $e"),
                          backgroundColor: Colors.red,
                        ),
                      );
                    } finally {
                      if (mounted) {
                        setState(() {
                          _isAddingLovItem = false;
                        });
                      }

                      if (dialogIsOpen) {
                        setDialogState(() {});
                      }
                    }
                  },
                  icon: _isAddingLovItem
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.add),
                  label: Text(_isAddingLovItem ? "Adding..." : "Add"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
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

  Future<void> _showAddFieldDialog() async {
    final selectedSurveyType = _getSelectedSurveyType();

    if (selectedSurveyType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select survey type first."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    _addLabelNameController.clear();
    _addFieldApiNameController.clear();

    final dialogFormKey = GlobalKey<FormState>();

    String fieldTypeValue = "text";
    String activeValue = "Y";
    bool dialogIsOpen = true;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                "Add Field - ${selectedSurveyType.surveyTypeName}",
              ),
              content: Form(
                key: dialogFormKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: _addLabelNameController,
                        enabled: !_isAddingField,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: "Label Name",
                          hintText: "Example: Customer Name",
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Label name is required.";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: fieldTypeValue,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: "Field Type",
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: "text",
                            child: Text("text"),
                          ),
                          DropdownMenuItem(
                            value: "lov",
                            child: Text("lov"),
                          ),
                          DropdownMenuItem(
                            value: "number",
                            child: Text("number"),
                          ),
                          DropdownMenuItem(
                            value: "date",
                            child: Text("date"),
                          ),
                        ],
                        onChanged: _isAddingField
                            ? null
                            : (value) {
                          if (value == null) return;

                          setDialogState(() {
                            fieldTypeValue = value;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _addFieldApiNameController,
                        enabled: !_isAddingField,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          labelText: "Field API Name",
                          hintText: fieldTypeValue == "lov"
                              ? "Required for LOV. Example: com_api"
                              : "Optional. Example: com_api",
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                        validator: (value) {
                          if (fieldTypeValue == "lov" &&
                              (value == null || value.trim().isEmpty)) {
                            return "Field API Name is required for LOV.";
                          }

                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: _isAddingField
                      ? null
                      : () {
                    dialogIsOpen = false;
                    Navigator.pop(dialogContext);
                  },
                  child: const Text("Cancel"),
                ),
                ElevatedButton.icon(
                  onPressed: _isAddingField
                      ? null
                      : () async {
                    if (!(dialogFormKey.currentState?.validate() ??
                        false)) {
                      return;
                    }

                    final labelName =
                    _addLabelNameController.text.trim();

                    // Label name and field name same hobe.
                    final fieldName = labelName;

                    final fieldApiName =
                    _addFieldApiNameController.text.trim();

                    setState(() {
                      _isAddingField = true;
                    });

                    setDialogState(() {});

                    try {
                      final result = await _putSurveyTypeFieldData(
                        surveyTypeId:
                        selectedSurveyType.surveyTypeId,
                        labelName: labelName,
                        fieldName: fieldName,
                        fieldType: fieldTypeValue,
                        fieldApiName: fieldApiName,
                        active: activeValue,
                      );

                      final message =
                          result["message"]?.toString() ??
                              "Survey field saved successfully.";

                      if (!mounted) return;

                      dialogIsOpen = false;
                      Navigator.pop(dialogContext);

                      await _getSurveyTypeFieldList(
                        surveyTypeId:
                        selectedSurveyType.surveyTypeId,
                      );

                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(message),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } catch (e, s) {
                      debugPrint("Add field error: $e");
                      debugPrint("$s");

                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Field add failed: $e"),
                          backgroundColor: Colors.red,
                        ),
                      );
                    } finally {
                      if (mounted) {
                        setState(() {
                          _isAddingField = false;
                        });
                      }

                      if (dialogIsOpen) {
                        setDialogState(() {});
                      }
                    }
                  },
                  icon: _isAddingField
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.add),
                  label: Text(_isAddingField ? "Adding..." : "Add"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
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
      final selectedLov = _selectedLovValues[field.fieldKey];

      final value = field.isLov
          ? (selectedLov?.lovItemName.trim() ?? "")
          : _getController(field).text.trim();

      return {
        "ID": field.id,
        "SURVEY_TYPE_ID": field.surveyTypeId,
        "SEQN_NO": field.sequenceNo,
        "LABEL_NAME": field.labelName,
        "FIELD_NAME": field.fieldName,
        "FIELD_TYPE": field.fieldType,
        "FIELD_API_NAME": field.fieldApiName,
        "VALUE": value,
        if (field.isLov) ...{
          "LOV_ID": selectedLov?.lovId ?? "",
          "LOV_ITEM_NO": selectedLov?.lovItemNo ?? "",
          "LOV_ITEM_NAME": selectedLov?.lovItemName ?? "",
        },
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

    _selectedLovValues.clear();

    FocusScope.of(context).unfocus();

    if (mounted) {
      setState(() {});
    }
  }

  bool get _isPageBusy {
    return _isLoadingSurveyType ||
        _isLoadingSurveyField ||
        _isSaving ||
        _isAddingField ||
        _isAddingLovItem;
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
              keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.onDrag,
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
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text("No survey fields found for this survey type."),
            ),
          ),
          const SizedBox(height: 12),
          _buildAddFieldButton(),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...List.generate(_surveyFieldList.length, (index) {
          final field = _surveyFieldList[index];

          return Padding(
            padding: EdgeInsets.only(
              bottom: index == _surveyFieldList.length - 1 ? 0 : 12,
            ),
            child: _buildDynamicField(field),
          );
        }),
        const SizedBox(height: 12),
        _buildAddFieldButton(),
      ],
    );
  }

  Widget _buildAddFieldButton() {
    return Align(
      alignment: Alignment.centerRight,
      child: FloatingActionButton.small(
        heroTag: "add_survey_field_button",
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        onPressed: (_isPageBusy || _selectedSurveyTypeId == null)
            ? null
            : _showAddFieldDialog,
        child: _isAddingField
            ? const SizedBox(
          height: 18,
          width: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        )
            : const Icon(Icons.add),
      ),
    );
  }

  Widget _buildDynamicField(_SurveyTypeField field) {
    if (field.isLov) {
      return _buildDynamicLovField(field);
    }

    return _buildDynamicTextField(field);
  }

  Widget _buildDynamicLovField(_SurveyTypeField field) {
    final label = field.labelName.trim().isEmpty
        ? field.fieldName
        : field.labelName;

    final items = field.lovList;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<_LovItem>(
          value: _selectedLovValues[field.fieldKey],
          isExpanded: true,
          decoration: InputDecoration(
            labelText: label,
            hintText: items.isEmpty ? "No LOV item found" : "Select $label",
            border: const OutlineInputBorder(),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
          items: items.map((lov) {
            return DropdownMenuItem<_LovItem>(
              value: lov,
              child: Text(
                lov.lovItemName,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (_isPageBusy || items.isEmpty)
              ? null
              : (value) {
            if (value == null) return;

            setState(() {
              _selectedLovValues[field.fieldKey] = value;
            });

            debugPrint(
              "Selected LOV => Field: ${field.fieldName}, "
                  "API: ${field.fieldApiName}, "
                  "LOV_ID: ${value.lovId}, "
                  "LOV_ITEM_NO: ${value.lovItemNo}, "
                  "LOV_ITEM_NAME: ${value.lovItemName}",
            );
          },
          validator: (value) {
            if (value == null) {
              return "$label is required.";
            }

            return null;
          },
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: OutlinedButton.icon(
            onPressed: (_isPageBusy || field.fieldApiName.trim().isEmpty)
                ? null
                : () => _showAddLovItemDialog(field),
            icon: _isAddingLovItem
                ? const SizedBox(
              height: 16,
              width: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Icon(Icons.add),
            label: Text(_isAddingLovItem ? "Adding LOV..." : "Add LOV Item"),
          ),
        ),
      ],
    );
  }

  Widget _buildDynamicTextField(_SurveyTypeField field) {
    final controller = _getController(field);

    final label = field.labelName.trim().isEmpty
        ? field.fieldName
        : field.labelName;

    return TextFormField(
      controller: controller,
      keyboardType: field.isNumber ? TextInputType.number : TextInputType.text,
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
      surveyTypeDescription:
      json["SURVEY_TYPE_DESCRIPTION"]?.toString() ??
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
  final List<_LovItem> lovList;

  const _SurveyTypeField({
    required this.id,
    required this.surveyTypeId,
    required this.sequenceNo,
    required this.labelName,
    required this.fieldName,
    required this.fieldType,
    required this.fieldApiName,
    required this.active,
    required this.lovList,
  });

  bool get isLov {
    return fieldType.trim().toLowerCase() == "lov";
  }

  bool get isNumber {
    return fieldType.trim().toLowerCase() == "number";
  }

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

    final rawLovList = json["lov_list"] ?? json["LOV_LIST"];

    final lovList = rawLovList is List
        ? rawLovList
        .where((item) => item is Map)
        .map((item) {
      return _LovItem.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    })
        .where((item) => item.lovItemName.trim().isNotEmpty)
        .toList()
        : <_LovItem>[];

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
      lovList: lovList,
    );
  }
}

class _LovItem {
  final String lovId;
  final String fieldApiName;
  final String lovItemNo;
  final String lovItemName;
  final String active;

  const _LovItem({
    required this.lovId,
    required this.fieldApiName,
    required this.lovItemNo,
    required this.lovItemName,
    required this.active,
  });

  factory _LovItem.fromJson(Map<String, dynamic> json) {
    return _LovItem(
      lovId: json["LOV_ID"]?.toString() ??
          json["lov_id"]?.toString() ??
          "",
      fieldApiName: json["FIELD_API_NAME"]?.toString() ??
          json["field_api_name"]?.toString() ??
          "",
      lovItemNo: json["LOV_ITEM_NO"]?.toString() ??
          json["lov_item_no"]?.toString() ??
          "",
      lovItemName: json["LOV_ITEM_NAME"]?.toString() ??
          json["lov_item_name"]?.toString() ??
          "",
      active: json["ACTIVE"]?.toString() ??
          json["active"]?.toString() ??
          "",
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is _LovItem &&
        other.lovId == lovId &&
        other.fieldApiName == fieldApiName &&
        other.lovItemNo == lovItemNo &&
        other.lovItemName == lovItemName;
  }

  @override
  int get hashCode {
    return Object.hash(
      lovId,
      fieldApiName,
      lovItemNo,
      lovItemName,
    );
  }
}




