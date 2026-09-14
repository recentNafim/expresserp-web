import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:pran_rfl_erp/app_data/models/user_info_model.dart';
import 'package:pran_rfl_erp/common_widgets/common_app_bar_widget.dart';
import 'package:pran_rfl_erp/global_blocs/cubit/logged_user_info_cubit.dart';

class OpmC48Screen extends StatelessWidget {
  const OpmC48Screen({
    super.key,
    required this.fromName,
  });

  static const String routeName = "OPM-C-48-SCREEN";
  static const String routePath = "/OPM-C-48-SCREEN";

  final String fromName;

  @override
  Widget build(BuildContext context) {
    return _OpmC48Body(
      fromName: fromName,
    );
  }
}

class _OpmC48Body extends StatefulWidget {
  const _OpmC48Body({
    required this.fromName,
  });

  final String fromName;

  @override
  State<_OpmC48Body> createState() => _OpmC48BodyState();
}

class _OpmC48BodyState extends State<_OpmC48Body> {
  late UserInfoModel loggedUser;

  // ============================================================
  // EXCEL UPLOAD API
  // ============================================================
  //
  // এখানে তোমার actual API বসাবে।
  //
  // Example:
  // static const String _excelUploadUrl =
  //     "http://e502.sihirbox.com:8072/ords/rpro/your-endpoint";
  //
  // ============================================================

  static const String _excelUploadUrl = "";

  // ============================================================
  // CONTROLLERS
  // ============================================================

  final TextEditingController jobOrderNoController =
  TextEditingController();

  final TextEditingController buyerNameController =
  TextEditingController();

  final TextEditingController customerCodeController =
  TextEditingController();

  final TextEditingController jobDescriptionController =
  TextEditingController();

  final TextEditingController shortNameController =
  TextEditingController();

  final TextEditingController customerNameController =
  TextEditingController();

  final TextEditingController itemUomController =
  TextEditingController();

  final TextEditingController orderQtyController =
  TextEditingController();

  // ============================================================
  // SELECTED VALUES
  // ============================================================

  String? selectedOuCode;
  String? selectedOrgCode;
  String? selectedItemCode;
  String? selectedType;

  String? selectedUploadOu;

  // ============================================================
  // EXCEL FILE
  // ============================================================

  Uint8List? selectedExcelBytes;
  String? selectedExcelFileName;

  bool isUploadingExcel = false;

  // ============================================================
  // DUMMY DROPDOWN DATA
  // পরে API data বসাবে
  // ============================================================

  final List<String> ouCodeList = [
    "OU-01",
    "OU-02",
    "OU-03",
    "OU-04",
  ];

  final List<String> orgCodeList = [
    "ORG-01",
    "ORG-02",
    "ORG-03",
    "ORG-04",
  ];

  final List<String> itemCodeList = [
    "ITEM-001",
    "ITEM-002",
    "ITEM-003",
    "ITEM-004",
  ];

