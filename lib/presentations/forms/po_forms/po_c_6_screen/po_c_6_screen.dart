//
//
//
//
// import 'dart:convert';
// import 'dart:developer';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
// import 'package:mobile_scanner/mobile_scanner.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/healper_functions.dart';
//
// import '../../../../app_data/models/user_info_model.dart';
// import '../../../../global_blocs/cubit/logged_user_info_cubit.dart';
//
// class PoC6Screen extends StatelessWidget {
//   const PoC6Screen({super.key, required this.fromName});
//
//   static const String routeName = "PO-C-6-SCREEN";
//   static const String routePath = "/PO-C-6-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return POC6ScreenBody(fromName: fromName);
//   }
// }
//
// class POC6ScreenBody extends StatefulWidget {
//   const POC6ScreenBody({super.key, required this.fromName});
//
//   final String fromName;
//
//   @override
//   State<POC6ScreenBody> createState() => _POC6ScreenBodyState();
// }
//
// class _POC6ScreenBodyState extends State<POC6ScreenBody> {
//   final MobileScannerController controller = MobileScannerController();
//
//   List<String> itemQrData = [];
//   bool _isReceiving = false;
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
//     controller.dispose();
//     super.dispose();
//   }
//
//   List<String> _normalizeQrData(dynamic data) {
//     if (data == null) return [];
//
//     if (data is List) {
//       return data.map((e) => e.toString().trim()).toList();
//     }
//
//     final raw = data.toString().trim();
//     if (raw.isEmpty) return [];
//
//     return raw.split('\n').map((e) => e.trim()).toList();
//   }
//
//   String _valueAt(List<String> data, int index) {
//     if (index < 0 || index >= data.length) return '';
//     return data[index].trim();
//   }
//
//   Map<String, String> _parseGrnQr(List<String> data) {
//     return {
//       "lot": _valueAt(data, 0),
//       "organizationId": _valueAt(data, 1),
//       "qty": _valueAt(data, 2),
//       "inventoryItemId": _valueAt(data, 3),
//       "itemDesc": _valueAt(data, 4),
//       "subInventoryCode": _valueAt(data, 5),
//       "locatorDesc": _valueAt(data, 6),
//       "locatorId": _valueAt(data, 7),
//       "poHeaderId": _valueAt(data, 8),
//       "poLineId": _valueAt(data, 9),
//       "poDistributionId": _valueAt(data, 10),
//     };
//   }
//
//   String _showValue(String? value) {
//     final v = (value ?? '').trim();
//     return v.isEmpty ? '-' : v;
//   }
//
//   Future<void> _scanItemQr() async {
//     try {
//       final data = await buildScanner(context, controller);
//       if (!mounted) return;
//
//       setState(() {
//         itemQrData = _normalizeQrData(data);
//       });
//     } catch (e) {
//       log("Item QR Scan Error: $e");
//     }
//   }
//
//   void _showSnack(String message, {bool isError = false}) {
//     if (!mounted) return;
//
//     ScaffoldMessenger.of(context)
//       ..clearSnackBars()
//       ..showSnackBar(
//         SnackBar(
//           content: Text(message),
//           backgroundColor: isError ? Colors.red : null,
//         ),
//       );
//   }
//
//   Widget _infoRow(String title, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 6),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 125,
//             child: Text(
//               "$title:",
//               style: textTheme.bodyMedium?.copyWith(
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//           Expanded(
//             child: Text(
//               _showValue(value),
//               style: textTheme.bodyMedium,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildFormattedQrCard(List<String> data) {
//     if (data.isEmpty) return const SizedBox.shrink();
//
//     final qr = _parseGrnQr(data);
//
//     return Container(
//       width: double.infinity,
//       margin: const EdgeInsets.only(top: 12),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(10),
//         color: appTheme.primary.withOpacity(0.10),
//         border: Border.all(
//           color: appTheme.primary.withOpacity(0.35),
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             "Item QR Data",
//             style: textTheme.titleMedium?.copyWith(
//               fontWeight: FontWeight.w700,
//               color: appTheme.primary,
//             ),
//           ),
//           const SizedBox(height: 10),
//           _infoRow("Lot", qr["lot"] ?? ""),
//           _infoRow("Qty", qr["qty"] ?? ""),
//           _infoRow("Item/Desc", qr["itemDesc"] ?? ""),
//         ],
//       ),
//     );
//   }
//
//   // Future<void> _onReceived() async {
//   //   if (_isReceiving) return;
//   //
//   //   final qr = _parseGrnQr(itemQrData);
//   //
//   //   final poHeaderId = (qr["poHeaderId"] ?? "").trim();
//   //   final organizationId = (qr["organizationId"] ?? "").trim();
//   //   final lotNumber = (qr["lot"] ?? "").trim();
//   //   final qty = (qr["qty"] ?? "").trim();
//   //   final userName = loggedUser.userId.toString().trim();
//   //
//   //   if (poHeaderId.isEmpty ||
//   //       organizationId.isEmpty ||
//   //       lotNumber.isEmpty ||
//   //       qty.isEmpty ||
//   //       userName.isEmpty) {
//   //     _showSnack(
//   //       "Required QR/User data missing. Please scan valid QR first.",
//   //       isError: true,
//   //     );
//   //     return;
//   //   }
//   //
//   //   final uri = Uri.parse(
//   //     "https://ego.rflgroupbd.com:8077/ords/rpro/po/GRN",
//   //   ).replace(
//   //     queryParameters: {
//   //       "p_po_header_id": poHeaderId,
//   //       "p_organization_id": organizationId,
//   //       "p_lot_number": lotNumber,
//   //       "p_user_name": userName,
//   //       "p_qty": qty,
//   //     },
//   //   );
//   //
//   //   log("GRN API URI => $uri");
//   //   log("GRN API PARAMS => "
//   //       "poHeaderId=$poHeaderId, "
//   //       "organizationId=$organizationId, "
//   //       "lotNumber=$lotNumber, "
//   //       "userName=$userName, "
//   //       "qty=$qty");
//   //
//   //   setState(() {
//   //     _isReceiving = true;
//   //   });
//   //
//   //   try {
//   //     final response = await http.put(
//   //       uri,
//   //       headers: const {
//   //         "Accept": "application/json",
//   //       },
//   //     );
//   //
//   //     log("+++++++++++++++++GRN STATUS => ${response.statusCode}++++++++++++++++++");
//   //     log("+++++++++++++++++GRN BODY => ${response.body}+++++++++++++++++++");
//   //
//   //     String message = "Accept successfully";
//   //
//   //     try {
//   //       final decoded = jsonDecode(response.body);
//   //       if (decoded is Map<String, dynamic>) {
//   //         final msg = decoded["message"] ??
//   //             decoded["msg"] ??
//   //             decoded["errmsg"] ??
//   //             decoded["error"] ??
//   //             decoded["status"];
//   //         if (msg != null && msg.toString().trim().isNotEmpty) {
//   //           message = msg.toString();
//   //         }
//   //       }
//   //     } catch (_) {
//   //       if (response.body.trim().isNotEmpty) {
//   //         message = response.body.trim();
//   //       }
//   //     }
//   //
//   //     if (!mounted) return;
//   //
//   //     if (response.statusCode >= 200 && response.statusCode < 300) {
//   //       _showSnack(message);
//   //     } else {
//   //       _showSnack(message, isError: true);
//   //     }
//   //   } catch (e) {
//   //     log("GRN API ERROR => $e");
//   //     _showSnack("Failed to hit GRN API: $e", isError: true);
//   //   } finally {
//   //     if (mounted) {
//   //       setState(() {
//   //         _isReceiving = false;
//   //       });
//   //     }
//   //   }
//   // }
//
//
//
//   Future<void> _onReceived() async {
//     if (_isReceiving) return;
//
//     final qr = _parseGrnQr(itemQrData);
//
//     final poHeaderId = (qr["poHeaderId"] ?? "").trim();
//     final organizationId = (qr["organizationId"] ?? "").trim();
//     final lotNumber = (qr["lot"] ?? "").trim();
//     final qty = (qr["qty"] ?? "").trim();
//     final userName = loggedUser.userId.toString().trim();
//
//     if (poHeaderId.isEmpty ||
//         organizationId.isEmpty ||
//         lotNumber.isEmpty ||
//         qty.isEmpty ||
//         userName.isEmpty) {
//       _showSnack(
//         "Required QR/User data missing. Please scan valid QR first.",
//         isError: true,
//       );
//       return;
//     }
//
//     final uri = Uri.parse(
//       "https://ego.rflgroupbd.com:8077/ords/rpro/po/PO_GRN_STEP_BY_STEP",
//     ).replace(
//       queryParameters: {
//         "p_po_header_id": poHeaderId,
//         "p_organization_id": organizationId,
//         "p_lot_number": lotNumber,
//         "p_user_name": userName,
//         "p_qty": qty,
//       },
//     );
//
//     log("GRN API URI => $uri");
//     log("GRN API PARAMS => "
//         "poHeaderId=$poHeaderId, "
//         "organizationId=$organizationId, "
//         "lotNumber=$lotNumber, "
//         "userName=$userName, "
//         "qty=$qty");
//
//     setState(() {
//       _isReceiving = true;
//     });
//
//     try {
//       final response = await http.post(
//         uri,
//         headers: const {
//           "Accept": "application/json",
//         },
//       );
//
//       log("GRN STATUS => ${response.statusCode}");
//       log("GRN BODY => ${response.body}");
//
//       final rawBody = response.body.trim();
//
//       String message = "";
//       int? bodyStatusCode;
//
//       try {
//         final decoded = jsonDecode(rawBody);
//
//         if (decoded is Map<String, dynamic>) {
//           final dynamic statusValue = decoded["status_code"];
//           if (statusValue != null) {
//             bodyStatusCode = int.tryParse(statusValue.toString());
//           }
//
//           message = (decoded["error_message"] ??
//               decoded["errmsg"] ??
//               decoded["error"] ??
//               decoded["message"] ??
//               decoded["msg"] ??
//               decoded["status"] ??
//               "")
//               .toString()
//               .trim();
//         } else {
//           message = rawBody;
//         }
//       } catch (_) {
//         message = rawBody;
//       }
//
//       final bool isSuccess =
//           response.statusCode == 200 &&
//               (bodyStatusCode == null || bodyStatusCode == 200);
//
//       if (!mounted) return;
//
//       if (isSuccess) {
//         _showSnack(
//           message.isNotEmpty ? message : "Received successfully",
//         );
//       } else {
//         _showSnack(
//           message.isNotEmpty
//               ? message
//               : "Request failed. HTTP ${response.statusCode}"
//               "${bodyStatusCode != null ? ", Body $bodyStatusCode" : ""}",
//           isError: true,
//         );
//       }
//     } catch (e) {
//       log("GRN API ERROR => $e");
//       _showSnack("Failed to hit GRN API: $e", isError: true);
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isReceiving = false;
//         });
//       }
//     }
//   }
//
//
//
//
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CommonAppBar(appBartitle: "PO6${widget.fromName}"),
//       body: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 15),
//         child: SingleChildScrollView(
//           child: Column(
//             children: [
//               const SizedBox(height: 5),
//               Row(
//                 children: [
//                   Expanded(
//                     child: ReadQrWidget(
//                       qrType: "Item QR",
//                       onPressed: _scanItemQr,
//                     ),
//                   ),
//                 ],
//               ),
//               _buildFormattedQrCard(itemQrData),
//               if (itemQrData.isNotEmpty) ...[
//                 const SizedBox(height: 12),
//                 SizedBox(
//                   width: double.infinity,
//                   height: 48,
//                   child: ElevatedButton(
//                     onPressed: _isReceiving ? null : _onReceived,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: appTheme.primary,
//                       foregroundColor: Colors.white,
//                       disabledBackgroundColor: appTheme.primary.withOpacity(0.5),
//                       disabledForegroundColor: Colors.white,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                     ),
//                     child: _isReceiving
//                         ? const SizedBox(
//                       height: 20,
//                       width: 20,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2.2,
//                         color: Colors.white,
//                       ),
//                     )
//                         : const Text(
//                       "Accept",
//                       style: TextStyle(
//                         fontSize: 15,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//               const SizedBox(height: 12),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }












