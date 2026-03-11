

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pran_rfl_erp/app_data/models/qr_user_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
import 'package:pran_rfl_erp/global_blocs/bloc/qr_user_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';

import '../../../../core/utils/healper_functions.dart';

class OpmC38Screen extends StatelessWidget {
  const OpmC38Screen({super.key, required this.fromName});

  static const String routeName = "OPM-C-38-SCREEN";
  static const String routePath = "/OPM-C-38-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<QrUserBloc>(
          create: (context) => QrUserBloc(getService())..add(GetQrUsers()),
        ),
        BlocProvider<VariableStateHandlerCubit<QrUserData>>(
          create: (context) => VariableStateHandlerCubit<QrUserData>(),
        ),
      ],
      child: _OpmC38Body(fromName: fromName),
    );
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

  final TextEditingController _recipientLocationController =
  TextEditingController();
  final TextEditingController _remarksController = TextEditingController();

  bool _isSubmitting = false;
  int? _statusCode;
  String _responseText = '';

  int? _scannedHeaderId;
  int? _scannedDetailId;
  String _scannedRawText = '';

  static const String _baseUrl =
      'https://ego.rflgroupbd.com:8077/ords/rpro/opm/batch/SmplTnsfDtl';

  @override
  void initState() {
    super.initState();
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
  }

  QrParsedData? _parseQrData(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return null;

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
          _scannedRawText = '';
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
        _scannedRawText = parsed.raw;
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

    final selectedRecipient =
        context.read<VariableStateHandlerCubit<QrUserData>>().state;

    if (_scannedDetailId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please scan QR first"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (selectedRecipient == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select recipient"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (selectedRecipient.userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Selected recipient user id not found"),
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
          'P_APPROVED_BY': loggedUser.userId.toString(),
          'P_RECIPIENT_NAME': selectedRecipient.userId.toString(),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    bool readOnly = false,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SizedBox(
        height: 50,
        child: TextFormField(
          controller: controller,
          readOnly: readOnly,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          textAlignVertical: TextAlignVertical.center,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            isDense: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQrInfoCard() {
    if (_scannedDetailId == null && _scannedHeaderId == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10, bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (_scannedHeaderId != null)
                _buildMiniChip("Header", _scannedHeaderId.toString()),
              if (_scannedDetailId != null)
                _buildMiniChip("Detail", _scannedDetailId.toString()),
            ],
          ),
          if (_scannedRawText.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              _scannedRawText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMiniChip(String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Text(
        "$title: $value",
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  void dispose() {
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
                        qrType: "Item QR",
                        onPressed: _scanDetailQr,
                      ),

                      _buildQrInfoCard(),

                      BlocBuilder<QrUserBloc, QrUserState>(
                        builder: (context, state) {
                          return CustomDropdownSearch<QrUserData>(
                            hintText: "Select Recipient",
                            value: context
                                .watch<VariableStateHandlerCubit<QrUserData>>()
                                .state,
                            items: state is QrUserSuccess ? state.qrUsers : [],
                            enabled: state is QrUserSuccess
                                ? state.qrUsers.isNotEmpty
                                : false,
                            onChanged: (value) {
                              FocusManager.instance.primaryFocus?.unfocus();
                              if (value != null) {
                                context
                                    .read<VariableStateHandlerCubit<QrUserData>>()
                                    .update(value);
                              }
                            },
                          );
                        },
                      ),

                      const SizedBox(height: 12),

                      _buildTextField(
                        controller: _recipientLocationController,
                        label: "Recipient Location",
                        hint: "Enter recipient location",
                        keyboardType: TextInputType.text,
                        validator: (v) =>
                            _requiredValidator(v, "Recipient Location"),
                      ),

                      _buildTextField(
                        controller: _remarksController,
                        label: "Remarks",
                        hint: "Enter remarks",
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
                              : const Text(
                            "Submit",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // if (_statusCode != null || _responseText.isNotEmpty) ...[
            //   const SizedBox(height: 12),
            //   Card(
            //     elevation: 1,
            //     shape: RoundedRectangleBorder(
            //       borderRadius: BorderRadius.circular(14),
            //     ),
            //     child: Padding(
            //       padding: const EdgeInsets.all(14),
            //       child: Column(
            //         crossAxisAlignment: CrossAxisAlignment.start,
            //         children: [
            //           Text(
            //             "API Response",
            //             style: t.titleSmall?.copyWith(
            //               fontWeight: FontWeight.w700,
            //             ),
            //           ),
            //           const SizedBox(height: 10),
            //           if (_statusCode != null)
            //             Text(
            //               "Status Code: $_statusCode",
            //               style: const TextStyle(
            //                 fontWeight: FontWeight.w700,
            //               ),
            //             ),
            //           if (_responseText.isNotEmpty) ...[
            //             const SizedBox(height: 10),
            //             Container(
            //               width: double.infinity,
            //               padding: const EdgeInsets.all(12),
            //               decoration: BoxDecoration(
            //                 color: Colors.grey.shade100,
            //                 borderRadius: BorderRadius.circular(10),
            //                 border: Border.all(color: Colors.grey.shade300),
            //               ),
            //               child: SelectableText(
            //                 _responseText,
            //                 style: const TextStyle(
            //                   fontSize: 13,
            //                   height: 1.4,
            //                 ),
            //               ),
            //             ),
            //           ],
            //         ],
            //       ),
            //     ),
            //   ),
            // ],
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