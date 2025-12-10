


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

class OpmC31Screen extends StatelessWidget {
  const OpmC31Screen({super.key, required this.fromName});
  static const String routeName = "OPM-C-31-SCREEN";
  static const String routePath = "/OPM-C-31-SCREEN";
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

class OpmC24ScreenBody extends StatefulWidget {
  const OpmC24ScreenBody({super.key, required this.fromName});
  final String fromName;

  @override
  State<OpmC24ScreenBody> createState() => _OpmC24ScreenBodyState();
}

/// ekhaner form er list item model
class SampleSearchInfo {
  final String organization;
  final String sampleNo;

  SampleSearchInfo({
    required this.organization,
    required this.sampleNo,
  });
}

class _OpmC24ScreenBodyState extends State<OpmC24ScreenBody> {
  late UserInfoModel loggedUser;
  MobileScannerController? controller = MobileScannerController();

  String? _selectedOrganization;
  String? _selectedStockType; // jodi pore dorkar hoy

  late TextEditingController _SampleNoController;
  late FocusNode _SampleNoFocusNode;

  final List<String> _organizationList = [
    'PRAN Factory',
    'RFL Factory',
    'Corporate Office',
    'Other Org',
  ];

  /// ekhane shob search entry rakhbo
  final List<SampleSearchInfo> _sampleList = [];

  bool get _isCreateButtonEnabled {
    if (_selectedOrganization == null) {
      return false;
    }

    // sample number must filled
    if (_SampleNoController.text.trim().isEmpty) {
      return false;
    }

    return true;
  }

  @override
  void initState() {
    super.initState();
    loggedUser = context.read<LoggedUserInfoCubit>().state.userInfoModel!;
    context.read<TestListBloc>().add(GetTestList());

    _SampleNoController = TextEditingController();
    _SampleNoFocusNode = FocusNode();

    _SampleNoController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    controller?.dispose();
    _SampleNoController.dispose();
    _SampleNoFocusNode.dispose();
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

            const SizedBox(height: 5),

            /// SAMPLE INFO FORM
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

                  CommonTextFieldWidget(
                    controller: _SampleNoController,
                    focusNode: _SampleNoFocusNode,
                    hintText: "Enter sample Number",
                  ),

                  const SizedBox(height: 12),

                  // 👉 search button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isCreateButtonEnabled
                          ? () {
                        final sample = SampleSearchInfo(
                          organization: _selectedOrganization!,
                          sampleNo: _SampleNoController.text.trim(),
                        );

                        setState(() {
                          _sampleList.add(sample);
                        });

                        // field clear
                        _SampleNoController.clear();
                      }
                          : null,

                      // 🔹 ALWAYS black text (enabled + disabled)
                      style: ButtonStyle(
                        foregroundColor:
                        MaterialStateProperty.resolveWith<Color>(
                              (states) {
                            // enabled or disabled — sob somoy black
                            return Colors.black;
                          },
                        ),
                      ),
                      child: Text(
                        'search',
                        style: TextStyle(
                          color: _isCreateButtonEnabled == true
                              ? Colors.white
                              : Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            /// FORM ER NICHE LIST
            Expanded(
              child: _sampleList.isEmpty
                  ? const SizedBox.shrink()
                  : ListView.separated(
                padding: const EdgeInsets.only(top: 4),
                itemCount: _sampleList.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final sample = _sampleList[index];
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
                          "${index + 1}. ${sample.organization}",
                          style: textTheme.bodyMedium!.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text("Sample No: ${sample.sampleNo}"),
                      ],
                    ),
                  );
                },
              ),
            ),

            // niche jodi abar TestList use korte chao,
            // ekta screen e duita Expanded rakhle layout error hote pare,
            // tai oi part ta comment korei rakhsi.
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
  void dispose() {
    addCommentController.dispose();
    addCommentFocusNode.dispose();
    super.dispose();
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
        dismissThresholds: const {
          DismissDirection.startToEnd: 0.8
        },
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
                      );
                    },
                  ),
                  TextButton(
                    child: const Text("OK"),
                    onPressed: () {
                      Navigator.pop(
                        context,
                        true,
                      );
                    },
                  ),
                ],
              );
            },
          ) ??
              false;
        },
        onDismissed: (direction) {
          // save logic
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