import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
import 'package:pran_rfl_erp/config/app_config.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/healper_functions.dart';

import '../../../../app_data/models/user_info_model.dart';
import '../../../../global_blocs/cubit/logged_user_info_cubit.dart';

class PoC6Screen extends StatelessWidget {
  const PoC6Screen({super.key, required this.fromName});

  static const String routeName = "PO-C-6-SCREEN";
  static const String routePath = "/PO-C-6-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return POC6ScreenBody(fromName: fromName);
  }
}

class POC6ScreenBody extends StatefulWidget {
  const POC6ScreenBody({super.key, required this.fromName});

  final String fromName;

  @override
  State<POC6ScreenBody> createState() => _POC6ScreenBodyState();
}

class _POC6ScreenBodyState extends State<POC6ScreenBody> {
  final MobileScannerController controller = MobileScannerController();

  List<String> itemQrData = [];
  bool _isReceiving = false;

  late UserInfoModel loggedUser;

  late final AppConfig _config;
  late final String _baseUrl;

  Uri _u(String path, {Map<String, dynamic>? query}) {
    final safePath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse("$_baseUrl$safePath");

    log("🌐 BASE URL => $_baseUrl");
    log("🌐 REQUEST URI => $uri");

    if (query == null) return uri;

    return uri.replace(
      queryParameters: query.map(
            (key, value) => MapEntry(key, value.toString()),
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    try {
      _config = getService<AppConfig>();
    } catch (_) {
      _config = AppConfigImplRfl.instance;
    }

    _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');

    log("✅ PO-C-6 FINAL BASE URL FROM CONFIG => $_baseUrl");
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  List<String> _normalizeQrData(dynamic data) {
    if (data == null) return [];

    if (data is List) {
      return data.map((e) => e.toString().trim()).toList();
    }

    final raw = data.toString().trim();
    if (raw.isEmpty) return [];

    return raw.split('\n').map((e) => e.trim()).toList();
  }

  String _valueAt(List<String> data, int index) {
    if (index < 0 || index >= data.length) return '';
    return data[index].trim();
  }

  Map<String, String> _parseGrnQr(List<String> data) {
    return {
      "lot": _valueAt(data, 0),
      "organizationId": _valueAt(data, 1),
      "qty": _valueAt(data, 2),
      "inventoryItemId": _valueAt(data, 3),
      "itemDesc": _valueAt(data, 4),
      "subInventoryCode": _valueAt(data, 5),
      "locatorDesc": _valueAt(data, 6),
      "locatorId": _valueAt(data, 7),
      "poHeaderId": _valueAt(data, 8),
      "poLineId": _valueAt(data, 9),
      "poDistributionId": _valueAt(data, 10),
    };
  }

  String _showValue(String? value) {
    final v = (value ?? '').trim();
    return v.isEmpty ? '-' : v;
  }

  Future<void> _scanItemQr() async {
    try {
      final data = await buildScanner(context, controller);
      if (!mounted) return;

      setState(() {
        itemQrData = _normalizeQrData(data);
      });
    } catch (e) {
      log("Item QR Scan Error: $e");
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : null,
        ),
      );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              "$title:",
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              _showValue(value),
              style: textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormattedQrCard(List<String> data) {
    if (data.isEmpty) return const SizedBox.shrink();

    final qr = _parseGrnQr(data);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: appTheme.primary.withOpacity(0.10),
        border: Border.all(
          color: appTheme.primary.withOpacity(0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Item QR Data",
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: appTheme.primary,
            ),
          ),
          const SizedBox(height: 10),
          _infoRow("Lot", qr["lot"] ?? ""),
          _infoRow("Qty", qr["qty"] ?? ""),
          _infoRow("Item/Desc", qr["itemDesc"] ?? ""),
        ],
      ),
    );
  }

