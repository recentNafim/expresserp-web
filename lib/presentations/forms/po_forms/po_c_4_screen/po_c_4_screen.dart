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
// import 'package:pran_rfl_erp/global_blocs/cubit/rack_qr_cubit.dart';
//
// import '../../../../app_data/models/user_info_model.dart';
// import '../../../../global_blocs/cubit/logged_user_info_cubit.dart';
//
// class PoC4Screen extends StatelessWidget {
//   const PoC4Screen({super.key, required this.fromName});
//
//   static const String routeName = "PO-C-4-SCREEN";
//   static const String routePath = "/PO-C-4-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (context) => RackQrCubit()),
//       ],
//       child: POC4ScreenBody(fromName: fromName),
//     );
//   }
// }
//
// class POC4ScreenBody extends StatefulWidget {
//   const POC4ScreenBody({super.key, required this.fromName});
//
//   final String fromName;
//
//   @override
//   State<POC4ScreenBody> createState() => _POC4ScreenBodyState();
// }
//
// class _POC4ScreenBodyState extends State<POC4ScreenBody> {
//   final MobileScannerController controller = MobileScannerController();
//
//   List<String> itemQrData = [];
//   List<String> rackQrData = [];
//   bool _isDelivering = false;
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
//   Map<String, String> _parseItemQr(List<String> data) {
//     final parentTxnIdAt11 = _valueAt(data, 11);
//     final fallbackParentTxnId = _valueAt(data, 10);
//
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
//       "parentTxnId":
//       parentTxnIdAt11.isNotEmpty ? parentTxnIdAt11 : fallbackParentTxnId,
//     };
//   }
//
//   Map<String, String> _parseRackQr(List<String> data) {
//     return {
//       "rackId": _valueAt(data, 0),
//       "locatorId": _valueAt(data, 0),
//       "line2": _valueAt(data, 1),
//       "line3": _valueAt(data, 2),
//       "line4": _valueAt(data, 3),
//       "line5": _valueAt(data, 4),
//     };
//   }
//
//   String _showValue(String? value) {
//     final v = (value ?? '').trim();
//     return v.isEmpty ? '-' : v;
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
//       _showSnack("Item QR scan failed: $e", isError: true);
//     }
//   }
//
//   Future<void> _scanRackQr() async {
//     try {
//       final data = await buildScanner(context, controller);
//       if (!mounted) return;
//
//       context.read<RackQrCubit>().setrackData(rackQrData: data);
//
//       setState(() {
//         rackQrData = _normalizeQrData(data);
//       });
//     } catch (e) {
//       log("Rack QR Scan Error: $e");
//       _showSnack("Rack QR scan failed: $e", isError: true);
//     }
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
//   Widget _buildItemQrCard(List<String> data) {
//     if (data.isEmpty) return const SizedBox.shrink();
//
//     final qr = _parseItemQr(data);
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
//   Widget _buildRackQrCard(List<String> data) {
//     if (data.isEmpty) return const SizedBox.shrink();
//
//     final qr = _parseRackQr(data);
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
//             "Rack QR Data",
//             style: textTheme.titleMedium?.copyWith(
//               fontWeight: FontWeight.w700,
//               color: appTheme.primary,
//             ),
//           ),
//           const SizedBox(height: 10),
//           _infoRow("Rack Id", qr["rackId"] ?? ""),
//           if (_valueAt(data, 1).isNotEmpty) _infoRow("Data 2", _valueAt(data, 1)),
//           if (_valueAt(data, 2).isNotEmpty) _infoRow("Data 3", _valueAt(data, 2)),
//           if (_valueAt(data, 3).isNotEmpty) _infoRow("Data 4", _valueAt(data, 3)),
//           if (_valueAt(data, 4).isNotEmpty) _infoRow("Data 5", _valueAt(data, 4)),
//         ],
//       ),
//     );
//   }
//
//   Future<void> _onDelivery() async {
//     if (_isDelivering) return;
//
//     final itemQr = _parseItemQr(itemQrData);
//     final rackQr = _parseRackQr(rackQrData);
//
//     final organizationId = (itemQr["organizationId"] ?? "").trim();
//     final locatorId = (rackQr["locatorId"] ?? "").trim();
//     final lotNumber = (itemQr["lot"] ?? "").trim();
//     final parentTxnId = (itemQr["parentTxnId"] ?? "").trim();
//     final qty = (itemQr["qty"] ?? "").trim();
//     final poHeaderId = (itemQr["poHeaderId"] ?? "").trim();
//     final userName = loggedUser.userId.toString().trim();
//
//     if (organizationId.isEmpty ||
//         locatorId.isEmpty ||
//         lotNumber.isEmpty ||
//         parentTxnId.isEmpty ||
//         qty.isEmpty ||
//         userName.isEmpty) {
//       _showSnack(
//         "Required Item/Rack/User data missing. Please scan valid QR first.",
//         isError: true,
//       );
//       return;
//     }
//
//     final uri = Uri.parse(
//       "https://ego.rflgroupbd.com:8077/ords/rpro/po/PO_GRN_STEP_BY_STEP",
//     ).replace(
//       queryParameters: {
//         "p_organization_id": organizationId,
//         "p_locator_id": locatorId,
//         "p_lot_number": lotNumber,
//         "p_user_name": userName,
//         // "p_parent_txn_id": parentTxnId,
//         "p_qty": qty,
//         "p_po_header_id": poHeaderId
//       },
//     );
//
//     log("DELIVERY API URI => $uri");
//     log(
//       "DELIVERY API PARAMS => "
//           "organizationId=$organizationId, "
//           "locatorId=$locatorId, "
//           "lotNumber=$lotNumber, "
//           "userName=$userName, "
//           "parentTxnId=$parentTxnId, "
//           "qty=$qty",
//     );
//
//     setState(() {
//       _isDelivering = true;
//     });
//
//     try {
//       final response = await http.put(
//         uri,
//         headers: const {
//           "Accept": "application/json",
//         },
//       );
//
//       log("DELIVERY STATUS => ${response.statusCode}");
//       log("DELIVERY BODY => ${response.body}");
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
//           message.isNotEmpty ? message : "Delivered successfully",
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
//       log("DELIVERY API ERROR => $e");
//       _showSnack("Failed to hit Delivery API: $e", isError: true);
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isDelivering = false;
//         });
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CommonAppBar(appBartitle: "PO4${widget.fromName}"),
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
//               _buildItemQrCard(itemQrData),
//               const SizedBox(height: 15),
//               ReadQrWidget(
//                 qrType: "Rack QR",
//                 onPressed: _scanRackQr,
//               ),
//               BlocBuilder<RackQrCubit, RackQrState>(
//                 builder: (context, state) {
//                   if (state is RackQrInitial) {
//                     rackQrData.clear();
//                     return const SizedBox.shrink();
//                   }
//
//                   if (state is RackQrDataLoaded) {
//                     rackQrData = state.rackQRDatalist;
//                     return _buildRackQrCard(rackQrData);
//                   }
//
//                   return const SizedBox.shrink();
//                 },
//               ),
//               if (itemQrData.isNotEmpty && rackQrData.isNotEmpty) ...[
//                 const SizedBox(height: 12),
//                 SizedBox(
//                   width: double.infinity,
//                   height: 48,
//                   child: ElevatedButton(
//                     onPressed: _isDelivering ? null : _onDelivery,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: appTheme.primary,
//                       foregroundColor: Colors.white,
//                       disabledBackgroundColor: appTheme.primary.withOpacity(0.5),
//                       disabledForegroundColor: Colors.white,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                     ),
//                     child: _isDelivering
//                         ? const SizedBox(
//                       height: 20,
//                       width: 20,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2.2,
//                         color: Colors.white,
//                       ),
//                     )
//                         : const Text(
//                       "Delivery",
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
//
//
//
//
//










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
import 'package:pran_rfl_erp/global_blocs/cubit/rack_qr_cubit.dart';

