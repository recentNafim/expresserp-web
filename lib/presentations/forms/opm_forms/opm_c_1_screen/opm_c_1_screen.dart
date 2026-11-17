// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:pran_rfl_erp/app_data/models/prod_basic_data_response.dart';
// import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
// import 'package:pran_rfl_erp/app_dependency/di_container.dart';
// import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
// import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';
// import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_1_screen/bloc/user_machine_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_1_screen/bloc/prod_qr_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_1_screen/bloc/prod_qr_info_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_1_screen/bloc/temp_batch_data_bloc.dart';
// import 'package:pran_rfl_erp/presentations/forms/opm_forms/opm_c_1_screen/widgets/prod_table_widget.dart';
// import 'package:syncfusion_flutter_datagrid/datagrid.dart';
//
// class OpmC1Screen extends StatelessWidget {
//   const OpmC1Screen({super.key, required this.fromName});
//   static const String routeName = "OPM-C-1-SCREEN";
//   static const String routePath = "/OPM-C-1-SCREEN";
//
//   final String fromName;
//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider(create: (context) => ProdQrBloc()),
//         BlocProvider(create: (context) => ProdQrInfoBloc(getService())),
//         BlocProvider(create: (context) => TempBatchDataBloc(getService())),
//         BlocProvider(create: (context) => UserMachineBloc(getService())),
//       ],
//       child: ProductionScreenBody(fromName: fromName),
//     );
//   }
// }
//
// class ProductionScreenBody extends StatefulWidget {
//   const ProductionScreenBody({super.key, required this.fromName});
//   final String fromName;
//   @override
//   State<ProductionScreenBody> createState() => _ProductionScreenBodyState();
// }
//
// class _ProductionScreenBodyState extends State<ProductionScreenBody> {
//   TextEditingController quantityTextController = TextEditingController();
//   FocusNode quantityFocusNode = FocusNode();
//   TextEditingController goodQtyTextController = TextEditingController();
//   FocusNode goodQtyFocusNode = FocusNode();
//   TextEditingController badQtyTextController = TextEditingController();
//   FocusNode badQtyFocusNode = FocusNode();
//   TextEditingController dropDownTextController = TextEditingController();
//
//   final String _locatorId = "";
//   final String _itemId = "";
//   UserInfoModel? loggedUser;
//   UserMachine? selectedMachine;
//   List<UserMachine> userMachineList = [];
//   GlobalKey<FormState> fromkey = GlobalKey();
//
//   @override
//   void initState() {
//     loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
//     context.read<UserMachineBloc>().add(
//       UserMachineGet(userId: loggedUser!.userId),
//     );
//     context.read<TempBatchDataBloc>().add(
//       TempBatchDataGet(userId: loggedUser!.userId),
//     );
//     super.initState();
//   }
//
//   @override
//   void dispose() {
//     quantityTextController.dispose();
//     goodQtyTextController.dispose();
//     badQtyTextController.dispose();
//     quantityFocusNode.dispose();
//     goodQtyFocusNode.dispose();
//     badQtyFocusNode.dispose();
//     dropDownTextController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: false,
//       appBar: CommonAppBar(appBartitle: 'opm1'+widget.fromName),
//       body: SingleChildScrollView(
//         child: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 15),
//           child: Column(
//             children: [
//               // const SizedBox(
//               //   height: 5,
//               // ),
//               // const UserDetailsWidget(),
//               const SizedBox(height: 15),
//               // BlocListener<ProdQrBloc, ProdQrState>(
//               //   listener: (context, state) {
//               //     if (state is ProdQrError) {
//               //       ScaffoldMessenger.of(context).showSnackBar(
//               //         const SnackBar(
//               //           content: Text(
//               //             "Unable to get locator Id",
//               //           ),
//               //           backgroundColor: Colors.red,
//               //         ),
//               //       );
//               //     }
//               //   },
//               //   child: ReadQrWidget(
//               //     qrType: "Scan QR",
//               //     onPressed: () async {
//               //       var data = await buildScanner(context, controller);
//               //       if (context.mounted) {
//               //         context.read<ProdQrBloc>().add(
//               //               ProdQrDataGet(
//               //                 qrData: data,
//               //               ),
//               //             );
//               //       }
//               //     },
//               //   ),
//               // ),
//               // BlocBuilder<ProdQrBloc, ProdQrState>(
//               //   buildWhen: (previous, current) => previous != current,
//               //   builder: (context, state) {
//               //     if (state is ProdQrLoaded) {
//               //       _locatorId = state.batchId;
//               //       _itemId = state.itemId;
//               //       return Container(
//               //         padding: const EdgeInsets.all(8.0),
//               //         decoration: BoxDecoration(
//               //             color: appTheme.primary.withOpacity(
//               //               0.5,
//               //             ),
//               //             borderRadius: BorderRadius.circular(5)),
//               //         child: Column(
//               //           children: [
//               //             Row(
//               //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               //               children: [
//               //                 Text(
//               //                   "Batch Id",
//               //                   style: textTheme.bodyMedium,
//               //                 ),
//               //                 const SizedBox(
//               //                   width: 10,
//               //                 ),
//               //                 Text(
//               //                   state.batchId,
//               //                   style: textTheme.bodyMedium,
//               //                 )
//               //               ],
//               //             ),
//               //             Row(
//               //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               //               children: [
//               //                 Text(
//               //                   "Item Id",
//               //                   style: textTheme.bodyMedium,
//               //                 ),
//               //                 const SizedBox(
//               //                   width: 10,
//               //                 ),
//               //                 Text(
//               //                   state.itemId,
//               //                   style: textTheme.bodyMedium,
//               //                 )
//               //               ],
//               //             ),
//               //           ],
//               //         ),
//               //       );
//               //     }
//               //     return Container();
//               //   },
//               // ),
//               // const SizedBox(
//               //   height: 10,
//               // ),
//               // Form(
//               //   key: fromkey,
//               //   child: Column(
//               //     children: [
//               //       const SizedBox(
//               //         height: 10,
//               //       ),
//               //       CommonLableWthTextField(
//               //         lableName: "Good Qty",
//               //         focusNode: goodQtyFocusNode,
//               //         textController: goodQtyTextController,
//               //         keyboardType: TextInputType.phone,
//               //         inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//               //         onChanged: (value) {
//               //           var goodQty = value.isEmpty ? 0 : int.parse(value);
//               //           badQtyTextController.text = "0";
//               //           var badQty = badQtyTextController.text.isEmpty
//               //               ? 0
//               //               : int.parse(badQtyTextController.text);
//               //           quantityTextController.text =
//               //               (goodQty + badQty).toString();
//               //         },
//               //         validator: (value) {
//               //           if (value == null || value.isEmpty) {
//               //             return "Please Enter Good Quantity";
//               //           }
//               //           if (int.parse(value) <= 0) {
//               //             return "Can't Be Zero";
//               //           }
//               //           return null;
//               //         },
//               //       ),
//               //       const SizedBox(
//               //         height: 10,
//               //       ),
//               //       CommonLableWthTextField(
//               //         lableName: "Bad Qty",
//               //         focusNode: badQtyFocusNode,
//               //         textController: badQtyTextController,
//               //         keyboardType: TextInputType.phone,
//               //         inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//               //         validator: (value) {
//               //           if (value == null || value.isEmpty) {
//               //             return "Please Enter Bad Quantity";
//               //           }
//
//               //           return null;
//               //         },
//               //         onChanged: (value) {
//               //           var badQty = value.isEmpty ? 0 : int.parse(value);
//               //           var goodQty = goodQtyTextController.text.isEmpty
//               //               ? 0
//               //               : int.parse(goodQtyTextController.text);
//               //           quantityTextController.text =
//               //               (goodQty + badQty).toString();
//               //         },
//               //       ),
//               //       const SizedBox(
//               //         height: 20,
//               //       ),
//               //       CommonLableWthTextField(
//               //         lableName: "Quantity",
//               //         readOnly: true,
//               //         focusNode: quantityFocusNode,
//               //         textController: quantityTextController,
//               //         keyboardType: TextInputType.phone,
//               //         inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//               //         validator: (value) {
//               //           if (value == null || value.isEmpty) {
//               //             return "Please Enter Quantity";
//               //           }
//               //           return null;
//               //         },
//               //         onChanged: (value) {},
//               //       ),
//               //       const SizedBox(
//               //         height: 10,
//               //       ),
//               //       Row(
//               //         mainAxisSize: MainAxisSize.max,
//               //         children: [
//               //           Expanded(
//               //             child: BlocBuilder<UserMachineBloc, UserMachineState>(
//               //               builder: (context, state) {
//               //                 if (state is UserMachineLoaded) {
//               //                   selectedMachine = state.selectedmachine;
//               //                   userMachineList = state.userMachineList;
//               //                 }
//               //                 return CommonDropDownMenuWidget(
//               //                   enabled: userMachineList.isNotEmpty,
//               //                   hintText: "Select Machine",
//               //                   controller: dropDownTextController,
//               //                   dropdownMenuEntries: userMachineList,
//               //                   onSelected: (value) {
//               // FocusScope.of(context).unfocus();
//               //  FocusManager.instance.primaryFocus?.unfocus();
//               //                     context
//               //                         .read<UserMachineBloc>()
//               //                         .add(MachineSelected(selectedLov: value));
//               //                     FocusManager.instance.primaryFocus?.unfocus();
//               //                   },
//               //                 );
//               //               },
//               //             ),
//               //           ),
//               //           const SizedBox(
//               //             width: 40,
//               //           ),
//               //           BlocConsumer<ProdQrInfoBloc, ProdQrInfoState>(
//               //             listener: (context, state) {
//               //               if (state is ProdQrInfoSuccess) {
//               //                 quantityTextController.clear();
//               //                 goodQtyTextController.clear();
//               //                 badQtyTextController.clear();
//               //                 context.read<ProdQrBloc>().add(ProdQrDataReset());
//               //                 ScaffoldMessenger.of(context).showSnackBar(
//               //                   SnackBar(
//               //                     content: const Text(
//               //                       "Successfully Added..",
//               //                     ),
//               //                     backgroundColor: appTheme.primary,
//               //                   ),
//               //                 );
//               //                 context.read<TempBatchDataBloc>().add(
//               //                       TempBatchDataGet(
//               //                         userId: loggedUser!.userId,
//               //                       ),
//               //                     );
//               //               }
//               //               if (state is ProdQrInfoError) {
//               //                 ScaffoldMessenger.of(context).showSnackBar(
//               //                   SnackBar(
//               //                     content: Text(
//               //                       state.error.toString(),
//               //                     ),
//               //                     backgroundColor: Colors.red,
//               //                   ),
//               //                 );
//               //               }
//               //             },
//               //             builder: (context, state) {
//               //               if (state is ProdQrInfoSuccess) {}
//               //               return ElevatedButton(
//               //                 onPressed: () {
//               //                   if (fromkey.currentState!.validate()) {
//               //                     if (int.parse(quantityTextController.text) !=
//               //                         int.parse(goodQtyTextController.text) +
//               //                             int.parse(
//               //                                 badQtyTextController.text)) {
//               //                       ScaffoldMessenger.of(context).showSnackBar(
//               //                         const SnackBar(
//               //                           content: Text(
//               //                             "Quantity Mismatch",
//               //                           ),
//               //                           backgroundColor: Colors.red,
//               //                         ),
//               //                       );
//               //                       return;
//               //                     }
//               //                     if (selectedMachine == null) {
//               //                       ScaffoldMessenger.of(context).showSnackBar(
//               //                         const SnackBar(
//               //                           content: Text(
//               //                             "Please Select Machine",
//               //                           ),
//               //                           backgroundColor: Colors.red,
//               //                         ),
//               //                       );
//               //                       return;
//               //                     }
//               //                     if (_itemId.isEmpty || _locatorId.isEmpty) {
//               //                       ScaffoldMessenger.of(context).showSnackBar(
//               //                         const SnackBar(
//               //                           content: Text(
//               //                             "Please Scan QR Code",
//               //                           ),
//               //                           backgroundColor: Colors.red,
//               //                         ),
//               //                       );
//               //                       return;
//               //                     }
//
//               //                     context.read<ProdQrInfoBloc>().add(
//               //                           ProdQrInfoSend(
//               //                             itemId: _itemId,
//               //                             batchId: _locatorId,
//               //                             qty: quantityTextController.text,
//               //                             goodQty: goodQtyTextController.text,
//               //                             badQty: badQtyTextController.text,
//               //                             machine:
//               //                                 selectedMachine?.machineName ??
//               //                                     "",
//               //                           ),
//               //                         );
//               //                   }
//               //                 },
//               //                 child: Text(
//               //                   state is ProdQrInfoLoading ? "Saving" : "Save",
//               //                   style: textTheme.bodyMedium!.copyWith(
//               //                     color: appTheme.white,
//               //                   ),
//               //                 ),
//               //               );
//               //             },
//               //           ),
//               //         ],
//               //       ),
//               //     ],
//               //   ),
//               // ),
//               const SizedBox(height: 10),
//               BlocBuilder<TempBatchDataBloc, TempBatchDataState>(
//                 builder: (context, state) {
//                   if (state is TempBatchDataLoading) {
//                     return const Center(child: CircularProgressIndicator());
//                   }
//                   if (state is TempBatchDataSuccess) {
//                     var tempBatchDataSource = TempBatchDataSource(
//                       tempBatchData: state.tempBatchDataList,
//                     );
//                     tempBatchDataSource.addColumnGroup(
//                       ColumnGroup(name: "Organization", sortGroupRows: false),
//                     );
//                     return SizedBox(
//                       height: MediaQuery.of(context).size.height * 0.6,
//                       child: ProdTableWidget(source: tempBatchDataSource),
//                     );
//                   }
//                   return Container();
//                 },
//               ),
//               const SizedBox(height: 10),
//             ],
//           ),
//         ),
//       ),
//       bottomSheet: const UserDetailsWidget(),
//     );
//   }
// }





