
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pran_rfl_erp/app_data/models/grn_jo_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/grn_po_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/grn_purchase_req_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/operation_unit_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_data/models/user_org_response.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/common_lable_wth_textfield.dart';
import 'package:pran_rfl_erp/common_widgets/custom_dropdown_search.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/text_input_formatters.dart';
import 'package:pran_rfl_erp/global_blocs/bloc/operation_unit_bloc.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/variable_state_handler_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_10_screen/bloc/grn_qr_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/inv_forms/inv_c_10_screen/bloc/grn_qr_save_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/po_forms/po_c_2_screen/bloc/grn_job_order_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/po_forms/po_c_2_screen/bloc/grn_org_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/po_forms/po_c_2_screen/bloc/grn_po_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/forms/po_forms/po_c_2_screen/bloc/grn_purchase_req_list_bloc.dart';
import 'package:pran_rfl_erp/presentations/print_grn_qr_screen/print_grn_qr_screen.dart';

class PoC2Screen extends StatelessWidget {
  const PoC2Screen({super.key, required this.fromName});
  static const String routeName = "PO-C-2-SCREEN";
  static const String routePath = "/PO-C-2-SCREEN";
  final String fromName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => OperationUnitBloc(getService())),
        BlocProvider(create: (context) => GrnOrgListBloc(getService())),
        BlocProvider(create: (context) => GrnPurchaseReqListBloc(getService())),
        BlocProvider(create: (context) => GrnJobOrderListBloc(getService())),
        BlocProvider(create: (context) => GrnPOListBloc(getService())),
        BlocProvider(create: (context) => GrnQrListBloc(getService())),
        BlocProvider(create: (context) => GrnQrSaveBloc(getService())),
        BlocProvider(create: (context) => VariableStateHandlerCubit<OperationUnit>()),
        BlocProvider(create: (context) => VariableStateHandlerCubit<UserOrg>()),
        BlocProvider(create: (context) => VariableStateHandlerCubit<GrnPurchaseReqNumber>()),
        BlocProvider(create: (context) => VariableStateHandlerCubit<GrnJO>()),
        BlocProvider(create: (context) => VariableStateHandlerCubit<GrnPO>()),
      ],
      child: POC2ScreenBody(fromName: fromName),
    );
  }
}

class POC2ScreenBody extends StatefulWidget {
  const POC2ScreenBody({super.key, required this.fromName});
  final String fromName;

  @override
  State<POC2ScreenBody> createState() => _POC2ScreenBodyState();
}

class _POC2ScreenBodyState extends State<POC2ScreenBody> {
  final GlobalKey<FormState> _fromKey = GlobalKey<FormState>();
  late UserInfoModel loggedUser;

  final TextEditingController quantityTextController = TextEditingController();
  final FocusNode quantityFocusNode = FocusNode();

  final TextEditingController goodQtyTextController = TextEditingController();
  final FocusNode goodQtyFocusNode = FocusNode();

  final TextEditingController badQtyTextController = TextEditingController();
  final FocusNode badQtyFocusNode = FocusNode();

  String _wholeNumberText(dynamic value) {
    if (value == null) return "0";
    if (value is num) return value.toInt().toString();
    return (num.tryParse(value.toString())?.toInt() ?? 0).toString();
  }

  int _safeInt(String? value) {
    return num.tryParse((value ?? '').trim())?.toInt() ?? 0;
  }

  @override
  void initState() {
    super.initState();
    context.read<OperationUnitBloc>().add(OperationUnitGet());

    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    context.read<GrnQrListBloc>().add(
      GrnQrListGet(
        userId: loggedUser.userId.toString(),
        qrType: "GRN_QR",
      ),
    );
  }

  @override
  void dispose() {
    quantityTextController.dispose();
    goodQtyTextController.dispose();
    badQtyTextController.dispose();
    quantityFocusNode.dispose();
    goodQtyFocusNode.dispose();
    badQtyFocusNode.dispose();
    super.dispose();
  }