import '../../../../app_data/models/user_info_model.dart';
import '../../../../global_blocs/cubit/logged_user_info_cubit.dart';

class PoC4Screen extends StatelessWidget {
  const PoC4Screen({super.key, required this.fromName});

  static const String routeName = "PO-C-4-SCREEN";
  static const String routePath = "/PO-C-4-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => RackQrCubit()),
      ],
      child: POC4ScreenBody(fromName: fromName),
    );
  }
}

class POC4ScreenBody extends StatefulWidget {
  const POC4ScreenBody({super.key, required this.fromName});

  final String fromName;

  @override
  State<POC4ScreenBody> createState() => _POC4ScreenBodyState();
}

class _POC4ScreenBodyState extends State<POC4ScreenBody> {
  final MobileScannerController controller = MobileScannerController();

  List<String> itemQrData = [];
  List<String> rackQrData = [];
  bool _isDelivering = false;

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

    log("✅ PO-C-4 FINAL BASE URL FROM CONFIG => $_baseUrl");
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

  Map<String, String> _parseItemQr(List<String> data) {
    final parentTxnIdAt11 = _valueAt(data, 11);
    final fallbackParentTxnId = _valueAt(data, 10);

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
      "parentTxnId":
      parentTxnIdAt11.isNotEmpty ? parentTxnIdAt11 : fallbackParentTxnId,
    };
  }

  Map<String, String> _parseRackQr(List<String> data) {
    return {
      "rackId": _valueAt(data, 0),
      "locatorId": _valueAt(data, 0),
      "line2": _valueAt(data, 1),
      "line3": _valueAt(data, 2),
      "line4": _valueAt(data, 3),
      "line5": _valueAt(data, 4),
    };
  }

  String _showValue(String? value) {
    final v = (value ?? '').trim();
    return v.isEmpty ? '-' : v;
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

  Future<void> _scanItemQr() async {
    try {
      final data = await buildScanner(context, controller);
      if (!mounted) return;

      setState(() {
        itemQrData = _normalizeQrData(data);
      });
    } catch (e) {
      log("Item QR Scan Error: $e");
      _showSnack("Item QR scan failed: $e", isError: true);
    }
  }

  Future<void> _scanRackQr() async {
    try {
      final data = await buildScanner(context, controller);
      if (!mounted) return;

      context.read<RackQrCubit>().setrackData(rackQrData: data);

      setState(() {
        rackQrData = _normalizeQrData(data);
      });
    } catch (e) {
      log("Rack QR Scan Error: $e");
      _showSnack("Rack QR scan failed: $e", isError: true);
    }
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

  Widget _buildItemQrCard(List<String> data) {
    if (data.isEmpty) return const SizedBox.shrink();

    final qr = _parseItemQr(data);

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

  Widget _buildRackQrCard(List<String> data) {
    if (data.isEmpty) return const SizedBox.shrink();

    final qr = _parseRackQr(data);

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
            "Rack QR Data",
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: appTheme.primary,
            ),
          ),
          const SizedBox(height: 10),
          _infoRow("Rack Id", qr["rackId"] ?? ""),
          if (_valueAt(data, 1).isNotEmpty)
            _infoRow("Data 2", _valueAt(data, 1)),
          if (_valueAt(data, 2).isNotEmpty)
            _infoRow("Data 3", _valueAt(data, 2)),
          if (_valueAt(data, 3).isNotEmpty)
            _infoRow("Data 4", _valueAt(data, 3)),
          if (_valueAt(data, 4).isNotEmpty)
            _infoRow("Data 5", _valueAt(data, 4)),
        ],
      ),
    );
  }

  Future<void> _onDelivery() async {
    if (_isDelivering) return;

    final itemQr = _parseItemQr(itemQrData);
    final rackQr = _parseRackQr(rackQrData);

    final organizationId = (itemQr["organizationId"] ?? "").trim();
    final locatorId = (rackQr["locatorId"] ?? "").trim();
    final lotNumber = (itemQr["lot"] ?? "").trim();
    final parentTxnId = (itemQr["parentTxnId"] ?? "").trim();
    final qty = (itemQr["qty"] ?? "").trim();
    final poHeaderId = (itemQr["poHeaderId"] ?? "").trim();
    final userName = loggedUser.userId.toString().trim();

    if (organizationId.isEmpty ||
        locatorId.isEmpty ||
        lotNumber.isEmpty ||
        parentTxnId.isEmpty ||
        qty.isEmpty ||
        userName.isEmpty) {
      _showSnack(
        "Required Item/Rack/User data missing. Please scan valid QR first.",
        isError: true,
      );
      return;
    }

    final uri = _u(
      '/ords/rpro/po/PO_GRN_STEP_BY_STEP',
      query: {
        "p_organization_id": organizationId,
        "p_locator_id": locatorId,
        "p_lot_number": lotNumber,
        "p_user_name": userName,
        "p_qty": qty,
        "p_po_header_id": poHeaderId,
      },
    );

    log("========== PO-C-4 DELIVERY API HIT ==========");
    log("METHOD => PUT");
    log("BASE URL => $_baseUrl");
    log("DELIVERY API URI => $uri");
    log(
      "DELIVERY API PARAMS => "
          "organizationId=$organizationId, "
          "locatorId=$locatorId, "
          "lotNumber=$lotNumber, "
          "userName=$userName, "
          "parentTxnId=$parentTxnId, "
          "qty=$qty, "
          "poHeaderId=$poHeaderId",
    );
    log("============================================");

    setState(() {
      _isDelivering = true;
    });

    try {
      final response = await http.put(
        uri,
        headers: const {
          "Accept": "application/json",
        },
      );

      log("DELIVERY STATUS => ${response.statusCode}");
      log("DELIVERY BODY => ${response.body}");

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
          message.isNotEmpty ? message : "Delivered successfully",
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
      log("DELIVERY API ERROR => $e");
      _showSnack("Failed to hit Delivery API: $e", isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isDelivering = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(appBartitle: "PO4${widget.fromName}"),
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
              _buildItemQrCard(itemQrData),
              const SizedBox(height: 15),
              ReadQrWidget(
                qrType: "Rack QR",
                onPressed: _scanRackQr,
              ),
              BlocBuilder<RackQrCubit, RackQrState>(
                builder: (context, state) {
                  if (state is RackQrInitial) {
                    rackQrData.clear();
                    return const SizedBox.shrink();
                  }

                  if (state is RackQrDataLoaded) {
                    rackQrData = state.rackQRDatalist;
                    return _buildRackQrCard(rackQrData);
                  }

                  return const SizedBox.shrink();
                },
              ),
              if (itemQrData.isNotEmpty && rackQrData.isNotEmpty) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isDelivering ? null : _onDelivery,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: appTheme.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: appTheme.primary.withOpacity(0.5),
                      disabledForegroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _isDelivering
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                        : const Text(
                      "Delivery",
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





