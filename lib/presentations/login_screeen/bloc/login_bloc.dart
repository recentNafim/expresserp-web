// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_data/repositories/remote_data_repository/data_repo.dart';
//
// @immutable
// sealed class LoginEvent {}
//
// final class Login extends LoginEvent {
//   final String staffId;
//   final String password;
//
//   Login({required this.staffId, required this.password});
// }
//
// final class Logout extends LoginEvent {}
//
// @immutable
// sealed class LoginState {}
//
// final class LoginInitial extends LoginState {}
//
// final class LoginLoading extends LoginState {}
//
// final class LoginSuccess extends LoginState {
//   final UserInfoModel userInfoModel;
//
//   LoginSuccess({required this.userInfoModel});
// }
//
// final class LoginError extends LoginState {
//   final Object error;
//
//   LoginError({required this.error});
// }
//
// class LoginBloc extends Bloc<LoginEvent, LoginState> {
//   final DataRepo _dataService;
//   LoginBloc(this._dataService) : super(LoginInitial()) {
//     on<Login>((event, emit) async {
//       emit(LoginLoading());
//       try {
//         var response = await _dataService.authenticate(
//           userid: event.staffId,//.toString(),
//           passw: event.password,
//         );
//         var user = UserInfoModel(
//           userId: response.userId!,
//           userName: response.userName!,
//           mobileNo: response.mobileNo!,
//           userDesg: response.userDesg!,
//           userDept: response.userDept!,
//         );
//         await _dataService.saveUserToLocal(
//           userInfoModel: user,
//         );
//         emit(
//           LoginSuccess(
//             userInfoModel: user,
//           ),
//         );
//       } catch (e) {
//         emit(LoginError(error: e));
//       }
//     });
//     on<Logout>((event, emit) async {
//       emit(LoginLoading());
//       try {
//         await _dataService.clearUserFrmLocal();
//         emit(LoginInitial());
//       } catch (e) {
//         emit(LoginError(error: e));
//       }
//     });
//   }
// }



import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_notification_helper/firebase_notification_helper.dart';

import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/repositories/remote_data_repository/data_repo.dart';

@immutable
sealed class LoginEvent {}

final class Login extends LoginEvent {
  final String staffId;
  final String password;

  Login({
    required this.staffId,
    required this.password,
  });
}

final class Logout extends LoginEvent {}

@immutable
sealed class LoginState {}

final class LoginInitial extends LoginState {}

final class LoginLoading extends LoginState {}

final class LoginSuccess extends LoginState {
  final UserInfoModel userInfoModel;

  LoginSuccess({
    required this.userInfoModel,
  });
}

final class LoginError extends LoginState {
  final Object error;

  LoginError({
    required this.error,
  });
}

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final DataRepo _dataService;

  LoginBloc(this._dataService) : super(LoginInitial()) {
    // =============================================================
    // LOGIN
    // =============================================================
    on<Login>((event, emit) async {
      emit(LoginLoading());

      try {
        // =========================================================
        // 1. LOGIN API
        // =========================================================
        final response = await _dataService.authenticate(
          userid: event.staffId,
          passw: event.password,
        );

        // =========================================================
        // 2. CREATE USER MODEL
        // =========================================================
        final user = UserInfoModel(
          userId: response.userId!,
          userName: response.userName!,
          mobileNo: response.mobileNo!,
          userDesg: response.userDesg!,
          userDept: response.userDept!,
        );

        // =========================================================
        // 3. SAVE USER LOCALLY
        // =========================================================
        await _dataService.saveUserToLocal(
          userInfoModel: user,
        );

        // =========================================================
        // 4. LOGIN SUCCESS হওয়ার পরে FCM TOKEN নেবে
        // =========================================================
        try {
          final String? fcmToken =
          await FirebaseNotificationHelper.getToken();

          debugPrint('');
          debugPrint('==============================================');
          debugPrint('FCM TOKEN AFTER LOGIN');
          debugPrint('USER ID   : ${event.staffId}');
          debugPrint('FCM TOKEN : $fcmToken');
          debugPrint('==============================================');

          // =======================================================
          // 5. TOKEN পাওয়া গেলে PUT API CALL
          // =======================================================
          if (fcmToken != null && fcmToken.trim().isNotEmpty) {
            const String fcmApiUrl =
                'https://e501.sihirbox.com:8071/ords/rpro/batch/login';

            final Map<String, dynamic> requestBody = {
              'userid': event.staffId,
              'fcm_token': fcmToken,
            };

            debugPrint('');
            debugPrint('==============================================');
            debugPrint('FCM TOKEN UPDATE API CALL');
            debugPrint('URL     : $fcmApiUrl');
            debugPrint('METHOD  : PUT');
            debugPrint('BODY    : ${jsonEncode(requestBody)}');
            debugPrint('==============================================');

            // =====================================================
            // HTTP PUT
            // =====================================================
            final http.Response fcmResponse = await http.put(
              Uri.parse(fcmApiUrl),
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
              body: jsonEncode(requestBody),
            );

            debugPrint('');
            debugPrint('==============================================');
            debugPrint('FCM TOKEN UPDATE RESPONSE');
            debugPrint('STATUS CODE : ${fcmResponse.statusCode}');
            debugPrint('RESPONSE    : ${fcmResponse.body}');
            debugPrint('==============================================');

            // =====================================================
            // CHECK RESPONSE
            // =====================================================
            if (fcmResponse.statusCode >= 200 &&
                fcmResponse.statusCode < 300) {
              debugPrint(
                '✅ FCM token updated successfully for ${event.staffId}',
              );
            } else {
              debugPrint(
                '❌ FCM token update failed. '
                    'Status: ${fcmResponse.statusCode}',
              );
            }
          } else {
            debugPrint(
              '⚠️ FCM token null/empty. PUT API call করা হয়নি.',
            );
          }
        } catch (e, stackTrace) {
          // =======================================================
          // IMPORTANT:
          // FCM token/API fail হলেও user login fail করবে না
          // =======================================================
          debugPrint('');
          debugPrint('==============================================');
          debugPrint('❌ FCM TOKEN UPDATE ERROR');
          debugPrint('ERROR: $e');
          debugPrint('==============================================');

          debugPrintStack(
            stackTrace: stackTrace,
          );
        }

        // =========================================================
        // 6. LOGIN SUCCESS
        // =========================================================
        emit(
          LoginSuccess(
            userInfoModel: user,
          ),
        );
      } catch (e) {
        emit(
          LoginError(
            error: e,
          ),
        );
      }
    });

    // =============================================================
    // LOGOUT
    // =============================================================
    on<Logout>((event, emit) async {
      emit(LoginLoading());

      try {
        await _dataService.clearUserFrmLocal();

        emit(LoginInitial());
      } catch (e) {
        emit(
          LoginError(
            error: e,
          ),
        );
      }
    });
  }
}
