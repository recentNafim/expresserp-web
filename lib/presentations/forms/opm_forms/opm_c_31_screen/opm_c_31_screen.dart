//
//
//
//
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:mobile_scanner/mobile_scanner.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_24_screen/bloc/test_list_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/bloc/task_info_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/bloc/task_save_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/widgets/exAuto_task_save_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/widgets/task_widget_quality.dart';
//
// import '../../../../app_data/models/task_info_response.dart'; // ✅ ONLY TaskInfo source
// import '../../../../app_data/models/test_task_info.dart'; // ✅ TestTaskInfo + TaskTestItem
// import '../../../../common_widgets/custom_dropdown_search.dart';
// import '../../../../global_blocs/cubit/variable_state_handler_cubit.dart';
//  // ✅ shared enum
//
// enum TaskStatusType {
//   pending("Pending"),
//   start("Start"),
//   completed("Completed");
//
//   const TaskStatusType(this.value);
//
//   final String value;
//   @override
//   String toString() {
//     return value;
//   }
// }
//
//
//
//
//
//
// class OpmC31Screen extends StatelessWidget {
//   const OpmC31Screen({super.key, required this.fromName});
//   static const String routeName = "OPM-C-31-SCREEN";
//   static const String routePath = "/OPM-C-31-SCREEN";
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (context) => ItemQrCubit()),
//         BlocProvider(create: (context) => TestListBloc(getService())),
//         BlocProvider(create: (context) => TaskInfoBloc(getService())),
//         BlocProvider(create: (context) => TaskSaveBloc(getService())),
//         BlocProvider(create: (context) => ExAutoTaskSaveBloc(getService())),
//       ],
//       child: OpmC24ScreenBody(fromName: fromName),
//     );
//   }
// }
//
// class OpmC24ScreenBody extends StatefulWidget {
//   const OpmC24ScreenBody({super.key, required this.fromName});
//   final String fromName;
//
//   @override
//   State<OpmC24ScreenBody> createState() => _OpmC24ScreenBodyState();
// }
//
// class SampleSearchInfo {
//   final String organization;
//   final String sampleNo;
//
//   SampleSearchInfo({
//     required this.organization,
//     required this.sampleNo,
//   });
// }
//
// class _OpmC24ScreenBodyState extends State<OpmC24ScreenBody> {
//   late UserInfoModel loggedUser;
//   MobileScannerController? controller = MobileScannerController();
//
//   /// ✅ helper: make sure list always uses TaskInfo type but can carry tests
//   TaskInfo _ensureTestTask(TaskInfo t) {
//     if (t is TestTaskInfo) return t;
//     return TestTaskInfo(
//       assignedTo: t.assignedTo,
//       tasksid: t.tasksid,
//       taskName: t.taskName,
//       taskDept: t.taskDept,
//       parentTaskName: t.parentTaskName,
//       jobOrderNo: t.jobOrderNo,
//       taskStartDate: t.taskStartDate,
//       taskCreactionDate: t.taskCreactionDate,
//       taskCompletionDate: t.taskCompletionDate,
//       taskStatus: t.taskStatus,
//       projectName: t.projectName,
//       refNo: t.refNo,
//       testList: const [],
//     );
//   }
//
//   /// ✅ IMPORTANT: List<TaskInfo> (NOT List<TestTaskInfo>)
//   List<TaskInfo> dummyTaskList = [
//     TestTaskInfo(
//       assignedTo: "Mr. QA User",
//       tasksid: 1001,
//       taskName: "Dummy - Check raw material quality",
//       taskDept: "QA Department",
//       parentTaskName: "Quality Inspection",
//       jobOrderNo: "JO-2025-0001",
//       taskStartDate: "2025-01-01",
//       taskCreactionDate: "2024-12-28",
//       taskCompletionDate: "2025-01-05",
//       taskStatus: "Pending",
//       projectName: "OPM Demo Project",
//       refNo: 1,
//       testList: [
//         TaskTestItem(testName: "Visual OK?", inputType: TestInputType.yesNo),
//         TaskTestItem(testName: "Remarks", inputType: TestInputType.entry),
//         TaskTestItem(
//           testName: "Moisture (%)",
//           inputType: TestInputType.range,
//           minValue: 1,
//           maxValue: 10,
//         ),
//       ],
//     ),
//     TestTaskInfo(
//       assignedTo: "Production Incharge",
//       tasksid: 1002,
//       taskName: "Dummy - Line inspection of Product A",
//       taskDept: "Production",
//       parentTaskName: "Line Inspection",
//       jobOrderNo: "JO-2025-0002",
//       taskStartDate: "2025-01-03",
//       taskCreactionDate: "2024-12-29",
//       taskCompletionDate: "2025-01-06",
//       taskStatus: "Start",
//       projectName: "OPM Demo Project",
//       refNo: 2,
//       testList: [
//         TaskTestItem(testName: "Machine Running?", inputType: TestInputType.yesNo),
//         TaskTestItem(testName: "Line Note", inputType: TestInputType.entry),
//         TaskTestItem(
//           testName: "Output Rate",
//           inputType: TestInputType.range,
//           minValue: 50,
//           maxValue: 200,
//         ),
//       ],
//     ),
//     TestTaskInfo(
//       assignedTo: "Final QA Officer",
//       tasksid: 1003,
//       taskName: "Dummy - Approve final batch",
//       taskDept: "QA Department",
//       parentTaskName: "Final Approval",
//       jobOrderNo: "JO-2025-0003",
//       taskStartDate: "2025-01-04",
//       taskCreactionDate: "2024-12-30",
//       taskCompletionDate: "2025-01-07",
//       taskStatus: "Completed",
//       projectName: "OPM Demo Project",
//       refNo: 3,
//       testList: [
//         TaskTestItem(testName: "Packaging OK?", inputType: TestInputType.yesNo),
//         TaskTestItem(testName: "Final Comment", inputType: TestInputType.entry),
//         TaskTestItem(
//           testName: "Weight (gm)",
//           inputType: TestInputType.range,
//           minValue: 950,
//           maxValue: 1050,
//         ),
//       ],
//     ),
//   ];
//
//   String _taskSearchQuery = "";
//
//   void _applyTaskSearch() {
//     setState(() {
//       _taskSearchQuery = _SampleNoController.text.trim();
//     });
//
//     FocusScope.of(context).unfocus(); // keyboard hide
//   }
//
//
//   String? _selectedOrganization;
//
//   late TextEditingController _SampleNoController;
//   late FocusNode _SampleNoFocusNode;
//
//   final List<SampleSearchInfo> _sampleList = [];
//
//   final Map<int, VariableStateHandlerCubit<TaskStatusType>> taskStatusTypeCubits = {};
//
//   bool get _isCreateButtonEnabled {
//     if (_selectedOrganization == null) return false;
//     if (_SampleNoController.text.trim().isEmpty) return false;
//     return true;
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//     context.read<TestListBloc>().add(GetTestList());
//
//     _SampleNoController = TextEditingController();
//     _SampleNoFocusNode = FocusNode();
//     _SampleNoController.addListener(() => setState(() {}));
//   }
//
//   @override
//   void dispose() {
//     controller?.dispose();
//     _SampleNoController.dispose();
//     _SampleNoFocusNode.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: false,
//       appBar: CommonAppBar(appBartitle: widget.fromName),
//       body: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 15),
//         margin: const EdgeInsets.fromLTRB(0, 8, 0, 50),
//         child: Column(
//           children: [
//             const SizedBox(height: 10),
//             const SizedBox(height: 5),
//
//             TextField(
//               controller: _SampleNoController,
//               focusNode: _SampleNoFocusNode,
//               textInputAction: TextInputAction.search,
//               onSubmitted: (_) => _applyTaskSearch(), // keyboard search press
//               decoration: InputDecoration(
//                 hintText: "Search tasks (sample/job/task)...",
//                 isDense: true,
//                 border: OutlineInputBorder(
//
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 // ✅ suffix search icon (clickable)
//                 suffixIcon: IconButton(
//                   icon: const Icon(Icons.search),
//                   onPressed: _applyTaskSearch, // ✅ icon click => filter apply
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 10),
//
//             Expanded(
//               child: Column(
//                 children: [
//                   if (_sampleList.isNotEmpty) ...[
//                     SizedBox(
//                       height: 120,
//                       child: ListView.separated(
//                         padding: const EdgeInsets.only(top: 4),
//                         itemCount: _sampleList.length,
//                         separatorBuilder: (_, __) => const SizedBox(height: 8),
//                         itemBuilder: (context, index) {
//                           final sample = _sampleList[index];
//                           return Container(
//                             padding: const EdgeInsets.all(8),
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.circular(8),
//                               border: Border.all(color: Colors.grey.shade300),
//                             ),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   "${index + 1}. ${sample.organization}",
//                                   style: textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
//                                 ),
//                                 const SizedBox(height: 2),
//                                 Text("Sample No: ${sample.sampleNo}"),
//                               ],
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                   ],
//
//                   Expanded(
//                     child: BlocBuilder<TaskInfoBloc, TaskInfoState>(
//                       builder: (context, state) {
//                         if (state is TaskInfoLoading) {
//                           return const Center(child: CircularProgressIndicator());
//                         }
//
//                         final bool useRealData =
//                             state is TaskInfoSuccess && state.taskInfoFilterList.isNotEmpty;
//
//                         // ✅ keep everything as List<TaskInfo>
//                         final List<TaskInfo> listToShow = useRealData
//                             ? (state as TaskInfoSuccess)
//                             .taskInfoFilterList
//                             .map<TaskInfo>(_ensureTestTask)
//                             .toList()
//                             : dummyTaskList;
//
//                         return ListView.separated(
//                           itemBuilder: (context, index) {
//                             final data = listToShow[index];
//
//                             return TaskWidgetQualityManager(
//                               data: data, // ✅ TaskInfo from task_info_response.dart
//                               index: index,
//                               taskStatusTypeCubit: taskStatusTypeCubits.putIfAbsent(
//                                 data.tasksid ?? index,
//                                     () => VariableStateHandlerCubit<TaskStatusType>(),
//                               ),
//                               isDummy: !useRealData,
//                               onDummyDismiss: !useRealData
//                                   ? () {
//                                 setState(() => dummyTaskList.removeAt(index));
//                               }
//                                   : null,
//                             );
//                           },
//                           separatorBuilder: (_, __) => const SizedBox(height: 10),
//                           itemCount: listToShow.length,
//                         );
//
//
//
//
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }










