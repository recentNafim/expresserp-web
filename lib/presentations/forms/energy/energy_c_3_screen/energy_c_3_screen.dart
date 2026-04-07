//
//
//
// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:mobile_scanner/mobile_scanner.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
//
// import '../../../../core/utils/healper_functions.dart';
//
// class EnergyC3Screen extends StatefulWidget {
//   const EnergyC3Screen({super.key, required this.fromName});
//
//   static const String routeName = "ENERGY-C-3-SCREEN";
//   static const String routePath = "/ENERGY-C-3-SCREEN";
//
//   final String fromName;
//
//   @override
//   State<EnergyC3Screen> createState() => _EnergyC3Screen();
// }
//
// class _EnergyC3Screen extends State<EnergyC3Screen> {
//   late UserInfoModel loggedUser;
//
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//   final TextEditingController _readingController = TextEditingController();
//
//   final MobileScannerController _scannerController = MobileScannerController();
//
//   bool _isSaving = false;
//   bool _isFetchingMachine = false;
//
//   String _rawQrData = "";
//   Map<String, dynamic>? _machineData;
//
//   @override
//   void initState() {
//     super.initState();
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//   }
//
//   @override
//   void dispose() {
//     _readingController.dispose();
//     _scannerController.dispose();
//     super.dispose();
//   }
//
//   Future<void> _scanMachineQr() async {
//     if (_isFetchingMachine) return;
//
//     final scanned = await buildScanner(context, _scannerController);
//     if (!mounted) return;
//
//     final raw = (scanned ?? '').toString().trim();
//     if (raw.isEmpty) return;
//
//     setState(() => _isFetchingMachine = true);
//
//     try {
//       debugPrint("RAW QR => $raw");
//
//       final parsed = _parseQrData(raw);
//
//       if (parsed == null) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text("Invalid machine QR code"),
//             backgroundColor: Colors.red,
//           ),
//         );
//         return;
//       }
//
//       setState(() {
//         _rawQrData = raw;
//         _machineData = parsed;
//       });
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Machine QR scanned successfully"),
//           backgroundColor: Colors.green,
//         ),
//       );
//     } catch (e) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("QR scan failed: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       if (mounted) {
//         setState(() => _isFetchingMachine = false);
//       }
//     }
//   }
//
//   Map<String, dynamic>? _parseQrData(String raw) {
//     try {
//       final decoded = jsonDecode(raw);
//
//       if (decoded is Map<String, dynamic>) {
//         final machineNo = (decoded["machineNo"] ?? "").toString().trim();
//         final machineName = (decoded["machineName"] ?? "").toString().trim();
//         final type = (decoded["type"] ?? "").toString().trim();
//         final capacity = (decoded["capacity"] ?? "").toString().trim();
//         final unit = (decoded["unit"] ?? "").toString().trim();
//
//         if (machineNo.isEmpty &&
//             machineName.isEmpty &&
//             type.isEmpty &&
//             capacity.isEmpty) {
//           return null;
//         }
//
//         return {
//           "machine_no": machineNo,
//           "machine_name": machineName,
//           "type": type,
//           "capacity": capacity,
//           "unit": unit,
//           "is_api_enabled":
//           (decoded["isApiEnabled"] ?? "").toString().trim(),
//           "api_url": (decoded["apiUrl"] ?? "").toString().trim(),
//           "entry_by": (decoded["entryBy"] ?? "").toString().trim(),
//           "print_date": (decoded["printDate"] ?? "").toString().trim(),
//         };
//       }
//
//       return null;
//     } catch (e) {
//       debugPrint("QR parse failed => $e");
//       return null;
//     }
//   }
//
//   String _value(String key, {String fallback = "-"}) {
//     final val = _machineData?[key];
//     if (val == null) return fallback;
//     final text = val.toString().trim();
//     return text.isEmpty ? fallback : text;
//   }
//
//   String _safeLoggedUserValue(List<String> keys, {String fallback = ""}) {
//     try {
//       final jsonMap = loggedUser.toJson();
//       for (final key in keys) {
//         final val = jsonMap[key];
//         if (val != null && val.toString().trim().isNotEmpty) {
//           return val.toString().trim();
//         }
//       }
//       return fallback;
//     } catch (_) {
//       return fallback;
//     }
//   }
//
//   Future<void> _saveReading() async {
//     if (!_formKey.currentState!.validate()) return;
//
//     if (_machineData == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please scan machine QR first"),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }
//
//     setState(() => _isSaving = true);
//
//     try {
//       final payload = {
//         "machine_no": _value("machine_no", fallback: ""),
//         "machine_name": _value("machine_name", fallback: ""),
//         "type": _value("type", fallback: ""),
//         "capacity": _value("capacity", fallback: ""),
//         "unit": _value("unit", fallback: ""),
//         "reading": _readingController.text.trim(),
//         "scanned_qr_data": _rawQrData,
//         "entry_by":
//         _safeLoggedUserValue(["USER_ID", "userid", "user_id", "ID"]),
//       };
//
//       debugPrint("ENERGY C3 SAVE PAYLOAD => ${jsonEncode(payload)}");
//
//       // TODO: API call here
//
//       if (!mounted) return;
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Reading saved successfully"),
//           backgroundColor: Colors.green,
//         ),
//       );
//
//       setState(() {
//         _readingController.clear();
//         _rawQrData = "";
//         _machineData = null;
//       });
//     } catch (e) {
//       if (!mounted) return;
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Save failed: $e"),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       if (mounted) {
//         setState(() => _isSaving = false);
//       }
//     }
//   }
//
//   void _resetScan() {
//     setState(() {
//       _rawQrData = "";
//       _machineData = null;
//       _readingController.clear();
//     });
//   }
//
//   Widget _compactInfoBox({
//     required String title,
//     required String value,
//   }) {
//     return Expanded(
//       child: Container(
//         constraints: const BoxConstraints(minHeight: 72),
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//         decoration: BoxDecoration(
//           color: Colors.grey.shade50,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: Colors.black12),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text(
//               title,
//               style: TextStyle(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w700,
//                 color: Colors.grey.shade700,
//               ),
//             ),
//             const SizedBox(height: 6),
//             Text(
//               value,
//               maxLines: 2,
//               overflow: TextOverflow.ellipsis,
//               style: const TextStyle(
//                 fontSize: 14,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.black87,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildMachineInfoCard() {
//     if (_machineData == null) return const SizedBox.shrink();
//
//     final capacity = _value("capacity");
//     final unit = _value("unit", fallback: "");
//     final capacityText = unit.trim().isEmpty || unit == "-"
//         ? capacity
//         : "$capacity $unit";
//
//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(14),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(14),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               "Machine Information",
//               style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 _compactInfoBox(
//                   title: "Machine No",
//                   value: _value("machine_no"),
//                 ),
//                 const SizedBox(width: 10),
//                 _compactInfoBox(
//                   title: "Machine Name",
//                   value: _value("machine_name"),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 10),
//             Row(
//               children: [
//                 _compactInfoBox(
//                   title: "Type",
//                   value: _value("type"),
//                 ),
//                 const SizedBox(width: 10),
//                 _compactInfoBox(
//                   title: "Capacity",
//                   value: capacityText,
//                 ),
//               ],
//             ),
//             const SizedBox(height: 10),
//             Align(
//               alignment: Alignment.centerRight,
//               child: TextButton.icon(
//                 onPressed: _resetScan,
//                 icon: const Icon(Icons.refresh),
//                 label: const Text("Reset"),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildReadingSection() {
//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(14),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(14),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               "Enter Machine Reading",
//               style: Theme.of(context).textTheme.titleMedium?.copyWith(
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//             const SizedBox(height: 12),
//             TextFormField(
//               controller: _readingController,
//               keyboardType: const TextInputType.numberWithOptions(decimal: true),
//               decoration: InputDecoration(
//                 labelText: "Machine Reading",
//                 hintText: "Enter current reading",
//                 prefixIcon: const Icon(Icons.edit_note),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//               validator: (value) {
//                 final v = (value ?? '').trim();
//                 if (v.isEmpty) return "Reading is required";
//                 final reading = double.tryParse(v);
//                 if (reading == null) return "Enter valid numeric reading";
//                 if (reading < 0) return "Reading cannot be negative";
//                 return null;
//               },
//             ),
//             const SizedBox(height: 14),
//             SizedBox(
//               width: double.infinity,
//               height: 48,
//               child: ElevatedButton.icon(
//                 onPressed: _isSaving ? null : _saveReading,
//                 icon: _isSaving
//                     ? const SizedBox(
//                   height: 18,
//                   width: 18,
//                   child: CircularProgressIndicator(strokeWidth: 2),
//                 )
//                     : const Icon(Icons.save),
//                 label: Text(_isSaving ? "Saving..." : "Save",style: TextStyle(color: Colors.white),),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: CommonAppBar(appBartitle: widget.fromName),
//       body: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
//         child: Form(
//           key: _formKey,
//           child: ListView(
//             children: [
//               Row(
//                 children: [
//                   Expanded(
//                     child: ReadQrWidget(
//                       qrType:
//                       _isFetchingMachine ? "Fetching..." : "Machine QR",
//                       onPressed:
//                       _isFetchingMachine ? null : _scanMachineQr,
//                     ),
//                   ),
//                 ],
//               ),
//               if (_machineData != null) ...[
//                 const SizedBox(height: 12),
//                 _buildMachineInfoCard(),
//                 const SizedBox(height: 12),
//                 _buildReadingSection(),
//               ],
//             ],
//           ),
//         ),
//       ),
//       bottomNavigationBar: const UserDetailsWidget(),
//     );
//   }
// }










