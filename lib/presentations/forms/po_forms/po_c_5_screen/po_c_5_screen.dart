// import 'dart:developer';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:mobile_scanner/mobile_scanner.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/healper_functions.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/rack_qr_cubit.dart';
//
// class PoC5Screen extends StatelessWidget {
//   const PoC5Screen({super.key, required this.fromName});
//   static const String routeName = "PO-C-5-SCREEN";
//   static const String routePath = "/PO-C-5-SCREEN";
//   final String fromName;
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [BlocProvider(create: (context) => RackQrCubit())],
//       child: POC5ScreenBody(fromName: fromName),
//     );
//   }
// }
//
// class POC5ScreenBody extends StatefulWidget {
//   const POC5ScreenBody({super.key, required this.fromName});
//   final String fromName;
//   @override
//   State<POC5ScreenBody> createState() => _POC5ScreenBodyState();
// }
//
// class _POC5ScreenBodyState extends State<POC5ScreenBody> {
//   MobileScannerController controller = MobileScannerController();
//   List<String> rackQrData = [];
//   @override
//   void initState() {
//     super.initState();
//   }
//
//   @override
//   void dispose() {
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CommonAppBar(appBartitle: "PO5"+widget.fromName),
//       body: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 15),
//         child: Column(
//           children: [
//             const SizedBox(height: 5),
//             Row(
//               children: [
//                 Expanded(
//                   child: ReadQrWidget(
//                     qrType: "Item QR",
//                     onPressed: () async {
//                       var data = await buildScanner(context, controller);
//                       if (context.mounted) {
//                         // context.read<GrnItemQrCubit>().setItemData(
//                         //   grnItemQrData: data,
//                         // );
//                       }
//                     },
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 15),
//             ReadQrWidget(
//               qrType: "Rack QR",
//               onPressed: () async {
//                 try {
//                   var data = await buildScanner(context, controller);
//                   if (context.mounted) {
//                     context.read<RackQrCubit>().setrackData(rackQrData: data);
//                   }
//                 } catch (e) {
//                   log(e.toString());
//                 }
//               },
//             ),
//             BlocBuilder<RackQrCubit, RackQrState>(
//               builder: (context, state) {
//                 if (state is RackQrInitial) {
//                   rackQrData.clear();
//                 }
//                 if (state is RackQrDataLoaded) {
//                   rackQrData = state.rackQRDatalist;
//                   return Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 10,
//                       vertical: 10,
//                     ),
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(8),
//                       color: appTheme.primary.withOpacity(0.2),
//                     ),
//                     child: Column(
//                       children: [
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Text("Rack Id", style: textTheme.bodyMedium),
//                             const SizedBox(width: 10),
//                             Text(rackQrData[0], style: textTheme.bodyMedium),
//                           ],
//                         ),
//                       ],
//                     ),
//                   );
//                 }
//                 return Container();
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }








import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/healper_functions.dart';

class PoC5Screen extends StatelessWidget {
  const PoC5Screen({super.key, required this.fromName});

  static const String routeName = "PO-C-5-SCREEN";
  static const String routePath = "/PO-C-5-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return POC5ScreenBody(fromName: fromName);
  }
}

class POC5ScreenBody extends StatefulWidget {
  const POC5ScreenBody({super.key, required this.fromName});

  final String fromName;

  @override
  State<POC5ScreenBody> createState() => _POC5ScreenBodyState();
}

class _POC5ScreenBodyState extends State<POC5ScreenBody> {
  final MobileScannerController controller = MobileScannerController();

  List<String> itemQrData = [];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  List<String> _normalizeQrData(dynamic data) {
    if (data == null) return [];

    if (data is List) {
      return data
          .map((e) => e.toString().trim())
          .toList();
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
          _infoRow("Org Id", qr["organizationId"] ?? ""),
          _infoRow("Qty", qr["qty"] ?? ""),
          _infoRow("Inventory Item Id", qr["inventoryItemId"] ?? ""),
          _infoRow("Item/Desc", qr["itemDesc"] ?? ""),
          _infoRow("Sub Inventory", qr["subInventoryCode"] ?? ""),
          _infoRow("Locator Desc", qr["locatorDesc"] ?? ""),
          _infoRow("Locator Id", qr["locatorId"] ?? ""),
          _infoRow("PO Header Id", qr["poHeaderId"] ?? ""),
          _infoRow("PO Line Id", qr["poLineId"] ?? ""),
          _infoRow("PO Distribution Id", qr["poDistributionId"] ?? ""),
        ],
      ),
    );
  }

  void _onReceived() {
    final qr = _parseGrnQr(itemQrData);

    log("Received clicked => $qr");

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Received clicked")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(appBartitle: "PO5${widget.fromName}"),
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
                    onPressed: _onReceived,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: appTheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "Received",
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






