
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pran_rfl_erp/app_data/api_service/api_end_points.dart';
import 'package:pran_rfl_erp/app_data/api_service/http_service.dart';
import 'package:pran_rfl_erp/app_data/models/Job_order_sum_history_response.dart';
import 'package:pran_rfl_erp/app_data/models/apps_user_response.dart';
import 'package:pran_rfl_erp/app_data/models/authentication_response.dart';
import 'package:pran_rfl_erp/app_data/models/batch_close_data_response.dart';
import 'package:pran_rfl_erp/app_data/models/batch_comp_dtl_response.dart';
import 'package:pran_rfl_erp/app_data/models/batch_complete_response.dart';
import 'package:pran_rfl_erp/app_data/models/batch_qr_data_response.dart';
import 'package:pran_rfl_erp/app_data/models/batch_shift_change_response.dart';
import 'package:pran_rfl_erp/app_data/models/batch_status_check_response.dart';
import 'package:pran_rfl_erp/app_data/models/buyer_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/chat_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/company_model.dart';
import 'package:pran_rfl_erp/app_data/models/customer_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/department_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/generic_response.dart';
import 'package:pran_rfl_erp/app_data/models/grn_jo_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/grn_on_hand_qty_response.dart';
import 'package:pran_rfl_erp/app_data/models/grn_org_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/grn_po_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/grn_purchase_req_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/grn_qr_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/image_upload_response.dart';
import 'package:pran_rfl_erp/app_data/models/iot_trn_data_response.dart';
import 'package:pran_rfl_erp/app_data/models/item_stock_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/jo_loc_drill_dw_response.dart';
import 'package:pran_rfl_erp/app_data/models/job_dtl_drill_dw_response.dart';
import 'package:pran_rfl_erp/app_data/models/job_order_completion_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/job_order_info_response.dart';
import 'package:pran_rfl_erp/app_data/models/job_order_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/jobhist_response.dart';
import 'package:pran_rfl_erp/app_data/models/locator_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/lot_trn_response.dart';
import 'package:pran_rfl_erp/app_data/models/machine_assign_response.dart';
import 'package:pran_rfl_erp/app_data/models/machine_create_response.dart';
import 'package:pran_rfl_erp/app_data/models/mo_req_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/operation_unit_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/opm_dash_sm_response.dart';
import 'package:pran_rfl_erp/app_data/models/org_response.dart';
import 'package:pran_rfl_erp/app_data/models/org_wise_message_response.dart';
import 'package:pran_rfl_erp/app_data/models/parent_task_list.dart';
import 'package:pran_rfl_erp/app_data/models/po_job_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/prod_basic_data_response.dart';
import 'package:pran_rfl_erp/app_data/models/project_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/purchase_requisition_details_response.dart';
import 'package:pran_rfl_erp/app_data/models/purchase_requisition_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/qr_type_response.dart';
import 'package:pran_rfl_erp/app_data/models/qr_user_menu_response.dart';
import 'package:pran_rfl_erp/app_data/models/qr_user_response.dart';
import 'package:pran_rfl_erp/app_data/models/rcv_inv_org_trn_data_response.dart';
import 'package:pran_rfl_erp/app_data/models/re_print_qr_response.dart';
import 'package:pran_rfl_erp/app_data/models/shift_data_response.dart';
import 'package:pran_rfl_erp/app_data/models/smpl_qr_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/sub_inv_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/sub_inv_response.dart';
import 'package:pran_rfl_erp/app_data/models/sys_menu_parent_data_response.dart';
import 'package:pran_rfl_erp/app_data/models/system_module_response.dart';
import 'package:pran_rfl_erp/app_data/models/task_info_response.dart';
import 'package:pran_rfl_erp/app_data/models/task_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/task_note_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/temp_batch_data_response.dart';
import 'package:pran_rfl_erp/app_data/models/test_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/top_jo_info_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/transfer_batch_data_response.dart';
import 'package:pran_rfl_erp/app_data/models/prod_batch_data_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_create_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_machine_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
import 'package:pran_rfl_erp/app_data/repositories/local_data_repository/local_data_repository.dart';
import 'package:pran_rfl_erp/app_data/repositories/remote_data_repository/data_repo.dart';
import 'package:pran_rfl_erp/core/exceptions/api_exceptions.dart';
import 'package:pran_rfl_erp/core/data_class/main_task.dart';
import '../../../core/exceptions/custom_exception.dart';
import '../../models/user_menu_item_response.dart';
import '../../models/user_info_model.dart';





class DataRepoImpl implements DataRepo {
  final LocalDataRepository localDataRepository;

  final HttpService httpService;
  DataRepoImpl({required this.localDataRepository, required this.httpService});
  @override
  Future<void> sendProdQrInfo(
    String itemId,
    String batchId,
    String qty,
    String goodQty,
    String badQty,
    String machine,
  ) async {
    await httpService.postCall(
      endPoint: ApiEndPoints.sendProdQrInfo,
      parameters: {
        "itemid": itemId,
        "BATCHID": batchId,
        "QTY": qty,
        "GOOD_QTY": goodQty,
        "BAD_QTY": badQty,
        "machine": machine,
      },
    );
  }

  @override
  Future<List<TempBatchData>> getTempBatchData() async {
    var response = await httpService.getCall(
      endPoint: ApiEndPoints.getTempBatchData,
      parameters: {},
    );
    var decodedRes = TempBatchDataResponse.fromJson(response);
    return decodedRes.items ?? [];
  }

  @override
  Future<void> transferBatch({
    required String pTrnid,
    required String userid,
    required String rackId,
    required String rqty,
    required String split,
  }) async {
    await httpService.postCall(
      endPoint: ApiEndPoints.transferBatch,
      parameters: {
        "rqty": rqty,
        "userid": userid,
        "p_trnid": pTrnid,
        "rackid": rackId,
        "split_flag": split,
      },
    );
  }

  @override
  Future<List<TransferBatchData>> getTransferBatchData({
    required String userId,
  }) async {
    var response = await httpService.getCall(
      endPoint: ApiEndPoints.transferBatch,
      parameters: {"userid": userId},
    );
    var decodedRes = TransferBatchDataResponse.fromJson(response);
    return decodedRes.userBatchtrnData ?? [];
  }

