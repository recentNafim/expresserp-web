// import 'dart:convert';
//
// class TaskInfoResponse {
//   final int? statusCode;
//   final String? message;
//   final List<TaskInfo>? taskInfo;
//
//   TaskInfoResponse({
//     this.statusCode,
//     this.message,
//     this.taskInfo,
//   });
//
//   TaskInfoResponse copyWith({
//     int? statusCode,
//     String? message,
//     List<TaskInfo>? taskInfo,
//   }) =>
//       TaskInfoResponse(
//         statusCode: statusCode ?? this.statusCode,
//         message: message ?? this.message,
//         taskInfo: taskInfo ?? this.taskInfo,
//       );
//
//   factory TaskInfoResponse.fromJson(String str) =>
//       TaskInfoResponse.fromMap(json.decode(str));
//
//   String toJson() => json.encode(toMap());
//
//   factory TaskInfoResponse.fromMap(Map<String, dynamic> json) =>
//       TaskInfoResponse(
//         statusCode: json["status_code"],
//         message: json["message"],
//         taskInfo: json["task_info"] == null
//             ? []
//             : List<TaskInfo>.from(
//                 json["task_info"]!.map((x) => TaskInfo.fromMap(x))),
//       );
//
//   Map<String, dynamic> toMap() => {
//         "status_code": statusCode,
//         "message": message,
//         "task_info": taskInfo == null
//             ? []
//             : List<dynamic>.from(taskInfo!.map((x) => x.toMap())),
//       };
// }
//
//
//
//
//
// class TaskInfo {
//   final String? assignedTo;
//   final int? tasksid;
//   final String? taskName;
//   final String? taskDept;
//   final String? parentTaskName;
//   final String? jobOrderNo;
//   final String? taskStartDate;
//   final String? taskCreactionDate;
//   final String? taskCompletionDate;
//   final String? taskStatus;
//   final String? projectName;
//   final int? refNo;
//
//   TaskInfo({
//     this.assignedTo,
//     this.tasksid,
//     this.taskName,
//     this.taskDept,
//     this.parentTaskName,
//     this.jobOrderNo,
//     this.taskStartDate,
//     this.taskCreactionDate,
//     this.taskCompletionDate,
//     this.taskStatus,
//     this.projectName,
//     this.refNo,
//   });
//
//   TaskInfo copyWith({
//     String? assignedTo,
//     int? tasksid,
//     String? taskName,
//     String? taskDept,
//     String? parentTaskName,
//     String? jobOrderNo,
//     String? taskStartDate,
//     String? taskCreactionDate,
//     String? taskCompletionDate,
//     String? taskStatus,
//     String? projectName,
//     int? refNo,
//   }) =>
//       TaskInfo(
//         assignedTo: assignedTo ?? this.assignedTo,
//         tasksid: tasksid ?? this.tasksid,
//         taskName: taskName ?? this.taskName,
//         taskDept: taskDept ?? this.taskDept,
//         parentTaskName: parentTaskName ?? this.parentTaskName,
//         jobOrderNo: jobOrderNo ?? this.jobOrderNo,
//         taskStartDate: taskStartDate ?? this.taskStartDate,
//         taskCreactionDate: taskCreactionDate ?? this.taskCreactionDate,
//         taskCompletionDate: taskCompletionDate ?? this.taskCompletionDate,
//         taskStatus: taskStatus ?? this.taskStatus,
//         projectName: projectName ?? this.projectName,
//         refNo: refNo ?? this.refNo,
//       );
//
//   factory TaskInfo.fromJson(String str) => TaskInfo.fromMap(json.decode(str));
//
//   String toJson() => json.encode(toMap());
//
//   factory TaskInfo.fromMap(Map<String, dynamic> json) => TaskInfo(
//         assignedTo: json["Assigned_To"],
//         tasksid: json["TASKSID"],
//         taskName: json["TASK_NAME"],
//         taskDept: json["TASK_DEPT"],
//         parentTaskName: json["PARENT_TASK_NAME"],
//         jobOrderNo: json["JOB_ORDER_NO"],
//         taskStartDate: json["TASK_START_DATE"],
//         taskCreactionDate: json["TASK_CREACTION_DATE"],
//         taskCompletionDate: json["TASK_COMPLETION_DATE"],
//         taskStatus: json["TASK_STATUS"],
//         projectName: json["PROJECT_NAME"],
//         refNo: json["REF_NO"],
//       );
//
//   Map<String, dynamic> toMap() => {
//         "Assigned_To": assignedTo,
//         "TASKSID": tasksid,
//         "TASK_NAME": taskName,
//         "TASK_DEPT": taskDept,
//         "PARENT_TASK_NAME": parentTaskName,
//         "JOB_ORDER_NO": jobOrderNo,
//         "TASK_START_DATE": taskStartDate,
//         "TASK_CREACTION_DATE": taskCreactionDate,
//         "TASK_COMPLETION_DATE": taskCompletionDate,
//         "TASK_STATUS": taskStatus,
//         "PROJECT_NAME": projectName,
//         "REF_NO": refNo,
//       };
//   @override
//   String toString() {
//     return taskName ?? "";
//   }
// }





import 'dart:convert';

class TaskInfoResponse {
  final int? statusCode;
  final String? message;
  final List<TaskInfo> taskInfo;

  const TaskInfoResponse({
    this.statusCode,
    this.message,
    this.taskInfo = const [],
  });

