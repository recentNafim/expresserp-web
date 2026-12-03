



import 'package:pran_rfl_erp/common_widgets/picked_image_preview.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class TapImagePicker extends StatelessWidget {
  const TapImagePicker({
    required this.file,
    required this.onTap,
    this.width = 90,
    this.height = 56,
  });

  final XFile? file;
  final VoidCallback onTap;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.black.withOpacity(0.04),
          border: Border.all(color: Colors.black.withOpacity(0.06)),
        ),
        child: file == null
            ? const Center(
          child: Icon(
            Icons.add_a_photo_outlined,
            size: 40,
            color: Colors.black,
          ),
        )
            : ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: PickedImagePreview(path: file!.path,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}