import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';

import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_24_screen/bloc/test_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/bloc/task_save_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/widgets/exAuto_task_save_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/widgets/task_widget_quality.dart';

import '../../../../global_blocs/cubit/variable_state_handler_cubit.dart';
import '../../../../app_data/models/create_sample_response.dart';

enum TaskStatusType {
  pending("Pending"),
  start("Start"),
  completed("Completed");

  const TaskStatusType(this.value);
  final String value;

  @override
  String toString() => value;
}

class OpmC31Screen extends StatelessWidget {
  const OpmC31Screen({super.key, required this.fromName});
  static const String routeName = "OPM-C-31-SCREEN";
  static const String routePath = "/OPM-C-31-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ItemQrCubit()),
        BlocProvider(create: (context) => TestListBloc(getService())), // রাখতে পারো
        BlocProvider(create: (context) => TaskSaveBloc(getService())),
        BlocProvider(create: (context) => ExAutoTaskSaveBloc(getService())),
      ],
      child: OpmC31ScreenBody(fromName: fromName),
    );
  }
}

class OpmC31ScreenBody extends StatefulWidget {
  const OpmC31ScreenBody({super.key, required this.fromName});
  final String fromName;

  @override
  State<OpmC31ScreenBody> createState() => _OpmC31ScreenBodyState();
}

