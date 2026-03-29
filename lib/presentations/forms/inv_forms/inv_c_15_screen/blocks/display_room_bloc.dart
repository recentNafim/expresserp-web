

import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/display_room.dart';
import '../widgets/dispaly_room_service.dart';

abstract class DisplayRoomEvent {}

class DisplayRoomSelect extends DisplayRoomEvent {
  final DisplayRoom value;
  DisplayRoomSelect({required this.value});
}

class DisplayRoomFetch extends DisplayRoomEvent {}


class DisplayRoomBloc extends Bloc<DisplayRoomEvent, DisplayRoomState> {
  final DisplayRoomService service;

  DisplayRoomBloc(this.service) : super(const DisplayRoomState()) {
    on<DisplayRoomFetch>(_onFetch);
    on<DisplayRoomSelect>(_onSelect);
  }

  Future<void> _onFetch(
      DisplayRoomFetch event,
      Emitter<DisplayRoomState> emit,
      ) async {
    emit(state.copyWith(
      isLoading: true,
      isSuccess: false,
      clearError: true,
    ));
    try {
      final list = await service.fetchRooms();
      emit(state.copyWith(
        isLoading: false,
        isSuccess: true,
        rooms: list,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        isSuccess: false,
        error: e.toString(),
      ));
    }
  }

  void _onSelect(DisplayRoomSelect event, Emitter<DisplayRoomState> emit) {
    emit(state.copyWith(selected: event.value));
  }
}


class DisplayRoomState {
  final bool isLoading;
  final bool isSuccess;
  final String? error;
  final List<DisplayRoom> rooms;
  final DisplayRoom? selected;

  const DisplayRoomState({
    this.isLoading = false,
    this.isSuccess = false,
    this.error,
    this.rooms = const [],
    this.selected,
  });

  DisplayRoomState copyWith({
    bool? isLoading,
    bool? isSuccess,
    String? error,
    List<DisplayRoom>? rooms,
    DisplayRoom? selected,
    bool clearError = false,
  }) {
    return DisplayRoomState(
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      error: clearError ? null : (error ?? this.error),
      rooms: rooms ?? this.rooms,
      selected: selected ?? this.selected,
    );
  }
}
