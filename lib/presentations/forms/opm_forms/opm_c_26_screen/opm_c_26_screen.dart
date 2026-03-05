//
//
// import 'dart:convert';
// import 'dart:io';
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:http/http.dart' as http;
// import 'package:intl/intl.dart';
//
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
// import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
// import 'package:pran_rfl_erp/core/extentions/extentions.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/app_modal.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
//
// import 'model/sample_entry.dart';
// import 'widget/add_customer_dialog.dart';
//
// import 'widget/add_package_dialog.dart';
// import 'widget/history_section.dart';
// import 'widget/mini_date_picker.dart';
// import 'widget/multiple_image_picker.dart';
// import 'widget/opm_c26_pdf_service.dart';
// import 'widget/sample_detail_sheet.dart';
// import 'widget/section_card.dart';
// import 'widget/success_mini_sheet.dart';
// import 'widget/tap_image_picker.dart';
//
//
// class OpmC26Screen extends StatelessWidget {
//   const OpmC26Screen({super.key, required this.fromName});
//   static const String routeName = "OPM-C-26-SCREEN";
//   static const String routePath = "/OPM-C-26-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return OpmC26ScreenBody(fromName: fromName);
//   }
// }
//
// /// ------------------------------
// /// ✅ Local History Model
// /// ------------------------------
// enum SampleStatus { draft, complete }
//
//
//
//
//
//
//
// class OpmC26ScreenBody extends StatefulWidget {
//   const OpmC26ScreenBody({super.key, required this.fromName});
//   final String fromName;
//
//   @override
//   State<OpmC26ScreenBody> createState() => _OpmC26ScreenBodyState();
// }
//
// class _OpmC26ScreenBodyState extends State<OpmC26ScreenBody> {
//   late UserInfoModel loggedUser;
//
//   // ✅ API constants
//   static const int _orgId = 101;
//   static const int _userId = 506618;
//
//   static const String _hdrUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/opm/batch/smplColHdrSave";
//   static const String _dtlUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/opm/batch/smplColHdrDtlSave";
//
//   // ✅ Customer list + create + packaging type list + create (same endpoint)
//   static const String _customerApiUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/Sample_Customer/create_scustomer";
//
//   static const Map<String, String> _headers = {
//     "Content-Type": "application/json",
//     "Accept": "application/json",
//   };
//
//   // Form keys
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
//   late TextEditingController _dimensionCtrl;
//
//   late TextEditingController _remarksCtrl;
//
//   // ✅ Retailer dropdown (API)
//   List<String> _retailerItems = ["Other"];
//   bool _loadingCustomers = false;
//   String? _selectedRetailer;
//   late TextEditingController _retailerOtherCtrl; // kept for compatibility
//
//   // Weight unit / Dimension unit
//   final List<String> _weightUnits = const ["gm", "lbs", "oz"];
//   String? _selectedWeightUnit;
//
//   final List<String> _dimensionUnits = const ["Inch", "cm"];
//   String? _selectedDimensionUnit;
//
//   // ✅ Packaging options (multi-select) - from API (packtp_data)
//   List<String> _packagingOptions = ["Other"]; // fallback
//   final List<String> _selectedPackagings = [];
//
//   /// ✅ Packaging checkbox
//   bool _hasPackagingLabel = false;
//
//   /// ✅ Tracking mark checkbox + image
//   bool _hasTrackingMark = false;
//   XFile? _trackingMarkImage;
//
//   // Images
//   final ImagePicker _picker = ImagePicker();
//   final List<XFile> _productImages = [];
//   XFile? _packagingImage;
//
//   // History list
//   final List<SampleEntry> _history = [];
//
//   bool _submitting = false;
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
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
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
//     _dimensionCtrl = TextEditingController();
//
//     _remarksCtrl = TextEditingController();
//
//     _retailerOtherCtrl = TextEditingController();
//
//     // ✅ Auto today (but selectable)
//     _receivedDateCtrl.text = DateTime.now().toFormatedString("dd MMM yyyy");
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _fetchCustomers();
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
//     _dimensionCtrl.dispose();
//
//     _remarksCtrl.dispose();
//
//     _retailerOtherCtrl.dispose();
//
//     super.dispose();
//   }
//
//   // ------------------------------
//   // ✅ Helpers (date + json + filename)
//   // ------------------------------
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
//   // ------------------------------
//   // ✅ Cleaners (customer + pack type)
//   // ------------------------------
//   String _cleanCustomerName(dynamic v) {
//     var s = (v ?? "").toString().trim();
//     if (s.isEmpty) return "";
//
//     // API এ "\"DHL\"" এর মত আসলে jsonDecode করলে "DHL" পাওয়া যায়
//     try {
//       final decoded = jsonDecode(s);
//       if (decoded is String) s = decoded.trim();
//     } catch (_) {}
//
//     // fallback: surrounding quote remove
//     if (s.length >= 2 && s.startsWith('"') && s.endsWith('"')) {
//       s = s.substring(1, s.length - 1).trim();
//     }
//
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
//
//     return s.trim();
//   }
//
//   // ------------------------------
//   // ✅ Master list from API (cust_data + packtp_data)
//   // ------------------------------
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
//       // -------------------------
//       // ✅ Customers (cust_data)
//       // -------------------------
//       final List custData =
//       (j["cust_data"] is List) ? (j["cust_data"] as List) : [];
//
//       custData.sort((a, b) {
//         final sa = int.tryParse(
//             (a is Map ? a["SL"] : null)?.toString() ?? "") ??
//             0;
//         final sb = int.tryParse(
//             (b is Map ? b["SL"] : null)?.toString() ?? "") ??
//             0;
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
//       // -------------------------
//       // ✅ Packaging Types (packtp_data)
//       // -------------------------
//       final List packData =
//       (j["packtp_data"] is List) ? (j["packtp_data"] as List) : [];
//
//       packData.sort((a, b) {
//         final sa = int.tryParse(
//             (a is Map ? a["SL"] : null)?.toString() ?? "") ??
//             0;
//         final sb = int.tryParse(
//             (b is Map ? b["SL"] : null)?.toString() ?? "") ??
//             0;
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
//       // ✅ Always keep "Other" at end (if not exists)
//       if (!packNames.any((e) => e.toLowerCase() == "other")) {
//         packNames.add("Other");
//       }
//
//       setState(() {
//         _retailerItems = [...custNames, "Other"];
//         _packagingOptions = packNames.isEmpty ? ["Other"] : packNames;
//
//         // Keep selection valid
//         if (_selectedRetailer != null &&
//             !_retailerItems.contains(_selectedRetailer)) {
//           _selectedRetailer = null;
//         }
//
//         // Remove invalid selected packagings (if list changed)
//         _selectedPackagings.removeWhere((p) => !_packagingOptions.contains(p));
//       });
//
//       // ✅ sync FormField value (important when selection changes outside tap)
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
//   // ------------------------------
//   // ✅ Customer create (POST multipart/form-data)
//   // ------------------------------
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
//   // ------------------------------
//   // ✅ Packaging type create (POST multipart/form-data)
//   // ------------------------------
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
//           // ✅ auto-select newly created customer (if exists in list)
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
//           // ✅ auto-select newly created pack type (remove "Other")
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
//   // ------------------------------
//   // ✅ Image pickers
//   // ------------------------------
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
//   void _clearPackagingSelection() {
//     _selectedPackagings.clear();
//     _packagingImage = null;
//     _packagingFieldKey.currentState?.didChange(const []);
//   }
//
//   bool _extraValidation({required bool strict}) {
//     // Retailer required
//     if ((_selectedRetailer ?? "").trim().isEmpty) {
//       _showError("Select Retailer/Customer Name");
//       return false;
//     }
//
//     // If Other selected -> must create then select from list (don't allow submit)
//     if (strict && _selectedRetailer == "Other") {
//       _showError('Please tap "Add" to create customer, then select it from list.');
//       return false;
//     }
//
//     // ✅ Packaging required only when checkbox ON (and strict submit)
//     if (strict && _hasPackagingLabel) {
//       if (_selectedPackagings.isEmpty) {
//         _showError("Select Packaging Type");
//         return false;
//       }
//
//       // ✅ If Other selected -> must add new pack type then select it
//       if (_selectedPackagings.contains("Other")) {
//         _showError('Other selected. Please tap "Add" and create/select a packaging type.');
//         return false;
//       }
//     }
//
//     // ✅ Tracking mark image required only when YES (strict submit)
//     if (strict && _hasTrackingMark) {
//       if (_trackingMarkImage == null) {
//         _showError("Upload Tracking Mark Image");
//         return false;
//       }
//     }
//
//     // Minimal for Draft
//     if (!strict) return true;
//
//     // Strict for Submit
//     if (_productImages.isEmpty) {
//       _showError("Upload at least 1 Product Image");
//       return false;
//     }
//     if ((_selectedWeightUnit ?? "").isEmpty) {
//       _showError("Select weight unit (gm/lbs/oz)");
//       return false;
//     }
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
//
//     for (final p in _selectedPackagings) {
//       final s = p.trim();
//       if (s.isEmpty) continue;
//       if (s.toLowerCase() == "other") continue; // submit blocked by validation
//       list.add(s);
//     }
//
//     // dedupe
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
//     return SampleEntry(
//       id: idOverride ?? DateTime.now().microsecondsSinceEpoch.toString(),
//       createdAt: DateTime.now(),
//       receivedDate: _receivedDateCtrl.text.trim(),
//       retailer: retailer,
//       sampleLocation: _sampleLocationCtrl.text.trim(),
//       sku: _skuCtrl.text.trim(),
//       department: _deptCtrl.text.trim(),
//       productName: _nameCtrl.text.trim(),
//       qty: num.tryParse(_qtyCtrl.text.trim()) ?? 0,
//       weight: num.tryParse(_weightCtrl.text.trim()) ?? 0,
//       weightUnit: _selectedWeightUnit ?? "",
//       dimension: _dimensionCtrl.text.trim(),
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
//       _deptCtrl.clear();
//       _nameCtrl.clear();
//       _qtyCtrl.clear();
//
//       _weightCtrl.clear();
//       _selectedWeightUnit = null;
//
//       _dimensionCtrl.clear();
//       _selectedDimensionUnit = null;
//
//       // ✅ packaging reset
//       _hasPackagingLabel = false;
//       _clearPackagingSelection();
//
//       // ✅ tracking reset
//       _hasTrackingMark = false;
//       _trackingMarkImage = null;
//
//       _productImages.clear();
//
//       _remarksCtrl.clear();
//
//       _receivedDateCtrl.text = DateTime.now().toFormatedString("dd MMM yyyy");
//     });
//   }
//
//   void _saveDraft() {
//     final ok = _formKey.currentState?.validate() ?? false;
//     if (!ok) return;
//     if (!_extraValidation(strict: false)) return;
//
//     final entry = _buildEntry(SampleStatus.draft);
//     setState(() => _history.insert(0, entry));
//     _resetForm();
//   }
//
//   // ------------------------------
//   // ✅ API calls (Header -> Detail)
//   // ------------------------------
//   Future<int> _apiSaveHeader(SampleEntry entry) async {
//     final dt = _parseReceivedDate(entry.receivedDate);
//     final crtDate = DateFormat("dd/MM/yyyy").format(dt);
//
//     final body = {
//       "CRTORG": _orgId,
//       "CUSTOMERCODE": entry.retailer,
//       "CUSTOMERNAME": entry.retailer,
//       "CRTDATE": crtDate,
//       "NOTE": entry.remarks.isEmpty ? "Sample receiving header" : entry.remarks,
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
//           "Header API failed (${res.statusCode}): ${j["message"] ?? j["raw"] ?? res.body}");
//     }
//
//     final sc = (j["status_code"] ?? j["STATUS_CODE"])?.toString();
//     if (sc != null && sc != "200") {
//       throw Exception("Header API error: ${j["message"] ?? j["raw"] ?? res.body}");
//     }
//
//     final info = (j["info"] ?? j["INFO"])?.toString().trim();
//     final headerId = int.tryParse(info ?? "");
//     if (headerId == null) {
//       throw Exception("Header API success but 'info' not found: ${j["raw"] ?? res.body}");
//     }
//     return headerId;
//   }
//
//   Future<Map<String, dynamic>> _apiSaveDetail(SampleEntry entry, int headerId) async {
//     final dt = _parseReceivedDate(entry.receivedDate);
//     final receivingDate = DateFormat("yyyy-MM-dd").format(dt);
//
//     final picture = entry.productImages.isNotEmpty ? entry.productImages.first : null;
//
//     final body = {
//       "p_header_id": headerId,
//
//       "p_item_code": entry.sku,
//       "p_item_name": entry.productName.isEmpty ? "Sample Item" : entry.productName,
//
//       "p_item_description": "",
//       "p_specifications": "",
//       "p_purpose_of_sample": "",
//       "p_jo": "",
//       "p_qr": "N",
//
//       "p_qty": entry.qty,
//       "p_unit": "PCS",
//
//       "p_picture": _fileNameOrEmpty(picture),
//
//       // ✅ Packaging only if enabled, else blank
//       "p_packaging_image": entry.hasPackagingLabel ? _fileNameOrEmpty(entry.packagingImage) : "",
//       "p_packaging_type": entry.hasPackagingLabel ? entry.packagingType : "",
//
//       // ✅ Tracking mark
//       "p_track_mark": entry.hasTrackingMark ? "YES" : "NO",
//       "p_track_mark_image": entry.hasTrackingMark ? _fileNameOrEmpty(entry.trackingMarkImage) : "",
//
//       "p_previous_locator_id": "",
//       "p_color_code": "",
//       "p_current_locator_id": "",
//
//       "p_customer_name": entry.retailer,
//       "p_receiving_date": receivingDate,
//       "p_product_department": entry.department,
//
//       "p_remark": entry.remarks,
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
//           "Detail API failed (${res.statusCode}): ${j["message"] ?? j["raw"] ?? res.body}");
//     }
//
//     final sc = (j["status_code"] ?? j["STATUS_CODE"])?.toString();
//     if (sc != null && sc != "200") {
//       throw Exception("Detail API error: ${j["message"] ?? j["raw"] ?? res.body}");
//     }
//
//     return j;
//   }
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
//
//       final detailJson = await _apiSaveDetail(entryForApi, headerId);
//       final detailId = int.tryParse((detailJson["id"] ?? detailJson["ID"])?.toString() ?? "");
//
//       final savedEntry = _buildEntry(
//         SampleStatus.complete,
//         idOverride: (detailId ?? headerId).toString(),
//         headerId: headerId,
//         detailId: detailId,
//       );
//
//       setState(() => _history.insert(0, savedEntry));
//
//       _resetForm();
//
//       // ✅ Build label data for print
//       final labelData = OpmC26LabelData(
//         itemCode: entryForApi.sku,
//         itemName: entryForApi.productName.isEmpty ? "Sample Item" : entryForApi.productName,
//         retailer: entryForApi.retailer,
//         receivedDate: entryForApi.receivedDate,
//         qty: entryForApi.qty.toString(),
//         uom: "PCS",
//         weight: "${entryForApi.weight} ${entryForApi.weightUnit}",
//         dimension: "${entryForApi.dimension} ${entryForApi.dimensionUnit}",
//         packaging: entryForApi.hasPackagingLabel ? entryForApi.packagingType : "N/A",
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
//             onRefresh: _fetchCustomers,
//             child: ListView(
//               keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
//               padding: EdgeInsets.only(
//                 top: 8,
//                 bottom: MediaQuery.of(context).viewInsets.bottom + 90,
//               ),
//               children: [
//                 if (_loadingCustomers)
//                   Padding(
//                     padding: const EdgeInsets.only(bottom: 8),
//                     child: Row(
//                       children: const [
//                         SizedBox(
//                             width: 16,
//                             height: 16,
//                             child: CircularProgressIndicator(strokeWidth: 2)),
//                         SizedBox(width: 8),
//                         Text("Loading master data..."),
//                       ],
//                     ),
//                   ),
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
//                                 if ((v ?? "").trim().isEmpty) return "Select Retailer/Customer";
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
//                                       icon: const Icon(Icons.add, color: Colors.white, size: 18),
//                                       label: const Text("Add",
//                                           style: TextStyle(color: Colors.white)),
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
//                       SectionCard(
//                         title: "SKU/UPC/VSN",
//                         child: Column(
//                           children: [
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: CommonTextFieldWidget(
//                                     controller: _nameCtrl,
//                                     labelText: "Product Name",
//                                   ),
//                                 ),
//                                 const SizedBox(width: 5),
//                                 Expanded(
//                                   child: CommonTextFieldWidget(
//                                     controller: _deptCtrl,
//                                     labelText: "Department",
//                                   ),
//                                 ),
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
//                                           RegExp(r'(^\d*\.?\d{0,2})')),
//                                     ],
//                                     validator: (v) {
//                                       if ((v ?? "").trim().isEmpty) return "Enter qty";
//                                       final n = num.tryParse(v!.trim());
//                                       if (n == null || n <= 0) return "Invalid qty";
//                                       return null;
//                                     },
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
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
//                                           RegExp(r'(^\d*\.?\d{0,3})')),
//                                     ],
//                                     validator: (v) {
//                                       if ((v ?? "").trim().isEmpty) return "Enter weight";
//                                       final n = num.tryParse(v!.trim());
//                                       if (n == null || n <= 0) return "Invalid weight";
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
//                                     validator: (v) => (v ?? "").isEmpty ? "Select unit" : null,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 8),
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: CommonTextFieldWidget(
//                                     controller: _dimensionCtrl,
//                                     labelText: "Product Dimension *",
//                                     validator: (v) {
//                                       if ((v ?? "").trim().isEmpty) return "Enter dimension";
//                                       return null;
//                                     },
//                                   ),
//                                 ),
//                                 const SizedBox(width: 8),
//                                 Expanded(
//                                   child: CustomDropdownSearch<String>(
//                                     hintText: "Unit *",
//                                     value: _selectedDimensionUnit,
//                                     items: _dimensionUnits,
//                                     onChanged: (v) => setState(() => _selectedDimensionUnit = v),
//                                     validator: (v) => (v ?? "").isEmpty ? "Select unit" : null,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//
//                       /// ✅ Packaging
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
//                               title: const Text("Packaging and Label", style: TextStyle(fontSize: 15)),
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
//                                         if (_hasPackagingLabel && (values == null || values.isEmpty)) {
//                                           return "Select packaging type";
//                                         }
//                                         if (_hasPackagingLabel &&
//                                             (values ?? const []).contains("Other")) {
//                                           return 'Tap "Add" to create/select type';
//                                         }
//                                         return null;
//                                       },
//                                       builder: (field) {
//                                         return Column(
//                                           crossAxisAlignment: CrossAxisAlignment.start,
//                                           children: [
//                                             InputDecorator(
//                                               decoration: InputDecoration(
//                                                 labelText: "Packaging Type *",
//                                                 border: OutlineInputBorder(
//                                                   borderRadius: BorderRadius.circular(12),
//                                                 ),
//                                                 errorText: field.errorText,
//                                                 contentPadding:
//                                                 const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//                                               ),
//                                               child: Wrap(
//                                                 spacing: 8,
//                                                 runSpacing: 8,
//                                                 children: _packagingOptions.map((opt) {
//                                                   final selected = _selectedPackagings.contains(opt);
//
//                                                   return InkWell(
//                                                     borderRadius: BorderRadius.circular(10),
//                                                     onTap: () {
//                                                       setState(() {
//                                                         if (selected) {
//                                                           _selectedPackagings.remove(opt);
//                                                         } else {
//                                                           _selectedPackagings.add(opt);
//                                                         }
//                                                       });
//                                                       field.didChange(List<String>.from(_selectedPackagings));
//                                                     },
//                                                     child: Container(
//                                                       padding:
//                                                       const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//                                                       decoration: BoxDecoration(
//                                                         borderRadius: BorderRadius.circular(10),
//                                                         border: Border.all(color: Colors.black12),
//                                                       ),
//                                                       child: Row(
//                                                         mainAxisSize: MainAxisSize.min,
//                                                         children: [
//                                                           Checkbox(
//                                                             value: selected,
//                                                             onChanged: (v) {
//                                                               setState(() {
//                                                                 if (v == true) {
//                                                                   _selectedPackagings.add(opt);
//                                                                 } else {
//                                                                   _selectedPackagings.remove(opt);
//                                                                 }
//                                                               });
//                                                               field.didChange(
//                                                                   List<String>.from(_selectedPackagings));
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
//                                     icon: const Icon(Icons.add, color: Colors.white, size: 18),
//                                     label: const Text("Add",
//                                         style: TextStyle(color: Colors.white)),
//                                   ),
//                                 ),
//                               ],
//                             ],
//                           ],
//                         ),
//                       ),
//
//                       /// ✅ Tracking Mark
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

























import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

// ✅ project imports
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
import 'package:pran_rfl_erp/core/extentions/extentions.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/app_modal.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

// ✅ same pattern as InvC15
import 'package:pran_rfl_erp/global_blocs/bloc/user_org_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';

// ✅ local files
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

class OpmC26Screen extends StatelessWidget {
  const OpmC26Screen({super.key, required this.fromName});
  static const String routeName = "OPM-C-26-SCREEN";
  static const String routePath = "/OPM-C-26-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    // ✅ EXACT same as InvC15 (selected org store)
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => VariableStateHandlerCubit<UserOrg>()),
      ],
      child: OpmC26ScreenBody(fromName: fromName),
    );
  }
}

