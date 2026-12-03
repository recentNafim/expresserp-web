

import 'package:pran_rfl_erp/common_widgets/picked_image_preview.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class MultiImagePicker extends StatelessWidget {
  const MultiImagePicker({
    required this.files,
    required this.onAdd,
    required this.onRemoveAt,
    this.rowHeight = 56,
    this.thumbWidth = 80,
    this.thumbHeight = 56,
  });

  final List<XFile> files;
  final VoidCallback onAdd;
  final void Function(int) onRemoveAt;

  final double rowHeight;
  final double thumbWidth;
  final double thumbHeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: rowHeight,
      child: Row(
        children: [
          SizedBox(
            height: rowHeight,
            child: OutlinedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_photo_alternate, size: 18),
              label: const Text("Add Images"),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: files.isEmpty ? 1 : files.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                if (files.isEmpty) {
                  return Container(
                    width: thumbWidth,
                    height: thumbHeight,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.black.withOpacity(0.04),
                      border: Border.all(color: Colors.black.withOpacity(0.06)),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.image_outlined,
                              size: 26, color: Colors.black.withOpacity(0.35)),
                          const SizedBox(width: 6),
                          const Text("Max 6"),
                        ],
                      ),
                    ),
                  );
                }

                final f = files[i];
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: PickedImagePreview(path: f.path,
                        width: thumbWidth,
                        height: thumbHeight,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: InkWell(
                        onTap: () => onRemoveAt(i),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.55),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close,
                              size: 14, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}