

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class EnergyC4Screen extends StatefulWidget {
  const EnergyC4Screen({super.key, required this.fromName});

  static const String routeName = "ENERGY-C-4-SCREEN";
  static const String routePath = "/ENERGY-C-4-SCREEN";

  final String fromName;

  @override
  State<EnergyC4Screen> createState() => _EnergyC4Screen();
}

class _EnergyC4Screen extends State<EnergyC4Screen> {
  late UserInfoModel loggedUser;

  static const String _historyApiUrl =
      'https://ego.rflgroupbd.com:8077/ords/rpro/energy/record';

  bool _isLoading = false;
  String? _errorMessage;
  List<EnergyC4MachineHistoryGroup> _machines = [];

  @override
  void initState() {
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    super.initState();
    _loadMachineHistory();
  }

  Future<void> _loadMachineHistory() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await http.get(
        Uri.parse(_historyApiUrl),
        headers: const {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
      );

      final body = response.body.trim();

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception("HTTP ${response.statusCode}: $body");
      }

      if (body.isEmpty) {
        throw Exception("Empty response from server");
      }

      final lowerBody = body.toLowerCase();
      if (lowerBody.contains('<html') || lowerBody.contains('<!doctype html')) {
        throw Exception("Server returned HTML instead of JSON");
      }

      final decoded = jsonDecode(body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid response format");
      }

      final statusCode = decoded["status_code"];
      if (statusCode != 200) {
        throw Exception(
          (decoded["error_message"] ?? decoded["message"] ?? "Load failed")
              .toString(),
        );
      }

      final data = decoded["data"];
      if (data is! List) {
        throw Exception("Invalid data list");
      }

      final machines = data
          .whereType<Map>()
          .map(
            (e) => EnergyC4MachineHistoryGroup.fromJson(
          e.cast<String, dynamic>(),
        ),
      )
          .where((e) => e.machineNo.trim().isNotEmpty)
          .toList();

      machines.sort(
            (a, b) => a.machineName.toLowerCase().compareTo(
          b.machineName.toLowerCase(),
        ),
      );

      if (!mounted) return;

      setState(() {
        _machines = machines;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showMachineGraph(EnergyC4MachineHistoryGroup machine) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      builder: (_) => _MachineHistoryBottomSheet(machine: machine),
    );
  }

  Widget _miniTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 44, color: Colors.red),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: _loadMachineHistory,
                icon: const Icon(Icons.refresh),
                label: const Text("Retry"),
              ),
            ],
          ),
        ),
      );
    }

    if (_machines.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadMachineHistory,
        child: ListView(
          children: const [
            SizedBox(height: 180),
            Center(
              child: Text("No machine history found"),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadMachineHistory,
      child: ListView.separated(
        itemCount: _machines.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final machine = _machines[index];

          return InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => _showMachineGraph(machine),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.black12),
                boxShadow: const [
                  BoxShadow(
                    blurRadius: 8,
                    offset: Offset(0, 2),
                    color: Color(0x08000000),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.settings_input_component_outlined),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          machine.machineName.isEmpty
                              ? "Unnamed Machine"
                              : machine.machineName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Machine ID: ${machine.machineNo}",
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _miniTag("Readings: ${machine.history.length}"),
                            if (machine.unit.isNotEmpty)
                              _miniTag("Unit: ${machine.unit}"),
                            if (machine.latestReading != null)
                              _miniTag("Latest: ${machine.latestReadingText}"),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        child: _buildBody(),
      ),
      bottomNavigationBar: const UserDetailsWidget(),
    );
  }
}

class EnergyC4MachineHistoryGroup {
  final String machineNo;
  final String machineName;
  final String machineType;
  final String capacity;
  final String unit;
  final List<EnergyC4ReadingPoint> history;

  EnergyC4MachineHistoryGroup({
    required this.machineNo,
    required this.machineName,
    required this.machineType,
    required this.capacity,
    required this.unit,
    required this.history,
  });

  factory EnergyC4MachineHistoryGroup.fromJson(Map<String, dynamic> json) {
    final rawHistory = json["history"] ?? json["reading_list"];

    final historyList = (rawHistory is List)
        ? rawHistory
        .whereType<Map>()
        .map(
          (e) => EnergyC4ReadingPoint.fromJson(
        e.cast<String, dynamic>(),
      ),
    )
        .toList()
        : <EnergyC4ReadingPoint>[];

    historyList.sort((a, b) {
      final aDate = a.createdAtGraphDate;
      final bDate = b.createdAtGraphDate;
      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return -1;
      if (bDate == null) return 1;
      return aDate.compareTo(bDate);
    });

    return EnergyC4MachineHistoryGroup(
      machineNo: (json["machine_no"] ?? "").toString().trim(),
      machineName: (json["machine_name"] ?? "").toString().trim(),
      machineType: (json["machine_type"] ?? "").toString().trim(),
      capacity: (json["capacity"] ?? "").toString().trim(),
      unit: (json["unit"] ?? "").toString().trim(),
      history: historyList,
    );
  }

  double? get latestReading =>
      history.isEmpty ? null : history.last.readingValue;

  String get latestReadingText {
    final value = latestReading;
    if (value == null) return "-";
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2);
  }
}

