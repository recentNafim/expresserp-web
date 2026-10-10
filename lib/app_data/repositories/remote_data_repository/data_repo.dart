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
import 'package:pran_rfl_erp/app_data/models/grn_po_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/grn_purchase_req_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/grn_qr_list_response.dart';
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
import 'package:pran_rfl_erp/app_data/models/task_note_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/temp_batch_data_response.dart';
import 'package:pran_rfl_erp/app_data/models/test_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/top_jo_info_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/transfer_batch_data_response.dart';
import 'package:pran_rfl_erp/app_data/models/prod_batch_data_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_create_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_qr_print_response.dart';
import 'package:pran_rfl_erp/core/data_class/main_task.dart';
import '../../models/task_list_response.dart';
import '../../models/user_menu_item_response.dart';
import '../../models/user_info_model.dart';

abstract class DataRepo {
  Future<void> saveUserToLocal({required UserInfoModel userInfoModel});
  Future<void> clearUserFrmLocal();
  Future<UserInfoModel?> getLoggedUser();
  Future<void> saveCompanyToLocal({required CompanyModel comModel});
  Future<void> clearCompanyFrmLocal();
  Future<CompanyModel?> getCompany();

  Future<void> sendProdQrInfo(
    String itemId,
    String batchId,
    String qty,
    String goodQty,
    String badQty,
    String machine,
  );
  Future<List<TempBatchData>> getTempBatchData();
  Future<void> transferBatch({
    required String pTrnid,
    required String userid,
    required String rackId,
    required String rqty,
    required String split,
  });
  Future<List<TransferBatchData>> getTransferBatchData({
    required String userId,
  });
  Future<List<UserMachine>> getUserMachine({required String userId});
  Future<void> rackTransfer({required int transactId, required String userId});
  Future<List<JobHistory>> getJobHistory({
    required String userId,
    required String jobNo,
  });
  Future<void> tranferDelete({required int trnsfid, required String userId});
  Future<UserInfo> authenticate({
    required String userid,
    required String passw,
  });

  Future<List<UserMenuItem>> getUserMenu({required String userid});
  Future<List<UserOrg>> getUserOrg({required String userid});
  Future<List<UserOrg>> getRcvingOrgs();
  Future<List<UserBatch>> getProdBatchData({
    required String userid,
    required String orgid,
    required String jobOrderNo,
  });
  Future<List<UserBatch>> getProdBatchWipData({
    required String userid,
    required String orgid,
    required String jobOrderNo,
  });
  Future<ProdBasicDataResponse> getProdBasicData({
    required String userid,
    required String orgid,
    required String orgCode,
  });
  Future<ProdBasicDataResponse> getProdBasicData2({
    required String userid,
    required String orgid,
    required String orgCode,
  });

