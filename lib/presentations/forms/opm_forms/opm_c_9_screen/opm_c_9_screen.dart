//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:pran_rfl_erp/app_data/models/batch_complete_response.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/enums.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_10_screen/opm_c_10_screen.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_9_screen/bloc/batch_comp_list_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_9_screen/widgets/complete_widget.dart';
//
// class OpmC9Screen extends StatelessWidget {
//   const OpmC9Screen({
//     super.key,
//     required this.fromName,
//     this.initialBatchNo,
//   });
//
//   static const String routeName = 'OPM-C-9-SCREEN';
//   static const String routePath = '/opm_c_9_screen';
//
//   final String fromName;
//   final String? initialBatchNo;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(
//           create: (context) => BatchCompListBloc(getService()),
//         ),
//       ],
//       child: OpmC9ScreenBody(
//         fromName: fromName,
//         initialBatchNo: initialBatchNo,
//       ),
//     );
//   }
// }
//
// class OpmC9ScreenBody extends StatefulWidget {
//   const OpmC9ScreenBody({
//     super.key,
//     required this.fromName,
//     this.initialBatchNo,
//   });
//
//   final String fromName;
//   final String? initialBatchNo;
//
//   @override
//   State<OpmC9ScreenBody> createState() => _OpmC9ScreenBodyState();
// }
//
// class _OpmC9ScreenBodyState extends State<OpmC9ScreenBody>
//     with TickerProviderStateMixin {
//   late TabController _tabController;
//   late UserInfoModel loggedUser;
//
//   // Prevent multiple navigation requests for the same successful completion.
//   bool _isOpeningBatchClose = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(initialIndex: 2, length: 3, vsync: this);
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//   }
//
//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }
//
//   // When this screen is popped by the AppBar or Android Back button,
//   // continue popping through earlier pages and return to the root screen.
//   // Assumes the app's root route is the Home page.
//   void _returnHomeOnBack(bool didPop) {
//     if (!didPop) return;
//
//     final navigator = Navigator.of(context);
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (!navigator.mounted) return;
//       navigator.popUntil((route) => route.isFirst);
//     });
//   }
//
//   // Called ONLY from the successful BatchCompActBloc result in CompleteWidget.
//   Future<void> _openBatchCloseAfterComplete(String completedBatchNo) async {
//     if (!mounted || _isOpeningBatchClose) return;
//     _isOpeningBatchClose = true;
//
//     try {
//       await Navigator.of(context).push<void>(
//         MaterialPageRoute<void>(
//           builder: (_) => OpmC10Screen(
//             fromName: 'Batch Close',
//             initialBatchNo: completedBatchNo.trim().isEmpty
//                 ? null
//                 : completedBatchNo.trim(),
//           ),
//         ),
//       );
//     } finally {
//       _isOpeningBatchClose = false;
//       if (mounted) {
//         // Refresh after returning from Batch Close.
//         context.read<BatchCompListBloc>().add(
//           GetBatchCompData(userId: loggedUser.userId),
//         );
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return PopScope<void>(
//       onPopInvokedWithResult: (didPop, result) => _returnHomeOnBack(didPop),
//       child: Scaffold(
//         appBar: CommonAppBar(appBartitle: 'opm9${widget.fromName}'),
//         body: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 15),
//           child: Column(
//             children: [
//               const SizedBox(height: 15),
//               SizedBox(
//                 height: 30,
//                 child: TabBar(
//                   onTap: (value) {
//                     if ([0, 1].contains(value)) {
//                       _tabController.index = 2;
//                     }
//                   },
//                   padding: EdgeInsets.zero,
//                   indicatorPadding: EdgeInsets.zero,
//                   labelPadding: EdgeInsets.zero,
//                   controller: _tabController,
//                   dividerColor: Colors.transparent,
//                   indicatorSize: TabBarIndicatorSize.tab,
//                   indicator: BoxDecoration(
//                     color: appTheme.white,
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(color: appTheme.primary),
//                   ),
//                   tabs: const [
//                     Tab(text: 'Release'),
//                     Tab(text: 'Receive'),
//                     Tab(text: 'Complete'),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 15),
//               Expanded(
//                 child: TabBarView(
//                   controller: _tabController,
//                   physics: const NeverScrollableScrollPhysics(),
//                   children: [
//                     Container(color: appTheme.green),
//                     Container(color: appTheme.primary),
//                     CompleteTab(
//                       initialBatchNo: widget.initialBatchNo,
//                       onBatchCompleted: _openBatchCloseAfterComplete,
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class CompleteTab extends StatefulWidget {
//   const CompleteTab({
//     super.key,
//     this.initialBatchNo,
//     this.onBatchCompleted,
//   });
//
//   final String? initialBatchNo;
//   // Called with the actual Batch No from the successfully completed row.
//   final Future<void> Function(String batchNo)? onBatchCompleted;
//
//   @override
//   State<CompleteTab> createState() => _CompleteTabState();
// }
//
// class _CompleteTabState extends State<CompleteTab> {
//   late UserInfoModel loggedUser;
//
//   final TextEditingController _searchController = TextEditingController();
//   String _searchText = '';
//
//   @override
//   void initState() {
//     super.initState();
//     final String incomingBatchNo = (widget.initialBatchNo ?? '').trim();
//     _searchController.text = incomingBatchNo;
//     _searchText = incomingBatchNo;
//
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//     context.read<BatchCompListBloc>().add(
//       GetBatchCompData(userId: loggedUser.userId),
//     );
//   }
//
//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }
//
//   String _safeText(dynamic value) {
//     return (value ?? '').toString().toLowerCase().trim();
//   }
//
//   List<BatchCompData> _getFilteredList(List<BatchCompData> list) {
//     final query = _searchText.toLowerCase().trim();
//
//     if (query.isEmpty) {
//       return list;
//     }
//
//     return list.where((item) {
//       final itemName = _safeText(item.itemName);
//       final batchNo = _safeText(item.batchNo);
//       final orgCode = _safeText(item.orgCode);
//
//       return itemName.contains(query) ||
//           batchNo.contains(query) ||
//           orgCode.contains(query);
//     }).toList();
//   }
//
//   Widget _buildSearchField() {
//     return TextField(
//       controller: _searchController,
//       onChanged: (value) {
//         setState(() {
//           _searchText = value;
//         });
//       },
//       decoration: InputDecoration(
//         hintText: 'Search by Item Name, Batch No, ORG Code',
//         prefixIcon: const Icon(Icons.search),
//         suffixIcon: _searchText.isNotEmpty
//             ? IconButton(
//           icon: const Icon(Icons.close),
//           onPressed: () {
//             _searchController.clear();
//             setState(() {
//               _searchText = '';
//             });
//           },
//         )
//             : null,
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 12,
//           vertical: 10,
//         ),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//           borderSide: BorderSide(color: appTheme.primary, width: 1.5),
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         const SizedBox(height: 15),
//         _buildSearchField(),
//         const SizedBox(height: 10),
//         Expanded(
//           child: BlocBuilder<BatchCompListBloc, BatchCompListState>(
//             builder: (context, state) {
//               if (state.fetchStatus == RequestStatus.loading) {
//                 return const Center(child: CircularProgressIndicator());
//               }
//
//               if (state.fetchStatus == RequestStatus.success) {
//                 final filteredList = _getFilteredList(state.batchCompData);
//
//                 if (filteredList.isEmpty) {
//                   return const Center(child: Text('No data found'));
//                 }
//
//                 return ListView.separated(
//                   itemBuilder: (context, index) {
//                     final data = filteredList[index];
//                     return CompleteWidget(
//                       data: data,
//                       onCompleted: widget.onBatchCompleted,
//                     );
//                   },
//                   separatorBuilder: (context, index) =>
//                   const SizedBox(height: 10),
//                   itemCount: filteredList.length,
//                 );
//               }
//
//               if (state.fetchStatus == RequestStatus.failure) {
//                 return Center(child: Text(state.error.toString()));
//               }
//
//               return Container();
//             },
//           ),
//         ),
//       ],
//     );
//   }
// }
//



import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pran_rfl_erp/app_data/models/batch_complete_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/enums.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_10_screen/opm_c_10_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_9_screen/bloc/batch_comp_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_9_screen/widgets/complete_widget.dart';

class OpmC9Screen extends StatelessWidget {
  const OpmC9Screen({
    super.key,
    required this.fromName,
    this.initialBatchNo,
  });

  static const String routeName = 'OPM-C-9-SCREEN';
  static const String routePath = '/opm_c_9_screen';

  final String fromName;
  final String? initialBatchNo;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => BatchCompListBloc(getService()),
        ),
      ],
      child: OpmC9ScreenBody(
        fromName: fromName,
        initialBatchNo: initialBatchNo,
      ),
    );
  }
}

