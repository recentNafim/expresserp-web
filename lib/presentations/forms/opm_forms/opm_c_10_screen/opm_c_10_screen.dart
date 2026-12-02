// //
// // import 'package:flutter/material.dart';
// // import 'package:flutter_bloc/flutter_bloc.dart';
// // import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// // import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// // import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// // import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// // import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// // import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_10_screen/bloc/batch_close_bloc.dart';
// // import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_10_screen/bloc/batch_close_data_bloc.dart';
// //
// // class OpmC10Screen extends StatelessWidget {
// //   const OpmC10Screen({
// //     super.key,
// //     required this.fromName,
// //     this.initialBatchNo,
// //   });
// //   static const String routeName = "OPM-C-10-SCREEN";
// //   static const String routePath = "/OPM-C-10-SCREEN";
// //   final String fromName;
// //   final String? initialBatchNo;
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return MultiBlocProvider(
// //       providers: [
// //         BlocProvider(
// //           create: (context) => BatchCloseDataBloc(getService()),
// //         ),
// //         BlocProvider(
// //           create: (context) => BatchCloseBloc(getService()),
// //         ),
// //       ],
// //       child: OpmC10ScreenBody(
// //         fromName: fromName,
// //         initialBatchNo: initialBatchNo,
// //       ),
// //     );
// //   }
// // }
// //
// // class OpmC10ScreenBody extends StatefulWidget {
// //   const OpmC10ScreenBody({
// //     super.key,
// //     required this.fromName,
// //     this.initialBatchNo,
// //   });
// //   final String fromName;
// //   final String? initialBatchNo;
// //   @override
// //   State<OpmC10ScreenBody> createState() => _OpmC10ScreenBodyState();
// // }
// //
// // class _OpmC10ScreenBodyState extends State<OpmC10ScreenBody> {
// //   late UserInfoModel loggedUser;
// //   final TextEditingController _searchController = TextEditingController();
// //   bool _applySearchAfterListLoad = false;
// //   bool _isCloseRequestPending = false;
// //   bool _isConfirmationOpen = false;
// //
// //   // Ask for confirmation BEFORE dispatching the CloseBatch event.
// //   Future<void> _confirmAndCloseBatch({
// //     required int? batchId,
// //     required String batchNo,
// //   }) async {
// //     if (_isConfirmationOpen ||
// //         _isCloseRequestPending ||
// //         context.read<BatchCloseBloc>().state is BatchCloseLoading) {
// //       return;
// //     }
// //
// //     if (batchId == null) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(
// //           content: Text('Batch ID is missing. Cannot close this batch.'),
// //           backgroundColor: Colors.red,
// //         ),
// //       );
// //       return;
// //     }
// //
// //     _isConfirmationOpen = true;
// //     bool confirmed = false;
// //     try {
// //       confirmed = await showDialog<bool>(
// //         context: context,
// //         barrierDismissible: false,
// //         builder: (dialogContext) => AlertDialog(
// //           shape: RoundedRectangleBorder(
// //             borderRadius: BorderRadius.circular(16),
// //           ),
// //           title: const Row(
// //             children: [
// //               Icon(Icons.warning_amber_rounded, color: Colors.orange),
// //               SizedBox(width: 10),
// //               Expanded(
// //                 child: Text(
// //                   'Confirm Batch Close',
// //                   style: TextStyle(fontSize: 18),
// //                 ),
// //               ),
// //             ],
// //           ),
// //           content: Text(
// //             'Are you sure you want to close Batch No: $batchNo?',
// //           ),
// //           actions: [
// //             TextButton(
// //               onPressed: () => Navigator.of(dialogContext).pop(false),
// //               child: const Text('Cancel'),
// //             ),
// //             ElevatedButton(
// //               style: ElevatedButton.styleFrom(
// //                 backgroundColor: appTheme.primary,
// //                 foregroundColor: Colors.white,
// //               ),
// //               onPressed: () => Navigator.of(dialogContext).pop(true),
// //               child: const Text('Yes, Close'),
// //             ),
// //           ],
// //         ),
// //       ) ??
// //           false;
// //     } finally {
// //       _isConfirmationOpen = false;
// //     }
// //
// //     if (!mounted || !confirmed) return;
// //
// //     // Another close request may have started while the dialog was open.
// //     if (_isCloseRequestPending ||
// //         context.read<BatchCloseBloc>().state is BatchCloseLoading) {
// //       return;
// //     }
// //
// //     setState(() => _isCloseRequestPending = true);
// //     context.read<BatchCloseBloc>().add(
// //       CloseBatch(
// //         userId: loggedUser.userId,
// //         batchId: batchId,
// //       ),
// //     );
// //   }
// //
// //   @override
// //   void dispose() {
// //     _searchController.dispose();
// //     super.dispose();
// //   }
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _searchController.text = (widget.initialBatchNo ?? '').trim();
// //     _applySearchAfterListLoad = _searchController.text.isNotEmpty;
// //     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
// //     context.read<BatchCloseDataBloc>().add(
// //       GetBatchCloseData(
// //         userId: loggedUser.userId,
// //       ),
// //     );
// //   }
// //
// //   // Send AppBar and system Back to root Home instead of Batch Complete.
// //   void _returnHomeOnBack(bool didPop) {
// //     if (!didPop) return;
// //
// //     final navigator = Navigator.of(context);
// //     WidgetsBinding.instance.addPostFrameCallback((_) {
// //       if (!navigator.mounted) return;
// //       navigator.popUntil((route) => route.isFirst);
// //     });
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return PopScope<void>(
// //       onPopInvokedWithResult: (didPop, result) => _returnHomeOnBack(didPop),
// //       child: Scaffold(
// //         appBar: CommonAppBar(appBartitle: 'opm10' + widget.fromName),
// //         body: BlocListener<BatchCloseDataBloc, BatchCloseDataState>(
// //           listener: (context, state) {
// //             // SearchBatchCloseData must run AFTER GetBatchCloseData completes.
// //             // Doing it in initState can be undone by the async fetch response.
// //             if (state is BatchCloseDataSuccess && _applySearchAfterListLoad) {
// //               _applySearchAfterListLoad = false;
// //               final query = _searchController.text.trim();
// //               if (query.isNotEmpty) {
// //                 context.read<BatchCloseDataBloc>().add(
// //                   SearchBatchCloseData(searchText: query),
// //                 );
// //               }
// //             }
// //           },
// //           child: BlocListener<BatchCloseBloc, BatchCloseState>(
// //             listener: (context, state) {
// //               if (state is BatchCloseSuccess) {
// //                 setState(() => _isCloseRequestPending = false);
// //                 // Preserve the search when the list refreshes after closing.
// //                 _applySearchAfterListLoad = _searchController.text.trim().isNotEmpty;
// //                 context.read<BatchCloseDataBloc>().add(
// //                   GetBatchCloseData(
// //                     userId: loggedUser.userId,
// //                   ),
// //                 );
// //               } else if (state is BatchCloseError) {
// //                 setState(() => _isCloseRequestPending = false);
// //                 ScaffoldMessenger.of(context).showSnackBar(
// //                   SnackBar(
// //                     content: Text(state.error.toString()),
// //                     backgroundColor: Colors.red,
// //                   ),
// //                 );
// //               }
// //             },
// //             child: Container(
// //               padding: const EdgeInsets.symmetric(horizontal: 15),
// //               child: Column(
// //                 children: [
// //
// //                   TextField(
// //                     controller: _searchController,
// //                     onChanged: (value) {
// //                       // Manual edits supersede any pending automatic handoff.
// //                       _applySearchAfterListLoad = false;
// //                       context.read<BatchCloseDataBloc>().add(
// //                         SearchBatchCloseData(searchText: value),
// //                       );
// //                     },
// //                     decoration: InputDecoration(
// //                       hintText: "Search by Item Name, Batch No, ORG Code",
// //                       prefixIcon: const Icon(Icons.search),
// //                       suffixIcon: IconButton(
// //                         tooltip: 'Clear search',
// //                         onPressed: () {
// //                           _searchController.clear();
// //                           _applySearchAfterListLoad = false;
// //                           context.read<BatchCloseDataBloc>().add(
// //                             SearchBatchCloseData(searchText: ''),
// //                           );
// //                         },
// //                         icon: const Icon(Icons.clear),
// //                       ),
// //                       contentPadding: const EdgeInsets.symmetric(
// //                         horizontal: 12,
// //                         vertical: 10,
// //                       ),
// //                       border: OutlineInputBorder(
// //                         borderRadius: BorderRadius.circular(8),
// //                       ),
// //                     ),
// //                   ),
// //                   const SizedBox(
// //                     height: 15,
// //                   ),
// //                   Expanded(
// //                     child: BlocBuilder<BatchCloseDataBloc, BatchCloseDataState>(
// //                       builder: (context, state) {
// //                         if (state is BatchCloseDataLoading) {
// //                           return const Center(
// //                             child: CircularProgressIndicator(),
// //                           );
// //                         }
// //                         if (state is BatchCloseDataSuccess) {
// //                           return ListView.separated(
// //                             itemBuilder: (context, index) {
// //                               var data = state.batchCloseDataList[index];
// //                               return Container(
// //                                 padding: const EdgeInsets.symmetric(
// //                                   horizontal: 10,
// //                                   vertical: 5,
// //                                 ),
// //                                 decoration: BoxDecoration(
// //                                   borderRadius: const BorderRadius.only(
// //                                     bottomLeft: Radius.circular(10),
// //                                     bottomRight: Radius.circular(10),
// //                                   ),
// //                                   border: Border(
// //                                     bottom: BorderSide(
// //                                       color: appTheme.primary,
// //                                       width: 3,
// //                                     ),
// //                                   ),
// //                                 ),
// //                                 child: Column(
// //                                   crossAxisAlignment: CrossAxisAlignment.start,
// //                                   children: [
// //                                     BlocBuilder<BatchCloseBloc, BatchCloseState>(
// //                                       builder: (context, closeState) {
// //                                         final isLoading =
// //                                         closeState is BatchCloseLoading;
// //                                         final isThisBatchLoading = isLoading &&
// //                                             closeState.batchId == data.batchId;
// //                                         final isBusy =
// //                                             isLoading || _isCloseRequestPending;
// //
// //                                         return Align(
// //                                           alignment: Alignment.centerRight,
// //                                           child: ElevatedButton(
// //                                             style: ElevatedButton.styleFrom(
// //                                               padding: const EdgeInsets.symmetric(
// //                                                 horizontal: 10,
// //                                                 vertical: 5,
// //                                               ),
// //                                             ),
// //                                             onPressed: isBusy
// //                                                 ? null
// //                                                 : () => _confirmAndCloseBatch(
// //                                               batchId: data.batchId,
// //                                               batchNo: data.batchNo ?? '',
// //                                             ),
// //                                             child: Text(
// //                                               isThisBatchLoading
// //                                                   ? 'Closing...'
// //                                                   : 'Close',
// //                                               style: textTheme.bodyMedium!.copyWith(
// //                                                 color: appTheme.white,
// //                                               ),
// //                                             ),
// //                                           ),
// //                                         );
// //                                       },
// //                                     ),
// //                                     Text(
// //                                       data.itemName ?? "",
// //                                       style: textTheme.bodyMedium!.copyWith(
// //                                         color: appTheme.primary,
// //                                       ),
// //                                     ),
// //                                     const SizedBox(
// //                                       height: 5,
// //                                     ),
// //                                     Row(
// //                                       mainAxisAlignment:
// //                                       MainAxisAlignment.spaceBetween,
// //                                       children: [
// //                                         Text(
// //                                           "Org",
// //                                           style: textTheme.bodyMedium!.copyWith(
// //                                             color: appTheme.primary,
// //                                           ),
// //                                         ),
// //                                         Text(
// //                                           data.orgCode ?? "",
// //                                           style: textTheme.bodyMedium!.copyWith(
// //                                             color: appTheme.primary,
// //                                           ),
// //                                         ),
// //                                       ],
// //                                     ),
// //                                     const SizedBox(
// //                                       height: 5,
// //                                     ),
// //                                     Row(
// //                                       mainAxisAlignment:
// //                                       MainAxisAlignment.spaceBetween,
// //                                       children: [
// //                                         Text(
// //                                           "Batch No",
// //                                           style: textTheme.bodyMedium!.copyWith(
// //                                             color: appTheme.primary,
// //                                           ),
// //                                         ),
// //                                         Text(
// //                                           data.batchNo ?? "",
// //                                           style: textTheme.bodyMedium!.copyWith(
// //                                             color: appTheme.primary,
// //                                           ),
// //                                         ),
// //                                       ],
// //                                     ),
// //                                     const SizedBox(
// //                                       height: 5,
// //                                     ),
// //                                     Row(
// //                                       mainAxisAlignment:
// //                                       MainAxisAlignment.spaceBetween,
// //                                       children: [
// //                                         Text(
// //                                           "Batch Qty",
// //                                           style: textTheme.bodyMedium!.copyWith(
// //                                             color: appTheme.primary,
// //                                           ),
// //                                         ),
// //                                         Text(
// //                                           data.madeQty.toString(),
// //                                           style: textTheme.bodyMedium!.copyWith(
// //                                             color: appTheme.primary,
// //                                           ),
// //                                         ),
// //                                       ],
// //                                     ),
// //                                     const SizedBox(
// //                                       height: 5,
// //                                     ),
// //                                     Row(
// //                                       mainAxisAlignment:
// //                                       MainAxisAlignment.spaceBetween,
// //                                       children: [
// //                                         Text(
// //                                           "Made Qty",
// //                                           style: textTheme.bodyMedium!.copyWith(
// //                                             color: appTheme.primary,
// //                                           ),
// //                                         ),
// //                                         Text(
// //                                           data.madeQty.toString(),
// //                                           style: textTheme.bodyMedium!.copyWith(
// //                                             color: appTheme.primary,
// //                                           ),
// //                                         ),
// //                                       ],
// //                                     ),
// //                                     const SizedBox(
// //                                       height: 5,
// //                                     ),
// //                                     Row(
// //                                       mainAxisAlignment:
// //                                       MainAxisAlignment.spaceBetween,
// //                                       children: [
// //                                         Text(
// //                                           "Batch Status",
// //                                           style: textTheme.bodyMedium!.copyWith(
// //                                             color: appTheme.primary,
// //                                           ),
// //                                         ),
// //                                         Text(
// //                                           data.batchStatus ?? "",
// //                                           style: textTheme.bodyMedium!.copyWith(
// //                                             color: appTheme.primary,
// //                                           ),
// //                                         ),
// //                                       ],
// //                                     ),
// //                                   ],
// //                                 ),
// //                               );
// //                             },
// //                             separatorBuilder: (context, index) => const SizedBox(
// //                               height: 10,
// //                             ),
// //                             itemCount: state.batchCloseDataList.length,
// //                           );
// //                         }
// //                         return Container();
// //                       },
// //                     ),
// //                   )
// //                 ],
// //               ),
// //             ),
// //           ), // BatchCloseBloc listener
// //         ), // BatchCloseDataBloc listener
// //       ),
// //     );
// //   }
// // }
//
//
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_10_screen/bloc/batch_close_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_10_screen/bloc/batch_close_data_bloc.dart';
//
// class OpmC10Screen extends StatelessWidget {
//   const OpmC10Screen({
//     super.key,
//     required this.fromName,
//     this.initialBatchNo,
//   });
//   static const String routeName = "OPM-C-10-SCREEN";
//   static const String routePath = "/OPM-C-10-SCREEN";
//   final String fromName;
//   final String? initialBatchNo;
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(
//           create: (context) => BatchCloseDataBloc(getService()),
//         ),
//         BlocProvider(
//           create: (context) => BatchCloseBloc(getService()),
//         ),
//       ],
//       child: OpmC10ScreenBody(
//         fromName: fromName,
//         initialBatchNo: initialBatchNo,
//       ),
//     );
//   }
// }
//
// class OpmC10ScreenBody extends StatefulWidget {
//   const OpmC10ScreenBody({
//     super.key,
//     required this.fromName,
//     this.initialBatchNo,
//   });
//   final String fromName;
//   final String? initialBatchNo;
//   @override
//   State<OpmC10ScreenBody> createState() => _OpmC10ScreenBodyState();
// }
//
// class _OpmC10ScreenBodyState extends State<OpmC10ScreenBody> {
//   late UserInfoModel loggedUser;
//   final TextEditingController _searchController = TextEditingController();
//   String _searchText = '';
//   bool _isIncomingBatchSearch = false;
//   bool _isCloseRequestPending = false;
//   bool _isConfirmationOpen = false;
//
//   // Ask for confirmation BEFORE dispatching the CloseBatch event.
//   Future<void> _confirmAndCloseBatch({
//     required int? batchId,
//     required String batchNo,
//   }) async {
//     if (_isConfirmationOpen ||
//         _isCloseRequestPending ||
//         context.read<BatchCloseBloc>().state is BatchCloseLoading) {
//       return;
//     }
//
//     if (batchId == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Batch ID is missing. Cannot close this batch.'),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     _isConfirmationOpen = true;
//     bool confirmed = false;
//     try {
//       confirmed = await showDialog<bool>(
//         context: context,
//         barrierDismissible: false,
//         builder: (dialogContext) => AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           title: const Row(
//             children: [
//               Icon(Icons.warning_amber_rounded, color: Colors.orange),
//               SizedBox(width: 10),
//               Expanded(
//                 child: Text(
//                   'Confirm Batch Close',
//                   style: TextStyle(fontSize: 18),
//                 ),
//               ),
//             ],
//           ),
//           content: Text(
//             'Are you sure you want to close Batch No: $batchNo?',
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(dialogContext).pop(false),
//               child: const Text('Cancel'),
//             ),
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: appTheme.primary,
//                 foregroundColor: Colors.white,
//               ),
//               onPressed: () => Navigator.of(dialogContext).pop(true),
//               child: const Text('Yes, Close'),
//             ),
//           ],
//         ),
//       ) ??
//           false;
//     } finally {
//       _isConfirmationOpen = false;
//     }
//
//     if (!mounted || !confirmed) return;
//
//     // Another close request may have started while the dialog was open.
//     if (_isCloseRequestPending ||
//         context.read<BatchCloseBloc>().state is BatchCloseLoading) {
//       return;
//     }
//
//     setState(() => _isCloseRequestPending = true);
//     context.read<BatchCloseBloc>().add(
//       CloseBatch(
//         userId: loggedUser.userId,
//         batchId: batchId,
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     _searchController.text = (widget.initialBatchNo ?? '').trim();
//     _searchText = _searchController.text;
//     _isIncomingBatchSearch = _searchText.isNotEmpty;
//     debugPrint('OPM-C-10 received Batch No: $_searchText');
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//     context.read<BatchCloseDataBloc>().add(
//       GetBatchCloseData(
//         userId: loggedUser.userId,
//       ),
//     );
//   }
//
//   // Send AppBar and system Back to root Home instead of Batch Complete.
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
//   @override
//   Widget build(BuildContext context) {
//     return PopScope<void>(
//       onPopInvokedWithResult: (didPop, result) => _returnHomeOnBack(didPop),
//       child: Scaffold(
//         appBar: CommonAppBar(appBartitle: 'opm10' + widget.fromName),
//         body: BlocListener<BatchCloseBloc, BatchCloseState>(
//           listener: (context, state) {
//             if (state is BatchCloseSuccess) {
//               setState(() => _isCloseRequestPending = false);
//               // The local search remains active when the list refreshes.
//               context.read<BatchCloseDataBloc>().add(
//                 GetBatchCloseData(
//                   userId: loggedUser.userId,
//                 ),
//               );
//             } else if (state is BatchCloseError) {
//               setState(() => _isCloseRequestPending = false);
//               ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(
//                   content: Text(state.error.toString()),
//                   backgroundColor: Colors.red,
//                 ),
//               );
//             }
//           },
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 15),
//             child: Column(
//               children: [
//
//                 TextField(
//                   controller: _searchController,
//                   onChanged: (value) {
//                     setState(() {
//                       _searchText = value;
//                       _isIncomingBatchSearch = false;
//                     });
//                   },
//                   decoration: InputDecoration(
//                     hintText: "Search by Item Name, Batch No, ORG Code",
//                     prefixIcon: const Icon(Icons.search),
//                     suffixIcon: IconButton(
//                       tooltip: 'Clear search',
//                       onPressed: () {
//                         _searchController.clear();
//                         setState(() {
//                           _searchText = '';
//                           _isIncomingBatchSearch = false;
//                         });
//                       },
//                       icon: const Icon(Icons.clear),
//                     ),
//                     contentPadding: const EdgeInsets.symmetric(
//                       horizontal: 12,
//                       vertical: 10,
//                     ),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(
//                   height: 15,
//                 ),
//                 Expanded(
//                   child: BlocBuilder<BatchCloseDataBloc, BatchCloseDataState>(
//                     builder: (context, state) {
//                       if (state is BatchCloseDataLoading) {
//                         return const Center(
//                           child: CircularProgressIndicator(),
//                         );
//                       }
//                       if (state is BatchCloseDataSuccess) {
//                         final query = _searchText.trim().toLowerCase();
//                         final filteredList = state.batchCloseDataList.where((data) {
//                           if (query.isEmpty) return true;
//                           final batchNo = (data.batchNo ?? '').toString().trim().toLowerCase();
//                           if (_isIncomingBatchSearch) return batchNo == query;
//                           final itemName = (data.itemName ?? '').toLowerCase();
//                           final orgCode = (data.orgCode ?? '').toLowerCase();
//                           return batchNo.contains(query) ||
//                               itemName.contains(query) ||
//                               orgCode.contains(query);
//                         }).toList();
//                         if (filteredList.isEmpty) {
//                           return const Center(child: Text('No data found'));
//                         }
//                         return ListView.separated(
//                           itemBuilder: (context, index) {
//                             final data = filteredList[index];
//                             return Container(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 10,
//                                 vertical: 5,
//                               ),
//                               decoration: BoxDecoration(
//                                 borderRadius: const BorderRadius.only(
//                                   bottomLeft: Radius.circular(10),
//                                   bottomRight: Radius.circular(10),
//                                 ),
//                                 border: Border(
//                                   bottom: BorderSide(
//                                     color: appTheme.primary,
//                                     width: 3,
//                                   ),
//                                 ),
//                               ),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   BlocBuilder<BatchCloseBloc, BatchCloseState>(
//                                     builder: (context, closeState) {
//                                       final isLoading =
//                                       closeState is BatchCloseLoading;
//                                       final isThisBatchLoading = isLoading &&
//                                           closeState.batchId == data.batchId;
//                                       final isBusy =
//                                           isLoading || _isCloseRequestPending;
//
//                                       return Align(
//                                         alignment: Alignment.centerRight,
//                                         child: ElevatedButton(
//                                           style: ElevatedButton.styleFrom(
//                                             padding: const EdgeInsets.symmetric(
//                                               horizontal: 10,
//                                               vertical: 5,
//                                             ),
//                                           ),
//                                           onPressed: isBusy
//                                               ? null
//                                               : () => _confirmAndCloseBatch(
//                                             batchId: data.batchId,
//                                             batchNo: data.batchNo ?? '',
//                                           ),
//                                           child: Text(
//                                             isThisBatchLoading
//                                                 ? 'Closing...'
//                                                 : 'Close',
//                                             style: textTheme.bodyMedium!.copyWith(
//                                               color: appTheme.white,
//                                             ),
//                                           ),
//                                         ),
//                                       );
//                                     },
//                                   ),
//                                   Text(
//                                     data.itemName ?? "",
//                                     style: textTheme.bodyMedium!.copyWith(
//                                       color: appTheme.primary,
//                                     ),
//                                   ),
//                                   const SizedBox(
//                                     height: 5,
//                                   ),
//                                   Row(
//                                     mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                     children: [
//                                       Text(
//                                         "Org",
//                                         style: textTheme.bodyMedium!.copyWith(
//                                           color: appTheme.primary,
//                                         ),
//                                       ),
//                                       Text(
//                                         data.orgCode ?? "",
//                                         style: textTheme.bodyMedium!.copyWith(
//                                           color: appTheme.primary,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   const SizedBox(
//                                     height: 5,
//                                   ),
//                                   Row(
//                                     mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                     children: [
//                                       Text(
//                                         "Batch No",
//                                         style: textTheme.bodyMedium!.copyWith(
//                                           color: appTheme.primary,
//                                         ),
//                                       ),
//                                       Text(
//                                         data.batchNo ?? "",
//                                         style: textTheme.bodyMedium!.copyWith(
//                                           color: appTheme.primary,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   const SizedBox(
//                                     height: 5,
//                                   ),
//                                   Row(
//                                     mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                     children: [
//                                       Text(
//                                         "Batch Qty",
//                                         style: textTheme.bodyMedium!.copyWith(
//                                           color: appTheme.primary,
//                                         ),
//                                       ),
//                                       Text(
//                                         data.madeQty.toString(),
//                                         style: textTheme.bodyMedium!.copyWith(
//                                           color: appTheme.primary,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   const SizedBox(
//                                     height: 5,
//                                   ),
//                                   Row(
//                                     mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                     children: [
//                                       Text(
//                                         "Made Qty",
//                                         style: textTheme.bodyMedium!.copyWith(
//                                           color: appTheme.primary,
//                                         ),
//                                       ),
//                                       Text(
//                                         data.madeQty.toString(),
//                                         style: textTheme.bodyMedium!.copyWith(
//                                           color: appTheme.primary,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   const SizedBox(
//                                     height: 5,
//                                   ),
//                                   Row(
//                                     mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                     children: [
//                                       Text(
//                                         "Batch Status",
//                                         style: textTheme.bodyMedium!.copyWith(
//                                           color: appTheme.primary,
//                                         ),
//                                       ),
//                                       Text(
//                                         data.batchStatus ?? "",
//                                         style: textTheme.bodyMedium!.copyWith(
//                                           color: appTheme.primary,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ],
//                               ),
//                             );
//                           },
//                           separatorBuilder: (context, index) => const SizedBox(
//                             height: 10,
//                           ),
//                           itemCount: filteredList.length,
//                         );
//                       }
//                       return Container();
//                     },
//                   ),
//                 )
//               ],
//             ),
//           ),
//         ), // BatchCloseBloc listener
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_10_screen/bloc/batch_close_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_10_screen/bloc/batch_close_data_bloc.dart';
import '../opm_c_51_screen/opm_c_51_screen.dart';

class OpmC10Screen extends StatelessWidget {
  const OpmC10Screen({
    super.key,
    required this.fromName,
    this.initialBatchNo,
  });
  static const String routeName = "OPM-C-10-SCREEN";
  static const String routePath = "/OPM-C-10-SCREEN";
  final String fromName;
  final String? initialBatchNo;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => BatchCloseDataBloc(getService()),
        ),
        BlocProvider(
          create: (context) => BatchCloseBloc(getService()),
        ),
      ],
      child: OpmC10ScreenBody(
        fromName: fromName,
        initialBatchNo: initialBatchNo,
      ),
    );
  }
}

