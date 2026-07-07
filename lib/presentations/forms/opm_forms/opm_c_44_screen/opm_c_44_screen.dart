


import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';

class OpmC44Screen extends StatelessWidget {
  const OpmC44Screen({super.key, required this.fromName});

  static const String routeName = "OPM-C-44-SCREEN";
  static const String routePath = "/OPM-C-44-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return _OpmC44Body(fromName: fromName);
  }
}

class _OpmC44Body extends StatefulWidget {
  const _OpmC44Body({required this.fromName});

  final String fromName;

  @override
  State<_OpmC44Body> createState() => _OpmC44BodyState();
}

class _OpmC44BodyState extends State<_OpmC44Body> {
  static const String _apiUrl =
      'https://ego.rflgroupbd.com:8077/ords/rpro/opm/batch/smplColHdrSave';

  String _sampleQrId = '';
  String _locatorId = '';

  bool _isLoading = false;
  String? _apiMessage;
  Map<String, dynamic>? _apiResponse;

  String _normalizeQrText(String rawText) {
    return rawText
        .replaceAll('\\n', '\n')
        .replaceAll('\\r', '\n')
        .replaceAll('\r', '\n')
        .trim();
  }

  String _extractSampleQrId(String rawText) {
    final String text = _normalizeQrText(rawText);

    if (text.isEmpty) return '';

    /*
      QR scan result:
      1597|3862|1728228|1|PCS|Academy|13 Jun 2026

      Need output:
      3862
    */

    if (text.contains('|')) {
      final List<String> parts = text
          .split('|')
          .map((String e) => e.trim())
          .where((String e) => e.isNotEmpty)
          .toList();

      if (parts.length > 1 && RegExp(r'^\d+$').hasMatch(parts[1])) {
        return parts[1]; // 3862
      }
    }

    /*
      Old QR format support:
      3862 - test
      SKU: 1728228
    */

    final List<String> lines = text
        .split('\n')
        .map((String e) => e.trim())
        .where((String e) => e.isNotEmpty)
        .toList();

    if (lines.isNotEmpty) {
      final Match? firstLineMatch = RegExp(r'^\s*(\d+)\b').firstMatch(lines[0]);
      if (firstLineMatch != null) {
        return firstLineMatch.group(1) ?? '';
      }
    }

    final Match? firstNumber = RegExp(r'\b(\d+)\b').firstMatch(text);
    return firstNumber?.group(1) ?? '';
  }

  String _extractLocatorId(String rawText) {
    final String text = _normalizeQrText(rawText);

    if (text.isEmpty) return '';

    /*
      Example 1:
      16525

      Example 2:
      Org: DD5 - 16525 - PIP-FG | Location: DD5 FG

      Output:
      16525
    */

    if (RegExp(r'^\d+$').hasMatch(text)) {
      return text;
    }

    final Match? locatorMatch = RegExp(
      r'(^|[^0-9])([0-9]{4,})([^0-9]|$)',
      caseSensitive: false,
    ).firstMatch(text);

    return locatorMatch?.group(2) ?? '';
  }

