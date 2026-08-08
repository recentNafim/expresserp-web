import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pran_rfl_erp/app_data/models/prod_basic_data_response.dart';

import 'package:pran_rfl_erp/app_data/repositories/remote_data_repository/data_repo.dart';

@immutable
sealed class UserBasicDataEvent {}

final class UserBasicDataGet extends UserBasicDataEvent {
  final String userId;
  final String orgid;
  final String orgCode;
  UserBasicDataGet({required this.userId, required this.orgCode, required this.orgid});
}

final class UserBasicDataGet2 extends UserBasicDataEvent {
  final String userId;
  final String orgid;
  final String orgCode;
  UserBasicDataGet2({required this.userId,required this.orgCode, required this.orgid});
}

@immutable
sealed class UserBasicDataState {}

final class UserBasicDataInitial extends UserBasicDataState {}

final class UserBasicDataLoading extends UserBasicDataState {}

final class UserBasicDataSuccess extends UserBasicDataState {
  final ProdBasicDataResponse prodBasicData;

  UserBasicDataSuccess({required this.prodBasicData});
}

final class UserBasicDataError extends UserBasicDataState {
  final Object error;

  UserBasicDataError({required this.error});
}

class UserBasicDataBloc extends Bloc<UserBasicDataEvent, UserBasicDataState> {
  final DataRepo _dataService;
  UserBasicDataBloc(this._dataService) : super(UserBasicDataInitial()) {
    on<UserBasicDataGet>((event, emit) async {
      emit(UserBasicDataLoading());
      try {
        var response = await _dataService.getProdBasicData(
          userid: event.userId,
          orgid: event.orgid, orgCode: event.orgCode,
        );

        emit(UserBasicDataSuccess(prodBasicData: response));
      } catch (e) {
        emit(UserBasicDataError(error: e));
      }
    });
    on<UserBasicDataGet2>((event, emit) async {
      emit(UserBasicDataLoading());
      try {
        var response = await _dataService.getProdBasicData2(
          userid: event.userId,
          orgid: event.orgid,
            orgCode: event.orgCode
        );

        emit(UserBasicDataSuccess(prodBasicData: response));
      } catch (e) {
        emit(UserBasicDataError(error: e));
      }
    });
  }
}