class OpmC10ScreenBody extends StatefulWidget {
  const OpmC10ScreenBody({
    super.key,
    required this.fromName,
    this.initialBatchNo,
  });
  final String fromName;
  final String? initialBatchNo;
  @override
  State<OpmC10ScreenBody> createState() => _OpmC10ScreenBodyState();
}

class _OpmC10ScreenBodyState extends State<OpmC10ScreenBody> {
  late UserInfoModel loggedUser;
  final TextEditingController _searchController = TextEditingController();
  String _searchText = '';
  bool _isIncomingBatchSearch = false;
  bool _isCloseRequestPending = false;
  bool _isConfirmationOpen = false;

  // Ask for confirmation BEFORE dispatching the CloseBatch event.
  Future<void> _confirmAndCloseBatch({
    required int? batchId,
    required String batchNo,
  }) async {
    if (_isConfirmationOpen ||
        _isCloseRequestPending ||
        context.read<BatchCloseBloc>().state is BatchCloseLoading) {
      return;
    }

    if (batchId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Batch ID is missing. Cannot close this batch.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    _isConfirmationOpen = true;
    bool confirmed = false;
    try {
      confirmed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Confirm Batch Close',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
          content: Text(
            'Are you sure you want to close Batch No: $batchNo?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: appTheme.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Yes, Close'),
            ),
          ],
        ),
      ) ??
          false;
    } finally {
      _isConfirmationOpen = false;
    }

    if (!mounted || !confirmed) return;

    // Another close request may have started while the dialog was open.
    if (_isCloseRequestPending ||
        context.read<BatchCloseBloc>().state is BatchCloseLoading) {
      return;
    }

    setState(() => _isCloseRequestPending = true);
    context.read<BatchCloseBloc>().add(
      CloseBatch(
        userId: loggedUser.userId,
        batchId: batchId,
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _searchController.text = (widget.initialBatchNo ?? '').trim();
    _searchText = _searchController.text;
    _isIncomingBatchSearch = _searchText.isNotEmpty;
    debugPrint('OPM-C-10 received Batch No: $_searchText');
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    context.read<BatchCloseDataBloc>().add(
      GetBatchCloseData(
        userId: loggedUser.userId,
      ),
    );
  }

  void _goToBatchCreate() {
    if (_isConfirmationOpen ||
        _isCloseRequestPending ||
        context.read<BatchCloseBloc>().state is BatchCloseLoading) {
      return;
    }

    FocusScope.of(context).unfocus();

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => const OpmC51Screen(
          fromName: 'Create Batch (General)',
        ),
      ),
          (route) => route.isFirst,
    );
  }

  // Send AppBar and system Back to root Home instead of Batch Complete.
  void _returnHomeOnBack(bool didPop) {
    if (!didPop) return;

    final navigator = Navigator.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!navigator.mounted) return;
      navigator.popUntil((route) => route.isFirst);
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      onPopInvokedWithResult: (didPop, result) => _returnHomeOnBack(didPop),
      child: Scaffold(
        appBar: CommonAppBar(appBartitle: 'opm10' + widget.fromName),
        floatingActionButton: BlocBuilder<BatchCloseBloc, BatchCloseState>(
          builder: (context, state) {
            final isBusy = state is BatchCloseLoading || _isCloseRequestPending;
            return FloatingActionButton.extended(
              backgroundColor: isBusy ? Colors.grey : appTheme.primary,
              foregroundColor: Colors.white,
              onPressed: isBusy ? null : _goToBatchCreate,
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('Create New Batch'),
            );
          },
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        body: BlocListener<BatchCloseBloc, BatchCloseState>(
          listener: (context, state) {
            if (state is BatchCloseSuccess) {
              setState(() => _isCloseRequestPending = false);
              // The local search remains active when the list refreshes.
              context.read<BatchCloseDataBloc>().add(
                GetBatchCloseData(
                  userId: loggedUser.userId,
                ),
              );
            } else if (state is BatchCloseError) {
              setState(() => _isCloseRequestPending = false);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.error.toString()),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              children: [

                TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _searchText = value;
                      _isIncomingBatchSearch = false;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: "Search by Item Name, Batch No, ORG Code",
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchText = '';
                          _isIncomingBatchSearch = false;
                        });
                      },
                      icon: const Icon(Icons.clear),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 15,
                ),
                Expanded(
                  child: BlocBuilder<BatchCloseDataBloc, BatchCloseDataState>(
                    builder: (context, state) {
                      if (state is BatchCloseDataLoading) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }
                      if (state is BatchCloseDataSuccess) {
                        final query = _searchText.trim().toLowerCase();
                        final filteredList = state.batchCloseDataList.where((data) {
                          if (query.isEmpty) return true;
                          final batchNo = (data.batchNo ?? '').toString().trim().toLowerCase();
                          if (_isIncomingBatchSearch) return batchNo == query;
                          final itemName = (data.itemName ?? '').toLowerCase();
                          final orgCode = (data.orgCode ?? '').toLowerCase();
                          return batchNo.contains(query) ||
                              itemName.contains(query) ||
                              orgCode.contains(query);
                        }).toList();
                        if (filteredList.isEmpty) {
                          return const Center(child: Text('No data found'));
                        }
                        return ListView.separated(
                          padding: const EdgeInsets.only(bottom: 88),
                          itemBuilder: (context, index) {
                            final data = filteredList[index];
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(10),
                                  bottomRight: Radius.circular(10),
                                ),
                                border: Border(
                                  bottom: BorderSide(
                                    color: appTheme.primary,
                                    width: 3,
                                  ),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  BlocBuilder<BatchCloseBloc, BatchCloseState>(
                                    builder: (context, closeState) {
                                      final isLoading =
                                      closeState is BatchCloseLoading;
                                      final isThisBatchLoading = isLoading &&
                                          closeState.batchId == data.batchId;
                                      final isBusy =
                                          isLoading || _isCloseRequestPending;

                                      return Align(
                                        alignment: Alignment.centerRight,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 5,
                                            ),
                                          ),
                                          onPressed: isBusy
                                              ? null
                                              : () => _confirmAndCloseBatch(
                                            batchId: data.batchId,
                                            batchNo: data.batchNo ?? '',
                                          ),
                                          child: Text(
                                            isThisBatchLoading
                                                ? 'Closing...'
                                                : 'Close',
                                            style: textTheme.bodyMedium!.copyWith(
                                              color: appTheme.white,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  Text(
                                    data.itemName ?? "",
                                    style: textTheme.bodyMedium!.copyWith(
                                      color: appTheme.primary,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Org",
                                        style: textTheme.bodyMedium!.copyWith(
                                          color: appTheme.primary,
                                        ),
                                      ),
                                      Text(
                                        data.orgCode ?? "",
                                        style: textTheme.bodyMedium!.copyWith(
                                          color: appTheme.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Batch No",
                                        style: textTheme.bodyMedium!.copyWith(
                                          color: appTheme.primary,
                                        ),
                                      ),
                                      Text(
                                        data.batchNo ?? "",
                                        style: textTheme.bodyMedium!.copyWith(
                                          color: appTheme.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Batch Qty",
                                        style: textTheme.bodyMedium!.copyWith(
                                          color: appTheme.primary,
                                        ),
                                      ),
                                      Text(
                                        data.madeQty.toString(),
                                        style: textTheme.bodyMedium!.copyWith(
                                          color: appTheme.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Made Qty",
                                        style: textTheme.bodyMedium!.copyWith(
                                          color: appTheme.primary,
                                        ),
                                      ),
                                      Text(
                                        data.madeQty.toString(),
                                        style: textTheme.bodyMedium!.copyWith(
                                          color: appTheme.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Batch Status",
                                        style: textTheme.bodyMedium!.copyWith(
                                          color: appTheme.primary,
                                        ),
                                      ),
                                      Text(
                                        data.batchStatus ?? "",
                                        style: textTheme.bodyMedium!.copyWith(
                                          color: appTheme.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                          separatorBuilder: (context, index) => const SizedBox(
                            height: 10,
                          ),
                          itemCount: filteredList.length,
                        );
                      }
                      return Container();
                    },
                  ),
                )
              ],
            ),
          ),
        ), // BatchCloseBloc listener
      ),
    );
  }
}

