// import 'dart:typed_data';
//
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:pran_rfl_erp/app_data/models/grn_qr_list_response.dart';
// import 'package:pran_rfl_erp/app_data/models/smpl_qr_list_response.dart';
// import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
// import 'package:pran_rfl_erp/core/utils/pdf_service.dart';
//
// class QrGenerateCubit extends Cubit<Uint8List?> {
//   QrGenerateCubit() : super(null);
//   Future<void> generateQr(UserBatchQrData userBatchQrData) async {
//     var data = await PdfService.createBatchQrPdf(userBatchQrData);
//     emit(data);
//   }
//
//   Future<void> generatGrnQr(GrnQr grnQr) async {
//     var data = await PdfService.createGrnQrPdf(grnQr);
//     emit(data);
//   }
//
//   Future<void> generateSmplQr(SampleColQr sampleColQr) async {
//     var data = await PdfService.createSmplQr(sampleColQr);
//     emit(data);
//   }
// }




import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pran_rfl_erp/app_data/models/grn_qr_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/smpl_qr_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
import 'package:pran_rfl_erp/core/utils/pdf_service.dart';

class QrGenerateCubit extends Cubit<Uint8List?> {
  QrGenerateCubit() : super(null);

  // ============================================================
  // BATCH QR
  //
  // NO_LOT  -> New PDF Design
  // Others  -> Old PDF Design
  // ============================================================
  Future<void> generateQr(
      UserBatchQrData userBatchQrData, {
        String type = "",
      }) async {
    emit(null);

    final String normalizedType =
    type.trim().toUpperCase();

    Uint8List data;

    if (normalizedType == "NO_LOT") {
      // =========================================
      // NEW NO_LOT PDF
      // =========================================
      data =
      await PdfService.createBatchQrPdfNoLot(
        userBatchQrData,
      );
    } else {
      // =========================================
      // EXISTING / OLD BATCH QR PDF
      // =========================================
      data =
      await PdfService.createBatchQrPdf(
        userBatchQrData,
      );
    }

    emit(data);
  }

  // ============================================================
  // GRN QR
  // Existing code unchanged
  // ============================================================
  Future<void> generatGrnQr(
      GrnQr grnQr,
      ) async {
    var data =
    await PdfService.createGrnQrPdf(
      grnQr,
    );

    emit(data);
  }

  // ============================================================
  // SAMPLE QR
  // Existing code unchanged
  // ============================================================
  Future<void> generateSmplQr(
      SampleColQr sampleColQr,
      ) async {
    var data =
    await PdfService.createSmplQr(
      sampleColQr,
    );

    emit(data);
  }
}