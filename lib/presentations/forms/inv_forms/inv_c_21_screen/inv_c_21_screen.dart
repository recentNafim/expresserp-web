


import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import '../../../../app_data/models/user_info_model.dart';
import '../../../../app_dependency/di_container.dart';
import '../../../../common_widgets/common_app_bar_widget.dart';
import '../../../../common_widgets/user_details_widget.dart';
import '../../../../config/app_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../global_blocs/cubit/logged_user_info_cubit.dart';

class InvC21Screen extends StatefulWidget {
  const InvC21Screen({
    super.key,
    required this.fromName,
  });

  static const String routeName = "INV-C-21-SCREEN";
  static const String routePath = "/INV-C-21-SCREEN";

  final String fromName;

  @override
  State<InvC21Screen> createState() => _InvC21ScreenState();
}

class _InvC21ScreenState extends State<InvC21Screen> {
  late UserInfoModel loggedUser;

  final TextEditingController _shipmentController =
  TextEditingController();

  final FocusNode _shipmentFocusNode = FocusNode();

  late final AppConfig _config;
  late final String _baseUrl;

  bool _isSubmitting = false;

  // ============================================================
  // DYNAMIC URL
  // ============================================================
  Uri _u(
      String path, {
        Map<String, dynamic>? query,
      }) {
    final safePath =
    path.startsWith('/') ? path : '/$path';

    final uri = Uri.parse(
      "$_baseUrl$safePath",
    );

    if (query == null) {
      return uri;
    }

    return uri.replace(
      queryParameters: query.map(
            (key, value) => MapEntry(
          key,
          value.toString(),
        ),
      ),
    );
  }

  // ============================================================
  // INIT
  // ============================================================
  @override
  void initState() {
    super.initState();

    loggedUser = context
        .read<LoggedUserInfoCubit>()
        .state
        .userInfoModel!;

    try {
      _config = getService<AppConfig>();
    } catch (_) {
      _config = AppConfigImplRfl.instance;
    }

    _baseUrl = _config.baseUrl.replaceAll(
      RegExp(r'/$'),
      '',
    );

    debugPrint(
      "✅ INV-C-21 BASE URL => $_baseUrl",
    );
  }

  // ============================================================
  // DISPOSE
  // ============================================================
  @override
  void dispose() {
    _shipmentController.dispose();
    _shipmentFocusNode.dispose();

    super.dispose();
  }

  // ============================================================
  // SAFE JSON
  // ============================================================
  dynamic _safeJsonDecode(String body) {
    final text = body.trim();

    if (text.isEmpty) {
      return null;
    }

    try {
      return jsonDecode(text);
    } catch (_) {
      return null;
    }
  }