class SampleSearchInfo {
  final String organization;
  final String sampleNo;

  SampleSearchInfo({
    required this.organization,
    required this.sampleNo,
  });
}

class _OpmC31ScreenBodyState extends State<OpmC31ScreenBody> {
  late UserInfoModel loggedUser;
  MobileScannerController? controller = MobileScannerController();

  // ====== API state ======
  bool _loadingCreateSample = false;
  String? _createSampleError;

  /// ✅ এখন TaskInfo না, CreateSampleTaskInfo list
  List<CreateSampleTaskInfo> _apiTaskList = [];

  // ====== UI state ======
  String _taskSearchQuery = "";

  late TextEditingController _SampleNoController;
  late FocusNode _SampleNoFocusNode;

  final List<SampleSearchInfo> _sampleList = [];
  final Map<int, VariableStateHandlerCubit<TaskStatusType>> taskStatusTypeCubits = {};

  /// ✅ Dummy fallback (same model)
  List<CreateSampleTaskInfo> dummyTaskList = [
    CreateSampleTaskInfo(
      assignedTo: "Mr. QA User",
      tasksid: 1001,
      testName: "Total fat",
      taskDept: "QC",
      parentTaskName: "Dummy Product - QA Inspection",
      org: "PE9",
      sampleNo: "D-67",
      qcMinValue: "1",
      qcMaxValue: "2",
      taskStartDate: "2025-12-18T00:00:00Z",
      taskCreactionDate: "2025-12-18T00:00:00Z",
      taskCompletionDate: "2025-12-25T00:00:00Z",
      taskStatus: "Pending",
      type: "I", // I=Text, R=Range, L=YesNo
    ),
    CreateSampleTaskInfo(
      assignedTo: "Mr. QA User",
      tasksid: 1002,
      testName: "Moisture",
      taskDept: "QC",
      parentTaskName: "Dummy Product - QA Inspection",
      org: "PE9",
      sampleNo: "D-67",
      qcMinValue: "-10",
      qcMaxValue: "10",
      taskStartDate: "2025-12-18T00:00:00Z",
      taskCreactionDate: "2025-12-18T00:00:00Z",
      taskCompletionDate: "2025-12-25T00:00:00Z",
      taskStatus: "Pending",
      type: "R", // Range
    ),
    CreateSampleTaskInfo(
      assignedTo: "Mr. QA User",
      tasksid: 1003,
      testName: "Visual OK?",
      taskDept: "QC",
      parentTaskName: "Dummy Product - QA Inspection",
      org: "PE9",
      sampleNo: "D-67",
      qcMinValue: null,
      qcMaxValue: null,
      taskStartDate: "2025-12-18T00:00:00Z",
      taskCreactionDate: "2025-12-18T00:00:00Z",
      taskCompletionDate: "2025-12-25T00:00:00Z",
      taskStatus: "Pending",
      type: "L", // Yes/No
    ),
  ];