  Future<void> interOrgTransfer({
    required String userid,
    required String itemlotno,
    required String torackid,
    required String trnid,
  });
  Future<void> ebsInterOrgTransfer({
    required String userid,
    required String itemlotno,
    required String torackid,
    required String trnid,
  });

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
  });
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
  });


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
  });




  Future<List<UserBatchQrData>> getUserQrPrintData({
    required String userid,
    required String orgid,
    required String type,
  });

  Future<void> updateProdQrPrintStatus({required String trnlotno});
  Future<List<SysModuleData>> getSystemModule({required String userId});
  Future<List<SysMenuparentData>> getSystemMenuParent({
    required String userId,
    required String moduleName,
  });

  Future<void> sysCreateMenu({
    required String userId,
    required String pMenuName,
    required String pMenuType,
    required String pModule,
    required String? pParent,
  });

  Future<List<AppsUserData>> getAppsUser();
  Future<List<NewUserInfo>> createUser({
    required String newUserId,
    required String newUserName,
    required String userId,
    required String passw,
    required String appUser,
    required String mobileNo,
    required String desigName,
    required String deptName,
  });
  Future<List<QrUserData>> getQrUsers();
  Future<List<QrModuleData>> getQrUserMenu({
    required String newUserId,
    required String creatorId,
  });
  Future<List<QrUserChildMenu>> getQrUserChildMenu({
    required String newUserId,
    required String creatorId,
    required String routeName,
  });
  Future<void> giveUserMenuPermission({
    required String userId,
    required String newUserId,
    required String menuId,
  });
  Future<List<LotTrnData>> getLotTrnData({
    required String userId,
    required String racklocator,
  });
  Future<List<LotTrnData>> getLotTrnDataNew({
    required String userId,
    required String racklocator,
  });
  Future<List<BatchCloseData>> getBatchCloseData({required String userId});
  Future<void> batchClose({required String userId, required int batchid});
  Future<List<BatchCompData>> getBatchCompData({required String userId});
  Future<List<SkuDtlData>> getBatchCompDtlData({
    required String userId,
    required String batchid,
  });
  Future<void> batchCompDtlDataLnUpdt({
    required String userId,
    required String mtldtlid,
    required String madeqty,
  });
  Future<void> completeBatch({required String userId, required int batchid});
  Future<void> getBatchReleaseData({
    required String userId,
    required String orgId,
    required String batchId,
  });
  Future<List<RcvIotData>> getRcvInvOrgTrnData({required String userId});
  Future<List<IotTrnData>> getIotTrnData({required String userId});
  Future<List<JobOrderData>> getJobOrderSumHistory({required String userId});
  Future<List<UserOrg>> getOrgs();
  Future<void> giveOrgAccess({
    required String newUserId,
    required String userId,
    required String orgId,
  });
  Future<MachineCreateResponse> createMachine({
    required String machinename,
    required String userId,
  });

  Future<List<OrgMachineInfo>> assignMachineToOrg({
    required String machinename,
    required String userId,
    required String orgId,
  });
  Future<List<SubInvData>> getSubInv({required String orgId});
  Future<void> createLocator({
    required String userId,
    required String orgId,
    required String pSubInv,
    required String pRow,
    required String pRack,
    required String pBeen,
    required String pDesc,
  });
  Future<List<RqrData>> getRePrintData({required String pTrno});
  Future<List<Qrtype>> getQrtype();
  Future<void> enableRePrint({required String pTrno, required String qrType});

  Future<List<JobDetail>> getJobDtlDrillDw({
    required String userid,
    required String jobOrderNo,
  });

  Future<List<JobLocatorInfo>> getJobLocDrillDw({
    required String userid,
    required String jobOrderNo,
    required String itemCode,
  });
  Future<OpmDashSmResponse> getOpmDashboardSM({required String userid});
  Future<void> askAdd({required String userid, required String askText});
  Future<List<GptInfo>> getMessages({required String userid});
  Future<List<TaskInfo>> getTaskInfoList({required String userid});
  Future<List<JoInfo>> getJoList({required String userid});
  Future<void> saveTaskStatus({
    required String userid,
    required String taskStatus,
    required int taskId,
    required String machineName,
  });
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
  });
  Future<List<JobOrderInfo>> getJobOrderInfo({
    required String userId,
    required String itemId,
    required String jobOrderNo,
  });
  Future<List<ShiftData>> getShiftData();
  Future<BatchShiftChangeResponse> getBatchShiftData({
    required String userId,
    required int orgId,
    required String batchNo,
  });
  Future<void> batchShiftChange({
    required String userId,
    required String lotNo,
    required String shiftName,
    required String machineName,
    required String manPower,
  });
  Future<List<JobOrderCompletion>> getJoComplList({required String userId});
  Future<void> completeJO({required String userId, required String jobOrderNo});
  Future<List<TopJoInfo>> getTopJOInfoList({required String userId});
  Future<List<Task>> getTaskList({required String userId});
  Future<void> taskAssign({
    required String userId,
    required String assigneeId,
    required String department,
    required String taskId,
  });
  Future<BatchStatusCheckResponse> getBatchStatus({
    required String userId,
    required String lotNo,
  });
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
  });
  Future<List<Department>> getDeptList({required String userId});
  Future<List<Buyer>> getBuyerList({required String userId});
  Future<List<Project>> getProjectList({required String userId});
  Future<void> createMainTask({
    required String userId,
    required MainTask mainTask,
  });
  Future<List<ParentTask>> getParentTaskList({
    required String userId,
    required int projectId,
  });
  Future<List<PoJob>> getPoJobList({
    required String userId,
    required String jobpono,
  });
  Future<void> addTaskNote({
    required String userId,
    required int taskId,
    required String tasknote,
  });
  Future<List<TaskNote>> getTaskNoteList({
    required String userId,
    required int taskId,
  });
  Future<void> locatorTranfer({
    required String userid,
    required String torackid,
    required String trnid,
  });
  Future<void> userPassChange({
    required String userid,
    required String oldPass,
    required String newPass,
  });

  Future<List<PurchaseRequisition>> getPurchaseRequisitionList({
    required String userId,
  });
  Future<List<PurchaseRequisitionDetail>> getPurchaseRequisitionDetails({
    required int headerId,
  });
  Future<GenericResponse> updatePurReqDtl({
    required int headerId,
    required int itemId,
    required int qty,
  });
  Future<GenericResponse> approvePurReq({
    required String reqNo,
    required String userId,
    required int orgId,
  });
  Future<List<OperationUnit>> getOperationUnit();
  Future<List<GrnPurchaseReqNumber>> getGrnPurchaseReqList({
    required int ordId,
  });
  Future<List<GrnJO>> getGrnJOList({required String reqNo});
  Future<List<GrnPO>> getGrnPOList({required String Ou,required String P_ORGANIZATION_ID});
  Future<List<GrnQr>> getGrnQrList({
    required String userId,
    required String qrType,
  });
  Future<void> grnStockQrSave({
    required String userId,
    required int orgId,
    required int itemId,
    required num qty,
    required String locId,
    required String subInv,
  });
  Future<void> grnQrSave({
    required String userId,
    required int orgId,
    // required int itemId,
    required String itemId,
    required num qty,
    required int poHeaderId,
  });
  Future<void> grnIssue({
    required String userId,
    required int orgId,
    required int itemId,
    required String locId,
    required String lotNo,
    required num qty,
  });
  Future<void> newIssue({
    required String userId,
    required int orgId,
    required String lotNo,
  });
  Future<void> newRcv({
    required String userId,
    required String locId,
    required String lotNo,
    required String? pQty,
  });
  Future<void> grnRcv({
    required String userId,
    required int orgId,
    required int itemId,
    required String locId,
    required String lotNo,
    required String? pQty,
  });
  Future<GrnQrOnhandQty> getGrnQrOnHandQty({required String lotNo});
  Future<List<UserOrg>> getGrnOrgList({required int ouId,required String userid});
  Future<List<MOReqTask>> getMOReqList({required String userId});
  Future<void> moReqSave({required String taskStatus, required int taskId});
  Future<List<Customer>> getCustomerList({required String searchV});
  Future<String> smplColHdrSave({
    required int crtOrg,
    required String customerCode,
    required String customerName,
    required String crtDate,
    required String note,
    required String assignee,
    required String userId,
  });
  Future<void> smplColHdrDtlSave({
    required int headerId,
    required String itemCode,
    required String itemName,
    required num qty,
    required String unit,
    String? picture,
    String? colorCode,
  });
  Future<List<SampleColQr>> getSmplColQrList({required String userId});
  Future<void> smplItemRcv({required int id, required String rackId});
  Future<void> updateSmplColQrList({required int id});
  Future<void> updateGrnQrList({required String trnId});
  Future<void> uploadPicture({required String filePath});
  Future<void> prodTransfer({
    required String userId,
    required String pTrnId,
    required String rackId,
  });
  Future<void> prodTransferNew({
    required String userId,
    required String pTrnId,
    required String rackId,
    required String pQty,
    required int pItemId,
    required int pOrgId,
    required int pFlocatorId,
  });
  Future<List<ItemStock>> getItemStock({required int orgId});
  Future<List<SubInventory>> getSubInventory({
    required int orgId,
    required int itemId,
  });
  Future<List<Locator>> getLocator({
    required int orgId,
    required int itemId,
    required String subInvCode,
  });
  Future<List<OrgWiseMessage>> getOrgWiseMess();
  Future<List<TestList>> getTestList();
}
