import 'package:permission_handler/permission_handler.dart';

Future<PermissionStatus> requestStoragePerm({required bool openSetting}) async {
  // var statuses = await [Permission.storage].request();
  var statuses = await [
    Permission.photos,
    Permission.videos,
    Permission.audio,
    Permission.manageExternalStorage
  ].request();

  if (openSetting && statuses[Permission.storage] != PermissionStatus.granted) {
    openAppSettings();
  }

  return statuses[Permission.manageExternalStorage]!;
}

Future<PermissionStatus> requestLocationPerm(
    {required bool openSetting}) async {
  var statuses = await [Permission.location].request();

  if (openSetting &&
      statuses[Permission.location] != PermissionStatus.granted) {
    openAppSettings();
  }

  return statuses[Permission.location]!;
}

Future<PermissionStatus> requestCameraPerm({required bool openSetting}) async {
  var statuses = await [Permission.camera].request();

  if (openSetting && statuses[Permission.camera] != PermissionStatus.granted) {
    openAppSettings();
  }

  return statuses[Permission.camera]!;
}
