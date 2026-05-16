


import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class SafeQrScannerPage extends StatefulWidget {
  const SafeQrScannerPage({
    super.key,
    this.title = "Scan QR",
  });

  final String title;

  @override
  State<SafeQrScannerPage> createState() => _SafeQrScannerPageState();
}

class _SafeQrScannerPageState extends State<SafeQrScannerPage> {
  late final MobileScannerController _controller;
  bool _isCompleted = false;

  @override
  void initState() {
    super.initState();

    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isCompleted) return;

    String? scannedValue;

    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.trim().isNotEmpty) {
        scannedValue = value.trim();
        break;
      }
    }

    if (scannedValue == null || scannedValue.isEmpty) return;

    _isCompleted = true;

    try {
      await _controller.stop();
    } catch (_) {}

    if (!mounted) return;
    Navigator.of(context).pop(scannedValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(""),
        ),
      ),
      body: MobileScanner(
        controller: _controller,
        onDetect: _onDetect,
      ),
    );
  }
}

Future<String> openSafeQrScanner(
    BuildContext context, {
      String title = "Scan QR",
    }) async {
  final result = await Navigator.of(context).push<String>(
    MaterialPageRoute(
      builder: (_) => SafeQrScannerPage(title: title),
    ),
  );

  return result ?? "";
}