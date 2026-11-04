import 'dart:convert';

class ShiftDataResponse {
  final int? statusCode;
  final String? message;
  final List<ShiftData>? shiftData;

  ShiftDataResponse({
    this.statusCode,
    this.message,
    this.shiftData,
  });

  factory ShiftDataResponse.fromJson(String str) =>
      ShiftDataResponse.fromMap(json.decode(str) as Map<String, dynamic>);

  factory ShiftDataResponse.fromMap(Map<String, dynamic> json) {
    final dynamic rawStatus = json['status_code'];

    return ShiftDataResponse(
      statusCode: rawStatus is int
          ? rawStatus
          : int.tryParse(rawStatus?.toString() ?? ''),
      message: json['message']?.toString(),
      shiftData: json['shift_data'] is List
          ? (json['shift_data'] as List)
              .whereType<Map>()
              .map(
                (item) => ShiftData.fromMap(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList()
          : <ShiftData>[],
    );
  }

  String toJson() => json.encode(toMap());

  Map<String, dynamic> toMap() => {
        'status_code': statusCode,
        'message': message,
        'shift_data': shiftData == null
            ? <dynamic>[]
            : shiftData!.map((x) => x.toMap()).toList(),
      };
}

class ShiftData {
  final String? shiftName;

  // API currently returns numeric values such as 5000, 7001, 10000.
  // Keep them as String in the app so parsing never fails if backend sends
  // either number or string.
  final String? fromShift;
  final String? toShift;

  final String? shiftDesc;
  final int? totalShiftHr;

  ShiftData({
    this.shiftName,
    this.fromShift,
    this.toShift,
    this.shiftDesc,
    this.totalShiftHr,
  });

  factory ShiftData.fromJson(String str) =>
      ShiftData.fromMap(json.decode(str) as Map<String, dynamic>);

  factory ShiftData.fromMap(Map<String, dynamic> json) {
    final dynamic rawTotalShiftHr = json['TOTAL_SHIFT_HR'];

    return ShiftData(
      shiftName: json['SHIFT_NAME']?.toString(),
      fromShift: json['FROM_SHIFT']?.toString(),
      // Cat-E may not contain TO_SHIFT. null is valid.
      toShift: json['TO_SHIFT']?.toString(),
      shiftDesc: json['SHIFT_DESC']?.toString(),
      totalShiftHr: rawTotalShiftHr is int
          ? rawTotalShiftHr
          : int.tryParse(rawTotalShiftHr?.toString() ?? '') ?? 0,
    );
  }

  String toJson() => json.encode(toMap());

  Map<String, dynamic> toMap() => {
        'SHIFT_NAME': shiftName,
        'FROM_SHIFT': fromShift,
        'TO_SHIFT': toShift,
        'SHIFT_DESC': shiftDesc,
        'TOTAL_SHIFT_HR': totalShiftHr,
      };

  @override
  String toString() => shiftName ?? '';
}
