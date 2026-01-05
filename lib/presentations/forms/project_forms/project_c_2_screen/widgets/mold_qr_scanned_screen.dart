


import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class MoldQrScannerScreen extends StatefulWidget {
  const MoldQrScannerScreen({super.key});

  @override
  State<MoldQrScannerScreen> createState() => _MoldQrScannerScreenState();
}

class _MoldQrScannerScreenState extends State<MoldQrScannerScreen> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan QR")),
      body: MobileScanner(
        onDetect: (capture) {
          if (_done) return;

          final barcodes = capture.barcodes;
          final code = barcodes.isNotEmpty ? barcodes.first.rawValue : null;

          if (code == null || code.trim().isEmpty) return;

          _done = true;
          Navigator.pop(context, code);
        },
      ),
    );
  }
}