  Future<void> _scanSampleQr() async {
    final String? result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => const _QrScannerPage(title: 'Scan Sample QR'),
      ),
    );

    if (!mounted) return;

    if (result != null && result.trim().isNotEmpty) {
      final String sampleId = _extractSampleQrId(result);

      if (sampleId.isEmpty) {
        _showSnackBar('Sample QR ID not found');
        return;
      }

      setState(() {
        _sampleQrId = sampleId; // only 3862 show hobe
      });
    }
  }

  Future<void> _scanLocatorQr() async {
    final String? result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => const _QrScannerPage(title: 'Scan Locator QR'),
      ),
    );

    if (!mounted) return;

    if (result != null && result.trim().isNotEmpty) {
      final String locatorId = _extractLocatorId(result);

      if (locatorId.isEmpty) {
        _showSnackBar('Locator ID not found');
        return;
      }

      setState(() {
        _locatorId = locatorId; // only 16525 show hobe, full data show hobe na
      });
    }
  }

  Future<void> _saveLocator() async {
    final String pId = _sampleQrId.trim();
    final String pLocator = _locatorId.trim();

    if (pId.isEmpty) {
      _showSnackBar('Please scan sample QR');
      return;
    }

    if (pLocator.isEmpty) {
      _showSnackBar('Please scan locator QR');
      return;
    }

    setState(() {
      _isLoading = true;
      _apiMessage = null;
      _apiResponse = null;
    });

    try {
      final Uri uri = Uri.parse(_apiUrl).replace(
        queryParameters: {
          'P_LOCATOR': pLocator,
          'P_ID': pId,
        },
      );

      if (kDebugMode) {
        debugPrint('LOCATOR UPDATE URL => $uri');
      }

      final http.Response response = await http
          .put(
        uri,
        headers: const {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
      )
          .timeout(const Duration(seconds: 30));

      if (kDebugMode) {
        debugPrint('LOCATOR UPDATE STATUS => ${response.statusCode}');
        debugPrint('LOCATOR UPDATE BODY => ${response.body}');
      }

      Map<String, dynamic>? decoded;

      try {
        decoded = jsonDecode(response.body) as Map<String, dynamic>;
      } catch (_) {
        decoded = null;
      }

      if (!mounted) return;

      if (decoded == null) {
        final bool success = response.statusCode == 200;

        setState(() {
          _apiMessage =
          success ? 'Locator updated successfully' : 'Invalid server response';
          _apiResponse = {
            'http_status': response.statusCode,
            'body': response.body,
            'P_ID': pId,
            'P_LOCATOR': pLocator,
          };
        });

        _showSnackBar(
          success ? 'Locator updated successfully' : 'Invalid server response',
        );
        return;
      }

      final int statusCode = int.tryParse(
        decoded['status_code']?.toString() ?? '',
      ) ??
          response.statusCode;

      final String message =
          decoded['message']?.toString() ??
              decoded['errmsg']?.toString() ??
              'Unknown response';

      decoded['request_P_ID'] = pId;
      decoded['request_P_LOCATOR'] = pLocator;

      setState(() {
        _apiMessage = message;
        _apiResponse = decoded;
      });

      if (statusCode == 200 || response.statusCode == 200) {
        _showSnackBar('Locator updated successfully');
      } else {
        _showSnackBar(message);
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _apiMessage = e.toString();
        _apiResponse = null;
      });

      _showSnackBar('Something went wrong');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _clearData() {
    setState(() {
      _sampleQrId = '';
      _locatorId = '';
      _apiMessage = null;
      _apiResponse = null;
    });
  }

  void _showSnackBar(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildScanCard({
    required String title,
    required String value,
    required String emptyText,
    required VoidCallback onScan,
    required IconData icon,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 22),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(10),
                color: Colors.grey.shade100,
              ),
              child: Text(
                value.isEmpty ? emptyText : value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: value.isEmpty ? FontWeight.w400 : FontWeight.w700,
                  color: value.isEmpty ? Colors.grey.shade700 : Colors.black,
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 46,
              child: OutlinedButton.icon(
                onPressed: _isLoading ? null : onScan,
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Scan QR'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildApiPreviewBox() {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'API Preview',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text('P_ID: ${_sampleQrId.isEmpty ? '-' : _sampleQrId}'),
            Text('P_LOCATOR: ${_locatorId.isEmpty ? '-' : _locatorId}'),
          ],
        ),
      ),
    );
  }

  // Widget _buildResponseCard() {
  //   if (_apiMessage == null && _apiResponse == null) {
  //     return const SizedBox.shrink();
  //   }
  //
  //   return Card(
  //     elevation: 2,
  //     margin: const EdgeInsets.only(top: 12),
  //     shape: RoundedRectangleBorder(
  //       borderRadius: BorderRadius.circular(12),
  //     ),
  //     child: Padding(
  //       padding: const EdgeInsets.all(14),
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           const Text(
  //             'API Response',
  //             style: TextStyle(
  //               fontSize: 16,
  //               fontWeight: FontWeight.w700,
  //             ),
  //           ),
  //           const SizedBox(height: 10),
  //           Text(
  //             _apiMessage ?? '',
  //             style: const TextStyle(
  //               fontSize: 14,
  //               fontWeight: FontWeight.w600,
  //             ),
  //           ),
  //           if (_apiResponse != null) ...[
  //             const SizedBox(height: 10),
  //             Container(
  //               width: double.infinity,
  //               padding: const EdgeInsets.all(10),
  //               decoration: BoxDecoration(
  //                 color: Colors.black87,
  //                 borderRadius: BorderRadius.circular(8),
  //               ),
  //               child: Text(
  //                 const JsonEncoder.withIndent('  ').convert(_apiResponse),
  //                 style: const TextStyle(
  //                   color: Colors.white,
  //                   fontSize: 12,
  //                 ),
  //               ),
  //             ),
  //           ],
  //         ],
  //       ),
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(appBartitle: "opm44"+widget.fromName),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildScanCard(
                title: 'Sample QR',
                value: _sampleQrId,
                emptyText: 'Sample QR scan ',
                onScan: _scanSampleQr,
                icon: Icons.inventory_2_outlined,
              ),

              _buildScanCard(
                title: 'Locator QR',
                value: _locatorId,
                emptyText: 'Locator QR scan',
                onScan: _scanLocatorQr,
                icon: Icons.location_on_outlined,
              ),

              // _buildApiPreviewBox(),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _saveLocator,
                  icon: _isLoading
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Icon(Icons.save),
                  label: Text(_isLoading ? 'Saving...' : 'Save Locator',style: TextStyle(color: Colors.white),),
                ),
              ),

              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton.icon(
                  onPressed: _isLoading ? null : _clearData,
                  icon: const Icon(Icons.clear),
                  label: const Text('Clear'),
                ),
              ),

              // _buildResponseCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _QrScannerPage extends StatefulWidget {
  const _QrScannerPage({required this.title});

  final String title;

  @override
  State<_QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<_QrScannerPage> {
  final MobileScannerController _controller = MobileScannerController();

  bool _isDetected = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isDetected) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final String? value = barcodes.first.rawValue;
    if (value == null || value.trim().isEmpty) return;

    _isDetected = true;

    if (!mounted) return;
    Navigator.pop(context, value.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            onPressed: () {
              _controller.toggleTorch();
            },
            icon: const Icon(Icons.flash_on),
          ),
          IconButton(
            onPressed: () {
              _controller.switchCamera();
            },
            icon: const Icon(Icons.cameraswitch),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),

          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.white,
                  width: 3,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),

          Positioned(
            left: 16,
            right: 16,
            bottom: 30,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.65),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'QR code',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}