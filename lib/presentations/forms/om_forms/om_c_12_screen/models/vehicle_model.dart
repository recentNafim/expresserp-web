

class VehicleModel {
  final String tripId;     // Trip_id
  final int reqeId;        // reqe_id
  final String vehicleId;  // veh_id (string করে রাখলাম)
  final String vehicleName; // vehicle_name
  final String orgCode;    // org_code
  final String reqDate;    // req_date (dd-mm-yy)
  final String lKpl;       // kpl_load
  final String eKpl;       // kpl_empty
  final String mKpl;       // kpl_mover

  // plate/vehicleNo না থাকলে vehicleName-ই ধরতে পারো
  final String? vehicleNo;

  const VehicleModel({
    required this.tripId,
    required this.reqeId,
    required this.vehicleId,
    required this.vehicleName,
    required this.orgCode,
    required this.reqDate,
    required this.lKpl,
    required this.eKpl,
    required this.mKpl,
    this.vehicleNo,
  });

  String get displayText {
    // চাইলে tripId/reqeId show করতে পারো
    return "$vehicleId - $vehicleName";
    // return "$vehicleId - $vehicleName | Trip: $tripId";
  }

  factory VehicleModel.fromEyeReq(Map<String, dynamic> json) {
    return VehicleModel(
      tripId: _asString(json["Trip_id"]),
      reqeId: _asInt(json["reqe_id"]),
      vehicleId: _asString(json["veh_id"]),
      vehicleName: _asString(json["vehicle_name"]),
      orgCode: _asString(json["org_code"]),
      reqDate: _asString(json["req_date"]),
      lKpl: _asString(json["kpl_load"]),
      eKpl: _asString(json["kpl_empty"]),
      mKpl: _asString(json["kpl_mover"]),
      vehicleNo: _asString(json["vehicle_name"]), // optional: plate-like text
    );
  }

  static String _asString(dynamic v) {
    if (v == null) return "";
    return v.toString().trim();
  }

  static int _asInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is double) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }
}
