import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:requests/requests.dart';

import 'common.dart';

/*Future<File> networkImageToTempFile(String file, String fileName) async {
  final tempDir = await getTemporaryDirectory();
  final tempPath = '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch.toString()}$fileName';
  if (!File(tempPath).existsSync()) {
    File tempFile = await File(tempPath).create();
    Uint8List? bodyBytes = (await NetworkAssetBundle(Uri.parse(file)).load(file)).buffer.asUint8List();
    tempFile.writeAsBytesSync(bodyBytes);
    return tempFile;
  }
  return File(tempPath);
}*/
Future<File> networkImageToTempFile(
    String url,
    String fileName,
    ) async {
  final tempDir = await getTemporaryDirectory();
  final safeFileName = p.basename(fileName);
  final tempPath =
      '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}$safeFileName';

  final file = File(tempPath);

  if (!await file.exists()) {
    final response = await Requests.get(
      url,
      headers: getImageHeaders(),
    );
    if (response.statusCode != 200) {
      throw Exception(
          'Image download failed: ${response.statusCode}');
      /*final bytes = await rootBundle.load(
        'assets/images/icon_108x108.png',
      );

      await file.writeAsBytes(
        bytes.buffer.asUint8List(),
      );

      return file;*/
    }

    await file.writeAsBytes(response.bodyBytes);
  }

  return file;
}
Future<String> fileToBase64(File file) async {
  final bytes = await file.readAsBytes();
  return base64Encode(bytes);
}