  // ============================================================
  // UPDATE SHIPMENT PRINT STATUS API
  //
  // POST:
  // /ords/rpro/invtran/userqr_shipment_print
  // ?P_SHIPMENT_NUMBER=175832
  // ============================================================
  Future<void> _submitShipmentNumber() async {
    if (_isSubmitting) return;

    FocusScope.of(context).unfocus();

    final shipmentNo =
    _shipmentController.text.trim();

    // ----------------------------------------------------------
    // Validation
    // ----------------------------------------------------------
    if (shipmentNo.isEmpty) {
      _showMessage(
        "Please enter Shipment Number.",
        isError: true,
      );

      _shipmentFocusNode.requestFocus();
      return;
    }

    if (int.tryParse(shipmentNo) == null) {
      _showMessage(
        "Please enter a valid Shipment Number.",
        isError: true,
      );

      _shipmentFocusNode.requestFocus();
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final uri = _u(
        '/ords/rpro/invtran/userqr_shipment_print',
        query: {
          'P_SHIPMENT_NUMBER': shipmentNo,
        },
      );

      debugPrint(
        "==========================================",
      );
      debugPrint(
        "🖨️ INV-C-21 PRINT STATUS API",
      );
      debugPrint("METHOD      => POST");
      debugPrint("BASE URL    => $_baseUrl");
      debugPrint("URL         => $uri");
      debugPrint("SHIPMENT NO => $shipmentNo");
      debugPrint(
        "USER ID     => ${loggedUser.userId}",
      );
      debugPrint(
        "==========================================",
      );

      final response = await http.put(
        uri,
        headers: const {
          'Accept': 'application/json',
        },
      );

      final responseBody = utf8
          .decode(response.bodyBytes)
          .trim();

      debugPrint(
        "==========================================",
      );
      debugPrint(
        "🖨️ INV-C-21 API RESPONSE",
      );
      debugPrint(
        "HTTP STATUS => ${response.statusCode}",
      );
      debugPrint(
        "BODY        => $responseBody",
      );
      debugPrint(
        "==========================================",
      );

      // --------------------------------------------------------
      // HTTP validation
      // --------------------------------------------------------
      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw Exception(
          responseBody.isNotEmpty
              ? "HTTP ${response.statusCode}: $responseBody"
              : "HTTP ${response.statusCode}",
        );
      }

      // --------------------------------------------------------
      // API response validation
      // --------------------------------------------------------
      String successMessage =
          "Shipment $shipmentNo updated successfully.";

      final decoded =
      _safeJsonDecode(responseBody);

      if (decoded is Map) {
        final map =
        Map<String, dynamic>.from(decoded);

        final statusCodeRaw =
            map['status_code'] ??
                map['STATUS_CODE'];

        final int? statusCode =
        statusCodeRaw is int
            ? statusCodeRaw
            : int.tryParse(
          statusCodeRaw
              ?.toString() ??
              '',
        );

        final status =
        (map['status'] ??
            map['STATUS'] ??
            '')
            .toString()
            .trim()
            .toUpperCase();

        final message =
        (map['message'] ??
            map['MESSAGE'] ??
            map['error_message'] ??
            map['ERROR_MESSAGE'] ??
            '')
            .toString()
            .trim();

        if (statusCode != null &&
            statusCode != 200) {
          throw Exception(
            message.isNotEmpty
                ? message
                : "API returned status_code=$statusCode",
          );
        }

        if (status == "ERROR" ||
            status == "FAILED" ||
            status == "FAIL") {
          throw Exception(
            message.isNotEmpty
                ? message
                : "Shipment update failed.",
          );
        }

        if (message.isNotEmpty) {
          successMessage = message;
        }
      }

      // --------------------------------------------------------
      // Success
      // --------------------------------------------------------
      if (!mounted) return;

      _shipmentController.clear();

      await _showResultDialog(
        success: true,
        title: "Success",
        message: successMessage,
        shipmentNo: shipmentNo,
      );
    } catch (e, st) {
      log(
        "INV-C-21 API ERROR",
        error: e,
        stackTrace: st,
      );

      if (!mounted) return;

      var errorMessage =
      e.toString().trim();

      if (errorMessage.startsWith(
        "Exception: ",
      )) {
        errorMessage = errorMessage
            .replaceFirst(
          "Exception: ",
          "",
        )
            .trim();
      }

      await _showResultDialog(
        success: false,
        title: "Failed",
        message: errorMessage,
        shipmentNo: shipmentNo,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  // ============================================================
  // RESULT DIALOG
  // ============================================================
  Future<void> _showResultDialog({
    required bool success,
    required String title,
    required String message,
    required String shipmentNo,
  }) async {
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(
                success
                    ? Icons.check_circle
                    : Icons.error,
                color: success
                    ? Colors.green
                    : Colors.red,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                "Shipment No: $shipmentNo",
                style: const TextStyle(
                  fontWeight:
                  FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(message),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(
                  dialogContext,
                ).pop();
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // SNACKBAR
  // ============================================================
  void _showMessage(
      String message, {
        bool isError = false,
      }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .hideCurrentSnackBar();

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
        isError
            ? Colors.red
            : Colors.green,
      ),
    );
  }

  // ============================================================
  // UI
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        appBartitle:
        "inv21${widget.fromName}",
      ),
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context)
              .unfocus();
        },
        child: SingleChildScrollView(
          padding:
          const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 20,
          ),
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              // =================================================
              // HEADER
              // =================================================
              Container(
                width: double.infinity,
                padding:
                const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                  BorderRadius.circular(
                    16,
                  ),
                  border: Border.all(
                    color:
                    Colors.grey.shade200,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withOpacity(0.04),
                      blurRadius: 12,
                      offset:
                      const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          height: 46,
                          width: 46,
                          decoration:
                          BoxDecoration(
                            color: appTheme
                                .primary
                                .withOpacity(
                              0.10,
                            ),
                            borderRadius:
                            BorderRadius
                                .circular(
                              12,
                            ),
                          ),
                          child: Icon(
                            Icons
                                .print_outlined,
                            color: appTheme
                                .primary,
                          ),
                        ),
                        const SizedBox(
                          width: 12,
                        ),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                            children: [
                              Text(
                                "Shipment Print Status",
                                style:
                                TextStyle(
                                  fontSize: 18,
                                  fontWeight:
                                  FontWeight
                                      .w800,
                                ),
                              ),
                              SizedBox(
                                height: 3,
                              ),
                              Text(
                                "Enter shipment number to update print status",
                                style:
                                TextStyle(
                                  fontSize: 12,
                                  color:
                                  Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 24,
                    ),

                    // =============================================
                    // SHIPMENT INPUT
                    // =============================================
                    TextField(
                      controller:
                      _shipmentController,
                      focusNode:
                      _shipmentFocusNode,
                      enabled:
                      !_isSubmitting,
                      keyboardType:
                      TextInputType
                          .number,
                      textInputAction:
                      TextInputAction.done,
                      inputFormatters:  [
                        FilteringTextInputFormatter
                            .digitsOnly,
                      ],
                      decoration:
                      InputDecoration(
                        labelText:
                        "Shipment Number",
                        hintText:
                        "Enter shipment number",
                        prefixIcon:
                        const Icon(
                          Icons
                              .local_shipping_outlined,
                        ),
                        suffixIcon:
                        _shipmentController
                            .text
                            .isNotEmpty
                            ? IconButton(
                          onPressed:
                          _isSubmitting
                              ? null
                              : () {
                            _shipmentController
                                .clear();

                            setState(
                                    () {});
                          },
                          icon:
                          const Icon(
                            Icons
                                .clear,
                          ),
                        )
                            : null,
                        border:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                            12,
                          ),
                        ),
                        enabledBorder:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                            12,
                          ),
                          borderSide:
                          BorderSide(
                            color: Colors
                                .grey
                                .shade300,
                          ),
                        ),
                        focusedBorder:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                            12,
                          ),
                          borderSide:
                          BorderSide(
                            color:
                            appTheme
                                .primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                      onChanged: (_) {
                        setState(() {});
                      },
                      onSubmitted: (_) {
                        _submitShipmentNumber();
                      },
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    // =============================================
                    // SUBMIT BUTTON
                    // =============================================
                    SizedBox(
                      width:
                      double.infinity,
                      height: 48,
                      child:
                      ElevatedButton.icon(
                        onPressed:
                        _isSubmitting
                            ? null
                            : _submitShipmentNumber,
                        style:
                        ElevatedButton
                            .styleFrom(
                          backgroundColor:
                          appTheme
                              .primary,
                          foregroundColor:
                          Colors.white,
                          shape:
                          RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius
                                .circular(
                              12,
                            ),
                          ),
                        ),
                        icon: _isSubmitting
                            ? const SizedBox(
                          height: 20,
                          width: 20,
                          child:
                          CircularProgressIndicator(
                            strokeWidth:
                            2,
                            color: Colors
                                .white,
                          ),
                        )
                            : const Icon(
                          Icons
                              .send_rounded,
                        ),
                        label: Text(
                          _isSubmitting
                              ? "Submitting..."
                              : "Submit",
                          style:
                          const TextStyle(
                            fontSize: 15,
                            fontWeight:
                            FontWeight
                                .w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar:
      const UserDetailsWidget(),
    );
  }
}