//
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
// import 'package:location/location.dart' as loc;
//
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
//
// class OpmC39Screen extends StatelessWidget {
//   const OpmC39Screen({super.key, required this.fromName});
//
//   static const String routeName = "OPM-C-39-SCREEN";
//   static const String routePath = "/OPM-C-39-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return _OpmC39Body(fromName: fromName);
//   }
// }
//
// class _OpmC39Body extends StatefulWidget {
//   const _OpmC39Body({required this.fromName});
//
//   final String fromName;
//
//   @override
//   State<_OpmC39Body> createState() => _OpmC39BodyState();
// }
//
// class _OpmC39BodyState extends State<_OpmC39Body> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   late final UserInfoModel loggedUser;
//
//   static const String _surveyTypeApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/survay-type";
//
//   static const String _surveyTypeFieldApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/survay-type";
//
//   static const String _lovItemPutApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/get-category";
//
//   static const String _marketSurveySaveApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/get-category";
//
//   static const String _salesZoneApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/zone";
//
//   static const String _nominatimReverseApiUrl =
//       "https://nominatim.openstreetmap.org/reverse";
//
//   final List<_SurveyType> _surveyTypeList = [];
//   final List<_SurveyTypeField> _surveyFieldList = [];
//   final List<_LovItem> _salesZoneList = [];
//
//   final Map<String, TextEditingController> _dynamicControllers = {};
//   final Map<String, _LovItem> _selectedLovValues = {};
//   final Map<String, _LocationFieldValue> _locationValues = {};
//   final Set<String> _loadingLocationFieldKeys = {};
//   final Set<String> _deletingFieldIds = {};
//
//   final TextEditingController _addLabelNameController =
//   TextEditingController();
//
//   final TextEditingController _addFieldApiNameController =
//   TextEditingController();
//
//   final TextEditingController _addLovItemNameController =
//   TextEditingController();
//
//   String? _selectedSurveyTypeId;
//
//   bool _isLoadingSurveyType = false;
//   bool _isLoadingSurveyField = false;
//   bool _isLoadingSalesZone = false;
//   bool _isSaving = false;
//   bool _isAddingField = false;
//   bool _isAddingLovItem = false;
//
//   String? _surveyTypeError;
//   String? _surveyFieldError;
//   String? _salesZoneError;
//
//   @override
//   void initState() {
//     super.initState();
//
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _refreshInitialData();
//     });
//   }
//
//   @override
//   void dispose() {
//     _disposeDynamicControllers();
//
//     _addLabelNameController.dispose();
//     _addFieldApiNameController.dispose();
//     _addLovItemNameController.dispose();
//
//     super.dispose();
//   }
//
//   void _disposeDynamicControllers() {
//     for (final controller in _dynamicControllers.values) {
//       controller.dispose();
//     }
//     _dynamicControllers.clear();
//   }
//
//   void _clearSurveyFields() {
//     _surveyFieldList.clear();
//     _selectedLovValues.clear();
//     _locationValues.clear();
//     _loadingLocationFieldKeys.clear();
//     _deletingFieldIds.clear();
//     _disposeDynamicControllers();
//   }
//
//   Future<void> _refreshInitialData() async {
//     await Future.wait([
//       _getSurveyTypeList(),
//       _getSalesZoneList(),
//     ]);
//   }
//
//   Future<void> _getSurveyTypeList() async {
//     if (_isLoadingSurveyType) return;
//
//     setState(() {
//       _isLoadingSurveyType = true;
//       _surveyTypeError = null;
//       _surveyFieldError = null;
//       _selectedSurveyTypeId = null;
//       _surveyTypeList.clear();
//       _clearSurveyFields();
//     });
//
//     try {
//       debugPrint("========== SURVEY TYPE GET API START ==========");
//       debugPrint("GET URL: $_surveyTypeApiUrl");
//
//       final response = await http
//           .get(
//         Uri.parse(_surveyTypeApiUrl),
//         headers: const {
//           "Accept": "application/json",
//         },
//       )
//           .timeout(const Duration(seconds: 30));
//
//       debugPrint("Survey Type Status Code: ${response.statusCode}");
//       debugPrint("Survey Type Response Body: ${response.body}");
//       debugPrint("========== SURVEY TYPE GET API END ==========");
//
//       if (response.statusCode != 200) {
//         throw Exception(
//           "Survey type API failed. Status: ${response.statusCode}",
//         );
//       }
//
//       if (response.body.trim().isEmpty) {
//         throw Exception("Survey type API returned empty response.");
//       }
//
//       final decoded = jsonDecode(response.body);
//
//       if (decoded is! Map<String, dynamic>) {
//         throw Exception("Invalid survey type API response format.");
//       }
//
//       final apiStatusCode = decoded["status_code"]?.toString();
//
//       if (apiStatusCode != "200") {
//         throw Exception(
//           decoded["error_message"]?.toString() ??
//               decoded["message"]?.toString() ??
//               "Survey type load failed.",
//         );
//       }
//
//       final rawList = decoded["survey_type_list"];
//
//       if (rawList is! List) {
//         throw Exception("survey_type_list not found in API response.");
//       }
//
//       final surveyTypes = rawList
//           .where((item) => item is Map)
//           .map((item) {
//         return _SurveyType.fromJson(
//           Map<String, dynamic>.from(item as Map),
//         );
//       })
//           .where(
//             (item) =>
//         item.surveyTypeId.trim().isNotEmpty &&
//             item.surveyTypeName.trim().isNotEmpty,
//       )
//           .toList();
//
//       surveyTypes.sort(
//             (a, b) => a.surveyTypeIdAsNumber.compareTo(b.surveyTypeIdAsNumber),
//       );
//
//       if (!mounted) return;
//
//       setState(() {
//         _surveyTypeList
//           ..clear()
//           ..addAll(surveyTypes);
//
//         _isLoadingSurveyType = false;
//       });
//
//       debugPrint("Loaded Survey Type Count: ${_surveyTypeList.length}");
//     } catch (e, s) {
//       debugPrint("Survey type API error: $e");
//       debugPrint("$s");
//
//       if (!mounted) return;
//
//       setState(() {
//         _isLoadingSurveyType = false;
//         _surveyTypeError = "Survey type load failed: $e";
//       });
//     }
//   }
//
//   Future<void> _getSalesZoneList() async {
//     if (_isLoadingSalesZone) return;
//
//     setState(() {
//       _isLoadingSalesZone = true;
//       _salesZoneError = null;
//       _salesZoneList.clear();
//     });
//
//     try {
//       debugPrint("========== SALES ZONE GET API START ==========");
//       debugPrint("GET URL: $_salesZoneApiUrl");
//
//       final response = await http
//           .get(
//         Uri.parse(_salesZoneApiUrl),
//         headers: const {
//           "Accept": "application/json",
//         },
//       )
//           .timeout(const Duration(seconds: 30));
//
//       debugPrint("Sales Zone Status Code: ${response.statusCode}");
//       debugPrint("Sales Zone Response Body: ${response.body}");
//       debugPrint("========== SALES ZONE GET API END ==========");
//
//       if (response.statusCode != 200) {
//         throw Exception(
//           "Sales zone API failed. Status: ${response.statusCode}",
//         );
//       }
//
//       if (response.body.trim().isEmpty) {
//         throw Exception("Sales zone API returned empty response.");
//       }
//
//       final decoded = jsonDecode(response.body);
//
//       if (decoded is! Map<String, dynamic>) {
//         throw Exception("Invalid sales zone API response format.");
//       }
//
//       final apiStatusCode = decoded["status_code"]?.toString();
//
//       if (apiStatusCode != "200") {
//         throw Exception(
//           decoded["error_message"]?.toString() ??
//               decoded["message"]?.toString() ??
//               "Sales zone load failed.",
//         );
//       }
//
//       final rawList = decoded["sales_zone_list"];
//
//       if (rawList is! List) {
//         throw Exception("sales_zone_list not found in API response.");
//       }
//
//       final uniqueZones = <String, _LovItem>{};
//
//       for (final item in rawList) {
//         if (item is! Map) continue;
//
//         final zone = _LovItem.fromSalesZoneJson(
//           Map<String, dynamic>.from(item),
//         );
//
//         // Sales Zone API theke ONLY zone_id use hobe.
//         if (zone.zoneId.trim().isEmpty ||
//             zone.lovItemName.trim().isEmpty) {
//           continue;
//         }
//
//         uniqueZones[zone.zoneId.trim()] = zone;
//       }
//
//       final zones = uniqueZones.values.toList()
//         ..sort(
//               (a, b) => a.lovItemName
//               .trim()
//               .toLowerCase()
//               .compareTo(b.lovItemName.trim().toLowerCase()),
//         );
//
//       if (!mounted) return;
//
//       setState(() {
//         _salesZoneList
//           ..clear()
//           ..addAll(zones);
//
//         _isLoadingSalesZone = false;
//       });
//
//       debugPrint("Loaded Sales Zone Count: ${_salesZoneList.length}");
//     } catch (e, s) {
//       debugPrint("Sales zone API error: $e");
//       debugPrint("$s");
//
//       if (!mounted) return;
//
//       setState(() {
//         _isLoadingSalesZone = false;
//         _salesZoneError = "Sales zone load failed: $e";
//       });
//     }
//   }
//
//   Future<void> _getSurveyTypeFieldList({
//     required String surveyTypeId,
//   }) async {
//     if (_isLoadingSurveyField) return;
//
//     setState(() {
//       _isLoadingSurveyField = true;
//       _surveyFieldError = null;
//       _clearSurveyFields();
//     });
//
//     final body = {
//       "SURVEY_TYPE_ID": int.tryParse(surveyTypeId) ?? surveyTypeId,
//     };
//
//     try {
//       debugPrint("========== SURVEY TYPE FIELD POST API START ==========");
//       debugPrint("POST URL: $_surveyTypeFieldApiUrl");
//       debugPrint("POST Body: ${jsonEncode(body)}");
//
//       final response = await http
//           .post(
//         Uri.parse(_surveyTypeFieldApiUrl),
//         headers: const {
//           "Content-Type": "application/json",
//           "Accept": "application/json",
//         },
//         body: jsonEncode(body),
//       )
//           .timeout(const Duration(seconds: 30));
//
//       debugPrint("Survey Field Status Code: ${response.statusCode}");
//       debugPrint("Survey Field Response Body: ${response.body}");
//       debugPrint("========== SURVEY TYPE FIELD POST API END ==========");
//
//       if (response.statusCode != 200) {
//         throw Exception(
//           "Survey field API failed. Status: ${response.statusCode}",
//         );
//       }
//
//       if (response.body.trim().isEmpty) {
//         throw Exception("Survey field API returned empty response.");
//       }
//
//       final decoded = jsonDecode(response.body);
//
//       if (decoded is! Map<String, dynamic>) {
//         throw Exception("Invalid survey field API response format.");
//       }
//
//       final apiStatusCode = decoded["status_code"]?.toString();
//
//       if (apiStatusCode != "200") {
//         throw Exception(
//           decoded["error_message"]?.toString() ??
//               decoded["message"]?.toString() ??
//               "Survey field load failed.",
//         );
//       }
//
//       final rawList = decoded["survey_type_field_list"];
//
//       if (rawList is! List) {
//         throw Exception("survey_type_field_list not found in API response.");
//       }
//
//       final fields = rawList
//           .where((item) => item is Map)
//           .map((item) {
//         return _SurveyTypeField.fromJson(
//           Map<String, dynamic>.from(item as Map),
//         );
//       })
//           .where(
//             (item) =>
//         item.id.trim().isNotEmpty &&
//             item.labelName.trim().isNotEmpty &&
//             item.fieldName.trim().isNotEmpty,
//       )
//           .toList();
//
//       fields.sort((a, b) => a.sequenceNo.compareTo(b.sequenceNo));
//
//       for (final field in fields) {
//         if (!field.isLov) {
//           _dynamicControllers[field.fieldKey] = TextEditingController();
//         }
//       }
//
//       if (!mounted) return;
//
//       setState(() {
//         _surveyFieldList
//           ..clear()
//           ..addAll(fields);
//
//         _isLoadingSurveyField = false;
//       });
//
//       debugPrint("Loaded Survey Field Count: ${_surveyFieldList.length}");
//     } catch (e, s) {
//       debugPrint("Survey field API error: $e");
//       debugPrint("$s");
//
//       if (!mounted) return;
//
//       setState(() {
//         _isLoadingSurveyField = false;
//         _surveyFieldError = "Survey field load failed: $e";
//       });
//     }
//   }
//
//   Future<Map<String, dynamic>> _putSurveyTypeFieldData({
//     required String surveyTypeId,
//     required String labelName,
//     required String fieldName,
//     required String fieldType,
//     required String fieldApiName,
//     required String active,
//   }) async {
//     final body = {
//       "SURVEY_TYPE_ID": int.tryParse(surveyTypeId) ?? surveyTypeId,
//       "LABEL_NAME": labelName,
//       "FIELD_NAME": fieldName,
//       "FIELD_TYPE": fieldType,
//       "FIELD_API_NAME": fieldApiName,
//       "ACTIVE": active,
//     };
//
//     try {
//       debugPrint("========== SURVEY TYPE FIELD PUT API START ==========");
//       debugPrint("PUT URL: $_surveyTypeFieldApiUrl");
//       debugPrint("PUT Body: ${jsonEncode(body)}");
//
//       final response = await http
//           .put(
//         Uri.parse(_surveyTypeFieldApiUrl),
//         headers: const {
//           "Content-Type": "application/json",
//           "Accept": "application/json",
//         },
//         body: jsonEncode(body),
//       )
//           .timeout(const Duration(seconds: 30));
//
//       debugPrint("PUT Status Code: ${response.statusCode}");
//       debugPrint("PUT Response Body: ${response.body}");
//       debugPrint("========== SURVEY TYPE FIELD PUT API END ==========");
//
//       if (response.body.trim().isEmpty) {
//         throw Exception("Server returned an empty response.");
//       }
//
//       final decoded = jsonDecode(response.body);
//
//       if (decoded is! Map<String, dynamic>) {
//         throw Exception("Invalid server response format.");
//       }
//
//       final apiStatusCode = decoded["status_code"]?.toString();
//
//       if (response.statusCode != 200 || apiStatusCode != "200") {
//         throw Exception(
//           decoded["error_message"]?.toString() ??
//               decoded["message"]?.toString() ??
//               "Survey field save failed.",
//         );
//       }
//
//       return decoded;
//     } catch (e, s) {
//       debugPrint("Survey field PUT error: $e");
//       debugPrint("$s");
//       rethrow;
//     }
//   }
//
//   Future<Map<String, dynamic>> _deleteSurveyTypeFieldData({
//     required String fieldId,
//   }) async {
//     final trimmedFieldId = fieldId.trim();
//
//     if (trimmedFieldId.isEmpty) {
//       throw Exception("Field ID is required for delete.");
//     }
//
//     final uri = Uri.parse(_surveyTypeFieldApiUrl).replace(
//       queryParameters: {
//         "p_id": trimmedFieldId,
//       },
//     );
//
//     try {
//       debugPrint("========== SURVEY TYPE FIELD DELETE API START ==========");
//       debugPrint("DELETE URL: $uri");
//
//       final response = await http
//           .delete(
//         uri,
//         headers: const {
//           "Accept": "application/json",
//         },
//       )
//           .timeout(const Duration(seconds: 30));
//
//       debugPrint("DELETE Status Code: ${response.statusCode}");
//       debugPrint("DELETE Response Body: ${response.body}");
//       debugPrint("========== SURVEY TYPE FIELD DELETE API END ==========");
//
//       if (response.body.trim().isEmpty) {
//         throw Exception("Server returned an empty response.");
//       }
//
//       final decoded = jsonDecode(response.body);
//
//       if (decoded is! Map<String, dynamic>) {
//         throw Exception("Invalid server response format.");
//       }
//
//       final apiStatusCode = decoded["status_code"]?.toString();
//
//       if (response.statusCode != 200 || apiStatusCode != "200") {
//         throw Exception(
//           decoded["error_message"]?.toString() ??
//               decoded["message"]?.toString() ??
//               "Survey field delete failed.",
//         );
//       }
//
//       return decoded;
//     } catch (e, s) {
//       debugPrint("Survey field DELETE error: $e");
//       debugPrint("$s");
//       rethrow;
//     }
//   }
//
//   Future<void> _confirmAndDeleteSurveyField(_SurveyTypeField field) async {
//     final fieldId = field.id.trim();
//
//     if (fieldId.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Field ID not found. Delete not possible."),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     if (_deletingFieldIds.contains(fieldId)) return;
//
//     final selectedSurveyType = _getSelectedSurveyType();
//     final surveyTypeId = selectedSurveyType?.surveyTypeId.trim().isNotEmpty == true
//         ? selectedSurveyType!.surveyTypeId.trim()
//         : field.surveyTypeId.trim();
//
//     final label = field.labelName.trim().isEmpty
//         ? field.fieldName.trim()
//         : field.labelName.trim();
//
//     final confirmed = await showDialog<bool>(
//       context: context,
//       barrierDismissible: false,
//       builder: (dialogContext) {
//         return AlertDialog(
//           title: const Text("Delete Field"),
//           content: Text(
//             "Are you sure you want to delete '$label'?\n\n"
//                 "This field will be removed from this survey form.",
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(dialogContext, false),
//               child: const Text("Cancel"),
//             ),
//             ElevatedButton.icon(
//               onPressed: () => Navigator.pop(dialogContext, true),
//               icon: const Icon(Icons.delete_outline),
//               label: const Text("Delete"),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.red,
//                 foregroundColor: Colors.white,
//               ),
//             ),
//           ],
//         );
//       },
//     );
//
//     if (confirmed != true) return;
//
//     setState(() {
//       _deletingFieldIds.add(fieldId);
//     });
//
//     try {
//       final result = await _deleteSurveyTypeFieldData(fieldId: fieldId);
//       final message = result["message"]?.toString() ??
//           "Survey field deleted successfully.";
//
//       if (!mounted) return;
//
//       if (surveyTypeId.isNotEmpty) {
//         await _getSurveyTypeFieldList(surveyTypeId: surveyTypeId);
//       } else {
//         setState(() {
//           _surveyFieldList.removeWhere((item) => item.id.trim() == fieldId);
//           final controller = _dynamicControllers.remove(field.fieldKey);
//           controller?.dispose();
//           _selectedLovValues.remove(field.fieldKey);
//           _locationValues.remove(field.fieldKey);
//           _loadingLocationFieldKeys.remove(field.fieldKey);
//         });
//       }
//
//       if (!mounted) return;
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(message),
//           backgroundColor: Colors.green,
//         ),
//       );
//     } catch (e, s) {
//       debugPrint("Delete field error: $e");
//       debugPrint("$s");
//
//       if (!mounted) return;
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Field delete failed: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       if (mounted) {
//         setState(() {
//           _deletingFieldIds.remove(fieldId);
//         });
//       }
//     }
//   }
//
//   Future<Map<String, dynamic>> _putLovItemData({
//     required String fieldApiName,
//     required String lovItemName,
//     String active = "Y",
//   }) async {
//     final body = {
//       "FIELD_API_NAME": fieldApiName,
//       "LOV_ITEM_NAME": lovItemName,
//       "ACTIVE": active,
//     };
//
//     try {
//       debugPrint("========== LOV ITEM PUT API START ==========");
//       debugPrint("PUT URL: $_lovItemPutApiUrl");
//       debugPrint("PUT Body: ${jsonEncode(body)}");
//
//       final response = await http
//           .put(
//         Uri.parse(_lovItemPutApiUrl),
//         headers: const {
//           "Content-Type": "application/json",
//           "Accept": "application/json",
//         },
//         body: jsonEncode(body),
//       )
//           .timeout(const Duration(seconds: 30));
//
//       debugPrint("LOV ITEM PUT Status Code: ${response.statusCode}");
//       debugPrint("LOV ITEM PUT Response Body: ${response.body}");
//       debugPrint("========== LOV ITEM PUT API END ==========");
//
//       if (response.body.trim().isEmpty) {
//         throw Exception("Server returned an empty response.");
//       }
//
//       final decoded = jsonDecode(response.body);
//
//       if (decoded is! Map<String, dynamic>) {
//         throw Exception("Invalid server response format.");
//       }
//
//       final apiStatusCode = decoded["status_code"]?.toString();
//
//       if (response.statusCode != 200 || apiStatusCode != "200") {
//         throw Exception(
//           decoded["error_message"]?.toString() ??
//               decoded["message"]?.toString() ??
//               "LOV item save failed.",
//         );
//       }
//
//       return decoded;
//     } catch (e, s) {
//       debugPrint("LOV item PUT error: $e");
//       debugPrint("$s");
//       rethrow;
//     }
//   }
//
//   Future<void> _showAddLovItemDialog(_SurveyTypeField field) async {
//     final selectedSurveyType = _getSelectedSurveyType();
//
//     if (selectedSurveyType == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please select survey type first."),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     if (!field.isLov) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("This field is not a LOV field."),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     if (field.fieldApiName.trim().isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("${field.labelName} FIELD_API_NAME is empty."),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     _addLovItemNameController.clear();
//
//     final dialogFormKey = GlobalKey<FormState>();
//     bool dialogIsOpen = true;
//
//     final label = field.labelName.trim().isEmpty
//         ? field.fieldName
//         : field.labelName;
//
//     await showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (dialogContext) {
//         return StatefulBuilder(
//           builder: (context, setDialogState) {
//             return AlertDialog(
//               title: Text("Add LOV Item - $label"),
//               content: Form(
//                 key: dialogFormKey,
//                 child: SingleChildScrollView(
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         "FIELD_API_NAME: ${field.fieldApiName}",
//                         style: TextStyle(
//                           color: Colors.grey.shade700,
//                           fontSize: 12,
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       TextFormField(
//                         controller: _addLovItemNameController,
//                         enabled: !_isAddingLovItem,
//                         textInputAction: TextInputAction.done,
//                         decoration: InputDecoration(
//                           labelText: "LOV Item Name",
//                           hintText: "Example: New $label",
//                           border: const OutlineInputBorder(),
//                           contentPadding: const EdgeInsets.symmetric(
//                             horizontal: 12,
//                             vertical: 12,
//                           ),
//                         ),
//                         validator: (value) {
//                           if (value == null || value.trim().isEmpty) {
//                             return "LOV item name is required.";
//                           }
//                           return null;
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: _isAddingLovItem
//                       ? null
//                       : () {
//                     dialogIsOpen = false;
//                     Navigator.pop(dialogContext);
//                   },
//                   child: const Text("Cancel"),
//                 ),
//                 ElevatedButton.icon(
//                   onPressed: _isAddingLovItem
//                       ? null
//                       : () async {
//                     if (!(dialogFormKey.currentState?.validate() ?? false)) {
//                       return;
//                     }
//
//                     final lovItemName =
//                     _addLovItemNameController.text.trim();
//
//                     setState(() {
//                       _isAddingLovItem = true;
//                     });
//
//                     setDialogState(() {});
//
//                     try {
//                       final result = await _putLovItemData(
//                         fieldApiName: field.fieldApiName.trim(),
//                         lovItemName: lovItemName,
//                         active: "Y",
//                       );
//
//                       final message = result["message"]?.toString() ??
//                           "LOV item saved successfully.";
//
//                       if (!mounted) return;
//
//                       dialogIsOpen = false;
//                       Navigator.pop(dialogContext);
//
//                       await _getSurveyTypeFieldList(
//                         surveyTypeId: selectedSurveyType.surveyTypeId,
//                       );
//
//                       if (!mounted) return;
//
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(
//                           content: Text(message),
//                           backgroundColor: Colors.green,
//                         ),
//                       );
//                     } catch (e, s) {
//                       debugPrint("Add LOV item error: $e");
//                       debugPrint("$s");
//
//                       if (!mounted) return;
//
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(
//                           content: Text("LOV item add failed: $e"),
//                           backgroundColor: Colors.red,
//                         ),
//                       );
//                     } finally {
//                       if (mounted) {
//                         setState(() {
//                           _isAddingLovItem = false;
//                         });
//                       }
//
//                       if (dialogIsOpen) {
//                         setDialogState(() {});
//                       }
//                     }
//                   },
//                   icon: _isAddingLovItem
//                       ? const SizedBox(
//                     height: 18,
//                     width: 18,
//                     child: CircularProgressIndicator(
//                       strokeWidth: 2,
//                       color: Colors.white,
//                     ),
//                   )
//                       : const Icon(Icons.add),
//                   label: Text(_isAddingLovItem ? "Adding..." : "Add"),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.green,
//                     foregroundColor: Colors.white,
//                   ),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }
//
//   String _firstNonEmpty(List<dynamic> values) {
//     for (final value in values) {
//       final text = value?.toString().trim() ?? "";
//
//       if (text.isNotEmpty) {
//         return text;
//       }
//     }
//
//     return "";
//   }
//
//   Future<loc.Location?> _getReadyLocationService() async {
//     final location = loc.Location();
//
//     await location.changeSettings(
//       accuracy: loc.LocationAccuracy.high,
//       interval: 1000,
//       distanceFilter: 0,
//     );
//
//     var serviceEnabled = await location.serviceEnabled();
//
//     if (!serviceEnabled) {
//       serviceEnabled = await location.requestService();
//
//       if (!serviceEnabled) {
//         if (!mounted) return null;
//
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text("Please turn on phone location/GPS first."),
//             backgroundColor: Colors.red,
//           ),
//         );
//
//         return null;
//       }
//     }
//
//     var permissionGranted = await location.hasPermission();
//
//     if (permissionGranted == loc.PermissionStatus.denied) {
//       permissionGranted = await location.requestPermission();
//     }
//
//     if (permissionGranted == loc.PermissionStatus.denied) {
//       if (!mounted) return null;
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Location permission denied."),
//           backgroundColor: Colors.red,
//         ),
//       );
//
//       return null;
//     }
//
//     if (permissionGranted == loc.PermissionStatus.deniedForever) {
//       if (!mounted) return null;
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text(
//             "Location permission permanently denied. Please enable it from app settings.",
//           ),
//           backgroundColor: Colors.red,
//         ),
//       );
//
//       return null;
//     }
//
//     return location;
//   }
//
//   Future<Map<String, String>> _getReverseLocationAddress({
//     required double latitude,
//     required double longitude,
//   }) async {
//     final uri = Uri.parse(_nominatimReverseApiUrl).replace(
//       queryParameters: {
//         "format": "jsonv2",
//         "lat": latitude.toString(),
//         "lon": longitude.toString(),
//         "zoom": "18",
//         "addressdetails": "1",
//         "accept-language": "en",
//       },
//     );
//
//     debugPrint("========== LOCATION REVERSE API START ==========");
//     debugPrint("GET URL: $uri");
//
//     final response = await http.get(
//       uri,
//       headers: const {
//         "Accept": "application/json",
//         "User-Agent": "pran_rfl_erp_flutter_app/1.0",
//       },
//     ).timeout(const Duration(seconds: 20));
//
//     debugPrint("Location Reverse Status Code: ${response.statusCode}");
//     debugPrint("LOCATION FULL JSON => ${response.body}");
//     debugPrint("========== LOCATION REVERSE API END ==========");
//
//     if (response.statusCode != 200) {
//       throw Exception(
//         "Location address load failed. Status: ${response.statusCode}",
//       );
//     }
//
//     if (response.body.trim().isEmpty) {
//       throw Exception("Location address API returned empty response.");
//     }
//
//     final decoded = jsonDecode(response.body);
//
//     if (decoded is! Map<String, dynamic>) {
//       throw Exception("Invalid location address response format.");
//     }
//
//     final rawAddress = decoded["address"];
//     final address = rawAddress is Map
//         ? Map<String, dynamic>.from(rawAddress)
//         : <String, dynamic>{};
//
//     final district = _firstNonEmpty([
//       address["state_district"],
//       address["district"],
//       address["county"],
//       address["city"],
//       address["state"],
//     ]);
//
//     final thana = _firstNonEmpty([
//       address["city_district"],
//       address["borough"],
//       address["suburb"],
//       address["town"],
//       address["municipality"],
//       address["city"],
//       address["county"],
//     ]);
//
//     return {
//       "district": district,
//       "thana": thana,
//       "display_name": decoded["display_name"]?.toString() ?? "",
//     };
//   }
//
//   Future<void> _fillCurrentLocation(_SurveyTypeField field) async {
//     final fieldKey = field.fieldKey;
//
//     if (_loadingLocationFieldKeys.contains(fieldKey)) return;
//
//     setState(() {
//       _loadingLocationFieldKeys.add(fieldKey);
//     });
//
//     try {
//       final location = await _getReadyLocationService();
//
//       if (location == null) return;
//
//       final locationData = await location.getLocation().timeout(
//         const Duration(seconds: 20),
//       );
//
//       final latitude = locationData.latitude;
//       final longitude = locationData.longitude;
//
//       if (latitude == null || longitude == null) {
//         throw Exception("Location latitude/longitude not found.");
//       }
//
//       final address = await _getReverseLocationAddress(
//         latitude: latitude,
//         longitude: longitude,
//       );
//
//       final locationValue = _LocationFieldValue(
//         latitude: latitude,
//         longitude: longitude,
//         district: address["district"] ?? "",
//         thana: address["thana"] ?? "",
//         displayName: address["display_name"] ?? "",
//       );
//
//       _locationValues[fieldKey] = locationValue;
//       _getController(field).text = locationValue.displayText;
//
//       if (!mounted) return;
//
//       setState(() {});
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Location loaded successfully."),
//           backgroundColor: Colors.green,
//         ),
//       );
//     } catch (e, s) {
//       debugPrint("Location load error: $e");
//       debugPrint("$s");
//
//       if (!mounted) return;
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Location load failed: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       if (mounted) {
//         setState(() {
//           _loadingLocationFieldKeys.remove(fieldKey);
//         });
//       }
//     }
//   }
//
//   _SurveyType? _getSelectedSurveyType() {
//     if (_selectedSurveyTypeId == null) return null;
//
//     for (final item in _surveyTypeList) {
//       if (item.surveyTypeId == _selectedSurveyTypeId) {
//         return item;
//       }
//     }
//
//     return null;
//   }
//
//   TextEditingController _getController(_SurveyTypeField field) {
//     final existingController = _dynamicControllers[field.fieldKey];
//
//     if (existingController != null) {
//       return existingController;
//     }
//
//     final controller = TextEditingController();
//     _dynamicControllers[field.fieldKey] = controller;
//     return controller;
//   }
//
//   Future<void> _showAddFieldDialog() async {
//     final selectedSurveyType = _getSelectedSurveyType();
//
//     if (selectedSurveyType == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please select survey type first."),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     _addLabelNameController.clear();
//     _addFieldApiNameController.clear();
//
//     final dialogFormKey = GlobalKey<FormState>();
//
//     String fieldTypeValue = "text";
//     String activeValue = "Y";
//     bool dialogIsOpen = true;
//
//     await showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (dialogContext) {
//         return StatefulBuilder(
//           builder: (context, setDialogState) {
//             return AlertDialog(
//               title: Text(
//                 "Add Field - ${selectedSurveyType.surveyTypeName}",
//               ),
//               content: Form(
//                 key: dialogFormKey,
//                 child: SingleChildScrollView(
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       TextFormField(
//                         controller: _addLabelNameController,
//                         enabled: !_isAddingField,
//                         textInputAction: TextInputAction.next,
//                         decoration: const InputDecoration(
//                           labelText: "Label Name",
//                           hintText: "Example: Customer Name",
//                           border: OutlineInputBorder(),
//                           contentPadding: EdgeInsets.symmetric(
//                             horizontal: 12,
//                             vertical: 12,
//                           ),
//                         ),
//                         validator: (value) {
//                           if (value == null || value.trim().isEmpty) {
//                             return "Label name is required.";
//                           }
//                           return null;
//                         },
//                       ),
//                       const SizedBox(height: 12),
//                       DropdownButtonFormField<String>(
//                         value: fieldTypeValue,
//                         isExpanded: true,
//                         decoration: const InputDecoration(
//                           labelText: "Field Type",
//                           border: OutlineInputBorder(),
//                           contentPadding: EdgeInsets.symmetric(
//                             horizontal: 12,
//                             vertical: 12,
//                           ),
//                         ),
//                         items: const [
//                           DropdownMenuItem(
//                             value: "text",
//                             child: Text("text"),
//                           ),
//                           DropdownMenuItem(
//                             value: "lov",
//                             child: Text("lov"),
//                           ),
//                           DropdownMenuItem(
//                             value: "number",
//                             child: Text("number"),
//                           ),
//                           DropdownMenuItem(
//                             value: "date",
//                             child: Text("date"),
//                           ),
//                           DropdownMenuItem(
//                             value: "location",
//                             child: Text("location"),
//                           ),
//                         ],
//                         onChanged: _isAddingField
//                             ? null
//                             : (value) {
//                           if (value == null) return;
//
//                           setDialogState(() {
//                             fieldTypeValue = value;
//                           });
//                         },
//                       ),
//                       const SizedBox(height: 12),
//                       TextFormField(
//                         controller: _addFieldApiNameController,
//                         enabled: !_isAddingField,
//                         textInputAction: TextInputAction.done,
//                         decoration: InputDecoration(
//                           labelText: "Field API Name",
//                           hintText: fieldTypeValue == "lov"
//                               ? "Required for LOV. Example: com_api"
//                               : "Optional. Example: com_api",
//                           border: const OutlineInputBorder(),
//                           contentPadding: const EdgeInsets.symmetric(
//                             horizontal: 12,
//                             vertical: 12,
//                           ),
//                         ),
//                         validator: (value) {
//                           if (fieldTypeValue == "lov" &&
//                               (value == null || value.trim().isEmpty)) {
//                             return "Field API Name is required for LOV.";
//                           }
//
//                           return null;
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: _isAddingField
//                       ? null
//                       : () {
//                     dialogIsOpen = false;
//                     Navigator.pop(dialogContext);
//                   },
//                   child: const Text("Cancel"),
//                 ),
//                 ElevatedButton.icon(
//                   onPressed: _isAddingField
//                       ? null
//                       : () async {
//                     if (!(dialogFormKey.currentState?.validate() ??
//                         false)) {
//                       return;
//                     }
//
//                     final labelName =
//                     _addLabelNameController.text.trim();
//
//                     // Label name and field name same hobe.
//                     final fieldName = labelName;
//
//                     final fieldApiName =
//                     _addFieldApiNameController.text.trim();
//
//                     setState(() {
//                       _isAddingField = true;
//                     });
//
//                     setDialogState(() {});
//
//                     try {
//                       final result = await _putSurveyTypeFieldData(
//                         surveyTypeId:
//                         selectedSurveyType.surveyTypeId,
//                         labelName: labelName,
//                         fieldName: fieldName,
//                         fieldType: fieldTypeValue,
//                         fieldApiName: fieldApiName,
//                         active: activeValue,
//                       );
//
//                       final message =
//                           result["message"]?.toString() ??
//                               "Survey field saved successfully.";
//
//                       if (!mounted) return;
//
//                       dialogIsOpen = false;
//                       Navigator.pop(dialogContext);
//
//                       await _getSurveyTypeFieldList(
//                         surveyTypeId:
//                         selectedSurveyType.surveyTypeId,
//                       );
//
//                       if (!mounted) return;
//
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(
//                           content: Text(message),
//                           backgroundColor: Colors.green,
//                         ),
//                       );
//                     } catch (e, s) {
//                       debugPrint("Add field error: $e");
//                       debugPrint("$s");
//
//                       if (!mounted) return;
//
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(
//                           content: Text("Field add failed: $e"),
//                           backgroundColor: Colors.red,
//                         ),
//                       );
//                     } finally {
//                       if (mounted) {
//                         setState(() {
//                           _isAddingField = false;
//                         });
//                       }
//
//                       if (dialogIsOpen) {
//                         setDialogState(() {});
//                       }
//                     }
//                   },
//                   icon: _isAddingField
//                       ? const SizedBox(
//                     height: 18,
//                     width: 18,
//                     child: CircularProgressIndicator(
//                       strokeWidth: 2,
//                       color: Colors.white,
//                     ),
//                   )
//                       : const Icon(Icons.add),
//                   label: Text(_isAddingField ? "Adding..." : "Add"),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.green,
//                     foregroundColor: Colors.white,
//                   ),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }
//
//   bool _isMarketSurveyType(_SurveyType surveyType) {
//     final name = _normalizeFieldKey(surveyType.surveyTypeName);
//
//     return name.contains("marketsurvey") ||
//         name.contains("marketsurvay") ||
//         name.contains("surveymaster") ||
//         name.contains("opm392");
//   }
//
//   String _normalizeFieldKey(String value) {
//     return value
//         .trim()
//         .toLowerCase()
//         .replaceAll(RegExp(r'[^a-z0-9]'), '');
//   }
//
//   String _fieldSearchText(_SurveyTypeField field) {
//     return _normalizeFieldKey(
//       "${field.labelName} ${field.fieldName} ${field.fieldApiName}",
//     );
//   }
//
//   bool _isSalesZoneField(_SurveyTypeField field) {
//     final labelName = _normalizeFieldKey(field.labelName);
//     final fieldName = _normalizeFieldKey(field.fieldName);
//     final fieldApiName = _normalizeFieldKey(field.fieldApiName);
//
//     return labelName == "zone" ||
//         labelName == "saleszone" ||
//         labelName.contains("saleszone") ||
//         fieldName == "zone" ||
//         fieldName == "saleszone" ||
//         fieldName.contains("saleszone") ||
//         fieldApiName == "zone" ||
//         fieldApiName == "saleszone" ||
//         fieldApiName == "saleszoneid" ||
//         fieldApiName.contains("saleszone");
//   }
//
//   _SurveyTypeField? _findFieldByNames(List<String> names) {
//     final normalizedNames = names.map(_normalizeFieldKey).toList();
//
//     for (final field in _surveyFieldList) {
//       final searchText = _fieldSearchText(field);
//
//       for (final name in normalizedNames) {
//         if (name.isNotEmpty && searchText.contains(name)) {
//           return field;
//         }
//       }
//     }
//
//     return null;
//   }
//
//   String _getTextValueByNames(List<String> names) {
//     final field = _findFieldByNames(names);
//
//     if (field == null) return "";
//
//     if (field.isLov) {
//       final selectedLov = _selectedLovValues[field.fieldKey];
//       return selectedLov?.lovItemName.trim() ?? "";
//     }
//
//     if (field.isLocation) {
//       final locationValue = _locationValues[field.fieldKey];
//       return locationValue?.displayName.trim().isNotEmpty == true
//           ? locationValue!.displayName.trim()
//           : _getController(field).text.trim();
//     }
//
//     return _getController(field).text.trim();
//   }
//
//   _LovItem? _getLovValueByNames(List<String> names) {
//     final field = _findFieldByNames(names);
//
//     if (field == null) return null;
//
//     return _selectedLovValues[field.fieldKey];
//   }
//
//   String _getLovId(_LovItem? lov) {
//     if (lov == null) return "";
//
//     if (lov.lovItemNo.trim().isNotEmpty) {
//       return lov.lovItemNo.trim();
//     }
//
//     return lov.lovId.trim();
//   }
//
//   String _getZoneIdForApi(_LovItem? lov) {
//     if (lov == null) return "";
//
//     // Sales zone er jonno API te ONLY zone_id pathabo.
//     // Example: Z064, Z501.
//     return lov.zoneId.trim();
//   }
//
//   _LocationFieldValue? _getLocationValueByNames(List<String> names) {
//     final field = _findFieldByNames(names);
//
//     if (field == null) return null;
//
//     return _locationValues[field.fieldKey];
//   }
//
//   String _getMarketSurveyUserId() {
//     return loggedUser.userId.toString();
//   }
//
//   Map<String, dynamic> _buildMarketSurveySaveBody() {
//     final locationValue = _getLocationValueByNames([
//       "address",
//       "location",
//       "fullAddress",
//       "full address",
//     ]);
//
//     final inactiveLov = _getLovValueByNames([
//       "inactive",
//       "active",
//       "status",
//     ]);
//
//     final salesZoneLov = _getLovValueByNames([
//       "salesZone",
//       "sales zone",
//       "zone",
//       "salesZoneCode",
//       "sales zone code",
//     ]);
//
//     final marketName = _getTextValueByNames([
//       "marketName",
//       "market name",
//     ]);
//
//     final fullAddress = locationValue?.displayName.trim().isNotEmpty == true
//         ? locationValue!.displayName.trim()
//         : _getTextValueByNames([
//       "fullAddress",
//       "full address",
//       "address",
//       "location",
//     ]);
//
//     final districtName = locationValue?.district.trim().isNotEmpty == true
//         ? locationValue!.district.trim()
//         : _getTextValueByNames([
//       "districtName",
//       "district name",
//       "district",
//     ]);
//
//     final thanaName = locationValue?.thana.trim().isNotEmpty == true
//         ? locationValue!.thana.trim()
//         : _getTextValueByNames([
//       "thanaName",
//       "thana name",
//       "thana",
//     ]);
//
//     final inactive = inactiveLov?.lovItemName.trim().isNotEmpty == true
//         ? inactiveLov!.lovItemName.trim()
//         : _getTextValueByNames([
//       "inactive",
//       "active",
//       "status",
//     ]);
//
//     final inactiveId = _getLovId(inactiveLov).trim().isNotEmpty
//         ? _getLovId(inactiveLov)
//         : inactive;
//
//     final selectedZoneName = salesZoneLov?.lovItemName.trim().isNotEmpty == true
//         ? salesZoneLov!.lovItemName.trim()
//         : _getTextValueByNames([
//       "salesZone",
//       "sales zone",
//       "zone",
//       "salesZoneCode",
//       "sales zone code",
//     ]);
//
//     final selectedZoneId = _getZoneIdForApi(salesZoneLov);
//
//     // SALES_ZONE column e zone name jabe.
//     // SALES_ZONE_ID column e only zone_id jabe.
//     // sales_zone_id / RFLSZ... kono jaygay use hobe na.
//     final salesZone = selectedZoneName;
//     final salesZoneId = selectedZoneId;
//
//     return {
//       "userId": _getMarketSurveyUserId(),
//       "marketName": marketName,
//       "fullAddress": fullAddress,
//       "latitude": locationValue == null ? "" : locationValue.latitude.toString(),
//       "longitude": locationValue == null ? "" : locationValue.longitude.toString(),
//       "districtName": districtName,
//       "thanaName": thanaName,
//       "inactive": inactive,
//       "inactiveId": inactiveId,
//       "salesZone": salesZone,
//       "salesZoneId": salesZoneId,
//     };
//   }
//
//   void _validateMarketSurveyBody(Map<String, dynamic> body) {
//     final requiredFields = <String, String>{
//       "userId": "User ID",
//       "marketName": "Market name",
//       "latitude": "Latitude",
//       "longitude": "Longitude",
//       "inactive": "Inactive",
//       "salesZone": "Sales Zone",
//       "salesZoneId": "Sales Zone ID",
//     };
//
//     for (final entry in requiredFields.entries) {
//       final value = body[entry.key]?.toString().trim() ?? "";
//
//       if (value.isEmpty) {
//         throw Exception("${entry.value} is required.");
//       }
//     }
//   }
//
//   Future<Map<String, dynamic>> _postMarketSurveyData({
//     required Map<String, dynamic> body,
//   }) async {
//     try {
//       debugPrint("========== MARKET SURVEY SAVE POST API START ==========");
//       debugPrint("POST URL: $_marketSurveySaveApiUrl");
//       debugPrint("POST Body: ${jsonEncode(body)}");
//
//       final response = await http
//           .post(
//         Uri.parse(_marketSurveySaveApiUrl),
//         headers: const {
//           "Content-Type": "application/json",
//           "Accept": "application/json",
//         },
//         body: jsonEncode(body),
//       )
//           .timeout(const Duration(seconds: 30));
//
//       debugPrint("Market Survey Save Status Code: ${response.statusCode}");
//       debugPrint("Market Survey Save Response Body: ${response.body}");
//       debugPrint("========== MARKET SURVEY SAVE POST API END ==========");
//
//       if (response.body.trim().isEmpty) {
//         throw Exception("Server returned an empty response.");
//       }
//
//       final decoded = jsonDecode(response.body);
//
//       if (decoded is! Map<String, dynamic>) {
//         throw Exception("Invalid server response format.");
//       }
//
//       final apiStatusCode = decoded["status_code"]?.toString();
//
//       if (response.statusCode != 200 || apiStatusCode != "200") {
//         throw Exception(
//           decoded["error_message"]?.toString() ??
//               decoded["message"]?.toString() ??
//               "Market survey save failed.",
//         );
//       }
//
//       return decoded;
//     } catch (e, s) {
//       debugPrint("Market survey POST error: $e");
//       debugPrint("$s");
//       rethrow;
//     }
//   }
//
//   List<Map<String, dynamic>> _buildDefaultSurveyFieldValues() {
//     return _surveyFieldList.map((field) {
//       final selectedLov = _selectedLovValues[field.fieldKey];
//       final locationValue = _locationValues[field.fieldKey];
//
//       final value = field.isLov
//           ? (selectedLov?.lovItemName.trim() ?? "")
//           : field.isLocation
//           ? (locationValue?.displayText.trim() ??
//           _getController(field).text.trim())
//           : _getController(field).text.trim();
//
//       return {
//         "ID": field.id,
//         "SURVEY_TYPE_ID": field.surveyTypeId,
//         "SEQN_NO": field.sequenceNo,
//         "LABEL_NAME": field.labelName,
//         "FIELD_NAME": field.fieldName,
//         "FIELD_TYPE": field.fieldType,
//         "FIELD_API_NAME": field.fieldApiName,
//         "VALUE": value,
//         if (field.isLocation && locationValue != null) ...{
//           "LATITUDE": locationValue.latitude,
//           "LONGITUDE": locationValue.longitude,
//           "DISTRICT": locationValue.district,
//           "THANA": locationValue.thana,
//           "DISPLAY_NAME": locationValue.displayName,
//         },
//         if (field.isLov) ...{
//           "LOV_ID": selectedLov?.lovId ?? "",
//           "LOV_ITEM_NO": selectedLov?.lovItemNo ?? "",
//           "LOV_ITEM_NAME": selectedLov?.lovItemName ?? "",
//           if ((selectedLov?.zoneId.trim().isNotEmpty ?? false))
//             "ZONE_ID": selectedLov?.zoneId ?? "",
//         },
//       };
//     }).toList();
//   }
//
//   Future<void> _saveMarketSurveyData() async {
//     final body = _buildMarketSurveySaveBody();
//     _validateMarketSurveyBody(body);
//
//     debugPrint("========== MARKET SURVEY SAVE BODY START ==========");
//     debugPrint(const JsonEncoder.withIndent("  ").convert(body));
//     debugPrint("========== MARKET SURVEY SAVE BODY END ==========");
//
//     final result = await _postMarketSurveyData(body: body);
//     final message = result["message"]?.toString() ??
//         "Market share data saved successfully.";
//
//     if (!mounted) return;
//
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: Colors.green,
//       ),
//     );
//   }
//
//   Future<void> _showDefaultSurveyDataDialog(_SurveyType selectedSurveyType) async {
//     final fieldValues = _buildDefaultSurveyFieldValues();
//
//     final body = {
//       "SURVEY_TYPE_ID": selectedSurveyType.surveyTypeId,
//       "SURVEY_TYPE_NAME": selectedSurveyType.surveyTypeName,
//       "FIELD_VALUES": fieldValues,
//     };
//
//     debugPrint("========== SURVEY SAVE BODY START ==========");
//     debugPrint(const JsonEncoder.withIndent("  ").convert(body));
//     debugPrint("========== SURVEY SAVE BODY END ==========");
//
//     await showDialog(
//       context: context,
//       builder: (_) {
//         return AlertDialog(
//           title: const Text("Data Ready"),
//           content: SizedBox(
//             width: double.maxFinite,
//             child: SingleChildScrollView(
//               child: Text(
//                 const JsonEncoder.withIndent("  ").convert(body),
//               ),
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.pop(context);
//               },
//               child: const Text("OK"),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   Future<void> _saveData() async {
//     if (_isSaving) return;
//
//     if (!(_formKey.currentState?.validate() ?? false)) {
//       return;
//     }
//
//     final selectedSurveyType = _getSelectedSurveyType();
//
//     if (selectedSurveyType == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please select survey type."),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     setState(() {
//       _isSaving = true;
//     });
//
//     try {
//       if (!mounted) return;
//
//       FocusScope.of(context).unfocus();
//
//       if (_isMarketSurveyType(selectedSurveyType)) {
//         await _saveMarketSurveyData();
//       } else {
//         await _showDefaultSurveyDataDialog(selectedSurveyType);
//       }
//     } catch (e, s) {
//       debugPrint("Survey save error: $e");
//       debugPrint("$s");
//
//       if (!mounted) return;
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Save failed: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isSaving = false;
//         });
//       }
//     }
//   }
//
//   void _clearDynamicFieldValues() {
//     for (final controller in _dynamicControllers.values) {
//       controller.clear();
//     }
//
//     _selectedLovValues.clear();
//     _locationValues.clear();
//     _loadingLocationFieldKeys.clear();
//
//     FocusScope.of(context).unfocus();
//
//     if (mounted) {
//       setState(() {});
//     }
//   }
//
//   bool get _isPageBusy {
//     return _isLoadingSurveyType ||
//         _isLoadingSurveyField ||
//         _isLoadingSalesZone ||
//         _isSaving ||
//         _isAddingField ||
//         _isAddingLovItem ||
//         _deletingFieldIds.isNotEmpty ||
//         _loadingLocationFieldKeys.isNotEmpty;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       appBar: CommonAppBar(appBartitle: "opm39"+widget.fromName),
//       body: SafeArea(
//         child: Form(
//           key: _formKey,
//           child: RefreshIndicator(
//             onRefresh: _refreshInitialData,
//             child: ListView(
//               padding: const EdgeInsets.all(16),
//               keyboardDismissBehavior:
//               ScrollViewKeyboardDismissBehavior.onDrag,
//               children: [
//                 if (_selectedSurveyTypeId == null) ...[
//                   _buildSurveyTypeDropdown(),
//                   const SizedBox(height: 16),
//                 ],
//                 _buildDynamicFieldSection(),
//                 const SizedBox(height: 16),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: OutlinedButton.icon(
//                         onPressed: (_isPageBusy || _surveyFieldList.isEmpty)
//                             ? null
//                             : _clearDynamicFieldValues,
//                         icon: const Icon(Icons.clear),
//                         label: const Text("Clear"),
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: ElevatedButton.icon(
//                         onPressed: (_isPageBusy ||
//                             _selectedSurveyTypeId == null ||
//                             _surveyFieldList.isEmpty)
//                             ? null
//                             : _saveData,
//                         icon: _isSaving
//                             ? const SizedBox(
//                           height: 18,
//                           width: 18,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             color: Colors.white,
//                           ),
//                         )
//                             : const Icon(Icons.save),
//                         label: Text(_isSaving ? "Saving..." : "Save"),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.green,
//                           foregroundColor: Colors.white,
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
//
//   Widget _buildSurveyTypeDropdown() {
//     if (_isLoadingSurveyType) {
//       return const InputDecorator(
//         decoration: InputDecoration(
//           labelText: "Survey Type",
//           border: OutlineInputBorder(),
//           contentPadding: EdgeInsets.symmetric(
//             horizontal: 12,
//             vertical: 12,
//           ),
//         ),
//         child: Row(
//           children: [
//             SizedBox(
//               height: 20,
//               width: 20,
//               child: CircularProgressIndicator(strokeWidth: 2),
//             ),
//             SizedBox(width: 12),
//             Text("Survey type loading..."),
//           ],
//         ),
//       );
//     }
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         DropdownButtonFormField<String>(
//           value: _selectedSurveyTypeId,
//           isExpanded: true,
//           decoration: const InputDecoration(
//             labelText: "Survey Type",
//             hintText: "Select survey type",
//             border: OutlineInputBorder(),
//             contentPadding: EdgeInsets.symmetric(
//               horizontal: 12,
//               vertical: 12,
//             ),
//           ),
//           items: _surveyTypeList.map((surveyType) {
//             return DropdownMenuItem<String>(
//               value: surveyType.surveyTypeId,
//               child: Text(
//                 surveyType.surveyTypeName,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             );
//           }).toList(),
//           onChanged: _surveyTypeList.isEmpty || _isLoadingSurveyField
//               ? null
//               : (value) async {
//             if (value == null) return;
//
//             setState(() {
//               _selectedSurveyTypeId = value;
//               _surveyFieldError = null;
//               _clearSurveyFields();
//             });
//
//             final selectedSurveyType = _getSelectedSurveyType();
//
//             debugPrint(
//               "Selected Survey Type ID: ${selectedSurveyType?.surveyTypeId}",
//             );
//             debugPrint(
//               "Selected Survey Type Name: ${selectedSurveyType?.surveyTypeName}",
//             );
//
//             await _getSurveyTypeFieldList(surveyTypeId: value);
//           },
//           validator: (value) {
//             if (value == null || value.trim().isEmpty) {
//               return "Survey type is required.";
//             }
//
//             return null;
//           },
//         ),
//         if (_surveyTypeError != null) ...[
//           const SizedBox(height: 6),
//           Text(
//             _surveyTypeError!,
//             style: const TextStyle(
//               color: Colors.red,
//               fontSize: 12,
//             ),
//           ),
//           const SizedBox(height: 8),
//           OutlinedButton.icon(
//             onPressed: _isLoadingSurveyType ? null : _getSurveyTypeList,
//             icon: const Icon(Icons.refresh),
//             label: const Text("Retry"),
//           ),
//         ],
//       ],
//     );
//   }
//
//   Widget _buildDynamicFieldSection() {
//     if (_selectedSurveyTypeId == null) {
//       return const Card(
//         child: Padding(
//           padding: EdgeInsets.all(16),
//           child: Text("Please select a survey type first."),
//         ),
//       );
//     }
//
//     if (_isLoadingSurveyField) {
//       return const Card(
//         child: Padding(
//           padding: EdgeInsets.all(16),
//           child: Row(
//             children: [
//               SizedBox(
//                 height: 22,
//                 width: 22,
//                 child: CircularProgressIndicator(strokeWidth: 2),
//               ),
//               SizedBox(width: 12),
//               Text("Survey fields loading..."),
//             ],
//           ),
//         ),
//       );
//     }
//
//     if (_surveyFieldError != null) {
//       return Card(
//         color: Colors.red.shade50,
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Icon(Icons.error_outline, color: Colors.red.shade700),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Text(
//                   _surveyFieldError!,
//                   style: TextStyle(
//                     color: Colors.red.shade800,
//                     fontSize: 13,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//
//     if (_surveyFieldList.isEmpty) {
//       return Column(
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           const Card(
//             child: Padding(
//               padding: EdgeInsets.all(16),
//               child: Text("No survey fields found for this survey type."),
//             ),
//           ),
//           const SizedBox(height: 12),
//           _buildAddFieldButton(),
//         ],
//       );
//     }
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.stretch,
//       children: [
//         ...List.generate(_surveyFieldList.length, (index) {
//           final field = _surveyFieldList[index];
//
//           return Padding(
//             padding: EdgeInsets.only(
//               bottom: index == _surveyFieldList.length - 1 ? 0 : 12,
//             ),
//             child: _buildDeletableDynamicField(field),
//           );
//         }),
//         const SizedBox(height: 12),
//         _buildAddFieldButton(),
//       ],
//     );
//   }
//
//   Widget _buildAddFieldButton() {
//     return Align(
//       alignment: Alignment.centerRight,
//       child: FloatingActionButton.small(
//         heroTag: "add_survey_field_button",
//         backgroundColor: Colors.green,
//         foregroundColor: Colors.white,
//         onPressed: (_isPageBusy || _selectedSurveyTypeId == null)
//             ? null
//             : _showAddFieldDialog,
//         child: _isAddingField
//             ? const SizedBox(
//           height: 18,
//           width: 18,
//           child: CircularProgressIndicator(
//             strokeWidth: 2,
//             color: Colors.white,
//           ),
//         )
//             : const Icon(Icons.add),
//       ),
//     );
//   }
//
//   Widget _buildDeletableDynamicField(_SurveyTypeField field) {
//     final fieldId = field.id.trim();
//     final isDeleting = fieldId.isNotEmpty && _deletingFieldIds.contains(fieldId);
//
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Expanded(
//           child: _buildDynamicField(field),
//         ),
//         const SizedBox(width: 8),
//         Padding(
//           padding: const EdgeInsets.only(top: 4),
//           child: IconButton(
//             tooltip: "Delete Field",
//             onPressed: (_isPageBusy || fieldId.isEmpty)
//                 ? null
//                 : () => _confirmAndDeleteSurveyField(field),
//             icon: isDeleting
//                 ? const SizedBox(
//               height: 20,
//               width: 20,
//               child: CircularProgressIndicator(strokeWidth: 2),
//             )
//                 : const Icon(Icons.delete_outline),
//             color: Colors.red,
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildDynamicField(_SurveyTypeField field) {
//     if (field.isLocation) {
//       return _buildDynamicLocationField(field);
//     }
//
//     if (field.isLov) {
//       return _buildDynamicLovField(field);
//     }
//
//     return _buildDynamicTextField(field);
//   }
//
//   Widget _buildDynamicLovField(_SurveyTypeField field) {
//     final label = field.labelName.trim().isEmpty
//         ? field.fieldName
//         : field.labelName;
//
//     final isSalesZoneField = _isSalesZoneField(field);
//     final items = isSalesZoneField ? _salesZoneList : field.lovList;
//     final isLoadingItems = isSalesZoneField && _isLoadingSalesZone;
//     final itemLoadError = isSalesZoneField ? _salesZoneError : null;
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.stretch,
//       children: [
//         DropdownButtonFormField<_LovItem>(
//           value: _selectedLovValues[field.fieldKey],
//           isExpanded: true,
//           decoration: InputDecoration(
//             labelText: label,
//             hintText: isLoadingItems
//                 ? "$label loading..."
//                 : itemLoadError != null
//                 ? "$label load failed"
//                 : items.isEmpty
//                 ? "No $label found"
//                 : "Select $label",
//             border: const OutlineInputBorder(),
//             contentPadding: const EdgeInsets.symmetric(
//               horizontal: 12,
//               vertical: 12,
//             ),
//             suffixIcon: isLoadingItems
//                 ? const Padding(
//               padding: EdgeInsets.all(14),
//               child: SizedBox(
//                 height: 18,
//                 width: 18,
//                 child: CircularProgressIndicator(strokeWidth: 2),
//               ),
//             )
//                 : null,
//           ),
//           items: items.map((lov) {
//             return DropdownMenuItem<_LovItem>(
//               value: lov,
//               child: Text(
//                 isSalesZoneField && lov.zoneId.trim().isNotEmpty
//                     ? "${lov.lovItemName} (${lov.zoneId})"
//                     : lov.lovItemName,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             );
//           }).toList(),
//           onChanged: (_isPageBusy || items.isEmpty || itemLoadError != null)
//               ? null
//               : (value) {
//             if (value == null) return;
//
//             setState(() {
//               _selectedLovValues[field.fieldKey] = value;
//             });
//
//             debugPrint(
//               "Selected LOV => Field: ${field.fieldName}, "
//                   "API: ${field.fieldApiName}, "
//                   "LOV_ID: ${value.lovId}, "
//                   "LOV_ITEM_NO: ${value.lovItemNo}, "
//                   "LOV_ITEM_NAME: ${value.lovItemName}, "
//                   "ZONE_ID: ${value.zoneId}",
//             );
//           },
//           validator: (value) {
//             if (value == null) {
//               return "$label is required.";
//             }
//
//             return null;
//           },
//         ),
//         if (itemLoadError != null) ...[
//           const SizedBox(height: 6),
//           Text(
//             itemLoadError,
//             style: const TextStyle(
//               color: Colors.red,
//               fontSize: 12,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Align(
//             alignment: Alignment.centerRight,
//             child: OutlinedButton.icon(
//               onPressed: _isLoadingSalesZone ? null : _getSalesZoneList,
//               icon: const Icon(Icons.refresh),
//               label: Text("Reload $label"),
//             ),
//           ),
//         ],
//         if (!isSalesZoneField) ...[
//           const SizedBox(height: 8),
//           Align(
//             alignment: Alignment.centerRight,
//             child: OutlinedButton.icon(
//               onPressed: (_isPageBusy || field.fieldApiName.trim().isEmpty)
//                   ? null
//                   : () => _showAddLovItemDialog(field),
//               icon: _isAddingLovItem
//                   ? const SizedBox(
//                 height: 16,
//                 width: 16,
//                 child: CircularProgressIndicator(strokeWidth: 2),
//               )
//                   : const Icon(Icons.add),
//               label: Text(_isAddingLovItem ? "Adding LOV..." : "Add LOV Item"),
//             ),
//           ),
//         ],
//       ],
//     );
//   }
//
//   Widget _buildDynamicLocationField(_SurveyTypeField field) {
//     final controller = _getController(field);
//     final isLoadingLocation =
//     _loadingLocationFieldKeys.contains(field.fieldKey);
//
//     final label = field.labelName.trim().isEmpty
//         ? field.fieldName
//         : field.labelName;
//
//     return TextFormField(
//       controller: controller,
//       readOnly: true,
//       maxLines: 5,
//       minLines: 3,
//       textInputAction: TextInputAction.next,
//       decoration: InputDecoration(
//         labelText: label,
//         hintText: "Tap location icon to get current location",
//         border: const OutlineInputBorder(),
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 12,
//           vertical: 12,
//         ),
//         suffixIcon: isLoadingLocation
//             ? const Padding(
//           padding: EdgeInsets.all(14),
//           child: SizedBox(
//             height: 18,
//             width: 18,
//             child: CircularProgressIndicator(strokeWidth: 2),
//           ),
//         )
//             : IconButton(
//           tooltip: "Get Location",
//           icon: const Icon(Icons.my_location),
//           onPressed: _isPageBusy
//               ? null
//               : () {
//             FocusScope.of(context).unfocus();
//             _fillCurrentLocation(field);
//           },
//         ),
//       ),
//       validator: (value) {
//         final text = value?.trim() ?? "";
//
//         if (text.isEmpty) {
//           return "$label is required. Please tap location icon.";
//         }
//
//         return null;
//       },
//     );
//   }
//
//   Widget _buildDynamicTextField(_SurveyTypeField field) {
//     final controller = _getController(field);
//
//     final label = field.labelName.trim().isEmpty
//         ? field.fieldName
//         : field.labelName;
//
//     return TextFormField(
//       controller: controller,
//       keyboardType: field.isNumber ? TextInputType.number : TextInputType.text,
//       textInputAction: TextInputAction.next,
//       decoration: InputDecoration(
//         labelText: label,
//         hintText: "Enter $label",
//         border: const OutlineInputBorder(),
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 12,
//           vertical: 12,
//         ),
//       ),
//       validator: (value) {
//         final text = value?.trim() ?? "";
//
//         if (text.isEmpty) {
//           return "$label is required.";
//         }
//
//         return null;
//       },
//     );
//   }
// }
//
// class _SurveyType {
//   final String surveyTypeId;
//   final String surveyTypeName;
//   final String surveyTypeDescription;
//   final String active;
//
//   const _SurveyType({
//     required this.surveyTypeId,
//     required this.surveyTypeName,
//     required this.surveyTypeDescription,
//     required this.active,
//   });
//
//   int get surveyTypeIdAsNumber {
//     return int.tryParse(surveyTypeId) ?? 0;
//   }
//
//   factory _SurveyType.fromJson(Map<String, dynamic> json) {
//     return _SurveyType(
//       surveyTypeId: json["SURVEY_TYPE_ID"]?.toString() ??
//           json["survey_type_id"]?.toString() ??
//           "",
//       surveyTypeName: json["SURVEY_TYPE_NAME"]?.toString() ??
//           json["survey_type_name"]?.toString() ??
//           "",
//       surveyTypeDescription:
//       json["SURVEY_TYPE_DESCRIPTION"]?.toString() ??
//           json["survey_type_description"]?.toString() ??
//           "",
//       active: json["ACTIVE"]?.toString() ??
//           json["active"]?.toString() ??
//           "",
//     );
//   }
// }
//
// class _SurveyTypeField {
//   final String id;
//   final String surveyTypeId;
//   final int sequenceNo;
//   final String labelName;
//   final String fieldName;
//   final String fieldType;
//   final String fieldApiName;
//   final String active;
//   final List<_LovItem> lovList;
//
//   const _SurveyTypeField({
//     required this.id,
//     required this.surveyTypeId,
//     required this.sequenceNo,
//     required this.labelName,
//     required this.fieldName,
//     required this.fieldType,
//     required this.fieldApiName,
//     required this.active,
//     required this.lovList,
//   });
//
//   bool get isLov {
//     return fieldType.trim().toLowerCase() == "lov";
//   }
//
//   bool get isLocation {
//     return fieldType.trim().toLowerCase() == "location";
//   }
//
//   bool get isNumber {
//     return fieldType.trim().toLowerCase() == "number";
//   }
//
//   String get fieldKey {
//     if (id.trim().isNotEmpty) {
//       return id;
//     }
//
//     if (fieldName.trim().isNotEmpty) {
//       return fieldName;
//     }
//
//     return sequenceNo.toString();
//   }
//
//   factory _SurveyTypeField.fromJson(Map<String, dynamic> json) {
//     final seqnNoText = json["SEQN_NO"]?.toString() ??
//         json["seqn_no"]?.toString() ??
//         "0";
//
//     final rawLovList = json["lov_list"] ?? json["LOV_LIST"];
//
//     final lovList = rawLovList is List
//         ? rawLovList
//         .where((item) => item is Map)
//         .map((item) {
//       return _LovItem.fromJson(
//         Map<String, dynamic>.from(item as Map),
//       );
//     })
//         .where((item) => item.lovItemName.trim().isNotEmpty)
//         .toList()
//         : <_LovItem>[];
//
//     return _SurveyTypeField(
//       id: json["ID"]?.toString() ??
//           json["id"]?.toString() ??
//           "",
//       surveyTypeId: json["SURVEY_TYPE_ID"]?.toString() ??
//           json["survey_type_id"]?.toString() ??
//           "",
//       sequenceNo: int.tryParse(seqnNoText) ?? 0,
//       labelName: json["LABEL_NAME"]?.toString() ??
//           json["label_name"]?.toString() ??
//           "",
//       fieldName: json["FIELD_NAME"]?.toString() ??
//           json["field_name"]?.toString() ??
//           "",
//       fieldType: json["FIELD_TYPE"]?.toString() ??
//           json["field_type"]?.toString() ??
//           "text",
//       fieldApiName: json["FIELD_API_NAME"]?.toString() ??
//           json["field_api_name"]?.toString() ??
//           "",
//       active: json["ACTIVE"]?.toString() ??
//           json["active"]?.toString() ??
//           "",
//       lovList: lovList,
//     );
//   }
// }
//
// class _LocationFieldValue {
//   final double latitude;
//   final double longitude;
//   final String district;
//   final String thana;
//   final String displayName;
//
//   const _LocationFieldValue({
//     required this.latitude,
//     required this.longitude,
//     required this.district,
//     required this.thana,
//     required this.displayName,
//   });
//
//   String get displayText {
//     final districtText = district.trim().isEmpty ? "N/A" : district.trim();
//     final thanaText = thana.trim().isEmpty ? "N/A" : thana.trim();
//
//     return "Lat: ${latitude.toStringAsFixed(7)}\n"
//         "Long: ${longitude.toStringAsFixed(7)}\n"
//         "District: $districtText\n"
//         "Thana: $thanaText";
//   }
// }
//
// class _LovItem {
//   final String lovId;
//   final String fieldApiName;
//   final String lovItemNo;
//   final String lovItemName;
//   final String active;
//   final String zoneId;
//
//   const _LovItem({
//     required this.lovId,
//     required this.fieldApiName,
//     required this.lovItemNo,
//     required this.lovItemName,
//     required this.active,
//     this.zoneId = "",
//   });
//
//   factory _LovItem.fromJson(Map<String, dynamic> json) {
//     return _LovItem(
//       lovId: json["LOV_ID"]?.toString() ??
//           json["lov_id"]?.toString() ??
//           "",
//       fieldApiName: json["FIELD_API_NAME"]?.toString() ??
//           json["field_api_name"]?.toString() ??
//           "",
//       lovItemNo: json["LOV_ITEM_NO"]?.toString() ??
//           json["lov_item_no"]?.toString() ??
//           "",
//       lovItemName: json["LOV_ITEM_NAME"]?.toString() ??
//           json["lov_item_name"]?.toString() ??
//           "",
//       active: json["ACTIVE"]?.toString() ??
//           json["active"]?.toString() ??
//           "",
//     );
//   }
//
//   factory _LovItem.fromSalesZoneJson(Map<String, dynamic> json) {
//     final salesZoneName = json["sales_zone"]?.toString() ??
//         json["SALES_ZONE"]?.toString() ??
//         "";
//
//     final zoneId = json["zone_id"]?.toString() ??
//         json["ZONE_ID"]?.toString() ??
//         "";
//
//     return _LovItem(
//       // Sales Zone API er old sales id use kora hobe na.
//       // LOV ID and LOV Item No hishebe ONLY zone_id rakha holo.
//       lovId: zoneId,
//       fieldApiName: "zone",
//       lovItemNo: zoneId,
//       lovItemName: salesZoneName,
//       zoneId: zoneId,
//       active: json["hidden_re_do"]?.toString() ??
//           json["HIDDEN_RE_DO"]?.toString() ??
//           "",
//     );
//   }
//
//   @override
//   bool operator ==(Object other) {
//     if (identical(this, other)) return true;
//
//     return other is _LovItem &&
//         other.lovId == lovId &&
//         other.fieldApiName == fieldApiName &&
//         other.lovItemNo == lovItemNo &&
//         other.lovItemName == lovItemName &&
//         other.zoneId == zoneId;
//   }
//
//   @override
//   int get hashCode {
//     return Object.hash(
//       lovId,
//       fieldApiName,
//       lovItemNo,
//       lovItemName,
//       zoneId,
//     );
//   }
// }



import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:location/location.dart' as loc;

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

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

  late final UserInfoModel loggedUser;

  static const String _userRoleApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/user-role";

  static const String _surveyTypeApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/survay-type";

  static const String _surveyTypeFieldApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/survay-type";

  static const String _lovItemPutApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/get-category";

  static const String _marketSurveySaveApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/get-category";

  static const String _salesZoneApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/market-size/zone";

  static const String _nominatimReverseApiUrl =
      "https://nominatim.openstreetmap.org/reverse";

  final List<_SurveyType> _surveyTypeList = [];
  final List<_SurveyTypeField> _surveyFieldList = [];
  final List<_LovItem> _salesZoneList = [];

  final Map<String, TextEditingController> _dynamicControllers = {};
  final Map<String, _LovItem> _selectedLovValues = {};
  final Map<String, _LocationFieldValue> _locationValues = {};
  final Set<String> _loadingLocationFieldKeys = {};
  final Set<String> _deletingFieldIds = {};

  final TextEditingController _addLabelNameController =
  TextEditingController();

  final TextEditingController _addFieldApiNameController =
  TextEditingController();

  final TextEditingController _addLovItemNameController =
  TextEditingController();

  String? _selectedSurveyTypeId;

  String? _roleCode;
  String? _roleError;

  bool _isLoadingUserRole = false;
  bool _isLoadingSurveyType = false;
  bool _isLoadingSurveyField = false;
  bool _isLoadingSalesZone = false;
  bool _isSaving = false;
  bool _isAddingField = false;
  bool _isAddingLovItem = false;

  String? _surveyTypeError;
  String? _surveyFieldError;
  String? _salesZoneError;

  String get _loggedUserId => loggedUser.userId.toString().trim();

  String get _normalizedRole => (_roleCode ?? "").trim().toUpperCase();

  bool get _isAdmin => _normalizedRole == "ADMIN";

  bool get _isUser => _normalizedRole == "USER";

  bool get _hasValidRole => _isAdmin || _isUser;

  bool _ensureAdminPermission() {
    if (_isAdmin) return true;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Only admin can add/delete fields or add dropdown items.",
        ),
        backgroundColor: Colors.red,
      ),
    );

    return false;
  }

  void _assertAdminPermission() {
    if (!_isAdmin) {
      throw StateError(
        "Only admin can add/delete fields or add dropdown items.",
      );
    }
  }

  @override
  void initState() {
    super.initState();

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshInitialData();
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
    _locationValues.clear();
    _loadingLocationFieldKeys.clear();
    _deletingFieldIds.clear();
    _disposeDynamicControllers();
  }

  Future<void> _refreshInitialData() async {
    await _getUserRole();

    if (!mounted || !_hasValidRole) return;

    await Future.wait([
      _getSurveyTypeList(),
      _getSalesZoneList(),
    ]);
  }

  Future<void> _getUserRole() async {
    if (_isLoadingUserRole) return;

    // LoggedUserInfoCubit থেকে actual logged-in user ID নেওয়া হচ্ছে।
    final String userId = loggedUser.userId.toString().trim();

    debugPrint("Logged User ID from Cubit: $userId");

    if (userId.isEmpty || userId.toLowerCase() == "null") {
      if (!mounted) return;

      setState(() {
        _roleCode = null;
        _roleError = "Logged user ID not found.";
        _isLoadingUserRole = false;
      });

      return;
    }

    setState(() {
      _isLoadingUserRole = true;
      _roleError = null;
      _roleCode = null;
    });

    final uri = Uri.parse(_userRoleApiUrl).replace(
      queryParameters: {
        "P_USER_ID": userId,
      },
    );

    try {
      debugPrint("========== USER ROLE GET API START ==========");
      debugPrint("GET URL: $uri");
      debugPrint("USER ID FROM CUBIT: $userId");

      final response = await http
          .get(
        uri,
        headers: const {
          "Accept": "application/json",
        },
      )
          .timeout(const Duration(seconds: 30));

      debugPrint("User Role Status Code: ${response.statusCode}");
      debugPrint("User Role Response Body: ${response.body}");
      debugPrint("========== USER ROLE GET API END ==========");

      if (response.body.trim().isEmpty) {
        throw Exception("User role API returned empty response.");
      }

      final rawDecoded = jsonDecode(response.body);

      if (rawDecoded is! Map<String, dynamic>) {
        throw Exception("Invalid user role API response format.");
      }

      final decoded = rawDecoded;

      final apiStatusCode =
          decoded["status_code"]?.toString().trim() ?? "";

      if (response.statusCode != 200 || apiStatusCode != "200") {
        throw Exception(
          decoded["error_message"]?.toString() ??
              decoded["message"]?.toString() ??
              "User role load failed.",
        );
      }

      final roleCode =
          decoded["role_code"]?.toString().trim().toUpperCase() ??
              decoded["ROLE_CODE"]?.toString().trim().toUpperCase() ??
              "";

      if (roleCode != "ADMIN" && roleCode != "USER") {
        throw Exception(
          "Invalid role received from API: $roleCode",
        );
      }

      if (!mounted) return;

      setState(() {
        _roleCode = roleCode;
        _roleError = null;
        _isLoadingUserRole = false;
      });

      debugPrint("Logged User ID: $userId");
      debugPrint("Logged User Role: $_roleCode");
    } catch (e, s) {
      debugPrint("User role API error: $e");
      debugPrint("$s");

      if (!mounted) return;

      setState(() {
        _roleCode = null;
        _roleError = "User role load failed: $e";
        _isLoadingUserRole = false;
      });
    }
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

  Future<void> _getSalesZoneList() async {
    if (_isLoadingSalesZone) return;

    setState(() {
      _isLoadingSalesZone = true;
      _salesZoneError = null;
      _salesZoneList.clear();
    });

    try {
      debugPrint("========== SALES ZONE GET API START ==========");
      debugPrint("GET URL: $_salesZoneApiUrl");

      final response = await http
          .get(
        Uri.parse(_salesZoneApiUrl),
        headers: const {
          "Accept": "application/json",
        },
      )
          .timeout(const Duration(seconds: 30));

      debugPrint("Sales Zone Status Code: ${response.statusCode}");
      debugPrint("Sales Zone Response Body: ${response.body}");
      debugPrint("========== SALES ZONE GET API END ==========");

      if (response.statusCode != 200) {
        throw Exception(
          "Sales zone API failed. Status: ${response.statusCode}",
        );
      }

      if (response.body.trim().isEmpty) {
        throw Exception("Sales zone API returned empty response.");
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid sales zone API response format.");
      }

      final apiStatusCode = decoded["status_code"]?.toString();

      if (apiStatusCode != "200") {
        throw Exception(
          decoded["error_message"]?.toString() ??
              decoded["message"]?.toString() ??
              "Sales zone load failed.",
        );
      }

      final rawList = decoded["sales_zone_list"];

      if (rawList is! List) {
        throw Exception("sales_zone_list not found in API response.");
      }

      final uniqueZones = <String, _LovItem>{};

      for (final item in rawList) {
        if (item is! Map) continue;

        final zone = _LovItem.fromSalesZoneJson(
          Map<String, dynamic>.from(item),
        );

        // Sales Zone API theke ONLY zone_id use hobe.
        if (zone.zoneId.trim().isEmpty ||
            zone.lovItemName.trim().isEmpty) {
          continue;
        }

        uniqueZones[zone.zoneId.trim()] = zone;
      }

      final zones = uniqueZones.values.toList()
        ..sort(
              (a, b) => a.lovItemName
              .trim()
              .toLowerCase()
              .compareTo(b.lovItemName.trim().toLowerCase()),
        );

      if (!mounted) return;

      setState(() {
        _salesZoneList
          ..clear()
          ..addAll(zones);

        _isLoadingSalesZone = false;
      });

      debugPrint("Loaded Sales Zone Count: ${_salesZoneList.length}");
    } catch (e, s) {
      debugPrint("Sales zone API error: $e");
      debugPrint("$s");

      if (!mounted) return;

      setState(() {
        _isLoadingSalesZone = false;
        _salesZoneError = "Sales zone load failed: $e";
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
      "USER_ID": _loggedUserId,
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
    _assertAdminPermission();

    final body = {
      "USER_ID": _loggedUserId,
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

  Future<Map<String, dynamic>> _deleteSurveyTypeFieldData({
    required String fieldId,
  }) async {
    _assertAdminPermission();

    final trimmedFieldId = fieldId.trim();

    if (trimmedFieldId.isEmpty) {
      throw Exception("Field ID is required for delete.");
    }

    final uri = Uri.parse(_surveyTypeFieldApiUrl).replace(
      queryParameters: {
        "p_id": trimmedFieldId,
        "p_user_id": _loggedUserId,
      },
    );

    try {
      debugPrint("========== SURVEY TYPE FIELD DELETE API START ==========");
      debugPrint("DELETE URL: $uri");

      final response = await http
          .delete(
        uri,
        headers: const {
          "Accept": "application/json",
        },
      )
          .timeout(const Duration(seconds: 30));

      debugPrint("DELETE Status Code: ${response.statusCode}");
      debugPrint("DELETE Response Body: ${response.body}");
      debugPrint("========== SURVEY TYPE FIELD DELETE API END ==========");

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
              "Survey field delete failed.",
        );
      }

      return decoded;
    } catch (e, s) {
      debugPrint("Survey field DELETE error: $e");
      debugPrint("$s");
      rethrow;
    }
  }

  Future<void> _confirmAndDeleteSurveyField(_SurveyTypeField field) async {
    if (!_ensureAdminPermission()) return;

    final fieldId = field.id.trim();

    if (fieldId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Field ID not found. Delete not possible."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_deletingFieldIds.contains(fieldId)) return;

    final selectedSurveyType = _getSelectedSurveyType();
    final surveyTypeId = selectedSurveyType?.surveyTypeId.trim().isNotEmpty == true
        ? selectedSurveyType!.surveyTypeId.trim()
        : field.surveyTypeId.trim();

    final label = field.labelName.trim().isEmpty
        ? field.fieldName.trim()
        : field.labelName.trim();

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Delete Field"),
          content: Text(
            "Are you sure you want to delete '$label'?\n\n"
                "This field will be removed from this survey form.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text("Cancel"),
            ),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(dialogContext, true),
              icon: const Icon(Icons.delete_outline),
              label: const Text("Delete"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    setState(() {
      _deletingFieldIds.add(fieldId);
    });

    try {
      final result = await _deleteSurveyTypeFieldData(fieldId: fieldId);
      final message = result["message"]?.toString() ??
          "Survey field deleted successfully.";

      if (!mounted) return;

      if (surveyTypeId.isNotEmpty) {
        await _getSurveyTypeFieldList(surveyTypeId: surveyTypeId);
      } else {
        setState(() {
          _surveyFieldList.removeWhere((item) => item.id.trim() == fieldId);
          final controller = _dynamicControllers.remove(field.fieldKey);
          controller?.dispose();
          _selectedLovValues.remove(field.fieldKey);
          _locationValues.remove(field.fieldKey);
          _loadingLocationFieldKeys.remove(field.fieldKey);
        });
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e, s) {
      debugPrint("Delete field error: $e");
      debugPrint("$s");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Field delete failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _deletingFieldIds.remove(fieldId);
        });
      }
    }
  }

  Future<Map<String, dynamic>> _putLovItemData({
    required String fieldApiName,
    required String lovItemName,
    String active = "Y",
  }) async {
    _assertAdminPermission();

    final body = {
      "USER_ID": _loggedUserId,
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
    if (!_ensureAdminPermission()) return;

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

  String _firstNonEmpty(List<dynamic> values) {
    for (final value in values) {
      final text = value?.toString().trim() ?? "";

      if (text.isNotEmpty) {
        return text;
      }
    }

    return "";
  }

  Future<loc.Location?> _getReadyLocationService() async {
    final location = loc.Location();

    await location.changeSettings(
      accuracy: loc.LocationAccuracy.high,
      interval: 1000,
      distanceFilter: 0,
    );

    var serviceEnabled = await location.serviceEnabled();

    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();

      if (!serviceEnabled) {
        if (!mounted) return null;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Please turn on phone location/GPS first."),
            backgroundColor: Colors.red,
          ),
        );

        return null;
      }
    }

    var permissionGranted = await location.hasPermission();

    if (permissionGranted == loc.PermissionStatus.denied) {
      permissionGranted = await location.requestPermission();
    }

    if (permissionGranted == loc.PermissionStatus.denied) {
      if (!mounted) return null;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Location permission denied."),
          backgroundColor: Colors.red,
        ),
      );

      return null;
    }

    if (permissionGranted == loc.PermissionStatus.deniedForever) {
      if (!mounted) return null;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Location permission permanently denied. Please enable it from app settings.",
          ),
          backgroundColor: Colors.red,
        ),
      );

      return null;
    }

    return location;
  }

  Future<Map<String, String>> _getReverseLocationAddress({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.parse(_nominatimReverseApiUrl).replace(
      queryParameters: {
        "format": "jsonv2",
        "lat": latitude.toString(),
        "lon": longitude.toString(),
        "zoom": "18",
        "addressdetails": "1",
        "accept-language": "en",
      },
    );

    debugPrint("========== LOCATION REVERSE API START ==========");
    debugPrint("GET URL: $uri");

    final response = await http.get(
      uri,
      headers: const {
        "Accept": "application/json",
        "User-Agent": "pran_rfl_erp_flutter_app/1.0",
      },
    ).timeout(const Duration(seconds: 20));

    debugPrint("Location Reverse Status Code: ${response.statusCode}");
    debugPrint("LOCATION FULL JSON => ${response.body}");
    debugPrint("========== LOCATION REVERSE API END ==========");

    if (response.statusCode != 200) {
      throw Exception(
        "Location address load failed. Status: ${response.statusCode}",
      );
    }

    if (response.body.trim().isEmpty) {
      throw Exception("Location address API returned empty response.");
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception("Invalid location address response format.");
    }

    final rawAddress = decoded["address"];
    final address = rawAddress is Map
        ? Map<String, dynamic>.from(rawAddress)
        : <String, dynamic>{};

    final district = _firstNonEmpty([
      address["state_district"],
      address["district"],
      address["county"],
      address["city"],
      address["state"],
    ]);

    final thana = _firstNonEmpty([
      address["city_district"],
      address["borough"],
      address["suburb"],
      address["town"],
      address["municipality"],
      address["city"],
      address["county"],
    ]);

    return {
      "district": district,
      "thana": thana,
      "display_name": decoded["display_name"]?.toString() ?? "",
    };
  }

  Future<void> _fillCurrentLocation(_SurveyTypeField field) async {
    final fieldKey = field.fieldKey;

    if (_loadingLocationFieldKeys.contains(fieldKey)) return;

    setState(() {
      _loadingLocationFieldKeys.add(fieldKey);
    });

    try {
      final location = await _getReadyLocationService();

      if (location == null) return;

      final locationData = await location.getLocation().timeout(
        const Duration(seconds: 20),
      );

      final latitude = locationData.latitude;
      final longitude = locationData.longitude;

      if (latitude == null || longitude == null) {
        throw Exception("Location latitude/longitude not found.");
      }

      final address = await _getReverseLocationAddress(
        latitude: latitude,
        longitude: longitude,
      );

      final locationValue = _LocationFieldValue(
        latitude: latitude,
        longitude: longitude,
        district: address["district"] ?? "",
        thana: address["thana"] ?? "",
        displayName: address["display_name"] ?? "",
      );

      _locationValues[fieldKey] = locationValue;
      _getController(field).text = locationValue.displayText;

      if (!mounted) return;

      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Location loaded successfully."),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e, s) {
      debugPrint("Location load error: $e");
      debugPrint("$s");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Location load failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loadingLocationFieldKeys.remove(fieldKey);
        });
      }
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

  Future<void> _showAddFieldDialog() async {
    if (!_ensureAdminPermission()) return;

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
                          DropdownMenuItem(
                            value: "location",
                            child: Text("location"),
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

  bool _isMarketSurveyType(_SurveyType surveyType) {
    final name = _normalizeFieldKey(surveyType.surveyTypeName);

    return name.contains("marketsurvey") ||
        name.contains("marketsurvay") ||
        name.contains("surveymaster") ||
        name.contains("opm392");
  }

  String _normalizeFieldKey(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
  }

  String _fieldSearchText(_SurveyTypeField field) {
    return _normalizeFieldKey(
      "${field.labelName} ${field.fieldName} ${field.fieldApiName}",
    );
  }

  bool _isSalesZoneField(_SurveyTypeField field) {
    final labelName = _normalizeFieldKey(field.labelName);
    final fieldName = _normalizeFieldKey(field.fieldName);
    final fieldApiName = _normalizeFieldKey(field.fieldApiName);

    return labelName == "zone" ||
        labelName == "saleszone" ||
        labelName.contains("saleszone") ||
        fieldName == "zone" ||
        fieldName == "saleszone" ||
        fieldName.contains("saleszone") ||
        fieldApiName == "zone" ||
        fieldApiName == "saleszone" ||
        fieldApiName == "saleszoneid" ||
        fieldApiName.contains("saleszone");
  }

  _SurveyTypeField? _findFieldByNames(List<String> names) {
    final normalizedNames = names.map(_normalizeFieldKey).toList();

    for (final field in _surveyFieldList) {
      final searchText = _fieldSearchText(field);

      for (final name in normalizedNames) {
        if (name.isNotEmpty && searchText.contains(name)) {
          return field;
        }
      }
    }

    return null;
  }

  String _getTextValueByNames(List<String> names) {
    final field = _findFieldByNames(names);

    if (field == null) return "";

    if (field.isLov) {
      final selectedLov = _selectedLovValues[field.fieldKey];
      return selectedLov?.lovItemName.trim() ?? "";
    }

    if (field.isLocation) {
      final locationValue = _locationValues[field.fieldKey];
      return locationValue?.displayName.trim().isNotEmpty == true
          ? locationValue!.displayName.trim()
          : _getController(field).text.trim();
    }

    return _getController(field).text.trim();
  }

  _LovItem? _getLovValueByNames(List<String> names) {
    final field = _findFieldByNames(names);

    if (field == null) return null;

    return _selectedLovValues[field.fieldKey];
  }

  String _getLovId(_LovItem? lov) {
    if (lov == null) return "";

    if (lov.lovItemNo.trim().isNotEmpty) {
      return lov.lovItemNo.trim();
    }

    return lov.lovId.trim();
  }

  String _getZoneIdForApi(_LovItem? lov) {
    if (lov == null) return "";

    // Sales zone er jonno API te ONLY zone_id pathabo.
    // Example: Z064, Z501.
    return lov.zoneId.trim();
  }

  _LocationFieldValue? _getLocationValueByNames(List<String> names) {
    final field = _findFieldByNames(names);

    if (field == null) return null;

    return _locationValues[field.fieldKey];
  }

  String _getMarketSurveyUserId() {
    return loggedUser.userId.toString();
  }

  Map<String, dynamic> _buildMarketSurveySaveBody() {
    final locationValue = _getLocationValueByNames([
      "address",
      "location",
      "fullAddress",
      "full address",
    ]);

    final inactiveLov = _getLovValueByNames([
      "inactive",
      "active",
      "status",
    ]);

    final salesZoneLov = _getLovValueByNames([
      "salesZone",
      "sales zone",
      "zone",
      "salesZoneCode",
      "sales zone code",
    ]);

    final marketName = _getTextValueByNames([
      "marketName",
      "market name",
    ]);

    final fullAddress = locationValue?.displayName.trim().isNotEmpty == true
        ? locationValue!.displayName.trim()
        : _getTextValueByNames([
      "fullAddress",
      "full address",
      "address",
      "location",
    ]);

    final districtName = locationValue?.district.trim().isNotEmpty == true
        ? locationValue!.district.trim()
        : _getTextValueByNames([
      "districtName",
      "district name",
      "district",
    ]);

    final thanaName = locationValue?.thana.trim().isNotEmpty == true
        ? locationValue!.thana.trim()
        : _getTextValueByNames([
      "thanaName",
      "thana name",
      "thana",
    ]);

    final inactive = inactiveLov?.lovItemName.trim().isNotEmpty == true
        ? inactiveLov!.lovItemName.trim()
        : _getTextValueByNames([
      "inactive",
      "active",
      "status",
    ]);

    final inactiveId = _getLovId(inactiveLov).trim().isNotEmpty
        ? _getLovId(inactiveLov)
        : inactive;

    final selectedZoneName = salesZoneLov?.lovItemName.trim().isNotEmpty == true
        ? salesZoneLov!.lovItemName.trim()
        : _getTextValueByNames([
      "salesZone",
      "sales zone",
      "zone",
      "salesZoneCode",
      "sales zone code",
    ]);

    final selectedZoneId = _getZoneIdForApi(salesZoneLov);

    // SALES_ZONE column e zone name jabe.
    // SALES_ZONE_ID column e only zone_id jabe.
    // sales_zone_id / RFLSZ... kono jaygay use hobe na.
    final salesZone = selectedZoneName;
    final salesZoneId = selectedZoneId;

    return {
      "userId": _getMarketSurveyUserId(),
      "marketName": marketName,
      "fullAddress": fullAddress,
      "latitude": locationValue == null ? "" : locationValue.latitude.toString(),
      "longitude": locationValue == null ? "" : locationValue.longitude.toString(),
      "districtName": districtName,
      "thanaName": thanaName,
      "inactive": inactive,
      "inactiveId": inactiveId,
      "salesZone": salesZone,
      "salesZoneId": salesZoneId,
    };
  }

  void _validateMarketSurveyBody(Map<String, dynamic> body) {
    final requiredFields = <String, String>{
      "userId": "User ID",
      "marketName": "Market name",
      "latitude": "Latitude",
      "longitude": "Longitude",
      "inactive": "Inactive",
      "salesZone": "Sales Zone",
      "salesZoneId": "Sales Zone ID",
    };

    for (final entry in requiredFields.entries) {
      final value = body[entry.key]?.toString().trim() ?? "";

      if (value.isEmpty) {
        throw Exception("${entry.value} is required.");
      }
    }
  }

  Future<Map<String, dynamic>> _postMarketSurveyData({
    required Map<String, dynamic> body,
  }) async {
    try {
      debugPrint("========== MARKET SURVEY SAVE POST API START ==========");
      debugPrint("POST URL: $_marketSurveySaveApiUrl");
      debugPrint("LOGGED USER ID: $_loggedUserId");
      debugPrint("LOGGED USER ROLE: $_normalizedRole");
      debugPrint(
        "POST Body:\n${const JsonEncoder.withIndent("  ").convert(body)}",
      );

      final response = await http
          .post(
        Uri.parse(_marketSurveySaveApiUrl),
        headers: const {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(body),
      )
          .timeout(const Duration(seconds: 30));

      debugPrint("Market Survey Save HTTP Status: ${response.statusCode}");
      debugPrint("Market Survey Save Response: ${response.body}");
      debugPrint("========== MARKET SURVEY SAVE POST API END ==========");

      if (response.body.trim().isEmpty) {
        throw Exception("Server returned an empty response.");
      }

      final dynamic rawDecoded = jsonDecode(response.body);

      if (rawDecoded is! Map) {
        throw Exception("Invalid market survey save response format.");
      }

      final decoded = Map<String, dynamic>.from(rawDecoded);
      final apiStatusCode =
          decoded["status_code"]?.toString().trim() ?? "";

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          apiStatusCode != "200") {
        throw Exception(
          decoded["error_message"]?.toString() ??
              decoded["message"]?.toString() ??
              "Market survey save failed.",
        );
      }

      /*
       * Survey insert PL/SQL success response-e generated `id` return kore.
       * Sudhu status_code = 200 holei save success dhora hobe na.
       * Wrong POST handler hit korle onno API-o 200 dite pare.
       */
      final insertedId = decoded["id"]?.toString().trim() ?? "";

      if (insertedId.isEmpty ||
          insertedId.toLowerCase() == "null" ||
          insertedId == "0") {
        throw Exception(
          "API returned status 200 but no inserted survey ID was returned. "
              "Check that POST $_marketSurveySaveApiUrl is mapped to the "
              "OPM392_SURVEY_MASTER insert handler.",
        );
      }

      debugPrint("CONFIRMED INSERTED SURVEY ID: $insertedId");

      return decoded;
    } catch (e, s) {
      debugPrint("Market survey POST error: $e");
      debugPrint("$s");
      rethrow;
    }
  }

  List<Map<String, dynamic>> _buildDefaultSurveyFieldValues() {
    return _surveyFieldList.map((field) {
      final selectedLov = _selectedLovValues[field.fieldKey];
      final locationValue = _locationValues[field.fieldKey];

      final value = field.isLov
          ? (selectedLov?.lovItemName.trim() ?? "")
          : field.isLocation
          ? (locationValue?.displayText.trim() ??
          _getController(field).text.trim())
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
        if (field.isLocation && locationValue != null) ...{
          "LATITUDE": locationValue.latitude,
          "LONGITUDE": locationValue.longitude,
          "DISTRICT": locationValue.district,
          "THANA": locationValue.thana,
          "DISPLAY_NAME": locationValue.displayName,
        },
        if (field.isLov) ...{
          "LOV_ID": selectedLov?.lovId ?? "",
          "LOV_ITEM_NO": selectedLov?.lovItemNo ?? "",
          "LOV_ITEM_NAME": selectedLov?.lovItemName ?? "",
          if ((selectedLov?.zoneId.trim().isNotEmpty ?? false))
            "ZONE_ID": selectedLov?.zoneId ?? "",
        },
      };
    }).toList();
  }

  Future<void> _saveMarketSurveyData() async {
    if (!_hasValidRole) {
      throw StateError(
        "Only an active ADMIN or USER can save survey data.",
      );
    }

    final body = _buildMarketSurveySaveBody();

    // LoggedUserInfoCubit-er user ID save body-te force kore deya hocche.
    body["userId"] = _loggedUserId;

    _validateMarketSurveyBody(body);

    debugPrint("========== MARKET SURVEY SAVE BODY START ==========");
    debugPrint(const JsonEncoder.withIndent("  ").convert(body));
    debugPrint("========== MARKET SURVEY SAVE BODY END ==========");

    final result = await _postMarketSurveyData(body: body);

    final insertedId = result["id"]?.toString().trim() ?? "";
    final message = result["message"]?.toString().trim().isNotEmpty == true
        ? result["message"].toString().trim()
        : "Survey data saved successfully.";

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("$message ID: $insertedId"),
        backgroundColor: Colors.green,
      ),
    );

    _clearDynamicFieldValues();
  }

  Future<void> _showDefaultSurveyDataDialog(_SurveyType selectedSurveyType) async {
    final fieldValues = _buildDefaultSurveyFieldValues();

    final body = {
      "SURVEY_TYPE_ID": selectedSurveyType.surveyTypeId,
      "SURVEY_TYPE_NAME": selectedSurveyType.surveyTypeName,
      "FIELD_VALUES": fieldValues,
    };

    debugPrint("========== SURVEY SAVE BODY START ==========");
    debugPrint(const JsonEncoder.withIndent("  ").convert(body));
    debugPrint("========== SURVEY SAVE BODY END ==========");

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
  }

  Future<void> _saveData() async {
    if (_isSaving) return;

    if (!_hasValidRole) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Only an active ADMIN or USER can save survey data.",
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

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

    setState(() {
      _isSaving = true;
    });

    try {
      if (!mounted) return;

      FocusScope.of(context).unfocus();

      /*
       * Ei page OPM392 Survey Master-er jonno.
       * Age survey type name match na korle `_showDefaultSurveyDataDialog()`
       * open hoto, kintu kono save API call hoto na.
       *
       * Ekhon ADMIN ebong USER duijoner jonnoi actual insert API call hobe.
       */
      await _saveMarketSurveyData();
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
    _locationValues.clear();
    _loadingLocationFieldKeys.clear();

    FocusScope.of(context).unfocus();

    if (mounted) {
      setState(() {});
    }
  }

  bool get _isPageBusy {
    return _isLoadingUserRole ||
        _isLoadingSurveyType ||
        _isLoadingSurveyField ||
        _isLoadingSalesZone ||
        _isSaving ||
        _isAddingField ||
        _isAddingLovItem ||
        _deletingFieldIds.isNotEmpty ||
        _loadingLocationFieldKeys.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: "opm39${widget.fromName}"),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshInitialData,
          child: ListView(
            padding: const EdgeInsets.all(16),
            keyboardDismissBehavior:
            ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              _buildRoleStatusCard(),
              const SizedBox(height: 16),
              if (_hasValidRole)
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_selectedSurveyTypeId == null) ...[
                        _buildSurveyTypeDropdown(),
                        const SizedBox(height: 16),
                      ],
                      _buildDynamicFieldSection(),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed:
                              (_isPageBusy || _surveyFieldList.isEmpty)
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
                )
              else if (!_isLoadingUserRole)
                Card(
                  color: Colors.red.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      _roleError ??
                          "No valid ADMIN or USER role found for this account.",
                      style: TextStyle(
                        color: Colors.red.shade800,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleStatusCard() {
    if (_isLoadingUserRole) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(14),
          child: Row(
            children: [
              SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 12),
              Expanded(child: Text("User permission loading...")),
            ],
          ),
        ),
      );
    }

    if (_roleError != null || !_hasValidRole) {
      return Card(
        color: Colors.red.shade50,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lock_outline, color: Colors.red.shade700),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _roleError ?? "No valid role found.",
                      style: TextStyle(
                        color: Colors.red.shade800,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _isLoadingUserRole ? null : _refreshInitialData,
                icon: const Icon(Icons.refresh),
                label: const Text("Retry Permission"),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      color: _isAdmin ? Colors.green.shade50 : Colors.blue.shade50,
      child: ListTile(
        leading: Icon(
          _isAdmin ? Icons.admin_panel_settings : Icons.person_outline,
          color: _isAdmin ? Colors.green.shade700 : Colors.blue.shade700,
        ),
        title: Text("Role: $_normalizedRole"),
        subtitle: Text(
          _isAdmin
              ? "You can enter/save data and manage fields/dropdown items."
              : "You can only enter and save survey data.",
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
            child: _buildDeletableDynamicField(field),
          );
        }),
        const SizedBox(height: 12),
        _buildAddFieldButton(),
      ],
    );
  }

  Widget _buildAddFieldButton() {
    if (!_isAdmin) {
      return const SizedBox.shrink();
    }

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

  Widget _buildDeletableDynamicField(_SurveyTypeField field) {
    if (!_isAdmin) {
      return _buildDynamicField(field);
    }

    final fieldId = field.id.trim();
    final isDeleting =
        fieldId.isNotEmpty && _deletingFieldIds.contains(fieldId);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _buildDynamicField(field),
        ),
        const SizedBox(width: 8),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: IconButton(
            tooltip: "Delete Field",
            onPressed: (_isPageBusy || fieldId.isEmpty)
                ? null
                : () => _confirmAndDeleteSurveyField(field),
            icon: isDeleting
                ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Icon(Icons.delete_outline),
            color: Colors.red,
          ),
        ),
      ],
    );
  }

  Widget _buildDynamicField(_SurveyTypeField field) {
    if (field.isLocation) {
      return _buildDynamicLocationField(field);
    }

    if (field.isLov) {
      return _buildDynamicLovField(field);
    }

    return _buildDynamicTextField(field);
  }

  Widget _buildDynamicLovField(_SurveyTypeField field) {
    final label = field.labelName.trim().isEmpty
        ? field.fieldName
        : field.labelName;

    final isSalesZoneField = _isSalesZoneField(field);
    final items = isSalesZoneField ? _salesZoneList : field.lovList;
    final isLoadingItems = isSalesZoneField && _isLoadingSalesZone;
    final itemLoadError = isSalesZoneField ? _salesZoneError : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<_LovItem>(
          value: _selectedLovValues[field.fieldKey],
          isExpanded: true,
          decoration: InputDecoration(
            labelText: label,
            hintText: isLoadingItems
                ? "$label loading..."
                : itemLoadError != null
                ? "$label load failed"
                : items.isEmpty
                ? "No $label found"
                : "Select $label",
            border: const OutlineInputBorder(),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            suffixIcon: isLoadingItems
                ? const Padding(
              padding: EdgeInsets.all(14),
              child: SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
                : null,
          ),
          items: items.map((lov) {
            return DropdownMenuItem<_LovItem>(
              value: lov,
              child: Text(
                isSalesZoneField && lov.zoneId.trim().isNotEmpty
                    ? "${lov.lovItemName} (${lov.zoneId})"
                    : lov.lovItemName,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (_isPageBusy || items.isEmpty || itemLoadError != null)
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
                  "LOV_ITEM_NAME: ${value.lovItemName}, "
                  "ZONE_ID: ${value.zoneId}",
            );
          },
          validator: (value) {
            if (value == null) {
              return "$label is required.";
            }

            return null;
          },
        ),
        if (itemLoadError != null) ...[
          const SizedBox(height: 6),
          Text(
            itemLoadError,
            style: const TextStyle(
              color: Colors.red,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: _isLoadingSalesZone ? null : _getSalesZoneList,
              icon: const Icon(Icons.refresh),
              label: Text("Reload $label"),
            ),
          ),
        ],
        if (_isAdmin && !isSalesZoneField) ...[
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
      ],
    );
  }

  Widget _buildDynamicLocationField(_SurveyTypeField field) {
    final controller = _getController(field);
    final isLoadingLocation =
    _loadingLocationFieldKeys.contains(field.fieldKey);

    final label = field.labelName.trim().isEmpty
        ? field.fieldName
        : field.labelName;

    return TextFormField(
      controller: controller,
      readOnly: true,
      maxLines: 5,
      minLines: 3,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        hintText: "Tap location icon to get current location",
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        suffixIcon: isLoadingLocation
            ? const Padding(
          padding: EdgeInsets.all(14),
          child: SizedBox(
            height: 18,
            width: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        )
            : IconButton(
          tooltip: "Get Location",
          icon: const Icon(Icons.my_location),
          onPressed: _isPageBusy
              ? null
              : () {
            FocusScope.of(context).unfocus();
            _fillCurrentLocation(field);
          },
        ),
      ),
      validator: (value) {
        final text = value?.trim() ?? "";

        if (text.isEmpty) {
          return "$label is required. Please tap location icon.";
        }

        return null;
      },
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

  bool get isLocation {
    return fieldType.trim().toLowerCase() == "location";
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

class _LocationFieldValue {
  final double latitude;
  final double longitude;
  final String district;
  final String thana;
  final String displayName;

  const _LocationFieldValue({
    required this.latitude,
    required this.longitude,
    required this.district,
    required this.thana,
    required this.displayName,
  });

  String get displayText {
    final districtText = district.trim().isEmpty ? "N/A" : district.trim();
    final thanaText = thana.trim().isEmpty ? "N/A" : thana.trim();

    return "Lat: ${latitude.toStringAsFixed(7)}\n"
        "Long: ${longitude.toStringAsFixed(7)}\n"
        "District: $districtText\n"
        "Thana: $thanaText";
  }
}

class _LovItem {
  final String lovId;
  final String fieldApiName;
  final String lovItemNo;
  final String lovItemName;
  final String active;
  final String zoneId;

  const _LovItem({
    required this.lovId,
    required this.fieldApiName,
    required this.lovItemNo,
    required this.lovItemName,
    required this.active,
    this.zoneId = "",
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

  factory _LovItem.fromSalesZoneJson(Map<String, dynamic> json) {
    final salesZoneName = json["sales_zone"]?.toString() ??
        json["SALES_ZONE"]?.toString() ??
        "";

    final zoneId = json["zone_id"]?.toString() ??
        json["ZONE_ID"]?.toString() ??
        "";

    return _LovItem(
      // Sales Zone API er old sales id use kora hobe na.
      // LOV ID and LOV Item No hishebe ONLY zone_id rakha holo.
      lovId: zoneId,
      fieldApiName: "zone",
      lovItemNo: zoneId,
      lovItemName: salesZoneName,
      zoneId: zoneId,
      active: json["hidden_re_do"]?.toString() ??
          json["HIDDEN_RE_DO"]?.toString() ??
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
        other.lovItemName == lovItemName &&
        other.zoneId == zoneId;
  }

  @override
  int get hashCode {
    return Object.hash(
      lovId,
      fieldApiName,
      lovItemNo,
      lovItemName,
      zoneId,
    );
  }
}









