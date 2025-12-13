

import 'dart:convert';

// ✅ IMPORTANT: তোমার existing TaskInfo ই use করবো
import 'package:pran_rfl_erp/app_data/models/task_info_response.dart';

enum TestInputType {
  yesNo("yes_no"),
  entry("entry"),
  range("range");

  const TestInputType(this.apiValue);
  final String apiValue;
}

TestInputType parseInputType(dynamic v) {
  final s = (v ?? "").toString().trim().toLowerCase();
  if (s == "yes_no" || s == "yes/no" || s == "bool" || s == "boolean") {
    return TestInputType.yesNo;
  }
  if (s == "range" || s == "minmax" || s == "min_max") {
    return TestInputType.range;
  }
  return TestInputType.entry;
}

double? _toDouble(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}

class TaskTestItem {
  final String? testName;
  final TestInputType inputType;
  final double? minValue;
  final double? maxValue;

  // optional user values
  final bool? valueYesNo;
  final String? valueEntry;
  final double? valueRange;

  TaskTestItem({
    this.testName,
    required this.inputType,
    this.minValue,
    this.maxValue,
    this.valueYesNo,
    this.valueEntry,
    this.valueRange,
  });

  /// ✅ ADD THIS (FIX)
  TaskTestItem copyWith({
    String? testName,
    TestInputType? inputType,
    double? minValue,
    double? maxValue,
    bool? valueYesNo,
    String? valueEntry,
    double? valueRange,
  }) {
    return TaskTestItem(
      testName: testName ?? this.testName,
      inputType: inputType ?? this.inputType,
      minValue: minValue ?? this.minValue,
      maxValue: maxValue ?? this.maxValue,
      valueYesNo: valueYesNo ?? this.valueYesNo,
      valueEntry: valueEntry ?? this.valueEntry,
      valueRange: valueRange ?? this.valueRange,
    );
  }

  factory TaskTestItem.fromMap(Map<String, dynamic> json) => TaskTestItem(
    testName: json["TEST_NAME"] ?? json["testName"],
    inputType: parseInputType(json["TEST_INPUT_TYPE"] ?? json["inputType"]),
    minValue: _toDouble(json["MIN_VALUE"] ?? json["minValue"]),
    maxValue: _toDouble(json["MAX_VALUE"] ?? json["maxValue"]),
    valueYesNo: json["VALUE_YESNO"] ?? json["valueYesNo"],
    valueEntry: json["VALUE_ENTRY"] ?? json["valueEntry"],
    valueRange: _toDouble(json["VALUE_RANGE"] ?? json["valueRange"]),
  );

  Map<String, dynamic> toMap() => {
    "TEST_NAME": testName,
    "TEST_INPUT_TYPE": inputType.apiValue,
    "MIN_VALUE": minValue,
    "MAX_VALUE": maxValue,
    "VALUE_YESNO": valueYesNo,
    "VALUE_ENTRY": valueEntry,
    "VALUE_RANGE": valueRange,
  };
}

/// ✅ This extends your existing TaskInfo (from task_info_response.dart)
class TestTaskInfo extends TaskInfo {
  final List<TaskTestItem> testList;

  TestTaskInfo({
    super.assignedTo,
    super.tasksid,
    super.taskName,
    super.taskDept,
    super.parentTaskName,
    super.jobOrderNo,
    super.taskStartDate,
    super.taskCreactionDate,
    super.taskCompletionDate,
    super.taskStatus,
    super.projectName,
    super.refNo,
    required this.testList,
  });

  factory TestTaskInfo.fromMap(Map<String, dynamic> jsonMap) {
    final base = TaskInfo.fromMap(jsonMap);

    final raw = jsonMap["TEST_LIST"] ?? jsonMap["testList"] ?? jsonMap["tests"];
    List<TaskTestItem> tests = [];

    if (raw is List) {
      tests = raw
          .whereType<Map>()
          .map((e) => TaskTestItem.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    } else if (raw is String && raw.trim().isNotEmpty) {
      try {
        final decoded = json.decode(raw);
        if (decoded is List) {
          tests = decoded
              .whereType<Map>()
              .map((e) => TaskTestItem.fromMap(Map<String, dynamic>.from(e)))
              .toList();
        }
      } catch (_) {}
    }

    return TestTaskInfo(
      assignedTo: base.assignedTo,
      tasksid: base.tasksid,
      taskName: base.taskName,
      taskDept: base.taskDept,
      parentTaskName: base.parentTaskName,
      jobOrderNo: base.jobOrderNo,
      taskStartDate: base.taskStartDate,
      taskCreactionDate: base.taskCreactionDate,
      taskCompletionDate: base.taskCompletionDate,
      taskStatus: base.taskStatus,
      projectName: base.projectName,
      refNo: base.refNo,
      testList: tests,
    );
  }

  Map<String, dynamic> toMapWithTests() {
    final base = super.toMap();
    base["TEST_LIST"] = testList.map((e) => e.toMap()).toList();
    return base;
  }
}
