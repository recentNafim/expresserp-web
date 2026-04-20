// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:pran_rfl_erp/app_data/models/grn_po_list_response.dart';
// import 'package:pran_rfl_erp/app_data/repositories/remote_data_repository/data_repo.dart';
//
// @immutable
// sealed class GrnPOListEvent {}
//
// final class GrnPOListGet extends GrnPOListEvent {
//   final String jobOrderNo;
//   GrnPOListGet({required this.jobOrderNo});
// }
//
// @immutable
// sealed class GrnPOListState {}
//
// final class GrnPOListInitial extends GrnPOListState {}
//
// final class GrnPOListLoading extends GrnPOListState {}
//
// final class GrnPOListSuccess extends GrnPOListState {
//   final List<GrnPO> grnPOList;
//
//   GrnPOListSuccess({required this.grnPOList});
// }
//
// final class GrnPOListError extends GrnPOListState {
//   final Object error;
//
//   GrnPOListError({required this.error});
// }
//
// class GrnPOListBloc extends Bloc<GrnPOListEvent, GrnPOListState> {
//   final DataRepo _dataService;
//   List<GrnPO> _grnPOList = [];
//   GrnPOListBloc(this._dataService) : super(GrnPOListInitial()) {
//     on<GrnPOListGet>((event, emit) async {
//       emit(GrnPOListLoading());
//       try {
//         var response =
//             await _dataService.getGrnPOList(Ou: event.jobOrderNo);
//         _grnPOList.clear();
//         _grnPOList = response;
//         emit(GrnPOListSuccess(grnPOList: _grnPOList));
//       } catch (e) {
//         emit(GrnPOListError(error: e));
//       }
//     });
//   }
// }










import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pran_rfl_erp/app_data/models/grn_po_list_response.dart';
import 'package:pran_rfl_erp/app_data/repositories/remote_data_repository/data_repo.dart';

@immutable
sealed class GrnPOListEvent {}

final class GrnPOListGet extends GrnPOListEvent {
  final int orgId;
  final int P_ORGANIZATION_ID;
  GrnPOListGet({required this.orgId,required this.P_ORGANIZATION_ID});
}

@immutable
sealed class GrnPOListState {}

final class GrnPOListInitial extends GrnPOListState {}

final class GrnPOListLoading extends GrnPOListState {}

final class GrnPOListSuccess extends GrnPOListState {
  final List<GrnPO> grnPOList;

  GrnPOListSuccess({required this.grnPOList});
}

final class GrnPOListError extends GrnPOListState {
  final Object error;

  GrnPOListError({required this.error});
}

class GrnPOListBloc extends Bloc<GrnPOListEvent, GrnPOListState> {
  final DataRepo _dataService;
  List<GrnPO> _grnPOList = [];

  GrnPOListBloc(this._dataService) : super(GrnPOListInitial()) {
    on<GrnPOListGet>((event, emit) async {
      emit(GrnPOListLoading());
      try {
        var response = await _dataService.getGrnPOList(
          Ou: event.orgId.toString(),
          P_ORGANIZATION_ID: event.P_ORGANIZATION_ID.toString(),

        );

        _grnPOList.clear();
        _grnPOList = response;
        emit(GrnPOListSuccess(grnPOList: _grnPOList));
      } catch (e) {
        emit(GrnPOListError(error: e));
      }
    });
  }
}



