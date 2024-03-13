import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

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

Future<void> settingsJson() async {
  final directory = await getApplicationDocumentsDirectory();
  File file = File('${directory.path}/settings.json');
  file.writeAsString('{"id": "1"}');
}
