//
// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:http/http.dart' as http;
// import 'package:intl/intl.dart';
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
// import 'widget/opm_c26_pdf_service.dart';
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
// enum _SampleStatus { draft, complete }
//
// class _SampleEntry {
//   final String id;
//   final DateTime createdAt;
//
//   final String receivedDate;
//
//   final String retailer;
//   final String sampleLocation;
//
//   final String sku;
//   final String department;
//   final String ProductName;
//   final num qty;
//
//   final num weight;
//   final String weightUnit;
//
//   final String dimension;
//   final String dimensionUnit;
//
//   /// ✅ Packaging toggle (checkbox)
//   final bool hasPackagingLabel;
//
//   /// ✅ Packaging fields (optional if toggle off)
//   final String packagingType; // e.g. "Belly Band" or custom other
//   final XFile? packagingImage;
//
//   final List<XFile> productImages;
//
//   final String remarks;
//
//   final _SampleStatus status;
//
//   // ✅ API ids
//   final int? headerId;
//   final int? detailId;
//
//   _SampleEntry({
//     required this.id,
//     required this.createdAt,
//     required this.receivedDate,
//     required this.retailer,
//     required this.sampleLocation,
//     required this.sku,
//     required this.department,
//     required this.ProductName,
//     required this.qty,
//     required this.weight,
//     required this.weightUnit,
//     required this.dimension,
//     required this.dimensionUnit,
//     required this.hasPackagingLabel,
//     required this.packagingType,
//     required this.packagingImage,
//     required this.productImages,
//     required this.remarks,
//     required this.status,
//     this.headerId,
//     this.detailId,
//   });
// }
//
// class _TapImagePicker extends StatelessWidget {
//   const _TapImagePicker({
//     required this.file,
//     required this.onTap,
//     this.width = 90,
//     this.height = 56,
//   });
//
//   final XFile? file;
//   final VoidCallback onTap;
//   final double width;
//   final double height;
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap, // ✅ tap to pick/change
//       child: Container(
//         width: width,
//         height: height,
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(12),
//           color: Colors.black.withOpacity(0.04),
//           border: Border.all(color: Colors.black.withOpacity(0.06)),
//         ),
//         child: file == null
//             ? Center(
//           child: Icon(
//             Icons.add_a_photo_outlined,
//             size: 20,
//             color: Colors.black.withOpacity(0.45),
//           ),
//         )
//             : ClipRRect(
//           borderRadius: BorderRadius.circular(12),
//           child: Image.file(
//             File(file!.path),
//             fit: BoxFit.cover,
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _MiniDatePickerField extends StatelessWidget {
//   const _MiniDatePickerField({
//     required this.label,
//     required this.value,
//     required this.onTap,
//   });
//
//   final String label;
//   final String value;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(12),
//       child: ConstrainedBox(
//         constraints: const BoxConstraints(minHeight: 56),
//         child: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(12),
//             color: Colors.black.withOpacity(0.02),
//             border: Border.all(color: Colors.black.withOpacity(0.10)),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Text(
//                 label,
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//                 style: textTheme.bodySmall!.copyWith(
//                   fontWeight: FontWeight.w600,
//                   color: Colors.black.withOpacity(0.55),
//                 ),
//               ),
//               const SizedBox(height: 2),
//               Row(
//                 children: [
//                   Expanded(
//                     child: Text(
//                       value.isEmpty ? "Select" : value,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: textTheme.bodySmall!.copyWith(
//                         fontWeight: FontWeight.w700,
//                         color: Colors.black.withOpacity(0.85),
//                       ),
//                     ),
//                   ),
//                   Icon(
//                     Icons.calendar_month,
//                     size: 16,
//                     color: Colors.black.withOpacity(0.5),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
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
//   // ✅ API constants (change if needed)
//   static const int _orgId = 101;
//   static const int _userId = 506618;
//
//   static const String _hdrUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/opm/batch/smplColHdrSave";
//   static const String _dtlUrl =
//       "https://ego.rflgroupbd.com:8077/ords/rpro/opm/batch/smplColHdrDtlSave";
//
//   static const Map<String, String> _headers = {
//     "Content-Type": "application/json",
//     "Accept": "application/json",
//   };
//
//   // Form keys
//   late GlobalKey<FormState> _formKey;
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
//   // Retailer dropdown
//   final List<String> _retailerItems = const [
//     "Academy",
//     "Aldi",
//     "Amazon",
//     "Dollar General",
//     "Dollar Tree",
//     "Family Dollar",
//     "Five Below",
//     "Lidl",
//     "Target",
//     "Walmart",
//     "Other",
//   ];
//   String? _selectedRetailer;
//   late TextEditingController _retailerOtherCtrl;
//
//   // Weight unit / Dimension unit
//   final List<String> _weightUnits = const ["gm", "lbs", "oz"];
//   String? _selectedWeightUnit;
//
//   final List<String> _dimensionUnits = const ["Inch", "cm"];
//   String? _selectedDimensionUnit;
//
//   // ✅ Packaging dropdown (single)
//   final List<String> _packagingOptions = const [
//     "Belly Band",
//     "Blister Card",
//     "Clip Strip",
//     "Easy Peel Label",
//     "Hang Tag",
//     "Header Card",
//     "Display Box",
//     "Shrink Wrap",
//     "Other",
//   ];
//   String? _selectedPackaging;
//   late TextEditingController _packagingOtherCtrl;
//
//   /// ✅ Packaging checkbox (enable করলে packaging detail লাগবে)
//   bool _hasPackagingLabel = false;
//
//   // Images
//   final ImagePicker _picker = ImagePicker();
//   final List<XFile> _productImages = [];
//   XFile? _packagingImage;
//
//   // History list
//   final List<_SampleEntry> _history = [];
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
//     _packagingOtherCtrl = TextEditingController();
//
//     // ✅ Auto today (but selectable)
//     _receivedDateCtrl.text = DateTime.now().toFormatedString("dd MMM yyyy");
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
//     _packagingOtherCtrl.dispose();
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
//     // UI format: "dd MMM yyyy"
//     try {
//       return DateFormat("dd MMM yyyy").parseStrict(t);
//     } catch (_) {}
//
//     // fallback: "dd/MM/yyyy"
//     try {
//       return DateFormat("dd/MM/yyyy").parseStrict(t);
//     } catch (_) {}
//
//     // fallback: ISO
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
//   bool _extraValidation({required bool strict}) {
//     // Retailer required
//     if ((_selectedRetailer ?? "").trim().isEmpty) {
//       _showError("Select Retailer/Customer Name");
//       return false;
//     }
//     if (_selectedRetailer == "Other" && _retailerOtherCtrl.text.trim().isEmpty) {
//       _showError("Type Retailer/Customer Name (Other)");
//       return false;
//     }
//
//     // ✅ Packaging required only when checkbox ON (and strict submit)
//     if (strict && _hasPackagingLabel) {
//       if ((_selectedPackaging ?? "").trim().isEmpty) {
//         _showError("Select Packaging & Label");
//         return false;
//       }
//       if (_selectedPackaging == "Other" && _packagingOtherCtrl.text.trim().isEmpty) {
//         _showError("Type Packaging (Other)");
//         return false;
//       }
//     }
//
//     // Minimal for Draft
//     if (!strict) {
//       // if (_skuCtrl.text.trim().isEmpty) {
//       //   _showError("Fill Sample code");
//       //   return false;
//       // }
//       return true;
//     }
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
//   _SampleEntry _buildEntry(
//       _SampleStatus status, {
//         String? idOverride,
//         int? headerId,
//         int? detailId,
//       }) {
//     final retailer = _selectedRetailer == "Other"
//         ? _retailerOtherCtrl.text.trim()
//         : (_selectedRetailer ?? "").trim();
//
//     // ✅ Only if checkbox ON
//     final packagingType = !_hasPackagingLabel
//         ? ""
//         : (_selectedPackaging == "Other"
//         ? _packagingOtherCtrl.text.trim()
//         : (_selectedPackaging ?? "").trim());
//
//     final packagingImage = !_hasPackagingLabel ? null : _packagingImage;
//
//     return _SampleEntry(
//       id: idOverride ?? DateTime.now().microsecondsSinceEpoch.toString(),
//       createdAt: DateTime.now(),
//       receivedDate: _receivedDateCtrl.text.trim(),
//       retailer: retailer,
//       sampleLocation: _sampleLocationCtrl.text.trim()??"",
//       sku: _skuCtrl.text.trim()??"",
//       department: _deptCtrl.text.trim(),
//       qty: num.tryParse(_qtyCtrl.text.trim()) ?? 0,
//       weight: num.tryParse(_weightCtrl.text.trim()) ?? 0,
//       weightUnit: _selectedWeightUnit ?? "",
//       dimension: _dimensionCtrl.text.trim(),
//       dimensionUnit: _selectedDimensionUnit ?? "",
//       hasPackagingLabel: _hasPackagingLabel,
//       packagingType: packagingType,
//       packagingImage: packagingImage,
//       productImages: List<XFile>.from(_productImages),
//       remarks: _remarksCtrl.text.trim(),
//       status: status,
//       ProductName: _nameCtrl.text.trim(),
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
//       _selectedPackaging = null;
//       _packagingOtherCtrl.clear();
//       _packagingImage = null;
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
//     final entry = _buildEntry(_SampleStatus.draft);
//     setState(() => _history.insert(0, entry));
//     _resetForm();
//   }
//
//   // ------------------------------
//   // ✅ API calls (Header -> Detail)
//   // ------------------------------
//   Future<int> _apiSaveHeader(_SampleEntry entry) async {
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
//   Future<Map<String, dynamic>> _apiSaveDetail(_SampleEntry entry, int headerId) async {
//     final dt = _parseReceivedDate(entry.receivedDate);
//     final receivingDate = DateFormat("yyyy-MM-dd").format(dt);
//
//     final picture = entry.productImages.isNotEmpty ? entry.productImages.first : null;
//
//     final body = {
//       "p_header_id": headerId,
//
//       "p_item_code": entry.sku,
//       "p_item_name": entry.ProductName.isEmpty ? "Sample Item" : entry.ProductName,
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
//       // ✅ Tracking always disabled (checkbox দিয়ে tracking হবে না)
//       "p_track_mark": "NO",
//       "p_track_mark_image": "",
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
//       final entryForApi = _buildEntry(_SampleStatus.complete);
//
//       final headerId = await _apiSaveHeader(entryForApi);
//
//       final detailJson = await _apiSaveDetail(entryForApi, headerId);
//       final detailId = int.tryParse((detailJson["id"] ?? detailJson["ID"])?.toString() ?? "");
//
//       final savedEntry = _buildEntry(
//         _SampleStatus.complete,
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
//         itemName: entryForApi.ProductName.isEmpty ? "Sample Item" : entryForApi.ProductName,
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
//         content: _SuccessMiniSheet(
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
//   void _openDetails(_SampleEntry entry) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (_) => _SampleDetailsSheet(entry: entry),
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
//           child: ListView(
//             keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
//             padding: EdgeInsets.only(
//               top: 8,
//               bottom: MediaQuery.of(context).viewInsets.bottom + 90,
//             ),
//             children: [
//               Form(
//                 key: _formKey,
//                 child: Column(
//                   children: [
//                     _SectionCard(
//                       title: "Customer/Retailer",
//                       child: Column(
//                         children: [
//                           CustomDropdownSearch<String>(
//                             hintText: "Retailer/Customer *",
//                             value: _selectedRetailer,
//                             items: _retailerItems,
//                             onChanged: (v) => setState(() => _selectedRetailer = v),
//                             validator: (v) {
//                               if ((v ?? "").trim().isEmpty) return "Select Retailer/Customer";
//                               return null;
//                             },
//                           ),
//                           if (_selectedRetailer == "Other") ...[
//                             const SizedBox(height: 8),
//                             CommonTextFieldWidget(
//                               controller: _retailerOtherCtrl,
//                               labelText: "Other (Please Specify) *",
//                               validator: (v) {
//                                 if (_selectedRetailer == "Other" && (v ?? "").trim().isEmpty) {
//                                   return "Type retailer name";
//                                 }
//                                 return null;
//                               },
//                             ),
//                           ],
//                           const SizedBox(height: 8),
//                           Row(
//                             children: [
//                               Expanded(
//                                 flex: 2,
//                                 child: CommonTextFieldWidget(
//                                   controller: _sampleLocationCtrl,
//                                   labelText: "Sample Location",
//                                   // validator: (v) {
//                                   //   if ((v ?? "").trim().isEmpty) return "Enter sample location";
//                                   //   return null;
//                                   // },
//                                 ),
//                               ),
//                               const SizedBox(width: 8),
//                               Expanded(
//                                 flex: 1,
//                                 child: _MiniDatePickerField(
//                                   label: "Date *",
//                                   value: _receivedDateCtrl.text,
//                                   onTap: _pickReceivedDate,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                     _SectionCard(
//                       title: "Product Details",
//                       child: Column(
//                         children: [
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: CommonTextFieldWidget(
//                                   controller: _nameCtrl,
//                                   labelText: "Product Name",
//                                 ),
//                               ),
//                               const SizedBox(width: 5),
//                               Expanded(
//                                 child: CommonTextFieldWidget(
//                                   controller: _deptCtrl,
//                                   labelText: "Department",
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 8),
//                           Row(
//                             children: [
//                               Expanded(
//                                 flex: 2,
//                                 child: CommonTextFieldWidget(
//                                   controller: _skuCtrl,
//                                   labelText: "SKU/UPC/VSN",
//                                   inputFormatters: [
//                                     FilteringTextInputFormatter.allow(
//                                       RegExp(r'[a-zA-Z0-9\-\_\/\.\s]'),
//                                     ),
//                                   ],
//                                   // validator: (v) {
//                                   //   if ((v ?? "").trim().isEmpty) return "Enter SKU/UPC/VSN";
//                                   //   return null;
//                                   // },
//                                 ),
//                               ),
//                               const SizedBox(width: 8),
//                               Expanded(
//                                 child: CommonTextFieldWidget(
//                                   controller: _qtyCtrl,
//                                   labelText: "QTY *",
//                                   inputFormatters: [
//                                     FilteringTextInputFormatter.allow(RegExp(r'(^\d*\.?\d{0,2})')),
//                                   ],
//                                   validator: (v) {
//                                     if ((v ?? "").trim().isEmpty) return "Enter qty";
//                                     final n = num.tryParse(v!.trim());
//                                     if (n == null || n <= 0) return "Invalid qty";
//                                     return null;
//                                   },
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                     _SectionCard(
//                       title: "Specifications",
//                       child: Column(
//                         children: [
//                           _MultiImagePicker(
//                             files: _productImages,
//                             onAdd: _pickProductImages,
//                             onRemoveAt: (i) => setState(() => _productImages.removeAt(i)),
//                             thumbWidth: 110,
//                             thumbHeight: 68,
//                           ),
//
//                           const SizedBox(height: 10),
//
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: CommonTextFieldWidget(
//                                   controller: _weightCtrl,
//                                   labelText: "Product Weight *",
//                                   inputFormatters: [
//                                     FilteringTextInputFormatter.allow(RegExp(r'(^\d*\.?\d{0,3})')),
//                                   ],
//                                   validator: (v) {
//                                     if ((v ?? "").trim().isEmpty) return "Enter weight";
//                                     final n = num.tryParse(v!.trim());
//                                     if (n == null || n <= 0) return "Invalid weight";
//                                     return null;
//                                   },
//                                 ),
//                               ),
//                               const SizedBox(width: 8),
//                               Expanded(
//                                 child: CustomDropdownSearch<String>(
//                                   hintText: "Unit *",
//                                   value: _selectedWeightUnit,
//                                   items: _weightUnits,
//                                   onChanged: (v) => setState(() => _selectedWeightUnit = v),
//                                   validator: (v) => (v ?? "").isEmpty ? "Select unit" : null,
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 8),
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: CommonTextFieldWidget(
//                                   controller: _dimensionCtrl,
//                                   labelText: "Product Dimension *",
//                                   validator: (v) {
//                                     if ((v ?? "").trim().isEmpty) return "Enter dimension";
//                                     return null;
//                                   },
//                                 ),
//                               ),
//                               const SizedBox(width: 8),
//                               Expanded(
//                                 child: CustomDropdownSearch<String>(
//                                   hintText: "Unit *",
//                                   value: _selectedDimensionUnit,
//                                   items: _dimensionUnits,
//                                   onChanged: (v) => setState(() => _selectedDimensionUnit = v),
//                                   validator: (v) => (v ?? "").isEmpty ? "Select unit" : null,
//                                 ),
//                               ),
//                             ],
//                           ),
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
//                         ],
//                       ),
//                     ),
//
//                     /// ✅ Packaging: checkbox ON হলে detail show + submit validation
//                     _SectionCard(
//                       title: "Packaging & Label",
//                       child: Column(
//                         children: [
//                           CheckboxListTile(
//                             contentPadding: EdgeInsets.zero,
//                             value: _hasPackagingLabel,
//                             onChanged: (v) {
//                               setState(() {
//                                 _hasPackagingLabel = v ?? false;
//                                 if (!_hasPackagingLabel) {
//                                   _selectedPackaging = null;
//                                   _packagingOtherCtrl.clear();
//                                   _packagingImage = null;
//                                 }
//                               });
//                             },
//                             title: const Text("Packaging and Label", style: TextStyle(fontSize: 15)),
//                             controlAffinity: ListTileControlAffinity.leading,
//                           ),
//
//                           if (_hasPackagingLabel) ...[
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: CustomDropdownSearch<String>(
//                                     hintText: "Packaging Type *",
//                                     value: _selectedPackaging,
//                                     items: _packagingOptions,
//                                     onChanged: (v) => setState(() => _selectedPackaging = v),
//                                     validator: (v) {
//                                       if (_hasPackagingLabel && (v ?? "").trim().isEmpty) {
//                                         return "Select packaging type";
//                                       }
//                                       return null;
//                                     },
//                                   ),
//                                 ),
//                                 const SizedBox(width: 10),
//                                 _TapImagePicker(
//                                   file: _packagingImage,
//                                   onTap: _pickPackagingImage,
//                                   width: 90,
//                                   height: 56,
//                                 ),
//                               ],
//                             ),
//                             if (_selectedPackaging == "Other") ...[
//                               const SizedBox(height: 8),
//                               CommonTextFieldWidget(
//                                 controller: _packagingOtherCtrl,
//                                 labelText: "Other (Please Specify) *",
//                                 validator: (v) {
//                                   if (_hasPackagingLabel &&
//                                       _selectedPackaging == "Other" &&
//                                       (v ?? "").trim().isEmpty) {
//                                     return "Type packaging name";
//                                   }
//                                   return null;
//                                 },
//                               ),
//                             ],
//                           ],
//                         ],
//                       ),
//                     ),
//
//                     _SectionCard(
//                       title: "Remarks / Notes",
//                       child: CommonTextFieldWidget(
//                         controller: _remarksCtrl,
//                         labelText: "Remarks (Optional)",
//                         maxLines: 3,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 10),
//               _HistorySection(history: _history, onTap: _openDetails),
//               const SizedBox(height: 10),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _SectionCard extends StatelessWidget {
//   const _SectionCard({required this.title, required this.child});
//   final String title;
//   final Widget child;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 10),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(12),
//         color: appTheme.white,
//         border: Border.all(color: Colors.black.withOpacity(0.06)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.03),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           )
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(title, style: textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold)),
//           const SizedBox(height: 10),
//           child,
//         ],
//       ),
//     );
//   }
// }
//
// class _MultiImagePicker extends StatelessWidget {
//   const _MultiImagePicker({
//     required this.files,
//     required this.onAdd,
//     required this.onRemoveAt,
//     this.rowHeight = 56,
//     this.thumbWidth = 80,
//     this.thumbHeight = 56,
//   });
//
//   final List<XFile> files;
//   final VoidCallback onAdd;
//   final void Function(int) onRemoveAt;
//
//   final double rowHeight;
//   final double thumbWidth;
//   final double thumbHeight;
//
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       height: rowHeight,
//       child: Row(
//         children: [
//           SizedBox(
//             height: rowHeight,
//             child: OutlinedButton.icon(
//               onPressed: onAdd,
//               icon: const Icon(Icons.add_photo_alternate, size: 18),
//               label: const Text("Add Images"),
//               style: OutlinedButton.styleFrom(
//                 padding: const EdgeInsets.symmetric(horizontal: 12),
//               ),
//             ),
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: ListView.separated(
//               scrollDirection: Axis.horizontal,
//               itemCount: files.isEmpty ? 1 : files.length,
//               separatorBuilder: (_, __) => const SizedBox(width: 10),
//               itemBuilder: (context, i) {
//                 if (files.isEmpty) {
//                   return Container(
//                     width: thumbWidth,
//                     height: thumbHeight,
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(12),
//                       color: Colors.black.withOpacity(0.04),
//                       border: Border.all(color: Colors.black.withOpacity(0.06)),
//                     ),
//                     child: Center(
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(Icons.image_outlined, size: 26, color: Colors.black.withOpacity(0.35)),
//                           const SizedBox(width: 6),
//                           const Text("Max 6"),
//                         ],
//                       ),
//                     ),
//                   );
//                 }
//
//                 final f = files[i];
//                 return Stack(
//                   children: [
//                     ClipRRect(
//                       borderRadius: BorderRadius.circular(12),
//                       child: Image.file(
//                         File(f.path),
//                         width: thumbWidth,
//                         height: thumbHeight,
//                         fit: BoxFit.cover,
//                       ),
//                     ),
//                     Positioned(
//                       top: 4,
//                       right: 4,
//                       child: InkWell(
//                         onTap: () => onRemoveAt(i),
//                         child: Container(
//                           padding: const EdgeInsets.all(4),
//                           decoration: BoxDecoration(
//                             color: Colors.black.withOpacity(0.55),
//                             shape: BoxShape.circle,
//                           ),
//                           child: const Icon(Icons.close, size: 14, color: Colors.white),
//                         ),
//                       ),
//                     ),
//                   ],
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _HistorySection extends StatelessWidget {
//   const _HistorySection({
//     required this.history,
//     required this.onTap,
//   });
//
//   final List<_SampleEntry> history;
//   final void Function(_SampleEntry entry) onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     if (history.isEmpty) {
//       return Container(
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(12),
//           color: appTheme.primary.withOpacity(0.06),
//           border: Border.all(color: appTheme.primary.withOpacity(0.12)),
//         ),
//         child: Row(
//           children: [
//             Icon(Icons.history, color: appTheme.primary),
//             const SizedBox(width: 10),
//             Expanded(
//               child: Text(
//                 "Sample History empty",
//                 style: textTheme.bodyMedium!.copyWith(color: appTheme.primary),
//               ),
//             ),
//           ],
//         ),
//       );
//     }
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Text("Sample History", style: textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
//             const Spacer(),
//             Text("${history.length} items", style: textTheme.bodySmall!.copyWith(color: appTheme.primary)),
//           ],
//         ),
//         const SizedBox(height: 10),
//         ListView.separated(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: history.length,
//           separatorBuilder: (_, __) => const SizedBox(height: 10),
//           itemBuilder: (context, i) {
//             final e = history[i];
//             final statusText = e.status == _SampleStatus.complete ? "Complete" : "Draft";
//             final bg = e.status == _SampleStatus.complete
//                 ? Colors.green.withOpacity(0.12)
//                 : Colors.orange.withOpacity(0.12);
//             final fg = e.status == _SampleStatus.complete ? Colors.green : Colors.orange;
//
//             return InkWell(
//               onTap: () => onTap(e),
//               borderRadius: BorderRadius.circular(12),
//               child: Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(12),
//                   color: appTheme.white,
//                   border: Border.all(color: Colors.black.withOpacity(0.06)),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.03),
//                       blurRadius: 10,
//                       offset: const Offset(0, 4),
//                     )
//                   ],
//                 ),
//                 child: Row(
//                   children: [
//                     ClipRRect(
//                       borderRadius: BorderRadius.circular(10),
//                       child: Container(
//                         width: 44,
//                         height: 44,
//                         color: Colors.black.withOpacity(0.06),
//                         child: e.productImages.isEmpty
//                             ? Icon(Icons.inventory_2_outlined, color: appTheme.primary)
//                             : Image.file(File(e.productImages.first.path), fit: BoxFit.cover),
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: Text(
//                                   e.retailer,
//                                   style: textTheme.titleSmall!.copyWith(
//                                     fontWeight: FontWeight.bold,
//                                     color: appTheme.primary,
//                                   ),
//                                 ),
//                               ),
//                               Text(
//                                 e.receivedDate,
//                                 style: textTheme.bodySmall!.copyWith(
//                                   color: Colors.black.withOpacity(0.55),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 6),
//                           Text(
//                             "SKU: ${e.sku}  •  Qty: ${e.qty}",
//                             style: textTheme.bodySmall!.copyWith(
//                               color: Colors.black.withOpacity(0.75),
//                             ),
//                           ),
//                           const SizedBox(height: 6),
//                           Align(
//                             alignment: Alignment.centerLeft,
//                             child: Container(
//                               padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                               decoration: BoxDecoration(
//                                 color: bg,
//                                 borderRadius: BorderRadius.circular(999),
//                               ),
//                               child: Text(
//                                 statusText,
//                                 style: textTheme.bodySmall!.copyWith(
//                                   color: fg,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const Icon(Icons.chevron_right),
//                   ],
//                 ),
//               ),
//             );
//           },
//         ),
//       ],
//     );
//   }
// }
//
// class _SampleDetailsSheet extends StatelessWidget {
//   const _SampleDetailsSheet({required this.entry});
//   final _SampleEntry entry;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.only(top: 60),
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: appTheme.white,
//         borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
//       ),
//       child: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Expanded(
//                   child: Text(
//                     "Sample Details",
//                     style: textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold),
//                   ),
//                 ),
//                 InkWell(
//                   onTap: () => Navigator.pop(context),
//                   child: Container(
//                     padding: const EdgeInsets.all(6),
//                     decoration: BoxDecoration(
//                       color: Colors.black.withOpacity(0.06),
//                       shape: BoxShape.circle,
//                     ),
//                     child: const Icon(Icons.close, size: 18),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//             // if (entry.headerId != null) _kv("Header ID", entry.headerId.toString()),
//             // if (entry.detailId != null) _kv("Detail ID", entry.detailId.toString()),
//             _kv("Date", entry.receivedDate),
//             _kv("Retailer", entry.retailer),
//             _kv("Location", entry.sampleLocation),
//             _kv("SKU", entry.sku),
//             if (entry.department.isNotEmpty) _kv("Dept", entry.department),
//             _kv("Qty", entry.qty.toString()),
//             _kv("Weight", "${entry.weight} ${entry.weightUnit}"),
//             _kv("Dimension", "${entry.dimension} ${entry.dimensionUnit}"),
//             if (entry.hasPackagingLabel && entry.packagingType.isNotEmpty) _kv("Packaging", entry.packagingType),
//             if (entry.remarks.isNotEmpty) _kv("Remarks", entry.remarks),
//             const SizedBox(height: 12),
//             Text("Product Images", style: textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold)),
//             const SizedBox(height: 8),
//             SizedBox(
//               height: 92,
//               child: ListView.separated(
//                 scrollDirection: Axis.horizontal,
//                 itemCount: entry.productImages.length,
//                 separatorBuilder: (_, __) => const SizedBox(width: 10),
//                 itemBuilder: (_, i) {
//                   final f = entry.productImages[i];
//                   return ClipRRect(
//                     borderRadius: BorderRadius.circular(12),
//                     child: Image.file(
//                       File(f.path),
//                       width: 140,
//                       height: 92,
//                       fit: BoxFit.cover,
//                     ),
//                   );
//                 },
//               ),
//             ),
//             if (entry.hasPackagingLabel && entry.packagingImage != null) ...[
//               const SizedBox(height: 12),
//               Text("Packaging Image", style: textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold)),
//               const SizedBox(height: 8),
//               ClipRRect(
//                 borderRadius: BorderRadius.circular(12),
//                 child: Image.file(
//                   File(entry.packagingImage!.path),
//                   height: 160,
//                   width: double.infinity,
//                   fit: BoxFit.cover,
//                 ),
//               ),
//             ],
//             const SizedBox(height: 50),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _kv(String k, String v) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 6),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 95,
//             child: Text(
//               k,
//               style: textTheme.bodySmall!.copyWith(
//                 color: Colors.black.withOpacity(0.55),
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//           Expanded(
//             child: Text(
//               v,
//               style: textTheme.bodySmall!.copyWith(color: Colors.black.withOpacity(0.85)),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _SuccessMiniSheet extends StatelessWidget {
//   const _SuccessMiniSheet({required this.headerId, required this.detailId});
//   final int headerId;
//   final int? detailId;
//
//   @override
//   Widget build(BuildContext context) {
//     return Material(
//       color: appTheme.white,
//       borderRadius: BorderRadius.circular(14),
//       child: Padding(
//         padding: const EdgeInsets.all(14),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Icon(Icons.check_circle, color: Colors.green, size: 44),
//             const SizedBox(height: 10),
//             Text("Submitted Successfully",
//                 style: textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
//             const SizedBox(height: 6),
//             Text(
//               detailId == null
//                   ? "Header ID: $headerId"
//                   : "Header ID: $headerId  •  Detail ID: $detailId",
//               style: textTheme.bodySmall!.copyWith(color: Colors.black.withOpacity(0.6)),
//             ),
//             const SizedBox(height: 12),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: const Text(
//                   "OK",
//                   style: TextStyle(color: Colors.white),
//                 ),
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }
//
//
//













import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
import 'package:pran_rfl_erp/common_widgets/custom_snackBar_widget.dart';
import 'package:pran_rfl_erp/core/extentions/extentions.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/app_modal.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'widget/opm_c26_pdf_service.dart';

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
enum _SampleStatus { draft, complete }

class _SampleEntry {
  final String id;
  final DateTime createdAt;

  final String receivedDate;

  final String retailer;
  final String sampleLocation;

  final String sku;
  final String department;
  final String ProductName;
  final num qty;

  final num weight;
  final String weightUnit;

  final String dimension;
  final String dimensionUnit;

  /// ✅ Packaging toggle (checkbox)
  final bool hasPackagingLabel;

  /// ✅ Packaging fields (optional if toggle off)
  final String packagingType; // e.g. "Belly Band" or custom other
  final XFile? packagingImage;

  /// ✅ Tracking Mark (NEW)
  final bool hasTrackingMark;
  final XFile? trackingMarkImage;

  final List<XFile> productImages;

  final String remarks;

  final _SampleStatus status;

  // ✅ API ids
  final int? headerId;
  final int? detailId;

  _SampleEntry({
    required this.id,
    required this.createdAt,
    required this.receivedDate,
    required this.retailer,
    required this.sampleLocation,
    required this.sku,
    required this.department,
    required this.ProductName,
    required this.qty,
    required this.weight,
    required this.weightUnit,
    required this.dimension,
    required this.dimensionUnit,
    required this.hasPackagingLabel,
    required this.packagingType,
    required this.packagingImage,
    required this.hasTrackingMark,
    required this.trackingMarkImage,
    required this.productImages,
    required this.remarks,
    required this.status,
    this.headerId,
    this.detailId,
  });
}

class _TapImagePicker extends StatelessWidget {
  const _TapImagePicker({
    required this.file,
    required this.onTap,
    this.width = 90,
    this.height = 56,
  });

  final XFile? file;
  final VoidCallback onTap;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap, // ✅ tap to pick/change
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.black.withOpacity(0.04),
          border: Border.all(color: Colors.black.withOpacity(0.06)),
        ),
        child: file == null
            ? Center(
          child: Icon(
            Icons.add_a_photo_outlined,
            size: 20,
            color: Colors.black.withOpacity(0.45),
          ),
        )
            : ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            File(file!.path),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

class _MiniDatePickerField extends StatelessWidget {
  const _MiniDatePickerField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.black.withOpacity(0.02),
            border: Border.all(color: Colors.black.withOpacity(0.10)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall!.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.black.withOpacity(0.55),
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      value.isEmpty ? "Select" : value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall!.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Colors.black.withOpacity(0.85),
                      ),
                    ),
                  ),
                  Icon(
                    Icons.calendar_month,
                    size: 16,
                    color: Colors.black.withOpacity(0.5),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OpmC26ScreenBody extends StatefulWidget {
  const OpmC26ScreenBody({super.key, required this.fromName});
  final String fromName;

  @override
  State<OpmC26ScreenBody> createState() => _OpmC26ScreenBodyState();
}

class _OpmC26ScreenBodyState extends State<OpmC26ScreenBody> {
  late UserInfoModel loggedUser;

  // ✅ API constants (change if needed)
  static const int _orgId = 101;
  static const int _userId = 506618;

  static const String _hdrUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/opm/batch/smplColHdrSave";
  static const String _dtlUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/opm/batch/smplColHdrDtlSave";

  static const Map<String, String> _headers = {
    "Content-Type": "application/json",
    "Accept": "application/json",
  };

  // Form keys
  late GlobalKey<FormState> _formKey;

  // Controllers
  late TextEditingController _receivedDateCtrl;
  late TextEditingController _sampleLocationCtrl;

  late TextEditingController _skuCtrl;
  late TextEditingController _deptCtrl;
  late TextEditingController _nameCtrl;
  late TextEditingController _qtyCtrl;

  late TextEditingController _weightCtrl;
  late TextEditingController _dimensionCtrl;

  late TextEditingController _remarksCtrl;

  // Retailer dropdown
  final List<String> _retailerItems = const [
    "Academy",
    "Aldi",
    "Amazon",
    "Dollar General",
    "Dollar Tree",
    "Family Dollar",
    "Five Below",
    "Lidl",
    "Target",
    "Walmart",
    "Other",
  ];
  String? _selectedRetailer;
  late TextEditingController _retailerOtherCtrl;

  // Weight unit / Dimension unit
  final List<String> _weightUnits = const ["gm", "lbs", "oz"];
  String? _selectedWeightUnit;

  final List<String> _dimensionUnits = const ["Inch", "cm"];
  String? _selectedDimensionUnit;

  // ✅ Packaging dropdown (single)
  final List<String> _packagingOptions = const [
    "Belly Band",
    "Blister Card",
    "Clip Strip",
    "Easy Peel Label",
    "Hang Tag",
    "Header Card",
    "Display Box",
    "Shrink Wrap",
    "Other",
  ];
  String? _selectedPackaging;
  late TextEditingController _packagingOtherCtrl;

  /// ✅ Packaging checkbox (enable করলে packaging detail লাগবে)
  bool _hasPackagingLabel = false;

  /// ✅ Tracking mark checkbox + image (NEW)
  bool _hasTrackingMark = false;
  XFile? _trackingMarkImage;

  // Images
  final ImagePicker _picker = ImagePicker();
  final List<XFile> _productImages = [];
  XFile? _packagingImage;

  // History list
  final List<_SampleEntry> _history = [];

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
    _packagingOtherCtrl = TextEditingController();

    // ✅ Auto today (but selectable)
    _receivedDateCtrl.text = DateTime.now().toFormatedString("dd MMM yyyy");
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
    _packagingOtherCtrl.dispose();

    super.dispose();
  }

  // ------------------------------
  // ✅ Helpers (date + json + filename)
  // ------------------------------
  DateTime _parseReceivedDate(String text) {
    final t = text.trim();
    if (t.isEmpty) return DateTime.now();

    // UI format: "dd MMM yyyy"
    try {
      return DateFormat("dd MMM yyyy").parseStrict(t);
    } catch (_) {}

    // fallback: "dd/MM/yyyy"
    try {
      return DateFormat("dd/MM/yyyy").parseStrict(t);
    } catch (_) {}

    // fallback: ISO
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

  // ------------------------------
  // ✅ Image pickers
  // ------------------------------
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

  /// ✅ Tracking Mark image picker (NEW)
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

  bool _extraValidation({required bool strict}) {
    // Retailer required
    if ((_selectedRetailer ?? "").trim().isEmpty) {
      _showError("Select Retailer/Customer Name");
      return false;
    }
    if (_selectedRetailer == "Other" && _retailerOtherCtrl.text.trim().isEmpty) {
      _showError("Type Retailer/Customer Name (Other)");
      return false;
    }

    // ✅ Packaging required only when checkbox ON (and strict submit)
    if (strict && _hasPackagingLabel) {
      if ((_selectedPackaging ?? "").trim().isEmpty) {
        _showError("Select Packaging & Label");
        return false;
      }
      if (_selectedPackaging == "Other" && _packagingOtherCtrl.text.trim().isEmpty) {
        _showError("Type Packaging (Other)");
        return false;
      }
    }

    // ✅ Tracking mark image required only when YES (strict submit)
    if (strict && _hasTrackingMark) {
      if (_trackingMarkImage == null) {
        _showError("Upload Tracking Mark Image");
        return false;
      }
    }

    // Minimal for Draft
    if (!strict) {
      return true;
    }

    // Strict for Submit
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

  _SampleEntry _buildEntry(
      _SampleStatus status, {
        String? idOverride,
        int? headerId,
        int? detailId,
      }) {
    final retailer = _selectedRetailer == "Other"
        ? _retailerOtherCtrl.text.trim()
        : (_selectedRetailer ?? "").trim();

    // ✅ Only if checkbox ON
    final packagingType = !_hasPackagingLabel
        ? ""
        : (_selectedPackaging == "Other"
        ? _packagingOtherCtrl.text.trim()
        : (_selectedPackaging ?? "").trim());

    final packagingImage = !_hasPackagingLabel ? null : _packagingImage;

    return _SampleEntry(
      id: idOverride ?? DateTime.now().microsecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      receivedDate: _receivedDateCtrl.text.trim(),
      retailer: retailer,
      sampleLocation: _sampleLocationCtrl.text.trim(),
      sku: _skuCtrl.text.trim(),
      department: _deptCtrl.text.trim(),
      qty: num.tryParse(_qtyCtrl.text.trim()) ?? 0,
      weight: num.tryParse(_weightCtrl.text.trim()) ?? 0,
      weightUnit: _selectedWeightUnit ?? "",
      dimension: _dimensionCtrl.text.trim(),
      dimensionUnit: _selectedDimensionUnit ?? "",
      hasPackagingLabel: _hasPackagingLabel,
      packagingType: packagingType,
      packagingImage: packagingImage,

      // ✅ tracking mark
      hasTrackingMark: _hasTrackingMark,
      trackingMarkImage: _hasTrackingMark ? _trackingMarkImage : null,

      productImages: List<XFile>.from(_productImages),
      remarks: _remarksCtrl.text.trim(),
      status: status,
      ProductName: _nameCtrl.text.trim(),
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
      _deptCtrl.clear();
      _nameCtrl.clear();
      _qtyCtrl.clear();

      _weightCtrl.clear();
      _selectedWeightUnit = null;

      _dimensionCtrl.clear();
      _selectedDimensionUnit = null;

      // ✅ packaging reset
      _hasPackagingLabel = false;
      _selectedPackaging = null;
      _packagingOtherCtrl.clear();
      _packagingImage = null;

      // ✅ tracking reset (NEW)
      _hasTrackingMark = false;
      _trackingMarkImage = null;

      _productImages.clear();

      _remarksCtrl.clear();

      _receivedDateCtrl.text = DateTime.now().toFormatedString("dd MMM yyyy");
    });
  }

  void _saveDraft() {
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return;
    if (!_extraValidation(strict: false)) return;

    final entry = _buildEntry(_SampleStatus.draft);
    setState(() => _history.insert(0, entry));
    _resetForm();
  }

  // ------------------------------
  // ✅ API calls (Header -> Detail)
  // ------------------------------
  Future<int> _apiSaveHeader(_SampleEntry entry) async {
    final dt = _parseReceivedDate(entry.receivedDate);
    final crtDate = DateFormat("dd/MM/yyyy").format(dt);

    final body = {
      "CRTORG": _orgId,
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

  Future<Map<String, dynamic>> _apiSaveDetail(_SampleEntry entry, int headerId) async {
    final dt = _parseReceivedDate(entry.receivedDate);
    final receivingDate = DateFormat("yyyy-MM-dd").format(dt);

    final picture = entry.productImages.isNotEmpty ? entry.productImages.first : null;

    final body = {
      "p_header_id": headerId,

      "p_item_code": entry.sku,
      "p_item_name": entry.ProductName.isEmpty ? "Sample Item" : entry.ProductName,

      "p_item_description": "",
      "p_specifications": "",
      "p_purpose_of_sample": "",
      "p_jo": "",
      "p_qr": "N",

      "p_qty": entry.qty,
      "p_unit": "PCS",

      "p_picture": _fileNameOrEmpty(picture),

      // ✅ Packaging only if enabled, else blank
      "p_packaging_image": entry.hasPackagingLabel ? _fileNameOrEmpty(entry.packagingImage) : "",
      "p_packaging_type": entry.hasPackagingLabel ? entry.packagingType : "",

      // ✅ Tracking mark (NEW)
      "p_track_mark": entry.hasTrackingMark ? "YES" : "NO",
      "p_track_mark_image":
      entry.hasTrackingMark ? _fileNameOrEmpty(entry.trackingMarkImage) : "",

      "p_previous_locator_id": "",
      "p_color_code": "",
      "p_current_locator_id": "",

      "p_customer_name": entry.retailer,
      "p_receiving_date": receivingDate,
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
      final entryForApi = _buildEntry(_SampleStatus.complete);

      final headerId = await _apiSaveHeader(entryForApi);

      final detailJson = await _apiSaveDetail(entryForApi, headerId);
      final detailId = int.tryParse((detailJson["id"] ?? detailJson["ID"])?.toString() ?? "");

      final savedEntry = _buildEntry(
        _SampleStatus.complete,
        idOverride: (detailId ?? headerId).toString(),
        headerId: headerId,
        detailId: detailId,
      );

      setState(() => _history.insert(0, savedEntry));

      _resetForm();

      // ✅ Build label data for print
      final labelData = OpmC26LabelData(
        itemCode: entryForApi.sku,
        itemName: entryForApi.ProductName.isEmpty ? "Sample Item" : entryForApi.ProductName,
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
        content: _SuccessMiniSheet(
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

  void _openDetails(_SampleEntry entry) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SampleDetailsSheet(entry: entry),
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
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.only(
              top: 8,
              bottom: MediaQuery.of(context).viewInsets.bottom + 90,
            ),
            children: [
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    _SectionCard(
                      title: "Customer/Retailer",
                      child: Column(
                        children: [
                          CustomDropdownSearch<String>(
                            hintText: "Retailer/Customer *",
                            value: _selectedRetailer,
                            items: _retailerItems,
                            onChanged: (v) => setState(() => _selectedRetailer = v),
                            validator: (v) {
                              if ((v ?? "").trim().isEmpty) return "Select Retailer/Customer";
                              return null;
                            },
                          ),
                          if (_selectedRetailer == "Other") ...[
                            const SizedBox(height: 8),
                            CommonTextFieldWidget(
                              controller: _retailerOtherCtrl,
                              labelText: "Other (Please Specify) *",
                              validator: (v) {
                                if (_selectedRetailer == "Other" && (v ?? "").trim().isEmpty) {
                                  return "Type retailer name";
                                }
                                return null;
                              },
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
                                child: _MiniDatePickerField(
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
                    _SectionCard(
                      title: "Product Details",
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: CommonTextFieldWidget(
                                  controller: _nameCtrl,
                                  labelText: "Product Name",
                                ),
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: CommonTextFieldWidget(
                                  controller: _deptCtrl,
                                  labelText: "Department",
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: CommonTextFieldWidget(
                                  controller: _skuCtrl,
                                  labelText: "SKU/UPC/VSN",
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
                                    FilteringTextInputFormatter.allow(RegExp(r'(^\d*\.?\d{0,2})')),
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
                    _SectionCard(
                      title: "Specifications",
                      child: Column(
                        children: [
                          _MultiImagePicker(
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
                                    FilteringTextInputFormatter.allow(RegExp(r'(^\d*\.?\d{0,3})')),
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

                    /// ✅ Packaging: checkbox ON হলে detail show + submit validation
                    _SectionCard(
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
                                  _selectedPackaging = null;
                                  _packagingOtherCtrl.clear();
                                  _packagingImage = null;
                                }
                              });
                            },
                            title: const Text("Packaging and Label", style: TextStyle(fontSize: 15)),
                            controlAffinity: ListTileControlAffinity.leading,
                          ),
                          if (_hasPackagingLabel) ...[
                            Row(
                              children: [
                                Expanded(
                                  child: CustomDropdownSearch<String>(
                                    hintText: "Packaging Type *",
                                    value: _selectedPackaging,
                                    items: _packagingOptions,
                                    onChanged: (v) => setState(() => _selectedPackaging = v),
                                    validator: (v) {
                                      if (_hasPackagingLabel && (v ?? "").trim().isEmpty) {
                                        return "Select packaging type";
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                _TapImagePicker(
                                  file: _packagingImage,
                                  onTap: _pickPackagingImage,
                                  width: 90,
                                  height: 56,
                                ),
                              ],
                            ),
                            if (_selectedPackaging == "Other") ...[
                              const SizedBox(height: 8),
                              CommonTextFieldWidget(
                                controller: _packagingOtherCtrl,
                                labelText: "Other (Please Specify) *",
                                validator: (v) {
                                  if (_hasPackagingLabel &&
                                      _selectedPackaging == "Other" &&
                                      (v ?? "").trim().isEmpty) {
                                    return "Type packaging name";
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),

                    /// ✅ Tracking Mark requirement (NEW)
                    _SectionCard(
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
                              "Is there a tracking mark on the product?",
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
                                      color: Colors.black.withOpacity(0.65),
                                    ),
                                  ),
                                ),
                                _TapImagePicker(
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

                    _SectionCard(
                      title: "Remarks / Notes",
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
              _HistorySection(history: _history, onTap: _openDetails),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: appTheme.white,
        border: Border.all(color: Colors.black.withOpacity(0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _MultiImagePicker extends StatelessWidget {
  const _MultiImagePicker({
    required this.files,
    required this.onAdd,
    required this.onRemoveAt,
    this.rowHeight = 56,
    this.thumbWidth = 80,
    this.thumbHeight = 56,
  });

  final List<XFile> files;
  final VoidCallback onAdd;
  final void Function(int) onRemoveAt;

  final double rowHeight;
  final double thumbWidth;
  final double thumbHeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: rowHeight,
      child: Row(
        children: [
          SizedBox(
            height: rowHeight,
            child: OutlinedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_photo_alternate, size: 18),
              label: const Text("Add Images"),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: files.isEmpty ? 1 : files.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                if (files.isEmpty) {
                  return Container(
                    width: thumbWidth,
                    height: thumbHeight,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.black.withOpacity(0.04),
                      border: Border.all(color: Colors.black.withOpacity(0.06)),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.image_outlined, size: 26, color: Colors.black.withOpacity(0.35)),
                          const SizedBox(width: 6),
                          const Text("Max 6"),
                        ],
                      ),
                    ),
                  );
                }

                final f = files[i];
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(f.path),
                        width: thumbWidth,
                        height: thumbHeight,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: InkWell(
                        onTap: () => onRemoveAt(i),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.55),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, size: 14, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HistorySection extends StatelessWidget {
  const _HistorySection({
    required this.history,
    required this.onTap,
  });

  final List<_SampleEntry> history;
  final void Function(_SampleEntry entry) onTap;

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: appTheme.primary.withOpacity(0.06),
          border: Border.all(color: appTheme.primary.withOpacity(0.12)),
        ),
        child: Row(
          children: [
            Icon(Icons.history, color: appTheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                "Sample History empty",
                style: textTheme.bodyMedium!.copyWith(color: appTheme.primary),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text("Sample History", style: textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
            const Spacer(),
            Text("${history.length} items", style: textTheme.bodySmall!.copyWith(color: appTheme.primary)),
          ],
        ),
        const SizedBox(height: 10),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: history.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final e = history[i];
            final statusText = e.status == _SampleStatus.complete ? "Complete" : "Draft";
            final bg = e.status == _SampleStatus.complete
                ? Colors.green.withOpacity(0.12)
                : Colors.orange.withOpacity(0.12);
            final fg = e.status == _SampleStatus.complete ? Colors.green : Colors.orange;

            return InkWell(
              onTap: () => onTap(e),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: appTheme.white,
                  border: Border.all(color: Colors.black.withOpacity(0.06)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 44,
                        height: 44,
                        color: Colors.black.withOpacity(0.06),
                        child: e.productImages.isEmpty
                            ? Icon(Icons.inventory_2_outlined, color: appTheme.primary)
                            : Image.file(File(e.productImages.first.path), fit: BoxFit.cover),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  e.retailer,
                                  style: textTheme.titleSmall!.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: appTheme.primary,
                                  ),
                                ),
                              ),
                              Text(
                                e.receivedDate,
                                style: textTheme.bodySmall!.copyWith(
                                  color: Colors.black.withOpacity(0.55),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "SKU: ${e.sku}  •  Qty: ${e.qty}",
                            style: textTheme.bodySmall!.copyWith(
                              color: Colors.black.withOpacity(0.75),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                statusText,
                                style: textTheme.bodySmall!.copyWith(
                                  color: fg,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _SampleDetailsSheet extends StatelessWidget {
  const _SampleDetailsSheet({required this.entry});
  final _SampleEntry entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 60),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: appTheme.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    "Sample Details",
                    style: textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.06),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 18),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _kv("Date", entry.receivedDate),
            _kv("Retailer", entry.retailer),
            _kv("Location", entry.sampleLocation),
            _kv("SKU", entry.sku),
            if (entry.department.isNotEmpty) _kv("Dept", entry.department),
            _kv("Qty", entry.qty.toString()),
            _kv("Weight", "${entry.weight} ${entry.weightUnit}"),
            _kv("Dimension", "${entry.dimension} ${entry.dimensionUnit}"),
            if (entry.hasPackagingLabel && entry.packagingType.isNotEmpty) _kv("Packaging", entry.packagingType),

            // ✅ Tracking mark show (NEW)
            _kv("Tracking Mark", entry.hasTrackingMark ? "YES" : "NO"),

            if (entry.remarks.isNotEmpty) _kv("Remarks", entry.remarks),
            const SizedBox(height: 12),
            Text("Product Images", style: textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: entry.productImages.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final f = entry.productImages[i];
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(f.path),
                      width: 140,
                      height: 92,
                      fit: BoxFit.cover,
                    ),
                  );
                },
              ),
            ),
            if (entry.hasPackagingLabel && entry.packagingImage != null) ...[
              const SizedBox(height: 12),
              Text("Packaging Image", style: textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(entry.packagingImage!.path),
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],

            // ✅ Tracking mark image show (NEW)
            if (entry.hasTrackingMark && entry.trackingMarkImage != null) ...[
              const SizedBox(height: 12),
              Text("Tracking Mark Image", style: textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(entry.trackingMarkImage!.path),
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],

            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 95,
            child: Text(
              k,
              style: textTheme.bodySmall!.copyWith(
                color: Colors.black.withOpacity(0.55),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              v,
              style: textTheme.bodySmall!.copyWith(color: Colors.black.withOpacity(0.85)),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuccessMiniSheet extends StatelessWidget {
  const _SuccessMiniSheet({required this.headerId, required this.detailId});
  final int headerId;
  final int? detailId;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: appTheme.white,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 44),
            const SizedBox(height: 10),
            Text("Submitted Successfully",
                style: textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(
              detailId == null ? "Header ID: $headerId" : "Header ID: $headerId  •  Detail ID: $detailId",
              style: textTheme.bodySmall!.copyWith(color: Colors.black.withOpacity(0.6)),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "OK",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}


