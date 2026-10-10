import 'dart:convert';

class UserQrPrintResponse {
  final int? statusCode;
  final String? message;
  final List<UserBatchQrData>? userBatchData;

  UserQrPrintResponse({
    this.statusCode,
    this.message,
    this.userBatchData,
  });

  UserQrPrintResponse copyWith({
    int? statusCode,
    String? message,
    List<UserBatchQrData>? userBatchData,
  }) =>
      UserQrPrintResponse(
        statusCode: statusCode ?? this.statusCode,
        message: message ?? this.message,
        userBatchData: userBatchData ?? this.userBatchData,
      );

  factory UserQrPrintResponse.fromJson(String str) =>
      UserQrPrintResponse.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory UserQrPrintResponse.fromMap(Map<String, dynamic> json) =>
      UserQrPrintResponse(
        statusCode: json["status_code"],
        message: json["message"],
        userBatchData: json["user_batch_data"] == null
            ? []
            : List<UserBatchQrData>.from(json["user_batch_data"]!
                .map((x) => UserBatchQrData.fromMap(x))),
      );

  Map<String, dynamic> toMap() => {
        "status_code": statusCode,
        "message": message,
        "user_batch_data": userBatchData == null
            ? []
            : List<dynamic>.from(userBatchData!.map((x) => x.toMap())),
      };
}




// class UserBatchQrData {
//   final String? itemname;
//   final String? custname;
//   final String? buyername;
//   final String? custpo;
//   final String? lotno;
//   final num? goodQty;
//   final String? expdate;
//   final String? fpono;
//   final String? jobno;
//   final String? createdDate;
//   final String? locLocator;
//   final String? batchNo;
//
//
//   UserBatchQrData({
//     this.itemname,
//     this.custname,
//     this.buyername,
//     this.custpo,
//     this.lotno,
//     this.goodQty,
//     this.expdate,
//     this.fpono,
//     this.jobno,
//     this.createdDate,
//     this.locLocator,
//     this.batchNo,
//   });
//
//   UserBatchQrData copyWith({
//     String? itemname,
//     String? custname,
//     String? buyername,
//     String? custpo,
//     String? lotno,
//     int? goodQty,
//     String? expdate,
//     String? fpono,
//     String? jobno,
//     String? createdDate,
//     String? locLocator,
//     String? batchNo,
//   }) =>
//       UserBatchQrData(
//         itemname: itemname ?? this.itemname,
//         custname: custname ?? this.custname,
//         buyername: buyername ?? this.buyername,
//         custpo: custpo ?? this.custpo,
//         lotno: lotno ?? this.lotno,
//         goodQty: goodQty ?? this.goodQty,
//         expdate: expdate ?? this.expdate,
//         fpono: fpono ?? this.fpono,
//         jobno: jobno ?? this.jobno,
//         createdDate: createdDate ?? this.createdDate,
//         locLocator: locLocator ?? this.locLocator,
//         batchNo: batchNo ?? this.batchNo,
//       );
//
//   factory UserBatchQrData.fromJson(String str) =>
//       UserBatchQrData.fromMap(json.decode(str));
//
//   String toJson() => json.encode(toMap());
//   String toQrJson() => json.encode(toQrMap());
//   factory UserBatchQrData.fromMap(Map<String, dynamic> json) => UserBatchQrData(
//         itemname: json["ITEMNAME"],
//         custname: json["CUSTNAME"],
//         buyername: json["BUYERNAME"],
//         custpo: json["CUSTPO"],
//         lotno: json["LOTNO"],
//         goodQty: json["GOOD_QTY"],
//         expdate: json["EXPDATE"],
//         fpono: json["FPONO"],
//         jobno: json["JOBNO"],
//         createdDate: json["CREATED_DATE"],
//         locLocator: json["LOC_LOCATOR"],
//         batchNo: json["BATCHNO"],
//       );
//
//   Map<String, dynamic> toMap() => {
//         "ITEMNAME": itemname,
//         "CUSTNAME": custname,
//         "BUYERNAME": buyername,
//         "CUSTPO": custpo,
//         "LOTNO": lotno,
//         "GOOD_QTY": goodQty,
//         "EXPDATE": expdate,
//         "FPONO": fpono,
//         "JOBNO": jobno,
//         "CREATED_DATE": createdDate,
//         "LOC_LOCATOR": locLocator,
//         "BATCHNO": batchNo,
//       };
//   Map<String, dynamic> toQrMap() => {
//         // "ITEMNAME": itemname,
//         // "CUSTNAME": custname,
//         "LOTNO": lotno,
//         // "GOOD_QTY": goodQty,
//       };
// }


