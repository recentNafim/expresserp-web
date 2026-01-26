// class EyeReqModel {
//   final String tripId;
//   final String reqeId;
//   final String vehId;
//   final String vehicleName;
//   final String reqDate;
//   final String orgCode;
//   final String kplLoad;
//   final String kplEmpty;
//   final String kplMover;
//
//   EyeReqModel({
//     required this.tripId,
//     required this.reqeId,
//     required this.vehId,
//     required this.vehicleName,
//     required this.reqDate,
//     required this.orgCode,
//     required this.kplLoad,
//     required this.kplEmpty,
//     required this.kplMover,
//   });
//
//   static String _s(dynamic v) => v == null ? "" : v.toString();
//
//   factory EyeReqModel.fromJson(Map<String, dynamic> json) {
//     return EyeReqModel(
//       tripId: _s(json["Trip_id"] ?? json["trip_id"] ?? json["TRIP_ID"]),
//       reqeId: _s(json["reqe_id"] ?? json["REQE_ID"]),
//       vehId: _s(json["veh_id"] ?? json["VEH_ID"]),
//       vehicleName: _s(json["vehicle_name"] ?? json["VEHICLE_NAME"]),
//       reqDate: _s(json["req_date"] ?? json["REQ_DATE"]),
//       orgCode: _s(json["org_code"] ?? json["ORG_CODE"]),
//       kplLoad: _s(json["kpl_load"] ?? json["KPL_LOAD"]),
//       kplEmpty: _s(json["kpl_empty"] ?? json["KPL_EMPTY"]),
//       kplMover: _s(json["kpl_mover"] ?? json["KPL_MOVER"]),
//     );
//   }
//
//   String get displayText => "$reqeId • $vehicleName • $vehId ($reqDate)";
// }










class EyeReqModel {
  final String reqeId;       // Req No (R_2047....)
  final String reqeTrid;     // Req ID (9399579)  ✅ নতুন
  final String vehId;
  final String vehicleName;
  final String? kplLoad;
  final String? kplEmpty;
  final String? kplMover;

  EyeReqModel({
    required this.reqeId,
    required this.reqeTrid,
    required this.vehId,
    required this.vehicleName,
    this.kplLoad,
    this.kplEmpty,
    this.kplMover,
  });

  static String _s(dynamic v) => (v == null) ? "" : v.toString();

  factory EyeReqModel.fromJson(Map<String, dynamic> json) {
    return EyeReqModel(
      // ✅ Req No
      reqeId: _s(
        json["reqe_id"] ??
            json["REQE_ID"] ??
            json["reqeId"] ??
            json["REQ_NO"] ??
            json["req_no"],
      ),

      // ✅ Req ID (TRID)
      reqeTrid: _s(
        json["reqe_trid"] ??
            json["REQE_TRID"] ??
            json["reqeTrid"] ??
            json["req_id"] ??
            json["REQ_ID"] ??
            json["reqId"],
      ),

      vehId: _s(json["veh_id"] ?? json["VEH_ID"] ?? json["vehId"]),
      vehicleName: _s(
        json["vehicle_name"] ??
            json["VEHICLE_NAME"] ??
            json["v_name"] ??
            json["V_NAME"] ??
            json["vehicleName"],
      ),

      kplLoad: _s(json["kpl_load"] ?? json["KPL_LOAD"]),
      kplEmpty: _s(json["kpl_empty"] ?? json["KPL_EMPTY"]),
      kplMover: _s(json["kpl_mover"] ?? json["KPL_MOVER"]),
    );
  }
}