import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/common_widgets/user_details_widget.dart';

/// OPM-C-1: Organization-wise Batch Status only.
/// Production Data and its Blocs have intentionally been removed.
class OpmC1Screen extends StatelessWidget {
  const OpmC1Screen({
    super.key,
    required this.fromName,
  });

  static const String routeName = 'OPM-C-1-SCREEN';
  static const String routePath = '/OPM-C-1-SCREEN';

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return ProductionScreenBody(fromName: fromName);
  }
}

/// Keeps the existing public widget name for compatibility with other screens.
class ProductionScreenBody extends StatelessWidget {
  const ProductionScreenBody({
    super.key,
    required this.fromName,
  });

  final String fromName;

  @override
  Widget build(BuildContext context) {
    final title = fromName.trim();
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppBar(
        appBartitle: title.isEmpty ? 'Batch Status' : title,
      ),
      body: const SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(15, 15, 15, 10),
          child: _OrgBatchStatusPanel(),
        ),
      ),
      bottomNavigationBar: const SafeArea(
        top: false,
        child: UserDetailsWidget(),
      ),
    );
  }
}

/// Org-wise Batch Status GET API panel.
/// Uses the e501 URL supplied for this implementation.
class _OrgBatchStatusPanel extends StatefulWidget {
  const _OrgBatchStatusPanel();

