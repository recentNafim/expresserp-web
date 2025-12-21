




import 'dart:convert';

import 'package:pran_rfl_erp/app_data/models/task_info_response.dart';
import 'package:pran_rfl_erp/app_data/models/test_task_info.dart'; // TestTaskInfo + TaskTestItem + TestInputType

class CreateSampleResponse {
  final int? statusCode;
  final String? message;
  final List<CreateSampleTaskInfo> taskInfo;

  CreateSampleResponse({
    required this.statusCode,
    required this.message,
    required this.taskInfo,
  });

  factory CreateSampleResponse.fromJson(Map<String, dynamic> json) {
    final list = (json['task_info'] as List?) ?? const [];
    return CreateSampleResponse(
      statusCode: json['status_code'] is int
          ? json['status_code'] as int
          : int.tryParse('${json['status_code']}'),
      message: json['message']?.toString(),
      taskInfo: list
          .map((e) => CreateSampleTaskInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  static CreateSampleResponse fromRawJson(String raw) =>
      CreateSampleResponse.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}

// class CreateSampleTaskInfo {
//   final String? assignedTo;
//   final int? tasksid;
//   final String? testName;
//   final String? taskDept;
//   final String? parentTaskName;
//   final String? org;
//   final String? sampleNo;
//   final String? qcMinValue;
//   final String? qcMaxValue;
//   final String? taskStartDate;
//   final String? taskCreactionDate;
//   final String? taskCompletionDate;
//   final String? taskStatus;
//   final String? type; // ✅ I/R/L
//
//   CreateSampleTaskInfo({
//     required this.assignedTo,
//     required this.tasksid,
//     required this.testName,
//     required this.taskDept,
//     required this.parentTaskName,
//     required this.org,
//     required this.sampleNo,
//     required this.qcMinValue,
//     required this.qcMaxValue,
//     required this.taskStartDate,
//     required this.taskCreactionDate,
//     required this.taskCompletionDate,
//     required this.taskStatus,
//     required this.type,
//   });
//
//   factory CreateSampleTaskInfo.fromJson(Map<String, dynamic> json) {
//     return CreateSampleTaskInfo(
//       assignedTo: json['Assigned_To']?.toString(),
//       tasksid: json['TASKSID'] is int
//           ? json['TASKSID'] as int
//           : int.tryParse('${json['TASKSID']}'),
//       testName: json['Test_Name']?.toString(),
//       taskDept: json['TASK_DEPT']?.toString(),
//       parentTaskName: json['PARENT_TASK_NAME']?.toString(),
//       org: json['Org']?.toString(),
//       sampleNo: json['SAMPLE_NO']?.toString(),
//       qcMinValue: json['QC_MIN_VALUE']?.toString(),
//       qcMaxValue: json['QC_MAX_VALUE']?.toString(),
//       taskStartDate: json['TASK_START_DATE']?.toString(),
//       taskCreactionDate: json['TASK_CREACTION_DATE']?.toString(),
//       taskCompletionDate: json['TASK_COMPLETION_DATE']?.toString(),
//       taskStatus: json['TASK_STATUS']?.toString(),
//       type: json['Type']?.toString(),
//     );
//   }
//
//   double? _toDouble(String? v) {
//     if (v == null) return null;
//     final s = v.trim();
//     if (s.isEmpty) return null;
//     return double.tryParse(s);
//   }
//
//   /// ✅ IMPORTANT: inputType ONLY depends on Type (NOT qc min/max)
//   TestInputType _mapTypeToInputType(String? t) {
//     final tt = (t ?? "").trim().toUpperCase();
//     switch (tt) {
//       case "R":
//         return TestInputType.range; // Min+Max দুইটা field
//       case "L":
//         return TestInputType.yesNo; // Yes/No
//       case "I":
//       default:
//         return TestInputType.entry; // Simple TextField
//     }
//   }
//
//   /// ✅ API row -> UI compatible TaskInfo (TestTaskInfo)
//   TaskInfo toTaskInfo() {
//     final inputType = _mapTypeToInputType(type);
//
//     // Allowed bounds only for Range
//     final double? allowedMin = _toDouble(qcMinValue);
//     final double? allowedMax = _toDouble(qcMaxValue);
//
//     final testItem = TaskTestItem(
//       testName: testName ?? "QC Test",
//       inputType: inputType,
//
//       // ✅ only set min/max when RANGE, otherwise null (so UI won't show range block)
//       minValue: inputType == TestInputType.range ? allowedMin : null,
//       maxValue: inputType == TestInputType.range ? allowedMax : null,
//     );
//
//     return TestTaskInfo(
//       assignedTo: assignedTo,
//       tasksid: tasksid,
//       taskName: testName ?? "QC Test",
//       taskDept: taskDept,
//       parentTaskName: parentTaskName,
//
//       // ✅ Org & Sample No mapping
//       projectName: org,
//       jobOrderNo: sampleNo,
//
//       taskStartDate: taskStartDate,
//       taskCreactionDate: taskCreactionDate,
//       taskCompletionDate: taskCompletionDate,
//       taskStatus: taskStatus,
//
//       refNo: null,
//       testList: [testItem],
//     );
//   }
// }




class CreateSampleTaskInfo {
  final String? assignedTo;
  final int? tasksid;
  final String? testName;
  final String? taskDept;
  final String? parentTaskName;
  final String? org;
  final String? sampleNo;
  final String? qcMinValue;
  final String? qcMaxValue;
  final String? taskStartDate;
  final String? taskCreactionDate;
  final String? taskCompletionDate;
  final String? taskStatus;
  final String? type; // ✅ I/R/L

  CreateSampleTaskInfo({
    required this.assignedTo,
    required this.tasksid,
    required this.testName,
    required this.taskDept,
    required this.parentTaskName,
    required this.org,
    required this.sampleNo,
    required this.qcMinValue,
    required this.qcMaxValue,
    required this.taskStartDate,
    required this.taskCreactionDate,
    required this.taskCompletionDate,
    required this.taskStatus,
    required this.type,
  });

  static int? _asInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }

  static String? _asString(dynamic v) => v?.toString();

  static dynamic _pick(Map<String, dynamic> json, List<String> keys) {
    for (final k in keys) {
      if (json.containsKey(k) && json[k] != null) return json[k];
    }
    return null;
  }

  factory CreateSampleTaskInfo.fromJson(Map<String, dynamic> json) {
    final taskIdRaw = _pick(json, const [
      'TASKSID',   // old
      'TASK ID',   // ✅ your API response (space)
      'TASK_ID',   // sometimes backend uses underscore
      'TASKID',    // variant
    ]);

    return CreateSampleTaskInfo(
      assignedTo: _asString(_pick(json, const ['Assigned_To', 'ASSIGNED_TO'])),
      tasksid: _asInt(taskIdRaw),

      testName: _asString(_pick(json, const ['Test_Name', 'TEST_NAME'])),
      taskDept: _asString(_pick(json, const ['TASK_DEPT'])),
      parentTaskName: _asString(_pick(json, const ['PARENT_TASK_NAME'])),

      org: _asString(_pick(json, const ['Org', 'ORG'])),
      sampleNo: _asString(_pick(json, const ['SAMPLE_NO'])),

      qcMinValue: _asString(_pick(json, const ['QC_MIN_VALUE'])),
      qcMaxValue: _asString(_pick(json, const ['QC_MAX_VALUE'])),

      taskStartDate: _asString(_pick(json, const ['TASK_START_DATE'])),
      taskCreactionDate: _asString(_pick(json, const ['TASK_CREACTION_DATE'])),
      taskCompletionDate: _asString(_pick(json, const ['TASK_COMPLETION_DATE'])),

      taskStatus: _asString(_pick(json, const ['TASK_STATUS'])),
      type: _asString(_pick(json, const ['Type', 'TYPE'])),
    );
  }
}