  @override
  void initState() {
    super.initState();

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    // ⚠️ আগের TestListBloc().add(GetTestList()) বাদ রাখো (EOF 400 issue)
    // context.read<TestListBloc>().add(GetTestList());

    _SampleNoController = TextEditingController();
    _SampleNoFocusNode = FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTasksFromCreateSampleApi();
    });
  }

  @override
  void dispose() {
    controller?.dispose();
    _SampleNoController.dispose();
    _SampleNoFocusNode.dispose();
    super.dispose();
  }

  void _applyTaskSearch() {
    setState(() {
      _taskSearchQuery = _SampleNoController.text.trim();
    });
    FocusScope.of(context).unfocus();
  }

  List<CreateSampleTaskInfo> _filterTasks(List<CreateSampleTaskInfo> list) {
    final q = _taskSearchQuery.trim().toLowerCase();
    if (q.isEmpty) return list;

    bool contains(String? s) => (s ?? "").toLowerCase().contains(q);

    return list.where((t) {
      return contains(t.testName) ||
          contains(t.parentTaskName) ||
          contains(t.taskDept) ||
          contains(t.sampleNo) ||
          contains(t.assignedTo) ||
          contains(t.taskStatus) ||
          contains(t.org) ||
          contains("${t.tasksid ?? ""}");
    }).toList();
  }

  Future<void> _loadTasksFromCreateSampleApi() async {
    setState(() {
      _loadingCreateSample = true;
      _createSampleError = null;
    });

    try {
      final userId = loggedUser.userId;
      if (userId == null) throw Exception("loggedUser.userId is null");

      final uri = Uri.parse('https://ego.rflgroupbd.com:8077/ords/rpro/QC/create_sample')
          .replace(queryParameters: {
        'userid': userId.toString(),
      });

      final res = await http
          .put(
        uri,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({}), // ✅ IMPORTANT: empty JSON body (EOF 400 fix)
      )
          .timeout(const Duration(seconds: 25));

      if (res.statusCode != 200) {
        debugPrint('***********************HTTP ${res.statusCode}: ${res.body}*******************');
        throw Exception('HTTP ${res.statusCode}: ${res.body}');
      }

      final parsed = CreateSampleResponse.fromRawJson(res.body);

      // ✅ raw list as-is
      final tasks = parsed.taskInfo;

      // ✅ sampleList fill
      _sampleList.clear();
      final seen = <String>{};
      for (final t in tasks) {
        final key = '${t.org}|${t.sampleNo}';
        if (!seen.contains(key) && (t.org != null && t.sampleNo != null)) {
          seen.add(key);
          _sampleList.add(SampleSearchInfo(
            organization: t.org!,
            sampleNo: t.sampleNo!,
          ));
        }
      }

      setState(() {
        _apiTaskList = tasks;
      });
    } catch (e) {
      setState(() => _createSampleError = e.toString());
    } finally {
      if (mounted) setState(() => _loadingCreateSample = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool useApiData = _apiTaskList.isNotEmpty;

    final List<CreateSampleTaskInfo> baseList = useApiData ? _apiTaskList : dummyTaskList;
    final List<CreateSampleTaskInfo> listToShow = _filterTasks(baseList);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        margin: const EdgeInsets.fromLTRB(0, 8, 0, 50),
        child: Column(
          children: [
            const SizedBox(height: 10),

            TextField(
              controller: _SampleNoController,
              focusNode: _SampleNoFocusNode,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _applyTaskSearch(),
              decoration: InputDecoration(
                hintText: "Search tasks (sample/job/task)...",
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _applyTaskSearch,
                ),
              ),
            ),

            const SizedBox(height: 10),

            if (_loadingCreateSample) const LinearProgressIndicator(),
            if (_createSampleError != null) ...[
              const SizedBox(height: 8),
              Text(
                _createSampleError!,
                style: const TextStyle(color: Colors.red),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],

            const SizedBox(height: 10),

            Expanded(
              child: _loadingCreateSample
                  ? const Center(child: CircularProgressIndicator())
                  : (listToShow.isEmpty
                  ? const Center(child: Text("No tasks found"))
                  : ListView.separated(
                itemBuilder: (context, index) {
                  final data = listToShow[index];

                  return TaskWidgetQualityManager(
                    data: data, // ✅ এখন CreateSampleTaskInfo
                    index: index,
                    taskStatusTypeCubit: taskStatusTypeCubits.putIfAbsent(
                      data.tasksid ?? index,
                          () => VariableStateHandlerCubit<TaskStatusType>(),
                    ),
                    isDummy: !useApiData,

                    // ✅ Dummy remove
                    onDummyDismiss: !useApiData
                        ? () => setState(() {
                      dummyTaskList.removeWhere((e) => e.tasksid == data.tasksid);
                    })
                        : null,

                    // ✅ Real remove (after successful save)
                    onRealDismiss: useApiData
                        ? () => setState(() {
                      _apiTaskList.removeWhere((e) => e.tasksid == data.tasksid);
                    })
                        : null,
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemCount: listToShow.length,
              )),
            ),
          ],
        ),
      ),
    );
  }
}









