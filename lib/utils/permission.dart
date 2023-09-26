import 'dart:io';

import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:permission_handler/permission_handler.dart';

const _allowedPerms = [
  PermissionStatus.granted,
  PermissionStatus.restricted,
  PermissionStatus.provisional,
  PermissionStatus.limited
];

final Logger _logger = GetIt.instance.get<Logger>();
final Logger _msgLogger = GetIt.instance.get<Logger>(instanceName: 'msgLogger');

Future<PermissionStatus> requestStoragePerm({required bool openSetting}) async {
  Map<Permission, PermissionStatus> statuses;

  if (Platform.isAndroid) {
    statuses = await [Permission.storage].request();

    if (_allowedPerms.contains(statuses[Permission.storage])) {
      return statuses[Permission.storage]!;
    }

    _msgLogger.d('Fail to request SDK v32 stroage permissions (<= Android 12),'
        'trying to request SDK v33 permissions (>= Android 13).');

    statuses = await [
      Permission.photos,
      Permission.videos,
      Permission.audio,
    ].request();

    if (!_allowedPerms.contains(statuses[Permission.photos])) {
      _logger.i('Fail to get storage permission (Android).');
      if (openSetting) openAppSettings();
    }
    return statuses[Permission.photos]!;
  } else if (Platform.isIOS) {
    statuses = await [Permission.storage].request();

    if (_allowedPerms.contains(statuses[Permission.storage])) {
      return statuses[Permission.storage]!;
    }
    statuses = await [
      Permission.photos,
      Permission.videos,
      Permission.audio,
    ].request();

    if (!_allowedPerms.contains(statuses[Permission.photos])) {
      _logger.i('Fail to get storage permission (iOS).');
      if (openSetting) openAppSettings();
    }
    return statuses[Permission.photos]!;
  } else {
    return _notSupportedPlatform();
  }
}

Future<PermissionStatus> requestLocationPerm({required bool openSetting}) async {
  if (!Platform.isAndroid && !Platform.isIOS) return _notSupportedPlatform();

  var statuses = await [Permission.location].request();

  if (!_allowedPerms.contains(statuses[Permission.location])) {
    _logger.i('Fail to get location permission.');
    if (openSetting) openAppSettings();
  }
  return statuses[Permission.location]!;
}

Future<PermissionStatus> requestCameraPerm({required bool openSetting}) async {
  if (!Platform.isAndroid && !Platform.isIOS) return _notSupportedPlatform();

  var statuses = await [Permission.camera].request();

  if (!_allowedPerms.contains(statuses[Permission.camera])) {
    _logger.i('Fail to get camera permission.');
    if (openSetting) openAppSettings();
  }
  return statuses[Permission.camera]!;
}

PermissionStatus _notSupportedPlatform() {
  _logger.i('Platform \'${Platform.operatingSystem}\' is not supported.');
  return PermissionStatus.denied;
}
