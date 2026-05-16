

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/repositories/remote_data_repository/data_repo.dart';

@immutable
sealed class SwitchEvent {}

final class SwitchLogin extends SwitchEvent {
  final String staffId;
  final String password;

  SwitchLogin({required this.staffId, required this.password});
}

final class SwitchLogout extends SwitchEvent {}

@immutable
sealed class SwitchState {}

final class SwitchInitial extends SwitchState {}

final class SwitchLoading extends SwitchState {}

final class SwitchSuccess extends SwitchState {
  final UserInfoModel userInfoModel;

  SwitchSuccess({required this.userInfoModel});
}

final class SwitchError extends SwitchState {
  final Object error;

  SwitchError({required this.error});
}

class SwitchBloc extends Bloc<SwitchEvent, SwitchState> {
  final DataRepo _dataService;

  SwitchBloc(this._dataService) : super(SwitchInitial()) {
    on<SwitchLogin>(_onLogin);
    on<SwitchLogout>(_onLogout);
  }

  Future<void> _onLogin(SwitchLogin event, Emitter<SwitchState> emit) async {
    emit(SwitchLoading());
    try {
      final response = await _dataService.authenticate(
        userid: event.staffId.toString(),
        passw: event.password,
      );

      final user = UserInfoModel(
        userId: response.userId!,
        userName: response.userName!,
        mobileNo: response.mobileNo!,
        userDesg: response.userDesg!,
        userDept: response.userDept!,
      );

      await _dataService.saveUserToLocal(userInfoModel: user);

      emit(SwitchSuccess(userInfoModel: user));
    } catch (e) {
      emit(SwitchError(error: e));
    }
  }

  Future<void> _onLogout(SwitchLogout event, Emitter<SwitchState> emit) async {
    emit(SwitchLoading());
    try {
      await _dataService.clearUserFrmLocal();
      emit(SwitchInitial());
    } catch (e) {
      emit(SwitchError(error: e));
    }
  }
}