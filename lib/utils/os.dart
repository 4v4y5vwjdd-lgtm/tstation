import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

Future<Map<String, dynamic>> checkOsVersion() async {
  if (Platform.isAndroid) {
    var androidInfo = await DeviceInfoPlugin().androidInfo;
    var release = androidInfo.version.release;
    return {'platform': 'Android', 'version': release};
  }
  if (Platform.isIOS) {
    var iosInfo = await DeviceInfoPlugin().iosInfo;
    var systemName = iosInfo.systemName;
    var version = iosInfo.systemVersion;
    return {'platform': systemName, 'version': version};
  }
  return {'Other': 'Unavailable'};
}
