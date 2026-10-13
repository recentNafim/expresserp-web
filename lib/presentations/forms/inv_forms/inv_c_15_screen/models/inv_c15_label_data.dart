
import 'dart:convert';
import 'dart:typed_data';

class InvC15LabelData {
  final String itemCode;
  final String itemName;
  final String perUnitPrice;
  final String uom;
  final String weight;
  final String cvm;
  final String fob;

  final String color;
  final String ftUpper;
  final String linning;
  final String sole;
  final String url;

  final Uint8List? pictureBytes;

  const InvC15LabelData({
    required this.itemCode,
    required this.itemName,
    required this.perUnitPrice,
    required this.uom,
    required this.weight,
    required this.cvm,
    required this.fob,
    required this.color,
    required this.ftUpper,
    required this.linning,
    required this.sole,
    required this.url,
    this.pictureBytes,
  });

  Map<String, dynamic> toJson() => {
    "itemCode": itemCode,
    "itemName": itemName,
    // "perUnitPrice": perUnitPrice,
    "uom": uom,
    "weight": weight,
    "cvm": cvm,
    // "fob": fob,
    "color": color,
    // "ftUpper": ftUpper,
    // "linning": linning,
    // "sole": sole,
    "url": url,
  };

  String toQrPayload() => jsonEncode(toJson());
}
