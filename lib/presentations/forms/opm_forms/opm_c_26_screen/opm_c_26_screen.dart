


import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
import 'package:pran_rfl_erp/core/extentions/extentions.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/app_modal.dart';

import 'model/sample_entry.dart';
import 'widget/add_customer_dialog.dart';
import 'widget/add_package_dialog.dart';
import 'widget/history_section.dart';
import 'widget/mini_date_picker.dart';
import 'widget/multiple_image_picker.dart';
import 'widget/opm_c26_pdf_service.dart';
import 'widget/sample_detail_sheet.dart';
import 'widget/section_card.dart';
import 'widget/success_mini_sheet.dart';
import 'widget/tap_image_picker.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

class OpmC26Screen extends StatelessWidget {
  const OpmC26Screen({super.key, required this.fromName});
  static const String routeName = "OPM-C-26-SCREEN";
  static const String routePath = "/OPM-C-26-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return OpmC26ScreenBody(fromName: fromName);
  }
}

/// ------------------------------
/// ✅ Local History Model
/// ------------------------------
enum SampleStatus { draft, complete }

/// ------------------------------
/// ✅ Department Model from API
/// ------------------------------
class JobDept {
  final int sl;
  final String deptCode;
  final String deptName;
  final String subDept;
  final String subDeptName;
  final String deptHeadId;
  final String deptHeadName;
  final String accountManagerId;
  final String accountManagerName;
  final String active;
  final String opLeaderId;
  final String opMemberId;
  final String opLeaderName;
  final String opMemberName;

  const JobDept({
    required this.sl,
    required this.deptCode,
    required this.deptName,
    required this.subDept,
    required this.subDeptName,
    required this.deptHeadId,
    required this.deptHeadName,
    required this.accountManagerId,
    required this.accountManagerName,
    required this.active,
    required this.opLeaderId,
    required this.opMemberId,
    required this.opLeaderName,
    required this.opMemberName,
  });

  factory JobDept.fromJson(Map<String, dynamic> json) {
    return JobDept(
      sl: int.tryParse((json["SL"] ?? "").toString()) ?? 0,
      deptCode: (json["DEPT_CODE"] ?? "").toString().trim(),
      deptName: (json["DEPT_NAME"] ?? "").toString().trim(),
      subDept: (json["SUB_DEPT"] ?? "").toString().trim(),
      subDeptName: (json["SUB_DEPT_NAME"] ?? "").toString().trim(),
      deptHeadId: (json["DEPT_HEAD_ID"] ?? "").toString().trim(),
      deptHeadName: (json["DEPT_HEAD_NAME"] ?? "").toString().trim(),
      accountManagerId: (json["ACCOUNT_MANAGER_ID"] ?? "").toString().trim(),
      accountManagerName:
      (json["ACCOUNT_MANAGER_NAME"] ?? "").toString().trim(),
      active: (json["ACTIVE"] ?? "").toString().trim(),
      opLeaderId: (json["OP_LEADER_ID"] ?? "").toString().trim(),
      opMemberId: (json["OP_MEMBER_ID"] ?? "").toString().trim(),
      opLeaderName: (json["OP_LEADER_NAME"] ?? "").toString().trim(),
      opMemberName: (json["OP_MEMBER_NAME"] ?? "").toString().trim(),
    );
  }

  bool get isActive => active.toUpperCase() == "Y";

  String get departmentText {
    final sub = subDeptName.trim();
    if (sub.isNotEmpty && sub.toLowerCase() != "default") return sub;

    final dept = deptName.trim();
    if (dept.isNotEmpty) return dept;

    return deptCode.trim();
  }

  String get dropdownText {
    final code = deptCode.trim();
    final sub = subDeptName.trim();
    final dept = deptName.trim();

    if (code.isNotEmpty && sub.isNotEmpty && sub.toLowerCase() != "default") {
      return "$code - $sub";
    }
    if (code.isNotEmpty && dept.isNotEmpty) {
      return "$code - $dept";
    }
    if (sub.isNotEmpty) return sub;
    if (dept.isNotEmpty) return dept;
    return code;
  }

  @override
  String toString() => dropdownText;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is JobDept &&
        other.sl == sl &&
        other.deptCode == deptCode &&
        other.subDept == subDept;
  }

  @override
  int get hashCode => Object.hash(sl, deptCode, subDept);
}

class OpmC26ScreenBody extends StatefulWidget {
  const OpmC26ScreenBody({super.key, required this.fromName});
  final String fromName;

  @override
  State<OpmC26ScreenBody> createState() => _OpmC26ScreenBodyState();
}

