// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:pran_rfl_erp/app_data/models/batch_complete_response.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/enums.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_10_screen/opm_c_10_screen.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_9_screen/bloc/batch_comp_action_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_9_screen/bloc/batch_comp_list_bloc.dart';
//
// class CompleteWidget extends StatelessWidget {
//   final BatchCompData data;
//
//   final Future<void> Function(String batchNo)? onCompleted;
//
//   const CompleteWidget({
//     super.key,
//     required this.data,
//     this.onCompleted,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (context) => BatchCompActBloc(getService()),
//       child: CompleteWidgetContent(
//         data: data,
//         onCompleted: onCompleted,
//       ),
//     );
//   }
// }
//
// class CompleteWidgetContent extends StatefulWidget {
//   const CompleteWidgetContent({
//     super.key,
//     required this.data,
//     this.onCompleted,
//   });
//
//   final BatchCompData data;
//   final Future<void> Function(String batchNo)? onCompleted;
//
//   @override
//   State<CompleteWidgetContent> createState() => _CompleteWidgetContentState();
// }
//
// class _CompleteWidgetContentState extends State<CompleteWidgetContent> {
//   bool _isNavigating = false;
//
//   /// Called only when the Batch Complete API reports success.
//   Future<void> _openBatchCloseAfterSuccess() async {
//     if (!mounted || _isNavigating) return;
//     _isNavigating = true;
//
//     final loggedUser =
//         context.read<LoggedUserInfoCubit>().state.userInfoModel;
//
//     try {
//       // Use the Batch No on THIS successfully completed row, not whatever
//       // text happens to be in OPM-C-9's search field.
//       final String completedBatchNo = widget.data.batchNo?.toString().trim() ?? '';
//
//       if (widget.onCompleted != null) {
//         await widget.onCompleted!(completedBatchNo);
//       } else {
//         // Fallback for other screens that use CompleteWidget independently.
//         await Navigator.of(context).push<void>(
//           MaterialPageRoute<void>(
//             builder: (_) => OpmC10Screen(
//               fromName: 'Batch Close',
//               initialBatchNo: completedBatchNo.isEmpty ? null : completedBatchNo,
//             ),
//           ),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Unable to open Batch Close: $e'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } finally {
//       if (mounted) {
//         // Refresh only after returning, so refreshing the list cannot
//         // dispose this row before navigation starts.
//         // The OPM-C-9 parent callback refreshes the list itself; avoid
//         // firing a duplicate request from every completed row.
//         if (widget.onCompleted == null && loggedUser != null) {
//           context.read<BatchCompListBloc>().add(
//             GetBatchCompData(userId: loggedUser.userId),
//           );
//         }
//         _isNavigating = false;
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
//       decoration: BoxDecoration(
//         borderRadius: const BorderRadius.only(
//           bottomLeft: Radius.circular(10),
//           bottomRight: Radius.circular(10),
//         ),
//         border: Border(
//           bottom: BorderSide(color: appTheme.primary, width: 3),
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text('Item: ${widget.data.itemCode} - ${widget.data.itemName}'),
//           Text('ORG code: ${widget.data.orgCode}'),
//           Text('Batch No: ${widget.data.batchNo}'),
//           Text('Batch Qty: ${widget.data.batchQty}'),
//           Text('Made Qty: ${widget.data.madeQty}'),
//           Text('Batch Status: ${widget.data.batchStatus}'),
//           const SizedBox(height: 5),
//           BlocConsumer<BatchCompActBloc, BatchCompActState>(
//             listener: (context, state) {
//               if (state.saveStatus == RequestStatus.success) {
//                 // Do not refresh first; navigate to Batch Close on success.
//                 _openBatchCloseAfterSuccess();
//               } else if (state.saveStatus == RequestStatus.failure) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(
//                     content: Text(state.error.toString()),
//                     backgroundColor: Colors.red,
//                   ),
//                 );
//               }
//             },
//             builder: (context, state) {
//               return Align(
//                 alignment: Alignment.centerRight,
//                 child: ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 10,
//                       vertical: 5,
//                     ),
//                   ),
//                   onPressed: state.saveStatus == RequestStatus.loading ||
//                       _isNavigating
//                       ? null
//                       : () {
//                     final loggedUser = context
//                         .read<LoggedUserInfoCubit>()
//                         .state
//                         .userInfoModel!;
//
//                     context.read<BatchCompActBloc>().add(
//                       CompleteBatch(
//                         userId: loggedUser.userId,
//                         batchId: widget.data.batchId!,
//                       ),
//                     );
//                   },
//                   child: Text(
//                     state.saveStatus == RequestStatus.loading
//                         ? 'Completing...'
//                         : 'Complete',
//                     style: textTheme.bodyMedium!.copyWith(
//                       color: appTheme.white,
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pran_rfl_erp/app_data/models/batch_complete_response.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/enums.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_9_screen/bloc/batch_comp_action_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_9_screen/bloc/batch_comp_list_bloc.dart';

