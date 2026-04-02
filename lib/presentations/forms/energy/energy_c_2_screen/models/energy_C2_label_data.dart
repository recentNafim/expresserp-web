


import 'dart:convert';

class EnergyC2LabelData {
  final String machineNo;
  final String machineName;
  final String type;
  final String capacity;
  final String unit;
  final String isApiEnabled;
  final String apiUrl;
  final String entryBy;
  final String printDate;

  const EnergyC2LabelData({
    required this.machineNo,
    required this.machineName,
    required this.type,
    required this.capacity,
    required this.unit,
    required this.isApiEnabled,
    required this.apiUrl,
    required this.entryBy,
    required this.printDate,
  });

  Map<String, dynamic> toJson() {
    return {
      "machineNo": machineNo,
      "machineName": machineName,
      "type": type,
      "capacity": capacity,
      "unit": unit,
      "isApiEnabled": isApiEnabled,
      "apiUrl": apiUrl,
      "entryBy": entryBy,
      "printDate": printDate,
    };
  }

  String toQrPayload() {
    return jsonEncode({
      "machineNo": machineNo.trim(),
      "machineName": machineName.trim(),
      "type": type.trim(),
      "capacity": capacity.trim(),
      "unit": unit.trim(),
      "isApiEnabled": isApiEnabled.trim(),
      "apiUrl": apiUrl.trim(),
      "entryBy": entryBy.trim(),
      "printDate": printDate.trim(),
    });
  }
}