  @override
  State<_OrgBatchStatusPanel> createState() => _OrgBatchStatusPanelState();
}

class _OrgBatchStatusPanelState extends State<_OrgBatchStatusPanel> {
  // If the app selects its environment dynamically, replace this constant
  // with the existing AppConfig base URL. This is the URL you supplied.
  static const String _apiUrl =
      'https://e501.sihirbox.com:8071/ords/rpro/batch/batch_status';

  final TextEditingController _orgController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = false;
  String? _error;
  String? _loadedOrgId;
  int _requestId = 0;

  List<_BatchRecord> _batches = <_BatchRecord>[];
  _BatchSummary _summary = const _BatchSummary();
  String _statusFilter = 'all';

  @override
  void dispose() {
    _requestId++;
    _orgController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadBatchStatus() async {
    final orgId = _orgController.text.trim();
    final parsed = int.tryParse(orgId);

    if (parsed == null || parsed <= 0) {
      setState(() {
        _error = 'Please enter a valid Organization ID.';
        _loadedOrgId = null;
        _batches = <_BatchRecord>[];
        _summary = const _BatchSummary();
      });
      return;
    }

    FocusScope.of(context).unfocus();
    final thisRequest = ++_requestId;
    setState(() {
      _isLoading = true;
      _error = null;
      _loadedOrgId = null;
      _batches = <_BatchRecord>[];
      _summary = const _BatchSummary();
      _statusFilter = 'all';
      _searchController.clear();
    });

    try {
      final uri = Uri.parse(_apiUrl).replace(
        queryParameters: <String, String>{
          'p_organization_id': orgId,
        },
      );

      final response = await http.get(
        uri,
        headers: const <String, String>{
          'Accept': 'application/json',
        },
      ).timeout(const Duration(seconds: 45));

      if (!mounted || thisRequest != _requestId) return;

      dynamic decoded;
      try {
        decoded = jsonDecode(utf8.decode(response.bodyBytes));
      } on FormatException {
        throw const FormatException(
          'The server did not return valid JSON. '
              'Check the ORDS handler or HTTP 555 error.',
        );
      }

      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Unexpected API response format.');
      }

      final apiStatus = int.tryParse('${decoded['status_code'] ?? ''}');
      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          (apiStatus != null && apiStatus != 200)) {
        final apiMessage = (decoded['message'] ??
            decoded['error_message'] ??
            decoded['error'] ??
            'Request failed')
            .toString();
        final errorCode = decoded['error_code'];
        throw Exception(
          '$apiMessage${errorCode == null ? '' : ' (Code: $errorCode)'}',
        );
      }

      final rawBatches = decoded['batches'];
      if (rawBatches is! List) {
        throw const FormatException('API response is missing the batches list.');
      }

      final records = rawBatches.map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Invalid batch record in response.');
        }
        return _BatchRecord.fromJson(item);
      }).toList(growable: false);

      final rawSummary = decoded['status_summary'];
      final summary = rawSummary is Map<String, dynamic>
          ? _BatchSummary.fromJson(rawSummary, records.length)
          : _BatchSummary.fromBatches(records);

      setState(() {
        _batches = records;
        _summary = summary;
        _loadedOrgId = orgId;
        _isLoading = false;
      });
    } on TimeoutException {
      if (!mounted || thisRequest != _requestId) return;
      setState(() {
        _isLoading = false;
        _error = 'Request timed out. Check your connection and try again.';
      });
    } catch (error) {
      if (!mounted || thisRequest != _requestId) return;
      setState(() {
        _isLoading = false;
        _error = error.toString()
            .replaceFirst('Exception: ', '')
            .replaceFirst('FormatException: ', '');
      });
    }
  }

  List<_BatchRecord> get _visibleBatches {
    final search = _searchController.text.trim().toLowerCase();
    return _batches.where((record) {
      final matchesStatus = _statusFilter == 'all' ||
          (_statusFilter == 'other'
              ? !<int>{1, 2, 3, 4, -1}.contains(record.statusCode)
              : record.statusCode.toString() == _statusFilter);
      final matchesSearch = search.isEmpty ||
          record.batchNo.toLowerCase().contains(search) ||
          record.batchId.toLowerCase().contains(search) ||
          record.statusName.toLowerCase().contains(search);
      return matchesStatus && matchesSearch;
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _organizationInput(),
        if (_isLoading) ...[
          const SizedBox(height: 8),
          const LinearProgressIndicator(),
        ],
        const SizedBox(height: 8),
        Expanded(child: _resultBody()),
      ],
    );
  }

  Widget _organizationInput() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _orgController,
            enabled: !_isLoading,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              labelText: 'Organization ID',
              hintText: 'e.g. 383',
              prefixIcon: const Icon(Icons.business_outlined),
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onSubmitted: (_) => _loadBatchStatus(),
          ),
        ),
        const SizedBox(width: 8),
        FilledButton.icon(
          onPressed: _isLoading ? null : _loadBatchStatus,
          icon: const Icon(Icons.search),
          label: const Text('Get'),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
          ),
        ),
        IconButton(
          tooltip: 'Refresh batch status',
          onPressed: _isLoading ? null : _loadBatchStatus,
          icon: const Icon(Icons.refresh),
        ),
      ],
    );
  }

  Widget _resultBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return _StatusMessage(
        icon: Icons.error_outline,
        title: 'Unable to load batch status',
        message: _error!,
        actionLabel: 'Retry',
        onPressed: _loadBatchStatus,
      );
    }

    if (_loadedOrgId == null) {
      return const _StatusMessage(
        icon: Icons.inventory_2_outlined,
        title: 'Batch Status',
        message: 'Enter an Organization ID and tap Get to view all batches.',
      );
    }

    if (_batches.isEmpty) {
      return _StatusMessage(
        icon: Icons.inbox_outlined,
        title: 'No batches found',
        message: 'No batch data was returned for Organization $_loadedOrgId.',
        actionLabel: 'Refresh',
        onPressed: _loadBatchStatus,
      );
    }

    final visible = _visibleBatches;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Organization $_loadedOrgId',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Text(
              'Total: ${_summary.total}',
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _filterChip('all', 'All', _summary.total),
              _filterChip('1', 'Pending', _summary.pending),
              _filterChip('2', 'WIP', _summary.wip),
              _filterChip('3', 'Completed', _summary.completed),
              _filterChip('4', 'Closed', _summary.closed),
              _filterChip('-1', 'Cancelled', _summary.cancelled),
              _filterChip('other', 'Other', _summary.other),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search by batch no, ID or status',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
              onPressed: () {
                _searchController.clear();
                setState(() {});
              },
              icon: const Icon(Icons.close),
            ),
            isDense: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'Showing ${visible.length} of ${_batches.length} batches',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 5),
        Expanded(
          child: visible.isEmpty
              ? const Center(child: Text('No batches match your filter.'))
              : ListView.separated(
            keyboardDismissBehavior:
            ScrollViewKeyboardDismissBehavior.onDrag,
            itemCount: visible.length,
            separatorBuilder: (_, __) => const SizedBox(height: 6),
            itemBuilder: (context, index) => _batchTile(visible[index]),
          ),
        ),
      ],
    );
  }

  Widget _filterChip(String key, String label, int count) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        selected: _statusFilter == key,
        onSelected: (_) => setState(() => _statusFilter = key),
        label: Text('$label ($count)'),
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  Color _statusColor(int status, ColorScheme scheme) {
    switch (status) {
      case 1:
        return Colors.orange.shade800;
      case 2:
        return Colors.blue.shade700;
      case 3:
        return Colors.green.shade700;
      case 4:
        return Colors.teal.shade700;
      case -1:
        return scheme.error;
      default:
        return scheme.onSurfaceVariant;
    }
  }

  Widget _batchTile(_BatchRecord batch) {
    final theme = Theme.of(context);
    final color = _statusColor(batch.statusCode, theme.colorScheme);

    return Material(
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: theme.dividerColor),
        borderRadius: BorderRadius.circular(10),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => _showDetails(batch),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      batch.batchNo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'ID: ${batch.batchId}  •  '
                          'Start: ${_shortDate(batch.actualStartDate.isNotEmpty ? batch.actualStartDate : batch.planStartDate)}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  batch.statusName,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 3),
              const Icon(Icons.chevron_right, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  String _shortDate(String value) {
    if (value.isEmpty) return '-';
    return value.length >= 10 ? value.substring(0, 10) : value;
  }

  void _showDetails(_BatchRecord batch) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Batch ${batch.batchNo}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                _detailRow('Batch ID', batch.batchId),
                _detailRow('Organization ID', batch.organizationId),
                _detailRow('Batch Status',
                    '${batch.statusName} (${batch.statusCode})'),
                _detailRow('Batch Type', batch.batchType),
                _detailRow('Delete Mark', batch.deleteMark),
                _detailRow('Terminated Ind.', batch.terminatedInd),
                const Divider(height: 24),
                _detailRow('Plan Start', batch.planStartDate),
                _detailRow('Actual Start', batch.actualStartDate),
                _detailRow('Plan Complete', batch.planCompleteDate),
                _detailRow('Actual Complete', batch.actualCompleteDate),
                _detailRow('Batch Close', batch.batchCloseDate),
                _detailRow('Created', batch.creationDate),
                _detailRow('Last Updated', batch.lastUpdateDate),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: SelectableText(value.isEmpty ? '-' : value)),
        ],
      ),
    );
  }
}

