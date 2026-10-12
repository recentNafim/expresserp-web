// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:pran_rfl_erp/app_data/models/batch_complete_response.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
// import 'package:pran_rfl_erp/core/utils/enums.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_9_screen/bloc/batch_comp_action_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_9_screen/bloc/batch_comp_list_bloc.dart';
//
// class CompleteWidget extends StatelessWidget {
//   final BatchCompData data;
//   const CompleteWidget({super.key, required this.data});
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (context) => BatchCompActBloc(getService()),
//       child: CompleteWidgetContent(data: data),
//     );
//   }
// }
//
// class CompleteWidgetContent extends StatefulWidget {
//   const CompleteWidgetContent({super.key, required this.data});
//
//   final BatchCompData data;
//
//   @override
//   State<CompleteWidgetContent> createState() => _CompleteWidgetContentState();
// }
//
// class _CompleteWidgetContentState extends State<CompleteWidgetContent> {
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
//       decoration: BoxDecoration(
//         borderRadius: const BorderRadius.only(
//           bottomLeft: Radius.circular(10),
//           bottomRight: Radius.circular(10),
//         ),
//         border: Border(bottom: BorderSide(color: appTheme.primary, width: 3)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text("Item: ${widget.data.itemCode} - ${widget.data.itemName}"),
//           Text("ORG code: ${widget.data.orgCode}"),
//           Text("Batch No: ${widget.data.batchNo}"),
//           Text("Batch Qty: ${widget.data.batchQty}"),
//           Text("Made Qty: ${widget.data.madeQty}"),
//           Text("Batch Status: ${widget.data.batchStatus}"),
//           const SizedBox(height: 5),
//           BlocConsumer<BatchCompActBloc, BatchCompActState>(
//             listener: (context, state) {
//               if (state.saveStatus == RequestStatus.success) {
//                 //refresh list
//                 var loggedUser = context
//                     .read<LoggedUserInfoCubit>()
//                     .state
//                     .userInfoModel!;
//                 context.read<BatchCompListBloc>().add(
//                   GetBatchCompData(userId: loggedUser.userId),
//                 );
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
//                   onPressed: () {
//                     var loggedUser = context
//                         .read<LoggedUserInfoCubit>()
//                         .state
//                         .userInfoModel!;
//                     context.read<BatchCompActBloc>().add(
//                       CompleteBatch(
//                         userId: loggedUser.userId,
//                         batchId: widget.data.batchId!,
//                       ),
//                     );
//                   },
//                   child: Text(
//                     state.saveStatus == RequestStatus.loading
//                         ? "Completing..."
//                         : "Complete",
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
import 'package:go_router/go_router.dart';
import 'package:pran_rfl_erp/app_data/models/batch_complete_response.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/enums.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_10_screen/opm_c_10_screen.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_9_screen/bloc/batch_comp_action_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_9_screen/bloc/batch_comp_list_bloc.dart';

class CompleteWidget extends StatelessWidget {
  final BatchCompData data;

  const CompleteWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => BatchCompActBloc(getService()),
      child: CompleteWidgetContent(data: data),
    );
  }
}

class CompleteWidgetContent extends StatefulWidget {
  const CompleteWidgetContent({super.key, required this.data});

  final BatchCompData data;

  @override
  State<CompleteWidgetContent> createState() => _CompleteWidgetContentState();
}

class _CompleteWidgetContentState extends State<CompleteWidgetContent> {
  bool _isNavigating = false;

  /// Called only when the Batch Complete API reports success.
  Future<void> _openBatchCloseAfterSuccess() async {
    if (!mounted || _isNavigating) return;
    _isNavigating = true;

    final loggedUser =
        context.read<LoggedUserInfoCubit>().state.userInfoModel;

    try {
      // The app's router uses GoRouter and requires a String 'extra'.
      // This also makes the CommonAppBar's context.pop() work correctly.
      await context.pushNamed<void>(
        OpmC10Screen.routeName,
        extra: 'Batch Close',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unable to open Batch Close: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        // Refresh only after returning, so refreshing the list cannot
        // dispose this row before navigation starts.
        if (loggedUser != null) {
          context.read<BatchCompListBloc>().add(
            GetBatchCompData(userId: loggedUser.userId),
          );
        }
        _isNavigating = false;
      }
    }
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
            listener: (context, state) {
              if (state.saveStatus == RequestStatus.success) {
                // Do not refresh first; navigate to Batch Close on success.
                _openBatchCloseAfterSuccess();
              } else if (state.saveStatus == RequestStatus.failure) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.error.toString()),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            builder: (context, state) {
              return Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                  ),
                  onPressed: state.saveStatus == RequestStatus.loading ||
                      _isNavigating
                      ? null
                      : () {
                    final loggedUser = context
                        .read<LoggedUserInfoCubit>()
                        .state
                        .userInfoModel!;

                    context.read<BatchCompActBloc>().add(
                      CompleteBatch(
                        userId: loggedUser.userId,
                        batchId: widget.data.batchId!,
                      ),
                    );
                  },
                  child: Text(
                    state.saveStatus == RequestStatus.loading
                        ? 'Completing...'
                        : 'Complete',
                    style: textTheme.bodyMedium!.copyWith(
                      color: appTheme.white,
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

