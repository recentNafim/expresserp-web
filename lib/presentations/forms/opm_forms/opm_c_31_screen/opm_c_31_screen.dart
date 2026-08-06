//
//
//
//
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:http/http.dart' as http;
// import 'package:mobile_scanner/mobile_scanner.dart';
//
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';
//
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_24_screen/bloc/test_list_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/bloc/task_save_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/widgets/exAuto_task_save_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/widgets/task_widget_quality.dart';
//
// import '../../../../global_blocs/cubit/variable_state_handler_cubit.dart';
// import '../../../../app_data/models/create_sample_response.dart';
//
// // enum TaskStatusType {
// //   pending("Pending"),
// //   // start("Start"),
// //   completed("Completed");
// //
// //   const TaskStatusType(this.value);
// //   final String value;
// //
// //   @override
// //   String toString() => value;
// // }
//
// class OpmC31Screen extends StatelessWidget {
//   const OpmC31Screen({super.key, required this.fromName});
//   static const String routeName = "OPM-C-31-SCREEN";
//   static const String routePath = "/OPM-C-31-SCREEN";
//
//   final String fromName;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (context) => ItemQrCubit()),
//         BlocProvider(create: (context) => TestListBloc(getService())), // রাখতে পারো
//         BlocProvider(create: (context) => TaskSaveBloc(getService())),
//         BlocProvider(create: (context) => ExAutoTaskSaveBloc(getService())),
//       ],
//       child: OpmC31ScreenBody(fromName: fromName),
//     );
//   }
// }
//
// class OpmC31ScreenBody extends StatefulWidget {
//   const OpmC31ScreenBody({super.key, required this.fromName});
//   final String fromName;
//
//   @override
//   State<OpmC31ScreenBody> createState() => _OpmC31ScreenBodyState();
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
// class _OpmC31ScreenBodyState extends State<OpmC31ScreenBody> {
//   late UserInfoModel loggedUser;
//   MobileScannerController? controller = MobileScannerController();
//
//   // ====== API state ======
//   bool _loadingCreateSample = false;
//   String? _createSampleError;
//
//   /// ✅ এখন TaskInfo না, CreateSampleTaskInfo list
//   List<CreateSampleTaskInfo> _apiTaskList = [];
//
//   // ====== UI state ======
//   String _taskSearchQuery = "";
//
//   late TextEditingController _SampleNoController;
//   late FocusNode _SampleNoFocusNode;
//
//   final List<SampleSearchInfo> _sampleList = [];
//   final Map<int, VariableStateHandlerCubit<TaskStatusType>> taskStatusTypeCubits = {};
//
//   /// ✅ Dummy fallback (same model)
//
//
//   void _removeAndRefresh(CreateSampleTaskInfo data) {
//     final id = data.tasksid;
//     debugPrint("🧹 onRealDismiss called for taskId=$id");
//
//     if (id != null) {
//       setState(() {
//         _apiTaskList.removeWhere((e) => e.tasksid == id);
//       });
//
//       final cubit = taskStatusTypeCubits.remove(id);
//       cubit?.close();
//     }
//
//     // ✅ always refresh from server (won't drop even if loading)
//     loadTasksFromCreateSampleApi(forceRefresh: true);
//   }
//
//
//
//
//
//
//
//
//   @override
//   void initState() {
//     super.initState();
//
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//
//     // ⚠️ আগের TestListBloc().add(GetTestList()) বাদ রাখো (EOF 400 issue)
//     // context.read<TestListBloc>().add(GetTestList());
//
//     _SampleNoController = TextEditingController();
//     _SampleNoFocusNode = FocusNode();
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       loadTasksFromCreateSampleApi();
//     });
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
//   void _applyTaskSearch() {
//     setState(() {
//       _taskSearchQuery = _SampleNoController.text.trim();
//     });
//     FocusScope.of(context).unfocus();
//   }
//
//   List<CreateSampleTaskInfo> _filterTasks(List<CreateSampleTaskInfo> list) {
//     final q = _taskSearchQuery.trim().toLowerCase();
//     if (q.isEmpty) return list;
//
//     bool contains(String? s) => (s ?? "").toLowerCase().contains(q);
//
//     return list.where((t) {
//       return contains(t.testName) ||
//           contains(t.parentTaskName) ||
//           contains(t.taskDept) ||
//           contains(t.sampleNo) ||
//           contains(t.assignedTo) ||
//           contains(t.taskStatus) ||
//           contains(t.org) ||
//           contains("${t.tasksid ?? ""}");
//     }).toList();
//   }
//
//
//
//
//
//
//   // Future<void> loadTasksFromCreateSampleApi() async {
//   //   setState(() {
//   //     _loadingCreateSample = true;
//   //     _createSampleError = null;
//   //   });
//   //
//   //   try {
//   //     final userId = loggedUser.userId;
//   //     if (userId == null) throw Exception("loggedUser.userId is null");
//   //
//   //     final uri = Uri.parse('https://ego.rflgroupbd.com:8077/ords/rpro/QC/create_sample')
//   //         .replace(queryParameters: {
//   //       'userid': userId.toString(),
//   //     });
//   //
//   //     final res = await http
//   //         .put(
//   //       uri,
//   //       headers: {
//   //         'Accept': 'application/json',
//   //         'Content-Type': 'application/json',
//   //       },
//   //       body: jsonEncode({}), // ✅ IMPORTANT: empty JSON body (EOF 400 fix)
//   //     )
//   //         .timeout(const Duration(seconds: 25));
//   //
//   //     if (res.statusCode != 200) {
//   //       debugPrint('***********************HTTP ${res.statusCode}: ${res.body}*******************');
//   //       throw Exception('HTTP ${res.statusCode}: ${res.body}');
//   //     }
//   //
//   //     final parsed = CreateSampleResponse.fromRawJson(res.body);
//   //
//   //     // ✅ raw list as-is
//   //     final tasks = parsed.taskInfo;
//   //
//   //     // ✅ sampleList fill
//   //     _sampleList.clear();
//   //     final seen = <String>{};
//   //     for (final t in tasks) {
//   //       final key = '${t.org}|${t.sampleNo}';
//   //       if (!seen.contains(key) && (t.org != null && t.sampleNo != null)) {
//   //         seen.add(key);
//   //         _sampleList.add(SampleSearchInfo(
//   //           organization: t.org!,
//   //           sampleNo: t.sampleNo!,
//   //         ));
//   //       }
//   //     }
//   //
//   //     setState(() {
//   //       _apiTaskList = tasks;
//   //     });
//   //   } catch (e) {
//   //     setState(() => _createSampleError = e.toString());
//   //   } finally {
//   //     if (mounted) setState(() => _loadingCreateSample = false);
//   //   }
//   // }
//
//
//
//
//
//
//
//   bool _pendingRefresh = false;
//
//
//   Future<void> loadTasksFromCreateSampleApi({bool forceRefresh = false}) async {
//     // ✅ If already loading, queue a refresh instead of dropping the call
//     if (_loadingCreateSample) {
//       _pendingRefresh = true;
//       debugPrint("🔁 Refresh queued (already loading)");
//       return;
//     }
//
//     if (mounted) {
//       setState(() {
//         _loadingCreateSample = true;
//         _createSampleError = null;
//       });
//     }
//
//     try {
//       final userId = loggedUser.userId;
//       if (userId == null) throw Exception("loggedUser.userId is null");
//
//       final uri = Uri.parse(
//         'https://ego.rflgroupbd.com:8077/ords/rpro/QC/create_sample',
//       ).replace(queryParameters: {
//         'userid': userId.toString(),
//       });
//
//       debugPrint("📡 create_sample URL => $uri");
//
//       final res = await http
//           .put(
//         uri,
//         headers: const {
//           'Accept': 'application/json',
//           'Content-Type': 'application/json',
//         },
//         body: jsonEncode({}), // ✅ empty JSON body (EOF 400 fix)
//       )
//           .timeout(const Duration(seconds: 25));
//
//       debugPrint("📥 create_sample status => ${res.statusCode}");
//       // debugPrint("📥 create_sample body => ${res.body}");
//
//       if (res.statusCode < 200 || res.statusCode >= 300) {
//         throw Exception('HTTP ${res.statusCode}: ${res.body}');
//       }
//
//       final parsed = CreateSampleResponse.fromRawJson(res.body);
//
//       // ✅ raw list
//       final List<CreateSampleTaskInfo> tasks = List<CreateSampleTaskInfo>.from(parsed.taskInfo);
//
//       // ✅ (Optional) যদি Completed টাস্ক আবার দেখাতে না চাও, এই লাইন অন করো:
//       // final tasks = parsed.taskInfo.where((t) => (t.taskStatus ?? '').toLowerCase() != 'completed').toList();
//
//       // ✅ sampleList fill (unique)
//       _sampleList.clear();
//       final seen = <String>{};
//       for (final t in tasks) {
//         final org = t.org;
//         final sampleNo = t.sampleNo;
//         if (org == null || sampleNo == null) continue;
//
//         final key = '$org|$sampleNo';
//         if (seen.add(key)) {
//           _sampleList.add(SampleSearchInfo(organization: org, sampleNo: sampleNo));
//         }
//       }
//
//       // ✅ cleanup cubits that no longer exist
//       final newIds = tasks.map((e) => e.tasksid).whereType<int>().toSet();
//       final oldKeys = taskStatusTypeCubits.keys.toList();
//       for (final k in oldKeys) {
//         if (!newIds.contains(k)) {
//           final cubit = taskStatusTypeCubits.remove(k);
//           cubit?.close();
//         }
//       }
//
//       if (!mounted) return;
//
//       setState(() {
//         _apiTaskList = tasks;
//       });
//     } catch (e) {
//       if (!mounted) return;
//       setState(() => _createSampleError = e.toString());
//     } finally {
//       if (!mounted) return;
//
//       setState(() => _loadingCreateSample = false);
//
//       // ✅ run queued refresh (if any)
//       if (_pendingRefresh || forceRefresh) {
//         _pendingRefresh = false;
//         debugPrint("✅ Running queued/forced refresh...");
//         Future.microtask(() => loadTasksFromCreateSampleApi(forceRefresh: false));
//       }
//     }
//   }
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//
//   @override
//   Widget build(BuildContext context) {
//     final bool useApiData = _apiTaskList.isNotEmpty;
//
//     final List<CreateSampleTaskInfo> baseList = _apiTaskList;
//     final List<CreateSampleTaskInfo> listToShow = _filterTasks(baseList);
//
//     return Scaffold(
//       resizeToAvoidBottomInset: false,
//       appBar: CommonAppBar(appBartitle: widget.fromName),
//       body: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 15),
//         margin: const EdgeInsets.fromLTRB(0, 8, 0, 50),
//         child: Column(
//           children: [
//             const SizedBox(height: 10),
//
//             TextField(
//               controller: _SampleNoController,
//               focusNode: _SampleNoFocusNode,
//               textInputAction: TextInputAction.search,
//               onSubmitted: (_) => _applyTaskSearch(),
//               decoration: InputDecoration(
//                 hintText: "Search tasks (sample/job/task)...",
//                 isDense: true,
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 suffixIcon: IconButton(
//                   icon: const Icon(Icons.search),
//                   onPressed: _applyTaskSearch,
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 10),
//
//             if (_loadingCreateSample) const LinearProgressIndicator(),
//             if (_createSampleError != null) ...[
//               const SizedBox(height: 8),
//               Text(
//                 _createSampleError!,
//                 style: const TextStyle(color: Colors.red),
//                 maxLines: 2,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ],
//
//             const SizedBox(height: 10),
//
//             Expanded(
//               child: _loadingCreateSample
//                   ? const Center(child: CircularProgressIndicator())
//                   : (listToShow.isEmpty
//                   ? const Center(child: Text("No tasks found"))
//                   : ListView.separated(
//                 itemBuilder: (context, index) {
//                   final data = listToShow[index];
//
//                   return TaskWidgetQualityManager(
//                     data: listToShow[index],
//                     index: index,
//                     taskStatusTypeCubit: taskStatusTypeCubits.putIfAbsent(
//                       listToShow[index].tasksid ?? index,
//                           () => VariableStateHandlerCubit<TaskStatusType>(),
//                     ),
//                     onDismissed: () {
//                       setState(() {
//                         listToShow.removeAt(index); // বা তোমার main source list থেকে remove
//                       });
//                     },
//                   );
//
//
//                 },
//                 separatorBuilder: (_, __) => const SizedBox(height: 10),
//                 itemCount: listToShow.length,
//               )),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
//























