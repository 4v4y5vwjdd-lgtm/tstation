import 'package:flutter/material.dart';

import 'package:image_picker/image_picker.dart';

import 'package:deal/utils/fileio.dart';

class ImageSourceDialog extends StatelessWidget {
  ///
  final Function(List<XFile?> startTimerCb) onSelected;

  ///
  final bool multipleImages;

  const ImageSourceDialog(
      {super.key, required this.onSelected, this.multipleImages = false});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("選擇圖片"),
      content: SingleChildScrollView(
        child: ListBody(
          children: [
            GestureDetector(
              child: Text("Gallery"),
              onTap: () async {
                onSelected(await getImageGallery(multipleImages));
              },
            ),
            const Padding(padding: EdgeInsets.all(8.0)),
            GestureDetector(
              child: Text("Camera"),
              onTap: () async {
                onSelected([await getImageCamera()]);
              },
            )
          ],
        ),
      ),
    );
  }
}
