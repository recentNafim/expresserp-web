


import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

/// =========================
/// EVENT
/// =========================
abstract class EnergyMachineEvent {}

class GetEnergyMachines extends EnergyMachineEvent {
  GetEnergyMachines({this.searchText});

  final String? searchText;
}

/// =========================
/// STATE
/// =========================
abstract class EnergyMachineState {}

class EnergyMachineInitial extends EnergyMachineState {}

class EnergyMachineLoading extends EnergyMachineState {}

class EnergyMachineSuccess extends EnergyMachineState {
  EnergyMachineSuccess(this.machines);

  final List<EnergyMachine> machines;
}

class EnergyMachineFailure extends EnergyMachineState {
  EnergyMachineFailure(this.message);

  final String message;
}

/// =========================
/// BLOC
/// =========================
class EnergyMachineBloc
    extends Bloc<EnergyMachineEvent, EnergyMachineState> {
  EnergyMachineBloc() : super(EnergyMachineInitial()) {
    on<GetEnergyMachines>(_getEnergyMachines);
  }

  static const String machineApiUrl =
      'https://ego.rflgroupbd.com:8077/ords/rpro/energy/consumtion';

  Future<void> _getEnergyMachines(
      GetEnergyMachines event,
      Emitter<EnergyMachineState> emit,
      ) async {
    emit(EnergyMachineLoading());

    try {
      final uri = Uri.parse(machineApiUrl).replace(
        queryParameters: {
          if (event.searchText != null && event.searchText!.trim().isNotEmpty)
            'l_search_text': event.searchText!.trim(),
        },
      );

      final response = await http.get(
        uri,
        headers: const {
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        emit(
          EnergyMachineFailure(
            'Machine API failed (${response.statusCode})',
          ),
        );
        return;
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        emit(EnergyMachineFailure('Invalid API response format'));
        return;
      }

      final parsed = EnergyMachineResponse.fromJson(decoded);

      emit(EnergyMachineSuccess(parsed.data));
    } on TimeoutException {
      emit(EnergyMachineFailure('Request timeout'));
    } catch (e) {
      emit(EnergyMachineFailure(e.toString()));
    }
  }
}

/// =========================
/// RESPONSE MODEL
/// =========================
class EnergyMachineResponse {
  EnergyMachineResponse({
    required this.data,
  });

  final List<EnergyMachine> data;

  factory EnergyMachineResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];

    if (rawData is! List) {
      return EnergyMachineResponse(data: []);
    }

    return EnergyMachineResponse(
      data: rawData
          .whereType<Map>()
          .map(
            (e) => EnergyMachine.fromJson(
          Map<String, dynamic>.from(e),
        ),
      )
          .toList(),
    );
  }
}

/// =========================
/// MACHINE MODEL
/// =========================
class EnergyMachine {
  EnergyMachine({
    required this.sl,
    required this.machineName,
    required this.machineNo,
    required this.machineType,
    required this.outputUnit,
    required this.location,
    required this.businessUnit,
    required this.sectionName,
    required this.machineCode,
    required this.manualId,
    required this.machineSize,
    required this.isSmart,
    required this.isActive,
    required this.responsiblePerson,
    required this.isOeeEnable,
    required this.machineSerialNo,
    required this.createdAt,
  });

  final int? sl;
  final String machineName;
  final String machineNo;
  final String machineType;
  final String outputUnit;
  final String location;
  final String businessUnit;
  final String sectionName;
  final String machineCode;
  final String manualId;
  final String machineSize;
  final String isSmart;
  final String isActive;
  final String responsiblePerson;
  final String isOeeEnable;
  final String machineSerialNo;
  final String createdAt;

  factory EnergyMachine.fromJson(Map<String, dynamic> json) {
    final slText = _string(json['sl']);

    return EnergyMachine(
      sl: _intVal(json['sl']),
      machineName: _string(json['machine_name']),

      // machine no = sl
      machineNo: slText,

      machineType: _string(json['machine_type']),
      outputUnit: _string(json['output_unit']),
      location: _string(json['location']),
      businessUnit: _string(json['business_unit']),
      sectionName: _string(json['section_name']),
      machineCode: _string(json['machine_code']),
      manualId: _string(json['manual_id']),
      machineSize: _string(json['machine_size']),
      isSmart: _string(json['is_smart']),
      isActive: _string(json['is_active']),
      responsiblePerson: _string(json['responsible_person']),
      isOeeEnable: _string(json['is_oee_enable']),
      machineSerialNo: _string(json['machine_serial_no']),
      createdAt: _string(json['created_at']),
    );
  }

  static String _string(dynamic value) {
    if (value == null) return '';
    return value.toString().trim();
  }

  static int? _intVal(dynamic value) {
    if (value == null) return null;
    return int.tryParse(value.toString().trim());
  }

  String get slText => sl?.toString() ?? '';

  String get displayText {
    final name = machineName.trim();
    final no = machineNo.trim();

    if (name.isNotEmpty && no.isNotEmpty) {
      return '$name ($no)';
    }
    if (name.isNotEmpty) return name;
    if (no.isNotEmpty) return no;
    return 'Unknown Machine';
  }

  // search by machine name, machine no, sl, type, unit
  String get searchText => [
    machineName,
    machineNo,
    slText,
    machineType,
    outputUnit,
    location,
    businessUnit,
    sectionName,
    machineCode,
  ].join(' ').toLowerCase();

  @override
  String toString() => displayText;
}