  int P_org=0;
  int selectedOrg=0;


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(appBartitle: "PO2${widget.fromName}"),
      body: BlocListener<GrnQrSaveBloc, GrnQrSaveState>(
        listenWhen: (prev, curr) =>
        prev.isSuccess != curr.isSuccess || prev.error != curr.error,
        listener: (context, state) {
          if (state.isSuccess) {
            context.read<VariableStateHandlerCubit<GrnPurchaseReqNumber>>().reset();
            context.read<VariableStateHandlerCubit<GrnJO>>().reset();
            context.read<VariableStateHandlerCubit<GrnPO>>().reset();

            goodQtyTextController.clear();
            badQtyTextController.clear();
            quantityTextController.clear();

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text("Save Successful"),
                backgroundColor: appTheme.primary,
              ),
            );

            context.read<GrnQrListBloc>().add(
              GrnQrListGet(
                userId: loggedUser.userId.toString(),
                qrType: "GRN_QR",
              ),
            );
          }

          if (state.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.error.toString()),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Form(
                key: _fromKey,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: BlocBuilder<OperationUnitBloc, OperationUnitState>(
                            builder: (context, state) {
                              return CustomDropdownSearch<OperationUnit>(
                                hintText: "Select OU",
                                enabled: state is OperationUnitSuccess,
                                value: context
                                    .watch<VariableStateHandlerCubit<OperationUnit>>()
                                    .state,
                                items: state is OperationUnitSuccess
                                    ? state.operationUnit
                                    : [],
                                onChanged: (value) {
                                  if (value != null) {
                                    context
                                        .read<VariableStateHandlerCubit<OperationUnit>>()
                                        .update(value);

                                    context.read<GrnPurchaseReqListBloc>().add(
                                      GrnPurchaseReqListGet(
                                        orgId: value.organizationId ?? 0,
                                      ),
                                    );

                                    context.read<GrnOrgListBloc>().add(
                                      GrnOrgListGet(
                                        ouId: value.organizationId ?? 0,
                                        userId: loggedUser.userId.toString(),
                                      ),
                                    );

                                    P_org= value.organizationId ?? 0;

                                    // context.read<GrnPOListBloc>().add(
                                    //   GrnPOListGet(
                                    //     orgId: value.organizationId ?? 0,
                                    //   ),
                                    // );
                                  }
                                },
                                validator: (value) {
                                  if (value == null) {
                                    return "Please Select OU";
                                  }
                                  return null;
                                },
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: BlocBuilder<GrnOrgListBloc, GrnOrgListState>(
                            builder: (context, state) {
                              return CustomDropdownSearch<UserOrg>(
                                hintText: "Select Org",
                                enabled: state is GrnOrgListSuccess,
                                value: context
                                    .watch<VariableStateHandlerCubit<UserOrg>>()
                                    .state,
                                items: state is GrnOrgListSuccess
                                    ? state.grnOrg
                                    : [],
                                onChanged: (value) {
                                  if (value != null) {
                                    context
                                        .read<VariableStateHandlerCubit<UserOrg>>()
                                        .update(value);
                                    context.read<GrnQrListBloc>().add(
                                      GrnQrListGet(
                                        userId: loggedUser.userId.toString(),
                                        qrType: "GRN_QR",
                                      ),
                                    );

                                    context.read<GrnPOListBloc>().add(
                                      GrnPOListGet(
                                        orgId: P_org,//value.organizationId ?? 0,
                                        P_ORGANIZATION_ID: value.organizationId??0,
                                      ),
                                    );
                                  }
                                },
                                validator: (value) {
                                  return null;
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: BlocBuilder<GrnPurchaseReqListBloc, GrnPurchaseReqListState>(
                            builder: (context, state) {
                              return CustomDropdownSearch<GrnPurchaseReqNumber>(
                                hintText: "Select PR",
                                enabled: state is GrnPurchaseReqListSuccess,
                                value: context
                                    .watch<
                                    VariableStateHandlerCubit<
                                        GrnPurchaseReqNumber>>()
                                    .state,
                                items: state is GrnPurchaseReqListSuccess
                                    ? state.purchaseReqNumber
                                    : [],
                                onChanged: (value) {
                                  if (value != null) {
                                    context
                                        .read<VariableStateHandlerCubit<GrnJO>>()
                                        .reset();

                                    context
                                        .read<
                                        VariableStateHandlerCubit<
                                            GrnPurchaseReqNumber>>()
                                        .update(value);

                                    context.read<GrnJobOrderListBloc>().add(
                                      GrnJobOrderListGet(
                                        reqNo: value.purchaseReqNumber ?? "",
                                      ),
                                    );
                                  }
                                },
                                validator: (value) {
                                  return null;
                                },
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: BlocBuilder<GrnJobOrderListBloc, GrnJobOrderListState>(
                            builder: (context, state) {
                              return CustomDropdownSearch<GrnJO>(
                                hintText: "Select JO",
                                enabled: state is GrnJobOrderListSuccess,
                                items: state is GrnJobOrderListSuccess
                                    ? state.grnJOList
                                    : [],
                                value: context
                                    .watch<VariableStateHandlerCubit<GrnJO>>()
                                    .state,
                                onChanged: (value) {
                                  if (value != null) {
                                    context
                                        .read<VariableStateHandlerCubit<GrnPO>>()
                                        .reset();
                                    context
                                        .read<VariableStateHandlerCubit<GrnJO>>()
                                        .update(value);
                                  }
                                },
                                validator: (value) {
                                  return null;
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: BlocBuilder<GrnPOListBloc, GrnPOListState>(
                            builder: (context, state) {
                              return CustomDropdownSearch<GrnPO>(
                                hintText: "Select PO",
                                enabled: state is GrnPOListSuccess,
                                items: state is GrnPOListSuccess
                                    ? state.grnPOList
                                    : [],
                                value: context
                                    .watch<VariableStateHandlerCubit<GrnPO>>()
                                    .state,
                                onChanged: (value) {
                                  if (value != null) {
                                    context
                                        .read<VariableStateHandlerCubit<GrnPO>>()
                                        .update(value);

                                    final qtyText = _wholeNumberText(value.quantity);
                                    goodQtyTextController.text = qtyText;
                                    badQtyTextController.text = '0';
                                    quantityTextController.text = qtyText;
                                  }
                                },
                                validator: (value) {
                                  if (value == null) {
                                    return "Please Select PO";
                                  }
                                  return null;
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    BlocBuilder<VariableStateHandlerCubit<GrnPO>, GrnPO?>(
                      builder: (context, state) {
                        if (state == null) {
                          return const SizedBox.shrink();
                        }
                        return Column(
                          children: [
                            const SizedBox(height: 10),
                            CommonLableWthTextField(
                              lableName: "Good Qty",
                              focusNode: goodQtyFocusNode,
                              textController: goodQtyTextController,
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                NumericalRangeFormatter(
                                  min: 1,
                                  max: state.quantity ?? 1,
                                ),
                              ],
                              validator: (value) {
                                return null;
                              },
                              onChanged: (value) {
                                final goodQty = _safeInt(value);
                                badQtyTextController.text = "0";
                                final badQty = _safeInt(badQtyTextController.text);
                                quantityTextController.text =
                                    (goodQty + badQty).toString();
                              },
                            ),
                            const SizedBox(height: 10),
                            CommonLableWthTextField(
                              lableName: "Bad Qty",
                              focusNode: badQtyFocusNode,
                              textController: badQtyTextController,
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                NumericalRangeFormatter(
                                  min: 0,
                                  max: state.quantity ?? 1,
                                ),
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              validator: (value) {
                                return null;
                              },
                              onChanged: (value) {
                                final badQty = _safeInt(value);
                                final goodQty = _safeInt(goodQtyTextController.text);
                                quantityTextController.text =
                                    (goodQty + badQty).toString();
                              },
                            ),
                            const SizedBox(height: 10),
                            CommonLableWthTextField(
                              lableName: "Quantity",
                              readOnly: true,
                              focusNode: quantityFocusNode,
                              textController: quantityTextController,
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              validator: (value) {
                                return null;
                              },
                              onChanged: (value) {},
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              BlocBuilder<GrnQrSaveBloc, GrnQrSaveState>(
                builder: (context, state) {
                  return ElevatedButton(


                    // onPressed: () {
                    //   if (_fromKey.currentState!.validate()) {
                    //     final selectedOu = context
                    //         .read<VariableStateHandlerCubit<OperationUnit>>()
                    //         .state;
                    //
                    //     final selectedOrg = context
                    //         .read<VariableStateHandlerCubit<UserOrg>>()
                    //         .state;
                    //
                    //     final grnPo = context
                    //         .read<VariableStateHandlerCubit<GrnPO>>()
                    //         .state;
                    //
                    //     if (selectedOu == null || selectedOrg == null || grnPo == null) {
                    //       ScaffoldMessenger.of(context).showSnackBar(
                    //         const SnackBar(
                    //           content: Text("Please select OU, Org and PO"),
                    //           backgroundColor: Colors.red,
                    //         ),
                    //       );
                    //       return;
                    //     }
                    //
                    //     final qty =
                    //         num.tryParse(goodQtyTextController.text.trim()) ??
                    //             num.tryParse(quantityTextController.text.trim()) ??
                    //             (grnPo.quantity ?? 0);
                    //
                    //     context.read<GrnQrSaveBloc>().add(
                    //       GrnQrSave(
                    //         userId: loggedUser.userId,
                    //         orgId: selectedOrg.organizationId ?? 0,
                    //         itemId: grnPo.itemId ?? "0",
                    //         poHeaderId: grnPo.poHeaderId ?? 0,
                    //         qty: qty,
                    //       ),
                    //     );
                    //   }
                    // },

                    onPressed: () {
                      if (_fromKey.currentState!.validate()) {
                        final selectedOu = context
                            .read<VariableStateHandlerCubit<OperationUnit>>()
                            .state;

                        final selectedOrg = context
                            .read<VariableStateHandlerCubit<UserOrg>>()
                            .state;

                        final grnPo = context
                            .read<VariableStateHandlerCubit<GrnPO>>()
                            .state;

                        if (selectedOu == null || selectedOrg == null || grnPo == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Please select OU, Org and PO"),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        final qty =
                            num.tryParse(goodQtyTextController.text.trim()) ??
                                num.tryParse(quantityTextController.text.trim()) ??
                                (grnPo.quantity ?? 0);

                        if ((grnPo.inventoryItemId ?? '').trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Inventory Item ID missing from PO list response"),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        final saveOrgId = selectedOrg.organizationId ?? grnPo.inventoryOrgId ?? 0;
                        final saveItemId = grnPo.inventoryItemId ?? "0";
                        final poHeaderId = grnPo.poHeaderId ?? 0;

                        debugPrint("========== FINAL GRN QR SAVE DATA ==========");
                        debugPrint("selected OU ID       : ${selectedOu.organizationId}");
                        debugPrint("selected Org ID      : ${selectedOrg.organizationId}");
                        debugPrint("PO orgId             : ${grnPo.orgId}");
                        debugPrint("PO inventoryOrgId    : ${grnPo.inventoryOrgId}");
                        debugPrint("PO itemCode          : ${grnPo.itemId}");
                        debugPrint("PO inventoryItemId   : ${grnPo.inventoryItemId}");
                        debugPrint("PO poHeaderId        : $poHeaderId");
                        debugPrint("Save orgId           : $saveOrgId");
                        debugPrint("Save itemId          : $saveItemId");
                        debugPrint("Save qty             : $qty");
                        debugPrint("============================================");

                        context.read<GrnQrSaveBloc>().add(
                          GrnQrSave(
                            userId: loggedUser.userId,
                            orgId: saveOrgId,
                            itemId: saveItemId,
                            poHeaderId: poHeaderId,
                            qty: qty,
                          ),
                        );
                      }
                    },


                    child: Text(
                      state.isLoading ? "Saving.." : "Save",
                      style: textTheme.bodyMedium!.copyWith(
                        color: appTheme.white,
                      ),
                    ),
                  );
                },
              ),




              Expanded(
                child: BlocBuilder<GrnQrListBloc, GrnQrListState>(
                  builder: (context, state) {
                    if (state.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (state.isSuccess) {
                      return ListView.separated(
                        itemBuilder: (context, index) {
                          final data = state.grnQrList[index];
                          return Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color.fromARGB(255, 209, 222, 245),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Item Name",
                                          style: textTheme.bodyMedium!.copyWith(
                                            fontSize: 15,
                                            color: appTheme.primary,
                                          ),
                                        ),
                                        Text(
                                          data.itemName.toString(),
                                          style: textTheme.bodySmall!.copyWith(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: appTheme.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Job Order",
                                          style: textTheme.bodyMedium!.copyWith(
                                            fontSize: 15,
                                            color: appTheme.primary,
                                          ),
                                        ),
                                        Text(
                                          data.jobOrderNo.toString(),
                                          style: textTheme.bodySmall!.copyWith(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: appTheme.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(width: 10),
                                    Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          "Organization",
                                          style: textTheme.bodyMedium!.copyWith(
                                            fontSize: 15,
                                            color: appTheme.primary,
                                          ),
                                        ),
                                        Text(
                                          "${data.organizationCode}-${data.organizationName}",
                                          style: textTheme.bodySmall!.copyWith(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: appTheme.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Trn Id",
                                          style: textTheme.bodyMedium!.copyWith(
                                            fontSize: 15,
                                            color: appTheme.primary,
                                          ),
                                        ),
                                        Text(
                                          data.lotNumber ?? "",
                                          style: textTheme.bodySmall!.copyWith(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: appTheme.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom().copyWith(
                                        padding:
                                        const WidgetStatePropertyAll<EdgeInsetsGeometry>(
                                          EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                        ),
                                        minimumSize: WidgetStateProperty.all<Size>(
                                          const Size(80, 30),
                                        ),
                                        backgroundColor:
                                        WidgetStatePropertyAll(
                                          appTheme.tertiary,
                                        ),
                                      ),
                                      // onPressed: () {
                                      //   context.pushNamed(
                                      //     PrintGrnQrScreen.routeName,
                                      //     extra: {
                                      //       "grnQrData": data,
                                      //       "grnQrPrintBlocCtx": context,
                                      //     },
                                      //   );
                                      // },

                                      onPressed: () {
                                        context.pushNamed(
                                          PrintGrnQrScreen.routeName,
                                          extra: {
                                            "grnQrData": data,
                                            "grnQrPrintBlocCtx": context,

                                            // এগুলো তোমার actual field name অনুযায়ী দেবে
                                            "poNo": data.poNumber ?? "",
                                            "grnNo": data.grnNo ?? "",
                                          },
                                        );
                                      },


                                      child: Row(
                                        children: [
                                          Text(
                                            "Print ",
                                            style: textTheme.bodyMedium!
                                                .copyWith(
                                              fontSize: 14,
                                              color: appTheme.white,
                                            ),
                                          ),
                                          Icon(
                                            Icons.qr_code,
                                            color: appTheme.white,
                                            size: 20,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                        separatorBuilder: (context, index) {
                          return const SizedBox(height: 10);
                        },
                        itemCount: state.grnQrList.length,
                      );
                    }
                    return Container();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

