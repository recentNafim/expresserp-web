import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:pran_rfl_erp/app_data/models/shift_data_response.dart';
import 'package:pran_rfl_erp/app_data/repositories/remote_data_repository/data_repo.dart';
import 'package:pran_rfl_erp/core/exceptions/api_exceptions.dart';

@immutable
sealed class ShiftDataEvent {}

final class GetShiftData extends ShiftDataEvent {
  GetShiftData();
}

final class ResetShiftData extends ShiftDataEvent {
  ResetShiftData();
}

@immutable
sealed class ShiftDataState {}

final class ShiftDataInitial extends ShiftDataState {}

final class ShiftDataLoading extends ShiftDataState {}

final class ShiftDataSuccess extends ShiftDataState {
  final List<ShiftData> shiftList;

  ShiftDataSuccess({required this.shiftList});
}

final class ShiftDataError extends ShiftDataState {
  final Object error;

  ShiftDataError({required this.error});
}

class ShiftDataBloc extends Bloc<ShiftDataEvent, ShiftDataState> {
  // ✅ IMPORTANT:
  // Shift list সব company/dynamic base URL বাদ দিয়ে সবসময় এই fixed API থেকে আসবে.
  static const String _shiftApiUrl =
      'https://e102.ideolive.com:8020/ords/rpro/batch/batchShift';

  List<ShiftData> _shiftList = <ShiftData>[];

  // DataRepo positional parameter রাখা হয়েছে যাতে project-এর existing
  // ShiftDataBloc(getService()) calls change করতে না হয়.
  ShiftDataBloc(DataRepo _) : super(ShiftDataInitial()) {
    on<GetShiftData>(_getShiftData);
    on<ResetShiftData>(_resetShiftData);
  }

  Future<void> _getShiftData(
    GetShiftData event,
    Emitter<ShiftDataState> emit,
  ) async {
    emit(ShiftDataLoading());

    try {
      debugPrint('==========================================');
      debugPrint('SHIFT API REQUEST');
      debugPrint('METHOD : POST');
      debugPrint('URL    : $_shiftApiUrl');
      debugPrint('==========================================');

      final http.Response response = await http.post(
        Uri.parse(_shiftApiUrl),
        headers: const <String, String>{
          'Accept': 'application/json',
        },
      );

      debugPrint('SHIFT HTTP STATUS: ${response.statusCode}');
      debugPrint('SHIFT RESPONSE: ${response.body}');

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          'Shift API HTTP ${response.statusCode}: ${response.reasonPhrase ?? 'Request failed'}',
        );
      }

      final ShiftDataResponse decodedRes =
          ShiftDataResponse.fromJson(response.body);

      if (decodedRes.statusCode != 200) {
        throw ApiDataException(
          decodedRes.message ?? 'Failed to load shift data',
        );
      }

      _shiftList = List<ShiftData>.from(
        decodedRes.shiftData ?? <ShiftData>[],
      );

      debugPrint('TOTAL SHIFT FOUND: ${_shiftList.length}');
      for (final ShiftData shift in _shiftList) {
        debugPrint(
          'SHIFT => '
          'name=${shift.shiftName}, '
          'from=${shift.fromShift}, '
          'to=${shift.toShift}, '
          'hr=${shift.totalShiftHr}',
        );
      }

      emit(
        ShiftDataSuccess(
          shiftList: List<ShiftData>.unmodifiable(_shiftList),
        ),
      );
    } catch (e) {
      debugPrint('SHIFT API ERROR: $e');
      emit(ShiftDataError(error: e));
    }
  }

  Future<void> _resetShiftData(
    ResetShiftData event,
    Emitter<ShiftDataState> emit,
  ) async {
    _shiftList = <ShiftData>[];
    emit(ShiftDataInitial());
  }
}
