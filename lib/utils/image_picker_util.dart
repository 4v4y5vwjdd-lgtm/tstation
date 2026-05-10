import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_exif_rotation/flutter_exif_rotation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../../../../l10n/l10n.dart';
import '../../../../styles/color.dart';
import '../../../../utils/toast.dart';

class ImagePickerUtil {
  static final ImagePicker _picker = ImagePicker();

  static Future<List<File>?> pickImage(BuildContext context, {int capacity = 1}) async {
    return await showModalBottomSheet<List<File>>(
      context: context,
      builder: (BuildContext bottomSheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              _buildItem(context, L10n.of(context)!.camera, () async {
                final file = await _pickFromCamera(context);
                if (!context.mounted) return;
                Navigator.pop(context, file != null ? [file] : null);
              }),
              const Divider(height: 1),
              _buildItem(context, L10n.of(context)!.gallery, () async {
                final files = await _pickFromGallery(context, capacity);
                if (!context.mounted) return;
                Navigator.pop(context, files);
              }),
              Container(height: 8, color: Colors.white),
              _buildItem(context, L10n.of(context)!.cancel, () => Navigator.pop(context), color: AppColor.primary),
            ],
          ),
        );
      },
    );
  }

  static Future<File?> _pickFromCamera(BuildContext context) async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );
    if (photo == null) return null;
    if (!context.mounted) return null;
    return await _processSingleFile(context, photo);
  }

  static Future<List<File>?> _pickFromGallery(BuildContext context, int capacity) async {
    List<XFile> filesToProcess = [];
    if (capacity == 1) {
      final XFile? file = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1920, maxHeight: 1920, imageQuality: 85);
      if (file != null) filesToProcess.add(file);
    } else {
      final List<XFile> pickedFiles = await _picker.pickMultiImage(limit: capacity, maxWidth: 1920, maxHeight: 1920, imageQuality: 85);
      filesToProcess = pickedFiles.take(capacity).toList();
    }

    final List<Future<File?>> processingTasks = filesToProcess.map((file) {
      return _processSingleFile(context, file);
    }).toList();

    final List<File?> processedResults = await Future.wait(processingTasks);
    final List<File> result = processedResults.whereType<File>().toList();

    return result.isEmpty ? null : result;
  }

  /// 处理单个文件的逻辑提取
  static Future<File?> _processSingleFile(BuildContext context, XFile xFile) async {
    // 1. 检查文件大小
    final int fileSize = await xFile.length();
    if (fileSize > 5 * 1024 * 1024) {
      if (context.mounted) {
        AppToast.alert(L10n.of(context)!.fileTooLarge(5));
      }
      return null;
    }

    // 2. 图片旋转与处理
    return await _handleImageFile(xFile);
  }

  ///
  static Future<File?> _handleImageFile(XFile pickedFile) async {
    try {
      File image = await FlutterExifRotation.rotateAndSaveImage(path: pickedFile.path);
      Directory tempDir = await getTemporaryDirectory();
      String filename = '${DateTime.now().millisecondsSinceEpoch}_${path.basename(pickedFile.path)}';
      final finalImg = File('${tempDir.path}/$filename');
      await finalImg.writeAsBytes(await image.readAsBytes());

      if (image.path != pickedFile.path) {
        await image.delete();
      }
      return finalImg;
    } catch (e) {
      debugPrint('Image process error: $e');
      return null;
    }
  }

  static Widget _buildItem(BuildContext context, String text, VoidCallback onTap, {Color? color}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: color)),
      ),
    );
  }
}