


//
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
// import 'package:mobile_scanner/mobile_scanner.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
// import 'package:pran_rfl_erp/core/utils/healper_functions.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
//
// class OpmC38Screen extends StatelessWidget {
//   const OpmC38Screen({super.key, required this.fromName});
//
//   static const String routeName = "OPM-C-38-SCREEN";
//   static const String routePath = "/OPM-C-38-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return _OpmC38Body(fromName: fromName);
//   }
// }
//
// class _OpmC38Body extends StatefulWidget {
//   const _OpmC38Body({required this.fromName});
//
//   final String fromName;
//
//   @override
//   State<_OpmC38Body> createState() => _OpmC38BodyState();
// }
//
// class _OpmC38BodyState extends State<_OpmC38Body> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   late UserInfoModel loggedUser;
//
//   final TextEditingController _detailIdController = TextEditingController();
//   final TextEditingController _approvedByController = TextEditingController();
//   final TextEditingController _recipientNameController = TextEditingController();
//   final TextEditingController _recipientLocationController =
//   TextEditingController();
//   final TextEditingController _remarksController = TextEditingController();
//
//   bool _isSubmitting = false;
//   int? _statusCode;
//   String _responseText = '';
//   String _lastScannedRaw = '';
//
//   int? _scannedHeaderId;
//   int? _scannedDetailId;
//   String? _scannedSku;
//   String? _scannedQty;
//   String? _scannedUom;
//   String? _scannedRetailer;
//   String? _scannedDate;
//
//   static const String _baseUrl =
//       'https://ego.rflgroupbd.com:8077/ords/rpro/opm/batch/SmplTnsfDtl';
//
//   @override
//   void initState() {
//     super.initState();
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//
//     _recipientNameController.text = loggedUser.userId.toString();
//   }
//
//   QrParsedData? _parseQrData(String raw) {
//     final text = raw.trim();
//     if (text.isEmpty) return null;
//
//     // Expected:
//     // 722|942|262737|12|PCS|Aldi|10 Mar 2026
//     final parts = text
//         .split('|')
//         .map((e) => e.trim())
//         .where((e) => e.isNotEmpty)
//         .toList();
//
//     if (parts.length >= 2) {
//       final headerId = int.tryParse(parts[0]);
//       final detailId = int.tryParse(parts[1]);
//
//       if (headerId != null && detailId != null) {
//         return QrParsedData(
//           headerId: headerId,
//           detailId: detailId,
//           sku: parts.length > 2 ? parts[2] : null,
//           qty: parts.length > 3 ? parts[3] : null,
//           uom: parts.length > 4 ? parts[4] : null,
//           retailer: parts.length > 5 ? parts[5] : null,
//           date: parts.length > 6 ? parts[6] : null,
//           raw: text,
//         );
//       }
//     }
//
//     // Fallback: only number scanned -> treat as detail id
//     if (RegExp(r'^\d+$').hasMatch(text)) {
//       final detailId = int.tryParse(text);
//       if (detailId != null) {
//         return QrParsedData(
//           headerId: null,
//           detailId: detailId,
//           raw: text,
//         );
//       }
//     }
//
//     return null;
//   }
//
//   Future<void> _scanDetailQr() async {
//     final controller = MobileScannerController();
//
//     try {
//       final data = await buildScanner(context, controller);
//       if (!mounted) return;
//
//       final scanned = data.trim();
//       if (scanned.isEmpty) return;
//
//       final parsed = _parseQrData(scanned);
//
//       if (parsed == null) {
//         setState(() {
//           _lastScannedRaw = scanned;
//           _scannedHeaderId = null;
//           _scannedDetailId = null;
//           _scannedSku = null;
//           _scannedQty = null;
//           _scannedUom = null;
//           _scannedRetailer = null;
//           _scannedDate = null;
//           _detailIdController.clear();
//         });
//
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text("QR format invalid. Detail ID পাওয়া যায়নি"),
//             backgroundColor: Colors.red,
//           ),
//         );
//         return;
//       }
//
//       setState(() {
//         _lastScannedRaw = parsed.raw;
//         _scannedHeaderId = parsed.headerId;
//         _scannedDetailId = parsed.detailId;
//         _scannedSku = parsed.sku;
//         _scannedQty = parsed.qty;
//         _scannedUom = parsed.uom;
//         _scannedRetailer = parsed.retailer;
//         _scannedDate = parsed.date;
//         _detailIdController.text = parsed.detailId.toString();
//       });
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             "Scanned successfully. Detail ID: ${parsed.detailId}",
//           ),
//           backgroundColor: Colors.green,
//         ),
//       );
//     } catch (e) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("QR scan failed: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       controller.dispose();
//     }
//   }
//
//   Future<void> _submitTransfer() async {
//     if (!_formKey.currentState!.validate()) return;
//
//     FocusScope.of(context).unfocus();
//
//     setState(() {
//       _isSubmitting = true;
//       _statusCode = null;
//       _responseText = '';
//     });
//
//     try {
//       final uri = Uri.parse(_baseUrl).replace(
//         queryParameters: {
//           'P_DTL_ID': _detailIdController.text.trim(),
//           'P_REQUESTED_BY': loggedUser.userId.toString(),
//           'P_APPROVED_BY': _approvedByController.text.trim(),
//           'P_RECIPIENT_NAME': _recipientNameController.text.trim(),
//           'P_RECIPIENT_LOCATION': _recipientLocationController.text.trim(),
//           'P_REMARKS': _remarksController.text.trim(),
//         },
//       );
//
//       final request = http.Request('POST', uri);
//       request.headers.addAll(const {
//         'Accept': 'application/json',
//       });
//       request.body = '';
//       request.followRedirects = true;
//       request.maxRedirects = 3;
//
//       final response = await request.send();
//       final body = await response.stream.bytesToString();
//
//       String formattedBody;
//       try {
//         final decoded = jsonDecode(body);
//         const encoder = JsonEncoder.withIndent('  ');
//         formattedBody = encoder.convert(decoded);
//       } catch (_) {
//         formattedBody = body;
//       }
//
//       if (!mounted) return;
//
//       setState(() {
//         _statusCode = response.statusCode;
//         _responseText = formattedBody;
//       });
//
//       final isSuccess = response.statusCode >= 200 && response.statusCode < 300;
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             isSuccess
//                 ? "Submitted successfully"
//                 : "Request failed (${response.statusCode})",
//           ),
//           backgroundColor: isSuccess ? Colors.green : Colors.red,
//         ),
//       );
//     } catch (e) {
//       if (!mounted) return;
//
//       setState(() {
//         _statusCode = -1;
//         _responseText = e.toString();
//       });
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Error: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       if (!mounted) return;
//       setState(() {
//         _isSubmitting = false;
//       });
//     }
//   }
//
//   String? _requiredValidator(String? value, String label) {
//     if (value == null || value.trim().isEmpty) {
//       return "$label is required";
//     }
//     return null;
//   }
//
//   String? _numberValidator(String? value, String label) {
//     if (value == null || value.trim().isEmpty) {
//       return "$label is required";
//     }
//     if (int.tryParse(value.trim()) == null) {
//       return "$label must be numeric";
//     }
//     return null;
//   }
//
//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String label,
//     String? hint,
//     bool readOnly = false,
//     int maxLines = 1,
//     TextInputType? keyboardType,
//     List<TextInputFormatter>? inputFormatters,
//     String? Function(String?)? validator,
//     Widget? suffixIcon,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 14),
//       child: TextFormField(
//         controller: controller,
//         readOnly: readOnly,
//         maxLines: maxLines,
//         keyboardType: keyboardType,
//         inputFormatters: inputFormatters,
//         validator: validator,
//         decoration: InputDecoration(
//           labelText: label,
//           hintText: hint,
//           suffixIcon: suffixIcon,
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           contentPadding: const EdgeInsets.symmetric(
//             horizontal: 14,
//             vertical: 14,
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _infoTile(String label, String value) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
//       decoration: BoxDecoration(
//         color: Colors.grey.shade100,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: Colors.grey.shade300),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             label,
//             style: const TextStyle(
//               fontSize: 11,
//               color: Colors.grey,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             value,
//             style: const TextStyle(
//               fontSize: 14,
//               fontWeight: FontWeight.w700,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _detailIdController.dispose();
//     _approvedByController.dispose();
//     _recipientNameController.dispose();
//     _recipientLocationController.dispose();
//     _remarksController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final t = Theme.of(context).textTheme;
//
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       appBar: CommonAppBar(appBartitle: widget.fromName),
//       body: SafeArea(
//         child: ListView(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
//           children: [
//             Card(
//               elevation: 1,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(14),
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.all(14),
//                 child: Form(
//                   key: _formKey,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         "Sample Transfer Detail",
//                         style: t.titleMedium?.copyWith(
//                           fontWeight: FontWeight.w700,
//                         ),
//                       ),
//                       const SizedBox(height: 14),
//
//                       ReadQrWidget(
//                         qrType: "Detail ID QR",
//                         onPressed: _scanDetailQr,
//                       ),
//
//                       const SizedBox(height: 12),
//
//                       _buildTextField(
//                         controller: _detailIdController,
//                         label: "Detail ID",
//                         hint: "Scan QR to get Detail ID",
//                         readOnly: true,
//                         keyboardType: TextInputType.number,
//                         validator: (v) => _numberValidator(v, "Detail ID"),
//                         suffixIcon: IconButton(
//                           onPressed: _scanDetailQr,
//                           icon: const Icon(Icons.qr_code_scanner),
//                         ),
//                       ),
//
//                       _buildTextField(
//                         controller: _approvedByController,
//                         label: "Approved By",
//                         hint: "Enter approver id",
//                         keyboardType: TextInputType.number,
//                         inputFormatters:  [
//                           FilteringTextInputFormatter.digitsOnly,
//                         ],
//                         validator: (v) => _numberValidator(v, "Approved By"),
//                       ),
//
//                       _buildTextField(
//                         controller: _recipientNameController,
//                         label: "Recipient Name",
//                         hint: "Enter recipient name / id",
//                         validator: (v) =>
//                             _requiredValidator(v, "Recipient Name"),
//                       ),
//
//                       _buildTextField(
//                         controller: _recipientLocationController,
//                         label: "Recipient Location",
//                         hint: "Enter recipient location",
//                         keyboardType: TextInputType.number,
//                         inputFormatters:  [
//                           FilteringTextInputFormatter.digitsOnly,
//                         ],
//                         validator: (v) =>
//                             _numberValidator(v, "Recipient Location"),
//                       ),
//
//                       _buildTextField(
//                         controller: _remarksController,
//                         label: "Remarks",
//                         hint: "Enter remarks",
//                         maxLines: 3,
//                         validator: (v) => _requiredValidator(v, "Remarks"),
//                       ),
//
//                       const SizedBox(height: 6),
//
//                       SizedBox(
//                         width: double.infinity,
//                         height: 48,
//                         child: ElevatedButton(
//                           onPressed: _isSubmitting ? null : _submitTransfer,
//                           child: _isSubmitting
//                               ? const SizedBox(
//                             height: 18,
//                             width: 18,
//                             child: CircularProgressIndicator(
//                               strokeWidth: 2.2,
//                               color: Colors.white,
//                             ),
//                           )
//                               : const Text("Submit"),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//
//             if (_lastScannedRaw.isNotEmpty) ...[
//               const SizedBox(height: 12),
//               Card(
//                 elevation: 1,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(14),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(14),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         "Scanned QR Info",
//                         style: t.titleSmall?.copyWith(
//                           fontWeight: FontWeight.w700,
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       Wrap(
//                         spacing: 10,
//                         runSpacing: 10,
//                         children: [
//                           if (_scannedHeaderId != null)
//                             SizedBox(
//                               width: 150,
//                               child: _infoTile(
//                                 "Header ID",
//                                 _scannedHeaderId.toString(),
//                               ),
//                             ),
//                           if (_scannedDetailId != null)
//                             SizedBox(
//                               width: 150,
//                               child: _infoTile(
//                                 "Detail ID",
//                                 _scannedDetailId.toString(),
//                               ),
//                             ),
//                           if ((_scannedSku ?? '').isNotEmpty)
//                             SizedBox(
//                               width: 150,
//                               child: _infoTile(
//                                 "SKU",
//                                 _scannedSku!,
//                               ),
//                             ),
//                           if ((_scannedQty ?? '').isNotEmpty)
//                             SizedBox(
//                               width: 150,
//                               child: _infoTile(
//                                 "Qty",
//                                 _scannedUom == null || _scannedUom!.isEmpty
//                                     ? _scannedQty!
//                                     : "${_scannedQty!} ${_scannedUom!}",
//                               ),
//                             ),
//                           if ((_scannedRetailer ?? '').isNotEmpty)
//                             SizedBox(
//                               width: 150,
//                               child: _infoTile(
//                                 "Retailer",
//                                 _scannedRetailer!,
//                               ),
//                             ),
//                           if ((_scannedDate ?? '').isNotEmpty)
//                             SizedBox(
//                               width: 150,
//                               child: _infoTile(
//                                 "Date",
//                                 _scannedDate!,
//                               ),
//                             ),
//                         ],
//                       ),
//                       const SizedBox(height: 12),
//                       Container(
//                         width: double.infinity,
//                         padding: const EdgeInsets.all(12),
//                         decoration: BoxDecoration(
//                           color: Colors.grey.shade100,
//                           borderRadius: BorderRadius.circular(10),
//                           border: Border.all(color: Colors.grey.shade300),
//                         ),
//                         child: SelectableText(
//                           _lastScannedRaw,
//                           style: const TextStyle(
//                             fontSize: 13,
//                             height: 1.4,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//
//             if (_statusCode != null || _responseText.isNotEmpty) ...[
//               const SizedBox(height: 12),
//               Card(
//                 elevation: 1,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(14),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(14),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         "API Response",
//                         style: t.titleSmall?.copyWith(
//                           fontWeight: FontWeight.w700,
//                         ),
//                       ),
//                       const SizedBox(height: 10),
//                       if (_statusCode != null)
//                         Text(
//                           "Status Code: $_statusCode",
//                           style: const TextStyle(
//                             fontWeight: FontWeight.w700,
//                           ),
//                         ),
//                       if (_responseText.isNotEmpty) ...[
//                         const SizedBox(height: 10),
//                         Container(
//                           width: double.infinity,
//                           padding: const EdgeInsets.all(12),
//                           decoration: BoxDecoration(
//                             color: Colors.grey.shade100,
//                             borderRadius: BorderRadius.circular(10),
//                             border: Border.all(color: Colors.grey.shade300),
//                           ),
//                           child: SelectableText(
//                             _responseText,
//                             style: const TextStyle(
//                               fontSize: 13,
//                               height: 1.4,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class QrParsedData {
//   final int? headerId;
//   final int detailId;
//   final String? sku;
//   final String? qty;
//   final String? uom;
//   final String? retailer;
//   final String? date;
//   final String raw;
//
//   QrParsedData({
//     required this.headerId,
//     required this.detailId,
//     required this.raw,
//     this.sku,
//     this.qty,
//     this.uom,
//     this.retailer,
//     this.date,
//   });
// }










import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
import 'package:pran_rfl_erp/core/utils/healper_functions.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

class OpmC38Screen extends StatelessWidget {
  const OpmC38Screen({super.key, required this.fromName});

  static const String routeName = "OPM-C-38-SCREEN";
  static const String routePath = "/OPM-C-38-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return _OpmC38Body(fromName: fromName);
  }
}

class _OpmC38Body extends StatefulWidget {
  const _OpmC38Body({required this.fromName});

  final String fromName;

  @override
  State<_OpmC38Body> createState() => _OpmC38BodyState();
}

class _OpmC38BodyState extends State<_OpmC38Body> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late UserInfoModel loggedUser;

  final TextEditingController _approvedByController = TextEditingController();
  final TextEditingController _recipientNameController = TextEditingController();
  final TextEditingController _recipientLocationController =
  TextEditingController();
  final TextEditingController _remarksController = TextEditingController();

  bool _isSubmitting = false;
  int? _statusCode;
  String _responseText = '';

  int? _scannedHeaderId;
  int? _scannedDetailId;

  static const String _baseUrl =
      'https://ego.rflgroupbd.com:8077/ords/rpro/opm/batch/SmplTnsfDtl';

  @override
  void initState() {
    super.initState();
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    _recipientNameController.text = loggedUser.userId.toString();
  }

  QrParsedData? _parseQrData(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return null;

    // Expected:
    // 722|942|262737|12|PCS|Aldi|10 Mar 2026
    final parts = text
        .split('|')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    if (parts.length >= 2) {
      final headerId = int.tryParse(parts[0]);
      final detailId = int.tryParse(parts[1]);

      if (headerId != null && detailId != null) {
        return QrParsedData(
          headerId: headerId,
          detailId: detailId,
          raw: text,
        );
      }
    }

    if (RegExp(r'^\d+$').hasMatch(text)) {
      final detailId = int.tryParse(text);
      if (detailId != null) {
        return QrParsedData(
          headerId: null,
          detailId: detailId,
          raw: text,
        );
      }
    }

    return null;
  }

  Future<void> _scanDetailQr() async {
    final controller = MobileScannerController();

    try {
      final data = await buildScanner(context, controller);
      if (!mounted) return;

      final scanned = data.trim();
      if (scanned.isEmpty) return;

      final parsed = _parseQrData(scanned);

      if (parsed == null) {
        setState(() {
          _scannedHeaderId = null;
          _scannedDetailId = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("QR format invalid"),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      setState(() {
        _scannedHeaderId = parsed.headerId;
        _scannedDetailId = parsed.detailId;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("QR scanned successfully"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("QR scan failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      controller.dispose();
    }
  }

  Future<void> _submitTransfer() async {
    if (!_formKey.currentState!.validate()) return;

    if (_scannedDetailId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please scan QR first"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSubmitting = true;
      _statusCode = null;
      _responseText = '';
    });

    try {
      final uri = Uri.parse(_baseUrl).replace(
        queryParameters: {
          'P_DTL_ID': _scannedDetailId.toString(),
          'P_REQUESTED_BY': loggedUser.userId.toString(),
          'P_APPROVED_BY': _approvedByController.text.trim(),
          'P_RECIPIENT_NAME': _recipientNameController.text.trim(),
          'P_RECIPIENT_LOCATION': _recipientLocationController.text.trim(),
          'P_REMARKS': _remarksController.text.trim(),
        },
      );

      final request = http.Request('POST', uri);
      request.headers.addAll(const {'Accept': 'application/json'});
      request.body = '';
      request.followRedirects = true;
      request.maxRedirects = 3;

      final response = await request.send();
      final body = await response.stream.bytesToString();

      String formattedBody;
      try {
        final decoded = jsonDecode(body);
        const encoder = JsonEncoder.withIndent('  ');
        formattedBody = encoder.convert(decoded);
      } catch (_) {
        formattedBody = body;
      }

      if (!mounted) return;

      setState(() {
        _statusCode = response.statusCode;
        _responseText = formattedBody;
      });

      final isSuccess = response.statusCode >= 200 && response.statusCode < 300;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isSuccess
                ? "Submitted successfully"
                : "Request failed (${response.statusCode})",
          ),
          backgroundColor: isSuccess ? Colors.green : Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _statusCode = -1;
        _responseText = e.toString();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  String? _requiredValidator(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return "$label is required";
    }
    return null;
  }

  String? _numberValidator(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return "$label is required";
    }
    if (int.tryParse(value.trim()) == null) {
      return "$label must be numeric";
    }
    return null;
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    bool readOnly = false,
    int maxLines = 1,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        maxLines: maxLines,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _approvedByController.dispose();
    _recipientNameController.dispose();
    _recipientLocationController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Sample Transfer Detail",
                        style: t.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),

                      ReadQrWidget(
                        qrType: "Detail ID QR",
                        onPressed: _scanDetailQr,
                      ),

                      const SizedBox(height: 12),

                      _buildTextField(
                        controller: _approvedByController,
                        label: "Approved By",
                        hint: "Enter approver id",
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) => _numberValidator(v, "Approved By"),
                      ),

                      _buildTextField(
                        controller: _recipientNameController,
                        label: "Recipient Name",
                        hint: "Enter recipient name / id",
                        validator: (v) =>
                            _requiredValidator(v, "Recipient Name"),
                      ),

                      _buildTextField(
                        controller: _recipientLocationController,
                        label: "Recipient Location",
                        hint: "Enter recipient location",
                        keyboardType: TextInputType.number,
                        inputFormatters:  [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) =>
                            _numberValidator(v, "Recipient Location"),
                      ),

                      _buildTextField(
                        controller: _remarksController,
                        label: "Remarks",
                        hint: "Enter remarks",
                        maxLines: 3,
                        validator: (v) => _requiredValidator(v, "Remarks"),
                      ),

                      const SizedBox(height: 6),

                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _submitTransfer,
                          child: _isSubmitting
                              ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                              : const Text("Submit",style: TextStyle(color: Colors.white),),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            if (_statusCode != null || _responseText.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "API Response",
                        style: t.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (_statusCode != null)
                        Text(
                          "Status Code: $_statusCode",
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      if (_responseText.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: SelectableText(
                            _responseText,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class QrParsedData {
  final int? headerId;
  final int detailId;
  final String raw;

  QrParsedData({
    required this.headerId,
    required this.detailId,
    required this.raw,
  });
}