import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';


import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_24_screen/bloc/test_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/bloc/task_save_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/widgets/exAuto_task_save_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_31_screen/widgets/task_widget_quality.dart';

import '../../../../config/app_config.dart';
import '../../../../global_blocs/cubit/item_qr_cubit.dart';
import '../../../../global_blocs/cubit/variable_state_handler_cubit.dart';
import '../../../../app_data/models/create_sample_response.dart';

// ✅ AppConfig import (path ঠিক করো)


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

  /// ✅ CreateSampleTaskInfo list
  List<CreateSampleTaskInfo> _apiTaskList = [];

  // ====== UI state ======
  String _taskSearchQuery = "";

  late TextEditingController _SampleNoController;
  late FocusNode _SampleNoFocusNode;

  final List<SampleSearchInfo> _sampleList = [];
  final Map<int, VariableStateHandlerCubit<TaskStatusType>> taskStatusTypeCubits = {};

  // =========================
  // ✅ baseUrl from AppConfig
  // =========================
  late final AppConfig _config;
  late final String _baseUrl;

  Uri _u(String path, {Map<String, dynamic>? query}) {
    final safePath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse("$_baseUrl$safePath");
    if (query == null) return uri;

    return uri.replace(
      queryParameters: query.map((k, v) => MapEntry(k, v.toString())),
    );
  }

  void _assertJsonNotHtml(String body) {
    final s = body.trim().toLowerCase();
    if (s.startsWith('<!doctype') || s.startsWith('<html') || s.contains('<html')) {
      throw const FormatException("Server returned HTML instead of JSON");
    }
  }

  void _removeAndRefresh(CreateSampleTaskInfo data) {
    final id = data.tasksid;
    debugPrint("🧹 onRealDismiss called for taskId=$id");

    if (id != null) {
      setState(() {
        _apiTaskList.removeWhere((e) => e.tasksid == id);
      });

      final cubit = taskStatusTypeCubits.remove(id);
      cubit?.close();
    }

    // ✅ always refresh from server
    loadTasksFromCreateSampleApi(forceRefresh: true);
  }

  @override
  void initState() {
    super.initState();

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    _SampleNoController = TextEditingController();
    _SampleNoFocusNode = FocusNode();

    // ✅ get AppConfig from DI (fallback RFL)
    try {
      _config = getService<AppConfig>();
    } catch (e) {
      debugPrint("⚠️ AppConfig DI missing, fallback RFL. Error: $e");
      _config = AppConfigImplRfl.instance;
    }
    _baseUrl = _config.baseUrl.replaceAll(RegExp(r'/$'), '');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadTasksFromCreateSampleApi();
    });
  }

  @override
  void dispose() {
    controller?.dispose();
    _SampleNoController.dispose();
    _SampleNoFocusNode.dispose();

    // ✅ close cubits
    for (final c in taskStatusTypeCubits.values) {
      c.close();
    }
    taskStatusTypeCubits.clear();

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

  bool _pendingRefresh = false;

  Future<void> loadTasksFromCreateSampleApi({bool forceRefresh = false}) async {
    // ✅ If already loading, queue a refresh
    if (_loadingCreateSample) {
      _pendingRefresh = true;
      debugPrint("🔁 Refresh queued (already loading)");
      return;
    }

    if (mounted) {
      setState(() {
        _loadingCreateSample = true;
        _createSampleError = null;
      });
    }

    try {
      final userId = loggedUser.userId;
      if (userId == null) throw Exception("loggedUser.userId is null");

      final uri = _u(
        '/ords/rpro/QC/create_sample',
        query: {'userid': userId.toString()},
      );

      debugPrint("📡 create_sample URL => $uri");

      final res = await http
          .put(
        uri,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({}), // ✅ empty JSON body (EOF 400 fix)
      )
          .timeout(const Duration(seconds: 25));

      debugPrint("📥 create_sample status => ${res.statusCode}");

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw Exception('HTTP ${res.statusCode}: ${res.body}');
      }

      _assertJsonNotHtml(res.body);

      final parsed = CreateSampleResponse.fromRawJson(res.body);

      // ✅ raw list
      final List<CreateSampleTaskInfo> tasks =
      List<CreateSampleTaskInfo>.from(parsed.taskInfo);

      // ✅ sampleList fill (unique)
      _sampleList.clear();
      final seen = <String>{};
      for (final t in tasks) {
        final org = t.org;
        final sampleNo = t.sampleNo;
        if (org == null || sampleNo == null) continue;

        final key = '$org|$sampleNo';
        if (seen.add(key)) {
          _sampleList.add(SampleSearchInfo(organization: org, sampleNo: sampleNo));
        }
      }

      // ✅ cleanup cubits that no longer exist
      final newIds = tasks.map((e) => e.tasksid).whereType<int>().toSet();
      final oldKeys = taskStatusTypeCubits.keys.toList();
      for (final k in oldKeys) {
        if (!newIds.contains(k)) {
          final cubit = taskStatusTypeCubits.remove(k);
          cubit?.close();
        }
      }

      if (!mounted) return;

      setState(() {
        _apiTaskList = tasks;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _createSampleError = e.toString());
    } finally {
      if (!mounted) return;

      setState(() => _loadingCreateSample = false);

      // ✅ run queued refresh (if any)
      if (_pendingRefresh || forceRefresh) {
        _pendingRefresh = false;
        debugPrint("✅ Running queued/forced refresh...");
        Future.microtask(() => loadTasksFromCreateSampleApi(forceRefresh: false));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<CreateSampleTaskInfo> listToShow = _filterTasks(_apiTaskList);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppBar(appBartitle: 'opm31'+widget.fromName),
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
                    data: data,
                    index: index,
                    taskStatusTypeCubit: taskStatusTypeCubits.putIfAbsent(
                      data.tasksid ?? (1000000 + index),
                          () => VariableStateHandlerCubit<TaskStatusType>(),
                    ),
                    onDismissed: () {
                      // ✅ derived list থেকে remove না, main list remove + refresh
                      _removeAndRefresh(data);
                    },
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
