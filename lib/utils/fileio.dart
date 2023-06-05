import 'dart:io';

import 'package:images_picker/images_picker.dart';

Future<List<File>?> getImageGallery({int count = 1}) {
  return ImagesPicker.pick(count: count, pickType: PickType.image)
      .then((images) => images?.map((e) => File(e.path)).toList());
}

Future<List<File>?> getVideoGallery({int count = 1}) {
  return ImagesPicker.pick(count: count, pickType: PickType.video)
      .then((images) => images?.map((e) => File(e.path)).toList());
}

Future<List<File>?> getImageCamera() {
  return ImagesPicker.openCamera(pickType: PickType.image)
      .then((images) => images?.map((e) => File(e.path)).toList());
}

Future<List<File>?> getVideoCamera() {
  return ImagesPicker.openCamera(pickType: PickType.video)
      .then((images) => images?.map((e) => File(e.path)).toList());
}
