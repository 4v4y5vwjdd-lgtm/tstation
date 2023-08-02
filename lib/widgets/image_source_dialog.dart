import 'dart:io';

import 'package:flutter/material.dart';

import '../utils/fileio.dart';
import '../utils/permission.dart';

class ImageSourceDialog extends StatelessWidget {
  const ImageSourceDialog(
      {super.key, required this.onSelected, this.count = 1});

  final Function(Future<List<File>?> imageFiles) onSelected;

  /// Maximum number of images to select
  final int count;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('選擇圖片'),
      content: SingleChildScrollView(
        child: ListBody(
          children: [
            GestureDetector(
              child: const Text('Gallery'),
              onTap: () {
                onSelected(getImageGallery(count: count));
              },
            ),
            const Padding(padding: EdgeInsets.all(8.0)),
            GestureDetector(
              child: const Text('Camera'),
              onTap: () {
                onSelected(getImageCamera());
              },
            )
          ],
        ),
      ),
    );
  }
}