/// ------------------------------
/// ✅ Local History Model
/// ------------------------------
enum SampleStatus { draft, complete }

class OpmC26ScreenBody extends StatefulWidget {
  const OpmC26ScreenBody({super.key, required this.fromName});
  final String fromName;

  @override
  State<OpmC26ScreenBody> createState() => _OpmC26ScreenBodyState();
}

class _OpmC26ScreenBodyState extends State<OpmC26ScreenBody> {
  late UserInfoModel loggedUser;

  // ✅ fallback orgId (used if somehow org not selected)
  static const int _orgIdFallback = 101;
  static const int _userId = 506618;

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
  late TextEditingController _deptCtrl; // ✅ now it will hold selected org text
  late TextEditingController _nameCtrl;
  late TextEditingController _qtyCtrl;

  late TextEditingController _weightCtrl;
  late TextEditingController _dimensionCtrl;
  late TextEditingController _remarksCtrl;

  // ✅ Retailer dropdown (API)
  List<String> _retailerItems = ["Other"];
  bool _loadingCustomers = false;
  String? _selectedRetailer;
  late TextEditingController _retailerOtherCtrl;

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
    _dimensionCtrl = TextEditingController();
    _remarksCtrl = TextEditingController();

    _retailerOtherCtrl = TextEditingController();