  @override
  Future<List<UserMachine>> getUserMachine({required String userId}) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getUserMachine,
      parameters: {"userid": userId},
    );
    var decodedRes = UserMachineResponse.fromJson(response);
    return decodedRes.userMachineData ?? [];
  }

  @override
  Future<void> rackTransfer({
    required int transactId,
    required String userId,
  }) async {
    await httpService.postCall(
      endPoint: ApiEndPoints.rackTransfer,
      parameters: {"trnid": "$transactId", "userid": userId, "split": "0"},
    );
  }

  @override
  Future<List<JobHistory>> getJobHistory({
    required String userId,
    required String jobNo,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getJobHistory,
      parameters: {"userid": userId, "jobno": jobNo},
    );
    var decodedRes = JobHistoryResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.jobOrderInfo ?? [];
  }

  @override
  Future<void> tranferDelete({
    required int trnsfid,
    required String userId,
  }) async {
    await httpService.postCall(
      endPoint: ApiEndPoints.tranferDelete,
      parameters: {"userid": userId, "trnsfid": trnsfid},
    );
  }

  // @override
  // Future<UserInfo> authenticate({
  //   required String userid,
  //   required String passw,
  // }) async {
  //   var response = await httpService.postCall(
  //     endPoint: ApiEndPoints.login,
  //     parameters: {"userid": userid, "passw": passw},
  //   );
  //   var authResponse = AuthenticationResponse.fromJson(response);
  //
  //   if (authResponse.statusCode == 200) {
  //     return authResponse.userInfo!.first;
  //   }
  //   throw ApiDataException(authResponse.errmsg);
  // }



  @override
  Future<UserInfo> authenticate({
    required String userid,
    required String passw,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.login,
      parameters: {
        "userid": Uri.encodeQueryComponent(userid),
        "passw": Uri.encodeQueryComponent(passw),
      },
    );

    var authResponse =
    AuthenticationResponse.fromJson(response);

    if (authResponse.statusCode == 200) {
      return authResponse.userInfo!.first;
    }

    throw ApiDataException(authResponse.errmsg);
  }





  @override
  Future<void> saveUserToLocal({required UserInfoModel userInfoModel}) async {
    try {
      await localDataRepository.saveUserToLocal(userInfoModel: userInfoModel);
    } catch (e) {
      throw const CustomException("Failed To Save User Information");
    }
  }

  @override
  Future<UserInfoModel?> getLoggedUser() async {
    var response = await localDataRepository.getLoggedUser();
    return response;
  }

  @override
  Future<void> clearUserFrmLocal() async {
    await localDataRepository.clearUserFrmLocal();

  }

  @override
  Future<void> clearCompanyFrmLocal() async {
    await localDataRepository.clearCompanyFrmLocal();
  }

  @override
  Future<CompanyModel?> getCompany() async {
    var response = await localDataRepository.getCompany();
    return response;
  }

  @override
  Future<void> saveCompanyToLocal({required CompanyModel comModel}) async {
    try {
      await localDataRepository.saveCompanyToLocal(comModel: comModel);
    } catch (e) {
      throw const CustomException("Failed To Save User Information");
    }
  }

  @override
  Future<List<UserMenuItem>> getUserMenu({required String userid}) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getUserMenu,
      parameters: {"userid": userid},
    );
    var decodedRes = UserMenuItemResponse.fromJson(response);

    if (decodedRes.statusCode == 200) {
      return decodedRes.userMenuItems ?? [];
    }
    throw ApiDataException(decodedRes.errmsg);
  }

  @override
  Future<List<UserOrg>> getUserOrg({required String userid}) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getUserOrg,
      parameters: {"userid": userid},
    );
    var decoderRes = UserOrgsResponse.fromJson(response);
    if (decoderRes.statusCode == 200) {
      return decoderRes.userOrgs ?? [];
    }
    throw ApiDataException(decoderRes.errmsg);
  }

  @override
  Future<List<UserOrg>> getRcvingOrgs() async {
    var response = await httpService.getCall(
      endPoint: ApiEndPoints.getRcvingOrgs,
      parameters: {},
    );
    var decodedRes = UserOrgsResponse.fromJson(response);
    if (decodedRes.statusCode == 200) {
      return decodedRes.userOrgs ?? [];
    }
    throw ApiDataException(decodedRes.errmsg);
  }





  ////////////////////Batch Data////////////////////////////////////////

  @override
  Future<List<UserBatch>> getProdBatchData({
    required String userid,
    required String orgid,
    required String jobOrderNo,
  }) async {
    var response = await httpService.getCall(
      endPoint: ApiEndPoints.getUserBatchData,
      parameters: {
        "userid": userid,
        "orgid": orgid,
        "job_order_no": jobOrderNo,
      },
    );
    var decoderRes = ProdBatchDataResponse.fromJson(response);
    if (decoderRes.statusCode == 200) {
      return decoderRes.prodBatchData ?? [];
    }
    throw ApiDataException(decoderRes.errmsg);
  }

  @override
  Future<List<UserBatch>> getProdBatchWipData({
    required String userid,
    required String orgid,
    required String jobOrderNo,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getUserBatchData,
      parameters: {
        "userid": userid,
        "orgid": orgid,
        "job_order_no": jobOrderNo,
      },
    );
    var decoderRes = ProdBatchDataResponse.fromJson(response);
    if (decoderRes.statusCode == 200) {
      return decoderRes.prodBatchData ?? [];
    }
    throw ApiDataException(decoderRes.errmsg);
  }

  @override
  Future<ProdBasicDataResponse> getProdBasicData({
    required String userid,
    required String orgid,
    required String orgCode,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getProdBasicData,
      parameters: {"userid": userid, "orgid": orgid,"org_code":orgCode},
    );

    debugPrint("+++++++++++++getProdBasicData: $response++++++++++++++++");
    var decoderRes = ProdBasicDataResponse.fromJson(response);
    if (decoderRes.statusCode == 200) {
      return decoderRes;
    }
    throw ApiDataException(decoderRes.errmsg);
  }

  @override
  Future<ProdBasicDataResponse> getProdBasicData2({
    required String userid,
    required String orgid,
    required String orgCode,
  }) async {
    var response = await httpService.getCall(
      endPoint: ApiEndPoints.getProdBasicData,
      parameters: {"userid": userid, "orgid": orgid,"org_code":orgCode},
    );

    debugPrint("+++++++++++++getProdBasicData2: $response++++++++++++++++");
    var decoderRes = ProdBasicDataResponse.fromJson(response);
    if (decoderRes.statusCode == 200) {
      return decoderRes;
    }
    throw ApiDataException(decoderRes.errmsg);
  }

  @override
  Future<void> interOrgTransfer({
    required String userid,
    required String itemlotno,
    required String torackid,
    required String trnid,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.interOrgTransfer,
      parameters: {
        "userid": userid,
        "itemlotno": itemlotno,
        "tlockid": torackid,
        "trnid": trnid,
      },
    );
    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
  }

  @override
  Future<void> ebsInterOrgTransfer({
    required String userid,
    required String itemlotno,
    required String torackid,
    required String trnid,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.ebsInterOrgTransfer,
      parameters: {
        "userid": userid,
        "itemlotno": itemlotno,
        "tlockid": torackid,
        "trnid": trnid,
      },
    );
    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.errorMessage);
    }
  }

  @override
  Future<List<BatchQrData>> userQrSave({
    required String userid,
    required String itemid,
    required String machine,
    required String batchid,
    required String orgid,
    required String goodQty,
    required String badQty,
    required String qty,
    required String shiftnm,
    required String shiftFromTime,
    required String subInvCode,
    required int locId,
    required String locator,
    num? hr,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.userQrSave,
      parameters: {
        "userid": userid,
        "machine": machine,
        "orgid": orgid,
        "batchid": batchid,
        "itemid": itemid,
        "goodqty": goodQty,
        "badqty": badQty,
        "qty": qty,
        "shiftnm": shiftnm,
        "shiftFromTime": shiftFromTime,
        "p_SUBINV": subInvCode,
        "p_LOCATOR_id": locId,
        "P_LOCATOR": locator,
        "hr": hr,
      },
    );
    var decoderRes = BatchQrDataResponse.fromJson(response);
    if (decoderRes.statusCode == 200) {
      return decoderRes.batchQrData ?? [];
    }
    throw ApiDataException(decoderRes.errorMessage);
  }

  @override
  Future<List<BatchQrData>> userQrSaveWithTrn({
    required String userid,
    required String itemid,
    required String machine,
    required String batchid,
    required String orgid,
    required String goodQty,
    required String badQty,
    required String qty,
    required String shiftnm,
    required String shiftFromTime,
    required String subInvCode,
    required int locId,
    required String locator,
    num? hr,
  }) async {
    var response = await httpService.putCall(
      endPoint: ApiEndPoints.userQrSaveWithTrn,
      parameters: {
        "p_user_name": userid,
        "p_organization_id": orgid,
        "p_batch_id": batchid,
        "p_inventory_item_id": itemid,
        "p_locator_id": locId,
        "p_qty": goodQty,
        "p_SUBINV": subInvCode,
        "hr": hr,
        "machine": machine,
        "badqty": badQty,
        "qty": qty,
        "shiftnm": shiftnm,
        "shiftFromTime": shiftFromTime,
      },
    );
    var decoderRes = BatchQrDataResponse.fromJson(response);
    if (decoderRes.statusCode == 200) {
      return decoderRes.batchQrData ?? [];
    }
    throw ApiDataException(decoderRes.errorMessage);
  }

  @override
  Future<List<BatchQrData>> userQrSaveWithTrnNoLot({
    required String userid,
    required String itemid,
    required String machine,
    required String batchid,
    required String orgid,
    required String goodQty,
    required String badQty,
    required String qty,
    required String shiftnm,
    required String shiftFromTime,
    required String subInvCode,
    required int locId,
    required String locator,
    num? hr,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.userQrSaveWithTrnNoLot,
      parameters: {
        "p_user_name": userid,
        "p_organization_id": orgid,
        "p_batch_id": batchid,
        "p_inventory_item_id": itemid,
        "p_locator_id": locId,
        "p_qty": goodQty,
        "p_SUBINV": subInvCode,
        "hr": hr,
        "machine": machine,
        "badqty": badQty,
        "qty": qty,
        "shiftnm": shiftnm,
        "shiftFromTime": shiftFromTime,
      },
    );
    var decoderRes = BatchQrDataResponse.fromJson(response);
    if (decoderRes.statusCode == 200) {
      return decoderRes.batchQrData ?? [];
    }
    throw ApiDataException(decoderRes.errorMessage);
  }





  @override
  Future<List<UserBatchQrData>> getUserQrPrintData({
    required String userid,
    required String orgid,
    required String type,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getUserQrPrintData,
      parameters: {
        "TYPE": type,
        "userid": userid,
        "orgid": orgid,
      },
      // parameters: {"userid": userid, "orgid": orgid, "type": type},
    );

    debugPrint("+++++++++++++getUserQrPrintData: $response++++++++++++++++");
    debugPrint("+++++++++++++getUserQrPrintData: ${"userid="+ userid+ "\norgid="+ orgid+"\ntype="+type}++++++++++++++++");


    var decodedRes = UserQrPrintResponse.fromJson(response);
    if (decodedRes.statusCode == 200) {
      return decodedRes.userBatchData ?? [];

    }
    throw const ApiDataException("Unable To Get Data");
  }

  @override
  Future<void> updateProdQrPrintStatus({required String trnlotno}) async {
    var response = await httpService.putCall(
      endPoint: ApiEndPoints.updateProdQrPrintStatus,
      parameters: {"trnlotno": trnlotno},
    );
    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
  }

  @override
  Future<List<SysModuleData>> getSystemModule({required String userId}) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getSystemModule,
      parameters: {"userid": userId},
    );
    var decodedRes = SystemModuleResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.sysModuleData ?? [];
  }

  @override
  Future<List<SysMenuparentData>> getSystemMenuParent({
    required String userId,
    required String moduleName,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getSystemMenuParent,
      parameters: {"userid": userId, "modulename": moduleName},
    );
    var decodedRes = SystemMenuParentDataResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.sysMenuparentData ?? [];
  }

  @override
  Future<void> sysCreateMenu({
    required String userId,
    required String pMenuName,
    required String pMenuType,
    required String pModule,
    required String? pParent,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.sysCreateMenu,
      parameters: {
        "userid": userId,
        "P_menu_name": pMenuName,
        "P_menu_type": pMenuType,
        "P_module": pModule,
        "P_parent": pParent,
        "appMnu": "EXPERP",
      },
    );
    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
  }

  @override
  Future<List<AppsUserData>> getAppsUser() async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getAppsUser,
      parameters: {},
    );
    var decodedRes = AppsUserResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.appsUserData ?? [];
  }

  @override
  Future<List<NewUserInfo>> createUser({
    required String newUserId,
    required String newUserName,
    required String userId,
    required String passw,
    required String appUser,
    required String mobileNo,
    required String desigName,
    required String deptName,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.createUser,
      parameters: {
        "newuserid": newUserId,
        "newusername": newUserName,
        "userid": userId,
        "passw": passw,
        "appuser": appUser,
        "mobileno": mobileNo,
        "designame": desigName,
        "deptname": deptName,
      },
    );
    var decodedRes = UserCreateResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.errorMessage);
    }
    return decodedRes.newUserInfo ?? [];
  }

  @override
  Future<List<QrUserData>> getQrUsers() async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getQrUsers,
      parameters: {},
    );
    var decodedRes = QrUserResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.userData ?? [];
  }

  @override
  Future<List<QrModuleData>> getQrUserMenu({
    required String newUserId,
    required String creatorId,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getQrUserMenu,
      parameters: {"newuserid": newUserId, "creatorid": creatorId},
    );
    var decoderRes = QrUserMenuResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.message);
    }
    return decoderRes.usersMenuData ?? [];
  }

  @override
  Future<List<QrUserChildMenu>> getQrUserChildMenu({
    required String newUserId,
    required String creatorId,
    required String routeName,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getQrUserChildMenu,
      parameters: {
        "newuserid": newUserId,
        "creatorid": creatorId,
        "routename": routeName,
      },
    );
    var decodedRes = QrUserMenuResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.usersChildMenuData ?? [];
  }

  @override
  Future<void> giveUserMenuPermission({
    required String userId,
    required String newUserId,
    required String menuId,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.giveUserMenuPermission,
      parameters: {"userid": userId, "newuserid": newUserId, "menu_id": menuId},
    );
    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {


      debugPrint("+++++++++++++++++${decodedRes.errorMessage}+++++++++++++++++++++++");
      throw ApiDataException(decodedRes.errorMessage);
    }
  }

  @override
  Future<List<LotTrnData>> getLotTrnData({
    required String userId,
    required String racklocator,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getLotTrnData,
      parameters: {"userid": userId, "racklocator": racklocator},
    );
    var decodedRes = LotTrnResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.lotTrnData ?? [];
  }

  @override
  Future<List<LotTrnData>> getLotTrnDataNew({
    required String userId,
    required String racklocator,
  }) async {
    var response = await httpService.getCall(
      endPoint: ApiEndPoints.getLotTrnData,
      parameters: {"P_LOT_NUMBER": racklocator},
    );
    var decodedRes = LotTrnResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.lotTrnData ?? [];
  }

  @override
  Future<List<BatchCloseData>> getBatchCloseData({
    required String userId,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getBatchCloseData,
      parameters: {"userid": userId},
    );
    var decodedRes = BatchCloseDataResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.batchCloseData ?? [];
  }

  // @override
  // Future<void> batchClose({
  //   required String userId,
  //   required int batchid,
  // }) async {
  //   var response = await httpService.postCall(
  //     endPoint: ApiEndPoints.batchClose,
  //     parameters: {"userid": userId, "batchid": batchid},
  //   );
  //   var decodedRes = GenericResponse.fromJson(response);
  //   if (decodedRes.statusCode != 200) {
  //     throw ApiDataException(decodedRes.message);
  //   }
  // }
  //



  @override
  Future<void> batchClose({
    required String userId,
    required int batchid,
  }) async {
    try {
      final response = await httpService.postCall(
        endPoint: ApiEndPoints.batchClose,
        parameters: {
          "userid": userId,
          "batchid": batchid,
        },
      );

      debugPrint('========== BATCH CLOSE RESPONSE ==========');
      debugPrint('Batch ID: $batchid');
      debugPrint('Response: $response');

      final decodedRes = GenericResponse.fromJson(response);

      debugPrint('Status Code: ${decodedRes.statusCode}');
      debugPrint('Message: ${decodedRes.message}');
      debugPrint('Error Message: ${decodedRes.errorMessage}');
      debugPrint('==========================================');

      final errorMessage =
          decodedRes.errorMessage?.toString().trim() ?? '';

      final message =
          decodedRes.message?.toString().trim() ?? '';

      if (decodedRes.statusCode != 200) {
        throw ApiDataException(
          errorMessage.isNotEmpty
              ? errorMessage
              : message.isNotEmpty
              ? message
              : response.toString(),
        );
      }

      // Verify batch status after close request.
      final batchList = await getBatchCloseData(
        userId: userId,
      );

      final isStillCompleted = batchList.any(
            (batch) =>
        batch.batchId == batchid &&
            (batch.batchStatus ?? '')
                .trim()
                .toLowerCase() ==
                'completed',
      );

      if (isStillCompleted) {
        throw ApiDataException(
          'Batch close failed. Status is still Completed.\n'
              'API Response: $response',
        );
      }

    } catch (e, stackTrace) {
      debugPrint('BATCH CLOSE ERROR: $e');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }


  @override
  Future<List<BatchCompData>> getBatchCompData({required String userId}) async {
    var response = await httpService.getCall(
      endPoint: ApiEndPoints.getBatchCloseData,
      parameters: {"userid": userId},
    );
    var decodedRes = BatchCompleteListResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.batchCompData ?? [];
  }

  @override
  Future<List<SkuDtlData>> getBatchCompDtlData({
    required String userId,
    required String batchid,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getBatchCompDtlData,
      parameters: {"userid": userId, "batchid": batchid},
    );
    var decodedRes = BatchComDtlDataResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.skuDtlData ?? [];
  }

  @override
  Future<void> batchCompDtlDataLnUpdt({
    required String userId,
    required String mtldtlid,
    required String madeqty,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.batchCompDtlDataLnUpdt,
      parameters: {"userid": userId, "mtldtlid": mtldtlid, "madeqty": madeqty},
    );
    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.errorMessage);
    }
  }

  @override
  Future<void> completeBatch({
    required String userId,
    required int batchid,
  }) async {
    var response = await httpService.getCall(
      endPoint: ApiEndPoints.userQrSaveWithTrn,
      parameters: {"p_user_name": userId, "p_batch_id": batchid},
    );
    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.errorMessage);
    }
  }

  @override
  Future<void> getBatchReleaseData({
    required String userId,
    required String orgId,
    required String batchId,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getBatchReleaseData,
      parameters: {"userid": userId, "orgid": orgId, "batchid": batchId},
    );
    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
  }

  @override
  Future<List<RcvIotData>> getRcvInvOrgTrnData({required String userId}) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getRcvInvOrgTrnData,
      parameters: {"userid": userId},
    );
    var decodedRes = RcvInvOrgTrnDataResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.rcvIotData ?? [];
  }

  @override
  Future<List<IotTrnData>> getIotTrnData({required String userId}) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getIotTrnData,
      parameters: {"userid": userId},
    );

    var decodedRes = IotTrnDataResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.iotTrnData ?? [];
  }

  @override
  Future<List<JobOrderData>> getJobOrderSumHistory({
    required String userId,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getJobOrderSumHistory,
      parameters: {"userid": userId},
    );
    var decodedRes = JobOrderSumHistoryResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.jobLocatorInfo ?? [];
  }

  @override
  Future<List<UserOrg>> getOrgs() async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getOrgs,
      parameters: {},
    );
    var decodedRes = OrgsResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.orgData ?? [];
  }

  @override
  Future<void> giveOrgAccess({
    required String newUserId,
    required String userId,
    required String orgId,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.giveOrgAccess,
      parameters: {"newuserid": newUserId, "userid": userId, "orgid": orgId},
    );
    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.errorMessage);
    }
  }

  @override
  Future<MachineCreateResponse> createMachine({
    required String machinename,
    required String userId,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.createMachine,
      parameters: {"machinename": machinename, "userid": userId},
    );
    var decodedRes = MachineCreateResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes;
  }

  @override
  Future<List<OrgMachineInfo>> assignMachineToOrg({
    required String machinename,
    required String userId,
    required String orgId,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.assignMachineToOrg,
      parameters: {
        "userid": userId,
        "orgid": orgId,
        "machinename": machinename,
      },
    );
    var decodedRes = MachineAssignResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.orgMachineInfo ?? [];
  }

  @override
  Future<List<SubInvData>> getSubInv({required String orgId}) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getSubInv,
      parameters: {"orgid": orgId},
    );
    var decodedRes = SubInvResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.subinvData ?? [];
  }

  @override
  Future<void> createLocator({
    required String userId,
    required String orgId,
    required String pSubInv,
    required String pRow,
    required String pRack,
    required String pBeen,
    required String pDesc,
  }) async {
    await httpService.postCall(
      endPoint: ApiEndPoints.createLocator,
      parameters: {
        "userid": userId,
        "orgid": orgId,
        "p_subinv": pSubInv,
        "prow": pRow,
        "prack": pRack,
        "pbeen": pBeen,
        "pdesc": pDesc,
      },
    );
  }

  @override
  Future<List<RqrData>> getRePrintData({required String pTrno}) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getRePrintData,
      parameters: {"ptrno": pTrno},
    );
    var decodedRes = RePrintQrResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.rqrData ?? [];
  }

  @override
  Future<List<Qrtype>> getQrtype() {
    return httpService
        .getCall(endPoint: ApiEndPoints.getRePrintData, parameters: {})
        .then((response) {
          var decodedRes = QrTypeResponse.fromJson(response);
          if (decodedRes.statusCode != 200) {
            throw ApiDataException(decodedRes.message);
          }
          return decodedRes.qrtype ?? [];
        });
  }

  @override
  Future<void> enableRePrint({
    required String pTrno,
    required String qrType,
  }) async {
    var response = await httpService.putCall(
      endPoint: ApiEndPoints.getRePrintData,
      parameters: {"ptrno": pTrno, "qrtype": qrType},
    );
    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
  }

  @override
  Future<List<JobDetail>> getJobDtlDrillDw({
    required String userid,
    required String jobOrderNo,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getJobDtlDrillDw,
      parameters: {"userid": userid, "joborderno": jobOrderNo},
    );
    var decodedRes = JobDtlDrillDwResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.jobDetails ?? [];
  }

  @override
  Future<List<JobLocatorInfo>> getJobLocDrillDw({
    required String userid,
    required String jobOrderNo,
    required String itemCode,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getJobLocDrillDw,
      parameters: {
        "userid": userid,
        "joborderno": jobOrderNo,
        "itemcode": itemCode,
      },
    );
    var decodedRes = JoLocDrillDwResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.jobLocatorInfo ?? [];
  }

  @override
  Future<OpmDashSmResponse> getOpmDashboardSM({required String userid}) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getOpmDashboardSM,
      parameters: {"userid": userid},
    );
    var decoderRes = OpmDashSmResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.message);
    }
    return decoderRes;
  }

  @override
  Future<void> askAdd({required String userid, required String askText}) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.askAdd,
      parameters: {"userid": userid, "asktext": askText},
    );
    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
  }

  @override
  Future<List<GptInfo>> getMessages({required String userid}) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getMessages,
      parameters: {"userid": userid},
    );
    var decodedRes = ChatListResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.gptInfo ?? [];
  }

  @override
  Future<List<TaskInfo>> getTaskInfoList({required String userid}) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getTaskInfoList,
      parameters: {"userid": userid},
    );
    var decodedRes = TaskInfoResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.taskInfo ?? [];
  }

  @override
  Future<List<JoInfo>> getJoList({required String userid}) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getJoList,
      parameters: {"userid": userid},
    );
    var decodedRes = JobOrderListResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.taskJoInfo ?? [];
  }




  //+++++++++++++++++++++++++++++Task update and save++++++++++++++++++++++++++++++++++++++
  @override
  Future<void> saveTaskStatus({
    required String userid,
    required String taskStatus,
    required int taskId,
    required String machineName,
  }) async {
    var response = await httpService.putCall(
      endPoint: ApiEndPoints.saveTaskStatus,
      parameters: {
        "userid": userid,
        "taskstatus": taskStatus,
        "tskid": taskId,
        "machine_name": machineName
      },
    );
    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
  }

  @override
  Future<void> saveTaskStatusToExAuto({
    required String vUser,
    required String vStatus,
    required String vNote,
    required int taskId,
    required String vCustomerPo,
    required String vJobOrderNo,
    required String vFdate,
    required String vTdate,
    required String vAdate,
  }) async {
    var response = await httpService.manualCall(
      url: "http://pqc.prangroup.com:8115/api/TaskUpdate",
      method: "POST",
      pathParameters: {},
      headers: {
        'ss': 'Task',
        'yy': 'HJDyh876Yhdsf543GDJksn',
        'Content-Type': 'application/json',
      },
      body: json.encode([
        {
          "v_customer_po": vCustomerPo,
          "v_job_order_no": vJobOrderNo,
          "v_fdate": vFdate,
          "v_tdate": vTdate,
          "v_adate": vAdate,
          "v_user": vUser,
          "v_status": vStatus,
          "v_note": vNote,
          "v_task_id": taskId,
        },
      ]),
    );
    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
  }

  @override
  Future<List<JobOrderInfo>> getJobOrderInfo({
    required String userId,
    required String itemId,
    required String jobOrderNo,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getJobOrderInfo,
      parameters: {"jobno": jobOrderNo, "itemid": itemId, "userid": userId},
    );

    var decodedRes = JobOrderInfoResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.jobOrderInfo ?? [];
  }

  @override
  Future<List<ShiftData>> getShiftData() async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getShiftData,
      parameters: {},
    );
    var decodedRes = ShiftDataResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.shiftData ?? [];
  }

  @override
  Future<BatchShiftChangeResponse> getBatchShiftData({
    required String userId,
    required int orgId,
    required String batchNo,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getBatchShiftData,
      parameters: {"userid": userId, "orgid": orgId, "batchno": batchNo},
    );
    var decodedRes = BatchShiftChangeResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes;
  }

  @override
  Future<void> batchShiftChange({
    required String userId,
    required String lotNo,
    required String shiftName,
    required String machineName,
    required String manPower,
  }) async {
    var response = await httpService.putCall(
      endPoint: ApiEndPoints.batchShiftChange,
      parameters: {
        "lotno": lotNo,
        "userid": userId,
        "shiftnm": shiftName,
        "mcnname": machineName,
        "manpw": manPower,
      },
    );
    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
  }

  @override
  Future<List<JobOrderCompletion>> getJoComplList({
    required String userId,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getJoComplList,
      parameters: {"userid": userId},
    );
    var decodedRes = JobOrderCompletionListResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.jobData ?? [];
  }

  @override
  Future<void> completeJO({
    required String userId,
    required String jobOrderNo,
  }) async {
    var response = await httpService.putCall(
      endPoint: ApiEndPoints.completeJO,
      parameters: {"userid": userId, "joborderno": jobOrderNo},
    );
    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
  }

  @override
  Future<List<TopJoInfo>> getTopJOInfoList({required String userId}) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getTopJOInfoList,
      parameters: {"userid": userId},
    );
    var decoderRes = TopJoInfoListResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.message);
    }
    return decoderRes.topJoInfo ?? [];
  }

  @override
  Future<List<Task>> getTaskList({required String userId}) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getTaskList,
      parameters: {"userid": userId},
    );
    var decodedRes = TaskListResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.allTaskList ?? [];
  }

  @override
  Future<void> taskAssign({
    required String userId,
    required String assigneeId,
    required String department,
    required String taskId,
  }) async {
    var response = await httpService.putCall(
      endPoint: ApiEndPoints.taskAssign,
      parameters: {
        "userid": userId,
        "assigneeid": assigneeId,
        "deptname": department,
        "taskid": taskId,
      },
    );
    var decoderRes = GenericResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.message);
    }
  }

  @override
  Future<BatchStatusCheckResponse> getBatchStatus({
    required String userId,
    required String lotNo,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getBatchStatus,
      parameters: {"userid": userId, "lotno": lotNo},
    );
    var decoderRes = BatchStatusCheckResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.errmsg);
    }
    return decoderRes;
  }

  @override
  Future<void> createProject({
    required String pname,
    required String pDesc,
    required String stDate,
    required String endate,
    required String pManager,
    required String pClientName,
    required String pBudget,
    required String pStatus,
    required String pPriority,
    required String pTtlPerson,
    required String pManHours,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.createProject,
      parameters: {
        "v_start_date": stDate,
        "v_end_date": endate,
        "v_project_manager": pManager,
        "v_project_name": pname,
        "v_priority": pPriority,
        "v_description": pDesc,
        "v_status": pStatus,
        "v_client": pClientName,
        "v_budjet": pBudget,
        "v_required_person": pTtlPerson,
        "v_man_hour": pManHours,
        "PROJECTS_INFO": pDesc,
        "v_project_company": pClientName,
      },
    );
    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.errorMessage);
    }
  }

  @override
  Future<List<Department>> getDeptList({required String userId}) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getDeptList,
      parameters: {"userid": userId},
    );
    var decoderRes = DepartmentListResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.message);
    }
    return decoderRes.deptList ?? [];
  }

  @override
  Future<List<Buyer>> getBuyerList({required String userId}) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getBuyerList,
      parameters: {"userid": userId},
    );
    var decoderRes = BuyerListResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.message);
    }
    return decoderRes.buyerList ?? [];
  }

  @override
  Future<List<Project>> getProjectList({required String userId}) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getProjectList,
      parameters: {"userid": userId},
    );
    var decoderRes = ProjectListResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.message);
    }
    return decoderRes.projectList ?? [];
  }

  @override
  Future<void> createMainTask({
    required String userId,
    required MainTask mainTask,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.createMainTask,
      parameters: {
        "projectid": mainTask.projectId?.projectId ?? "",
        "taskname": mainTask.taskName ?? "",
        "taskdesc": mainTask.taskDesc ?? "",
        "assigneeid": mainTask.assignee?.userId ?? "",
        "stddt": mainTask.stDate ?? "",
        "enddt": mainTask.enDate ?? "",
        "taskdept": mainTask.taskDept?.taskDept ?? "",
        "userid": userId,
        "taskparentid": mainTask.taskparentid?.taskId ?? "0",
        "jobno": mainTask.jobNo ?? "0",
      },
    );
    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.errorMessage);
    }
  }

  @override
  Future<List<ParentTask>> getParentTaskList({
    required String userId,
    required int projectId,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getParentTaskList,
      parameters: {"userid": userId, "projectid": projectId},
    );
    var decoderRes = ParentTaskListResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.message);
    }
    return decoderRes.parentTaskList ?? [];
  }

  @override
  Future<List<PoJob>> getPoJobList({
    required String userId,
    required String jobpono,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getPoJobList,
      parameters: {"userid": userId, "jobpono": jobpono},
    );
    var decoderRes = PoJobListResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.message);
    }
    return decoderRes.poJobList ?? [];
  }

  @override
  Future<void> addTaskNote({
    required String userId,
    required int taskId,
    required String tasknote,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.addTaskNote,
      parameters: {"userid": userId, "taskid": taskId, "tasknote": tasknote},
    );
    var decoderRes = GenericResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.message);
    }
  }

  @override
  Future<List<TaskNote>> getTaskNoteList({
    required String userId,
    required int taskId,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getTaskNoteList,
      parameters: {"userid": userId, "taskid": taskId},
    );
    var decoderRes = TaskNoteListResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.message);
    }
    return decoderRes.taskNoteList ?? [];
  }

  @override
  Future<void> locatorTranfer({
    required String userid,
    required String torackid,
    required String trnid,
  }) async {
    var response = await httpService.putCall(
      endPoint: ApiEndPoints.locatorTranfer,
      parameters: {
        "userid": userid,
        "p_locator_id": torackid,
        "p_trn_id": trnid,
      },
    );
    var decoderRes = GenericResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.errorMessage);
    }
  }

  @override
  Future<void> userPassChange({
    required String userid,
    required String oldPass,
    required String newPass,
  }) async {
    var response = await httpService.putCall(
      endPoint: ApiEndPoints.userPassChange,
      parameters: {
        "old_passw": oldPass,
        "new_passw": newPass,
        "userid": userid,
      },
    );
    var decoderRes = GenericResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.errorMessage);
    }
  }

  @override
  Future<List<PurchaseRequisition>> getPurchaseRequisitionList({
    required String userId,
  }) async {
    var response = await httpService.getCall(
      endPoint: ApiEndPoints.getPurchaseRequisitionList,
      parameters: {"user_id": userId},
    );
    var decoderRes = PurchaseReqListResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.errmsg);
    }
    return decoderRes.purchaseRequisition ?? [];
  }

  @override
  Future<List<PurchaseRequisitionDetail>> getPurchaseRequisitionDetails({
    required int headerId,
  }) async {
    var response = await httpService.getCall(
      endPoint: ApiEndPoints.getPurchaseRequisitionDetails,
      parameters: {"header_id": headerId},
    );
    var decodedRes = PurchaseRequDtlsResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.errmsg);
    }
    return decodedRes.purchaseRequisitionDetails ?? [];
  }

  @override
  Future<GenericResponse> updatePurReqDtl({
    required int headerId,
    required int itemId,
    required int qty,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.updatePurReqDtl,
      parameters: {"qty": qty, "headerId": headerId, "itemId": itemId},
    );
    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.errorMessage);
    }
    return decodedRes;
  }

  @override
  Future<GenericResponse> approvePurReq({
    required String reqNo,
    required String userId,
    required int orgId,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.approvePurReq,
      parameters: {"user_id": userId, "requisition_no": reqNo, "org_id": orgId},
    );
    var decoderRes = GenericResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.errorMessage);
    }
    return decoderRes;
  }

  @override
  Future<List<OperationUnit>> getOperationUnit() async {
    var response = await httpService.getCall(
      endPoint: ApiEndPoints.getOperationUnit,
      parameters: {},
    );
    var decoderRes = OperationUnitListResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.message);
    }
    return decoderRes.operationUnitList ?? [];
  }

  @override
  Future<List<GrnPurchaseReqNumber>> getGrnPurchaseReqList({
    required int ordId,
  }) async {
    var response = await httpService.getCall(
      endPoint: ApiEndPoints.getGrnPurchaseReqList,
      parameters: {"orgId": ordId},
    );
    var decoderRes = GrnPurchaseReqListResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.message);
    }
    return decoderRes.purchaseReqList ?? [];
  }

  @override
  Future<List<GrnJO>> getGrnJOList({required String reqNo}) async {
    var response = await httpService.getCall(
      endPoint: ApiEndPoints.getGrnJOList,
      parameters: {"reqNo": reqNo},
    );
    var decoderRes = GrnJoListResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.message);
    }
    return decoderRes.grnJoList ?? [];
  }


  ////////////////////Select Po list////////////////////////////////////////////////////////////
  // @override
  // Future<List<GrnPO>> getGrnPOList({required String jobOrderNo}) async {
  //   var response = await httpService.getCall(
  //     endPoint: ApiEndPoints.getGrnPOList,
  //     parameters: {"jobOrderNo": jobOrderNo},
  //   );
  //   var decoderRes = GrnPoListResponse.fromJson(response);
  //   if (decoderRes.statusCode != 200) {
  //     throw ApiDataException(decoderRes.message);
  //   }
  //   return decoderRes.poList ?? [];
  // }




  @override
  Future<List<GrnPO>> getGrnPOList({required String Ou, required String P_ORGANIZATION_ID}) async {
    var response = await httpService.getCall(
      endPoint: ApiEndPoints.getGrnPOList,
      parameters: {"orgId": Ou,"P_ORGANIZATION_ID":P_ORGANIZATION_ID},
    );
    var decoderRes = GrnPoListResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.message);
    }
    return decoderRes.poList ?? [];
  }




  //////////////Locate Stock qr list////////////////////////////
  @override
  Future<List<GrnQr>> getGrnQrList({
    required String userId,
    required String qrType,
  }) async {
    var response = await httpService.getCall(
      endPoint: ApiEndPoints.getGrnQrSave,
      parameters: {"userId": userId, "qtype": qrType},
      // parameters: {"userId": userId, "qtype": "STOCK_QR"},

    );
    var decoderRes = GrnQrListResponse.fromJson(response);


    debugPrint("++++++++++++Lcator List response++++++++${response}++++++++++++++++++++++");

    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.message);
    }
    return decoderRes.grnQr ?? [];
  }





  //////////////Locator stock qr Save/////////////////////////////////////////////////
  @override
  Future<void> grnStockQrSave({
    required String userId,
    required int orgId,
    required int itemId,
    required num qty,
    required String locId,
    required String subInv,
  }) async {





    var response = await httpService.putCall(
      endPoint: ApiEndPoints.getGrnQrSave,
      parameters: {
        "orgId": orgId,
        "itemId": itemId,
        "subInv": subInv,
        "locId": locId,
        "qty": qty,
        "userId": userId,

        'qtype': "STOCK_QR",
      },
    );



    var decoderRes = GenericResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.errorMessage);
    }
  }

  // @override
  // Future<void> grnQrSave({
  //   required String userId,
  //   required int orgId,
  //   // required int itemId,
  //   required String itemId,
  //   required num qty,
  //   required int poHeaderId,
  // }) async {
  //
  //
  //   debugPrint("++++++++++ orgId: $orgId++++++++++++++++++++++++++");
  //   debugPrint("++++++++++ itemId: $itemId++++++++++++++++++++++++++");
  //   debugPrint("++++++++++qty : $qty++++++++++++++++++++++++++");
  //   debugPrint("++++++++++userId : $userId++++++++++++++++++++++++++");
  //   debugPrint("++++++++++poHeaderId : $poHeaderId++++++++++++++++++++++++++");
  //
  //
  //
  //   var response = await httpService.putCall(
  //     endPoint: ApiEndPoints.getGrnQrSave,
  //     parameters: {
  //       "orgId": orgId,
  //       "itemId": itemId,
  //       "poHeaderId": poHeaderId,
  //       "qty": qty,
  //       "userId": userId,
  //       'qtype': "GRN_QR",
  //     },
  //   );
  //
  //   debugPrint("++++++++++Response : $response++++++++++++++++++++++++++");
  //   var decoderRes = GenericResponse.fromJson(response);
  //   if (decoderRes.statusCode != 200) {
  //     throw ApiDataException(decoderRes.errorMessage);
  //   }
  // }





  @override
  Future<void> grnQrSave({
    required String userId,
    required int orgId,
    required String itemId,
    required num qty,
    required int poHeaderId,
  }) async {
    final params = {
      "orgId": orgId.toString(),
      "poHeaderId": poHeaderId.toString(),
      "itemId": itemId.toString(),
      "userId": userId.toString(),
      "qty": qty.toString(),
      "V_out": "null",
      "qtype": "GRN_QR",
    };

    debugPrint("++++++++++ GRN QR SAVE PARAMS ++++++++++");
    debugPrint("orgId      : ${params["orgId"]}");
    debugPrint("poHeaderId : ${params["poHeaderId"]}");
    debugPrint("itemId     : ${params["itemId"]}");
    debugPrint("userId     : ${params["userId"]}");
    debugPrint("qty        : ${params["qty"]}");
    debugPrint("V_out      : ${params["V_out"]}");
    debugPrint("qtype      : ${params["qtype"]}");
    debugPrint("++++++++++++++++++++++++++++++++++++++++");

    var response = await httpService.putCall(
      endPoint: ApiEndPoints.getGrnQrSave,
      parameters: params,
    );

    debugPrint("++++++++++ GRN QR SAVE RESPONSE ++++++++++");
    debugPrint(response.toString());
    debugPrint("++++++++++++++++++++++++++++++++++++++++++");

    var decoderRes = GenericResponse.fromJson(response);

    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.errorMessage);
    }
  }




  /////////////Stock Issue/////////////////////////////////////
  @override
  Future<void> grnIssue({
    required String userId,
    required int orgId,
    required int itemId,
    required String locId,
    required String lotNo,
    required num qty,
  }) {
    return httpService
        .postCall(
          endPoint: ApiEndPoints.grnTrans,
          parameters: {
            "userid": userId,
            "org_id": orgId,
            "inventory_id": itemId,
            "locatorid": locId,////////////////Test ID///////////////////
            "lot_no": lotNo,
            "V_QTY": qty,
          },
        )
        .then((response) {
          var decoderRes = GenericResponse.fromJson(response);

          debugPrint("+++++++++Grn Issue+++++++${decoderRes.toJson()}++++++++++++++++++++++");


          if (decoderRes.statusCode != 200) {
            throw ApiDataException(decoderRes.errorMessage);
          }
        });
  }




  @override
  Future<void> newIssue({
    required String userId,
    required int orgId,
    required String lotNo,
  }) {
    return httpService
        .postCall(
          endPoint: ApiEndPoints.restockTemp,
          parameters: {
            "p_user_name": userId,
            "p_organization_id": orgId,
            "p_lot_no": lotNo,
          },
        )
        .then((response) {
          var decoderRes = GenericResponse.fromJson(response);
          if (decoderRes.statusCode != 200) {
            throw ApiDataException(decoderRes.errorMessage);
          }
        });
  }





  ////////////////////Inventory re-stock///////////////////////////////////////////////



  @override
  Future<void> grnRcv({
    required String userId,
    required int orgId,
    required int itemId,
    required String locId,
    required String lotNo,
    required String? pQty,
  }) {
    return httpService
        .putCall(
          endPoint: ApiEndPoints.grnTrans,
          parameters: {
            "userid": userId,
            "org_id": orgId,
            "inventory_id": itemId,
            "locatorid": locId,
            "lot_no": lotNo,
            "p_qty": pQty,
          },
        )
        .then((response) {
          var decoderRes = GenericResponse.fromJson(response);
          if (decoderRes.statusCode != 200) {
            throw ApiDataException(decoderRes.errorMessage);
          }
        });
  }

  @override
  Future<void> newRcv({
    required String userId,
    required String locId,
    required String lotNo,
    required String? pQty,
  }) {
    return httpService
        .getCall(
          endPoint: ApiEndPoints.restockTemp,
          parameters: {
            "p_user_name": userId,
            "p_locatorid": locId,
            "p_lot_no": lotNo,
            "p_qty": pQty,
          },
        )
        .then((response) {
          var decoderRes = GenericResponse.fromJson(response);
          if (decoderRes.statusCode != 200) {
            throw ApiDataException(decoderRes.errorMessage);
          }
        });
  }

  @override
  Future<GrnQrOnhandQty> getGrnQrOnHandQty({required String lotNo}) {
    return httpService
        .getCall(endPoint: ApiEndPoints.grnTrans, parameters: {"lotNum": lotNo})
        .then((response) {
          var decoderRes = GrnQrOnHandQtyResponse.fromJson(response);
          if (decoderRes.statusCode != 200) {
            throw ApiDataException(decoderRes.errmsg);
          }
          return decoderRes.grnQrOnhandQty ?? GrnQrOnhandQty();
        });
  }

  @override
  Future<List<UserOrg>> getGrnOrgList({required int ouId,required String userid}) async {
    var response = await httpService.getCall(
      endPoint: ApiEndPoints.getGrnOrgList,
      parameters: {"ouid": ouId,"userid":userid},
    );
    var decoderRes = GrnOrgListResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.message);
    }
    return decoderRes.grnOrg ?? [];
  }

  @override
  Future<List<MOReqTask>> getMOReqList({required String userId}) async {
    var response = await httpService.getCall(
      endPoint: ApiEndPoints.getMOReqList,
      parameters: {"userid": userId},
    );
    var decoderRes = MOReqListResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.message);
    }
    return decoderRes.moReqTaskList ?? [];
  }

  @override
  Future<void> moReqSave({
    required String taskStatus,
    required int taskId,
  }) async {
    var response = await httpService.putCall(
      endPoint: ApiEndPoints.moReqSave,
      parameters: {"tskid": taskId, "taskstatus": taskStatus},
    );
    var decoderRes = GenericResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.errorMessage);
    }
  }

  @override
  Future<List<Customer>> getCustomerList({required String searchV}) async {
    var response = await httpService.getCall(
      endPoint: ApiEndPoints.getCustomerList,
      parameters: {"searchV": searchV},
    );
    var decoderRes = CustomerListResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.message);
    }
    return decoderRes.customerList ?? [];
  }

  @override
  Future<String> smplColHdrSave({
    required int crtOrg,
    required String customerCode,
    required String customerName,
    required String crtDate,
    required String note,
    required String assignee,
    required String userId,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.smplColHdrSave,
      parameters: {
        "crtOrg": crtOrg,
        "customerCode": customerCode,
        "customerName": customerName,
        "crtDate": crtDate,
        "note": note,
        "assignee": assignee,
        "userId": userId,
      },
    );
    var decoderRes = GenericResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.errorMessage);
    }
    return decoderRes.info ?? "";
  }

  @override
  Future<void> smplColHdrDtlSave({
    required int headerId,
    required String itemCode,
    required String itemName,
    required num qty,
    required String unit,
    String? picture,
    String? colorCode,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.smplColHdrDtlSave,
      parameters: {
        "headerId": headerId,
        "itemCode": itemCode,
        "itemName": itemName,
        "qty": qty,
        "unit": unit,
        "picture": picture,
        "colorCode": colorCode,
      },
    );
    var decoderRes = GenericResponse.fromJson(response);
    if (decoderRes.statusCode != 200) {
      throw ApiDataException(decoderRes.errorMessage);
    }
  }

  @override
  Future<List<SampleColQr>> getSmplColQrList({required String userId}) async {
    var response = await httpService.getCall(
      endPoint: ApiEndPoints.getSmplColQrList,
      parameters: {"userId": userId},
    );
    var decodedRes = SmplQrListResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.message);
    }
    return decodedRes.sampleColQr ?? [];
  }

  @override
  Future<void> updateSmplColQrList({required int id}) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getSmplColQrList,
      parameters: {"id": id},
    );
    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.errorMessage);
    }
  }

  @override
  Future<void> smplItemRcv({required int id, required String rackId}) async {
    var response = await httpService.putCall(
      endPoint: ApiEndPoints.getSmplColQrList,
      parameters: {"id": id, "rackId": rackId},
    );
    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.errorMessage);
    }
  }

  @override
  Future<void> updateGrnQrList({required String trnId}) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.getGrnQrSave,
      parameters: {"trnId": trnId},
    );
    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.errorMessage);
    }
  }

  @override
  Future<void> prodTransfer({
    required String userId,
    required String pTrnId,
    required String rackId,
  }) async {
    var response = await httpService.postCall(
      endPoint: ApiEndPoints.prodTransfer,
      parameters: {
        "v_userid": userId,
        "v_tlockid": rackId,
        "v_itemlotno": pTrnId,
      },
    );
    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.errorMessage);
    }
  }

  @override
  Future<void> prodTransferNew({
    required String userId,
    required String pTrnId,
    required String rackId,
    required String pQty,
    required int pItemId,
    required int pOrgId,
    required int? pFlocatorId,
  }) async {
    var response = await httpService.getCall(
      endPoint: ApiEndPoints.prodTransfer,
      parameters: {
        "v_userid": userId,
        "v_tlockid": rackId,
        "v_itemlotno": pTrnId,

        "v_organization_id": pOrgId,
        "v_inventory_item_id": pItemId,
        "P_QTY": pQty,
        "P_FLOCATOR_ID": pFlocatorId,
      },
    );
    debugPrint("++++++++++++v_userid: ${userId}++++++++++++++++++++++++");
    debugPrint("++++++++++++v_tlockid: ${rackId}++++++++++++++++++++++++");
    debugPrint("++++++++++++v_itemlotno: ${pTrnId}++++++++++++++++++++++++");
    debugPrint("++++++++++++v_organization_id: ${pOrgId}++++++++++++++++++++++++");
    debugPrint("++++++++++++P_QTY: ${pQty}++++++++++++++++++++++++");
    debugPrint("++++++++++++P_FLOCATOR_ID: ${pFlocatorId}++++++++++++++++++++++++");

    var decodedRes = GenericResponse.fromJson(response);
    if (decodedRes.statusCode != 200) {
      throw ApiDataException(decodedRes.errorMessage);
    }
  }

  @override
  Future<void> uploadPicture({required String filePath}) async {
    var response = await httpService.manualCallForFile(
      url: 'http://swift.prangroup.com:8521/alphan/ImageUpload/upload',
      method: 'POST',
      pathParameters: {},
      headers: {},
      body: "",
      fields: {'challanno': '1111', 'dbid': 'RFL'},
      filePath: filePath,
    );
    final List<dynamic> decodedList = json.decode(response);
    final List<ImageUploadResponse> responseList = decodedList
        .map((item) => ImageUploadResponse.fromMap(item))
        .toList();
    if (responseList[0].status != "Y") {
      throw const ApiDataException("Couldn't Upload Image");
    }
  }




  //////////////////Locate stock items//////////////////////////////////////////////////
  @override
  Future<List<ItemStock>> getItemStock({required int orgId}) {
    return httpService
        .getCall(
          endPoint: ApiEndPoints.getItemStock,
          parameters: {"orgId": orgId},
        )
        .then((response) {
          var decodedRes = ItemStockListResponse.fromJson(response);
          if (decodedRes.statusCode != 200) {
            throw ApiDataException(decodedRes.message);
          }
          return decodedRes.itemStock ?? [];
        });
  }

  @override
  Future<List<SubInventory>> getSubInventory({
    required int orgId,
    required int itemId,
  }) {
    return httpService
        .getCall(
          endPoint: ApiEndPoints.getUserBasicData,
          parameters: {"orgid": orgId, "itmid": itemId},
        )
        .then((response) {
          var decodedRes = SubInvListResponse.fromJson(response);
          if (decodedRes.statusCode != 200) {
            throw ApiDataException(decodedRes.message);
          }
          return decodedRes.subInventory ?? [];
        });
  }

  @override
  Future<List<Locator>> getLocator({
    required int orgId,
    required int itemId,
    required String subInvCode,
  }) {
    return httpService
        .putCall(
          endPoint: ApiEndPoints.getUserBasicData,
          parameters: {
            "orgid": orgId,
            "itemId": itemId,
            "subInvCode": subInvCode,
          },
        )
        .then((response) {
          var decodedRes = LocatorListResponse.fromJson(response);
          if (decodedRes.statusCode != 200) {
            throw ApiDataException(decodedRes.message);
          }
          return decodedRes.locator ?? [];
        });
  }

  @override
  Future<List<OrgWiseMessage>> getOrgWiseMess() {
    return httpService
        .getCall(endPoint: ApiEndPoints.getOrgWiseMessage, parameters: {})
        .then((response) {
          var decodedRes = OrgWiseMessageResponse.fromJson(response);
          if (decodedRes.statusCode != 200) {
            throw ApiDataException(decodedRes.message);
          }
          return decodedRes.orgwisemessage ?? [];
        });
  }

  @override
  Future<List<TestList>> getTestList() {
    return httpService
        .getCall(endPoint: ApiEndPoints.testList, parameters: {})
        .then((response) {
          var decodedRes = TestListResponse.fromJson(response);
          if (decodedRes.statusCode != 200) {
            throw ApiDataException(decodedRes.message);
          }
          return decodedRes.testList ?? [];
        });
  }
}
