import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pran_rfl_erp/app_data/models/grn_qr_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/smpl_qr_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
import 'package:pran_rfl_erp/core/extentions/extentions.dart';
import 'dart:convert';

import '../../app_dependency/di_container.dart';
import '../../config/app_config.dart';

class PdfService {








  static Future<Uint8List> createBatchQrPdf(
    UserBatchQrData userBatchQrData,
  ) async {




    final AppConfig appConfig = getService<AppConfig>();

// Example configured URL:
// https://ego.rflgroupbd.com:8077/ords/rpro
    final Uri configuredUri = Uri.parse(
      appConfig.baseUrl.replaceAll(RegExp(r'/$'), ''),
    );

// শুধু dynamic server অংশ নেওয়া হবে:
// https://ego.rflgroupbd.com:8077
    final String serverBaseUrl =
        '${configuredUri.scheme}://${configuredUri.authority}';

// Dynamic Location Wise Stock Report URL
    final String locationWiseStockReportUrl = Uri.parse(
      '$serverBaseUrl/ords/r/rpro/smartqr/location-wise-stock-report2',
    ).replace(
      queryParameters: {
        'P86_JOB_ORDER': userBatchQrData.jobno ?? '',
      },
    ).toString();

    debugPrint(
      'LOCATION WISE STOCK REPORT URL => $locationWiseStockReportUrl',
    );



    debugPrint("++++++++++++pdf creating : ${userBatchQrData}+++++++++++++++++++++++++++");

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        orientation: pw.PageOrientation.landscape,
        pageFormat: PdfPageFormat.standard.copyWith(
          height: 5.6 * PdfPageFormat.cm,
          width: 10.41 * PdfPageFormat.cm,
          marginBottom: 0.05 * PdfPageFormat.cm,
          marginLeft: 0.05 * PdfPageFormat.cm,
          marginRight: 0.05 * PdfPageFormat.cm,
          marginTop: 0.05 * PdfPageFormat.cm,
        ),
        build: (pw.Context context) {
          return pw.Container(
            // color: PdfColors.amber,
            padding: const pw.EdgeInsets.only(
              right: 9,
              left: 9,
              top: 3,
              bottom: 3,
            ),
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      flex: 1,
                      child: pw.Container(
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 5,
                        ),
                        decoration: const pw.BoxDecoration(
                          border: pw.Border(
                            left: pw.BorderSide(color: PdfColors.grey),
                            right: pw.BorderSide(color: PdfColors.grey),
                            top: pw.BorderSide(color: PdfColors.grey),
                            bottom: pw.BorderSide(color: PdfColors.grey),
                          ),
                          color: PdfColors.white,
                        ),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            buildQrDetails(
                              lable: "ItemName",
                              value: userBatchQrData.itemname ?? "",
                            ),
                            // pw.Divider(
                            //   color: PdfColors.black,
                            //   height: 5,
                            //   indent: 0,
                            //   endIndent: 0,
                            // ),
                            // buildQrDetails(
                            //   lable: "Customer",
                            //   value: userBatchQrData.custname ?? "",
                            // ),
                            pw.Divider(
                              color: PdfColors.black,
                              height: 5,
                              indent: 0,
                              endIndent: 0,
                            ),
                            buildQrDetails(
                              lable: "Buyer Name",
                              value: userBatchQrData.buyername ?? "",
                            ),
                            pw.Divider(
                              color: PdfColors.black,
                              height: 5,
                              indent: 0,
                              endIndent: 0,
                            ),
                            pw.Row(
                              mainAxisAlignment:
                                  pw.MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Expanded(
                                  child: pw.Row(
                                    crossAxisAlignment:
                                        pw.CrossAxisAlignment.start,
                                    children: [
                                      pw.Text(
                                        "JO: ",
                                        textAlign: pw.TextAlign.left,
                                        style: pw.TextStyle(
                                          fontSize: 8,
                                          fontWeight: pw.FontWeight.bold,
                                          color: PdfColors.black,
                                        ),
                                      ),
                                      pw.Expanded(
                                        child: pw.Text(
                                          userBatchQrData.jobno ?? "",
                                          textAlign: pw.TextAlign.left,
                                          style: const pw.TextStyle(
                                            fontSize: 8,
                                            color: PdfColors.black,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                pw.SizedBox(width: 5),
                                pw.Expanded(
                                  child: pw.Row(
                                    crossAxisAlignment:
                                        pw.CrossAxisAlignment.start,
                                    children: [
                                      pw.Text(
                                        "LOT: ",
                                        textAlign: pw.TextAlign.left,
                                        style: pw.TextStyle(
                                          fontSize: 8,
                                          fontWeight: pw.FontWeight.bold,
                                          color: PdfColors.black,
                                        ),
                                      ),
                                      pw.Expanded(
                                        child: pw.Text(
                                          userBatchQrData.lotno ?? "",
                                          textAlign: pw.TextAlign.left,
                                          style: const pw.TextStyle(
                                            fontSize: 8,
                                            color: PdfColors.black,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            pw.Divider(
                              color: PdfColors.black,
                              height: 5,
                              indent: 0,
                              endIndent: 0,
                            ),
                            pw.Row(
                              children: [
                                pw.Flexible(
                                  child: buildQrDetailsWLa(
                                    lable: "FPO : ",
                                    value: userBatchQrData.fpono ?? "",
                                  ),
                                ),
                                pw.SizedBox(width: 7),
                                pw.Flexible(
                                  child: buildQrDetailsWLa(
                                    lable: "Batch : ",
                                    value: userBatchQrData.batchNo ?? "",
                                  ),
                                ),
                              ],
                            ),
                            pw.Divider(
                              color: PdfColors.black,
                              height: 5,
                              indent: 0,
                              endIndent: 0,
                            ),
                            pw.Row(
                              children: [
                                pw.Flexible(
                                  child: buildQrDetailsWLa(
                                    lable: "QTY : ",
                                    value: userBatchQrData.goodQty.toString(),
                                  ),
                                ),
                                pw.SizedBox(width: 5),
                                pw.Flexible(
                                  child: buildQrDetailsWLa(
                                    lable: "ExpDt : ",
                                    value: userBatchQrData.expdate ?? "",
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    pw.SizedBox(width: 7),
                    pw.BarcodeWidget(
                      color: PdfColors.black,
                      barcode: pw.Barcode.qrCode(),
                      width: 90,
                      height: 90,
                      data:
                          "${userBatchQrData.itemname}\n"
                              "${userBatchQrData.buyername}\n"
                              "${DateTime.parse(userBatchQrData.createdDate ?? '').toFormatedString("dd/MM/yyyy")}\n"
                              "${userBatchQrData.jobno}\n"
                              "${userBatchQrData.locLocator}\n"
                              "${"Good Qty:${userBatchQrData.goodQty}"}\n"
                              "${userBatchQrData.toQrJson()}\n$locationWiseStockReportUrl",
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
    Uint8List data = await pdf.save();
    return data;
  }




  static Future<Uint8List> createBatchQrPdfNoLot(
      UserBatchQrData userBatchQrData,
      ) async {
    // ==============================================================
    // DYNAMIC BASE URL
    // ==============================================================

    final AppConfig appConfig = getService<AppConfig>();

    final Uri configuredUri = Uri.parse(
      appConfig.baseUrl.replaceAll(
        RegExp(r'/$'),
        '',
      ),
    );

    final String serverBaseUrl =
        '${configuredUri.scheme}://${configuredUri.authority}';

    final String locationWiseStockReportUrl = Uri.parse(
      '$serverBaseUrl/ords/r/rpro/smartqr105/item-wise-stock-report',
    ).replace(
      queryParameters: {
        'P459_ITEM_CODE': userBatchQrData.itemCode ?? '',
      },
    ).toString();

    debugPrint(
      'NO_LOT LOCATION WISE STOCK REPORT URL => '
          '$locationWiseStockReportUrl',
    );

    debugPrint(
      'NO_LOT PDF DATA => ${userBatchQrData.toJson()}',
    );

    // ==============================================================
    // PRODUCTION DATE
    //
    // API:
    // 2026-09-28T17:34:04Z
    //
    // PDF:
    // 28/09/2026
    // ==============================================================

    String productionDate =
        userBatchQrData.createdDate?.trim() ?? '';

    if (productionDate.isNotEmpty) {
      try {
        productionDate = DateTime.parse(
          productionDate,
        ).toFormatedString(
          'dd/MM/yyyy',
        );
      } catch (e) {
        debugPrint(
          'NO_LOT production date parse error: $e',
        );
      }
    }

    // ==============================================================
    // ORGANIZATION
    //
    // Example:
    // W56 - HIP-PF-W56-138
    // ==============================================================

    final String organizationCode =
        userBatchQrData.organizationCode?.trim() ?? '';

    final String organizationName =
        userBatchQrData.organizationName?.trim() ?? '';

    final String organization = [
      organizationCode,
      organizationName,
    ].where(
          (value) => value.isNotEmpty,
    ).join(' - ');

    // ==============================================================
    // QUANTITY + UOM
    //
    // Example:
    // 10 PKT
    // 24 PCS
    // ==============================================================

    final String quantity =
        userBatchQrData.goodQty?.toString() ?? '';

    final String uom =
        userBatchQrData.primaryUomCode?.trim() ?? '';

    final String quantityWithUom = [
      quantity,
      uom,
    ].where(
          (value) => value.isNotEmpty,
    ).join(' ');

    // ==============================================================
    // QR JSON
    //
    // JSON URL-এর ঠিক আগে যাবে
    // ==============================================================

    final String qrJson = jsonEncode({
      'TRNID': userBatchQrData.trnid,
      'ORG_CODE': userBatchQrData.organizationCode,
      'ITEM_CODE': userBatchQrData.itemCode,
      'QTY': userBatchQrData.goodQty,
      'UOM': userBatchQrData.primaryUomCode,
      'BATCHNO': userBatchQrData.batchNo,
      'JOBNO': userBatchQrData.jobno,
      'FPONO': userBatchQrData.fpono,
    });

    debugPrint(
      'NO_LOT QR JSON => $qrJson',
    );

    // ==============================================================
    // PDF
    // ==============================================================

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        orientation: pw.PageOrientation.landscape,

        // Same size as existing Batch QR
        pageFormat: PdfPageFormat.standard.copyWith(
          height: 5.6 * PdfPageFormat.cm,
          width: 10.41 * PdfPageFormat.cm,
          marginBottom: 0.05 * PdfPageFormat.cm,
          marginLeft: 0.05 * PdfPageFormat.cm,
          marginRight: 0.05 * PdfPageFormat.cm,
          marginTop: 0.05 * PdfPageFormat.cm,
        ),

        build: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.only(
              right: 9,
              left: 9,
              top: 3,
              bottom: 3,
            ),

            child: pw.Column(
              mainAxisAlignment:
              pw.MainAxisAlignment.start,

              children: [
                pw.Row(
                  mainAxisAlignment:
                  pw.MainAxisAlignment.spaceBetween,

                  crossAxisAlignment:
                  pw.CrossAxisAlignment.center,

                  children: [
                    // =================================================
                    // LEFT SIDE
                    // =================================================

                    pw.Expanded(
                      flex: 1,

                      child: pw.Container(
                        padding:
                        const pw.EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 5,
                        ),

                        decoration:
                        const pw.BoxDecoration(
                          border: pw.Border(
                            left: pw.BorderSide(
                              color: PdfColors.grey,
                            ),
                            right: pw.BorderSide(
                              color: PdfColors.grey,
                            ),
                            top: pw.BorderSide(
                              color: PdfColors.grey,
                            ),
                            bottom: pw.BorderSide(
                              color: PdfColors.grey,
                            ),
                          ),
                          color: PdfColors.white,
                        ),

                        child: pw.Column(
                          crossAxisAlignment:
                          pw.CrossAxisAlignment.start,

                          children: [
                            // =========================================
                            // ITEM CODE + PRODUCT NAME
                            //
                            // ITEMNAME already contains:
                            // 52110-Champion Chocolate...
                            // =========================================

                            buildQrDetails(
                              lable: 'ItemName',
                              value:
                              userBatchQrData.itemname ??
                                  '',
                            ),

                            pw.Divider(
                              color: PdfColors.black,
                              height: 5,
                              indent: 0,
                              endIndent: 0,
                            ),

                            // =========================================
                            // ORGANIZATION
                            // =========================================

                            pw.Row(
                              crossAxisAlignment:
                              pw.CrossAxisAlignment.start,

                              children: [
                                pw.Text(
                                  'Org: ',
                                  textAlign:
                                  pw.TextAlign.left,
                                  style: pw.TextStyle(
                                    fontSize: 8,
                                    fontWeight:
                                    pw.FontWeight.bold,
                                    color:
                                    PdfColors.black,
                                  ),
                                ),

                                pw.Expanded(
                                  child: pw.Text(
                                    organization,
                                    textAlign:
                                    pw.TextAlign.left,
                                    style:
                                    const pw.TextStyle(
                                      fontSize: 8,
                                      color:
                                      PdfColors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            pw.Divider(
                              color: PdfColors.black,
                              height: 5,
                              indent: 0,
                              endIndent: 0,
                            ),

                            // =========================================
                            // BATCH NO + QUANTITY
                            // SAME LINE
                            //
                            // Batch No: 748     Quantity: 10 PKT
                            // =========================================

                            pw.Row(
                              crossAxisAlignment:
                              pw.CrossAxisAlignment.start,

                              children: [
                                pw.Expanded(
                                  child: pw.Text(
                                    'Batch No: '
                                        '${userBatchQrData.batchNo ?? ""}',
                                    textAlign:
                                    pw.TextAlign.left,
                                    style:
                                    const pw.TextStyle(
                                      fontSize: 8,
                                      color:
                                      PdfColors.black,
                                    ),
                                  ),
                                ),

                                pw.SizedBox(
                                  width: 8,
                                ),

                                pw.Expanded(
                                  child: pw.Text(
                                    'Quantity: '
                                        '$quantityWithUom',
                                    textAlign:
                                    pw.TextAlign.right,
                                    style:
                                    const pw.TextStyle(
                                      fontSize: 8,
                                      color:
                                      PdfColors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            pw.Divider(
                              color: PdfColors.black,
                              height: 5,
                              indent: 0,
                              endIndent: 0,
                            ),

                            // =========================================
                            // PRODUCTION DATE
                            // =========================================

                            pw.Row(
                              crossAxisAlignment:
                              pw.CrossAxisAlignment.start,

                              children: [
                                pw.Text(
                                  'Production Date: ',
                                  textAlign:
                                  pw.TextAlign.left,
                                  style: pw.TextStyle(
                                    fontSize: 8,
                                    fontWeight:
                                    pw.FontWeight.bold,
                                    color:
                                    PdfColors.black,
                                  ),
                                ),

                                pw.Expanded(
                                  child: pw.Text(
                                    productionDate,
                                    textAlign:
                                    pw.TextAlign.left,
                                    style:
                                    const pw.TextStyle(
                                      fontSize: 8,
                                      color:
                                      PdfColors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            pw.Divider(
                              color: PdfColors.black,
                              height: 5,
                              indent: 0,
                              endIndent: 0,
                            ),

                            // =========================================
                            // JO + FPO
                            // SAME LINE
                            // =========================================

                            pw.Row(
                              crossAxisAlignment:
                              pw.CrossAxisAlignment.start,

                              children: [
                                pw.Expanded(
                                  child: pw.Text(
                                    'JO: '
                                        '${userBatchQrData.jobno ?? ""}',
                                    textAlign:
                                    pw.TextAlign.left,
                                    style:
                                    const pw.TextStyle(
                                      fontSize: 8,
                                      color:
                                      PdfColors.black,
                                    ),
                                  ),
                                ),

                                pw.SizedBox(
                                  width: 8,
                                ),

                                pw.Expanded(
                                  child: pw.Text(
                                    'FPO: '
                                        '${userBatchQrData.fpono ?? ""}',
                                    textAlign:
                                    pw.TextAlign.right,
                                    style:
                                    const pw.TextStyle(
                                      fontSize: 8,
                                      color:
                                      PdfColors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // =================================================
                    // GAP
                    // =================================================

                    pw.SizedBox(
                      width: 7,
                    ),

                    // =================================================
                    // QR CODE
                    // =================================================

                    pw.BarcodeWidget(
                      color: PdfColors.black,
                      barcode: pw.Barcode.qrCode(),

                      // Same as existing Batch QR
                      width: 90,
                      height: 90,

                      // ===============================================
                      // ORDER:
                      //
                      // Existing plain texts
                      //       ↓
                      // JSON
                      //       ↓
                      // URL
                      // ===============================================

                      data:
                      '${userBatchQrData.itemname}\n'
                          '${userBatchQrData.organizationCode}\n'
                          '${userBatchQrData.organizationName}\n'
                          '$productionDate\n'
                          '${userBatchQrData.jobno}\n'
                          'Good Qty:${userBatchQrData.goodQty}\n'
                          'UOM:${userBatchQrData.primaryUomCode}\n'
                          'Batch:${userBatchQrData.batchNo}\n'
                          'FPO:${userBatchQrData.fpono}\n'
                          'TRNID:${userBatchQrData.trnid}\n'
                          '$qrJson\n'
                          '$locationWiseStockReportUrl',
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    // ==============================================================
    // SAVE
    // ==============================================================

    final Uint8List data =
    await pdf.save();

    return data;
  }





  static Future<Uint8List> createGrnQrPdf(
      GrnQr grnQrData, {
        String poNo = "",
        String grnNo = "",
      }) async {
    final pdf = pw.Document();

    // ==============================================================
    // DEBUG
    // ==============================================================
    debugPrint(
      "========== GRN QR PDF DATA ==========",
    );

    debugPrint(
      "GRN DATA     : ${grnQrData.toJson()}",
    );

    debugPrint(
      "PO No        : $poNo",
    );

    debugPrint(
      "GRN No       : $grnNo",
    );

    debugPrint(
      "Item Code    : ${grnQrData.itemCode}",
    );

    debugPrint(
      "Item Name    : ${grnQrData.itemName}",
    );

    debugPrint(
      "Org ID       : ${grnQrData.organizationId}",
    );

    debugPrint(
      "Org Code     : ${grnQrData.organizationCode}",
    );

    debugPrint(
      "Qty          : ${grnQrData.qty}",
    );

    debugPrint(
      "Lot          : ${grnQrData.lotNumber}",
    );

    debugPrint(
      "Locator      : ${grnQrData.locatorDesc}",
    );

    debugPrint(
      "Locator ID   : ${grnQrData.locatorId}",
    );

    debugPrint(
      "Job Order    : ${grnQrData.jobOrderNo}",
    );

    debugPrint(
      "=====================================",
    );

    // ==============================================================
    // PDF PAGE
    // ==============================================================
    pdf.addPage(
      pw.Page(
        orientation: pw.PageOrientation.landscape,

        pageFormat: PdfPageFormat.standard.copyWith(
          height: 5.6 * PdfPageFormat.cm,
          width: 10.41 * PdfPageFormat.cm,

          marginBottom: 0.05 * PdfPageFormat.cm,
          marginLeft: 0.05 * PdfPageFormat.cm,
          marginRight: 0.05 * PdfPageFormat.cm,
          marginTop: 0.05 * PdfPageFormat.cm,
        ),

        build: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.only(
              left: 9,
              right: 9,
              top: 3,
              bottom: 3,
            ),

            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,

              children: [
                pw.Row(
                  crossAxisAlignment:
                  pw.CrossAxisAlignment.center,

                  children: [
                    // ==================================================
                    // LEFT SIDE INFORMATION
                    // ==================================================
                    pw.Expanded(
                      child: pw.Container(
                        padding:
                        const pw.EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 3,
                        ),

                        decoration:
                        const pw.BoxDecoration(
                          color: PdfColors.white,

                          border: pw.Border(
                            left: pw.BorderSide(
                              color: PdfColors.black,
                            ),
                            right: pw.BorderSide(
                              color: PdfColors.black,
                            ),
                            top: pw.BorderSide(
                              color: PdfColors.black,
                            ),
                            bottom: pw.BorderSide(
                              color: PdfColors.black,
                            ),
                          ),
                        ),

                        child: pw.Column(
                          crossAxisAlignment:
                          pw.CrossAxisAlignment.start,

                          children: [
                            // ==========================================
                            // ITEM CODE + ITEM NAME
                            // ==========================================
                            pw.Text(
                              "${grnQrData.itemCode ?? ""}"
                                  "-"
                                  "${grnQrData.itemName ?? ""}",

                              textAlign:
                              pw.TextAlign.left,

                              style:
                              const pw.TextStyle(
                                fontSize: 8,
                                color: PdfColors.black,
                              ),
                            ),

                            _grnPdfDivider(),

                            // ==========================================
                            // ORG + QTY
                            // ==========================================
                            pw.Row(
                              crossAxisAlignment:
                              pw.CrossAxisAlignment
                                  .start,

                              children: [
                                // --------------------------------------
                                // ORG
                                // --------------------------------------
                                pw.Expanded(
                                  flex: 2,

                                  child: pw.Text(
                                    "Org: "
                                        "${grnQrData.organizationId}"
                                        "-"
                                        "${grnQrData.organizationCode ?? ""}",

                                    textAlign:
                                    pw.TextAlign.left,

                                    style:
                                    const pw.TextStyle(
                                      fontSize: 8,
                                      color:
                                      PdfColors.black,
                                    ),
                                  ),
                                ),

                                pw.SizedBox(
                                  width: 10,
                                ),

                                // --------------------------------------
                                // QTY
                                // --------------------------------------
                                pw.Expanded(
                                  flex: 1,

                                  child: pw.Row(
                                    crossAxisAlignment:
                                    pw.CrossAxisAlignment
                                        .start,

                                    children: [
                                      pw.Text(
                                        "Qty: ",

                                        style:
                                        const pw.TextStyle(
                                          fontSize: 8,
                                          color:
                                          PdfColors.black,
                                        ),
                                      ),

                                      pw.Expanded(
                                        child: pw.Text(
                                          grnQrData.qty
                                              ?.toString() ??
                                              "",

                                          textAlign:
                                          pw.TextAlign
                                              .right,

                                          style:
                                          const pw.TextStyle(
                                            fontSize: 8,
                                            color:
                                            PdfColors
                                                .black,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            _grnPdfDivider(),

                            // ==========================================
                            // LOT + JOB ORDER
                            // ==========================================
                            pw.Row(
                              crossAxisAlignment:
                              pw.CrossAxisAlignment
                                  .start,

                              children: [
                                // --------------------------------------
                                // LOT
                                // --------------------------------------
                                pw.Expanded(
                                  flex: 2,

                                  child: pw.Row(
                                    crossAxisAlignment:
                                    pw.CrossAxisAlignment
                                        .start,

                                    children: [
                                      pw.Text(
                                        "Lot: ",

                                        style:
                                        const pw.TextStyle(
                                          fontSize: 8,
                                          color:
                                          PdfColors.black,
                                        ),
                                      ),

                                      pw.Expanded(
                                        child: pw.Text(
                                          grnQrData
                                              .lotNumber
                                              ?.toString() ??
                                              "",

                                          textAlign:
                                          pw.TextAlign.left,

                                          style:
                                          const pw.TextStyle(
                                            fontSize: 8,
                                            color:
                                            PdfColors
                                                .black,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                pw.SizedBox(
                                  width: 10,
                                ),

                                // --------------------------------------
                                // JOB ORDER
                                // --------------------------------------
                                pw.Expanded(
                                  flex: 2,

                                  child: pw.Row(
                                    crossAxisAlignment:
                                    pw.CrossAxisAlignment
                                        .start,

                                    children: [
                                      pw.Text(
                                        "Job Order: ",

                                        style:
                                        const pw.TextStyle(
                                          fontSize: 8,
                                          color:
                                          PdfColors.black,
                                        ),
                                      ),

                                      pw.Expanded(
                                        child: pw.Text(
                                          grnQrData
                                              .jobOrderNo
                                              ?.toString() ??
                                              "",

                                          textAlign:
                                          pw.TextAlign.right,

                                          style:
                                          const pw.TextStyle(
                                            fontSize: 8,
                                            color:
                                            PdfColors
                                                .black,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            _grnPdfDivider(),

                            // ==========================================
                            // LOCATOR
                            // ==========================================
                            pw.Text(
                              "Locator: "
                                  "${grnQrData.fullLocator ?? ""}",

                              textAlign:
                              pw.TextAlign.left,

                              style:
                              const pw.TextStyle(
                                fontSize: 8,
                                color: PdfColors.black,
                              ),
                            ),

                            _grnPdfDivider(),

                            // ==========================================
                            // PO NO + GRN NO
                            // ==========================================
                            pw.Row(
                              crossAxisAlignment:
                              pw.CrossAxisAlignment
                                  .start,

                              children: [
                                // --------------------------------------
                                // PO NO
                                // --------------------------------------
                                pw.Expanded(
                                  child: pw.Row(
                                    crossAxisAlignment:
                                    pw.CrossAxisAlignment
                                        .start,

                                    children: [
                                      pw.Text(
                                        "PO: ",

                                        style:
                                        const pw.TextStyle(
                                          fontSize: 8,
                                          color:
                                          PdfColors.black,
                                        ),
                                      ),

                                      pw.Expanded(
                                        child: pw.Text(
                                          poNo,

                                          textAlign:
                                          pw.TextAlign.left,

                                          style:
                                          const pw.TextStyle(
                                            fontSize: 8,
                                            color:
                                            PdfColors
                                                .black,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                pw.SizedBox(
                                  width: 5,
                                ),

                                // --------------------------------------
                                // GRN NO
                                // --------------------------------------
                                pw.Expanded(
                                  child: pw.Row(
                                    crossAxisAlignment:
                                    pw.CrossAxisAlignment
                                        .start,

                                    children: [
                                      pw.Text(
                                        "GRN: ",

                                        style:
                                        const pw.TextStyle(
                                          fontSize: 8,
                                          color:
                                          PdfColors.black,
                                        ),
                                      ),

                                      pw.Expanded(
                                        child: pw.Text(
                                          grnNo,

                                          textAlign:
                                          pw.TextAlign
                                              .right,

                                          style:
                                          const pw.TextStyle(
                                            fontSize: 8,
                                            color:
                                            PdfColors
                                                .black,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // ==================================================
                    // GAP
                    // ==================================================
                    pw.SizedBox(
                      width: 7,
                    ),

                    // ==================================================
                    // QR CODE
                    // ==================================================
                    pw.BarcodeWidget(
                      color: PdfColors.black,

                      barcode:
                      pw.Barcode.qrCode(),

                      width: 80,
                      height: 80,

                      data:
                      "${grnQrData.lotNumber}"
                          "\n${grnQrData.organizationId}"
                          "\n${grnQrData.qty}"
                          "\n${grnQrData.inventoryItemId}"
                          "\n${grnQrData.itemCode}-${grnQrData.itemName}"
                          "\n${grnQrData.subInventoryCode}"
                          "\n${grnQrData.locatorDesc}"
                          "\n${grnQrData.locatorId}"
                          "\n${grnQrData.poHeaderId}"
                          "\n${grnQrData.poLineId}"
                          "\n${grnQrData.poDistributionId}",
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    // ==============================================================
    // SAVE PDF
    // ==============================================================
    final Uint8List data =
    await pdf.save();

    return data;
  }







// ==================================================================
// IMPORTANT
// এই method অবশ্যই PdfService class-এর ভিতরে থাকবে
// ==================================================================
  static pw.Widget _grnPdfDivider() {
    return pw.Divider(
      color: PdfColors.black,
      height: 5,
      indent: 0,
      endIndent: 0,
    );
  }






  static Future<Uint8List> createSmplQr(SampleColQr sampleColQr) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        orientation: pw.PageOrientation.landscape,
        pageFormat: PdfPageFormat.standard.copyWith(
          height: 2.6 * PdfPageFormat.cm,
          width: 10.41 * PdfPageFormat.cm,
          marginBottom: 0.05 * PdfPageFormat.cm,
          marginLeft: 0.05 * PdfPageFormat.cm,
          marginRight: 0.05 * PdfPageFormat.cm,
          marginTop: 0.05 * PdfPageFormat.cm,
        ),
        build: (pw.Context context) {
          return pw.Container(
            // color: PdfColors.amber,
            padding: const pw.EdgeInsets.only(
              right: 9,
              left: 9,
              top: 3,
              bottom: 3,
            ),
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Expanded(
                      flex: 1,
                      child: pw.Container(
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 5,
                        ),
                        decoration: const pw.BoxDecoration(
                          border: pw.Border(
                            left: pw.BorderSide(color: PdfColors.grey),
                            right: pw.BorderSide(color: PdfColors.grey),
                            top: pw.BorderSide(color: PdfColors.grey),
                            bottom: pw.BorderSide(color: PdfColors.grey),
                          ),
                          color: PdfColors.white,
                        ),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Row(
                              children: [
                                pw.Flexible(
                                  child: buildQrDetails(
                                    lable: "ItemName",
                                    value:
                                        "${sampleColQr.itemCode}-${sampleColQr.itemName}",
                                  ),
                                ),
                                pw.Flexible(
                                  child: buildQrDetails(
                                    lable: "Cust",
                                    value:
                                        "${sampleColQr.customerCode}-${sampleColQr.customerName}",
                                  ),
                                ),
                              ],
                            ),
                            pw.Divider(
                              color: PdfColors.grey400,
                              height: 5,
                              indent: 0,
                              endIndent: 0,
                            ),
                            pw.Row(
                              mainAxisAlignment:
                                  pw.MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Expanded(
                                  child: pw.Row(
                                    crossAxisAlignment:
                                        pw.CrossAxisAlignment.start,
                                    children: [
                                      pw.Text(
                                        "Rcv Id#: ",
                                        textAlign: pw.TextAlign.left,
                                        style: pw.TextStyle(
                                          fontSize: 8,
                                          fontWeight: pw.FontWeight.bold,
                                          color: PdfColors.black,
                                        ),
                                      ),
                                      pw.Expanded(
                                        child: pw.Text(
                                          sampleColQr.headerId.toString(),
                                          textAlign: pw.TextAlign.left,
                                          style: const pw.TextStyle(
                                            fontSize: 8,
                                            color: PdfColors.black,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                pw.Expanded(
                                  child: pw.Row(
                                    crossAxisAlignment:
                                        pw.CrossAxisAlignment.start,
                                    children: [
                                      pw.Text(
                                        "Qty: ",
                                        textAlign: pw.TextAlign.left,
                                        style: pw.TextStyle(
                                          fontSize: 8,
                                          fontWeight: pw.FontWeight.bold,
                                          color: PdfColors.black,
                                        ),
                                      ),
                                      pw.Expanded(
                                        child: pw.Text(
                                          sampleColQr.qty.toString(),
                                          textAlign: pw.TextAlign.left,
                                          style: const pw.TextStyle(
                                            fontSize: 8,
                                            color: PdfColors.black,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    pw.SizedBox(width: 7),
                    pw.BarcodeWidget(
                      color: PdfColors.black,
                      barcode: pw.Barcode.qrCode(),
                      width: 60,
                      height: 60,
                      data:
                          "${sampleColQr.itemCode}-${sampleColQr.itemName}\n${sampleColQr.qty}\n${sampleColQr.unit}\n${sampleColQr.id}\nhttps://ego.rflgroupbd.com:8077/ords/r/rpro/smartqr/sample-design-report-for-qr?P116_HEADER_ID=${sampleColQr.headerId}",
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
    Uint8List data = await pdf.save();
    return data;
  }
}

pw.Widget buildQrDetails({required String lable, required String value}) {
  return pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Flexible(
        flex: 2,
        child: pw.Text(
          value,
          textAlign: pw.TextAlign.left,
          style: const pw.TextStyle(fontSize: 8, color: PdfColors.black),
        ),
      ),
    ],
  );
}

pw.Widget buildQrDetailsWLa({required String lable, required String value}) {
  return pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Flexible(
        child: pw.Text(
          lable,
          textAlign: pw.TextAlign.left,
          style: const pw.TextStyle(fontSize: 8, color: PdfColors.black),
        ),
      ),
      pw.Flexible(
        flex: 2,
        child: pw.Text(
          value,
          textAlign: pw.TextAlign.right,
          style: const pw.TextStyle(fontSize: 8, color: PdfColors.black),
        ),
      ),
    ],
  );
}
