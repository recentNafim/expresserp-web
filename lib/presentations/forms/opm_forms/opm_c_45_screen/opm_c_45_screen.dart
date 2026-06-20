//
//
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
//
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
//
// class OpmC45Screen extends StatelessWidget {
//   const OpmC45Screen({super.key, required this.fromName});
//
//   static const String routeName = "OPM-C-45-SCREEN";
//   static const String routePath = "/OPM-C-45-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return _OpmC45Body(fromName: fromName);
//   }
// }
//
// class _OpmC45Body extends StatefulWidget {
//   const _OpmC45Body({required this.fromName});
//
//   final String fromName;
//
//   @override
//   State<_OpmC45Body> createState() => _OpmC45BodyState();
// }
//
// class _OpmC45BodyState extends State<_OpmC45Body> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   final TextEditingController _marketSizeController = TextEditingController();
//   final TextEditingController _marketShareController = TextEditingController();
//
//   String? _selectedMarketName;
//   String? _selectedProductCompanyName;
//   String? _selectedProductGroup;
//   String? _selectedProductList;
//
//   final List<String> _marketNameList = [];
//   final List<String> _productCompanyNameList = [];
//   final List<String> _productGroupList = [];
//   final List<String> _productList = [];
//
//   ButtonStyle get _positiveButtonStyle {
//     return ElevatedButton.styleFrom(
//       foregroundColor: Colors.white,
//     );
//   }
//
//   @override
//   void dispose() {
//     _marketSizeController.dispose();
//     _marketShareController.dispose();
//     super.dispose();
//   }
//
//   bool _containsIgnoreCase(List<String> items, String value) {
//     return items.any(
//           (item) => item.trim().toLowerCase() == value.trim().toLowerCase(),
//     );
//   }
//
//   Future<String?> _showSelectorBottomSheet({
//     required String title,
//     required List<String> items,
//   }) async {
//     final GlobalKey<FormState> addFormKey = GlobalKey<FormState>();
//     String newItemText = "";
//     bool showAddOption = false;
//
//     return showModalBottomSheet<String>(
//       context: context,
//       isScrollControlled: true,
//       useSafeArea: true,
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(
//           top: Radius.circular(18),
//         ),
//       ),
//       builder: (sheetContext) {
//         return StatefulBuilder(
//           builder: (context, sheetSetState) {
//             final mediaQuery = MediaQuery.of(sheetContext);
//
//             final double keyboardBottom = mediaQuery.viewInsets.bottom;
//             final double systemBottom = mediaQuery.viewPadding.bottom;
//
//             final double bottomPadding = keyboardBottom > 0
//                 ? keyboardBottom + 20
//                 : systemBottom + 36;
//
//             return SafeArea(
//               top: false,
//               child: Padding(
//                 padding: EdgeInsets.only(
//                   left: 16,
//                   right: 16,
//                   top: 16,
//                   bottom: bottomPadding,
//                 ),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Expanded(
//                           child: Text(
//                             title,
//                             style: const TextStyle(
//                               fontSize: 18,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ),
//                         ),
//                         IconButton(
//                           onPressed: () {
//                             Navigator.of(sheetContext).pop();
//                           },
//                           icon: const Icon(Icons.close),
//                         ),
//                       ],
//                     ),
//
//                     const SizedBox(height: 10),
//
//                     if (items.isEmpty)
//                       Container(
//                         width: double.infinity,
//                         padding: const EdgeInsets.all(12),
//                         decoration: BoxDecoration(
//                           color: Colors.orange.withOpacity(0.08),
//                           borderRadius: BorderRadius.circular(10),
//                           border: Border.all(
//                             color: Colors.orange.withOpacity(0.35),
//                           ),
//                         ),
//                         child: const Text(
//                           "No item found. Please add new item.",
//                           style: TextStyle(
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       )
//                     else
//                       ConstrainedBox(
//                         constraints: const BoxConstraints(
//                           maxHeight: 240,
//                         ),
//                         child: ListView.separated(
//                           shrinkWrap: true,
//                           itemCount: items.length,
//                           separatorBuilder: (_, __) => const Divider(height: 1),
//                           itemBuilder: (_, index) {
//                             final item = items[index];
//
//                             return ListTile(
//                               contentPadding: EdgeInsets.zero,
//                               title: Text(
//                                 item,
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                               trailing: const Icon(
//                                 Icons.arrow_forward_ios,
//                                 size: 16,
//                               ),
//                               onTap: () {
//                                 Navigator.of(sheetContext).pop(item);
//                               },
//                             );
//                           },
//                         ),
//                       ),
//
//                     const SizedBox(height: 18),
//
//                     SizedBox(
//                       width: double.infinity,
//                       height: 48,
//                       child: ElevatedButton.icon(
//                         style: _positiveButtonStyle,
//                         onPressed: () {
//                           sheetSetState(() {
//                             showAddOption = !showAddOption;
//                           });
//                         },
//                         icon: Icon(
//                           showAddOption ? Icons.close : Icons.add,
//                           color: Colors.white,
//                         ),
//                         label: Text(
//                           showAddOption ? "Close Add Option" : "Add New",
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontWeight: FontWeight.w700,
//                           ),
//                         ),
//                       ),
//                     ),
//
//                     if (showAddOption) ...[
//                       const SizedBox(height: 14),
//
//                       Form(
//                         key: addFormKey,
//                         child: TextFormField(
//                           autofocus: true,
//                           decoration: InputDecoration(
//                             labelText: "Enter $title",
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             contentPadding: const EdgeInsets.symmetric(
//                               horizontal: 12,
//                               vertical: 14,
//                             ),
//                           ),
//                           onChanged: (value) {
//                             newItemText = value.trim();
//                           },
//                           validator: (value) {
//                             final text = value?.trim() ?? "";
//
//                             if (text.isEmpty) {
//                               return "Name is required";
//                             }
//
//                             if (_containsIgnoreCase(items, text)) {
//                               return "This item already exists";
//                             }
//
//                             return null;
//                           },
//                         ),
//                       ),
//
//                       const SizedBox(height: 12),
//
//                       SizedBox(
//                         width: double.infinity,
//                         height: 48,
//                         child: ElevatedButton.icon(
//                           style: _positiveButtonStyle,
//                           onPressed: () {
//                             if (addFormKey.currentState!.validate()) {
//                               Navigator.of(sheetContext).pop(newItemText);
//                             }
//                           },
//                           icon: const Icon(
//                             Icons.check,
//                             color: Colors.white,
//                           ),
//                           label: const Text(
//                             "Add & Select",
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontWeight: FontWeight.w700,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//
//   Future<void> _openSelector({
//     required String title,
//     required List<String> itemList,
//     required void Function(String value) onSelected,
//   }) async {
//     FocusScope.of(context).unfocus();
//
//     final selectedItem = await _showSelectorBottomSheet(
//       title: title,
//       items: List<String>.from(itemList),
//     );
//
//     if (!mounted) return;
//
//     if (selectedItem == null || selectedItem.trim().isEmpty) return;
//
//     final cleanItem = selectedItem.trim();
//
//     setState(() {
//       if (!_containsIgnoreCase(itemList, cleanItem)) {
//         itemList.add(cleanItem);
//       }
//
//       onSelected(cleanItem);
//     });
//   }
//
//   Widget _buildAddableSelectorField({
//     required String label,
//     required String? selectedValue,
//     required List<String> items,
//     required VoidCallback onTap,
//   }) {
//     return FormField<String>(
//       key: ValueKey("$label-$selectedValue-${items.length}"),
//       initialValue: selectedValue,
//       validator: (_) {
//         if (selectedValue == null || selectedValue.trim().isEmpty) {
//           return "$label is required";
//         }
//         return null;
//       },
//       builder: (fieldState) {
//         return InkWell(
//           borderRadius: BorderRadius.circular(12),
//           onTap: onTap,
//           child: InputDecorator(
//             decoration: InputDecoration(
//               labelText: label,
//               errorText: fieldState.errorText,
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               contentPadding: const EdgeInsets.symmetric(
//                 horizontal: 12,
//                 vertical: 14,
//               ),
//             ),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Text(
//                     selectedValue == null || selectedValue.trim().isEmpty
//                         ? "Select $label"
//                         : selectedValue,
//                     style: TextStyle(
//                       color: selectedValue == null || selectedValue.trim().isEmpty
//                           ? Colors.black54
//                           : Colors.black,
//                     ),
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//                 const Icon(Icons.keyboard_arrow_down),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildNumberField({
//     required String label,
//     required TextEditingController controller,
//   }) {
//     return TextFormField(
//       controller: controller,
//       keyboardType: const TextInputType.numberWithOptions(decimal: true),
//       decoration: InputDecoration(
//         labelText: label,
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 12,
//           vertical: 14,
//         ),
//       ),
//       validator: (value) {
//         final text = value?.trim() ?? "";
//
//         if (text.isEmpty) {
//           return "$label is required";
//         }
//
//         final number = double.tryParse(text.replaceAll(",", ""));
//
//         if (number == null) {
//           return "Enter valid number";
//         }
//
//         return null;
//       },
//     );
//   }
//
//   void _submitForm() {
//     if (!_formKey.currentState!.validate()) return;
//
//     final Map<String, dynamic> formData = {
//       "market_name": _selectedMarketName,
//       "product_company_name": _selectedProductCompanyName,
//       "product_group": _selectedProductGroup,
//       "product_list": _selectedProductList,
//       "market_size": _marketSizeController.text.trim(),
//       "market_share": _marketShareController.text.trim(),
//     };
//
//     debugPrint("OPM C45 Form Data: ${jsonEncode(formData)}");
//
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content: Text("Form data ready successfully."),
//       ),
//     );
//   }
//
//   void _clearForm() {
//     setState(() {
//       _selectedMarketName = null;
//       _selectedProductCompanyName = null;
//       _selectedProductGroup = null;
//       _selectedProductList = null;
//       _marketSizeController.clear();
//       _marketShareController.clear();
//     });
//
//     _formKey.currentState?.reset();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       appBar: CommonAppBar(appBartitle: widget.fromName),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(14),
//           child: Form(
//             key: _formKey,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   "Market Information",
//                   style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//
//                 const SizedBox(height: 16),
//
//                 _buildAddableSelectorField(
//                   label: "Market Name",
//                   selectedValue: _selectedMarketName,
//                   items: _marketNameList,
//                   onTap: () {
//                     _openSelector(
//                       title: "Market Name",
//                       itemList: _marketNameList,
//                       onSelected: (value) {
//                         _selectedMarketName = value;
//                       },
//                     );
//                   },
//                 ),
//
//                 const SizedBox(height: 14),
//
//                 _buildAddableSelectorField(
//                   label: "Product Company Name",
//                   selectedValue: _selectedProductCompanyName,
//                   items: _productCompanyNameList,
//                   onTap: () {
//                     _openSelector(
//                       title: "Product Company Name",
//                       itemList: _productCompanyNameList,
//                       onSelected: (value) {
//                         _selectedProductCompanyName = value;
//                       },
//                     );
//                   },
//                 ),
//
//                 const SizedBox(height: 14),
//
//                 _buildAddableSelectorField(
//                   label: "Product Group",
//                   selectedValue: _selectedProductGroup,
//                   items: _productGroupList,
//                   onTap: () {
//                     _openSelector(
//                       title: "Product Group",
//                       itemList: _productGroupList,
//                       onSelected: (value) {
//                         _selectedProductGroup = value;
//                       },
//                     );
//                   },
//                 ),
//
//                 const SizedBox(height: 14),
//
//                 _buildAddableSelectorField(
//                   label: "Product Name",
//                   selectedValue: _selectedProductList,
//                   items: _productList,
//                   onTap: () {
//                     _openSelector(
//                       title: "Product Name",
//                       itemList: _productList,
//                       onSelected: (value) {
//                         _selectedProductList = value;
//                       },
//                     );
//                   },
//                 ),
//
//                 const SizedBox(height: 14),
//
//                 _buildNumberField(
//                   label: "Market Size",
//                   controller: _marketSizeController,
//                 ),
//
//                 const SizedBox(height: 14),
//
//                 _buildNumberField(
//                   label: "Market Share",
//                   controller: _marketShareController,
//                 ),
//
//                 const SizedBox(height: 24),
//
//                 Row(
//                   children: [
//                     Expanded(
//                       child: OutlinedButton(
//                         onPressed: _clearForm,
//                         child: const Text("Clear"),
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: ElevatedButton(
//                         style: _positiveButtonStyle,
//                         onPressed: _submitForm,
//                         child: const Text(
//                           "Submit",
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontWeight: FontWeight.w700,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }










import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';

class OpmC45Screen extends StatelessWidget {
  const OpmC45Screen({super.key, required this.fromName});

  static const String routeName = "OPM-C-45-SCREEN";
  static const String routePath = "/OPM-C-45-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return _OpmC45Body(fromName: fromName);
  }
}

class _OpmC45Body extends StatefulWidget {
  const _OpmC45Body({required this.fromName});

  final String fromName;

  @override
  State<_OpmC45Body> createState() => _OpmC45BodyState();
}

class _OpmC45BodyState extends State<_OpmC45Body> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  static const String _surveyTypeApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/survay-type";

  static const String _surveyTypeFieldApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/survay-type";

  static const String _lovItemPutApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/get-category";

  /// Jodi specific non-market survey type er under e field create korte chao,
  /// tahole ekhane SURVEY_TYPE_ID boshao.
  /// Empty thakle first non-market survey type auto use korbe.
  static const String _fixedSurveyTypeId = "";

  static const List<_RequiredFieldConfig> _requiredFieldConfigs = [
    _RequiredFieldConfig(
      key: "market_name",
      labelName: "Market Name",
      fieldName: "Market Name",
      fieldType: "lov",
      fieldApiName: "market_name",
    ),
    _RequiredFieldConfig(
      key: "company_name",
      labelName: "Company Name",
      fieldName: "Company Name",
      fieldType: "lov",
      fieldApiName: "company_name",
    ),
    _RequiredFieldConfig(
      key: "product_name",
      labelName: "Product Name",
      fieldName: "Product Name",
      fieldType: "lov",
      fieldApiName: "product_name",
    ),
    _RequiredFieldConfig(
      key: "market_share",
      labelName: "Market Share",
      fieldName: "Market Share",
      fieldType: "number",
      fieldApiName: "market_share",
    ),
    _RequiredFieldConfig(
      key: "market_size",
      labelName: "Market Size",
      fieldName: "Market Size",
      fieldType: "number",
      fieldApiName: "market_size",
    ),
  ];

  final TextEditingController _marketShareController = TextEditingController();
  final TextEditingController _marketSizeController = TextEditingController();
  final TextEditingController _addLovItemNameController =
  TextEditingController();

  final List<_SurveyType> _surveyTypeList = [];
  final List<_SurveyTypeField> _surveyFieldList = [];

  final Map<String, _SurveyTypeField> _fieldByKey = {};
  final Map<String, _LovItem> _selectedLovValues = {};

  final Set<String> _createdFieldRequestKeys = {};

  String? _selectedSurveyTypeId;
  String? _selectedSurveyTypeName;

  bool _isLoadingPage = false;
  bool _isSaving = false;
  bool _isAddingLovItem = false;

  String? _pageError;

  ButtonStyle get _positiveButtonStyle {
    return ElevatedButton.styleFrom(
      backgroundColor: Colors.green,
      foregroundColor: Colors.white,
    );
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPageData();
    });
  }

  @override
  void dispose() {
    _marketShareController.dispose();
    _marketSizeController.dispose();
    _addLovItemNameController.dispose();
    super.dispose();
  }

  String _normalizeFieldKey(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  bool _isMarketSurveyType(_SurveyType surveyType) {
    final name = _normalizeFieldKey(surveyType.surveyTypeName);
    final description = _normalizeFieldKey(surveyType.surveyTypeDescription);

    return name.contains("marketsurvey") ||
        name.contains("marketsurvay") ||
        description.contains("marketsurvey") ||
        description.contains("marketsurvay");
  }

  Future<void> _loadPageData() async {
    if (_isLoadingPage) return;

    setState(() {
      _isLoadingPage = true;
      _pageError = null;
      _surveyTypeList.clear();
      _surveyFieldList.clear();
      _fieldByKey.clear();
      _selectedSurveyTypeId = null;
      _selectedSurveyTypeName = null;
      _selectedLovValues.clear();
      _marketShareController.clear();
      _marketSizeController.clear();
    });

    try {
      final surveyTypes = await _getSurveyTypeListFromApi();

      final selectedSurveyType = _findTargetSurveyType(surveyTypes);

      if (selectedSurveyType == null) {
        throw Exception("Non-market survey type not found.");
      }

      var fields = await _getSurveyTypeFieldListFromApi(
        surveyTypeId: selectedSurveyType.surveyTypeId,
      );

      final fieldCreated = await _ensureRequiredFieldsExist(
        surveyTypeId: selectedSurveyType.surveyTypeId,
        existingFields: fields,
      );

      if (fieldCreated) {
        fields = await _getSurveyTypeFieldListFromApi(
          surveyTypeId: selectedSurveyType.surveyTypeId,
        );
      }

      final mappedFields = _mapRequiredFields(fields);

      if (!mounted) return;

      setState(() {
        _surveyTypeList
          ..clear()
          ..addAll(surveyTypes);

        _surveyFieldList
          ..clear()
          ..addAll(fields);

        _fieldByKey
          ..clear()
          ..addAll(mappedFields);

        _selectedSurveyTypeId = selectedSurveyType.surveyTypeId;
        _selectedSurveyTypeName = selectedSurveyType.surveyTypeName;

        _isLoadingPage = false;
      });

      debugPrint("Selected hidden Survey Type ID: $_selectedSurveyTypeId");
      debugPrint("Selected hidden Survey Type Name: $_selectedSurveyTypeName");
      debugPrint("Loaded required field count: ${_fieldByKey.length}");
    } catch (e, s) {
      debugPrint("OPM C45 page load error: $e");
      debugPrint("$s");

      if (!mounted) return;

      setState(() {
        _isLoadingPage = false;
        _pageError = "Page data load failed: $e";
      });
    }
  }

  Future<List<_SurveyType>> _getSurveyTypeListFromApi() async {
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
        .where((item) => !_isMarketSurveyType(item))
        .toList();

    surveyTypes.sort(
          (a, b) => a.surveyTypeIdAsNumber.compareTo(b.surveyTypeIdAsNumber),
    );

    return surveyTypes;
  }

  _SurveyType? _findTargetSurveyType(List<_SurveyType> surveyTypes) {
    if (surveyTypes.isEmpty) return null;

    final fixedId = _fixedSurveyTypeId.trim();

    if (fixedId.isNotEmpty) {
      for (final surveyType in surveyTypes) {
        if (surveyType.surveyTypeId.trim() == fixedId) {
          return surveyType;
        }
      }
    }

    return surveyTypes.first;
  }

  Future<List<_SurveyTypeField>> _getSurveyTypeFieldListFromApi({
    required String surveyTypeId,
  }) async {
    final body = {
      "SURVEY_TYPE_ID": int.tryParse(surveyTypeId) ?? surveyTypeId,
    };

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

    return fields;
  }

  Future<bool> _ensureRequiredFieldsExist({
    required String surveyTypeId,
    required List<_SurveyTypeField> existingFields,
  }) async {
    bool createdAnyField = false;

    for (final config in _requiredFieldConfigs) {
      final existingField = _findFieldForConfig(existingFields, config);

      if (existingField != null) {
        continue;
      }

      if (_createdFieldRequestKeys.contains(config.key)) {
        continue;
      }

      await _putSurveyTypeFieldData(
        surveyTypeId: surveyTypeId,
        labelName: config.labelName,
        fieldName: config.fieldName,
        fieldType: config.fieldType,
        fieldApiName: config.fieldApiName,
        active: "Y",
      );

      _createdFieldRequestKeys.add(config.key);
      createdAnyField = true;

      debugPrint(
        "Required field created => ${config.labelName}, ${config.fieldApiName}",
      );
    }

    return createdAnyField;
  }

  Map<String, _SurveyTypeField> _mapRequiredFields(
      List<_SurveyTypeField> fields,
      ) {
    final result = <String, _SurveyTypeField>{};

    for (final config in _requiredFieldConfigs) {
      final field = _findFieldForConfig(fields, config);

      if (field != null) {
        result[config.key] = field;
      }
    }

    return result;
  }

  _SurveyTypeField? _findFieldForConfig(
      List<_SurveyTypeField> fields,
      _RequiredFieldConfig config,
      ) {
    final configApiName = _normalizeFieldKey(config.fieldApiName);
    final configLabel = _normalizeFieldKey(config.labelName);
    final configFieldName = _normalizeFieldKey(config.fieldName);

    final typeMatchedFields = fields.where((field) {
      if (config.isLov) {
        return field.isLov;
      }

      if (config.isNumber) {
        return field.isNumber;
      }

      return true;
    }).toList();

    for (final field in typeMatchedFields) {
      final fieldApiName = _normalizeFieldKey(field.fieldApiName);

      if (fieldApiName.isNotEmpty && fieldApiName == configApiName) {
        return field;
      }
    }

    for (final field in typeMatchedFields) {
      final labelName = _normalizeFieldKey(field.labelName);
      final fieldName = _normalizeFieldKey(field.fieldName);

      if (labelName == configLabel || fieldName == configFieldName) {
        return field;
      }
    }

    return null;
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
  }

  _SurveyTypeField? _fieldByConfigKey(String key) {
    return _fieldByKey[key];
  }

  _LovItem? _safeSelectedLov({
    required String key,
    required List<_LovItem> items,
  }) {
    final selectedLov = _selectedLovValues[key];

    if (selectedLov == null) return null;

    for (final item in items) {
      if (item == selectedLov) {
        return item;
      }
    }

    return null;
  }

  _LovItem? _findLovByName({
    required List<_LovItem> items,
    required String lovItemName,
  }) {
    for (final item in items) {
      if (item.lovItemName.trim().toLowerCase() ==
          lovItemName.trim().toLowerCase()) {
        return item;
      }
    }

    return null;
  }

  bool _containsLovNameIgnoreCase(List<_LovItem> items, String value) {
    return items.any(
          (item) =>
      item.lovItemName.trim().toLowerCase() ==
          value.trim().toLowerCase(),
    );
  }

  Future<void> _reloadFieldListForSelectedSurvey() async {
    final surveyTypeId = _selectedSurveyTypeId;

    if (surveyTypeId == null || surveyTypeId.trim().isEmpty) {
      return;
    }

    final fields = await _getSurveyTypeFieldListFromApi(
      surveyTypeId: surveyTypeId,
    );

    final mappedFields = _mapRequiredFields(fields);

    if (!mounted) return;

    setState(() {
      _surveyFieldList
        ..clear()
        ..addAll(fields);

      _fieldByKey
        ..clear()
        ..addAll(mappedFields);
    });
  }

  Future<void> _showAddLovItemDialog({
    required _RequiredFieldConfig config,
    required _SurveyTypeField field,
  }) async {
    if (field.fieldApiName.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("${config.labelName} FIELD_API_NAME is empty."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    _addLovItemNameController.clear();

    final dialogFormKey = GlobalKey<FormState>();
    bool dialogIsOpen = true;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text("Add LOV Item - ${config.labelName}"),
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
                          hintText: "Example: New ${config.labelName}",
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                        validator: (value) {
                          final text = value?.trim() ?? "";

                          if (text.isEmpty) {
                            return "LOV item name is required.";
                          }

                          if (_containsLovNameIgnoreCase(field.lovList, text)) {
                            return "This item already exists.";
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
                    if (!(dialogFormKey.currentState?.validate() ??
                        false)) {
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

                      await _reloadFieldListForSelectedSurvey();

                      final freshField = _fieldByConfigKey(config.key);
                      final freshLov = freshField == null
                          ? null
                          : _findLovByName(
                        items: freshField.lovList,
                        lovItemName: lovItemName,
                      );

                      if (!mounted) return;

                      if (freshLov != null) {
                        setState(() {
                          _selectedLovValues[config.key] = freshLov;
                        });
                      }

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
                  style: _positiveButtonStyle,
                ),
              ],
            );
          },
        );
      },
    );
  }

  List<Map<String, dynamic>> _buildFieldValues() {
    return _requiredFieldConfigs.map((config) {
      final field = _fieldByConfigKey(config.key);
      final selectedLov = _selectedLovValues[config.key];

      String value = "";

      if (config.key == "market_share") {
        value = _marketShareController.text.trim();
      } else if (config.key == "market_size") {
        value = _marketSizeController.text.trim();
      } else {
        value = selectedLov?.lovItemName.trim() ?? "";
      }

      return {
        "ID": field?.id ?? "",
        "SURVEY_TYPE_ID": field?.surveyTypeId ?? _selectedSurveyTypeId ?? "",
        "SEQN_NO": field?.sequenceNo ?? "",
        "LABEL_NAME": field?.labelName ?? config.labelName,
        "FIELD_NAME": field?.fieldName ?? config.fieldName,
        "FIELD_TYPE": field?.fieldType ?? config.fieldType,
        "FIELD_API_NAME": field?.fieldApiName ?? config.fieldApiName,
        "VALUE": value,
        if (config.isLov) ...{
          "LOV_ID": selectedLov?.lovId ?? "",
          "LOV_ITEM_NO": selectedLov?.lovItemNo ?? "",
          "LOV_ITEM_NAME": selectedLov?.lovItemName ?? "",
        },
      };
    }).toList();
  }

  Future<void> _saveData() async {
    if (_isSaving) return;

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      FocusScope.of(context).unfocus();

      final body = {
        "SURVEY_TYPE_ID": _selectedSurveyTypeId ?? "",
        "SURVEY_TYPE_NAME": _selectedSurveyTypeName ?? "",
        "FIELD_VALUES": _buildFieldValues(),
      };

      debugPrint("========== OPM C45 SURVEY DATA START ==========");
      debugPrint(const JsonEncoder.withIndent("  ").convert(body));
      debugPrint("========== OPM C45 SURVEY DATA END ==========");

      if (!mounted) return;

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
      debugPrint("Save error: $e");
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

  void _clearForm() {
    setState(() {
      _selectedLovValues.clear();
      _marketShareController.clear();
      _marketSizeController.clear();
    });

    FocusScope.of(context).unfocus();
    _formKey.currentState?.reset();
  }

  bool get _isPageBusy {
    return _isLoadingPage || _isSaving || _isAddingLovItem;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadPageData,
          child: Form(
            key: _formKey,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                const Text(
                  "Market Information",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 12),

                // _buildStatusCard(),

                const SizedBox(height: 16),

                _buildLovField(_requiredFieldConfigs[0]),

                const SizedBox(height: 14),

                _buildLovField(_requiredFieldConfigs[1]),

                const SizedBox(height: 14),

                _buildLovField(_requiredFieldConfigs[2]),

                const SizedBox(height: 14),

                _buildNumberField(
                  config: _requiredFieldConfigs[3],
                  controller: _marketShareController,
                ),

                const SizedBox(height: 14),

                _buildNumberField(
                  config: _requiredFieldConfigs[4],
                  controller: _marketSizeController,
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isPageBusy ? null : _clearForm,
                        icon: const Icon(Icons.clear),
                        label: const Text("Clear"),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed:
                        (_isPageBusy || _pageError != null) ? null : _saveData,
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
                        style: _positiveButtonStyle,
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

  // Widget _buildStatusCard() {
  //   if (_isLoadingPage) {
  //     return const Card(
  //       child: Padding(
  //         padding: EdgeInsets.all(14),
  //         child: Row(
  //           children: [
  //             SizedBox(
  //               height: 22,
  //               width: 22,
  //               child: CircularProgressIndicator(strokeWidth: 2),
  //             ),
  //             SizedBox(width: 12),
  //             Expanded(
  //               child: Text(
  //                 "Field data loading...",
  //                 style: TextStyle(
  //                   fontWeight: FontWeight.w600,
  //                 ),
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     );
  //   }
  //
  //   if (_pageError != null) {
  //     return Card(
  //       color: Colors.red.shade50,
  //       child: Padding(
  //         padding: const EdgeInsets.all(14),
  //         child: Column(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             Row(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Icon(Icons.error_outline, color: Colors.red.shade700),
  //                 const SizedBox(width: 10),
  //                 Expanded(
  //                   child: Text(
  //                     _pageError!,
  //                     style: TextStyle(
  //                       color: Colors.red.shade800,
  //                       fontSize: 13,
  //                       fontWeight: FontWeight.w600,
  //                     ),
  //                   ),
  //                 ),
  //               ],
  //             ),
  //             const SizedBox(height: 10),
  //             OutlinedButton.icon(
  //               onPressed: _isLoadingPage ? null : _loadPageData,
  //               icon: const Icon(Icons.refresh),
  //               label: const Text("Retry"),
  //             ),
  //           ],
  //         ),
  //       ),
  //     );
  //   }
  //
  //   return Card(
  //     color: Colors.green.withOpacity(0.06),
  //     child: Padding(
  //       padding: const EdgeInsets.all(12),
  //       child: Row(
  //         children: [
  //           const Icon(
  //             Icons.check_circle_outline,
  //             color: Colors.green,
  //             size: 20,
  //           ),
  //           const SizedBox(width: 8),
  //           // Expanded(
  //           //   child: Text(
  //           //     "Fields ready${_selectedSurveyTypeName == null ? "" : " - $_selectedSurveyTypeName"}",
  //           //     style: const TextStyle(
  //           //       fontSize: 12,
  //           //       fontWeight: FontWeight.w600,
  //           //     ),
  //           //     overflow: TextOverflow.ellipsis,
  //           //   ),
  //           // ),
  //           IconButton(
  //             tooltip: "Reload",
  //             onPressed: _isPageBusy ? null : _loadPageData,
  //             icon: const Icon(Icons.refresh, size: 20),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildLovField(_RequiredFieldConfig config) {
    final field = _fieldByConfigKey(config.key);
    final items = field?.lovList ?? <_LovItem>[];
    final selectedValue = _safeSelectedLov(
      key: config.key,
      items: items,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<_LovItem>(
          value: selectedValue,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: config.labelName,
            hintText: items.isEmpty
                ? "No LOV item found"
                : "Select ${config.labelName}",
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
              _selectedLovValues[config.key] = value;
            });

            debugPrint(
              "Selected LOV => "
                  "Field: ${config.labelName}, "
                  "FIELD_API_NAME: ${field?.fieldApiName ?? config.fieldApiName}, "
                  "LOV_ID: ${value.lovId}, "
                  "LOV_ITEM_NO: ${value.lovItemNo}, "
                  "LOV_ITEM_NAME: ${value.lovItemName}",
            );
          },
          validator: (value) {
            if (field == null) {
              return "${config.labelName} field not ready.";
            }

            if (value == null) {
              return "${config.labelName} is required.";
            }

            return null;
          },
        ),

        const SizedBox(height: 8),

        Align(
          alignment: Alignment.centerRight,
          child: OutlinedButton.icon(
            onPressed: (_isPageBusy || field == null)
                ? null
                : () => _showAddLovItemDialog(
              config: config,
              field: field,
            ),
            icon: _isAddingLovItem
                ? const SizedBox(
              height: 16,
              width: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Icon(Icons.add),
            label: Text(
              _isAddingLovItem ? "Adding LOV..." : "Add LOV Item",
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNumberField({
    required _RequiredFieldConfig config,
    required TextEditingController controller,
  }) {
    return TextFormField(
      controller: controller,
      enabled: !_isPageBusy,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: config.labelName,
        hintText: "Enter ${config.labelName}",
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
      ),
      validator: (value) {
        final text = value?.trim() ?? "";

        if (text.isEmpty) {
          return "${config.labelName} is required.";
        }

        final number = double.tryParse(text.replaceAll(",", ""));

        if (number == null) {
          return "Enter valid number.";
        }

        return null;
      },
    );
  }
}

class _RequiredFieldConfig {
  final String key;
  final String labelName;
  final String fieldName;
  final String fieldType;
  final String fieldApiName;

  const _RequiredFieldConfig({
    required this.key,
    required this.labelName,
    required this.fieldName,
    required this.fieldType,
    required this.fieldApiName,
  });

  bool get isLov {
    return fieldType.trim().toLowerCase() == "lov";
  }

  bool get isNumber {
    return fieldType.trim().toLowerCase() == "number";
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
      id: json["ID"]?.toString() ?? json["id"]?.toString() ?? "",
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