class _BatchRecord {
  const _BatchRecord({
    required this.batchId,
    required this.batchNo,
    required this.organizationId,
    required this.statusCode,
    required this.statusName,
    required this.batchType,
    required this.deleteMark,
    required this.terminatedInd,
    required this.planStartDate,
    required this.actualStartDate,
    required this.planCompleteDate,
    required this.actualCompleteDate,
    required this.batchCloseDate,
    required this.creationDate,
    required this.lastUpdateDate,
  });

  final String batchId;
  final String batchNo;
  final String organizationId;
  final int statusCode;
  final String statusName;
  final String batchType;
  final String deleteMark;
  final String terminatedInd;
  final String planStartDate;
  final String actualStartDate;
  final String planCompleteDate;
  final String actualCompleteDate;
  final String batchCloseDate;
  final String creationDate;
  final String lastUpdateDate;

  static String _field(Map<String, dynamic> json, String key) =>
      json[key]?.toString() ?? '';

  factory _BatchRecord.fromJson(Map<String, dynamic> json) {
    final code = int.tryParse(_field(json, 'batch_status')) ?? 0;
    const fallbackNames = <int, String>{
      -3: 'Converted FPO',
      -1: 'Cancelled',
      1: 'Pending',
      2: 'WIP',
      3: 'Completed',
      4: 'Closed',
    };
    return _BatchRecord(
      batchId: _field(json, 'batch_id'),
      batchNo: _field(json, 'batch_no'),
      organizationId: _field(json, 'organization_id'),
      statusCode: code,
      statusName: _field(json, 'status_name').isNotEmpty
          ? _field(json, 'status_name')
          : (fallbackNames[code] ?? 'Unknown'),
      batchType: _field(json, 'batch_type'),
      deleteMark: _field(json, 'delete_mark'),
      terminatedInd: _field(json, 'terminated_ind'),
      planStartDate: _field(json, 'plan_start_date'),
      actualStartDate: _field(json, 'actual_start_date'),
      planCompleteDate: _field(json, 'plan_cmplt_date'),
      actualCompleteDate: _field(json, 'actual_cmplt_date'),
      batchCloseDate: _field(json, 'batch_close_date'),
      creationDate: _field(json, 'creation_date'),
      lastUpdateDate: _field(json, 'last_update_date'),
    );
  }
}

