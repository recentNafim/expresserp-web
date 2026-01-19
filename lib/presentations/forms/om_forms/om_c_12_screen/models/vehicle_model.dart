

class VehicleModel {
  final String vehicleId;
  final String vehicleName;
  final String? vehicleNo;
  final String? lKpl;
  final String? eKpl;
  final String? mKpl;

  const VehicleModel({
    required this.vehicleId,
    required this.vehicleName,
    required this.vehicleNo,
    required this.lKpl,
    required this.eKpl,
    required this.mKpl,
  });

  String get displayText =>
      "$vehicleId - $vehicleName${vehicleNo == null ? "" : " ($vehicleNo)"}";
}