// class _OpmC26ScreenBodyState extends State<OpmC26ScreenBody> {
//   static const int _orgIdFallback = 101;
//   // static const int _userId = 506618;
//
//   static const String _hdrUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/opm/batch/smplColHdrSave";
//   static const String _dtlUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/opm/batch/smplColHdrDtlSave";
//
//   static const String _customerApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/Sample_Customer/create_scustomer";
//
//   static const Map<String, String> _headers = {
//     "Content-Type": "application/json",
//     "Accept": "application/json",
//   };
//
//   late GlobalKey<FormState> _formKey;
//   final GlobalKey<FormFieldState<List<String>>> _packagingFieldKey =
//   GlobalKey<FormFieldState<List<String>>>();
//
//   // Controllers
//   late TextEditingController _receivedDateCtrl;
//   late TextEditingController _sampleLocationCtrl;
//
//   late TextEditingController _skuCtrl;
//   late TextEditingController _deptCtrl;
//   late TextEditingController _nameCtrl;
//   late TextEditingController _qtyCtrl;
//
//   late TextEditingController _weightCtrl;
//   String? _selectedLength;
//   String? _selectedWidth;
//   String? _selectedHeight;
//
//   final List<String> _dimensionValueList =
//   List.generate(200, (index) => (index + 1).toString());
//
//   late List<String> _lengthItems;
//   late List<String> _widthItems;
//   late List<String> _heightItems;
//
//   late TextEditingController _remarksCtrl;
//
//   // ✅ Retailer dropdown (API)
//   List<String> _retailerItems = ["Other"];
//   bool _loadingCustomers = false;
//   String? _selectedRetailer;
//   late TextEditingController _retailerOtherCtrl;
//
//   // ✅ Department dropdown (API)
//   List<JobDept> _departmentItems = [];
//   bool _loadingDepartments = false;
//   JobDept? _selectedDepartment;
//
//   // Weight unit / Dimension unit
//   final List<String> _weightUnits = const ["gm", "lbs", "oz"];
//   String? _selectedWeightUnit;
//
//   final List<String> _dimensionUnits = const ["Inch", "cm"];
//   String? _selectedDimensionUnit;
//
//   // ✅ Packaging options (multi-select) - from API (packtp_data)
//   List<String> _packagingOptions = ["Other"];
//   final List<String> _selectedPackagings = [];
//
//   bool _hasPackagingLabel = false;
//
//   bool _hasTrackingMark = false;
//   XFile? _trackingMarkImage;
//
//   final ImagePicker _picker = ImagePicker();
//   final List<XFile> _productImages = [];
//   XFile? _packagingImage;
//
//   final List<SampleEntry> _history = [];
//
//   bool _submitting = false;
//
//   bool get _isLoadingMasterData => _loadingCustomers || _loadingDepartments;
//
//   void _showError(String msg) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       CustomSnackBar.errorSnackber(message: msg),
//     );
//   }
//
//   @override
//   void initState() {
//     super.initState();
//
//     _formKey = GlobalKey<FormState>();
//
//     _receivedDateCtrl = TextEditingController();
//     _sampleLocationCtrl = TextEditingController();
//
//     _skuCtrl = TextEditingController();
//     _deptCtrl = TextEditingController();
//     _nameCtrl = TextEditingController();
//     _qtyCtrl = TextEditingController();
//
//     _weightCtrl = TextEditingController();
//
//     _remarksCtrl = TextEditingController();
//
//     _retailerOtherCtrl = TextEditingController();
//
//     _lengthItems = List<String>.from(_dimensionValueList);
//     _widthItems = List<String>.from(_dimensionValueList);
//     _heightItems = List<String>.from(_dimensionValueList);
//
//     _receivedDateCtrl.text = DateTime.now().toFormatedString("dd MMM yyyy");
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _fetchCustomers();
//       _fetchDepartments();
//     });
//   }
//
//   @override
//   void dispose() {
//     _receivedDateCtrl.dispose();
//     _sampleLocationCtrl.dispose();
//
//     _skuCtrl.dispose();
//     _deptCtrl.dispose();
//     _nameCtrl.dispose();
//     _qtyCtrl.dispose();
//
//     _weightCtrl.dispose();
//
//     _remarksCtrl.dispose();
//     _retailerOtherCtrl.dispose();
//
//     super.dispose();
//   }
//
//   DateTime _parseReceivedDate(String text) {
//     final t = text.trim();
//     if (t.isEmpty) return DateTime.now();
//
//     try {
//       return DateFormat("dd MMM yyyy").parseStrict(t);
//     } catch (_) {}
//
//     try {
//       return DateFormat("dd/MM/yyyy").parseStrict(t);
//     } catch (_) {}
//
//     try {
//       return DateTime.parse(t);
//     } catch (_) {}
//
//     return DateTime.now();
//   }
//
//   Map<String, dynamic> _safeJson(String body) {
//     try {
//       final decoded = jsonDecode(body);
//       if (decoded is Map<String, dynamic>) return decoded;
//       return {"data": decoded};
//     } catch (_) {
//       return {"raw": body};
//     }
//   }
//
//   String _fileNameOrEmpty(XFile? f) {
//     if (f == null) return "";
//     if (f.name.isNotEmpty) return f.name;
//     final p = f.path.replaceAll("\\", "/");
//     return p.split("/").last;
//   }
//
//   String _cleanCustomerName(dynamic v) {
//     var s = (v ?? "").toString().trim();
//     if (s.isEmpty) return "";
//
//     try {
//       final decoded = jsonDecode(s);
//       if (decoded is String) s = decoded.trim();
//     } catch (_) {}
//
//     if (s.length >= 2 && s.startsWith('"') && s.endsWith('"')) {
//       s = s.substring(1, s.length - 1).trim();
//     }
//     return s.trim();
//   }
//
//   String _cleanPackTypeName(dynamic v) {
//     var s = (v ?? "").toString().trim();
//     if (s.isEmpty) return "";
//
//     try {
//       final decoded = jsonDecode(s);
//       if (decoded is String) s = decoded.trim();
//     } catch (_) {}
//
//     if (s.length >= 2 && s.startsWith('"') && s.endsWith('"')) {
//       s = s.substring(1, s.length - 1).trim();
//     }
//     return s.trim();
//   }
//
//   Future<void> _fetchCustomers() async {
//     if (_loadingCustomers) return;
//     setState(() => _loadingCustomers = true);
//
//     try {
//       final res = await http.get(
//         Uri.parse(_customerApiUrl),
//         headers: const {"Accept": "application/json"},
//       );
//
//       final j = _safeJson(res.body);
//
//       if (res.statusCode != 200) {
//         throw Exception(
//           "Master data failed (${res.statusCode}): ${j["message"] ?? j["raw"] ?? res.body}",
//         );
//       }
//
//       final List custData =
//       (j["cust_data"] is List) ? (j["cust_data"] as List) : [];
//
//       custData.sort((a, b) {
//         final sa =
//             int.tryParse((a is Map ? a["SL"] : null)?.toString() ?? "") ?? 0;
//         final sb =
//             int.tryParse((b is Map ? b["SL"] : null)?.toString() ?? "") ?? 0;
//         return sa.compareTo(sb);
//       });
//
//       final custSeen = <String>{};
//       final custNames = <String>[];
//
//       for (final row in custData) {
//         if (row is Map) {
//           final name = _cleanCustomerName(row["CUSTOMER_NAME"]);
//           if (name.isEmpty) continue;
//
//           final key = name.toLowerCase();
//           if (custSeen.add(key)) custNames.add(name);
//         }
//       }
//
//       final List packData =
//       (j["packtp_data"] is List) ? (j["packtp_data"] as List) : [];
//
//       packData.sort((a, b) {
//         final sa =
//             int.tryParse((a is Map ? a["SL"] : null)?.toString() ?? "") ?? 0;
//         final sb =
//             int.tryParse((b is Map ? b["SL"] : null)?.toString() ?? "") ?? 0;
//         return sa.compareTo(sb);
//       });
//
//       final packSeen = <String>{};
//       final packNames = <String>[];
//
//       for (final row in packData) {
//         if (row is Map) {
//           final name = _cleanPackTypeName(row["PACK_TYPE_NAME"]);
//           if (name.isEmpty) continue;
//
//           final key = name.toLowerCase();
//           if (packSeen.add(key)) packNames.add(name);
//         }
//       }
//
//       if (!packNames.any((e) => e.toLowerCase() == "other")) {
//         packNames.add("Other");
//       }
//
//       setState(() {
//         _retailerItems = [...custNames, "Other"];
//         _packagingOptions = packNames.isEmpty ? ["Other"] : packNames;
//
//         if (_selectedRetailer != null &&
//             !_retailerItems.contains(_selectedRetailer)) {
//           _selectedRetailer = null;
//         }
//
//         _selectedPackagings.removeWhere((p) => !_packagingOptions.contains(p));
//       });
//
//       _packagingFieldKey.currentState
//           ?.didChange(List<String>.from(_selectedPackagings));
//     } catch (e) {
//       _showError(e.toString().replaceAll("Exception: ", ""));
//       setState(() {
//         _retailerItems = ["Other"];
//         _packagingOptions = ["Other"];
//         _selectedPackagings.clear();
//       });
//       _packagingFieldKey.currentState?.didChange(const []);
//     } finally {
//       if (mounted) setState(() => _loadingCustomers = false);
//     }
//   }
//
//   Future<void> _fetchDepartments() async {
//     if (_loadingDepartments) return;
//     setState(() => _loadingDepartments = true);
//
//     try {
//       final res = await http.get(
//         Uri.parse(_dtlUrl),
//         headers: const {"Accept": "application/json"},
//       );
//
//       final j = _safeJson(res.body);
//
//       if (res.statusCode != 200) {
//         throw Exception(
//           "Department load failed (${res.statusCode}): ${j["message"] ?? j["raw"] ?? res.body}",
//         );
//       }
//
//       final sc = (j["status_code"] ?? j["STATUS_CODE"])?.toString();
//       if (sc != null && sc != "200") {
//         throw Exception(j["message"]?.toString() ?? "Department load failed");
//       }
//
//       final List rawList =
//       (j["job_dept"] is List) ? (j["job_dept"] as List) : [];
//
//       final items = rawList
//           .where((e) => e is Map)
//           .map((e) => JobDept.fromJson(Map<String, dynamic>.from(e as Map)))
//           .where((e) => e.isActive)
//           .toList();
//
//       items.sort((a, b) => a.sl.compareTo(b.sl));
//
//       setState(() {
//         _departmentItems = items;
//
//         if (_selectedDepartment != null &&
//             !_departmentItems.contains(_selectedDepartment)) {
//           _selectedDepartment = null;
//           _deptCtrl.clear();
//         }
//       });
//     } catch (e) {
//       _showError(e.toString().replaceAll("Exception: ", ""));
//       if (mounted) {
//         setState(() {
//           _departmentItems = [];
//           _selectedDepartment = null;
//           _deptCtrl.clear();
//         });
//       }
//     } finally {
//       if (mounted) setState(() => _loadingDepartments = false);
//     }
//   }
//
//   Future<Map<String, dynamic>> _createCustomerApi({
//     required String name,
//     required String email,
//     required String contact,
//     required String address,
//   }) async {
//     final req = http.MultipartRequest("POST", Uri.parse(_customerApiUrl));
//     req.headers["Accept"] = "application/json";
//
//     req.fields['P_VAR_1'] = name.trim();
//     req.fields['P_VAR_2'] = email.trim().isEmpty ? '' : email.trim();
//     req.fields['P_VAR_3'] = contact.trim();
//     req.fields['P_VAR_4'] = address.trim();
//     req.fields['P_VAR_TYPE'] = 'CUST_ADD';
//
//     final streamed = await req.send();
//     final body = await streamed.stream.bytesToString();
//
//     final j = _safeJson(body);
//
//     if (streamed.statusCode != 200) {
//       throw Exception(
//         "Customer create failed (${streamed.statusCode}): ${j["message"] ?? j["raw"] ?? body}",
//       );
//     }
//
//     final sc = (j["status_code"] ?? j["STATUS_CODE"])?.toString();
//     if (sc != null && sc != "200") {
//       throw Exception(j["message"]?.toString() ?? "Customer create failed");
//     }
//
//     return j;
//   }
//
//   Future<Map<String, dynamic>> _createPackageApi({
//     required String packName,
//     required String remarks,
//   }) async {
//     final req = http.MultipartRequest("POST", Uri.parse(_customerApiUrl));
//     req.headers["Accept"] = "application/json";
//
//     req.fields['P_VAR_1'] = packName.trim();
//     req.fields['P_VAR_2'] = remarks.trim().isEmpty ? '' : remarks.trim();
//     req.fields['P_VAR_TYPE'] = 'PACKTP_ADD';
//
//     final streamed = await req.send();
//     final body = await streamed.stream.bytesToString();
//
//     final j = _safeJson(body);
//
//     if (streamed.statusCode != 200) {
//       throw Exception(
//         "Packaging create failed (${streamed.statusCode}): ${j["message"] ?? j["raw"] ?? body}",
//       );
//     }
//
//     final sc = (j["status_code"] ?? j["STATUS_CODE"])?.toString();
//     if (sc != null && sc != "200") {
//       throw Exception(j["message"]?.toString() ?? "Packaging create failed");
//     }
//
//     return j;
//   }
//
//   Future<void> _openAddCustomerDialog() async {
//     await showDialog(
//       context: context,
//       barrierDismissible: true,
//       builder: (_) => AddCustomerDialog(
//         initialName: "",
//         onSubmit: (name, email, contact, address) async {
//           final createdName = name.trim();
//           await _createCustomerApi(
//             name: createdName,
//             email: email,
//             contact: contact,
//             address: address,
//           );
//
//           await _fetchCustomers();
//
//           if (!mounted) return;
//           if (_retailerItems.contains(createdName)) {
//             setState(() => _selectedRetailer = createdName);
//           }
//         },
//         showError: _showError,
//       ),
//     );
//   }
//
//   Future<void> _openAddPackagingDialog() async {
//     await showDialog(
//       context: context,
//       barrierDismissible: true,
//       builder: (_) => AddPackageDialog(
//         initialName: "",
//         onSubmit: (packName, remarks) async {
//           final created = packName.trim();
//           await _createPackageApi(packName: created, remarks: remarks);
//
//           await _fetchCustomers();
//
//           if (!mounted) return;
//           setState(() {
//             _selectedPackagings.remove("Other");
//             if (created.isNotEmpty &&
//                 _packagingOptions.contains(created) &&
//                 !_selectedPackagings.contains(created)) {
//               _selectedPackagings.add(created);
//             }
//           });
//
//           _packagingFieldKey.currentState
//               ?.didChange(List<String>.from(_selectedPackagings));
//         },
//         showError: _showError,
//       ),
//     );
//   }
//
//   Future<void> _pickProductImages() async {
//     try {
//       final files = await _picker.pickMultiImage();
//       if (files.isNotEmpty) setState(() => _productImages.addAll(files));
//     } catch (e) {
//       _showError("Image pick failed: $e");
//     }
//   }
//
//   Future<void> _pickPackagingImage() async {
//     try {
//       final x = await _picker.pickImage(source: ImageSource.gallery);
//       if (x != null) setState(() => _packagingImage = x);
//     } catch (e) {
//       _showError("Packaging image pick failed: $e");
//     }
//   }
//
//   Future<void> _pickTrackingMarkImage() async {
//     try {
//       final x = await _picker.pickImage(source: ImageSource.gallery);
//       if (x != null) setState(() => _trackingMarkImage = x);
//     } catch (e) {
//       _showError("Tracking mark image pick failed: $e");
//     }
//   }
//
//   Future<void> _pickReceivedDate() async {
//     final picked = await showDatePicker(
//       context: context,
//       firstDate: DateTime.now().subtract(const Duration(days: 365)),
//       lastDate: DateTime.now().add(const Duration(days: 365)),
//       initialDate: DateTime.now(),
//     );
//
//     if (picked != null && mounted) {
//       setState(() {
//         _receivedDateCtrl.text = picked.toFormatedString("dd MMM yyyy");
//       });
//     }
//   }
//
//   Future<String?> _showManualDimensionDialog({
//     required String title,
//     String initialValue = "",
//   }) async {
//     final controller = TextEditingController(text: initialValue);
//
//     final result = await showDialog<String>(
//       context: context,
//       builder: (dialogContext) {
//         return AlertDialog(
//           title: Text(title),
//           content: TextField(
//             controller: controller,
//             keyboardType: const TextInputType.numberWithOptions(decimal: true),
//             inputFormatters: [
//               FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,3}$')),
//             ],
//             decoration: const InputDecoration(
//               hintText: "Enter value",
//               border: OutlineInputBorder(),
//             ),
//             autofocus: true,
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(dialogContext),
//               child: const Text("Cancel"),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 final value = controller.text.trim();
//                 if (value.isEmpty) {
//                   _showError("Please enter a value");
//                   return;
//                 }
//
//                 final n = num.tryParse(value);
//                 if (n == null || n <= 0) {
//                   _showError("Enter a valid positive number");
//                   return;
//                 }
//
//                 Navigator.pop(dialogContext, value);
//               },
//               child: const Text("Enter",style: TextStyle(color: Colors.white),),
//             ),
//           ],
//         );
//       },
//     );
//
//     return result;
//   }
//
//   void _addManualValueToList(List<String> list, String value) {
//     final cleaned = value.trim();
//     if (cleaned.isEmpty) return;
//
//     if (!list.contains(cleaned)) {
//       list.add(cleaned);
//       list.sort((a, b) {
//         final na = num.tryParse(a);
//         final nb = num.tryParse(b);
//         if (na != null && nb != null) {
//           return na.compareTo(nb);
//         }
//         return a.compareTo(b);
//       });
//     }
//   }
//
//   Future<String?> _openDimensionPicker({
//     required String title,
//     required List<String> items,
//     String? selectedValue,
//   }) async {
//     final searchCtrl = TextEditingController();
//     List<String> filtered = List<String>.from(items);
//
//     return await showModalBottomSheet<String>(
//       context: context,
//       isScrollControlled: true,
//       builder: (sheetContext) {
//         return StatefulBuilder(
//           builder: (context, setModalState) {
//             void doFilter(String q) {
//               final text = q.trim().toLowerCase();
//               setModalState(() {
//                 if (text.isEmpty) {
//                   filtered = List<String>.from(items);
//                 } else {
//                   filtered = items
//                       .where((e) => e.toLowerCase().contains(text))
//                       .toList();
//                 }
//               });
//             }
//
//             return SafeArea(
//               child: Padding(
//                 padding: EdgeInsets.only(
//                   bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
//                 ),
//                 child: SizedBox(
//                   height: MediaQuery.of(sheetContext).size.height * 0.72,
//                   child: Column(
//                     children: [
//                       const SizedBox(height: 10),
//                       Container(
//                         width: 42,
//                         height: 4,
//                         decoration: BoxDecoration(
//                           color: Colors.black12,
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                       ),
//                       Padding(
//                         padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
//                         child: Row(
//                           children: [
//                             Expanded(
//                               child: Text(
//                                 title,
//                                 style: const TextStyle(
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.w700,
//                                 ),
//                               ),
//                             ),
//                             IconButton(
//                               onPressed: () => Navigator.pop(sheetContext),
//                               icon: const Icon(Icons.close),
//                             ),
//                           ],
//                         ),
//                       ),
//                       Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 16),
//                         child: TextField(
//                           controller: searchCtrl,
//                           onChanged: doFilter,
//                           keyboardType: TextInputType.number,
//                           decoration: InputDecoration(
//                             hintText: "Search value",
//                             prefixIcon: const Icon(Icons.search),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 10),
//                       Expanded(
//                         child: filtered.isEmpty
//                             ? Center(
//                           child: Padding(
//                             padding: const EdgeInsets.all(16),
//                             child: Column(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 const Text("No data found"),
//                                 const SizedBox(height: 10),
//                                 ElevatedButton(
//                                   onPressed: () async {
//                                     final manual =
//                                     await _showManualDimensionDialog(
//                                       title: title,
//                                       initialValue: searchCtrl.text.trim(),
//                                     );
//                                     if (manual != null) {
//                                       Navigator.pop(sheetContext, manual);
//                                     }
//                                   },
//                                   child: const Text("Manual Entry", style: TextStyle(color: Colors.white),),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         )
//                             : ListView.separated(
//                           itemCount: filtered.length,
//                           separatorBuilder: (_, __) =>
//                           const Divider(height: 1),
//                           itemBuilder: (_, index) {
//                             final item = filtered[index];
//                             final isSelected = item == selectedValue;
//
//                             return ListTile(
//                               title: Text(item),
//                               trailing: isSelected
//                                   ? const Icon(
//                                 Icons.check,
//                                 color: Colors.green,
//                               )
//                                   : null,
//                               onTap: () =>
//                                   Navigator.pop(sheetContext, item),
//                             );
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//
//   Future<void> _pickLength() async {
//     final value = await _openDimensionPicker(
//       title: "Select Length",
//       items: _lengthItems,
//       selectedValue: _selectedLength,
//     );
//
//     if (value != null && mounted) {
//       setState(() {
//         _addManualValueToList(_lengthItems, value);
//         _selectedLength = value;
//       });
//     }
//   }
//
//   Future<void> _pickWidth() async {
//     final value = await _openDimensionPicker(
//       title: "Select Width",
//       items: _widthItems,
//       selectedValue: _selectedWidth,
//     );
//
//     if (value != null && mounted) {
//       setState(() {
//         _addManualValueToList(_widthItems, value);
//         _selectedWidth = value;
//       });
//     }
//   }
//
//   Future<void> _pickHeight() async {
//     final value = await _openDimensionPicker(
//       title: "Select Height",
//       items: _heightItems,
//       selectedValue: _selectedHeight,
//     );
//
//     if (value != null && mounted) {
//       setState(() {
//         _addManualValueToList(_heightItems, value);
//         _selectedHeight = value;
//       });
//     }
//   }
//
//   Widget _dimensionField({
//     required String label,
//     required String? value,
//     required VoidCallback onTap,
//     String? errorText,
//   }) {
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(12),
//       child: InputDecorator(
//         decoration: InputDecoration(
//           labelText: label,
//           errorText: errorText,
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           suffixIcon: const Icon(Icons.arrow_drop_down),
//         ),
//         child: Text(
//           (value ?? "").trim().isEmpty ? label : value!,
//           style: TextStyle(
//             color: (value ?? "").trim().isEmpty
//                 ? Colors.grey.shade600
//                 : Colors.black,
//           ),
//         ),
//       ),
//     );
//   }
//
//   void _clearPackagingSelection() {
//     _selectedPackagings.clear();
//     _packagingImage = null;
//     _packagingFieldKey.currentState?.didChange(const []);
//   }
//
//   bool _extraValidation({required bool strict}) {
//     if (_selectedDepartment == null) {
//       _showError("Select Department");
//       return false;
//     }
//
//     _deptCtrl.text = _selectedDepartment!.departmentText;
//
//     if ((_selectedRetailer ?? "").trim().isEmpty) {
//       _showError("Select Retailer/Customer Name");
//       return false;
//     }
//
//     if (strict && _selectedRetailer == "Other") {
//       _showError(
//         'Please tap "Add" to create customer, then select it from list.',
//       );
//       return false;
//     }
//
//     if (strict && _hasPackagingLabel) {
//       if (_selectedPackagings.isEmpty) {
//         _showError("Select Packaging Type");
//         return false;
//       }
//       if (_selectedPackagings.contains("Other")) {
//         _showError(
//           'Other selected. Please tap "Add" and create/select a packaging type.',
//         );
//         return false;
//       }
//     }
//
//     if (strict && _hasTrackingMark) {
//       if (_trackingMarkImage == null) {
//         _showError("Upload Tracking Mark Image");
//         return false;
//       }
//     }
//
//     if (!strict) return true;
//
//     if (_productImages.isEmpty) {
//       _showError("Upload at least 1 Product Image");
//       return false;
//     }
//     if ((_selectedWeightUnit ?? "").isEmpty) {
//       _showError("Select weight unit (gm/lbs/oz)");
//       return false;
//     }
//     if ((_selectedLength ?? "").isEmpty ||
//         (_selectedWidth ?? "").isEmpty ||
//         (_selectedHeight ?? "").isEmpty) {
//       _showError("Select length, width and height");
//       return false;
//     }
//
//     if ((_selectedDimensionUnit ?? "").isEmpty) {
//       _showError("Select dimension unit (inch/cm)");
//       return false;
//     }
//     if (_receivedDateCtrl.text.trim().isEmpty) {
//       _showError("Select Sample Received Date");
//       return false;
//     }
//     return true;
//   }
//
//   String _buildPackagingTypeString() {
//     if (!_hasPackagingLabel) return "";
//     if (_selectedPackagings.isEmpty) return "";
//
//     final list = <String>[];
//     for (final p in _selectedPackagings) {
//       final s = p.trim();
//       if (s.isEmpty) continue;
//       if (s.toLowerCase() == "other") continue;
//       list.add(s);
//     }
//
//     final seen = <String>{};
//     final uniq = <String>[];
//     for (final s in list) {
//       final key = s.toLowerCase();
//       if (seen.add(key)) uniq.add(s);
//     }
//
//     return uniq.join(", ");
//   }
//
//   SampleEntry _buildEntry(
//       SampleStatus status, {
//         String? idOverride,
//         int? headerId,
//         int? detailId,
//       }) {
//     final retailer = _selectedRetailer == "Other"
//         ? _retailerOtherCtrl.text.trim()
//         : (_selectedRetailer ?? "").trim();
//
//     final packagingType = _buildPackagingTypeString();
//     final packagingImage = !_hasPackagingLabel ? null : _packagingImage;
//
//     final deptText = _deptCtrl.text.trim();
//
//     return SampleEntry(
//       id: idOverride ?? DateTime.now().microsecondsSinceEpoch.toString(),
//       createdAt: DateTime.now(),
//       receivedDate: _receivedDateCtrl.text.trim(),
//       retailer: retailer,
//       sampleLocation: _sampleLocationCtrl.text.trim(),
//       sku: _skuCtrl.text.trim(),
//       department: deptText,
//       productName: _nameCtrl.text.trim(),
//       qty: num.tryParse(_qtyCtrl.text.trim()) ?? 0,
//       weight: num.tryParse(_weightCtrl.text.trim()) ?? 0,
//       weightUnit: _selectedWeightUnit ?? "",
//       dimension:
//       "${_selectedLength ?? ""} x ${_selectedWidth ?? ""} x ${_selectedHeight ?? ""}",
//       dimensionUnit: _selectedDimensionUnit ?? "",
//       hasPackagingLabel: _hasPackagingLabel,
//       packagingType: packagingType,
//       packagingImage: packagingImage,
//       hasTrackingMark: _hasTrackingMark,
//       trackingMarkImage: _hasTrackingMark ? _trackingMarkImage : null,
//       productImages: List<XFile>.from(_productImages),
//       remarks: _remarksCtrl.text.trim(),
//       status: status,
//       headerId: headerId,
//       detailId: detailId,
//     );
//   }
//
//   void _resetForm() {
//     setState(() {
//       _selectedRetailer = null;
//       _retailerOtherCtrl.clear();
//
//       _sampleLocationCtrl.clear();
//       _skuCtrl.clear();
//       _nameCtrl.clear();
//       _qtyCtrl.clear();
//
//       _weightCtrl.clear();
//       _selectedWeightUnit = null;
//
//       _selectedLength = null;
//       _selectedWidth = null;
//       _selectedHeight = null;
//       _selectedDimensionUnit = null;
//
//       _hasPackagingLabel = false;
//       _clearPackagingSelection();
//
//       _hasTrackingMark = false;
//       _trackingMarkImage = null;
//
//       _productImages.clear();
//       _remarksCtrl.clear();
//
//       _selectedDepartment = null;
//       _deptCtrl.clear();
//
//       _receivedDateCtrl.text = DateTime.now().toFormatedString("dd MMM yyyy");
//     });
//   }
//
//   Future<int> _apiSaveHeader(SampleEntry entry) async {
//     final dt = _parseReceivedDate(entry.receivedDate);
//     final crtDate = DateFormat("dd/MM/yyyy").format(dt);
//
//     final body = {
//       "CRTORG": _orgIdFallback,
//       "CUSTOMERCODE": entry.retailer,
//       "CUSTOMERNAME": entry.retailer,
//       "CRTDATE": crtDate,
//       "NOTE":
//       entry.remarks.isEmpty ? "Sample receiving header" : entry.remarks,
//       "ASSIGNEE": widget.fromName,
//       "USERID": _userId,
//     };
//
//     final res = await http.post(
//       Uri.parse(_hdrUrl),
//       headers: _headers,
//       body: jsonEncode(body),
//     );
//
//     final j = _safeJson(res.body);
//
//     if (res.statusCode != 200) {
//       throw Exception(
//         "Header API failed (${res.statusCode}): ${j["message"] ?? j["raw"] ?? res.body}",
//       );
//     }
//
//     final sc = (j["status_code"] ?? j["STATUS_CODE"])?.toString();
//     if (sc != null && sc != "200") {
//       throw Exception(
//           "Header API error: ${j["message"] ?? j["raw"] ?? res.body}");
//     }
//
//     final info = (j["info"] ?? j["INFO"])?.toString().trim();
//     final headerId = int.tryParse(info ?? "");
//     if (headerId == null) {
//       throw Exception(
//           "Header API success but 'info' not found: ${j["raw"] ?? res.body}");
//     }
//     return headerId;
//   }
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//   // Future<Map<String, dynamic>> _apiSaveDetail(
//   //     SampleEntry entry, int headerId) async {
//   //   final dt = _parseReceivedDate(entry.receivedDate);
//   //   final receivingDate = DateFormat("yyyy-MM-dd").format(dt);
//   //
//   //   final picture =
//   //   entry.productImages.isNotEmpty ? entry.productImages.first : null;
//   //
//   //   final body = {
//   //     "p_header_id": headerId,
//   //     "p_item_code": entry.sku,
//   //     "p_item_name":
//   //     entry.productName.isEmpty ? "Sample Item" : entry.productName,
//   //     "p_item_description": "",
//   //     "p_specifications": "",
//   //     "p_purpose_of_sample": "",
//   //     "p_jo": "",
//   //     "p_qr": "N",
//   //     "p_qty": entry.qty,
//   //     "p_unit": "PCS",
//   //     "p_picture": _fileNameOrEmpty(picture),
//   //     "p_packaging_image":
//   //     entry.hasPackagingLabel ? _fileNameOrEmpty(entry.packagingImage) : "",
//   //     "p_packaging_type":
//   //     entry.hasPackagingLabel ? entry.packagingType : "",
//   //     "p_track_mark": entry.hasTrackingMark ? "YES" : "NO",
//   //     "p_track_mark_image": entry.hasTrackingMark
//   //         ? _fileNameOrEmpty(entry.trackingMarkImage)
//   //         : "",
//   //     "p_previous_locator_id": "",
//   //     "p_color_code": "",
//   //     "p_current_locator_id": "",
//   //     "p_customer_name": entry.retailer,
//   //     "p_receiving_date": receivingDate,
//   //     "p_product_department": entry.department,
//   //     "p_remark": entry.remarks,
//   //   };
//   //
//   //   final res = await http.post(
//   //     Uri.parse(_dtlUrl),
//   //     headers: _headers,
//   //     body: jsonEncode(body),
//   //   );
//   //
//   //   final j = _safeJson(res.body);
//   //
//   //   if (res.statusCode != 200) {
//   //     throw Exception(
//   //       "Detail API failed (${res.statusCode}): ${j["message"] ?? j["raw"] ?? res.body}",
//   //     );
//   //   }
//   //
//   //   final sc = (j["status_code"] ?? j["STATUS_CODE"])?.toString();
//   //   if (sc != null && sc != "200") {
//   //     throw Exception(
//   //         "Detail API error: ${j["message"] ?? j["raw"] ?? res.body}");
//   //   }
//   //
//   //   return j;
//   // }
//
//
//   Future<Map<String, dynamic>> _apiSaveDetail(
//       SampleEntry entry, int headerId) async {
//     final dt = _parseReceivedDate(entry.receivedDate);
//     final receivingDate = DateFormat("yyyy-MM-dd").format(dt);
//
//     final picture =
//     entry.productImages.isNotEmpty ? entry.productImages.first : null;
//
//     final dimensionValue =
//     "${entry.dimension} ${entry.dimensionUnit}".trim();
//
//     final body = {
//       "p_header_id": headerId,
//       "p_item_code": entry.sku,
//       "p_item_name":
//       entry.productName.isEmpty ? "Sample Item" : entry.productName,
//       "p_item_description": "",
//       "p_specifications": "",
//       "p_purpose_of_sample": "",
//       "p_jo": "",
//       "p_qr": "N",
//       "p_qty": entry.qty,
//       "p_unit": "PCS",
//       "p_picture": _fileNameOrEmpty(picture),
//       "p_previous_locator_id": "",
//       "p_color_code": "",
//       "p_current_locator_id": "",
//       "p_customer_name": entry.retailer,
//       "p_receiving_date": receivingDate,
//       "p_product_department": entry.department,
//       "p_packaging_type":
//       entry.hasPackagingLabel ? entry.packagingType : "",
//       "p_packaging_image":
//       entry.hasPackagingLabel ? _fileNameOrEmpty(entry.packagingImage) : "",
//       "p_track_mark": entry.hasTrackingMark ? "YES" : "NO",
//       "p_track_mark_image":
//       entry.hasTrackingMark ? _fileNameOrEmpty(entry.trackingMarkImage) : "",
//       "p_remark": entry.remarks,
//
//       // ✅ newly added
//       "p_weight": "${entry.weight} ${entry.weightUnit}".trim(),
//       "p_dimention": dimensionValue,
//     };
//
//     final res = await http.post(
//       Uri.parse(_dtlUrl),
//       headers: _headers,
//       body: jsonEncode(body),
//     );
//
//     final j = _safeJson(res.body);
//
//     if (res.statusCode != 200) {
//       throw Exception(
//         "Detail API failed (${res.statusCode}): ${j["message"] ?? j["raw"] ?? res.body}",
//       );
//     }
//
//     final sc = (j["status_code"] ?? j["STATUS_CODE"])?.toString();
//     if (sc != null && sc != "200") {
//       throw Exception(
//         "Detail API error: ${j["message"] ?? j["raw"] ?? res.body}",
//       );
//     }
//
//     return j;
//   }
//
//
//
//
//
//
//
//
//   Future<void> _submit() async {
//     final ok = _formKey.currentState?.validate() ?? false;
//     if (!ok) return;
//     if (!_extraValidation(strict: true)) return;
//
//     setState(() => _submitting = true);
//
//     try {
//       final entryForApi = _buildEntry(SampleStatus.complete);
//
//       final headerId = await _apiSaveHeader(entryForApi);
//       final detailJson = await _apiSaveDetail(entryForApi, headerId);
//       final detailId =
//       int.tryParse((detailJson["id"] ?? detailJson["ID"])?.toString() ?? "");
//
//       final savedEntry = _buildEntry(
//         SampleStatus.complete,
//         idOverride: (detailId ?? headerId).toString(),
//         headerId: headerId,
//         detailId: detailId,
//       );
//
//       setState(() => _history.insert(0, savedEntry));
//       _resetForm();
//
//       final labelData = OpmC26LabelData(
//         itemCode: entryForApi.sku,
//         itemName: entryForApi.productName.isEmpty
//             ? "Sample Item"
//             : entryForApi.productName,
//         retailer: entryForApi.retailer,
//         receivedDate: entryForApi.receivedDate,
//         qty: entryForApi.qty.toString(),
//         uom: "PCS",
//         weight: "${entryForApi.weight} ${entryForApi.weightUnit}",
//         dimension: "${entryForApi.dimension} ${entryForApi.dimensionUnit}",
//         packaging:
//         entryForApi.hasPackagingLabel ? entryForApi.packagingType : "N/A",
//         headerId: headerId.toString(),
//         detailId: (detailId ?? headerId).toString(),
//       );
//
//       await OpmC26PdfService.previewAndPrint(labelData);
//
//       AppModal.showCustomModal(
//         context,
//         content: SuccessMiniSheet(
//           headerId: headerId,
//           detailId: detailId,
//         ),
//       );
//     } catch (e) {
//       _showError(e.toString().replaceAll("Exception: ", ""));
//     } finally {
//       if (mounted) setState(() => _submitting = false);
//     }
//   }
//
//   void _openDetails(SampleEntry entry) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (_) => SampleDetailsSheet(entry: entry),
//     );
//   }
//
//   Widget _departmentDropdown() {
//     return CustomDropdownSearch<JobDept>(
//       hintText: _loadingDepartments ? "Loading Department..." : "Department*",
//       value: _selectedDepartment,
//       enabled:
//       !_submitting && !_loadingDepartments && _departmentItems.isNotEmpty,
//       items: _departmentItems,
//       onChanged: (value) {
//         setState(() {
//           _selectedDepartment = value;
//           _deptCtrl.text = value?.departmentText ?? "";
//         });
//       },
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       appBar: CommonAppBar(appBartitle: widget.fromName),
//       bottomNavigationBar: SafeArea(
//         child: Container(
//           padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
//           decoration: BoxDecoration(
//             color: appTheme.white,
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.06),
//                 blurRadius: 12,
//                 offset: const Offset(0, -4),
//               ),
//             ],
//           ),
//           child: SizedBox(
//             width: double.infinity,
//             height: 46,
//             child: ElevatedButton(
//               onPressed: _submitting ? null : _submit,
//               child: Text(
//                 _submitting ? "Submitting..." : "Submit",
//                 style: const TextStyle(color: Colors.white),
//               ),
//             ),
//           ),
//         ),
//       ),
//       body: GestureDetector(
//         onTap: () => FocusScope.of(context).unfocus(),
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 15),
//           child: RefreshIndicator(
//             onRefresh: () async {
//               await _fetchCustomers();
//               await _fetchDepartments();
//             },
//             child: ListView(
//               keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
//               padding: EdgeInsets.only(
//                 top: 8,
//                 bottom: MediaQuery.of(context).viewInsets.bottom + 90,
//               ),
//               children: [
//                 if (_isLoadingMasterData)
//                   Padding(
//                     padding: const EdgeInsets.only(bottom: 8),
//                     child: Row(
//                       children: const [
//                         SizedBox(
//                           width: 16,
//                           height: 16,
//                           child: CircularProgressIndicator(strokeWidth: 2),
//                         ),
//                         SizedBox(width: 8),
//                         Text("Loading master data..."),
//                       ],
//                     ),
//                   ),
//
//                 Form(
//                   key: _formKey,
//                   child: Column(
//                     children: [
//                       SectionCard(
//                         title: "Customer/Retailer",
//                         child: Column(
//                           children: [
//                             CustomDropdownSearch<String>(
//                               hintText: "Retailer/Customer *",
//                               value: _selectedRetailer,
//                               items: _retailerItems,
//                               onChanged: (v) => setState(() => _selectedRetailer = v),
//                               validator: (v) {
//                                 if (_loadingCustomers) return "Loading...";
//                                 if ((v ?? "").trim().isEmpty) {
//                                   return "Select Retailer/Customer";
//                                 }
//                                 return null;
//                               },
//                             ),
//                             if (_selectedRetailer == "Other") ...[
//                               const SizedBox(height: 8),
//                               Row(
//                                 children: [
//                                   SizedBox(
//                                     height: 56,
//                                     child: ElevatedButton.icon(
//                                       onPressed: _openAddCustomerDialog,
//                                       icon: const Icon(Icons.add,
//                                           color: Colors.white, size: 18),
//                                       label: const Text(
//                                         "Add",
//                                         style: TextStyle(color: Colors.white),
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                             const SizedBox(height: 8),
//                             Row(
//                               children: [
//                                 Expanded(
//                                   flex: 2,
//                                   child: CommonTextFieldWidget(
//                                     controller: _sampleLocationCtrl,
//                                     labelText: "Sample Location",
//                                   ),
//                                 ),
//                                 const SizedBox(width: 8),
//                                 Expanded(
//                                   flex: 1,
//                                   child: MiniDatePickerField(
//                                     label: "Date *",
//                                     value: _receivedDateCtrl.text,
//                                     onTap: _pickReceivedDate,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//
//                       SectionCard(
//                         title: "SKU/UPC/VSN",
//                         child: Column(
//                           children: [
//                             Row(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Expanded(
//                                   child: CommonTextFieldWidget(
//                                     controller: _nameCtrl,
//                                     labelText: "Product Name",
//                                   ),
//                                 ),
//                                 const SizedBox(width: 5),
//                                 Expanded(child: _departmentDropdown()),
//                               ],
//                             ),
//                             const SizedBox(height: 8),
//                             Row(
//                               children: [
//                                 Expanded(
//                                   flex: 2,
//                                   child: CommonTextFieldWidget(
//                                     controller: _skuCtrl,
//                                     labelText: "Product Code",
//                                     inputFormatters: [
//                                       FilteringTextInputFormatter.allow(
//                                         RegExp(r'[a-zA-Z0-9\-\_\/\.\s]'),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 const SizedBox(width: 8),
//                                 Expanded(
//                                   child: CommonTextFieldWidget(
//                                     controller: _qtyCtrl,
//                                     labelText: "QTY *",
//                                     inputFormatters: [
//                                       FilteringTextInputFormatter.allow(
//                                         RegExp(r'(^\d*\.?\d{0,2})'),
//                                       ),
//                                     ],
//                                     validator: (v) {
//                                       if ((v ?? "").trim().isEmpty) {
//                                         return "Enter qty";
//                                       }
//                                       final n = num.tryParse(v!.trim());
//                                       if (n == null || n <= 0) {
//                                         return "Invalid qty";
//                                       }
//                                       return null;
//                                     },
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//
//                       SectionCard(
//                         title: "Specifications",
//                         child: Column(
//                           children: [
//                             MultiImagePicker(
//                               files: _productImages,
//                               onAdd: _pickProductImages,
//                               onRemoveAt: (i) => setState(() => _productImages.removeAt(i)),
//                               thumbWidth: 110,
//                               thumbHeight: 68,
//                             ),
//                             const SizedBox(height: 10),
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: CommonTextFieldWidget(
//                                     controller: _weightCtrl,
//                                     labelText: "Product Weight *",
//                                     inputFormatters: [
//                                       FilteringTextInputFormatter.allow(
//                                         RegExp(r'(^\d*\.?\d{0,3})'),
//                                       ),
//                                     ],
//                                     validator: (v) {
//                                       if ((v ?? "").trim().isEmpty) {
//                                         return "Enter weight";
//                                       }
//                                       final n = num.tryParse(v!.trim());
//                                       if (n == null || n <= 0) {
//                                         return "Invalid weight";
//                                       }
//                                       return null;
//                                     },
//                                   ),
//                                 ),
//                                 const SizedBox(width: 8),
//                                 Expanded(
//                                   child: CustomDropdownSearch<String>(
//                                     hintText: "Unit *",
//                                     value: _selectedWeightUnit,
//                                     items: _weightUnits,
//                                     onChanged: (v) => setState(() => _selectedWeightUnit = v),
//                                     validator: (v) =>
//                                     (v ?? "").isEmpty ? "Select unit" : null,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 8),
//
//                             FormField<String>(
//                               validator: (_) =>
//                               (_selectedLength ?? "").isEmpty ||
//                                   (_selectedWidth ?? "").isEmpty ||
//                                   (_selectedHeight ?? "").isEmpty
//                                   ? "Select dimension"
//                                   : null,
//                               builder: (field) {
//                                 return Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Row(
//                                       crossAxisAlignment:
//                                       CrossAxisAlignment.start,
//                                       children: [
//                                         Expanded(
//                                           child: _dimensionField(
//                                             label: "L",
//                                             value: _selectedLength,
//                                             onTap: () async {
//                                               await _pickLength();
//                                               field.validate();
//                                             },
//                                           ),
//                                         ),
//                                         const SizedBox(width: 6),
//                                         const Padding(
//                                           padding: EdgeInsets.only(top: 18),
//                                           child: Text(
//                                             "x",
//                                             style: TextStyle(
//                                               fontSize: 16,
//                                               fontWeight: FontWeight.w600,
//                                             ),
//                                           ),
//                                         ),
//                                         const SizedBox(width: 6),
//                                         Expanded(
//                                           child: _dimensionField(
//                                             label: "W",
//                                             value: _selectedWidth,
//                                             onTap: () async {
//                                               await _pickWidth();
//                                               field.validate();
//                                             },
//                                           ),
//                                         ),
//                                         const SizedBox(width: 6),
//                                         const Padding(
//                                           padding: EdgeInsets.only(top: 18),
//                                           child: Text(
//                                             "x",
//                                             style: TextStyle(
//                                               fontSize: 16,
//                                               fontWeight: FontWeight.w600,
//                                             ),
//                                           ),
//                                         ),
//                                         const SizedBox(width: 6),
//                                         Expanded(
//                                           child: _dimensionField(
//                                             label: "H",
//                                             value: _selectedHeight,
//                                             onTap: () async {
//                                               await _pickHeight();
//                                               field.validate();
//                                             },
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                     if (field.errorText != null)
//                                       Padding(
//                                         padding: const EdgeInsets.only(
//                                             top: 6, left: 4),
//                                         child: Text(
//                                           field.errorText!,
//                                           style: const TextStyle(
//                                             color: Colors.red,
//                                             fontSize: 12,
//                                           ),
//                                         ),
//                                       ),
//                                   ],
//                                 );
//                               },
//                             ),
//
//                             const SizedBox(height: 8),
//                             CustomDropdownSearch<String>(
//                               hintText: "Dimension Unit *",
//                               value: _selectedDimensionUnit,
//                               items: _dimensionUnits,
//                               onChanged: (v) =>
//                                   setState(() => _selectedDimensionUnit = v),
//                               validator: (v) =>
//                               (v ?? "").isEmpty ? "Select unit" : null,
//                             ),
//                           ],
//                         ),
//                       ),
//
//                       SectionCard(
//                         title: "Packaging & Label",
//                         child: Column(
//                           children: [
//                             CheckboxListTile(
//                               contentPadding: EdgeInsets.zero,
//                               value: _hasPackagingLabel,
//                               onChanged: (v) {
//                                 setState(() {
//                                   _hasPackagingLabel = v ?? false;
//                                   if (!_hasPackagingLabel) {
//                                     _clearPackagingSelection();
//                                   }
//                                 });
//                               },
//                               title: const Text(
//                                 "Packaging and Label",
//                                 style: TextStyle(fontSize: 15),
//                               ),
//                               controlAffinity: ListTileControlAffinity.leading,
//                             ),
//                             if (_hasPackagingLabel) ...[
//                               Row(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Expanded(
//                                     child: FormField<List<String>>(
//                                       key: _packagingFieldKey,
//                                       initialValue: _selectedPackagings,
//                                       validator: (values) {
//                                         if (_hasPackagingLabel &&
//                                             (values == null || values.isEmpty)) {
//                                           return "Select packaging type";
//                                         }
//                                         if (_hasPackagingLabel &&
//                                             (values ?? const [])
//                                                 .contains("Other")) {
//                                           return 'Tap "Add" to create/select type';
//                                         }
//                                         return null;
//                                       },
//                                       builder: (field) {
//                                         return Column(
//                                           crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                           children: [
//                                             InputDecorator(
//                                               decoration: InputDecoration(
//                                                 labelText: "Packaging Type *",
//                                                 border: OutlineInputBorder(
//                                                   borderRadius:
//                                                   BorderRadius.circular(12),
//                                                 ),
//                                                 errorText: field.errorText,
//                                                 contentPadding:
//                                                 const EdgeInsets.symmetric(
//                                                   horizontal: 12,
//                                                   vertical: 12,
//                                                 ),
//                                               ),
//                                               child: Wrap(
//                                                 spacing: 8,
//                                                 runSpacing: 8,
//                                                 children:
//                                                 _packagingOptions.map((opt) {
//                                                   final selected =
//                                                   _selectedPackagings
//                                                       .contains(opt);
//
//                                                   return InkWell(
//                                                     borderRadius:
//                                                     BorderRadius.circular(
//                                                         10),
//                                                     onTap: () {
//                                                       setState(() {
//                                                         if (selected) {
//                                                           _selectedPackagings
//                                                               .remove(opt);
//                                                         } else {
//                                                           _selectedPackagings
//                                                               .add(opt);
//                                                         }
//                                                       });
//                                                       field.didChange(
//                                                         List<String>.from(
//                                                             _selectedPackagings),
//                                                       );
//                                                     },
//                                                     child: Container(
//                                                       padding: const EdgeInsets
//                                                           .symmetric(
//                                                         horizontal: 8,
//                                                         vertical: 6,
//                                                       ),
//                                                       decoration: BoxDecoration(
//                                                         borderRadius:
//                                                         BorderRadius
//                                                             .circular(10),
//                                                         border: Border.all(
//                                                             color:
//                                                             Colors.black12),
//                                                       ),
//                                                       child: Row(
//                                                         mainAxisSize:
//                                                         MainAxisSize.min,
//                                                         children: [
//                                                           Checkbox(
//                                                             value: selected,
//                                                             onChanged: (v) {
//                                                               setState(() {
//                                                                 if (v == true) {
//                                                                   _selectedPackagings
//                                                                       .add(opt);
//                                                                 } else {
//                                                                   _selectedPackagings
//                                                                       .remove(
//                                                                       opt);
//                                                                 }
//                                                               });
//                                                               field.didChange(
//                                                                 List<String>.from(
//                                                                   _selectedPackagings,
//                                                                 ),
//                                                               );
//                                                             },
//                                                           ),
//                                                           Text(opt),
//                                                         ],
//                                                       ),
//                                                     ),
//                                                   );
//                                                 }).toList(),
//                                               ),
//                                             ),
//                                           ],
//                                         );
//                                       },
//                                     ),
//                                   ),
//                                   const SizedBox(width: 10),
//                                   TapImagePicker(
//                                     file: _packagingImage,
//                                     onTap: _pickPackagingImage,
//                                     width: 90,
//                                     height: 56,
//                                   ),
//                                 ],
//                               ),
//                               if (_selectedPackagings.contains("Other")) ...[
//                                 const SizedBox(height: 8),
//                                 SizedBox(
//                                   height: 56,
//                                   child: ElevatedButton.icon(
//                                     onPressed: _openAddPackagingDialog,
//                                     icon: const Icon(Icons.add,
//                                         color: Colors.white, size: 18),
//                                     label: const Text(
//                                       "Add",
//                                       style: TextStyle(color: Colors.white),
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ],
//                           ],
//                         ),
//                       ),
//
//                       SectionCard(
//                         title: "Tracking Mark",
//                         child: Column(
//                           children: [
//                             CheckboxListTile(
//                               contentPadding: EdgeInsets.zero,
//                               value: _hasTrackingMark,
//                               onChanged: (v) {
//                                 setState(() {
//                                   _hasTrackingMark = v ?? false;
//                                   if (!_hasTrackingMark) {
//                                     _trackingMarkImage = null;
//                                   }
//                                 });
//                               },
//                               title: const Text(
//                                 "Is there a tracking mark on the product?(Select Tick mark if Yes)",
//                                 style: TextStyle(fontSize: 15),
//                               ),
//                               controlAffinity: ListTileControlAffinity.leading,
//                             ),
//                             if (_hasTrackingMark) ...[
//                               const SizedBox(height: 8),
//                               Row(
//                                 children: [
//                                   Expanded(
//                                     child: Text(
//                                       "Upload Tracking Mark Image *",
//                                       style: textTheme.bodySmall!.copyWith(
//                                         fontWeight: FontWeight.w600,
//                                         color: Colors.black,
//                                         fontSize: 16,
//                                       ),
//                                     ),
//                                   ),
//                                   TapImagePicker(
//                                     file: _trackingMarkImage,
//                                     onTap: _pickTrackingMarkImage,
//                                     width: 90,
//                                     height: 56,
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ],
//                         ),
//                       ),
//
//                       SectionCard(
//                         title: "Remarks / Notes (If required)",
//                         child: CommonTextFieldWidget(
//                           controller: _remarksCtrl,
//                           labelText: "Remarks (Optional)",
//                           maxLines: 3,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 const SizedBox(height: 10),
//                 HistorySection(history: _history, onTap: _openDetails),
//                 const SizedBox(height: 10),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }











class _OpmC26ScreenBodyState extends State<OpmC26ScreenBody> {
  static const int _orgIdFallback = 101;
  late UserInfoModel loggedUser;

  static const String _hdrUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/opm/batch/smplColHdrSave";
  static const String _dtlUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/opm/batch/smplColHdrDtlSave";

  static const String _customerApiUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/Sample_Customer/create_scustomer";

  static const Map<String, String> _headers = {
    "Content-Type": "application/json",
    "Accept": "application/json",
  };

  late GlobalKey<FormState> _formKey;
  final GlobalKey<FormFieldState<List<String>>> _packagingFieldKey =
  GlobalKey<FormFieldState<List<String>>>();

  // Controllers
  late TextEditingController _receivedDateCtrl;
  late TextEditingController _sampleLocationCtrl;

  late TextEditingController _skuCtrl;
  late TextEditingController _deptCtrl;
  late TextEditingController _nameCtrl;
  late TextEditingController _qtyCtrl;

  late TextEditingController _weightCtrl;
  String? _selectedLength;
  String? _selectedWidth;
  String? _selectedHeight;

  final List<String> _dimensionValueList =
  List.generate(200, (index) => (index + 1).toString());

  late List<String> _lengthItems;
  late List<String> _widthItems;
  late List<String> _heightItems;

