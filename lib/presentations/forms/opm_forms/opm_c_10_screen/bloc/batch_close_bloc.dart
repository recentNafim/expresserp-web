
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pran_rfl_erp/app_data/repositories/remote_data_repository/data_repo.dart';

@immutable
sealed class BatchCloseEvent {}

final class CloseBatch extends BatchCloseEvent {
  final String userId;
  final int batchId;

  CloseBatch({
    required this.userId,
    required this.batchId,
  });
}

@immutable
sealed class BatchCloseState {}

final class BatchCloseInitial extends BatchCloseState {}

final class BatchCloseLoading extends BatchCloseState {
  final int batchId;

  BatchCloseLoading({required this.batchId});
}

final class BatchCloseSuccess extends BatchCloseState {
  BatchCloseSuccess();
}

final class BatchCloseError extends BatchCloseState {
  final Object error;

  BatchCloseError({required this.error});
}

// class BatchCloseBloc extends Bloc<BatchCloseEvent, BatchCloseState> {
//   final DataRepo _dataService;
//
//   BatchCloseBloc(this._dataService) : super(BatchCloseInitial()) {
//     on<CloseBatch>((event, emit) async {
//       emit(BatchCloseLoading(batchId: event.batchId));
//
//       try {
//         await _dataService.batchClose(
//           userId: event.userId,
//           batchid: event.batchId,
//         );
//
//         emit(BatchCloseSuccess());
//       } catch (e) {
//         emit(BatchCloseError(error: e));
//       }
//     });
//   }
// }



class BatchCloseBloc extends Bloc<BatchCloseEvent, BatchCloseState> {
  final DataRepo _dataService;

  BatchCloseBloc(this._dataService) : super(BatchCloseInitial()) {
    on<CloseBatch>((event, emit) async {
      emit(BatchCloseLoading(batchId: event.batchId));

      try {
        await _dataService.batchClose(
          userId: event.userId,
          batchid: event.batchId,
        );

        // Verify batch status after close request
        final batchList = await _dataService.getBatchCloseData(
          userId: event.userId,
        );

        final isStillCompleted = batchList.any(
              (batch) =>
          batch.batchId == event.batchId &&
              (batch.batchStatus ?? '').trim().toLowerCase() ==
                  'completed',
        );

        if (isStillCompleted) {
          emit(
            BatchCloseError(
              error: 'Batch close failed. '
                  'Batch status is still Completed.',
            ),
          );
          return;
        }

        emit(BatchCloseSuccess());

      } catch (e, stackTrace) {
        debugPrint('BATCH CLOSE ERROR: $e');
        debugPrintStack(stackTrace: stackTrace);

        emit(BatchCloseError(error: e));
      }
    });
  }
}