class CompleteWidget extends StatelessWidget {
  const CompleteWidget({
    super.key,
    required this.data,
    this.onCompleted,
  });

  final BatchCompData data;
  final Future<void> Function(String batchNo)? onCompleted;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BatchCompActBloc(getService()),
      child: CompleteWidgetContent(
        data: data,
        onCompleted: onCompleted,
      ),
    );
  }
}

class CompleteWidgetContent extends StatefulWidget {
  const CompleteWidgetContent({
    super.key,
    required this.data,
    this.onCompleted,
  });

  final BatchCompData data;
  final Future<void> Function(String batchNo)? onCompleted;

  @override
  State<CompleteWidgetContent> createState() => _CompleteWidgetContentState();
}

class _CompleteWidgetContentState extends State<CompleteWidgetContent> {
  bool _isActionLocked = false;

  Future<bool> _showCompleteConfirmation() async {
    final batchNo = widget.data.batchNo ?? 'N/A';
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.help_outline, color: Colors.orange),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Confirm Completion',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to complete Batch No: $batchNo?',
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
            child: const Text('Yes, Complete'),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  Future<void> _confirmAndComplete() async {
    if (_isActionLocked ||
        context.read<BatchCompActBloc>().state.saveStatus ==
            RequestStatus.loading) {
      return;
    }

    final batchId = widget.data.batchId;
    if (batchId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Batch ID is missing. Cannot complete this batch.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isActionLocked = true);
    final confirmed = await _showCompleteConfirmation();

    if (!mounted) return;
    if (!confirmed) {
      setState(() => _isActionLocked = false);
      return;
    }

    final loggedUser =
        context.read<LoggedUserInfoCubit>().state.userInfoModel;
    if (loggedUser == null) {
      setState(() => _isActionLocked = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User information is missing.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    context.read<BatchCompActBloc>().add(
      CompleteBatch(
        userId: loggedUser.userId,
        batchId: batchId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(10),
          bottomRight: Radius.circular(10),
        ),
        border: Border(
          bottom: BorderSide(color: appTheme.primary, width: 3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Item: ${widget.data.itemCode} - ${widget.data.itemName}'),
          Text('ORG code: ${widget.data.orgCode}'),
          Text('Batch No: ${widget.data.batchNo}'),
          Text('Batch Qty: ${widget.data.batchQty}'),
          Text('Made Qty: ${widget.data.madeQty}'),
          Text('Batch Status: ${widget.data.batchStatus}'),
          const SizedBox(height: 5),
          BlocConsumer<BatchCompActBloc, BatchCompActState>(
            listenWhen: (previous, current) =>
            previous.saveStatus != current.saveStatus,
            listener: (context, state) async {
              if (state.saveStatus == RequestStatus.success) {
                if (mounted) setState(() => _isActionLocked = false);

                if (widget.onCompleted != null) {
                  // The parent opens OpmC10Screen after successful API completion.
                  await widget.onCompleted!(widget.data.batchNo ?? '');
                } else {
                  // Fallback for screens that do not provide a callback.
                  final loggedUser = context
                      .read<LoggedUserInfoCubit>()
                      .state
                      .userInfoModel;
                  if (loggedUser != null) {
                    context.read<BatchCompListBloc>().add(
                      GetBatchCompData(userId: loggedUser.userId),
                    );
                  }
                }
              } else if (state.saveStatus == RequestStatus.failure) {
                if (mounted) setState(() => _isActionLocked = false);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.error.toString()),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            builder: (context, state) {
              final isLoading = _isActionLocked ||
                  state.saveStatus == RequestStatus.loading;

              return Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                  ),
                  onPressed: isLoading ? null : _confirmAndComplete,
                  child: Text(
                    state.saveStatus == RequestStatus.loading
                        ? 'Completing...'
                        : 'Complete',
                    style: textTheme.bodyMedium!.copyWith(
                      color: isLoading ? null : appTheme.white,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
