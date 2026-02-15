import 'dart:typed_data';

class InvC15LabelData {
  final String itemCode;
  final String itemName;

  // NEW fields
  final String perUnitPrice;
  final String uom;
  final String weight;
  final String fob;
  final Uint8List? pictureBytes;

  // canonical
  final String dimension;

  // OLD fields (optional/backward)


  InvC15LabelData({
    required this.itemCode,
    required this.itemName,
    required this.perUnitPrice,
    required this.uom,
    String? weight,
    String? perUnitWeight,
    required this.fob,
    String? dimension,
    String? cvm,
    String? unitsPerBox,
    String? locator,
    this.pictureBytes,
  })  : weight = (perUnitWeight ?? weight ?? ''),
        dimension = (dimension ?? cvm ?? '');
        // unitsPerBox = (unitsPerBox ?? ''),
        // locator = (locator ?? '');

  String get cvm => dimension;

  /// ✅ QR data payload (string) for BarcodeWidget
  /// এখানে যেভাবে দরকার সেভাবে ফরম্যাট change করতে পারো।
  String toQrPayload() {
    // safe, short, scannable payload
    // (avoid huge binary/image bytes)
    return [
      "ITEM_CODE:${itemCode.trim()}",
      "ITEM_NAME:${itemName.trim()}",
      "UOM:${uom.trim()}",
      "PRICE:${perUnitPrice.trim()}",
      "WEIGHT:${weight.trim()}",
      "CVM:${dimension.trim()}",
      "FOB:${fob.trim()}",
      // "UNITS_BOX:${unitsPerBox.trim()}",
      // "LOCATOR:${locator.trim()}",
    ].join("|");
  }

  Map<String, dynamic> toJson() => {
    "itemCode": itemCode,
    "itemName": itemName,
    "perUnitPrice": perUnitPrice,
    "uom": uom,
    "weight": weight,
    "dimension": dimension,
    "fob": fob,
    // "unitsPerBox": unitsPerBox,
    // "locator": locator,
    "pictureBytes": pictureBytes == null ? null : "(${pictureBytes!.length} bytes)",
  };
}
