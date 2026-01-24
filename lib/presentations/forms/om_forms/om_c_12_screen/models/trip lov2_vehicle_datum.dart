



class TripLov2VehicleDatum {
  final String vehicleId;
  final String name;
  final String vName;
  final String kplLoad;
  final String kplEmpty;
  final String kplMover;

  TripLov2VehicleDatum({
    required this.vehicleId,
    required this.name,
    required this.vName,
    required this.kplLoad,
    required this.kplEmpty,
    required this.kplMover,
  });

  static String _s(dynamic v) => v == null ? "" : v.toString();

  factory TripLov2VehicleDatum.fromJson(Map<String, dynamic> json) {
    return TripLov2VehicleDatum(
      vehicleId: _s(json["VEHICLE_ID"] ?? json["vehicle_id"]),
      name: _s(json["NAME"] ?? json["name"]),
      vName: _s(json["V_NAME"] ?? json["v_name"]),
      kplLoad: _s(json["KPL_LOAD"] ?? json["kpl_load"]),
      kplEmpty: _s(json["KPL_EMPTY"] ?? json["kpl_empty"]),
      kplMover: _s(json["KPL_MOVER"] ?? json["kpl_mover"]),
    );
  }
}