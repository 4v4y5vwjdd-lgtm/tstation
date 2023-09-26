import 'dart:io';

import 'package:flutter/services.dart';
// import 'package:images_picker/images_picker.dart';
import 'package:path_provider/path_provider.dart';

// Future<List<File>?> getImageGallery({int count = 1}) {
//   return ImagesPicker.pick(count: count, pickType: PickType.image)
//       .then((images) => images?.map((e) => File(e.path)).toList());
// }

// Future<List<File>?> getVideoGallery({int count = 1}) {
//   return ImagesPicker.pick(count: count, pickType: PickType.video)
//       .then((images) => images?.map((e) => File(e.path)).toList());
// }

// Future<List<File>?> getImageCamera() {
//   return ImagesPicker.openCamera(pickType: PickType.image).then((images) => images?.map((e) => File(e.path)).toList());
// }

// Future<List<File>?> getVideoCamera() {
//   return ImagesPicker.openCamera(pickType: PickType.video).then((images) => images?.map((e) => File(e.path)).toList());
// }

Future<File> networkImageToTempFile(String file, String fileName) async {
  final tempDir = await getTemporaryDirectory();
  final tempPath = '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch.toString()}$fileName';
  if (!File(tempPath).existsSync()) {
    File tempFile = await File(tempPath).create();
    Uint8List? bodyBytes = (await NetworkAssetBundle(Uri.parse(file)).load(file)).buffer.asUint8List();
    tempFile.writeAsBytesSync(bodyBytes);
    return tempFile;
  }
  return File(tempPath);
}