class UserBatchQrData {
  final String? type;
  final String? trnid;

  final String? organizationCode;
  final String? organizationName;

  final String? itemCode;
  final String? itemname;
  final String? primaryUomCode;

  final String? custname;
  final String? buyername;
  final String? custpo;
  final String? lotno;

  final num? goodQty;

  final String? expdate;
  final String? fpono;
  final String? jobno;
  final String? createdDate;
  final String? locLocator;
  final String? batchNo;

  UserBatchQrData({
    this.type,
    this.trnid,
    this.organizationCode,
    this.organizationName,
    this.itemCode,
    this.itemname,
    this.primaryUomCode,
    this.custname,
    this.buyername,
    this.custpo,
    this.lotno,
    this.goodQty,
    this.expdate,
    this.fpono,
    this.jobno,
    this.createdDate,
    this.locLocator,
    this.batchNo,
  });

  UserBatchQrData copyWith({
    String? type,
    String? trnid,
    String? organizationCode,
    String? organizationName,
    String? itemCode,
    String? itemname,
    String? primaryUomCode,
    String? custname,
    String? buyername,
    String? custpo,
    String? lotno,
    num? goodQty,
    String? expdate,
    String? fpono,
    String? jobno,
    String? createdDate,
    String? locLocator,
    String? batchNo,
  }) =>
      UserBatchQrData(
        type: type ?? this.type,
        trnid: trnid ?? this.trnid,
        organizationCode:
        organizationCode ?? this.organizationCode,
        organizationName:
        organizationName ?? this.organizationName,
        itemCode: itemCode ?? this.itemCode,
        itemname: itemname ?? this.itemname,
        primaryUomCode:
        primaryUomCode ?? this.primaryUomCode,
        custname: custname ?? this.custname,
        buyername: buyername ?? this.buyername,
        custpo: custpo ?? this.custpo,
        lotno: lotno ?? this.lotno,
        goodQty: goodQty ?? this.goodQty,
        expdate: expdate ?? this.expdate,
        fpono: fpono ?? this.fpono,
        jobno: jobno ?? this.jobno,
        createdDate: createdDate ?? this.createdDate,
        locLocator: locLocator ?? this.locLocator,
        batchNo: batchNo ?? this.batchNo,
      );

  factory UserBatchQrData.fromJson(String str) =>
      UserBatchQrData.fromMap(
        json.decode(str),
      );

  String toJson() => json.encode(toMap());

  String toQrJson() => json.encode(toQrMap());

  factory UserBatchQrData.fromMap(
      Map<String, dynamic> json,
      ) =>
      UserBatchQrData(
        type: json["TYPE"]?.toString(),
        trnid: json["TRNID"]?.toString(),

        organizationCode:
        json["ORGANIZATION_CODE"]?.toString(),
        organizationName:
        json["ORGANIZATION_NAME"]?.toString(),

        itemCode: json["ITEM_CODE"]?.toString(),
        itemname: json["ITEMNAME"]?.toString(),
        primaryUomCode:
        json["PRIMARY_UOM_CODE"]?.toString(),

        custname: json["CUSTNAME"]?.toString(),
        buyername: json["BUYERNAME"]?.toString(),
        custpo: json["CUSTPO"]?.toString(),
        lotno: json["LOTNO"]?.toString(),

        goodQty: json["GOOD_QTY"],

        expdate: json["EXPDATE"]?.toString(),
        fpono: json["FPONO"]?.toString(),
        jobno: json["JOBNO"]?.toString(),
        createdDate: json["CREATED_DATE"]?.toString(),
        locLocator: json["LOC_LOCATOR"]?.toString(),
        batchNo: json["BATCHNO"]?.toString(),
      );

  Map<String, dynamic> toMap() => {
    "TYPE": type,
    "TRNID": trnid,
    "ORGANIZATION_CODE": organizationCode,
    "ORGANIZATION_NAME": organizationName,
    "ITEM_CODE": itemCode,
    "ITEMNAME": itemname,
    "PRIMARY_UOM_CODE": primaryUomCode,
    "CUSTNAME": custname,
    "BUYERNAME": buyername,
    "CUSTPO": custpo,
    "LOTNO": lotno,
    "GOOD_QTY": goodQty,
    "EXPDATE": expdate,
    "FPONO": fpono,
    "JOBNO": jobno,
    "CREATED_DATE": createdDate,
    "LOC_LOCATOR": locLocator,
    "BATCHNO": batchNo,
  };

  Map<String, dynamic> toQrMap() => {
    "LOTNO": lotno,
  };
}