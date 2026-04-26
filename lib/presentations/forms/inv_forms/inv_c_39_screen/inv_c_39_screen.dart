

import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:http/http.dart' as http;

import '../../../../common_widgets/common_app_bar_widget.dart';
import '../../../../common_widgets/read_qr_widget.dart';
import '../../../../common_widgets/user_details_widget.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/healper_functions.dart';

class InvC39Screen extends StatefulWidget {
  const InvC39Screen({super.key, required this.fromName});

  static const String routeName = "INV-C-39-SCREEN";
  static const String routePath = "/INV-C-39-SCREEN";

  final String fromName;

  @override
  State<InvC39Screen> createState() => _InvC39ScreenState();
}

class _InvC39ScreenState extends State<InvC39Screen> {
  final MobileScannerController controller = MobileScannerController();

  String rawQrText = "";
  String delNo = "";
  String customer = "";

  bool isLoading = false;
  String errorMessage = "";

  List<IntransitShipmentItem> shipmentList = [];

  final Map<String, String> locatorByItemKey = {};
  final Map<String, String> lotNoByItemKey = {};

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _scanQrCode() async {
    try {
      final String data = await buildScanner(context, controller);

      if (!mounted) return;

      final parsedDelNo = _extractDelNo(data);
      final parsedCustomer = _extractCustomer(data);

      setState(() {
        rawQrText = data;
        delNo = parsedDelNo;
        customer = parsedCustomer;
        shipmentList.clear();
        locatorByItemKey.clear();
        lotNoByItemKey.clear();
        errorMessage = "";
      });

      if (parsedDelNo.isEmpty || parsedCustomer.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Del No or Customer not found in QR"),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      await _getIntransitReceiveData(
        organizationCode: parsedCustomer,
        shipmentNumber: parsedDelNo,
      );
    } catch (e) {
      log(e.toString());

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("QR scan failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _getIntransitReceiveData({
    required String organizationCode,
    required String shipmentNumber,
  }) async {
    setState(() {
      isLoading = true;
      errorMessage = "";
      shipmentList.clear();
      locatorByItemKey.clear();
      lotNoByItemKey.clear();
    });

    try {
      final uri = Uri.parse(
        "https://ego.rflgroupbd.com:8077/ords/rpro/invtran/Intransit_receive"
            "?p_organization_code=$organizationCode"
            "&p_shipment_number=$shipmentNumber",
      );

      log("Intransit Receive API: $uri");

      final response = await http.get(uri);

      log("Status Code: ${response.statusCode}");
      log("Response Body: ${response.body}");

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final List<dynamic> list = decoded["Intransit_shipment"] ?? [];

        final items = list
            .map((e) => IntransitShipmentItem.fromJson(e))
            .toList();

        setState(() {
          shipmentList = items;
          isLoading = false;
        });

        if (items.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("No shipment data found"),
              backgroundColor: Colors.orange,
            ),
          );
        }
      } else {
        setState(() {
          isLoading = false;
          errorMessage = "API failed. Status Code: ${response.statusCode}";
        });
      }
    } catch (e) {
      log(e.toString());

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  Future<void> _scanLocatorQr(IntransitShipmentItem item) async {
    try {
      final String data = await buildScanner(context, controller);

      if (!mounted) return;

      final locatorNumber = _extractLocatorNumber(data);
      final key = _itemKey(item);

      setState(() {
        locatorByItemKey[key] = locatorNumber;
      });

      if (locatorNumber.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Locator number not found"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      log(e.toString());

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Locator QR scan failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _scanLotQr(IntransitShipmentItem item) async {
    try {
      final String data = await buildScanner(context, controller);

      if (!mounted) return;

      final lotNumber = _extractLotNumber(data);
      final key = _itemKey(item);

      setState(() {
        lotNoByItemKey[key] = lotNumber;
      });

      if (lotNumber.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Lot number not found"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      log(e.toString());

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Lot QR scan failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _itemKey(IntransitShipmentItem item) {
    return "${item.shipmentNumber}_${item.itemCode}_${item.fromOrg}_${item.toOrg}";
  }

  String _extractDelNo(String data) {
    final jsonMap = _tryDecodeJson(data);

    if (jsonMap != null) {
      final value = _getMapValue(jsonMap, [
        "delNo",
        "del_no",
        "DEL_NO",
        "deliveryNo",
        "delivery_no",
        "shipmentNo",
        "shipment_no",
      ]);

      if (value.isNotEmpty) {
        return value.trim();
      }
    }

    final delNoRegex = RegExp(
      r'"?(delNo|del_no|DEL_NO|deliveryNo|delivery_no|shipmentNo|shipment_no)"?\s*:\s*"?([^",}\r\n]+)"?',
      caseSensitive: false,
    );

    final match = delNoRegex.firstMatch(data);
    if (match != null) {
      return match.group(2)?.trim() ?? "";
    }

    final shipmentRegex = RegExp(
      r'Shipment\s*No\s*:\s*([^\r\n]+)',
      caseSensitive: false,
    );

    final shipmentMatch = shipmentRegex.firstMatch(data);
    if (shipmentMatch != null) {
      return shipmentMatch.group(1)?.trim() ?? "";
    }

    return "";
  }

  String _extractCustomer(String data) {
    final jsonMap = _tryDecodeJson(data);

    if (jsonMap != null) {
      final value = _getMapValue(jsonMap, [
        "customer",
        "Customer",
        "CUSTOMER",
        "toOrg",
        "to_org",
        "TO_ORG",
        "toOrganization",
        "to_organization",
      ]);

      if (value.isNotEmpty) {
        return _getFirstPartBeforeDash(value);
      }
    }

    final customerRegex = RegExp(
      r'"?(customer|toOrg|to_org|TO_ORG|toOrganization|to_organization)"?\s*:\s*"?([^",}\r\n]+)"?',
      caseSensitive: false,
    );

    final customerMatch = customerRegex.firstMatch(data);
    if (customerMatch != null) {
      final value = customerMatch.group(2)?.trim() ?? "";
      return _getFirstPartBeforeDash(value);
    }

    final lines = _makeCleanLines(data);

    for (int i = 0; i < lines.length; i++) {
      final lowerLine = lines[i].toLowerCase();

      if (lowerLine.contains("to org") ||
          lowerLine.contains("customer") ||
          lowerLine.contains("cust")) {
        final value = _getValueFromLineOrNext(lines, i);

        if (value.isNotEmpty) {
          return _getFirstPartBeforeDash(value);
        }
      }
    }

    final orgPattern = RegExp(r'^[A-Za-z0-9]+\s*-\s*.+');

    for (final line in lines) {
      if (orgPattern.hasMatch(line)) {
        return _getFirstPartBeforeDash(line);
      }
    }

    return "";
  }

  String _extractLocatorNumber(String data) {
    final jsonMap = _tryDecodeJson(data);

    if (jsonMap != null) {
      final value = _getMapValue(jsonMap, [
        "locator",
        "locatorNo",
        "locator_no",
        "locatorNumber",
        "locator_number",
        "rackLocator",
        "rack_locator",
        "locId",
        "loc_id",
      ]);

      if (value.isNotEmpty) {
        return value.trim();
      }
    }

    final locatorRegex = RegExp(
      r'"?(locator|locatorNo|locator_no|locatorNumber|locator_number|rackLocator|rack_locator|locId|loc_id)"?\s*[:=]\s*"?([^",}\r\n]+)"?',
      caseSensitive: false,
    );

    final match = locatorRegex.firstMatch(data);
    if (match != null) {
      return match.group(2)?.trim() ?? "";
    }

    final lines = _makeCleanLines(data);

    if (lines.isNotEmpty) {
      return lines.first.trim();
    }

    return data.trim();
  }

  String _extractLotNumber(String data) {
    final jsonMap = _tryDecodeJson(data);

    if (jsonMap != null) {
      final value = _getMapValue(jsonMap, [
        "lot",
        "LOT",
        "lotNo",
        "lot_no",
        "lotNumber",
        "lot_number",
        "LOT_NUMBER",
      ]);

      if (value.isNotEmpty) {
        return value.trim();
      }
    }

    final lines = _makeCleanLines(data);

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];

      final lotMatch = RegExp(
        r'\bLOT\b\s*[:=]\s*([A-Za-z0-9\-_\/]+)',
        caseSensitive: false,
      ).firstMatch(line);

      if (lotMatch != null) {
        String value = lotMatch.group(1)?.trim() ?? "";

        if (i + 1 < lines.length) {
          final nextLine = lines[i + 1].trim();

          final nextLineHasLabel = nextLine.contains(":");
          final nextLineLooksLikeContinuation =
          RegExp(r'^[A-Za-z0-9]+$').hasMatch(nextLine);

          if (value.isNotEmpty &&
              !nextLineHasLabel &&
              nextLineLooksLikeContinuation) {
            value = "$value$nextLine";
          }
        }

        if (value.isNotEmpty) {
          return value;
        }
      }
    }

    final lotRegex = RegExp(
      r'"?(lot|LOT|lotNo|lot_no|lotNumber|lot_number|LOT_NUMBER)"?\s*[:=]\s*"?([^",}\r\n]+)"?',
      caseSensitive: false,
    );

    final match = lotRegex.firstMatch(data);
    if (match != null) {
      return match.group(2)?.trim() ?? "";
    }

    return "";
  }

  Map<String, dynamic>? _tryDecodeJson(String data) {
    try {
      final decoded = jsonDecode(data);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      if (decoded is Map) {
        return decoded.map(
              (key, value) => MapEntry(key.toString(), value),
        );
      }
    } catch (e) {
      return null;
    }

    return null;
  }

  String _getMapValue(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      if (map.containsKey(key) && map[key] != null) {
        return map[key].toString();
      }
    }

    return "";
  }

  List<String> _makeCleanLines(String data) {
    return data
        .split(RegExp(r'[\r\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  String _getValueFromLineOrNext(List<String> lines, int index) {
    final currentLine = lines[index];

    if (currentLine.contains(":")) {
      final value = currentLine.substring(currentLine.indexOf(":") + 1).trim();

      if (value.isNotEmpty) {
        return value;
      }
    }

    if (index + 1 < lines.length) {
      return lines[index + 1].trim();
    }

    return "";
  }

  String _getFirstPartBeforeDash(String value) {
    if (value.contains("-")) {
      return value.split("-").first.trim();
    }

    return value.trim();
  }

  String _formatQty(double value) {
    if (value == value.toInt()) {
      return value.toInt().toString();
    }

    return value.toString();
  }

  void _clearData() {
    setState(() {
      rawQrText = "";
      delNo = "";
      customer = "";
      shipmentList.clear();
      locatorByItemKey.clear();
      lotNoByItemKey.clear();
      errorMessage = "";
      isLoading = false;
    });
  }

  bool _isReceiveReady(IntransitShipmentItem item) {
    final key = _itemKey(item);
    final locatorNo = locatorByItemKey[key] ?? "";
    final lotNo = lotNoByItemKey[key] ?? "";

    if (item.lotControlCode == 2) {
      return locatorNo.isNotEmpty && lotNo.isNotEmpty;
    }

    return locatorNo.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          children: [
            const SizedBox(height: 12),

            ReadQrWidget(
              qrType: "Scan QR",
              onPressed: _scanQrCode,
            ),

            const SizedBox(height: 10),

            if (rawQrText.isNotEmpty)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _clearData,
                  icon: const Icon(Icons.clear),
                  label: const Text("Clear"),
                ),
              ),

            if (isLoading)
              const Padding(
                padding: EdgeInsets.only(top: 20),
                child: CircularProgressIndicator(),
              ),

            if (errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  errorMessage,
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

            const SizedBox(height: 8),

            Expanded(
              child: shipmentList.isEmpty
                  ? Center(
                child: Text(
                  isLoading ? "" : "No Data Found",
                  style: textTheme.bodyMedium,
                ),
              )
                  : ListView.separated(
                itemCount: shipmentList.length,
                separatorBuilder: (context, index) =>
                const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final item = shipmentList[index];

                  final key = _itemKey(item);
                  final locatorNo = locatorByItemKey[key] ?? "";
                  final lotNo = lotNoByItemKey[key] ?? "";
                  final receiveReady = _isReceiveReady(item);

                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.white,
                      border: Border.all(
                        color: Colors.grey.withOpacity(0.3),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${item.itemCode}-${item.itemDescription}",
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        _infoRow(
                          title: "Shipment",
                          value: item.shipmentNumber,
                        ),

                        const SizedBox(height: 6),

                        Row(
                          children: [
                            Expanded(
                              child: _inlineInfo(
                                title: "From Org",
                                value: item.fromOrg,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _inlineInfo(
                                title: "To Org",
                                value: item.toOrg,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 6),

                        _infoRow(
                          title: "Qty",
                          value: "${_formatQty(item.quantity)} ${item.uomCode}",
                        ),

                        // const SizedBox(height: 8),
                        //
                        // _infoRow(
                        //   title: "Locator",
                        //   value: locatorNo,
                        // ),

                        if (item.lotControlCode == 2) ...[
                          const SizedBox(height: 5),
                          _infoRow(
                            title: "Lot No",
                            value: lotNo,
                          ),
                        ],

                        const SizedBox(height: 12),

                        /// QR scanner button shobar niche
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _scanLocatorQr(item),
                                icon: const Icon(
                                  Icons.qr_code_scanner,
                                  size: 18,
                                  color: Colors.green,
                                ),
                                label: const Text("Scan Locator"),
                                style: ElevatedButton.styleFrom(
                                  foregroundColor: Colors.green,
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.green),
                                ),
                              ),
                            ),

                            /// lot_control_code == 2 hole 2nd scanner show korbe
                            if (item.lotControlCode == 2) ...[
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => _scanLotQr(item),
                                  icon: const Icon(
                                    Icons.qr_code_2,
                                    size: 18,
                                    color: Colors.green,
                                  ),
                                  label: const Text("Scan Lot"),
                                  style: ElevatedButton.styleFrom(
                                    foregroundColor: Colors.green,
                                    backgroundColor: Colors.white,
                                    side: const BorderSide(color: Colors.green),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const UserDetailsWidget(),
    );
  }

  Widget _infoRow({
    required String title,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 95,
          child: Text(
            "$title:",
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value.isEmpty ? "-" : value,
            style: textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }

  Widget _inlineInfo({
    required String title,
    required String value,
  }) {
    return RichText(
      text: TextSpan(
        style: textTheme.bodyMedium?.copyWith(
          color: Colors.black,
        ),
        children: [
          TextSpan(
            text: "$title: ",
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          TextSpan(
            text: value.isEmpty ? "-" : value,
          ),
        ],
      ),
    );
  }
}

class IntransitShipmentItem {
  final String fromOrg;
  final String toOrg;
  final String shipmentNumber;
  final String itemCode;
  final String itemDescription;
  final String uomCode;
  final double quantity;
  final int lotControlCode;

  IntransitShipmentItem({
    required this.fromOrg,
    required this.toOrg,
    required this.shipmentNumber,
    required this.itemCode,
    required this.itemDescription,
    required this.uomCode,
    required this.quantity,
    required this.lotControlCode,
  });

  factory IntransitShipmentItem.fromJson(Map<String, dynamic> json) {
    return IntransitShipmentItem(
      fromOrg: json["from_org"]?.toString() ?? "",
      toOrg: json["to_org"]?.toString() ?? "",
      shipmentNumber: json["shipment_number"]?.toString() ?? "",
      itemCode: json["item_code"]?.toString() ?? "",
      itemDescription: json["item_description"]?.toString() ?? "",
      uomCode: json["uom_code"]?.toString() ?? "",
      quantity: _toDouble(json["Quantity"]),
      lotControlCode: _toInt(json["lot_control_code"]),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}