import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

import '../../../../core/utils/healper_functions.dart';

class EnergyC3Screen extends StatefulWidget {
  const EnergyC3Screen({super.key, required this.fromName});

  static const String routeName = "ENERGY-C-3-SCREEN";
  static const String routePath = "/ENERGY-C-3-SCREEN";

  final String fromName;

  @override
  State<EnergyC3Screen> createState() => _EnergyC3Screen();
}

class _EnergyC3Screen extends State<EnergyC3Screen> {
  late UserInfoModel loggedUser;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _readingController = TextEditingController();

  final MobileScannerController _scannerController = MobileScannerController();

  static const String _saveApiUrl =
      'https://ego.rflgroupbd.com:8077/ords/rpro/energy/record';

  bool _isSaving = false;
  bool _isFetchingMachine = false;

  String _rawQrData = "";
  Map<String, dynamic>? _machineData;

  @override
  void initState() {
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    super.initState();
  }

  @override
  void dispose() {
    _readingController.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _scanMachineQr() async {
    if (_isFetchingMachine) return;

    final scanned = await buildScanner(context, _scannerController);
    if (!mounted) return;

    final raw = (scanned ?? '').toString().trim();
    if (raw.isEmpty) return;

    setState(() => _isFetchingMachine = true);

    try {
      debugPrint("RAW QR => $raw");

      final parsed = _parseQrData(raw);

      if (parsed == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Invalid machine QR code"),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      setState(() {
        _rawQrData = raw;
        _machineData = parsed;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Machine QR scanned successfully"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("QR scan failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isFetchingMachine = false);
      }
    }
  }