class OpmC9ScreenBody extends StatefulWidget {
  const OpmC9ScreenBody({
    super.key,
    required this.fromName,
    this.initialBatchNo,
  });

  final String fromName;
  final String? initialBatchNo;

  @override
  State<OpmC9ScreenBody> createState() => _OpmC9ScreenBodyState();
}

class _OpmC9ScreenBodyState extends State<OpmC9ScreenBody>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late UserInfoModel loggedUser;

  // Prevent multiple navigation requests for the same successful completion.
  bool _isOpeningBatchClose = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(initialIndex: 2, length: 3, vsync: this);
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // When this screen is popped by the AppBar or Android Back button,
  // continue popping through earlier pages and return to the root screen.
  // Assumes the app's root route is the Home page.
  void _returnHomeOnBack(bool didPop) {
    if (!didPop) return;

    final navigator = Navigator.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!navigator.mounted) return;
      navigator.popUntil((route) => route.isFirst);
    });
  }

  // Called ONLY from the successful BatchCompActBloc result in CompleteWidget.
  Future<void> _openBatchCloseAfterComplete(String completedBatchNo) async {
    if (!mounted || _isOpeningBatchClose) return;
    final batchNo = completedBatchNo.trim();
    if (batchNo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completed Batch No is missing.')),
      );
      return;
    }
    _isOpeningBatchClose = true;
    debugPrint('OPM-C-9 -> OPM-C-10 Batch No: $batchNo');

    try {
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => OpmC10Screen(
            fromName: 'Batch Close',
            initialBatchNo: batchNo,
          ),
        ),
      );
    } finally {
      _isOpeningBatchClose = false;
      if (mounted) {
        // Refresh after returning from Batch Close.
        context.read<BatchCompListBloc>().add(
          GetBatchCompData(userId: loggedUser.userId),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      onPopInvokedWithResult: (didPop, result) => _returnHomeOnBack(didPop),
      child: Scaffold(
        appBar: CommonAppBar(appBartitle: 'opm9${widget.fromName}'),
        body: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Column(
            children: [
              const SizedBox(height: 15),
              SizedBox(
                height: 30,
                child: TabBar(
                  onTap: (value) {
                    if ([0, 1].contains(value)) {
                      _tabController.index = 2;
                    }
                  },
                  padding: EdgeInsets.zero,
                  indicatorPadding: EdgeInsets.zero,
                  labelPadding: EdgeInsets.zero,
                  controller: _tabController,
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    color: appTheme.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: appTheme.primary),
                  ),
                  tabs: const [
                    Tab(text: 'Release'),
                    Tab(text: 'Receive'),
                    Tab(text: 'Complete'),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    Container(color: appTheme.green),
                    Container(color: appTheme.primary),
                    CompleteTab(
                      initialBatchNo: widget.initialBatchNo,
                      onBatchCompleted: _openBatchCloseAfterComplete,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CompleteTab extends StatefulWidget {
  const CompleteTab({
    super.key,
    this.initialBatchNo,
    this.onBatchCompleted,
  });

  final String? initialBatchNo;
  // Called with the actual Batch No from the successfully completed row.
  final Future<void> Function(String batchNo)? onBatchCompleted;

  @override
  State<CompleteTab> createState() => _CompleteTabState();
}

class _CompleteTabState extends State<CompleteTab> {
  late UserInfoModel loggedUser;

  final TextEditingController _searchController = TextEditingController();
  String _searchText = '';

  @override
  void initState() {
    super.initState();
    final String incomingBatchNo = (widget.initialBatchNo ?? '').trim();
    _searchController.text = incomingBatchNo;
    _searchText = incomingBatchNo;

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    context.read<BatchCompListBloc>().add(
      GetBatchCompData(userId: loggedUser.userId),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _safeText(dynamic value) {
    return (value ?? '').toString().toLowerCase().trim();
  }

  List<BatchCompData> _getFilteredList(List<BatchCompData> list) {
    final query = _searchText.toLowerCase().trim();

    if (query.isEmpty) {
      return list;
    }

    return list.where((item) {
      final itemName = _safeText(item.itemName);
      final batchNo = _safeText(item.batchNo);
      final orgCode = _safeText(item.orgCode);

      return itemName.contains(query) ||
          batchNo.contains(query) ||
          orgCode.contains(query);
    }).toList();
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _searchText = value;
        });
      },
      decoration: InputDecoration(
        hintText: 'Search by Item Name, Batch No, ORG Code',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchText.isNotEmpty
            ? IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            _searchController.clear();
            setState(() {
              _searchText = '';
            });
          },
        )
            : null,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: appTheme.primary, width: 1.5),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 15),
        _buildSearchField(),
        const SizedBox(height: 10),
        Expanded(
          child: BlocBuilder<BatchCompListBloc, BatchCompListState>(
            builder: (context, state) {
              if (state.fetchStatus == RequestStatus.loading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state.fetchStatus == RequestStatus.success) {
                final filteredList = _getFilteredList(state.batchCompData);

                if (filteredList.isEmpty) {
                  return const Center(child: Text('No data found'));
                }

                return ListView.separated(
                  itemBuilder: (context, index) {
                    final data = filteredList[index];
                    final batchNo = (data.batchNo ?? '').toString().trim();
                    return CompleteWidget(
                      data: data,
                      onCompleted: (callbackBatchNo) async {
                        final onBatchCompleted = widget.onBatchCompleted;
                        if (onBatchCompleted == null) return;
                        // Use the completed row, not the search text or callback value.
                        await onBatchCompleted(batchNo);
                      },
                    );
                  },
                  separatorBuilder: (context, index) =>
                  const SizedBox(height: 10),
                  itemCount: filteredList.length,
                );
              }

              if (state.fetchStatus == RequestStatus.failure) {
                return Center(child: Text(state.error.toString()));
              }

              return Container();
            },
          ),
        ),
      ],
    );
  }
}
