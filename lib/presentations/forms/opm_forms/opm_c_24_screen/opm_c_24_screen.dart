import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pran_rfl_erp/app_data/models/test_list_response.dart';
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/app_dependency/di_container.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/common_text_field_widget.dart';
import 'package:pran_rfl_erp/common_widgets/custom_drop_down_button_widget.dart';
import 'package:pran_rfl_erp/common_widgets/read_qr_widget.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';
import 'package:pran_rfl_erp/core/utils/enums.dart';
import 'package:pran_rfl_erp/core/utils/healper_functions.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/item_qr_cubit.dart';
import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_24_screen/bloc/test_list_bloc.dart';

class OpmC24Screen extends StatelessWidget {
  const OpmC24Screen({super.key, required this.fromName});
  static const String routeName = "OPM-C-24-SCREEN";
  static const String routePath = "/OPM-C-24-SCREEN";
  final String fromName;
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ItemQrCubit()),
        BlocProvider(create: (context) => TestListBloc(getService())),
      ],
      child: OpmC24ScreenBody(fromName: fromName),
    );
  }
}



class SampleInfo {
  final String organization;
  final String stockType;
  final String? batchNo;
  final String quantity;

  // NEW: QR theke pawa data
  final String? itemName;
  final String? lotNo;

  SampleInfo({
    required this.organization,
    required this.stockType,
    this.batchNo,
    required this.quantity,
    this.itemName,
    this.lotNo,
  });
}










class OpmC24ScreenBody extends StatefulWidget {
  const OpmC24ScreenBody({super.key, required this.fromName});
  final String fromName;
  @override
  State<OpmC24ScreenBody> createState() => _OpmC24ScreenBodyState();
}

class _OpmC24ScreenBodyState extends State<OpmC24ScreenBody> {
  late UserInfoModel loggedUser;
  MobileScannerController? controller = MobileScannerController();



  String? _selectedOrganization;
  String? _selectedStockType;
  late TextEditingController _batchNoController;
  late TextEditingController _quantityController;
  late FocusNode _batchNoFocusNode;
  late FocusNode _quantityFocusNode;
  final List<SampleInfo> _samples = [];


  final List<String> _organizationList = [
    'PRAN Factory',
    'RFL Factory',
    'Corporate Office',
    'Other Org',
  ];

  final List<String> _stockTypeList = [
    'Inventory',
    'production',
  ];


  bool get _isCreateButtonEnabled {
    if (_selectedOrganization == null || _selectedStockType == null) {
      return false;
    }

    // jodi 'production' select kore, tahole batch number must lagbe
    if (_selectedStockType?.toLowerCase() == 'production') {
      return _batchNoController.text.trim().isNotEmpty;
    }

    if (_quantityController.text.trim().isNotEmpty!=true) {
      return false;
    }

    // onnanno stock type e batch lagbe na
    return true;
  }




  @override
  void initState() {
    super.initState();
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    context.read<TestListBloc>().add(GetTestList());
    _batchNoController = TextEditingController();
    _quantityController = TextEditingController();
    _batchNoFocusNode = FocusNode();
    _quantityFocusNode = FocusNode();
    _batchNoController.addListener(() {
      setState(() {});
    });
    _quantityController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppBar(appBartitle: widget.fromName),
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        margin: const EdgeInsets.fromLTRB(0, 8, 0, 50),
        child: Column(
          children: [
            const SizedBox(height: 10),
            ReadQrWidget(
              qrType: "Item QR",
              onPressed: () async {
                var data = await buildScanner(context, controller);
                if (context.mounted) {
                  context.read<ItemQrCubit>().setItemData(itemQrData: data);
                }
              },
            ),








            const SizedBox(height: 8),

            // 👉 QR scan er data show
            BlocBuilder<ItemQrCubit, ItemQrState>(
              builder: (context, state) {
                // 1) initial hole kichu show korbo na
                if (state is ItemQrInitial) {
                  return const SizedBox.shrink();
                }

                // 2) error hole error text show korte paro
                if (state is ItemQrDataError) {
                  return Text(
                    'Invalid QR / Parse error',
                    style: textTheme.bodyMedium!
                        .copyWith(color: Colors.red, fontWeight: FontWeight.bold),
                  );
                }

                // 3) data load hoile nice formatted container show
                if (state is ItemQrDataLoaded) {
                  final data = state.userBatchQrData;

                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blueAccent.shade100,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.itemname ?? '',
                          style: textTheme.bodyMedium!.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text('Good Qty : ${data.goodQty ?? 0}'),

                        Text('Lot No : ${data.lotno ?? 0}'),



                        // jodi aro field thake (lot, jo, etc.) ekhane add korte paro:
                        // Text('Lot : ${data.lotno ?? ""}'),
                        // Text('FPO : ${data.fpo ?? ""}'),
                      ],
                    ),
                  );
                }

                // safe fallback
                return const SizedBox.shrink();
              },
            ),







