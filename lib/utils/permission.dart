import 'package:permission_handler/permission_handler.dart';

Future<void> storagePermission() async {
  Map<Permission, PermissionStatus> statuses =
      await [Permission.storage].request();
}