    _receivedDateCtrl.text = DateTime.now().toFormatedString("dd MMM yyyy");

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchCustomers();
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
    _dimensionCtrl.dispose();
    _remarksCtrl.dispose();
    _retailerOtherCtrl.dispose();

    super.dispose();
  }

  /// ✅ selected org getter (InvC15 style)
  UserOrg? get _selectedOrg =>
      context.read<VariableStateHandlerCubit<UserOrg>>().state;

  /// ✅ safe display text for org (avoid model field mismatch)
  String _orgToText(UserOrg org) {
    try {
      final dynamic d = org;
      final v = d.organizationName;
      if (v != null) return v.toString().trim();
    } catch (_) {}
    return org.toString().trim();
  }

  int _orgIdForApi() {
    final o = _selectedOrg;
    return o?.organizationId ?? _orgIdFallback;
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

        _selectedPackagings
            .removeWhere((p) => !_packagingOptions.contains(p));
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

  void _clearPackagingSelection() {
    _selectedPackagings.clear();
    _packagingImage = null;
    _packagingFieldKey.currentState?.didChange(const []);
  }

  bool _extraValidation({required bool strict}) {
    // ✅ Department == Organization => must select org (even for draft)
    final selectedOrg = _selectedOrg;
    if (selectedOrg == null) {
      _showError("Select Department/Organization");
      return false;
    }

    // keep deptCtrl synced
    _deptCtrl.text = _orgToText(selectedOrg);

    if ((_selectedRetailer ?? "").trim().isEmpty) {
      _showError("Select Retailer/Customer Name");
      return false;
    }

    if (strict && _selectedRetailer == "Other") {
      _showError('Please tap "Add" to create customer, then select it from list.');
      return false;
    }

    if (strict && _hasPackagingLabel) {
      if (_selectedPackagings.isEmpty) {
        _showError("Select Packaging Type");
        return false;
      }
      if (_selectedPackagings.contains("Other")) {
        _showError('Other selected. Please tap "Add" and create/select a packaging type.');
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

    // ✅ dept/org text ensured by _extraValidation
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
      dimension: _dimensionCtrl.text.trim(),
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

      _dimensionCtrl.clear();
      _selectedDimensionUnit = null;

      _hasPackagingLabel = false;
      _clearPackagingSelection();

      _hasTrackingMark = false;
      _trackingMarkImage = null;

      _productImages.clear();
      _remarksCtrl.clear();

      _deptCtrl.clear(); // ✅ org text
      // ✅ clear selected org cubit (like reset)
      try {
        (context.read<VariableStateHandlerCubit<UserOrg>>() as dynamic).update(null);
      } catch (_) {}

      _receivedDateCtrl.text = DateTime.now().toFormatedString("dd MMM yyyy");
    });
  }

  Future<int> _apiSaveHeader(SampleEntry entry) async {
    final dt = _parseReceivedDate(entry.receivedDate);
    final crtDate = DateFormat("dd/MM/yyyy").format(dt);

    final body = {
      // ✅ selected org id (InvC15 style)
      "CRTORG": _orgIdForApi(),

      "CUSTOMERCODE": entry.retailer,
      "CUSTOMERNAME": entry.retailer,
      "CRTDATE": crtDate,
      "NOTE": entry.remarks.isEmpty ? "Sample receiving header" : entry.remarks,
      "ASSIGNEE": widget.fromName,
      "USERID": _userId,
    };

    final res = await http.post(
      Uri.parse(_hdrUrl),
      headers: _headers,
      body: jsonEncode(body),
    );

    final j = _safeJson(res.body);

    if (res.statusCode != 200) {
      throw Exception(
          "Header API failed (${res.statusCode}): ${j["message"] ?? j["raw"] ?? res.body}");
    }

    final sc = (j["status_code"] ?? j["STATUS_CODE"])?.toString();
    if (sc != null && sc != "200") {
      throw Exception("Header API error: ${j["message"] ?? j["raw"] ?? res.body}");
    }

    final info = (j["info"] ?? j["INFO"])?.toString().trim();
    final headerId = int.tryParse(info ?? "");
    if (headerId == null) {
      throw Exception("Header API success but 'info' not found: ${j["raw"] ?? res.body}");
    }
    return headerId;
  }

  Future<Map<String, dynamic>> _apiSaveDetail(SampleEntry entry, int headerId) async {
    final dt = _parseReceivedDate(entry.receivedDate);
    final receivingDate = DateFormat("yyyy-MM-dd").format(dt);

    final picture = entry.productImages.isNotEmpty ? entry.productImages.first : null;

    final body = {
      "p_header_id": headerId,

      "p_item_code": entry.sku,
      "p_item_name": entry.productName.isEmpty ? "Sample Item" : entry.productName,

      "p_item_description": "",
      "p_specifications": "",
      "p_purpose_of_sample": "",
      "p_jo": "",
      "p_qr": "N",

      "p_qty": entry.qty,
      "p_unit": "PCS",

      "p_picture": _fileNameOrEmpty(picture),

      "p_packaging_image": entry.hasPackagingLabel ? _fileNameOrEmpty(entry.packagingImage) : "",
      "p_packaging_type": entry.hasPackagingLabel ? entry.packagingType : "",

      "p_track_mark": entry.hasTrackingMark ? "YES" : "NO",
      "p_track_mark_image": entry.hasTrackingMark ? _fileNameOrEmpty(entry.trackingMarkImage) : "",

      "p_previous_locator_id": "",
      "p_color_code": "",
      "p_current_locator_id": "",

      "p_customer_name": entry.retailer,
      "p_receiving_date": receivingDate,

      // ✅ Department == Org text
      "p_product_department": entry.department,

      "p_remark": entry.remarks,
    };

    final res = await http.post(
      Uri.parse(_dtlUrl),
      headers: _headers,
      body: jsonEncode(body),
    );

    final j = _safeJson(res.body);

    if (res.statusCode != 200) {
      throw Exception(
          "Detail API failed (${res.statusCode}): ${j["message"] ?? j["raw"] ?? res.body}");
    }

    final sc = (j["status_code"] ?? j["STATUS_CODE"])?.toString();
    if (sc != null && sc != "200") {
      throw Exception("Detail API error: ${j["message"] ?? j["raw"] ?? res.body}");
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
        itemName: entryForApi.productName.isEmpty ? "Sample Item" : entryForApi.productName,
        retailer: entryForApi.retailer,
        receivedDate: entryForApi.receivedDate,
        qty: entryForApi.qty.toString(),
        uom: "PCS",
        weight: "${entryForApi.weight} ${entryForApi.weightUnit}",
        dimension: "${entryForApi.dimension} ${entryForApi.dimensionUnit}",
        packaging: entryForApi.hasPackagingLabel ? entryForApi.packagingType : "N/A",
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

  /// ✅ Department (Organization) dropdown: EXACT same as InvC15
  Widget _departmentOrgDropdown() {
    return BlocBuilder<UserOrgBloc, UserOrgState>(
      builder: (context, state) {
        final orgList = (state is UserOrgSuccess) ? state.userOrg : <UserOrg>[];

        final enabled = (state is UserOrgSuccess) && orgList.isNotEmpty && !_submitting;

        return BlocBuilder<VariableStateHandlerCubit<UserOrg>, UserOrg?>(
          builder: (context, selectedOrg) {
            return CustomDropdownSearch<UserOrg>(
              hintText: "Department / Organization *",
              value: selectedOrg,
              enabled: enabled,
              items: orgList,
              // row এ error text দেখালে overflow হতে পারে, তাই submit validation এ ধরছি
              onChanged: (value) {
                if (value != null) {
                  context.read<VariableStateHandlerCubit<UserOrg>>().update(value);

                  // ✅ keep previous flow: _deptCtrl has org text
                  _deptCtrl.text = _orgToText(value);
                }
              },
            );
          },
        );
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
            onRefresh: _fetchCustomers,
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.only(
                top: 8,
                bottom: MediaQuery.of(context).viewInsets.bottom + 90,
              ),
              children: [
                if (_loadingCustomers)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: const [
                        SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2)),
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
                                if ((v ?? "").trim().isEmpty) return "Select Retailer/Customer";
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
                                      icon: const Icon(Icons.add, color: Colors.white, size: 18),
                                      label: const Text("Add",
                                          style: TextStyle(color: Colors.white)),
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

                                // ✅ Department == Organization (InvC15 style)
                                Expanded(child: _departmentOrgDropdown()),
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
                                          RegExp(r'(^\d*\.?\d{0,2})')),
                                    ],
                                    validator: (v) {
                                      if ((v ?? "").trim().isEmpty) return "Enter qty";
                                      final n = num.tryParse(v!.trim());
                                      if (n == null || n <= 0) return "Invalid qty";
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
                                          RegExp(r'(^\d*\.?\d{0,3})')),
                                    ],
                                    validator: (v) {
                                      if ((v ?? "").trim().isEmpty) return "Enter weight";
                                      final n = num.tryParse(v!.trim());
                                      if (n == null || n <= 0) return "Invalid weight";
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
                                    validator: (v) => (v ?? "").isEmpty ? "Select unit" : null,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: CommonTextFieldWidget(
                                    controller: _dimensionCtrl,
                                    labelText: "Product Dimension *",
                                    validator: (v) {
                                      if ((v ?? "").trim().isEmpty) return "Enter dimension";
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: CustomDropdownSearch<String>(
                                    hintText: "Unit *",
                                    value: _selectedDimensionUnit,
                                    items: _dimensionUnits,
                                    onChanged: (v) => setState(() => _selectedDimensionUnit = v),
                                    validator: (v) => (v ?? "").isEmpty ? "Select unit" : null,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      /// ✅ Packaging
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
                              title: const Text("Packaging and Label", style: TextStyle(fontSize: 15)),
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
                                        if (_hasPackagingLabel && (values == null || values.isEmpty)) {
                                          return "Select packaging type";
                                        }
                                        if (_hasPackagingLabel && (values ?? const []).contains("Other")) {
                                          return 'Tap "Add" to create/select type';
                                        }
                                        return null;
                                      },
                                      builder: (field) {
                                        return Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            InputDecorator(
                                              decoration: InputDecoration(
                                                labelText: "Packaging Type *",
                                                border: OutlineInputBorder(
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                errorText: field.errorText,
                                                contentPadding:
                                                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                              ),
                                              child: Wrap(
                                                spacing: 8,
                                                runSpacing: 8,
                                                children: _packagingOptions.map((opt) {
                                                  final selected = _selectedPackagings.contains(opt);

                                                  return InkWell(
                                                    borderRadius: BorderRadius.circular(10),
                                                    onTap: () {
                                                      setState(() {
                                                        if (selected) {
                                                          _selectedPackagings.remove(opt);
                                                        } else {
                                                          _selectedPackagings.add(opt);
                                                        }
                                                      });
                                                      field.didChange(List<String>.from(_selectedPackagings));
                                                    },
                                                    child: Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                                      decoration: BoxDecoration(
                                                        borderRadius: BorderRadius.circular(10),
                                                        border: Border.all(color: Colors.black12),
                                                      ),
                                                      child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        children: [
                                                          Checkbox(
                                                            value: selected,
                                                            onChanged: (v) {
                                                              setState(() {
                                                                if (v == true) {
                                                                  _selectedPackagings.add(opt);
                                                                } else {
                                                                  _selectedPackagings.remove(opt);
                                                                }
                                                              });
                                                              field.didChange(List<String>.from(_selectedPackagings));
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
                                    icon: const Icon(Icons.add, color: Colors.white, size: 18),
                                    label: const Text("Add", style: TextStyle(color: Colors.white)),
                                  ),
                                ),
                              ],
                            ],
                          ],
                        ),
                      ),

                      /// ✅ Tracking Mark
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