  late TextEditingController _remarksCtrl;

  // ✅ Retailer dropdown (API)
  List<String> _retailerItems = ["Other"];
  bool _loadingCustomers = false;
  String? _selectedRetailer;
  late TextEditingController _retailerOtherCtrl;

  // ✅ Department dropdown (API)
  List<JobDept> _departmentItems = [];
  bool _loadingDepartments = false;
  JobDept? _selectedDepartment;

  // Weight unit / Dimension unit
  final List<String> _weightUnits = const ["gm", "lbs", "oz"];
  String? _selectedWeightUnit;

  final List<String> _dimensionUnits = const ["Inch", "cm"];
  String? _selectedDimensionUnit;

  // ✅ Packaging options (multi-select) - from API (packtp_data)
  List<String> _packagingOptions = ["Other"];
  final List<String> _selectedPackagings = [];

  bool _hasPackagingLabel = false;

  bool _hasTrackingMark = false;
  XFile? _trackingMarkImage;

  final ImagePicker _picker = ImagePicker();
  final List<XFile> _productImages = [];
  XFile? _packagingImage;

  final List<SampleEntry> _history = [];

  bool _submitting = false;

  bool get _isLoadingMasterData => _loadingCustomers || _loadingDepartments;

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      CustomSnackBar.errorSnackber(message: msg),
    );
  }

  @override
  void initState() {
    super.initState();
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    _formKey = GlobalKey<FormState>();

    _receivedDateCtrl = TextEditingController();
    _sampleLocationCtrl = TextEditingController();

    _skuCtrl = TextEditingController();
    _deptCtrl = TextEditingController();
    _nameCtrl = TextEditingController();
    _qtyCtrl = TextEditingController();

    _weightCtrl = TextEditingController();

    _remarksCtrl = TextEditingController();

    _retailerOtherCtrl = TextEditingController();

    _lengthItems = List<String>.from(_dimensionValueList);
    _widthItems = List<String>.from(_dimensionValueList);
    _heightItems = List<String>.from(_dimensionValueList);

    _receivedDateCtrl.text = DateTime.now().toFormatedString("dd MMM yyyy");

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchCustomers();
      _fetchDepartments();
    });
  }

  @override
  void dispose() {
    _receivedDateCtrl.dispose();
    _sampleLocationCtrl.dispose();

    _skuCtrl.dispose();
    _deptCtrl.dispose();
    _nameCtrl.dispose();
    _qtyCtrl.dispose();

    _weightCtrl.dispose();

    _remarksCtrl.dispose();
    _retailerOtherCtrl.dispose();

    super.dispose();
  }

  DateTime _parseReceivedDate(String text) {
    final t = text.trim();
    if (t.isEmpty) return DateTime.now();

    try {
      return DateFormat("dd MMM yyyy").parseStrict(t);
    } catch (_) {}

    try {
      return DateFormat("dd/MM/yyyy").parseStrict(t);
    } catch (_) {}

    try {
      return DateTime.parse(t);
    } catch (_) {}

    return DateTime.now();
  }

  Map<String, dynamic> _safeJson(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
      return {"data": decoded};
    } catch (_) {
      return {"raw": body};
    }
  }

  String _fileNameOrEmpty(XFile? f) {
    if (f == null) return "";
    if (f.name.isNotEmpty) return f.name;
    final p = f.path.replaceAll("\\", "/");
    return p.split("/").last;
  }

  String _cleanCustomerName(dynamic v) {
    var s = (v ?? "").toString().trim();
    if (s.isEmpty) return "";

    try {
      final decoded = jsonDecode(s);
      if (decoded is String) s = decoded.trim();
    } catch (_) {}

    if (s.length >= 2 && s.startsWith('"') && s.endsWith('"')) {
      s = s.substring(1, s.length - 1).trim();
    }
    return s.trim();
  }

  String _cleanPackTypeName(dynamic v) {
    var s = (v ?? "").toString().trim();
    if (s.isEmpty) return "";

    try {
      final decoded = jsonDecode(s);
      if (decoded is String) s = decoded.trim();
    } catch (_) {}

    if (s.length >= 2 && s.startsWith('"') && s.endsWith('"')) {
      s = s.substring(1, s.length - 1).trim();
    }
    return s.trim();
  }

  Future<void> _fetchCustomers() async {
    if (_loadingCustomers) return;
    setState(() => _loadingCustomers = true);

    try {
      final res = await http.get(
        Uri.parse(_customerApiUrl),
        headers: const {"Accept": "application/json"},
      );

      final j = _safeJson(res.body);

      if (res.statusCode != 200) {
        throw Exception(
          "Master data failed (${res.statusCode}): ${j["message"] ?? j["raw"] ?? res.body}",
        );
      }

      final List custData =
      (j["cust_data"] is List) ? (j["cust_data"] as List) : [];

      custData.sort((a, b) {
        final sa =
            int.tryParse((a is Map ? a["SL"] : null)?.toString() ?? "") ?? 0;
        final sb =
            int.tryParse((b is Map ? b["SL"] : null)?.toString() ?? "") ?? 0;
        return sa.compareTo(sb);
      });

      final custSeen = <String>{};
      final custNames = <String>[];

      for (final row in custData) {
        if (row is Map) {
          final name = _cleanCustomerName(row["CUSTOMER_NAME"]);
          if (name.isEmpty) continue;

          final key = name.toLowerCase();
          if (custSeen.add(key)) custNames.add(name);
        }
      }

      final List packData =
      (j["packtp_data"] is List) ? (j["packtp_data"] as List) : [];

      packData.sort((a, b) {
        final sa =
            int.tryParse((a is Map ? a["SL"] : null)?.toString() ?? "") ?? 0;
        final sb =
            int.tryParse((b is Map ? b["SL"] : null)?.toString() ?? "") ?? 0;
        return sa.compareTo(sb);
      });

      final packSeen = <String>{};
      final packNames = <String>[];

      for (final row in packData) {
        if (row is Map) {
          final name = _cleanPackTypeName(row["PACK_TYPE_NAME"]);
          if (name.isEmpty) continue;

          final key = name.toLowerCase();
          if (packSeen.add(key)) packNames.add(name);
        }
      }

      if (!packNames.any((e) => e.toLowerCase() == "other")) {
        packNames.add("Other");
      }

      setState(() {
        _retailerItems = [...custNames, "Other"];
        _packagingOptions = packNames.isEmpty ? ["Other"] : packNames;

        if (_selectedRetailer != null &&
            !_retailerItems.contains(_selectedRetailer)) {
          _selectedRetailer = null;
        }

        _selectedPackagings.removeWhere((p) => !_packagingOptions.contains(p));
      });

      _packagingFieldKey.currentState
          ?.didChange(List<String>.from(_selectedPackagings));
    } catch (e) {
      _showError(e.toString().replaceAll("Exception: ", ""));
      setState(() {
        _retailerItems = ["Other"];
        _packagingOptions = ["Other"];
        _selectedPackagings.clear();
      });
      _packagingFieldKey.currentState?.didChange(const []);
    } finally {
      if (mounted) setState(() => _loadingCustomers = false);
    }
  }

  Future<void> _fetchDepartments() async {
    if (_loadingDepartments) return;
    setState(() => _loadingDepartments = true);

    try {
      final res = await http.get(
        Uri.parse(_dtlUrl),
        headers: const {"Accept": "application/json"},
      );

      final j = _safeJson(res.body);

      if (res.statusCode != 200) {
        throw Exception(
          "Department load failed (${res.statusCode}): ${j["message"] ?? j["raw"] ?? res.body}",
        );
      }

      final sc = (j["status_code"] ?? j["STATUS_CODE"])?.toString();
      if (sc != null && sc != "200") {
        throw Exception(j["message"]?.toString() ?? "Department load failed");
      }

      final List rawList =
      (j["job_dept"] is List) ? (j["job_dept"] as List) : [];

      final items = rawList
          .where((e) => e is Map)
          .map((e) => JobDept.fromJson(Map<String, dynamic>.from(e as Map)))
          .where((e) => e.isActive)
          .toList();

      items.sort((a, b) => a.sl.compareTo(b.sl));

      setState(() {
        _departmentItems = items;

        if (_selectedDepartment != null &&
            !_departmentItems.contains(_selectedDepartment)) {
          _selectedDepartment = null;
          _deptCtrl.clear();
        }
      });
    } catch (e) {
      _showError(e.toString().replaceAll("Exception: ", ""));
      if (mounted) {
        setState(() {
          _departmentItems = [];
          _selectedDepartment = null;
          _deptCtrl.clear();
        });
      }
    } finally {
      if (mounted) setState(() => _loadingDepartments = false);
    }
  }

  Future<Map<String, dynamic>> _createCustomerApi({
    required String name,
    required String email,
    required String contact,
    required String address,
  }) async {
    final req = http.MultipartRequest("POST", Uri.parse(_customerApiUrl));
    req.headers["Accept"] = "application/json";

    req.fields['P_VAR_1'] = name.trim();
    req.fields['P_VAR_2'] = email.trim().isEmpty ? '' : email.trim();
    req.fields['P_VAR_3'] = contact.trim();
    req.fields['P_VAR_4'] = address.trim();
    req.fields['P_VAR_TYPE'] = 'CUST_ADD';

    final streamed = await req.send();
    final body = await streamed.stream.bytesToString();

    final j = _safeJson(body);

    if (streamed.statusCode != 200) {
      throw Exception(
        "Customer create failed (${streamed.statusCode}): ${j["message"] ?? j["raw"] ?? body}",
      );
    }

    final sc = (j["status_code"] ?? j["STATUS_CODE"])?.toString();
    if (sc != null && sc != "200") {
      throw Exception(j["message"]?.toString() ?? "Customer create failed");
    }

    return j;
  }

  Future<Map<String, dynamic>> _createPackageApi({
    required String packName,
    required String remarks,
  }) async {
    final req = http.MultipartRequest("POST", Uri.parse(_customerApiUrl));
    req.headers["Accept"] = "application/json";

    req.fields['P_VAR_1'] = packName.trim();
    req.fields['P_VAR_2'] = remarks.trim().isEmpty ? '' : remarks.trim();
    req.fields['P_VAR_TYPE'] = 'PACKTP_ADD';

    final streamed = await req.send();
    final body = await streamed.stream.bytesToString();

    final j = _safeJson(body);

    if (streamed.statusCode != 200) {
      throw Exception(
        "Packaging create failed (${streamed.statusCode}): ${j["message"] ?? j["raw"] ?? body}",
      );
    }

    final sc = (j["status_code"] ?? j["STATUS_CODE"])?.toString();
    if (sc != null && sc != "200") {
      throw Exception(j["message"]?.toString() ?? "Packaging create failed");
    }

    return j;
  }

  Future<void> _openAddCustomerDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => AddCustomerDialog(
        initialName: "",
        onSubmit: (name, email, contact, address) async {
          final createdName = name.trim();
          await _createCustomerApi(
            name: createdName,
            email: email,
            contact: contact,
            address: address,
          );

          await _fetchCustomers();

          if (!mounted) return;
          if (_retailerItems.contains(createdName)) {
            setState(() => _selectedRetailer = createdName);
          }
        },
        showError: _showError,
      ),
    );
  }

  Future<void> _openAddPackagingDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => AddPackageDialog(
        initialName: "",
        onSubmit: (packName, remarks) async {
          final created = packName.trim();
          await _createPackageApi(packName: created, remarks: remarks);

          await _fetchCustomers();

          if (!mounted) return;
          setState(() {
            _selectedPackagings.remove("Other");
            if (created.isNotEmpty &&
                _packagingOptions.contains(created) &&
                !_selectedPackagings.contains(created)) {
              _selectedPackagings.add(created);
            }
          });

          _packagingFieldKey.currentState
              ?.didChange(List<String>.from(_selectedPackagings));
        },
        showError: _showError,
      ),
    );
  }

  Future<void> _pickProductImages() async {
    try {
      final files = await _picker.pickMultiImage();
      if (files.isNotEmpty) setState(() => _productImages.addAll(files));
    } catch (e) {
      _showError("Image pick failed: $e");
    }
  }

  Future<void> _pickPackagingImage() async {
    try {
      final x = await _picker.pickImage(source: ImageSource.gallery);
      if (x != null) setState(() => _packagingImage = x);
    } catch (e) {
      _showError("Packaging image pick failed: $e");
    }
  }

  Future<void> _pickTrackingMarkImage() async {
    try {
      final x = await _picker.pickImage(source: ImageSource.gallery);
      if (x != null) setState(() => _trackingMarkImage = x);
    } catch (e) {
      _showError("Tracking mark image pick failed: $e");
    }
  }

  Future<void> _pickReceivedDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: DateTime.now(),
    );

    if (picked != null && mounted) {
      setState(() {
        _receivedDateCtrl.text = picked.toFormatedString("dd MMM yyyy");
      });
    }
  }

  Future<String?> _showManualDimensionDialog({
    required String title,
    String initialValue = "",
  }) async {
    final controller = TextEditingController(text: initialValue);

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,3}$')),
            ],
            decoration: const InputDecoration(
              hintText: "Enter value",
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                final value = controller.text.trim();
                if (value.isEmpty) {
                  _showError("Please enter a value");
                  return;
                }

                final n = num.tryParse(value);
                if (n == null || n <= 0) {
                  _showError("Enter a valid positive number");
                  return;
                }

                Navigator.pop(dialogContext, value);
              },
              child: const Text("Enter",style: TextStyle(color: Colors.white),),
            ),
          ],
        );
      },
    );

    return result;
  }

  void _addManualValueToList(List<String> list, String value) {
    final cleaned = value.trim();
    if (cleaned.isEmpty) return;

    if (!list.contains(cleaned)) {
      list.add(cleaned);
      list.sort((a, b) {
        final na = num.tryParse(a);
        final nb = num.tryParse(b);
        if (na != null && nb != null) {
          return na.compareTo(nb);
        }
        return a.compareTo(b);
      });
    }
  }

  Future<String?> _openDimensionPicker({
    required String title,
    required List<String> items,
    String? selectedValue,
  }) async {
    final searchCtrl = TextEditingController();
    List<String> filtered = List<String>.from(items);

    return await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            void doFilter(String q) {
              final text = q.trim().toLowerCase();
              setModalState(() {
                if (text.isEmpty) {
                  filtered = List<String>.from(items);
                } else {
                  filtered = items
                      .where((e) => e.toLowerCase().contains(text))
                      .toList();
                }
              });
            }

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
                ),
                child: SizedBox(
                  height: MediaQuery.of(sheetContext).size.height * 0.72,
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.black12,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.pop(sheetContext),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: TextField(
                          controller: searchCtrl,
                          onChanged: doFilter,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: "Search value",
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: filtered.isEmpty
                            ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text("No data found"),
                                const SizedBox(height: 10),
                                ElevatedButton(
                                  onPressed: () async {
                                    final manual =
                                    await _showManualDimensionDialog(
                                      title: title,
                                      initialValue: searchCtrl.text.trim(),
                                    );
                                    if (manual != null) {
                                      Navigator.pop(sheetContext, manual);
                                    }
                                  },
                                  child: const Text("Manual Entry", style: TextStyle(color: Colors.white),),
                                ),
                              ],
                            ),
                          ),
                        )
                            : ListView.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) =>
                          const Divider(height: 1),
                          itemBuilder: (_, index) {
                            final item = filtered[index];
                            final isSelected = item == selectedValue;

                            return ListTile(
                              title: Text(item),
                              trailing: isSelected
                                  ? const Icon(
                                Icons.check,
                                color: Colors.green,
                              )
                                  : null,
                              onTap: () =>
                                  Navigator.pop(sheetContext, item),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _pickLength() async {
    final value = await _openDimensionPicker(
      title: "Select Length",
      items: _lengthItems,
      selectedValue: _selectedLength,
    );

    if (value != null && mounted) {
      setState(() {
        _addManualValueToList(_lengthItems, value);
        _selectedLength = value;
      });
    }
  }

  Future<void> _pickWidth() async {
    final value = await _openDimensionPicker(
      title: "Select Width",
      items: _widthItems,
      selectedValue: _selectedWidth,
    );

    if (value != null && mounted) {
      setState(() {
        _addManualValueToList(_widthItems, value);
        _selectedWidth = value;
      });
    }
  }

  Future<void> _pickHeight() async {
    final value = await _openDimensionPicker(
      title: "Select Height",
      items: _heightItems,
      selectedValue: _selectedHeight,
    );

    if (value != null && mounted) {
      setState(() {
        _addManualValueToList(_heightItems, value);
        _selectedHeight = value;
      });
    }
  }

  Widget _dimensionField({
    required String label,
    required String? value,
    required VoidCallback onTap,
    String? errorText,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          suffixIcon: const Icon(Icons.arrow_drop_down),
        ),
        child: Text(
          (value ?? "").trim().isEmpty ? label : value!,
          style: TextStyle(
            color: (value ?? "").trim().isEmpty
                ? Colors.grey.shade600
                : Colors.black,
          ),
        ),
      ),
    );
  }

  void _clearPackagingSelection() {
    _selectedPackagings.clear();
    _packagingImage = null;
    _packagingFieldKey.currentState?.didChange(const []);
  }

  bool _extraValidation({required bool strict}) {
    if (_selectedDepartment == null) {
      _showError("Select Department");
      return false;
    }

    _deptCtrl.text = _selectedDepartment!.departmentText;

    if ((_selectedRetailer ?? "").trim().isEmpty) {
      _showError("Select Retailer/Customer Name");
      return false;
    }

    if (strict && _selectedRetailer == "Other") {
      _showError(
        'Please tap "Add" to create customer, then select it from list.',
      );
      return false;
    }

    if (strict && _hasPackagingLabel) {
      if (_selectedPackagings.isEmpty) {
        _showError("Select Packaging Type");
        return false;
      }
      if (_selectedPackagings.contains("Other")) {
        _showError(
          'Other selected. Please tap "Add" and create/select a packaging type.',
        );
        return false;
      }
    }

    if (strict && _hasTrackingMark) {
      if (_trackingMarkImage == null) {
        _showError("Upload Tracking Mark Image");
        return false;
      }
    }

    if (!strict) return true;

    if (_productImages.isEmpty) {
      _showError("Upload at least 1 Product Image");
      return false;
    }
    if ((_selectedWeightUnit ?? "").isEmpty) {
      _showError("Select weight unit (gm/lbs/oz)");
      return false;
    }
    if ((_selectedLength ?? "").isEmpty ||
        (_selectedWidth ?? "").isEmpty ||
        (_selectedHeight ?? "").isEmpty) {
      _showError("Select length, width and height");
      return false;
    }

    if ((_selectedDimensionUnit ?? "").isEmpty) {
      _showError("Select dimension unit (inch/cm)");
      return false;
    }
    if (_receivedDateCtrl.text.trim().isEmpty) {
      _showError("Select Sample Received Date");
      return false;
    }
    return true;
  }

  String _buildPackagingTypeString() {
    if (!_hasPackagingLabel) return "";
    if (_selectedPackagings.isEmpty) return "";

    final list = <String>[];
    for (final p in _selectedPackagings) {
      final s = p.trim();
      if (s.isEmpty) continue;
      if (s.toLowerCase() == "other") continue;
      list.add(s);
    }

    final seen = <String>{};
    final uniq = <String>[];
    for (final s in list) {
      final key = s.toLowerCase();
      if (seen.add(key)) uniq.add(s);
    }

    return uniq.join(", ");
  }

  SampleEntry _buildEntry(
      SampleStatus status, {
        String? idOverride,
        int? headerId,
        int? detailId,
      }) {
    final retailer = _selectedRetailer == "Other"
        ? _retailerOtherCtrl.text.trim()
        : (_selectedRetailer ?? "").trim();

    final packagingType = _buildPackagingTypeString();
    final packagingImage = !_hasPackagingLabel ? null : _packagingImage;

    final deptText = _deptCtrl.text.trim();

    return SampleEntry(
      id: idOverride ?? DateTime.now().microsecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      receivedDate: _receivedDateCtrl.text.trim(),
      retailer: retailer,
      sampleLocation: _sampleLocationCtrl.text.trim(),
      sku: _skuCtrl.text.trim(),
      department: deptText,
      productName: _nameCtrl.text.trim(),
      qty: num.tryParse(_qtyCtrl.text.trim()) ?? 0,
      weight: num.tryParse(_weightCtrl.text.trim()) ?? 0,
      weightUnit: _selectedWeightUnit ?? "",
      dimension:
      "${_selectedLength ?? ""} x ${_selectedWidth ?? ""} x ${_selectedHeight ?? ""}",
      dimensionUnit: _selectedDimensionUnit ?? "",
      hasPackagingLabel: _hasPackagingLabel,
      packagingType: packagingType,
      packagingImage: packagingImage,
      hasTrackingMark: _hasTrackingMark,
      trackingMarkImage: _hasTrackingMark ? _trackingMarkImage : null,
      productImages: List<XFile>.from(_productImages),
      remarks: _remarksCtrl.text.trim(),
      status: status,
      headerId: headerId,
      detailId: detailId,
    );
  }

  void _resetForm() {
    setState(() {
      _selectedRetailer = null;
      _retailerOtherCtrl.clear();

      _sampleLocationCtrl.clear();
      _skuCtrl.clear();
      _nameCtrl.clear();
      _qtyCtrl.clear();

      _weightCtrl.clear();
      _selectedWeightUnit = null;

      _selectedLength = null;
      _selectedWidth = null;
      _selectedHeight = null;
      _selectedDimensionUnit = null;

      _hasPackagingLabel = false;
      _clearPackagingSelection();

      _hasTrackingMark = false;
      _trackingMarkImage = null;

      _productImages.clear();
      _remarksCtrl.clear();

      _selectedDepartment = null;
      _deptCtrl.clear();

      _receivedDateCtrl.text = DateTime.now().toFormatedString("dd MMM yyyy");
    });
  }

  Future<int> _apiSaveHeader(SampleEntry entry) async {
    final dt = _parseReceivedDate(entry.receivedDate);
    final crtDate = DateFormat("dd/MM/yyyy").format(dt);

    final body = {
      "CRTORG": _orgIdFallback,
      "CUSTOMERCODE": entry.retailer,
      "CUSTOMERNAME": entry.retailer,
      "CRTDATE": crtDate,
      "NOTE":
      entry.remarks.isEmpty ? "Sample receiving header" : entry.remarks,
      "ASSIGNEE": widget.fromName,
      "USERID": loggedUser.userId.toString(),
    };

    final res = await http.post(
      Uri.parse(_hdrUrl),
      headers: _headers,
      body: jsonEncode(body),
    );

    final j = _safeJson(res.body);

    if (res.statusCode != 200) {
      throw Exception(
        "Header API failed (${res.statusCode}): ${j["message"] ?? j["raw"] ?? res.body}",
      );
    }

    final sc = (j["status_code"] ?? j["STATUS_CODE"])?.toString();
    if (sc != null && sc != "200") {
      throw Exception(
          "Header API error: ${j["message"] ?? j["raw"] ?? res.body}");
    }

    final info = (j["info"] ?? j["INFO"])?.toString().trim();
    final headerId = int.tryParse(info ?? "");
    if (headerId == null) {
      throw Exception(
          "Header API success but 'info' not found: ${j["raw"] ?? res.body}");
    }
    return headerId;
  }














  // Future<Map<String, dynamic>> _apiSaveDetail(
  //     SampleEntry entry, int headerId) async {
  //   final dt = _parseReceivedDate(entry.receivedDate);
  //   final receivingDate = DateFormat("yyyy-MM-dd").format(dt);
  //
  //   final picture =
  //   entry.productImages.isNotEmpty ? entry.productImages.first : null;
  //
  //   final body = {
  //     "p_header_id": headerId,
  //     "p_item_code": entry.sku,
  //     "p_item_name":
  //     entry.productName.isEmpty ? "Sample Item" : entry.productName,
  //     "p_item_description": "",
  //     "p_specifications": "",
  //     "p_purpose_of_sample": "",
  //     "p_jo": "",
  //     "p_qr": "N",
  //     "p_qty": entry.qty,
  //     "p_unit": "PCS",
  //     "p_picture": _fileNameOrEmpty(picture),
  //     "p_packaging_image":
  //     entry.hasPackagingLabel ? _fileNameOrEmpty(entry.packagingImage) : "",
  //     "p_packaging_type":
  //     entry.hasPackagingLabel ? entry.packagingType : "",
  //     "p_track_mark": entry.hasTrackingMark ? "YES" : "NO",
  //     "p_track_mark_image": entry.hasTrackingMark
  //         ? _fileNameOrEmpty(entry.trackingMarkImage)
  //         : "",
  //     "p_previous_locator_id": "",
  //     "p_color_code": "",
  //     "p_current_locator_id": "",
  //     "p_customer_name": entry.retailer,
  //     "p_receiving_date": receivingDate,
  //     "p_product_department": entry.department,
  //     "p_remark": entry.remarks,
  //   };
  //
  //   final res = await http.post(
  //     Uri.parse(_dtlUrl),
  //     headers: _headers,
  //     body: jsonEncode(body),
  //   );
  //
  //   final j = _safeJson(res.body);
  //
  //   if (res.statusCode != 200) {
  //     throw Exception(
  //       "Detail API failed (${res.statusCode}): ${j["message"] ?? j["raw"] ?? res.body}",
  //     );
  //   }
  //
  //   final sc = (j["status_code"] ?? j["STATUS_CODE"])?.toString();
  //   if (sc != null && sc != "200") {
  //     throw Exception(
  //         "Detail API error: ${j["message"] ?? j["raw"] ?? res.body}");
  //   }
  //
  //   return j;
  // }


  Future<Map<String, dynamic>> _apiSaveDetail(
      SampleEntry entry, int headerId) async {
    final dt = _parseReceivedDate(entry.receivedDate);
    final receivingDate = DateFormat("yyyy-MM-dd").format(dt);

    final picture =
    entry.productImages.isNotEmpty ? entry.productImages.first : null;

    final dimensionValue =
    "${entry.dimension} ${entry.dimensionUnit}".trim();

    debugPrint('++++++++++++++Item COde SKU: ${entry.sku}++++++++++++++++++++++++');

    final body = {
      "p_header_id": headerId,
      "p_item_code": entry.sku,
      "p_item_name":
      entry.productName.isEmpty ? "Sample Item" : entry.productName,
      "p_item_description": "",
      "p_specifications": "",
      "p_purpose_of_sample": "",
      "p_jo": "",
      "p_qr": "N",
      "p_qty": entry.qty,
      "p_unit": "PCS",
      "p_picture": _fileNameOrEmpty(picture),
      "p_previous_locator_id": _sampleLocationCtrl.text,
      "p_color_code": "",
      "p_current_locator_id": _sampleLocationCtrl.text,
      "p_customer_name": entry.retailer,
      "p_receiving_date": receivingDate,
      "p_product_department": entry.department,
      "p_packaging_type":
      entry.hasPackagingLabel ? entry.packagingType : "",
      "p_packaging_image":
      entry.hasPackagingLabel ? _fileNameOrEmpty(entry.packagingImage) : "",
      "p_track_mark": entry.hasTrackingMark ? "YES" : "NO",
      "p_track_mark_image":
      entry.hasTrackingMark ? _fileNameOrEmpty(entry.trackingMarkImage) : "",
      "p_remark": entry.remarks,

      // ✅ newly added
      "p_weight": "${entry.weight} ${entry.weightUnit}".trim(),
      "p_dimention": dimensionValue,
    };

    final res = await http.post(
      Uri.parse(_dtlUrl),
      headers: _headers,
      body: jsonEncode(body),
    );

    final j = _safeJson(res.body);

    if (res.statusCode != 200) {
      throw Exception(
        "Detail API failed (${res.statusCode}): ${j["message"] ?? j["raw"] ?? res.body}",
      );
    }

    final sc = (j["status_code"] ?? j["STATUS_CODE"])?.toString();
    if (sc != null && sc != "200") {
      throw Exception(
        "Detail API error: ${j["message"] ?? j["raw"] ?? res.body}",
      );
    }

    return j;
  }








  Future<void> _submit() async {
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return;
    if (!_extraValidation(strict: true)) return;

    setState(() => _submitting = true);

    try {
      final entryForApi = _buildEntry(SampleStatus.complete);

      final headerId = await _apiSaveHeader(entryForApi);
      final detailJson = await _apiSaveDetail(entryForApi, headerId);
      final detailId =
      int.tryParse((detailJson["id"] ?? detailJson["ID"])?.toString() ?? "");

      final savedEntry = _buildEntry(
        SampleStatus.complete,
        idOverride: (detailId ?? headerId).toString(),
        headerId: headerId,
        detailId: detailId,
      );

      setState(() => _history.insert(0, savedEntry));
      _resetForm();

      final labelData = OpmC26LabelData(
        itemCode: entryForApi.sku,
        itemName: entryForApi.productName.isEmpty
            ? "Sample Item"
            : entryForApi.productName,
        retailer: entryForApi.retailer,
        receivedDate: entryForApi.receivedDate,
        qty: entryForApi.qty.toString(),
        uom: "PCS",
        weight: "${entryForApi.weight} ${entryForApi.weightUnit}",
        dimension: "${entryForApi.dimension} ${entryForApi.dimensionUnit}",
        packaging:
        entryForApi.hasPackagingLabel ? entryForApi.packagingType : "N/A",
        headerId: headerId.toString(),
        detailId: (detailId ?? headerId).toString(),
      );

      await OpmC26PdfService.previewAndPrint(labelData);

      AppModal.showCustomModal(
        context,
        content: SuccessMiniSheet(
          headerId: headerId,
          detailId: detailId,
        ),
      );
    } catch (e) {
      _showError(e.toString().replaceAll("Exception: ", ""));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _openDetails(SampleEntry entry) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SampleDetailsSheet(entry: entry),
    );
  }

  Widget _departmentDropdown() {
    return CustomDropdownSearch<JobDept>(
      hintText: _loadingDepartments ? "Loading Department..." : "Department*",
      value: _selectedDepartment,
      enabled:
      !_submitting && !_loadingDepartments && _departmentItems.isNotEmpty,
      items: _departmentItems,
      onChanged: (value) {
        setState(() {
          _selectedDepartment = value;
          _deptCtrl.text = value?.departmentText ?? "";
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: widget.fromName),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          decoration: BoxDecoration(
            color: appTheme.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              onPressed: _submitting ? null : _submit,
              child: Text(
                _submitting ? "Submitting..." : "Submit",
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: RefreshIndicator(
            onRefresh: () async {
              await _fetchCustomers();
              await _fetchDepartments();
            },
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.only(
                top: 8,
                bottom: MediaQuery.of(context).viewInsets.bottom + 90,
              ),
              children: [
                if (_isLoadingMasterData)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: const [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 8),
                        Text("Loading master data..."),
                      ],
                    ),
                  ),

                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      SectionCard(
                        title: "Customer/Retailer",
                        child: Column(
                          children: [
                            CustomDropdownSearch<String>(
                              hintText: "Retailer/Customer *",
                              value: _selectedRetailer,
                              items: _retailerItems,
                              onChanged: (v) => setState(() => _selectedRetailer = v),
                              validator: (v) {
                                if (_loadingCustomers) return "Loading...";
                                if ((v ?? "").trim().isEmpty) {
                                  return "Select Retailer/Customer";
                                }
                                return null;
                              },
                            ),
                            if (_selectedRetailer == "Other") ...[
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  SizedBox(
                                    height: 56,
                                    child: ElevatedButton.icon(
                                      onPressed: _openAddCustomerDialog,
                                      icon: const Icon(Icons.add,
                                          color: Colors.white, size: 18),
                                      label: const Text(
                                        "Add",
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: CommonTextFieldWidget(
                                    controller: _sampleLocationCtrl,
                                    labelText: "Sample Location",
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 1,
                                  child: MiniDatePickerField(
                                    label: "Date *",
                                    value: _receivedDateCtrl.text,
                                    onTap: _pickReceivedDate,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SectionCard(
                        title: "SKU/UPC/VSN",
                        child: Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: CommonTextFieldWidget(
                                    controller: _nameCtrl,
                                    labelText: "Product Name",
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Expanded(child: _departmentDropdown()),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: CommonTextFieldWidget(
                                    controller: _skuCtrl,
                                    labelText: "Product Code",
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                        RegExp(r'[a-zA-Z0-9\-\_\/\.\s]'),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: CommonTextFieldWidget(
                                    controller: _qtyCtrl,
                                    labelText: "QTY *",
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                        RegExp(r'(^\d*\.?\d{0,2})'),
                                      ),
                                    ],
                                    validator: (v) {
                                      if ((v ?? "").trim().isEmpty) {
                                        return "Enter qty";
                                      }
                                      final n = num.tryParse(v!.trim());
                                      if (n == null || n <= 0) {
                                        return "Invalid qty";
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SectionCard(
                        title: "Specifications",
                        child: Column(
                          children: [
                            MultiImagePicker(
                              files: _productImages,
                              onAdd: _pickProductImages,
                              onRemoveAt: (i) => setState(() => _productImages.removeAt(i)),
                              thumbWidth: 110,
                              thumbHeight: 68,
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: CommonTextFieldWidget(
                                    controller: _weightCtrl,
                                    labelText: "Product Weight *",
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                        RegExp(r'(^\d*\.?\d{0,3})'),
                                      ),
                                    ],
                                    validator: (v) {
                                      if ((v ?? "").trim().isEmpty) {
                                        return "Enter weight";
                                      }
                                      final n = num.tryParse(v!.trim());
                                      if (n == null || n <= 0) {
                                        return "Invalid weight";
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: CustomDropdownSearch<String>(
                                    hintText: "Unit *",
                                    value: _selectedWeightUnit,
                                    items: _weightUnits,
                                    onChanged: (v) => setState(() => _selectedWeightUnit = v),
                                    validator: (v) =>
                                    (v ?? "").isEmpty ? "Select unit" : null,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            FormField<String>(
                              validator: (_) =>
                              (_selectedLength ?? "").isEmpty ||
                                  (_selectedWidth ?? "").isEmpty ||
                                  (_selectedHeight ?? "").isEmpty
                                  ? "Select dimension"
                                  : null,
                              builder: (field) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: _dimensionField(
                                            label: "L",
                                            value: _selectedLength,
                                            onTap: () async {
                                              await _pickLength();
                                              field.validate();
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        const Padding(
                                          padding: EdgeInsets.only(top: 18),
                                          child: Text(
                                            "x",
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: _dimensionField(
                                            label: "W",
                                            value: _selectedWidth,
                                            onTap: () async {
                                              await _pickWidth();
                                              field.validate();
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        const Padding(
                                          padding: EdgeInsets.only(top: 18),
                                          child: Text(
                                            "x",
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: _dimensionField(
                                            label: "H",
                                            value: _selectedHeight,
                                            onTap: () async {
                                              await _pickHeight();
                                              field.validate();
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (field.errorText != null)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                            top: 6, left: 4),
                                        child: Text(
                                          field.errorText!,
                                          style: const TextStyle(
                                            color: Colors.red,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),

                            const SizedBox(height: 8),
                            CustomDropdownSearch<String>(
                              hintText: "Dimension Unit *",
                              value: _selectedDimensionUnit,
                              items: _dimensionUnits,
                              onChanged: (v) =>
                                  setState(() => _selectedDimensionUnit = v),
                              validator: (v) =>
                              (v ?? "").isEmpty ? "Select unit" : null,
                            ),
                          ],
                        ),
                      ),

                      SectionCard(
                        title: "Packaging & Label",
                        child: Column(
                          children: [
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              value: _hasPackagingLabel,
                              onChanged: (v) {
                                setState(() {
                                  _hasPackagingLabel = v ?? false;
                                  if (!_hasPackagingLabel) {
                                    _clearPackagingSelection();
                                  }
                                });
                              },
                              title: const Text(
                                "Packaging and Label",
                                style: TextStyle(fontSize: 15),
                              ),
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                            if (_hasPackagingLabel) ...[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: FormField<List<String>>(
                                      key: _packagingFieldKey,
                                      initialValue: _selectedPackagings,
                                      validator: (values) {
                                        if (_hasPackagingLabel &&
                                            (values == null || values.isEmpty)) {
                                          return "Select packaging type";
                                        }
                                        if (_hasPackagingLabel &&
                                            (values ?? const [])
                                                .contains("Other")) {
                                          return 'Tap "Add" to create/select type';
                                        }
                                        return null;
                                      },
                                      builder: (field) {
                                        return Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            InputDecorator(
                                              decoration: InputDecoration(
                                                labelText: "Packaging Type *",
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                  BorderRadius.circular(12),
                                                ),
                                                errorText: field.errorText,
                                                contentPadding:
                                                const EdgeInsets.symmetric(
                                                  horizontal: 12,
                                                  vertical: 12,
                                                ),
                                              ),
                                              child: Wrap(
                                                spacing: 8,
                                                runSpacing: 8,
                                                children:
                                                _packagingOptions.map((opt) {
                                                  final selected =
                                                  _selectedPackagings
                                                      .contains(opt);

                                                  return InkWell(
                                                    borderRadius:
                                                    BorderRadius.circular(
                                                        10),
                                                    onTap: () {
                                                      setState(() {
                                                        if (selected) {
                                                          _selectedPackagings
                                                              .remove(opt);
                                                        } else {
                                                          _selectedPackagings
                                                              .add(opt);
                                                        }
                                                      });
                                                      field.didChange(
                                                        List<String>.from(
                                                            _selectedPackagings),
                                                      );
                                                    },
                                                    child: Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 8,
                                                        vertical: 6,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                        BorderRadius
                                                            .circular(10),
                                                        border: Border.all(
                                                            color:
                                                            Colors.black12),
                                                      ),
                                                      child: Row(
                                                        mainAxisSize:
                                                        MainAxisSize.min,
                                                        children: [
                                                          Checkbox(
                                                            value: selected,
                                                            onChanged: (v) {
                                                              setState(() {
                                                                if (v == true) {
                                                                  _selectedPackagings
                                                                      .add(opt);
                                                                } else {
                                                                  _selectedPackagings
                                                                      .remove(
                                                                      opt);
                                                                }
                                                              });
                                                              field.didChange(
                                                                List<String>.from(
                                                                  _selectedPackagings,
                                                                ),
                                                              );
                                                            },
                                                          ),
                                                          Text(opt),
                                                        ],
                                                      ),
                                                    ),
                                                  );
                                                }).toList(),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  TapImagePicker(
                                    file: _packagingImage,
                                    onTap: _pickPackagingImage,
                                    width: 90,
                                    height: 56,
                                  ),
                                ],
                              ),
                              if (_selectedPackagings.contains("Other")) ...[
                                const SizedBox(height: 8),
                                SizedBox(
                                  height: 56,
                                  child: ElevatedButton.icon(
                                    onPressed: _openAddPackagingDialog,
                                    icon: const Icon(Icons.add,
                                        color: Colors.white, size: 18),
                                    label: const Text(
                                      "Add",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ],
                        ),
                      ),

                      SectionCard(
                        title: "Tracking Mark",
                        child: Column(
                          children: [
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              value: _hasTrackingMark,
                              onChanged: (v) {
                                setState(() {
                                  _hasTrackingMark = v ?? false;
                                  if (!_hasTrackingMark) {
                                    _trackingMarkImage = null;
                                  }
                                });
                              },
                              title: const Text(
                                "Is there a tracking mark on the product?(Select Tick mark if Yes)",
                                style: TextStyle(fontSize: 15),
                              ),
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                            if (_hasTrackingMark) ...[
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      "Upload Tracking Mark Image *",
                                      style: textTheme.bodySmall!.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  TapImagePicker(
                                    file: _trackingMarkImage,
                                    onTap: _pickTrackingMarkImage,
                                    width: 90,
                                    height: 56,
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),

                      SectionCard(
                        title: "Remarks / Notes (If required)",
                        child: CommonTextFieldWidget(
                          controller: _remarksCtrl,
                          labelText: "Remarks (Optional)",
                          maxLines: 3,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),
                HistorySection(history: _history, onTap: _openDetails),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}