class EyeReqModel {
  final String tripId;
  final String reqeId;
  final String vehId;
  final String vehicleName;
  final String reqDate;
  final String orgCode;
  final String kplLoad;
  final String kplEmpty;
  final String kplMover;

  EyeReqModel({
    required this.tripId,
    required this.reqeId,
    required this.vehId,
    required this.vehicleName,
    required this.reqDate,
    required this.orgCode,
    required this.kplLoad,
    required this.kplEmpty,
    required this.kplMover,
  });

  static String _s(dynamic v) => v == null ? "" : v.toString();

  factory EyeReqModel.fromJson(Map<String, dynamic> json) {
    return EyeReqModel(
      tripId: _s(json["Trip_id"] ?? json["trip_id"] ?? json["TRIP_ID"]),
      reqeId: _s(json["reqe_id"] ?? json["REQE_ID"]),
      vehId: _s(json["veh_id"] ?? json["VEH_ID"]),
      vehicleName: _s(json["vehicle_name"] ?? json["VEHICLE_NAME"]),
      reqDate: _s(json["req_date"] ?? json["REQ_DATE"]),
      orgCode: _s(json["org_code"] ?? json["ORG_CODE"]),
      kplLoad: _s(json["kpl_load"] ?? json["KPL_LOAD"]),
      kplEmpty: _s(json["kpl_empty"] ?? json["KPL_EMPTY"]),
      kplMover: _s(json["kpl_mover"] ?? json["KPL_MOVER"]),
    );
  }

  String get displayText => "$reqeId • $vehicleName • $vehId ($reqDate)";
}