class _BatchSummary {
  const _BatchSummary({
    this.total = 0,
    this.pending = 0,
    this.wip = 0,
    this.completed = 0,
    this.closed = 0,
    this.cancelled = 0,
    this.other = 0,
  });

  final int total;
  final int pending;
  final int wip;
  final int completed;
  final int closed;
  final int cancelled;
  final int other;

  static int _value(Map<String, dynamic> json, String field) =>
      int.tryParse('${json[field] ?? 0}') ?? 0;

  factory _BatchSummary.fromJson(Map<String, dynamic> json, int total) {
    return _BatchSummary(
      total: total,
      pending: _value(json, 'pending'),
      wip: _value(json, 'wip'),
      completed: _value(json, 'completed'),
      closed: _value(json, 'closed'),
      cancelled: _value(json, 'cancelled'),
      other: _value(json, 'other'),
    );
  }

  factory _BatchSummary.fromBatches(List<_BatchRecord> batches) {
    int count(int status) =>
        batches.where((batch) => batch.statusCode == status).length;
    return _BatchSummary(
      total: batches.length,
      pending: count(1),
      wip: count(2),
      completed: count(3),
      closed: count(4),
      cancelled: count(-1),
      other: batches
          .where((batch) =>
      !<int>{1, 2, 3, 4, -1}.contains(batch.statusCode))
          .length,
    );
  }
}

class _StatusMessage extends StatelessWidget {
  const _StatusMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onPressed,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 52, color: theme.colorScheme.outline),
              const SizedBox(height: 12),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center),
              if (actionLabel != null && onPressed != null) ...[
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: onPressed,
                  icon: const Icon(Icons.refresh),
                  label: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
