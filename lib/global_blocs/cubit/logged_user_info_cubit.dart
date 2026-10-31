//
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:pran_rfl_erp/app_data/models/company_model.dart';
// import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
//
// import '../../app_data/models/user_info_model.dart';
//
// class LoggedUserState {
//   final UserInfoModel? userInfoModel;
//   final CompanyModel? companyModel;
//
//   const LoggedUserState({
//     required this.userInfoModel,
//     required this.companyModel,
//   });
//
//   LoggedUserState copyWith({
//     UserInfoModel? userInfoModel,
//     CompanyModel? companyModel,
//     bool clearCompany = false, // ✅ add
//   }) {
//     return LoggedUserState(
//       userInfoModel: userInfoModel ?? this.userInfoModel,
//       companyModel: clearCompany ? null : (companyModel ?? this.companyModel),
//     );
//   }
// }
//
// class LoggedUserInfoCubit extends Cubit<LoggedUserState> {
//   final LocalDataRepository _localRepo;
//
//   LoggedUserInfoCubit(this._localRepo)
//       : super(const LoggedUserState(userInfoModel: null, companyModel: null));
//
//   Future<void> checkLoggedUser() async {
//     try {
//       final user = await _localRepo.getLoggedUser();
//       final company = await _localRepo.getCompany();
//       emit(LoggedUserState(userInfoModel: user, companyModel: company));
//     } catch (_) {
//       emit(const LoggedUserState(userInfoModel: null, companyModel: null));
//     }
//   }
//
//   void setLoggedUser({required UserInfoModel userInfoModel}) {
//     emit(state.copyWith(userInfoModel: userInfoModel));
//   }
//
//   // ✅ NEW: company set
//   void setCompany({required CompanyModel companyModel}) {
//     emit(state.copyWith(companyModel: companyModel));
//   }
//
//   // ✅ NEW: company clear (dashboard text instant blank হবে)
//   void clearCompany() {
//     emit(state.copyWith(clearCompany: true));
//   }
//
//   // ✅ OPTIONAL: local থেকেও clear করে + cubit update
//   Future<void> clearCompanyFromLocal() async {
//     try {
//       await _localRepo.clearCompanyFrmLocal();
//     } finally {
//       clearCompany();
//     }
//   }
// }






import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pran_rfl_erp/app_data/models/company_model.dart';
import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';

import '../../app_data/models/user_info_model.dart';

class LoggedUserState {
  final UserInfoModel? userInfoModel;
  final CompanyModel? companyModel;

  const LoggedUserState({
    required this.userInfoModel,
    required this.companyModel,
  });

  LoggedUserState copyWith({
    UserInfoModel? userInfoModel,
    CompanyModel? companyModel,
    bool clearCompany = false,
    bool clearUser = false,
  }) {
    return LoggedUserState(
      userInfoModel: clearUser
          ? null
          : (userInfoModel ?? this.userInfoModel),
      companyModel: clearCompany
          ? null
          : (companyModel ?? this.companyModel),
    );
  }
}

class LoggedUserInfoCubit extends Cubit<LoggedUserState> {
  final LocalDataRepository _localRepo;

  // Prevent stale asynchronous reads from overwriting
  // the current user or selected company.
  int _stateRevision = 0;

  LoggedUserInfoCubit(this._localRepo)
      : super(
    const LoggedUserState(
      userInfoModel: null,
      companyModel: null,
    ),
  );

  /// Read the latest user and company from local storage.
  Future<void> checkLoggedUser() async {
    final int requestRevision = _stateRevision;

    try {
      final UserInfoModel? user =
      await _localRepo.getLoggedUser();

      final CompanyModel? company =
      await _localRepo.getCompany();

      if (isClosed ||
          requestRevision != _stateRevision) {
        return;
      }

      emit(
        LoggedUserState(
          userInfoModel: user,
          companyModel: company,
        ),
      );
    } catch (error) {
      if (isClosed ||
          requestRevision != _stateRevision) {
        return;
      }

      emit(
        const LoggedUserState(
          userInfoModel: null,
          companyModel: null,
        ),
      );
    }
  }

  /// Update logged-in user.
  void setLoggedUser({
    required UserInfoModel userInfoModel,
  }) {
    if (isClosed) return;

    _stateRevision++;

    emit(
      state.copyWith(
        userInfoModel: userInfoModel,
      ),
    );
  }

  /// Immediately update the selected company.
  void setCompany({
    required CompanyModel companyModel,
  }) {
    if (isClosed) return;

    _stateRevision++;

    emit(
      state.copyWith(
        companyModel: companyModel,
      ),
    );
  }

  /// Clear company from memory.
  void clearCompany() {
    if (isClosed) return;

    _stateRevision++;

    emit(
      state.copyWith(
        clearCompany: true,
      ),
    );
  }

  /// Clear logged-in user from memory.
  void clearLoggedUser() {
    if (isClosed) return;

    _stateRevision++;

    emit(
      state.copyWith(
        clearUser: true,
      ),
    );
  }

  /// Clear both user and company from memory.
  void clearSession() {
    if (isClosed) return;

    _stateRevision++;

    emit(
      const LoggedUserState(
        userInfoModel: null,
        companyModel: null,
      ),
    );
  }

  /// Clear saved company and update Cubit.
  Future<void> clearCompanyFromLocal() async {
    await _localRepo.clearCompanyFrmLocal();

    clearCompany();
  }
}
