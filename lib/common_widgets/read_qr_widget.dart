import 'package:flutter/material.dart';
import 'package:pran_rfl_erp/core/theme/app_theme.dart';

class ReadQrWidget extends StatelessWidget {
  const ReadQrWidget({
    super.key,
    required this.qrType,
    required this.onPressed,
  });
  final String qrType;
  final void Function()? onPressed;
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: appTheme.primary,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(
                  20,
                ),
                bottomRight: Radius.circular(
                  20,
                ),
              ),
            ),
            child: Center(
              child: Text(
                qrType,
                style: textTheme.bodyMedium!.copyWith(
                  color: appTheme.white,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(
          width: 10,
        ),
        IconButton.filled(
          onPressed: onPressed,
          icon: Icon(
            Icons.qr_code_scanner_rounded,
            color: appTheme.white,
          ),
        ),
      ],
    );
  }
}



// import 'package:flutter/material.dart';
// import 'package:pran_rfl_erp/core/theme/app_theme.dart';
//
// class ReadQrWidget extends StatelessWidget {
//   const ReadQrWidget({
//     super.key,
//     required this.qrType,
//     required this.onPressed,
//     this.onFlashPressed,
//     this.isFlashOn = false,
//   });
//
//   final String qrType;
//   final void Function()? onPressed;
//
//   /// Flash button callback
//   final void Function()? onFlashPressed;
//
//   /// Flash icon status
//   final bool isFlashOn;
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         Expanded(
//           child: Container(
//             padding: const EdgeInsets.all(10),
//             decoration: BoxDecoration(
//               color: appTheme.primary,
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(20),
//                 bottomRight: Radius.circular(20),
//               ),
//             ),
//             child: Center(
//               child: Text(
//                 qrType,
//                 style: textTheme.bodyMedium!.copyWith(
//                   color: appTheme.white,
//                 ),
//               ),
//             ),
//           ),
//         ),
//
//         const SizedBox(width: 10),
//
//         /// Flash Button
//         if (onFlashPressed != null)
//           IconButton.filled(
//             onPressed: onFlashPressed,
//             icon: Icon(
//               isFlashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
//               color: appTheme.white,
//             ),
//           ),
//
//         if (onFlashPressed != null) const SizedBox(width: 8),
//
//         /// QR Scanner Button
//         IconButton.filled(
//           onPressed: onPressed,
//           icon: Icon(
//             Icons.qr_code_scanner_rounded,
//             color: appTheme.white,
//           ),
//         ),
//       ],
//     );
//   }
// }
