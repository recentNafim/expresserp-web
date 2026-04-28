import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';

// class CommonTextFieldWidget extends StatelessWidget {
//   const CommonTextFieldWidget({
//     super.key,
//     this.focusNode,
//     this.controller,
//     this.keyboardType,
//     this.labelText,
//     this.inputFormatters,
//     this.style,
//     this.obscureText = false,
//     this.validator,
//     this.textAlign = TextAlign.start,
//     this.onChanged,
//     this.readOnly = false,
//     this.suffixIcon,
//     this.enabled,
//     this.textCapitalization = TextCapitalization.none,
//     this.hintText,
//     this.filled = true,
//     this.fillColor = Colors.white,
//     this.onTap,
//     this.expands = false,
//     this.maxLines = 1,
//   });
//   final FocusNode? focusNode;
//   final TextEditingController? controller;
//   final TextInputType? keyboardType;
//   final String? labelText;
//   final List<TextInputFormatter>? inputFormatters;
//   final TextStyle? style;
//   final bool obscureText;
//   final String? Function(String? value)? validator;
//   final TextAlign textAlign;
//   final bool readOnly;
//   final void Function()? onTap;
//   final void Function(String value)? onChanged;
//   final Widget? suffixIcon;
//   final bool? enabled;
//   final TextCapitalization textCapitalization;
//   final String? hintText;
//   final bool? filled;
//   final Color? fillColor;
//   final bool expands;
//   final int? maxLines;
//   @override
//   Widget build(BuildContext context) {
//     return TextFormField(
//       textCapitalization: textCapitalization,
//       expands: expands,
//       enabled: enabled,
//       readOnly: readOnly,
//       focusNode: focusNode,
//       controller: controller,
//       obscureText: obscureText,
//       autocorrect: false,
//       maxLines: maxLines,
//       minLines: 1,
//       textAlign: textAlign,
//       enableSuggestions: false,
//       keyboardType: keyboardType,
//       inputFormatters: inputFormatters,
//       style: style ?? textTheme.bodyMedium!.copyWith(color: appTheme.primary),
//       onTapOutside: (event) {
//         focusNode?.unfocus();
//       },
//       onTap: onTap,
//       decoration: InputDecoration(
//         isDense: true,
//         filled: filled,
//         fillColor: fillColor,
//         hintText: hintText,
//         labelText: labelText,
//         suffixIcon: suffixIcon,
//         floatingLabelStyle: textTheme.bodyMedium!.copyWith(
//           fontSize: 18,
//           fontWeight: FontWeight.bold,
//           color: Colors.black,
//         ),
//         contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
//       ).applyDefaults(Theme.of(context).inputDecorationTheme),
//       validator: validator,
//       onChanged: onChanged,
//     );
//   }
// }


class CommonTextFieldWidget extends StatefulWidget {
  const CommonTextFieldWidget({
    super.key,
    this.focusNode,
    this.controller,
    this.keyboardType,
    this.labelText,
    this.inputFormatters,
    this.style,
    this.obscureText = false,
    this.validator,
    this.textAlign = TextAlign.start,
    this.onChanged,
    this.readOnly = false,
    this.suffixIcon,
    this.enabled,
    this.textCapitalization = TextCapitalization.none,
    this.hintText,
    this.filled = true,
    this.fillColor = Colors.white,
    this.onTap,
    this.expands = false,
    this.maxLines = 1,
  });

  final FocusNode? focusNode;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final String? labelText;
  final List<TextInputFormatter>? inputFormatters;
  final TextStyle? style;
  final bool obscureText;
  final String? Function(String? value)? validator;
  final TextAlign textAlign;
  final bool readOnly;
  final void Function()? onTap;
  final void Function(String value)? onChanged;
  final Widget? suffixIcon;
  final bool? enabled;
  final TextCapitalization textCapitalization;
  final String? hintText;
  final bool? filled;
  final Color? fillColor;
  final bool expands;
  final int? maxLines;

  @override
  State<CommonTextFieldWidget> createState() => _CommonTextFieldWidgetState();
}

class _CommonTextFieldWidgetState extends State<CommonTextFieldWidget> {
  late bool _hidePassword;

  @override
  void initState() {
    super.initState();
    _hidePassword = widget.obscureText;
  }

  @override
  void didUpdateWidget(covariant CommonTextFieldWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.obscureText != widget.obscureText) {
      _hidePassword = widget.obscureText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget? finalSuffixIcon = widget.obscureText
        ? IconButton(
      icon: Icon(
        _hidePassword ? Icons.visibility_off : Icons.visibility,
        color: Colors.grey,
      ),
      onPressed: () {
        setState(() {
          _hidePassword = !_hidePassword;
        });
      },
    )
        : widget.suffixIcon;

    return TextFormField(
      textCapitalization: widget.textCapitalization,
      expands: widget.expands,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      focusNode: widget.focusNode,
      controller: widget.controller,
      obscureText: widget.obscureText ? _hidePassword : false,
      autocorrect: false,
      maxLines: widget.expands ? null : widget.maxLines,
      minLines: widget.expands ? null : 1,
      textAlign: widget.textAlign,
      enableSuggestions: false,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      style: widget.style ?? textTheme.bodyMedium!.copyWith(color: appTheme.primary),
      onTapOutside: (event) {
        widget.focusNode?.unfocus();
      },
      onTap: widget.onTap,
      decoration: InputDecoration(
        isDense: true,
        filled: widget.filled,
        fillColor: widget.fillColor,
        hintText: widget.hintText,
        labelText: widget.labelText,
        suffixIcon: finalSuffixIcon,
        floatingLabelStyle: textTheme.bodyMedium!.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      ).applyDefaults(Theme.of(context).inputDecorationTheme),
      validator: widget.validator,
      onChanged: widget.onChanged,
    );
  }
}