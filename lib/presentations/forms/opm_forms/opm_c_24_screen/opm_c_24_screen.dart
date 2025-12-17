import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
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

import '../../../../app_data/models/depot_model.dart';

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


  DepotModel? _selectedDepot;
  List<DepotModel> _depotList = [];
  bool _isLoadingDepot = false;
  String? _depotError;


  Future<void> _fetchDepotList() async {
    setState(() {
      _isLoadingDepot = true;
      _depotError = null;
    });

    try {
      final uri = Uri.parse(
        'https://ego.rflgroupbd.com:8077/ords/rpro/invtran/Depot_List',
      );

      final res = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
        },
      );

      if (res.statusCode != 200) {
        throw Exception('Depot_List API failed: HTTP ${res.statusCode}');
      }

      final dynamic decoded = safeJsonDecode(res.body);

      // ✅ ORDS অনেক সময় {"items":[...]} দেয়, আবার অনেক সময় direct list হতে পারে
      List<dynamic> rawList = [];

      if (decoded is List) {
        rawList = decoded;
      } else if (decoded is Map<String, dynamic>) {
        if (decoded['items'] is List) {
          rawList = decoded['items'] as List;
        } else if (decoded['ITEMS'] is List) {
          rawList = decoded['ITEMS'] as List;
        } else {
          // fallback: map এর ভিতরে প্রথম List value খুঁজে নেয়
          final v = decoded.values
              .cast<dynamic>()
              .firstWhere((e) => e is List, orElse: () => <dynamic>[]);
          if (v is List) rawList = v;
        }
      }

      final depots = rawList
          .where((e) => e is Map)
          .map((e) => DepotModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();

      setState(() {
        _depotList = depots;

        // selection invalid হলে reset
        if (_selectedDepot != null &&
            !_depotList.any((d) => d.organizationId == _selectedDepot!.organizationId)) {
          _selectedDepot = null;
        }
      });
    } catch (e) {
      setState(() {
        _depotError = e.toString();
        _depotList = [];
        _selectedDepot = null;
      });
    } finally {
      if (mounted) {
        setState(() => _isLoadingDepot = false);
      }
    }
  }




  dynamic safeJsonDecode(String body) {
    final trimmed = body.trim();

    // 1) normal decode
    try {
      return jsonDecode(trimmed);
    } catch (_) {}

    // 2) যদি এমন হয়: {  [ ... ]  }  => শুধু array অংশটা বের করে decode
    final start = trimmed.indexOf('[');
    final end = trimmed.lastIndexOf(']');
    if (start != -1 && end != -1 && end > start) {
      final arrText = trimmed.substring(start, end + 1);
      return jsonDecode(arrText);
    }

    // 3) শেষ fallback
    throw FormatException('Invalid JSON: ${trimmed.substring(0, trimmed.length > 120 ? 120 : trimmed.length)}');
  }



  final List<String> _stockTypeList = [
    'Inventory',
    'production',
  ];




  bool get _isCreateButtonEnabled {
    if (_selectedDepot == null || _selectedStockType == null) return false;

    if (_quantityController.text.trim().isEmpty) return false;

    if (_selectedStockType?.toLowerCase() == 'production') {
      return _batchNoController.text.trim().isNotEmpty;
    }

    return true;
  }



  bool _isCreatingSample = false;

  String _fixBrokenJson(String s) {
    var t = s.trim();
    // ORDS bug:  "sample_id":,  ->  "sample_id":null,
    t = t.replaceAll(RegExp(r'":\s*,'), '":null,');
    t = t.replaceAll(RegExp(r'":\s*}'), '":null}');
    return t;
  }


  Future<Map<String, dynamic>> _hitCreateSampleApi({
    required String sampleQty,
    required String uom,
    required int samplerId,
    required int organizationId,
    required int inventoryItemId,
    required int pUser,
  }) async {
    final uri = Uri.parse(
      'https://ego.rflgroupbd.com:8077/ords/rpro/QC/create_sample',
    ).replace(queryParameters: {
      'p_sample_qty': sampleQty,
      'p_sample_qty_uom': uom,
      'p_sampler_id': samplerId.toString(),
      'p_organization_id': organizationId.toString(),
      'p_inventory_item_id': inventoryItemId.toString(),
      'P_USER': pUser.toString(),

      // ✅ "null" string না, empty দাও (ORDS অনেক সময় null দিলে broken JSON দেয়)
      'p_out_sample_id': '',
      'p_out_sample_no': '',
    });

    final res = await http.post(uri, headers: {'Accept': 'application/json'});

    // ✅ HTTP 2xx ছাড়া fail
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('create_sample failed: HTTP ${res.statusCode}\n${res.body}');
    }

    // ✅ broken JSON fix করে decode
    final fixedBody = _fixBrokenJson(res.body);
    final decoded = safeJsonDecode(fixedBody);

    final map = decoded is Map<String, dynamic>
        ? decoded
        : (decoded is Map ? Map<String, dynamic>.from(decoded) : <String, dynamic>{'raw': decoded});

    // ✅ body-এর ভিতরের status_code check
    final internal = int.tryParse(map['status_code']?.toString() ?? '');
    if (internal != null && internal != 200) {
      throw Exception('create_sample failed: status_code=$internal, message=${map['message']}');
    }

    debugPrint("+++++++++++++Success ${map}++++++++++++++++");

    return map;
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


    _fetchDepotList();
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




                  if (_depotError != null) ...[
                    Text(
                      _depotError!,
                      style: textTheme.bodyMedium!.copyWith(color: Colors.red),
                    ),
                    const SizedBox(height: 8),
                  ],

                  DropdownButtonFormField<DepotModel>(
                    value: _selectedDepot,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: _isLoadingDepot ? 'Loading Organization...' : 'Select Organization',
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: _depotList
                        .map(
                          (d) => DropdownMenuItem<DepotModel>(
                        value: d,
                        child: Text('${d.organizationCode} - ${d.organizationName}'),
                      ),
                    )
                        .toList(),
                    onChanged: _isLoadingDepot
                        ? null
                        : (value) {
                      setState(() {
                        _selectedDepot = value;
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
                      onPressed: (_isCreateButtonEnabled && !_isCreatingSample)
                          ? () async {
                        // ✅ QR scan না থাকলে create হবে না
                        final qrState = context.read<ItemQrCubit>().state;
                        if (qrState is! ItemQrDataLoaded) {

                          return;
                        }

                        setState(() => _isCreatingSample = true);

                        try {
                          final data = qrState.userBatchQrData;

                          final itemName = data.itemname;
                          final lotNo = data.lotno?.toString();

                          // ✅ inventoryItemId safe parse
                          final invIdStr = (itemName ?? '').split('-').first.trim();
                          final inventoryItemId = int.tryParse(invIdStr);
                          if (inventoryItemId == null || inventoryItemId == 0) {
                            throw Exception("Invalid inventoryItemId from QR: $invIdStr");
                          }

                          // ✅ API call (success না হলে exception throw হবে)
                          final apiRes = await _hitCreateSampleApi(
                            sampleQty: _quantityController.text.trim(),
                            uom: "PCS",
                            samplerId: 27236,
                            organizationId: _selectedDepot!.organizationId,
                            inventoryItemId: inventoryItemId,
                            pUser: int.parse(loggedUser.userId),
                          );

                          // ✅ API SUCCESS হলে এখানেই list এ add হবে
                          final orgText =
                              '${_selectedDepot!.organizationCode} - ${_selectedDepot!.organizationName}';

                          final sample = SampleInfo(
                            organization: orgText,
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

                          // ✅ success হলে field clear
                          _batchNoController.clear();
                          _quantityController.clear();


                          debugPrint("create_sample response: $apiRes");
                        } catch (e) {

                        } finally {
                          if (mounted) setState(() => _isCreatingSample = false);
                        }
                      }
                          : null,
                      style: ButtonStyle(
                        foregroundColor: MaterialStateProperty.resolveWith<Color>(
                              (states) => Colors.black,
                        ),
                      ),
                      child: _isCreatingSample
                          ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : const Text('Create'),
                    ),
                  )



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