  TaskInfoResponse copyWith({
    int? statusCode,
    String? message,
    List<TaskInfo>? taskInfo,
  }) {
    return TaskInfoResponse(
      statusCode: statusCode ?? this.statusCode,
      message: message ?? this.message,
      taskInfo: taskInfo ?? this.taskInfo,
    );
  }

  factory TaskInfoResponse.fromJson(String str) =>
      TaskInfoResponse.fromMap(json.decode(str) as Map<String, dynamic>);

  String toJson() => json.encode(toMap());

  factory TaskInfoResponse.fromMap(Map<String, dynamic> map) {
    final rawList = map["task_info"];

    return TaskInfoResponse(
      statusCode: _toInt(map["status_code"]),
      message: map["message"]?.toString(),
      taskInfo: rawList is List
          ? rawList
          .whereType<Map>()
          .map((e) => TaskInfo.fromMap(e.cast<String, dynamic>()))
          .toList()
          : const [],
    );
  }

  Map<String, dynamic> toMap() => {
    "status_code": statusCode,
    "message": message,
    "task_info": taskInfo.map((x) => x.toMap()).toList(),
  };

  static int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }
}

class TaskInfo {
  final String? orderType; // ✅ NEW (Order_Type)
  final String? assignedTo;
  final int? tasksid;
  final String? taskName;
  final String? taskDept;
  final String? parentTaskName;

  final String? actualCompletionDate; // ✅ NEW (ACTUAL_COMPLETION_DATE)

  final String? jobOrderNo;
  final String? taskStartDate;
  final String? taskCreactionDate;
  final String? taskCompletionDate;
  final String? taskStatus;
  final String? projectName;

  final int? refNo; // optional (তোমার আগের model এ ছিল)

  const TaskInfo({
    this.orderType,
    this.assignedTo,
    this.tasksid,
    this.taskName,
    this.taskDept,
    this.parentTaskName,
    this.actualCompletionDate,
    this.jobOrderNo,
    this.taskStartDate,
    this.taskCreactionDate,
    this.taskCompletionDate,
    this.taskStatus,
    this.projectName,
    this.refNo,
  });

  TaskInfo copyWith({
    String? orderType,
    String? assignedTo,
    int? tasksid,
    String? taskName,
    String? taskDept,
    String? parentTaskName,
    String? actualCompletionDate,
    String? jobOrderNo,
    String? taskStartDate,
    String? taskCreactionDate,
    String? taskCompletionDate,
    String? taskStatus,
    String? projectName,
    int? refNo,
  }) {
    return TaskInfo(
      orderType: orderType ?? this.orderType,
      assignedTo: assignedTo ?? this.assignedTo,
      tasksid: tasksid ?? this.tasksid,
      taskName: taskName ?? this.taskName,
      taskDept: taskDept ?? this.taskDept,
      parentTaskName: parentTaskName ?? this.parentTaskName,
      actualCompletionDate: actualCompletionDate ?? this.actualCompletionDate,
      jobOrderNo: jobOrderNo ?? this.jobOrderNo,
      taskStartDate: taskStartDate ?? this.taskStartDate,
      taskCreactionDate: taskCreactionDate ?? this.taskCreactionDate,
      taskCompletionDate: taskCompletionDate ?? this.taskCompletionDate,
      taskStatus: taskStatus ?? this.taskStatus,
      projectName: projectName ?? this.projectName,
      refNo: refNo ?? this.refNo,
    );
  }

  factory TaskInfo.fromJson(String str) =>
      TaskInfo.fromMap(json.decode(str) as Map<String, dynamic>);

  String toJson() => json.encode(toMap());

  factory TaskInfo.fromMap(Map<String, dynamic> map) => TaskInfo(
    orderType: map["Order_Type"]?.toString(),
    assignedTo: map["Assigned_To"]?.toString(),
    tasksid: _toInt(map["TASKSID"]),
    taskName: map["TASK_NAME"]?.toString(),
    taskDept: map["TASK_DEPT"]?.toString(),
    parentTaskName: map["PARENT_TASK_NAME"]?.toString(),
    actualCompletionDate: map["ACTUAL_COMPLETION_DATE"]?.toString(),
    jobOrderNo: map["JOB_ORDER_NO"]?.toString(),
    taskStartDate: map["TASK_START_DATE"]?.toString(),
    taskCreactionDate: map["TASK_CREACTION_DATE"]?.toString(),
    taskCompletionDate: map["TASK_COMPLETION_DATE"]?.toString(),
    taskStatus: map["TASK_STATUS"]?.toString(),
    projectName: map["PROJECT_NAME"]?.toString(),
    refNo: _toInt(map["REF_NO"]),
  );

  Map<String, dynamic> toMap() => {
    "Order_Type": orderType,
    "Assigned_To": assignedTo,
    "TASKSID": tasksid,
    "TASK_NAME": taskName,
    "TASK_DEPT": taskDept,
    "PARENT_TASK_NAME": parentTaskName,
    "ACTUAL_COMPLETION_DATE": actualCompletionDate,
    "JOB_ORDER_NO": jobOrderNo,
    "TASK_START_DATE": taskStartDate,
    "TASK_CREACTION_DATE": taskCreactionDate,
    "TASK_COMPLETION_DATE": taskCompletionDate,
    "TASK_STATUS": taskStatus,
    "PROJECT_NAME": projectName,
    "REF_NO": refNo,
  };

  static int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }

  @override
  String toString() => taskName ?? "";
}