class EnergyC4ReadingPoint {
  final double readingValue;
  final String entryBy;
  final String createdAt;
  final String createdAtGraph;

  EnergyC4ReadingPoint({
    required this.readingValue,
    required this.entryBy,
    required this.createdAt,
    required this.createdAtGraph,
  });

  factory EnergyC4ReadingPoint.fromJson(Map<String, dynamic> json) {
    return EnergyC4ReadingPoint(
      readingValue: _toDouble(json["reading_value"]),
      entryBy: (json["entry_by"] ?? "").toString().trim(),
      createdAt: (json["created_at"] ?? "").toString().trim(),
      createdAtGraph: (json["created_at_graph"] ?? "").toString().trim(),
    );
  }

  DateTime? get createdAtGraphDate {
    final raw = createdAtGraph.trim();
    if (raw.isEmpty) return null;
    return DateTime.tryParse(raw.replaceFirst(' ', 'T'));
  }

  String get readingText {
    if (readingValue == readingValue.roundToDouble()) {
      return readingValue.toInt().toString();
    }
    return readingValue.toStringAsFixed(2);
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString().trim()) ?? 0;
  }
}

class _MachineHistoryBottomSheet extends StatelessWidget {
  const _MachineHistoryBottomSheet({required this.machine});

  final EnergyC4MachineHistoryGroup machine;

  @override
  Widget build(BuildContext context) {
    final history = machine.history;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final trackballBehavior = TrackballBehavior(
      enable: true,
      activationMode: ActivationMode.singleTap,
      lineType: TrackballLineType.vertical,
      tooltipDisplayMode: TrackballDisplayMode.floatAllPoints,
      shouldAlwaysShow: false,
      tooltipSettings: const InteractiveTooltip(
        enable: true,
        canShowMarker: true,
      ),
      builder: (BuildContext context, TrackballDetails details) {
        final pointIndex = details.pointIndex;
        if (pointIndex == null || pointIndex < 0 || pointIndex >= history.length) {
          return const SizedBox.shrink();
        }

        final item = history[pointIndex];

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            "${item.readingText}\n${item.createdAtGraph}",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      },
    );

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.82,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    machine.machineName.isEmpty
                        ? "Machine History"
                        : machine.machineName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              "Machine ID: ${machine.machineNo}",
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _sheetChip("Readings", "${history.length}"),
                if (machine.machineType.isNotEmpty)
                  _sheetChip("Type", machine.machineType),
                if (machine.capacity.isNotEmpty)
                  _sheetChip("Capacity", machine.capacity),
                if (machine.unit.isNotEmpty)
                  _sheetChip("Unit", machine.unit),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: history.isEmpty
                  ? const Center(
                child: Text("No reading history found"),
              )
                  : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Time wise reading graph",
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(8, 12, 12, 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.black12),
                        color: Colors.white,
                      ),
                      child: SfCartesianChart(
                        plotAreaBorderWidth: 0,
                        trackballBehavior: trackballBehavior,
                        primaryXAxis: DateTimeAxis(
                          title: const AxisTitle(
                            text: 'Time',
                            textStyle: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                          labelIntersectAction:
                          AxisLabelIntersectAction.rotate45,
                          majorGridLines: const MajorGridLines(width: 0),
                          edgeLabelPlacement: EdgeLabelPlacement.shift,
                        ),
                        primaryYAxis: NumericAxis(
                          title: const AxisTitle(
                            text: 'Reading',
                            textStyle: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                          majorGridLines: MajorGridLines(
                            width: 0.6,
                            color: Colors.grey.shade300,
                          ),
                          axisLine: const AxisLine(width: 0),
                        ),
                        series: <CartesianSeries<EnergyC4ReadingPoint, DateTime>>[
                          LineSeries<EnergyC4ReadingPoint, DateTime>(
                            dataSource: history
                                .where((e) => e.createdAtGraphDate != null)
                                .toList(),
                            xValueMapper: (item, _) => item.createdAtGraphDate!,
                            yValueMapper: (item, _) => item.readingValue,
                            color: Colors.green,
                            width: 3,
                            markerSettings: MarkerSettings(
                              isVisible: history.length <= 15,
                            ),
                            dataLabelSettings: const DataLabelSettings(
                              isVisible: false,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    "Reading history",
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.separated(
                      itemCount: history.length,
                      separatorBuilder: (_, __) =>
                      const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final item = history[index];
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.black12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.createdAt.isEmpty
                                      ? item.createdAtGraph
                                      : item.createdAt,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                item.readingText,
                                style: TextStyle(
                                  color: primaryColor,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _sheetChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(999),
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 12, color: Colors.black87),
          children: [
            TextSpan(
              text: "$label: ",
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}