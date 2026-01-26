// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
//
// @immutable
// sealed class ItemQrState {}
//
// final class ItemQrDataLoaded extends ItemQrState {
//   final UserBatchQrData userBatchQrData;
//
//   ItemQrDataLoaded({required this.userBatchQrData});
// }
//
// final class ItemQrDataError extends ItemQrState {
//   final Object error;
//
//   ItemQrDataError({required this.error});
// }
//
// final class ItemQrInitial extends ItemQrState {}
//
// class ItemQrCubit extends Cubit<ItemQrState> {
//   ItemQrCubit() : super(ItemQrInitial());
//   void setItemData({required String itemQrData}) {
//     try {
//       var list = itemQrData.split("\n");
//       var userBatchQrData = UserBatchQrData.fromJson(list[6]);
//       var newOb = userBatchQrData.copyWith(
//           itemname: list[0], goodQty: int.parse(list[5].split(":").last));
//       emit(ItemQrDataLoaded(userBatchQrData: newOb));
//     } catch (error) {
//       emit(ItemQrDataError(error: error));
//     }
//   }
//
//   void resetItemData() {
//     emit(ItemQrInitial());
//   }
// }














import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';

@immutable
sealed class ItemQrState {}

final class ItemQrDataLoaded extends ItemQrState {
  final UserBatchQrData userBatchQrData;
  ItemQrDataLoaded({required this.userBatchQrData});
}

final class ItemQrDataError extends ItemQrState {
  final Object error;
  ItemQrDataError({required this.error});
}

final class ItemQrInitial extends ItemQrState {}

class ItemQrCubit extends Cubit<ItemQrState> {
  ItemQrCubit() : super(ItemQrInitial());

  void setItemData({required String itemQrData}) {
    try {
      final parsed = _parseUserBatchQr(itemQrData);
      emit(ItemQrDataLoaded(userBatchQrData: parsed));
    } catch (error) {
      emit(ItemQrDataError(error: error));
    }
  }

  void resetItemData() => emit(ItemQrInitial());
}

/// ----------------------
/// ✅ Universal QR Parser
/// ----------------------
UserBatchQrData _parseUserBatchQr(String raw) {
  final lines = _normalizeLines(raw);

  if (lines.isEmpty) {
    throw const FormatException("Empty/Invalid QR");
  }

  // 1) JSON line খুঁজে বের করো (যে কোন index এ থাকতে পারে)
  final jsonLine = lines.firstWhere(
        (l) => l.startsWith('{') && l.endsWith('}'),
    orElse: () => "",
  );

  UserBatchQrData base = UserBatchQrData();
  if (jsonLine.isNotEmpty) {
    // JSON এ শুধু LOTNO থাকলেও ok
    base = UserBatchQrData.fromJson(jsonLine);
  }

  // 2) Detect format A (newline-only)
  // Example:
  // [0]=LOT, [1]=ORG, [2]=QTY, [3]=JO, [4]=ITEMNAME, [5]=LOC, [6]=LOC_DESC ...
  final bool looksLikeFormatA =
      lines.length >= 5 &&
          !_hasDashItemName(lines[0]) &&
          _isDigits(lines.length > 2 ? lines[2] : "");

  // 3) Extract LOT
  String lotNo =
  (base.lotno ?? "").trim().isNotEmpty ? (base.lotno ?? "").trim() : "";

  if (lotNo.isEmpty) {
    // try "LOT: XXXXX"
    lotNo = _extractAfterLabel(lines, "LOT") ?? "";
  }
  if (lotNo.isEmpty && looksLikeFormatA) {
    lotNo = lines[0];
  }

  // 4) Extract Item Name
  String itemName = (base.itemname ?? "").trim();
  if (itemName.isEmpty) {
    if (looksLikeFormatA && lines.length > 4) {
      itemName = lines[4];
    } else {
      // format B: first line usually item name
      itemName = lines.firstWhere((l) => !l.startsWith("http"), orElse: () => lines[0]);
    }
  }

  // 5) Extract Qty
  int? qty = _extractIntFromPatterns(lines, [
    RegExp(r'good\s*qty\s*[:=]\s*([0-9]+(\.[0-9]+)?)', caseSensitive: false),
    RegExp(r'\bqty\b\s*[:=]\s*([0-9]+(\.[0-9]+)?)', caseSensitive: false),
  ]);

  if (qty == null && looksLikeFormatA && lines.length > 2) {
    qty = _toInt(lines[2]);
  }

  // 6) Extract Job Order / JO
  String? jobNo = _extractAfterLabel(lines, "JO");
  if ((jobNo == null || jobNo.isEmpty) && looksLikeFormatA && lines.length > 3) {
    jobNo = lines[3];
  }

  // 7) Optional fields: FPO, Batch, ExpDt
  final fpo = _extractAfterLabel(lines, "FPO");
  final batch = _extractAfterLabel(lines, "Batch");
  final exp = _extractAfterLabel(lines, "ExpDt");

  // 8) Optional locator description (format A line[6] often)
  String? locatorDesc;
  if (looksLikeFormatA && lines.length > 6) {
    locatorDesc = lines[6];
  }

  return base.copyWith(
    itemname: itemName,
    lotno: lotNo.isEmpty ? base.lotno : lotNo,
    goodQty: qty ?? (base.goodQty is num ? (base.goodQty as num).toInt() : null),
    jobno: (jobNo == null || jobNo.isEmpty) ? base.jobno : jobNo,
    fpono: fpo ?? base.fpono,
    batchNo: batch ?? base.batchNo,
    expdate: exp ?? base.expdate,
    locLocator: locatorDesc ?? base.locLocator,
  );
}

/// Helpers
List<String> _normalizeLines(String raw) {
  final s = raw.trim();
  if (s.isEmpty) return [];

  return s
      .split(RegExp(r'[\r\n]+'))
      .map((e) => e.trim())
      .where((e) =>
  e.isNotEmpty &&
      e.toLowerCase() != "null" &&
      e.toLowerCase() != "no data found")
      .toList();
}

bool _isDigits(String s) => RegExp(r'^\d+$').hasMatch(s.trim());

bool _hasDashItemName(String s) => s.contains('-'); // 837793-ItemName...

int? _toInt(String s) {
  final t = s.trim();
  final i = int.tryParse(t);
  if (i != null) return i;
  final d = double.tryParse(t);
  return d?.toInt();
}

int? _extractIntFromPatterns(List<String> lines, List<RegExp> patterns) {
  for (final l in lines) {
    for (final p in patterns) {
      final m = p.firstMatch(l);
      if (m != null) return _toInt(m.group(1) ?? "");
    }
  }
  return null;
}

String? _extractAfterLabel(List<String> lines, String label) {
  final p = RegExp(r'\b' + RegExp.escape(label) + r'\b\s*[:=]?\s*([A-Za-z0-9\.\-\/]+)',
      caseSensitive: false);

  for (final l in lines) {
    final m = p.firstMatch(l);
    if (m != null) return (m.group(1) ?? "").trim();
  }
  return null;
}