  Map<String, dynamic>? _parseQrData(String raw) {
    try {
      final decoded = jsonDecode(raw);

      if (decoded is Map<String, dynamic>) {
        final machineNo = (decoded["machineNo"] ?? "").toString().trim();
        final machineName = (decoded["machineName"] ?? "").toString().trim();
        final type = (decoded["type"] ?? "").toString().trim();
        final capacity = (decoded["capacity"] ?? "").toString().trim();
        final unit = (decoded["unit"] ?? "").toString().trim();

        if (machineNo.isEmpty &&
            machineName.isEmpty &&
            type.isEmpty &&
            capacity.isEmpty) {
          return null;
        }

        return {
          "machine_no": machineNo,
          "machine_name": machineName,
          "type": type,
          "capacity": capacity,
          "unit": unit,
          "is_api_enabled":
          (decoded["isApiEnabled"] ?? "").toString().trim(),
          "api_url": (decoded["apiUrl"] ?? "").toString().trim(),
          "entry_by": (decoded["entryBy"] ?? "").toString().trim(),
          "print_date": (decoded["printDate"] ?? "").toString().trim(),
        };
      }

      return null;
    } catch (e) {
      debugPrint("QR parse failed => $e");
      return null;
    }
  }

  String _value(String key, {String fallback = "-"}) {
    final val = _machineData?[key];
    if (val == null) return fallback;
    final text = val.toString().trim();
    return text.isEmpty ? fallback : text;
  }