            const SizedBox(height: 5),






            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Sample Info",
                    style: textTheme.bodyMedium!.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 👉 Organization dropdown
                  DropdownButtonFormField<String>(
                    value: _selectedOrganization,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Select Organization',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: _organizationList
                        .map(
                          (org) => DropdownMenuItem<String>(
                        value: org,
                        child: Text(org),
                      ),
                    )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedOrganization = value;
                      });
                    },
                  ),

                  const SizedBox(height: 10),

                  // 👉 Stock Type dropdown
                  DropdownButtonFormField<String>(
                    value: _selectedStockType,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Select Stock Type',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: _stockTypeList
                        .map(
                          (st) => DropdownMenuItem<String>(
                        value: st,
                        child: Text(st),
                      ),
                    )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedStockType = value;
                      });
                    },
                  ),

                  // 🔹 NEW: jodi 'production' select kore tahole Batch No field dekhabo
                  if (_selectedStockType?.toLowerCase() == 'production') ...[
                    const SizedBox(height: 10),
                    CommonTextFieldWidget(
                      controller: _batchNoController,
                      focusNode: _batchNoFocusNode,
                      hintText: "Enter Batch Number",
                      // labelText: "Batch Number", // iccha hole use korte paro
                    ),
                  ],

                  const SizedBox(height: 12),



                    CommonTextFieldWidget(
                      controller: _quantityController,
                      focusNode: _quantityFocusNode,
                      hintText: "Enter Quantity",
                      // labelText: "Batch Number", // iccha hole use korte paro
                    ),


                  const SizedBox(height: 12),

                  // 👉 Create button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isCreateButtonEnabled
                          ? () {
                        // 1) QR state theke item name & lot no nibo
                        final qrState = context.read<ItemQrCubit>().state;
                        String? itemName;
                        String? lotNo;

                        if (qrState is ItemQrDataLoaded) {
                          itemName = qrState.userBatchQrData.itemname;
                          lotNo = qrState.userBatchQrData.lotno?.toString();
                        }

                        // 2) create object from current form + qr data
                        final sample = SampleInfo(
                          organization: _selectedOrganization!,
                          stockType: _selectedStockType!,
                          batchNo: _selectedStockType?.toLowerCase() == 'production'
                              ? _batchNoController.text.trim()
                              : null,
                          quantity: _quantityController.text.trim(),
                          itemName: itemName,
                          lotNo: lotNo,
                        );

                        setState(() {
                          _samples.add(sample);
                        });

                        // 3) field clear kore deya
                        _batchNoController.clear();
                        _quantityController.clear();
                      }
                          : null,
                      style: ButtonStyle(
                        foregroundColor: MaterialStateProperty.resolveWith<Color>(
                              (states) => Colors.black,
                        ),
                      ),
                      child: const Text('Create'),
                    ),
                  ),


                ],
              ),
            ),







            Expanded(
              child: _samples.isEmpty
                  ? const SizedBox
                  .shrink() // iccha hole "No sample added" text dite paro
                  : ListView.separated(
                itemCount: _samples.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final sample = _samples[index];
                  return Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.grey.shade300,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [

                        Text(
                          "${sample.itemName}",
                          style: textTheme.bodyMedium!
                              .copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),

                        Text(
                          "Lot No: ${sample.lotNo}",
                          style: textTheme.bodyMedium!
                              .copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),

                        Text(
                          "Org: ${sample.organization}",
                          style: textTheme.bodyMedium!
                              .copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text("Stock Type: ${sample.stockType}"),
                        if (sample.batchNo != null &&
                            sample.batchNo!.isNotEmpty)
                          Text("Batch No: ${sample.batchNo}"),
                        Text("Quantity: ${sample.quantity}"),
                      ],
                    ),
                  );
                },
              ),
            ),









          ],
        ),
      ),
    );
  }
}

