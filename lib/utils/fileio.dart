import 'package:image_picker/image_picker.dart';

Future<List<XFile?>> getImageGallery(bool multiple) async {
  if (multiple) {
    return await ImagePicker().pickMultiImage();
  } else {
    return [await ImagePicker().pickImage(source: ImageSource.gallery)];
  }
}

Future<XFile?> getVideoGallery() async {
  return await ImagePicker().pickVideo(source: ImageSource.gallery);
}

Future<XFile?> getImageCamera() async {
  return await ImagePicker().pickImage(source: ImageSource.camera);
}

Future<XFile?> getVideoCamera() async {
  return await ImagePicker().pickVideo(source: ImageSource.camera);
}
