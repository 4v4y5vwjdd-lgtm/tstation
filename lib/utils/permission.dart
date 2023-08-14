import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

const _allowedPerms = [
  PermissionStatus.granted,
  PermissionStatus.restricted,
  PermissionStatus.provisional,
  PermissionStatus.limited
];

Future<PermissionStatus> requestStoragePerm({required bool openSetting}) async {
  if (Platform.isAndroid) {
    var statuses = await [Permission.storage].request();

    if (!_allowedPerms.contains(statuses[Permission.storage])) {
      statuses = await [
        Permission.photos,
        Permission.videos,
        Permission.audio,
        // Permission.manageExternalStorage
      ].request();

      if (openSetting && !_allowedPerms.contains(statuses[Permission.photos])) {
        openAppSettings();
      }

      return statuses[Permission.photos]!;
    }
    return statuses[Permission.storage]!;
  } else {
    var statuses = await [Permission.storage].request();

    if (openSetting &&
        statuses[Permission.storage] != PermissionStatus.granted) {
      openAppSettings();
    }

    return statuses[Permission.storage]!;
  }
}

Future<PermissionStatus> requestLocationPerm(
    {required bool openSetting}) async {
  var statuses = await [Permission.location].request();

  if (openSetting && !_allowedPerms.contains(statuses[Permission.location])) {
    openAppSettings();
  }

  return statuses[Permission.location]!;
}

Future<PermissionStatus> requestCameraPerm({required bool openSetting}) async {
  var statuses = await [Permission.camera].request();

  if (openSetting && !_allowedPerms.contains(statuses[Permission.camera])) {
    openAppSettings();
  }

  return statuses[Permission.camera]!;
}