class QcItemWidget extends StatelessWidget {
  const QcItemWidget({super.key, required this.index, required this.testItem});
  final int index;
  final TestList testItem;
  @override
  Widget build(BuildContext context) {
    return QcItemWidgetContent(index: index, testItem: testItem);
  }
}

class QcItemWidgetContent extends StatefulWidget {
  const QcItemWidgetContent({
    super.key,
    required this.index,
    required this.testItem,
  });

  final int index;
  final TestList testItem;

  @override
  State<QcItemWidgetContent> createState() => _QcItemWidgetContentState();
}

class _QcItemWidgetContentState extends State<QcItemWidgetContent> {
  late TextEditingController addCommentController;
  late FocusNode addCommentFocusNode;
  TestParam? _selectedParams;
  @override
  void initState() {
    addCommentController = TextEditingController();
    addCommentFocusNode = FocusNode();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Dismissible(
        key: Key(widget.index.toString()),
        direction: _selectedParams != null
            ? DismissDirection.startToEnd
            : DismissDirection.none,
        dismissThresholds: const {DismissDirection.startToEnd: 0.8},
        confirmDismiss: (direction) async {
          return await showDialog<bool>(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text("Are You Sure"),
                    actions: <Widget>[
                      TextButton(
                        child: const Text("Cancel"),
                        onPressed: () {
                          Navigator.pop(
                            context,
                            false,
                          ); // Return false if cancelled
                        },
                      ),
                      TextButton(
                        child: const Text("OK"),
                        onPressed: () {
                          Navigator.pop(
                            context,
                            true,
                          ); // Return true if confirmed
                        },
                      ),
                    ],
                  );
                },
              ) ??
              false; // Default to false if dialog is dismissed without selection
        },
        onDismissed: (direction) {
          // context.read<TaskInfoBloc>().add(RemoveTaskInfo(index: index));

          // var status =
          //     context.read<VariableStateHandlerCubit<TaskStatusType>>().state!;
          // var loggedUser = context.read<LoggedUserInfoCubit>().state!;
          // context.read<TaskSaveBloc>().add(
          //       TaskSave(
          //         userId: loggedUser.userId,
          //         taskStatus: status.value,
          //         taskId: data.tasksid ?? 0,
          //       ),
          //     );
        },
        background: Container(
          decoration: BoxDecoration(color: Colors.green.shade400),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(width: 10),
              Icon(Icons.save, color: appTheme.white),
            ],
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Colors.pink.shade800, Colors.pink.shade800],
            ),
          ),
          child: Container(
            color: appTheme.white,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: appTheme.primary.withOpacity(0.95),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${widget.testItem.testName}",
                    style: textTheme.bodyMedium!.copyWith(
                      color: appTheme.white,
                    ),
                  ),
                  Text(
                    "Remarks- ${widget.testItem.remarks}",
                    style: textTheme.bodyMedium!.copyWith(
                      color: appTheme.white,
                    ),
                  ),
                  const SizedBox(height: 5),
                  CommonDropdownButton<TestParam>(
                    value: _selectedParams,
                    // fillColor: appTheme.primary,
                    // hintcolor: Colors.white,
                    onChanged: (value) {
                      setState(() {
                        _selectedParams = value;
                      });
                    },
                    hintText: "Change Quality",
                    items: widget.testItem.testParams,
                  ),
                  const SizedBox(height: 16),
                  CommonTextFieldWidget(
                    controller: addCommentController,
                    focusNode: addCommentFocusNode,
                    // labelText: "Add Comment",
                    hintText: "Add Comment",
                  ),



                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}








