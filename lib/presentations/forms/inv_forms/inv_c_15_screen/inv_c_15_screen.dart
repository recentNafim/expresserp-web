



// import 'dart:developer';
// import 'dart:typed_data';
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:image_picker/image_picker.dart';
//
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/rack_qr_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_11_screen/bloc/grn_rcv_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_15_screen/widgets/inv_c15_pdf_service.dart';
//
// import 'models/inv_c15_label_data.dart';
//
// /// ✅ যদি তোমার প্রজেক্টে আগে থেকেই থাকে, তাহলে inv_c15_pdf_service.dart এ এটাকেই রাখো/replace করো
//
//
// class InvC15Screen extends StatelessWidget {
//   const InvC15Screen({super.key, required this.fromName});
//   static const String routeName = "INV-C-15-SCREEN";
//   static const String routePath = "/INV-C-15-SCREEN";
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (context) => GrnRcvBloc(getService())),
//         BlocProvider(create: (context) => RackQrCubit()),
//         BlocProvider(create: (context) => ItemQrCubit()),
//       ],
//       child: InvC15ScreenBody(fromName: fromName),
//     );
//   }
// }
//
// class InvC15ScreenBody extends StatefulWidget {
//   const InvC15ScreenBody({super.key, required this.fromName});
//   final String fromName;
//
//   @override
//   State<InvC15ScreenBody> createState() => _InvC15ScreenBodyState();
// }
//
// class _InvC15ScreenBodyState extends State<InvC15ScreenBody> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   // ===== Controllers =====
//   final TextEditingController itemCodeController = TextEditingController();
//   final TextEditingController itemNameController = TextEditingController();
//
//   final TextEditingController perUnitPriceController = TextEditingController();
//   final TextEditingController uomController = TextEditingController();
//
//   final TextEditingController cvmController = TextEditingController();
//   final TextEditingController weightController = TextEditingController();
//
//   final TextEditingController fobController = TextEditingController();
//
//   // ===== FocusNodes =====
//   final FocusNode itemCodeFocus = FocusNode();
//   final FocusNode itemNameFocus = FocusNode();
//
//   final FocusNode perUnitPriceFocus = FocusNode();
//   final FocusNode uomFocus = FocusNode();
//
//   final FocusNode cvmFocus = FocusNode();
//   final FocusNode weightFocus = FocusNode();
//
//   final FocusNode fobFocus = FocusNode();
//
//   bool _isSubmitting = false;
//
//   // Picture
//   Uint8List? _pictureBytes;
//   String? _pictureName;
//   bool _pictureError = false;
//
//   late UserInfoModel loggedUser;
//
//   @override
//   void initState() {
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//     super.initState();
//   }
//
//   @override
//   void dispose() {
//     itemCodeController.dispose();
//     itemNameController.dispose();
//
//     perUnitPriceController.dispose();
//     uomController.dispose();
//
//     cvmController.dispose();
//     weightController.dispose();
//
//     fobController.dispose();
//
//     itemCodeFocus.dispose();
//     itemNameFocus.dispose();
//
//     perUnitPriceFocus.dispose();
//     uomFocus.dispose();
//
//     cvmFocus.dispose();
//     weightFocus.dispose();
//
//     fobFocus.dispose();
//
//     super.dispose();
//   }
//
//   void _resetForm() {
//     setState(() {
//       _isSubmitting = false;
//       _pictureBytes = null;
//       _pictureName = null;
//       _pictureError = false;
//     });
//
//     itemCodeController.clear();
//     itemNameController.clear();
//
//     perUnitPriceController.clear();
//     uomController.clear();
//
//     cvmController.clear();
//     weightController.clear();
//
//     fobController.clear();
//
//     itemCodeFocus.unfocus();
//     itemNameFocus.unfocus();
//     perUnitPriceFocus.unfocus();
//     uomFocus.unfocus();
//     cvmFocus.unfocus();
//     weightFocus.unfocus();
//     fobFocus.unfocus();
//   }
//
//   Future<void> _pickPicture() async {
//     try {
//       final picker = ImagePicker();
//       final XFile? file = await picker.pickImage(
//         source: ImageSource.gallery,
//         imageQuality: 80,
//         maxWidth: 1400,
//       );
//       if (file == null) return;
//
//       final bytes = await file.readAsBytes();
//       setState(() {
//         _pictureBytes = bytes;
//         _pictureName = file.name;
//         _pictureError = false;
//       });
//     } catch (e) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Picture pick failed: $e"), backgroundColor: Colors.red),
//       );
//     }
//   }
//
//   Future<void> _submit() async {
//     if (_isSubmitting) return;
//
//     final isValid = _formKey.currentState?.validate() ?? false;
//     if (!isValid) return;
//
//     // Picture required করলে এটা চালু রাখো
//     if (_pictureBytes == null) {
//       setState(() => _pictureError = true);
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please select a picture"), backgroundColor: Colors.red),
//       );
//       return;
//     }
//
//     setState(() => _isSubmitting = true);
//
//     try {
//       final data = InvC15LabelData(
//         itemCode: itemCodeController.text.trim(),
//         itemName: itemNameController.text.trim(),
//         perUnitPrice: perUnitPriceController.text.trim(),
//         uom: uomController.text.trim(),
//         weight: weightController.text.trim(),
//         cvm: cvmController.text.trim(),
//         fob: fobController.text.trim(),
//         pictureBytes: _pictureBytes,
//       );
//
//
//
//       log("INV-C-15 FORM DATA => ${data.toJson()}");
//
//       await InvC15PdfService.previewAndPrint(data);
//
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Print Preview Opened ✅")),
//       );
//     } catch (e, st) {
//       log("INV-C-15 PDF/PRINT ERROR => $e", stackTrace: st);
//
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("PDF/Print Failed: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       if (mounted) setState(() => _isSubmitting = false);
//     }
//   }
//
//   Widget _rowGap() => const SizedBox(width: 12);
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CommonAppBar(appBartitle: widget.fromName),
//       body: BlocListener<GrnRcvBloc, GrnRcvState>(
//         listener: (context, state) {
//           if (state.isSuccess) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(
//                 content: const Text("Receive Successful"),
//                 backgroundColor: appTheme.primary,
//               ),
//             );
//
//             context.read<ItemQrCubit>().resetItemData();
//             context.read<RackQrCubit>().resetRackData();
//
//             _resetForm();
//           } else if (state.error != null) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(
//                 content: Text("Receive Failed: ${state.error.toString()}"),
//                 backgroundColor: Colors.red,
//               ),
//             );
//             setState(() => _isSubmitting = false);
//           }
//         },
//         child: SafeArea(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 children: [
//                   // ===== Item Code =====
//                   CommonTextFieldWidget(
//                     controller: itemCodeController,
//                     focusNode: itemCodeFocus,
//                     labelText: "Item Code",
//                     hintText: "Enter item code",
//                     validator: (v) {
//                       if (v == null || v.trim().isEmpty) return "Item Code required";
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 12),
//
//                   // ===== Item Name =====
//                   CommonTextFieldWidget(
//                     controller: itemNameController,
//                     focusNode: itemNameFocus,
//                     labelText: "Item Name",
//                     hintText: "Enter item name",
//                     validator: (v) {
//                       if (v == null || v.trim().isEmpty) return "Item Name required";
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 12),
//
//                   // ✅ Per Unit Price + UOM (same row)
//                   Row(
//                     children: [
//                       Expanded(
//                         child: CommonTextFieldWidget(
//                           controller: perUnitPriceController,
//                           focusNode: perUnitPriceFocus,
//                           labelText: "Per Unit Price",
//                           hintText: "e.g. 12.50",
//                           keyboardType: const TextInputType.numberWithOptions(decimal: true),
//                           inputFormatters: [
//                             FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,4}')),
//                             LengthLimitingTextInputFormatter(12),
//                           ],
//                           validator: (v) {
//                             if (v == null || v.trim().isEmpty) return "Price required";
//                             final d = double.tryParse(v.trim());
//                             if (d == null || d <= 0) return "Enter valid price";
//                             return null;
//                           },
//                         ),
//                       ),
//                       _rowGap(),
//                       Expanded(
//                         child: CommonTextFieldWidget(
//                           controller: uomController,
//                           focusNode: uomFocus,
//                           labelText: "UOM",
//                           hintText: "e.g. PCS / KG",
//                           inputFormatters: [LengthLimitingTextInputFormatter(12)],
//                           validator: (v) {
//                             if (v == null || v.trim().isEmpty) return "UOM required";
//                             return null;
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),
//
//                   // ✅ CVM + Weight (same row)
//                   Row(
//                     children: [
//                       Expanded(
//                         child: CommonTextFieldWidget(
//                           controller: cvmController,
//                           focusNode: cvmFocus,
//                           labelText: "Dimension (CVM)",
//                           hintText: "e.g. 20x10x5",
//                           inputFormatters: [LengthLimitingTextInputFormatter(30)],
//                           validator: (v) {
//                             if (v == null || v.trim().isEmpty) return "Dimension required";
//                             return null;
//                           },
//                         ),
//                       ),
//                       _rowGap(),
//                       Expanded(
//                         child: CommonTextFieldWidget(
//                           controller: weightController,
//                           focusNode: weightFocus,
//                           labelText: "Weight",
//                           hintText: "e.g. 1.25",
//                           keyboardType: const TextInputType.numberWithOptions(decimal: true),
//                           inputFormatters: [
//                             FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,4}')),
//                             LengthLimitingTextInputFormatter(12),
//                           ],
//                           validator: (v) {
//                             if (v == null || v.trim().isEmpty) return "Weight required";
//                             final d = double.tryParse(v.trim());
//                             if (d == null || d <= 0) return "Enter valid weight";
//                             return null;
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),
//
//                   // ✅ FOB + Picture (same row)
//                   Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Expanded(
//                         child: CommonTextFieldWidget(
//                           controller: fobController,
//                           focusNode: fobFocus,
//                           labelText: "FOB",
//                           hintText: "e.g. 100",
//                           keyboardType: const TextInputType.numberWithOptions(decimal: true),
//                           inputFormatters: [
//                             FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,4}')),
//                             LengthLimitingTextInputFormatter(12),
//                           ],
//                           validator: (v) {
//                             if (v == null || v.trim().isEmpty) return "FOB required";
//                             final d = double.tryParse(v.trim());
//                             if (d == null || d <= 0) return "Enter valid FOB";
//                             return null;
//                           },
//                         ),
//                       ),
//                       _rowGap(),
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//
//                             InkWell(
//                               onTap: _pickPicture,
//                               borderRadius: BorderRadius.circular(12),
//                               child: Container(
//                                 height: 56,
//                                 padding: const EdgeInsets.symmetric(horizontal: 12),
//                                 decoration: BoxDecoration(
//                                   borderRadius: BorderRadius.circular(12),
//                                   border: Border.all(
//                                     color: _pictureError ? Colors.red : Colors.grey.shade400,
//                                   ),
//                                   color: Colors.white,
//                                 ),
//                                 child: Row(
//                                   children: [
//                                     const Icon(Icons.image_outlined),
//                                     const SizedBox(width: 10),
//                                     Expanded(
//                                       child: Text(
//                                         _pictureName ?? "Select picture",
//                                         maxLines: 1,
//                                         overflow: TextOverflow.ellipsis,
//                                         style: TextStyle(color: Colors.grey.shade700),
//                                       ),
//                                     ),
//                                     const Icon(Icons.upload_file),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                             if (_pictureBytes != null) ...[
//                               const SizedBox(height: 8),
//                               ClipRRect(
//                                 borderRadius: BorderRadius.circular(12),
//                                 child: Container(
//                                   height: 90,
//                                   width: double.infinity,
//                                   color: Colors.grey.shade100,
//                                   child: Image.memory(
//                                     _pictureBytes!,
//                                     fit: BoxFit.cover,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//
//                   const SizedBox(height: 18),
//
//                   // ===== Submit =====
//                   SizedBox(
//                     width: double.infinity,
//                     height: 48,
//                     child: ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: appTheme.primary,
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                       ),
//                       onPressed: _isSubmitting ? null : _submit,
//                       child: _isSubmitting
//                           ? const SizedBox(
//                         height: 18,
//                         width: 18,
//                         child: CircularProgressIndicator(strokeWidth: 2),
//                       )
//                           : const Text("Submit", style: TextStyle(color: Colors.white)),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//       bottomNavigationBar: const UserDetailsWidget(),
//     );
//   }
// }








