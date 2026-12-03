import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class PickedImagePreview extends StatelessWidget {
  const PickedImagePreview({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.fit,
  });
  final String path;
  final double? width;
  final double? height;
  final BoxFit? fit;

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return Image.network(path, width: width, height: height, fit: fit);
    }
    return Image.file(File(path), width: width, height: height, fit: fit);
  }
}
