
class DriverModel {
  final String driverId;
  final String driverName;

  const DriverModel({
    required this.driverId,
    required this.driverName,
  });

  String get displayText => "$driverId - $driverName";
}