  Future<void> _onReceived() async {
    if (_isReceiving) return;

    final qr = _parseGrnQr(itemQrData);

    final poHeaderId = (qr["poHeaderId"] ?? "").trim();
    final organizationId = (qr["organizationId"] ?? "").trim();
    final lotNumber = (qr["lot"] ?? "").trim();
    final qty = (qr["qty"] ?? "").trim();
    final userName = loggedUser.userId.toString().trim();

    if (poHeaderId.isEmpty ||
        organizationId.isEmpty ||
        lotNumber.isEmpty ||
        qty.isEmpty ||
        userName.isEmpty) {
      _showSnack(
        "Required QR/User data missing. Please scan valid QR first.",
        isError: true,
      );
      return;
    }

    final uri = _u(
      '/ords/rpro/po/PO_GRN_STEP_BY_STEP',
      query: {
        "p_po_header_id": poHeaderId,
        "p_organization_id": organizationId,
        "p_lot_number": lotNumber,
        "p_user_name": userName,
        "p_qty": qty,
      },
    );

    log("========== PO-C-6 GRN API HIT ==========");
    log("METHOD => POST");
    log("BASE URL => $_baseUrl");
    log("GRN API URI => $uri");
    log("GRN API PARAMS => "
        "poHeaderId=$poHeaderId, "
        "organizationId=$organizationId, "
        "lotNumber=$lotNumber, "
        "userName=$userName, "
        "qty=$qty");
    log("========================================");

    setState(() {
      _isReceiving = true;
    });

    try {
      final response = await http.post(
        uri,
        headers: const {
          "Accept": "application/json",
        },
      );

      log("GRN STATUS => ${response.statusCode}");
      log("GRN BODY => ${response.body}");

      final rawBody = response.body.trim();

      String message = "";
      int? bodyStatusCode;

      try {
        final decoded = jsonDecode(rawBody);

        if (decoded is Map<String, dynamic>) {
          final dynamic statusValue = decoded["status_code"];
          if (statusValue != null) {
            bodyStatusCode = int.tryParse(statusValue.toString());
          }

          message = (decoded["error_message"] ??
              decoded["errmsg"] ??
              decoded["error"] ??
              decoded["message"] ??
              decoded["msg"] ??
              decoded["status"] ??
              "")
              .toString()
              .trim();
        } else {
          message = rawBody;
        }
      } catch (_) {
        message = rawBody;
      }

      final bool isSuccess = response.statusCode == 200 &&
          (bodyStatusCode == null || bodyStatusCode == 200);

      if (!mounted) return;

      if (isSuccess) {
        _showSnack(
          message.isNotEmpty ? message : "Received successfully",
        );
      } else {
        _showSnack(
          message.isNotEmpty
              ? message
              : "Request failed. HTTP ${response.statusCode}"
              "${bodyStatusCode != null ? ", Body $bodyStatusCode" : ""}",
          isError: true,
        );
      }
    } catch (e) {
      log("GRN API ERROR => $e");
      _showSnack("Failed to hit GRN API: $e", isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isReceiving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(appBartitle: "PO6${widget.fromName}"),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 5),
              Row(
                children: [
                  Expanded(
                    child: ReadQrWidget(
                      qrType: "Item QR",
                      onPressed: _scanItemQr,
                    ),
                  ),
                ],
              ),
              _buildFormattedQrCard(itemQrData),
              if (itemQrData.isNotEmpty) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isReceiving ? null : _onReceived,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: appTheme.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: appTheme.primary.withOpacity(0.5),
                      disabledForegroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _isReceiving
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                        : const Text(
                      "Accept",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}