import 'dart:convert';
import 'dart:developer';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/rack_qr_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_11_screen/bloc/grn_rcv_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_15_screen/widgets/inv_c15_pdf_service.dart';

import 'models/inv_c15_label_data.dart';

class InvC15Screen extends StatelessWidget {
  const InvC15Screen({super.key, required this.fromName});
  static const String routeName = "INV-C-15-SCREEN";
  static const String routePath = "/INV-C-15-SCREEN";
  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => GrnRcvBloc(getService())),
        BlocProvider(create: (context) => RackQrCubit()),
        BlocProvider(create: (context) => ItemQrCubit()),
      ],
      child: InvC15ScreenBody(fromName: fromName),
    );
  }
}

class InvC15ScreenBody extends StatefulWidget {
  const InvC15ScreenBody({super.key, required this.fromName});
  final String fromName;

  @override
  State<InvC15ScreenBody> createState() => _InvC15ScreenBodyState();
}

class _InvC15ScreenBodyState extends State<InvC15ScreenBody> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // ===== Controllers =====
  final TextEditingController itemCodeController = TextEditingController();
  final TextEditingController itemNameController = TextEditingController();
  final TextEditingController perUnitPriceController = TextEditingController();
  final TextEditingController uomController = TextEditingController();
  final TextEditingController cvmController = TextEditingController(); // user may input 12x34x15
  final TextEditingController weightController = TextEditingController();
  final TextEditingController fobController = TextEditingController();

  // ===== FocusNodes =====
  final FocusNode itemCodeFocus = FocusNode();
  final FocusNode itemNameFocus = FocusNode();
  final FocusNode perUnitPriceFocus = FocusNode();
  final FocusNode uomFocus = FocusNode();
  final FocusNode cvmFocus = FocusNode();
  final FocusNode weightFocus = FocusNode();
  final FocusNode fobFocus = FocusNode();

  bool _isSubmitting = false;

  // Picture
  Uint8List? _pictureBytes;
  String? _pictureName;
  bool _pictureError = false;

  late UserInfoModel loggedUser;

  // ✅ ORDS POST API URL
  static const String _postUrl =
      "https://ego.rflgroupbd.com:8077/ords/rpro/Display_Room/Display_Room";

  @override
  void initState() {
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    super.initState();
  }

  @override
  void dispose() {
    itemCodeController.dispose();
    itemNameController.dispose();
    perUnitPriceController.dispose();
    uomController.dispose();
    cvmController.dispose();
    weightController.dispose();
    fobController.dispose();

    itemCodeFocus.dispose();
    itemNameFocus.dispose();
    perUnitPriceFocus.dispose();
    uomFocus.dispose();
    cvmFocus.dispose();
    weightFocus.dispose();
    fobFocus.dispose();
    super.dispose();
  }

  void _resetForm() {
    setState(() {
      _isSubmitting = false;
      _pictureBytes = null;
      _pictureName = null;
      _pictureError = false;
    });

    itemCodeController.clear();
    itemNameController.clear();
    perUnitPriceController.clear();
    uomController.clear();
    cvmController.clear();
    weightController.clear();
    fobController.clear();

    itemCodeFocus.unfocus();
    itemNameFocus.unfocus();
    perUnitPriceFocus.unfocus();
    uomFocus.unfocus();
    cvmFocus.unfocus();
    weightFocus.unfocus();
    fobFocus.unfocus();
  }

  Future<void> _pickPicture() async {
    try {
      final picker = ImagePicker();
      final XFile? file = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1400,
      );
      if (file == null) return;

      final bytes = await file.readAsBytes();
      setState(() {
        _pictureBytes = bytes;
        _pictureName = file.name;
        _pictureError = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Picture pick failed: $e"), backgroundColor: Colors.red),
      );
    }
  }

  // ---------- Helpers ----------
  num _numOrZero(String v) {
    final s = v.trim().replaceAll(',', '.');
    return num.tryParse(s) ?? 0;
  }

  /// ✅ CVM backend NUMBER, so send number always.
  /// - if user types direct number => use it
  /// - if user types 12x34x15 => calculate volume (assume CM -> m³)
  /// - otherwise => 0
  num _cvmForApi(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return 0;

    final direct = num.tryParse(s.replaceAll(',', '.'));
    if (direct != null) return direct;

    final cleaned = s.toLowerCase().replaceAll(' ', '');
    final parts = cleaned.split(RegExp(r'[x×*]')); // x, ×, *
    if (parts.length == 3) {
      final a = num.tryParse(parts[0]);
      final b = num.tryParse(parts[1]);
      final c = num.tryParse(parts[2]);
      if (a != null && b != null && c != null) {
        // CM => m³
        return (a * b * c) / 1000000;
      }
    }
    return 0;
  }















  /// ✅ POST to ORDS with base64 image
  // Future<void> _postToDisplayRoom(InvC15LabelData data) async {
  //   final uri = Uri.parse(_postUrl);
  //
  //   if (data.pictureBytes == null || data.pictureBytes!.isEmpty) {
  //     throw Exception("Picture is required for this API");
  //   }
  //
  //   final pictureB64 = base64Encode(data.pictureBytes!); // raw base64 (no prefix)
  //
  //   final payload = <String, dynamic>{
  //     "l_item_code": data.itemCode.trim(),
  //     "l_item_name": data.itemName.trim(),
  //     "l_perunit_price": _numOrZero(data.perUnitPrice), // number
  //     "l_uom": data.uom.trim().toUpperCase(),
  //     "l_cvm": _cvmForApi(data.cvm), // ✅ number
  //     "l_weight": _numOrZero(data.weight), // number
  //     "l_fob": _numOrZero(data.fob), // number
  //     "l_picture_base64": pictureB64, // base64 string
  //   };
  //
  //   debugPrint("✅ DISPLAY_ROOM POST => $uri");
  //   debugPrint("➡️ Payload (no base64 shown) => "
  //       "${jsonEncode({...payload}..remove('l_picture_base64'))}");
  //   debugPrint("➡️ pictureB64 length => ${pictureB64.length}");
  //
  //   final resp = await http
  //       .post(
  //     uri,
  //     headers: const {
  //       "Content-Type": "application/json",
  //       "Accept": "application/json",
  //     },
  //     body: jsonEncode(payload),
  //   )
  //       .timeout(const Duration(seconds: 60));
  //
  //   debugPrint("⬅️ HTTP ${resp.statusCode} => "
  //       "${resp.body.length > 800 ? resp.body.substring(0, 800) : resp.body}");
  //
  //   if (resp.statusCode < 200 || resp.statusCode >= 300) {
  //     throw Exception("POST failed: HTTP ${resp.statusCode} => ${resp.body}");
  //   }
  // }










  Future<void> _postToDisplayRoom(InvC15LabelData data) async {
    final uri = Uri.parse(_postUrl);

    if (data.pictureBytes == null || data.pictureBytes!.isEmpty) {
      throw Exception("Picture is required for this API");
    }

    final pictureB64 = base64Encode(data.pictureBytes!);

    final payload = <String, dynamic>{
      "l_item_code": data.itemCode.trim(),
      "l_item_name": data.itemName.trim(),
      "l_perunit_price": _numOrZero(data.perUnitPrice), // number
      "l_uom": data.uom.trim().toUpperCase(),
      "l_cvm": data.cvm.trim(), // ✅ STRING (exact)
      "l_weight": _numOrZero(data.weight), // number
      "l_fob": _numOrZero(data.fob), // number
      "l_picture_base64": pictureB64,
    };

    debugPrint("✅ DISPLAY_ROOM POST => $uri");
    debugPrint("➡️ Payload (no base64 shown) => "
        "${jsonEncode({...payload}..remove('l_picture_base64'))}");
    debugPrint("➡️ pictureB64 length => ${pictureB64.length}");

    final resp = await http
        .post(
      uri,
      headers: const {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode(payload),
    )
        .timeout(const Duration(seconds: 60));

    debugPrint("⬅️ HTTP ${resp.statusCode} => ${resp.body}");

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception("POST failed: HTTP ${resp.statusCode} => ${resp.body}");
    }
  }















  Future<void> _submit() async {
    if (_isSubmitting) return;

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    if (_pictureBytes == null) {
      setState(() => _pictureError = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a picture"), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final data = InvC15LabelData(
        itemCode: itemCodeController.text.trim(),
        itemName: itemNameController.text.trim(),
        perUnitPrice: perUnitPriceController.text.trim(),
        uom: uomController.text.trim(),
        weight: weightController.text.trim(),
        cvm: cvmController.text.trim(),
        fob: fobController.text.trim(),
        pictureBytes: _pictureBytes,
      );

      log("INV-C-15 FORM DATA => ${data.toJson()}");

      // ✅ 1) POST to API
      await _postToDisplayRoom(data);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Data saved successfully ✅"),
          backgroundColor: appTheme.primary,
        ),
      );

      // ✅ 2) then open PDF preview/print
      await InvC15PdfService.previewAndPrint(data);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Print Preview Opened ✅")),
      );
    } catch (e, st) {
      log("INV-C-15 SUBMIT ERROR => $e", stackTrace: st);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Submit Failed: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Widget _rowGap() => const SizedBox(width: 12);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: BlocListener<GrnRcvBloc, GrnRcvState>(
        listener: (context, state) {
          if (state.isSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text("Receive Successful"),
                backgroundColor: appTheme.primary,
              ),
            );

            context.read<ItemQrCubit>().resetItemData();
            context.read<RackQrCubit>().resetRackData();
            _resetForm();
          } else if (state.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Receive Failed: ${state.error.toString()}"),
                backgroundColor: Colors.red,
              ),
            );
            setState(() => _isSubmitting = false);
          }
        },
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  CommonTextFieldWidget(
                    controller: itemCodeController,
                    focusNode: itemCodeFocus,
                    labelText: "Item Code",
                    hintText: "Enter item code",
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return "Item Code required";
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  CommonTextFieldWidget(
                    controller: itemNameController,
                    focusNode: itemNameFocus,
                    labelText: "Item Name",
                    hintText: "Enter item name",
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return "Item Name required";
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: CommonTextFieldWidget(
                          controller: perUnitPriceController,
                          focusNode: perUnitPriceFocus,
                          labelText: "Per Unit Price",
                          hintText: "e.g. 12.50",
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,4}')),
                            LengthLimitingTextInputFormatter(12),
                          ],
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return "Price required";
                            final d = double.tryParse(v.trim().replaceAll(',', '.'));
                            if (d == null || d <= 0) return "Enter valid price";
                            return null;
                          },
                        ),
                      ),
                      _rowGap(),
                      Expanded(
                        child: CommonTextFieldWidget(
                          controller: uomController,
                          focusNode: uomFocus,
                          labelText: "UOM",
                          hintText: "e.g. PCS / KG / RFT",
                          inputFormatters: [LengthLimitingTextInputFormatter(12)],
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return "UOM required";
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: CommonTextFieldWidget(
                          controller: cvmController,
                          focusNode: cvmFocus,
                          labelText: "Dimension (CVM)",
                          hintText: "e.g. 12x34x15 (cm) or 0.00612",
                          inputFormatters: [LengthLimitingTextInputFormatter(30)],
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return "Dimension/CVM required";
                            // backend NUMBER -> must be parseable OR dimension format
                            final cvm = _cvmForApi(v);
                            if (cvm == 0 && v.trim() != "0") {
                              // allow exact 0, but block unknown text
                              final cleaned = v.trim().toLowerCase().replaceAll(' ', '');
                              final parts = cleaned.split(RegExp(r'[x×*]'));
                              final direct = num.tryParse(cleaned.replaceAll(',', '.'));
                              if (direct == null && parts.length != 3) {
                                return "Enter number or format 12x34x15";
                              }
                            }
                            return null;
                          },
                        ),
                      ),
                      _rowGap(),
                      Expanded(
                        child: CommonTextFieldWidget(
                          controller: weightController,
                          focusNode: weightFocus,
                          labelText: "Weight",
                          hintText: "e.g. 1.25",
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,4}')),
                            LengthLimitingTextInputFormatter(12),
                          ],
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return "Weight required";
                            final d = double.tryParse(v.trim().replaceAll(',', '.'));
                            if (d == null || d <= 0) return "Enter valid weight";
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: CommonTextFieldWidget(
                          controller: fobController,
                          focusNode: fobFocus,
                          labelText: "FOB",
                          hintText: "e.g. 10",
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,4}')),
                            LengthLimitingTextInputFormatter(12),
                          ],
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return "FOB required";
                            final d = double.tryParse(v.trim().replaceAll(',', '.'));
                            if (d == null || d <= 0) return "Enter valid FOB";
                            return null;
                          },
                        ),
                      ),
                      _rowGap(),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              onTap: _isSubmitting ? null : _pickPicture,
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                height: 56,
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _pictureError ? Colors.red : Colors.grey.shade400,
                                  ),
                                  color: Colors.white,
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.image_outlined),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        _pictureName ?? "Select picture",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(color: Colors.grey.shade700),
                                      ),
                                    ),
                                    const Icon(Icons.upload_file),
                                  ],
                                ),
                              ),
                            ),
                            if (_pictureBytes != null) ...[
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  height: 90,
                                  width: double.infinity,
                                  color: Colors.grey.shade100,
                                  child: Image.memory(_pictureBytes!, fit: BoxFit.cover),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: appTheme.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _isSubmitting ? null : _submit,
                      child: _isSubmitting
                          ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : const Text("Submit", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const UserDetailsWidget(),
    );
  }
}

