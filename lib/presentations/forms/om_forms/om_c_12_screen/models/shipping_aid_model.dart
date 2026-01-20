


// To parse this JSON data, do
//
// final shippingAidModel = shippingAidModelFromJson(jsonString);

import 'dart:convert';

ShippingAidModel shippingAidModelFromJson(String str) =>
    ShippingAidModel.fromJson(json.decode(str));

String shippingAidModelToJson(ShippingAidModel data) =>
    json.encode(data.toJson());

class ShippingAidModel {
  List<Datum>? data;

  ShippingAidModel({
    this.data,
  });

  factory ShippingAidModel.fromJson(Map<String, dynamic> json) => ShippingAidModel(
    data: json["data"] == null
        ? []
        : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
  };
}

class Datum {
  String? samsSaid;
  String? samsName;

  Datum({
    this.samsSaid,
    this.samsName,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
    samsSaid: json["SAMS_SAID"]?.toString(),
    samsName: json["SAMS_NAME"]?.toString(),
  );

  Map<String, dynamic> toJson() => {
    "SAMS_SAID": samsSaid,
    "SAMS_NAME": samsName,
  };

  // ✅ Helpers (Dropdown এর জন্য)
  String get shippingAid => (samsSaid ?? "").trim();
  String get shippingName => (samsName ?? "").trim();

  String get displayText {
    final id = shippingAid;
    final name = shippingName;
    if (name.isEmpty) return id;
    return "$id - $name";
  }
}
