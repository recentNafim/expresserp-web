


import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class ModuleWidget extends StatelessWidget {
  const ModuleWidget({
    super.key,
    required this.title,
    required this.icon,
    this.onTap,
  });
  final String title;
  final String icon;
  final void Function()? onTap;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Material(
        borderRadius: BorderRadius.circular(8),
        elevation: 15,
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: appTheme.primary.withOpacity(0.3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: appTheme.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Padding(
                //   padding: const EdgeInsets.all(8.0),
                //   child: Text(
                //     title,
                //     style: textTheme.bodyMedium!.copyWith(
                //       fontWeight: FontWeight.bold,
                //       color: appTheme.primary,
                //     ),
                //   ),
                // ),
                // const SizedBox(
                //   height: 5,
                // ),
                // Align(
                //   alignment: Alignment.centerRight,
                //   child: Image.asset(
                //     icon,
                //     height: 60,
                //   ),
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}