class OpmDashSmResponse {
  final int? statusCode;
  final String? message;
  final List<JobDetailsStatus> jobDetailsStatus;
  final List<DcStatus> dc1;
  final List<DcStatus> dc2;
  final List<DcStatus> dc3;
  final List<DcStatus> dc4;

  const OpmDashSmResponse({
    this.statusCode,
    this.message,
    this.jobDetailsStatus = const [],
    this.dc1 = const [],
    this.dc2 = const [],
    this.dc3 = const [],
    this.dc4 = const [],
  });

  factory OpmDashSmResponse.fromJson(Map<String, dynamic> json) {
    return OpmDashSmResponse(
      statusCode: _toInt(json['status_code']),
      message: json['message']?.toString(),
      jobDetailsStatus: (json['job_details_status'] as List<dynamic>? ?? [])
          .map((e) => JobDetailsStatus.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      dc1: (json['DC1'] as List<dynamic>? ?? [])
          .map((e) => DcStatus.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      dc2: (json['DC2'] as List<dynamic>? ?? [])
          .map((e) => DcStatus.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      dc3: (json['DC3'] as List<dynamic>? ?? [])
          .map((e) => DcStatus.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      dc4: (json['DC4'] as List<dynamic>? ?? [])
          .map((e) => DcStatus.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status_code': statusCode,
      'message': message,
      'job_details_status': jobDetailsStatus.map((e) => e.toJson()).toList(),
      'DC1': dc1.map((e) => e.toJson()).toList(),
      'DC2': dc2.map((e) => e.toJson()).toList(),
      'DC3': dc3.map((e) => e.toJson()).toList(),
      'DC4': dc4.map((e) => e.toJson()).toList(),
    };
  }
}

class JobDetailsStatus {
  final int totalTask;
  final int complateTask;
  final int pendingTask;
  final double taskComP;
  final double taskPendingP;

  const JobDetailsStatus({
    required this.totalTask,
    required this.complateTask,
    required this.pendingTask,
    required this.taskComP,
    required this.taskPendingP,
  });

  factory JobDetailsStatus.fromJson(Map<String, dynamic> json) {
    return JobDetailsStatus(
      totalTask: _toInt(json['Total_Task']),
      complateTask: _toInt(json['Complate_Task']),
      pendingTask: _toInt(json['Pending_Task']),
      taskComP: _toDouble(json['Task_Com_p']),
      taskPendingP: _toDouble(json['Task_Pending_P']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Total_Task': totalTask,
      'Complate_Task': complateTask,
      'Pending_Task': pendingTask,
      'Task_Com_p': taskComP,
      'Task_Pending_P': taskPendingP,
    };
  }

  Map<String, dynamic> toTabMap() {
    return {
      "Total Task": totalTask,
      "Complete": complateTask,
      "Pending": pendingTask,
      "Complete %": taskComP,
      "Pending %": taskPendingP,
    };
  }
}

class DcStatus {
  final String title;
  final int totalPo;
  final int totalItemCode;
  final int totalQty;
  final int totalCtnQty;

  const DcStatus({
    required this.title,
    required this.totalPo,
    required this.totalItemCode,
    required this.totalQty,
    required this.totalCtnQty,
  });

  factory DcStatus.fromJson(Map<String, dynamic> json) {
    return DcStatus(
      title: json['title']?.toString() ?? '',
      totalPo: _toInt(json['TOTAL_PO']),
      totalItemCode: _toInt(json['TOTAL_ITEM_CODE']),
      totalQty: _toInt(json['TOTAL_QTY']),
      totalCtnQty: _toInt(json['TOTAL_CTN_QTY']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'TOTAL_PO': totalPo,
      'TOTAL_ITEM_CODE': totalItemCode,
      'TOTAL_QTY': totalQty,
      'TOTAL_CTN_QTY': totalCtnQty,
    };
  }

  Map<String, dynamic> toTabMap() {
    return {
      "PO": totalPo,
      "Item Code": totalItemCode,
      "Qty": totalQty,
      "CTN Qty": totalCtnQty,
    };
  }
}

int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}

double _toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString()) ?? 0.0;
}