  final List<String> typeList = [
    "Regular",
    "Sample",
    "Export",
    "Local",
  ];

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    loggedUser =
    context.read<LoggedUserInfoCubit>().state.userInfoModel!;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Initial API call থাকলে এখানে দেবে।
    });
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    jobOrderNoController.dispose();
    buyerNameController.dispose();
    customerCodeController.dispose();

    jobDescriptionController.dispose();
    shortNameController.dispose();
    customerNameController.dispose();

    itemUomController.dispose();
    orderQtyController.dispose();

    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CommonAppBar(
        appBartitle: "opn48${widget.fromName}",
      ),
      body: SafeArea(
        child: Container(
          color: const Color(0xFFF8F9F9),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // =================================================
                // TITLE
                // =================================================

                const Padding(
                  padding: EdgeInsets.only(
                    left: 2,
                    bottom: 6,
                  ),
                  child: Text(
                    "Production Demand Entry",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,

                    ),
                  ),
                ),

                // =================================================
                // MAIN FORM
                // =================================================

                _buildMainForm(),

                const SizedBox(height: 8),

                // =================================================
                // EXCEL UPLOAD SECTION
                // =================================================

                _buildExcelUploadSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // MAIN FORM
  // ============================================================

  Widget _buildMainForm() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        18,
        18,
        18,
        14,
      ),
      decoration: BoxDecoration(

        borderRadius: BorderRadius.circular(6),
      ),
      child: LayoutBuilder(
        builder: (
            BuildContext context,
            BoxConstraints constraints,
            ) {
          final bool desktop = constraints.maxWidth >= 850;

          if (desktop) {
            return Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildLeftForm(),
                    ),

                    const SizedBox(width: 70),

                    Expanded(
                      child: _buildRightForm(),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                _buildMainButtons(),
              ],
            );
          }

          return Column(
            children: [
              _buildLeftForm(),

              const SizedBox(height: 12),

              _buildRightForm(),

              const SizedBox(height: 18),

              _buildMainButtons(),
            ],
          );
        },
      ),
    );
  }

  // ============================================================
  // LEFT FORM
  // ============================================================

  Widget _buildLeftForm() {
    return Column(
      children: [
        // OU CODE
        _buildFormRow(
          label: "Ou Code",
          child: _buildDropdown(
            value: selectedOuCode,
            items: ouCodeList,
            hint: "",
            onChanged: (String? value) {
              setState(() {
                selectedOuCode = value;
              });

              debugPrint(
                "Selected OU Code: $value",
              );
            },
          ),
        ),

        // JOB ORDER NO
        _buildFormRow(
          label: "Job Order No",
          child: _buildTextField(
            controller: jobOrderNoController,
          ),
        ),

        // BUYER NAME
        _buildFormRow(
          label: "Buyer Name",
          child: _buildTextField(
            controller: buyerNameController,
          ),
        ),

        // CUSTOMER CODE
        _buildFormRow(
          label: "Customer Code",
          child: _buildTextField(
            controller: customerCodeController,
          ),
        ),

        // ITEM CODE
        _buildFormRow(
          label: "Item Code",
          child: _buildDropdown(
            value: selectedItemCode,
            items: itemCodeList,
            hint: "",
            onChanged: (String? value) {
              setState(() {
                selectedItemCode = value;
              });

              debugPrint(
                "Selected Item Code: $value",
              );
            },
          ),
        ),

        // TYPE
        _buildFormRow(
          label: "Type",
          child: _buildDropdown(
            value: selectedType,
            items: typeList,
            hint: "",
            onChanged: (String? value) {
              setState(() {
                selectedType = value;
              });

              debugPrint(
                "Selected Type: $value",
              );
            },
          ),
        ),
      ],
    );
  }

  // ============================================================
  // RIGHT FORM
  // ============================================================

  Widget _buildRightForm() {
    return Column(
      children: [
        // ORG CODE
        _buildFormRow(
          label: "Org Code",
          child: _buildDropdown(
            value: selectedOrgCode,
            items: orgCodeList,
            hint: "",
            onChanged: (String? value) {
              setState(() {
                selectedOrgCode = value;
              });

              debugPrint(
                "Selected Org Code: $value",
              );
            },
          ),
        ),

        // JOB DESCRIPTION
        _buildFormRow(
          label: "Job Description",
          child: _buildTextField(
            controller: jobDescriptionController,
          ),
        ),

        // SHORT NAME
        _buildFormRow(
          label: "Short Name",
          child: _buildTextField(
            controller: shortNameController,
          ),
        ),

        // CUSTOMER NAME
        _buildFormRow(
          label: "Customer Name",
          child: _buildTextField(
            controller: customerNameController,
          ),
        ),

        // ITEM UOM
        _buildFormRow(
          label: "Item Uom",
          child: _buildTextField(
            controller: itemUomController,
          ),
        ),

        // ORDER QTY
        _buildFormRow(
          label: "Order Qty",
          child: _buildTextField(
            controller: orderQtyController,
            keyboardType:
            const TextInputType.numberWithOptions(
              decimal: true,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // FORM ROW
  // ============================================================

  Widget _buildFormRow({
    required String label,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 10,
      ),
      child: LayoutBuilder(
        builder: (
            BuildContext context,
            BoxConstraints constraints,
            ) {
          if (constraints.maxWidth < 450) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    bottom: 5,
                  ),
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                child,
              ],
            );
          }

          return Row(
            children: [
              SizedBox(
                width: 145,
                child: Text(
                  label,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: child,
              ),
            ],
          );
        },
      ),
    );
  }

  // ============================================================
  // TEXT FIELD
  // ============================================================

  Widget _buildTextField({
    required TextEditingController controller,
    TextInputType? keyboardType,
    bool readOnly = false,
    String? hint,
  }) {
    return SizedBox(
      height: 38,
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        readOnly: readOnly,
        style: const TextStyle(
          fontSize: 13,
          color: Colors.black87,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            fontSize: 13,
            color: Colors.grey,
          ),
          filled: true,
          fillColor: const Color(0xFFF8F8F8),
          isDense: true,
          contentPadding:
          const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(7),
            borderSide: const BorderSide(
              color: Color(0xFFD7D7D7),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(7),
            borderSide: const BorderSide(
              color: Color(0xFFD7D7D7),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(7),
            borderSide: const BorderSide(
              color: Colors.blue,
              width: 1,
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // DROPDOWN
  // ============================================================

  Widget _buildDropdown({
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    String hint = "--Select--",
  }) {
    return SizedBox(
      height: 38,
      child: DropdownButtonFormField<String>(
        value: value,
        isExpanded: true,
        icon: const Icon(
          Icons.keyboard_arrow_down,
          size: 20,
          color: Colors.black54,
        ),
        hint: Text(
          hint,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.black87,
          ),
        ),
        style: const TextStyle(
          fontSize: 13,
          color: Colors.black87,
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: const Color(0xFFF8F8F8),
          isDense: true,
          contentPadding:
          const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(7),
            borderSide: const BorderSide(
              color: Color(0xFFD7D7D7),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(7),
            borderSide: const BorderSide(
              color: Color(0xFFD7D7D7),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(7),
            borderSide: const BorderSide(
              color: Colors.blue,
            ),
          ),
        ),
        items: items.map(
              (String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                ),
              ),
            );
          },
        ).toList(),
        onChanged: onChanged,
      ),
    );
  }

  // ============================================================
  // MAIN BUTTONS
  // ============================================================

  Widget _buildMainButtons() {
    return Row(
      children: [
        // CANCEL
        ElevatedButton(
          onPressed: _clearForm,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black87,
            elevation: 1,
            minimumSize: const Size(
              80,
              40,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(7),
            ),
          ),
          child: const Text(
            "Cancel",
            style: TextStyle(
              fontSize: 13,
            ),
          ),
        ),

        const Spacer(),

        // CREATE
        ElevatedButton.icon(
          onPressed: _createDemand,
          style: ElevatedButton.styleFrom(
            backgroundColor:
            const Color(0xFFA3D1FF),
            foregroundColor: Colors.black87,
            elevation: 1,
            minimumSize: const Size(
              100,
              40,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(7),
            ),
          ),
          icon: const Icon(
            Icons.add,
            size: 20,
          ),
          label: const Text(
            "Create",
            style: TextStyle(
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // EXCEL UPLOAD SECTION
  // ============================================================

  Widget _buildExcelUploadSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: const Color(0xFFDDDDDD),
        ),
      ),
      child: LayoutBuilder(
        builder: (
            BuildContext context,
            BoxConstraints constraints,
            ) {
          final bool desktop =
              constraints.maxWidth >= 800;

          // MOBILE
          if (!desktop) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildUploadOu(),

                const SizedBox(height: 12),

                _buildFileChooser(),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: _uploadButton(),
                ),

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  child: _downloadButton(),
                ),
              ],
            );
          }

          // DESKTOP
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                width: 320,
                child: _buildUploadOu(),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: _buildFileChooser(),
              ),

              const SizedBox(width: 16),

              _uploadButton(),

              const SizedBox(width: 16),

              _downloadButton(),
            ],
          );
        },
      ),
    );
  }

  // ============================================================
  // UPLOAD OU
  // ============================================================

  Widget _buildUploadOu() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(
            left: 4,
          ),
          child: Text(
            "Ou",
            style: TextStyle(
              fontSize: 12,
              color: Colors.black87,
            ),
          ),
        ),

        const SizedBox(height: 4),

        _buildDropdown(
          value: selectedUploadOu,
          items: ouCodeList,
          hint: "--Select--",
          onChanged: (String? value) {
            setState(() {
              selectedUploadOu = value;
            });

            debugPrint(
              "Upload OU: $value",
            );
          },
        ),
      ],
    );
  }

  // ============================================================
  // FILE CHOOSER
  // ============================================================

  Widget _buildFileChooser() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Upload",
          style: TextStyle(
            fontSize: 12,
            color: Colors.black87,
          ),
        ),

        const SizedBox(height: 4),

        InkWell(
          onTap: isUploadingExcel
              ? null
              : _chooseFile,
          borderRadius: BorderRadius.circular(4),
          child: Container(
            width: double.infinity,
            height: 42,
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFACD7FA),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: selectedExcelBytes != null
                    ? Colors.green
                    : Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selectedExcelBytes == null
                      ? Icons.folder_open_outlined
                      : Icons.description_outlined,
                  size: 20,
                  color: selectedExcelBytes == null
                      ? Colors.black54
                      : Colors.green.shade800,
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    selectedExcelFileName ??
                        "Choose Excel File",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: selectedExcelBytes != null
                          ? Colors.green.shade900
                          : Colors.black87,
                      fontWeight:
                      selectedExcelBytes != null
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ),

                if (selectedExcelBytes != null)
                  InkWell(
                    onTap: isUploadingExcel
                        ? null
                        : _removeSelectedFile,
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(
                        Icons.close,
                        size: 19,
                        color: Colors.red,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),

        if (selectedExcelBytes != null) ...[
          const SizedBox(height: 4),
          const Text(
            "Excel file ready to upload",
            style: TextStyle(
              fontSize: 11,
              color: Colors.green,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }

  // ============================================================
  // UPLOAD BUTTON
  // ============================================================

  Widget _uploadButton() {
    return ElevatedButton.icon(
      onPressed: isUploadingExcel
          ? null
          : _uploadExcel,
      style: ElevatedButton.styleFrom(
        backgroundColor:
        const Color(0xFF168415),
        foregroundColor: Colors.white,
        disabledBackgroundColor:
        Colors.grey.shade400,
        disabledForegroundColor:
        Colors.white,
        elevation: 1,
        minimumSize: const Size(
          110,
          42,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      icon: isUploadingExcel
          ? const SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: Colors.white,
        ),
      )
          : const Icon(
        Icons.upload_outlined,
        size: 20,
      ),
      label: Text(
        isUploadingExcel
            ? "Uploading..."
            : "Upload",
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ============================================================
  // DOWNLOAD BUTTON
  // ============================================================

  Widget _downloadButton() {
    return ElevatedButton.icon(
      onPressed: isUploadingExcel
          ? null
          : _downloadExcelFormat,
      style: ElevatedButton.styleFrom(
        backgroundColor:
        const Color(0xFF079B18),
        foregroundColor: Colors.white,
        disabledBackgroundColor:
        Colors.grey.shade400,
        elevation: 1,
        minimumSize: const Size(
          180,
          42,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      icon: const Icon(
        Icons.download_outlined,
        size: 20,
      ),
      label: const Text(
        "Download Excel Format",
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ============================================================
  // CHOOSE EXCEL FILE
  // ============================================================

  Future<void> _chooseFile() async {
    try {
      final FilePickerResult? result =
      await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'xlsx',
          'xls',
        ],
        allowMultiple: false,

        // Web + Mobile + Desktop
        // সবখানে upload করার জন্য bytes নিচ্ছি
        withData: true,
      );

      if (result == null) {
        // User picker cancel করেছে
        return;
      }

      if (result.files.isEmpty) {
        _showMessage(
          "No file selected",
          isError: true,
        );
        return;
      }

      final PlatformFile file =
          result.files.single;

      final String extension =
          file.extension?.toLowerCase() ?? '';

      // ==========================================================
      // EXTENSION VALIDATION
      // ==========================================================

      if (extension != 'xlsx' &&
          extension != 'xls') {
        _showMessage(
          "Only .xlsx or .xls Excel file is allowed",
          isError: true,
        );
        return;
      }

      if (file.bytes == null) {
        _showMessage(
          "Could not read the selected Excel file",
          isError: true,
        );
        return;
      }

      // ==========================================================
      // OPTIONAL FILE SIZE VALIDATION
      // এখানে max 20 MB রাখা হয়েছে
      // ==========================================================

      const int maxFileSize =
          20 * 1024 * 1024;

      if (file.size > maxFileSize) {
        _showMessage(
          "Excel file size must be less than 20 MB",
          isError: true,
        );
        return;
      }

      if (!mounted) return;

      setState(() {
        selectedExcelBytes = file.bytes;
        selectedExcelFileName = file.name;
      });

      debugPrint(
        "========================================",
      );
      debugPrint(
        "EXCEL FILE SELECTED",
      );
      debugPrint(
        "FILE NAME  : ${file.name}",
      );
      debugPrint(
        "FILE SIZE  : ${file.size} bytes",
      );
      debugPrint(
        "EXTENSION  : ${file.extension}",
      );
      debugPrint(
        "========================================",
      );

      _showMessage(
        "Excel file selected successfully",
      );
    } catch (e, stackTrace) {
      debugPrint(
        "FILE PICKER ERROR: $e",
      );

      debugPrint(
        "STACK TRACE: $stackTrace",
      );

      _showMessage(
        "Excel file selection failed: $e",
        isError: true,
      );
    }
  }

  // ============================================================
  // REMOVE SELECTED EXCEL FILE
  // ============================================================

  void _removeSelectedFile() {
    setState(() {
      selectedExcelBytes = null;
      selectedExcelFileName = null;
    });
  }

  // ============================================================
  // UPLOAD EXCEL
  // ============================================================

  Future<void> _uploadExcel() async {
    // ==========================================================
    // VALIDATION
    // ==========================================================

    if (selectedUploadOu == null ||
        selectedUploadOu!.trim().isEmpty) {
      _showMessage(
        "Please select Ou",
        isError: true,
      );
      return;
    }

    if (selectedExcelBytes == null ||
        selectedExcelFileName == null ||
        selectedExcelFileName!.trim().isEmpty) {
      _showMessage(
        "Please choose an Excel file",
        isError: true,
      );
      return;
    }

    // API URL বসানো হয়েছে কি না
    if (_excelUploadUrl.trim().isEmpty) {
      _showMessage(
        "Please set Excel Upload API URL first",
        isError: true,
      );
      return;
    }

    setState(() {
      isUploadingExcel = true;
    });

    try {
      final Uri uri =
      Uri.parse(_excelUploadUrl);

      debugPrint(
        "==========================================",
      );
      debugPrint(
        "EXCEL UPLOAD STARTED",
      );
      debugPrint(
        "URL       : $uri",
      );
      debugPrint(
        "OU        : $selectedUploadOu",
      );
      debugPrint(
        "FILE NAME : $selectedExcelFileName",
      );
      debugPrint(
        "FILE SIZE : ${selectedExcelBytes!.length} bytes",
      );
      debugPrint(
        "==========================================",
      );

      // ========================================================
      // MULTIPART REQUEST
      // ========================================================

      final http.MultipartRequest request =
      http.MultipartRequest(
        'POST',
        uri,
      );

      // ========================================================
      // TEXT PARAMETER
      //
      // তোমার API যদি "ou" না নিয়ে "p_ou",
      // "ou_code" ইত্যাদি নেয় তাহলে এখানে change করবে।
      // ========================================================

      request.fields.addAll({
        "ou": selectedUploadOu!,
      });

      // ========================================================
      // EXCEL FILE PARAMETER
      //
      // তোমার API যদি file parameter এর নাম:
      //
      // file
      // excel_file
      // p_file
      // upload_file
      //
      // অন্য কিছু হয়, তাহলে নিচের 'file' change করবে।
      // ========================================================

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          selectedExcelBytes!,
          filename: selectedExcelFileName!,
        ),
      );

      // ========================================================
      // HEADERS
      // Authorization প্রয়োজন হলে এখানে add করবে।
      // ========================================================

      request.headers.addAll({
        "Accept": "application/json",
      });

      /*
      request.headers.addAll({
        "Authorization": "Bearer YOUR_TOKEN",
      });
      */

      // ========================================================
      // SEND REQUEST
      // ========================================================

      final http.StreamedResponse
      streamedResponse =
      await request.send();

      final String responseBody =
      await streamedResponse
          .stream
          .bytesToString();

      debugPrint(
        "==========================================",
      );
      debugPrint(
        "EXCEL UPLOAD RESPONSE",
      );
      debugPrint(
        "STATUS CODE : ${streamedResponse.statusCode}",
      );
      debugPrint(
        "RESPONSE    : $responseBody",
      );
      debugPrint(
        "==========================================",
      );

      // ========================================================
      // SUCCESS RESPONSE
      // ========================================================

      if (streamedResponse.statusCode >= 200 &&
          streamedResponse.statusCode < 300) {
        String successMessage =
            "Excel uploaded successfully";

        try {
          final dynamic decoded =
          jsonDecode(responseBody);

          if (decoded is Map) {
            if (decoded["message"] != null) {
              successMessage =
                  decoded["message"].toString();
            }
          }
        } catch (_) {
          // response JSON না হলেও upload success।
        }

        if (!mounted) return;

        setState(() {
          selectedExcelBytes = null;
          selectedExcelFileName = null;
        });

        _showMessage(
          successMessage,
        );
      } else {
        // ======================================================
        // ERROR RESPONSE
        // ======================================================

        String errorMessage =
            "Excel upload failed";

        try {
          final dynamic decoded =
          jsonDecode(responseBody);

          if (decoded is Map) {
            if (decoded["message"] != null) {
              errorMessage =
                  decoded["message"].toString();
            } else if (decoded["error"] != null) {
              errorMessage =
                  decoded["error"].toString();
            }
          }
        } catch (_) {
          if (responseBody.trim().isNotEmpty) {
            errorMessage = responseBody;
          }
        }

        _showMessage(
          errorMessage,
          isError: true,
        );
      }
    } catch (e, stackTrace) {
      debugPrint(
        "==========================================",
      );
      debugPrint(
        "EXCEL UPLOAD EXCEPTION",
      );
      debugPrint(
        "ERROR: $e",
      );
      debugPrint(
        "STACK: $stackTrace",
      );
      debugPrint(
        "==========================================",
      );

      _showMessage(
        "Excel upload failed: $e",
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          isUploadingExcel = false;
        });
      }
    }
  }

  // ============================================================
  // CLEAR MAIN FORM
  // ============================================================

  void _clearForm() {
    jobOrderNoController.clear();
    buyerNameController.clear();
    customerCodeController.clear();

    jobDescriptionController.clear();
    shortNameController.clear();
    customerNameController.clear();

    itemUomController.clear();
    orderQtyController.clear();

    setState(() {
      selectedOuCode = null;
      selectedOrgCode = null;
      selectedItemCode = null;
      selectedType = null;
    });
  }

  // ============================================================
  // CREATE DEMAND
  // ============================================================

  void _createDemand() {
    if (selectedOuCode == null) {
      _showMessage(
        "Please select Ou Code",
        isError: true,
      );
      return;
    }

    if (selectedOrgCode == null) {
      _showMessage(
        "Please select Org Code",
        isError: true,
      );
      return;
    }

    if (jobOrderNoController.text
        .trim()
        .isEmpty) {
      _showMessage(
        "Please enter Job Order No",
        isError: true,
      );
      return;
    }

    if (selectedItemCode == null) {
      _showMessage(
        "Please select Item Code",
        isError: true,
      );
      return;
    }

    if (orderQtyController.text
        .trim()
        .isEmpty) {
      _showMessage(
        "Please enter Order Qty",
        isError: true,
      );
      return;
    }

    final Map<String, dynamic> requestData = {
      "ou_code": selectedOuCode,
      "org_code": selectedOrgCode,
      "job_order_no":
      jobOrderNoController.text.trim(),
      "job_description":
      jobDescriptionController.text.trim(),
      "buyer_name":
      buyerNameController.text.trim(),
      "short_name":
      shortNameController.text.trim(),
      "customer_code":
      customerCodeController.text.trim(),
      "customer_name":
      customerNameController.text.trim(),
      "item_code": selectedItemCode,
      "item_uom":
      itemUomController.text.trim(),
      "type": selectedType,
      "order_qty":
      orderQtyController.text.trim(),
    };

    debugPrint(
      "==========================================",
    );

    debugPrint(
      "PRODUCTION DEMAND CREATE DATA",
    );

    debugPrint(
      jsonEncode(requestData),
    );

    debugPrint(
      "==========================================",
    );

    _showMessage(
      "Form data ready for Create API",
    );
  }

  // ============================================================
  // DOWNLOAD EXCEL FORMAT
  // ============================================================

  void _downloadExcelFormat() {
    debugPrint(
      "Download Excel Format",
    );

    _showMessage(
      "Excel format download API will be connected here",
    );
  }

  // ============================================================
  // MESSAGE
  // ============================================================

  void _showMessage(
      String message, {
        bool isError = false,
      }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .hideCurrentSnackBar();

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(
          message,
        ),
        backgroundColor:
        isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}