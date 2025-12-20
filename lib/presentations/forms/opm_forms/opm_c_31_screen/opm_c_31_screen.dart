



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

// enum TaskStatusType {
//   pending("Pending"),
//   // start("Start"),
//   completed("Completed");
//
//   const TaskStatusType(this.value);
//   final String value;
//
//   @override
//   String toString() => value;
// }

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
  // List<CreateSampleTaskInfo> dummyTaskList = [
  //   CreateSampleTaskInfo(
  //     assignedTo: "Mr. QA User",
  //     tasksid: 1001,
  //     testName: "Total fat",
  //     taskDept: "QC",
  //     parentTaskName: "Dummy Product - QA Inspection",
  //     org: "PE9",
  //     sampleNo: "D-67",
  //     qcMinValue: "1",
  //     qcMaxValue: "2",
  //     taskStartDate: "2025-12-18T00:00:00Z",
  //     taskCreactionDate: "2025-12-18T00:00:00Z",
  //     taskCompletionDate: "2025-12-25T00:00:00Z",
  //     taskStatus: "Pending",
  //     type: "I", // I=Text, R=Range, L=YesNo
  //   ),
  //   CreateSampleTaskInfo(
  //     assignedTo: "Mr. QA User",
  //     tasksid: 1002,
  //     testName: "Moisture",
  //     taskDept: "QC",
  //     parentTaskName: "Dummy Product - QA Inspection",
  //     org: "PE9",
  //     sampleNo: "D-67",
  //     qcMinValue: "-10",
  //     qcMaxValue: "10",
  //     taskStartDate: "2025-12-18T00:00:00Z",
  //     taskCreactionDate: "2025-12-18T00:00:00Z",
  //     taskCompletionDate: "2025-12-25T00:00:00Z",
  //     taskStatus: "Pending",
  //     type: "R", // Range
  //   ),
  //   CreateSampleTaskInfo(
  //     assignedTo: "Mr. QA User",
  //     tasksid: 1003,
  //     testName: "Visual OK?",
  //     taskDept: "QC",
  //     parentTaskName: "Dummy Product - QA Inspection",
  //     org: "PE9",
  //     sampleNo: "D-67",
  //     qcMinValue: null,
  //     qcMaxValue: null,
  //     taskStartDate: "2025-12-18T00:00:00Z",
  //     taskCreactionDate: "2025-12-18T00:00:00Z",
  //     taskCompletionDate: "2025-12-25T00:00:00Z",
  //     taskStatus: "Pending",
  //     type: "L", // Yes/No
  //   ),
  // ];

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

    final List<CreateSampleTaskInfo> baseList = _apiTaskList;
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
                    data: data, // ✅ CreateSampleTaskInfo
                    index: index,
                    taskStatusTypeCubit: taskStatusTypeCubits.putIfAbsent(
                      data.tasksid ?? index,
                          () => VariableStateHandlerCubit<TaskStatusType>(),
                    ),

                    // ✅ Dummy আর নেই
                    isDummy: false,
                    onDummyDismiss: null,

                    // ✅ Real remove (after successful save)
                    onRealDismiss: () => setState(() {
                      _apiTaskList.removeWhere((e) => e.tasksid == data.tasksid);
                    }),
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









