import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
import 'package:pran_rfl_erp/app_data/repositories/remote_data_repository/data_repo.dart';
import 'package:pran_rfl_erp/core/utils/enums.dart';

@immutable
sealed class ShipmentItemEvent {}

final class AddChalanItem extends ShipmentItemEvent {
  final String userId;
  final UserBatchQrData item;

  AddChalanItem({required this.userId, required this.item});
}

final class RemoveChalanItem extends ShipmentItemEvent {
  final UserBatchQrData item;
  RemoveChalanItem({required this.item});
}

class ShipmentItemState {
  final RequestStatus saveChalan;
  final List<UserBatchQrData> chalanItems;
  final Object? error;

  ShipmentItemState({
    this.saveChalan = RequestStatus.initial,
    this.chalanItems = const [],
    this.error,
  });

  ShipmentItemState copyWith({
    RequestStatus? saveChalan,
    List<UserBatchQrData>? chalanItems,
    Object? error,
  }) {
    return ShipmentItemState(
      chalanItems: chalanItems ?? this.chalanItems,
      saveChalan: saveChalan ?? this.saveChalan,
      error: error,
    );
  }
}

class ShipmentItemBloc extends Bloc<ShipmentItemEvent, ShipmentItemState> {
  final DataRepo _dataService;
  List<UserBatchQrData> _chalanItems = [];
  ShipmentItemBloc(this._dataService) : super(ShipmentItemState()) {
    on<AddChalanItem>((event, emit) async {
      try {
        _chalanItems.add(event.item);

        emit(state.copyWith(chalanItems: _chalanItems, error: null));
      } catch (e) {
        emit(state.copyWith(error: e));
      }
    });
  }
}