  Future<void> _saveReading() async {
    if (!_formKey.currentState!.validate()) return;

    if (_machineData == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please scan machine QR first"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final payload = {
        "machine_no": _value("machine_no", fallback: ""),
        "machine_name": _value("machine_name", fallback: ""),
        "type": _value("type", fallback: ""),
        "capacity": _value("capacity", fallback: ""),
        "unit": _value("unit", fallback: ""),
        "reading": _readingController.text.trim(),
        "entry_by": loggedUser.userId.toString(),
      };

      debugPrint("ENERGY C3 SAVE PAYLOAD => ${jsonEncode(payload)}");

      final response = await http.post(
        Uri.parse(_saveApiUrl),
        headers: const {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(payload),
      );

      debugPrint("ENERGY C3 SAVE STATUS => ${response.statusCode}");
      debugPrint("ENERGY C3 SAVE BODY => ${response.body}");

      final responseBody = response.body.trim();

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception("HTTP ${response.statusCode}: $responseBody");
      }

      if (responseBody.isEmpty) {
        throw Exception("Empty response from server");
      }

      final lowerBody = responseBody.toLowerCase();
      if (lowerBody.contains('<html') || lowerBody.contains('<!doctype html')) {
        throw Exception("Server returned HTML instead of JSON");
      }

      final decoded = jsonDecode(responseBody);

      if (decoded is! Map<String, dynamic>) {
        throw Exception("Invalid response format");
      }

      final statusCode = decoded["status_code"];
      if (statusCode != 200) {
        throw Exception(
          (decoded["error_message"] ?? decoded["message"] ?? "Save failed")
              .toString(),
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Reading saved successfully"),
          backgroundColor: Colors.green,
        ),
      );

      setState(() {
        _readingController.clear();
        _rawQrData = "";
        _machineData = null;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Save failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _resetScan() {
    setState(() {
      _rawQrData = "";
      _machineData = null;
      _readingController.clear();
    });
  }

  Widget _compactInfoBox({
    required String title,
    required String value,
  }) {
    return Expanded(
      child: Container(
        constraints: const BoxConstraints(minHeight: 72),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMachineInfoCard() {
    if (_machineData == null) return const SizedBox.shrink();

    final capacity = _value("capacity");
    final unit = _value("unit", fallback: "");
    final capacityText =
    unit.trim().isEmpty || unit == "-" ? capacity : "$capacity $unit";

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Machine Information",
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _compactInfoBox(
                  title: "Machine No",
                  value: _value("machine_no"),
                ),
                const SizedBox(width: 10),
                _compactInfoBox(
                  title: "Machine Name",
                  value: _value("machine_name"),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _compactInfoBox(
                  title: "Type",
                  value: _value("type"),
                ),
                const SizedBox(width: 10),
                _compactInfoBox(
                  title: "Capacity",
                  value: capacityText,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _resetScan,
                icon: const Icon(Icons.refresh),
                label: const Text("Reset"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReadingSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Enter Machine Reading",
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _readingController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: "Machine Reading",
                hintText: "Enter current reading",
                prefixIcon: const Icon(Icons.edit_note),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                final v = (value ?? '').trim();
                if (v.isEmpty) return "Reading is required";
                final reading = double.tryParse(v);
                if (reading == null) return "Enter valid numeric reading";
                if (reading < 0) return "Reading cannot be negative";
                return null;
              },
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _saveReading,
                icon: _isSaving
                    ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.save),
                label: Text(
                  _isSaving ? "Saving..." : "Save",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Row(
                children: [
                  Expanded(
                    child: ReadQrWidget(
                      qrType:
                      _isFetchingMachine ? "Fetching..." : "Machine QR",
                      onPressed: _isFetchingMachine ? null : _scanMachineQr,
                    ),
                  ),
                ],
              ),
              if (_machineData != null) ...[
                const SizedBox(height: 12),
                _buildMachineInfoCard(),
                const SizedBox(height: 12),
                _buildReadingSection(),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: const UserDetailsWidget(),
    );
  }
}