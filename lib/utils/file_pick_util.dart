import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

class FilePickerUtil {
  /// 通用文件选择器
  /// [allowedExtensions] 允许的扩展名
  /// [allowMultiple] 是否允许多选
  /// [maxCount] 多选时限制的最大数量
  /// [maxSizeInMB] 限制单个文件大小 (MB)
  static Future<List<String>> pickFiles(
      BuildContext context, {
        List<String>? allowedExtensions,
        bool allowMultiple = false,
        int maxCount = 1,
        double maxSizeInMB = 5.0,
      }) async {
    try {
      FilePickerResult? result = await FilePicker.pickFiles(
        type: (allowedExtensions != null && allowedExtensions.isNotEmpty)
            ? FileType.custom
            : FileType.any,
        allowedExtensions: allowedExtensions,
        allowMultiple: allowMultiple,
      );

      if (result == null || result.paths.isEmpty) {
        return [];
      }

      // 1. 数量限制截断
      List<String?> rawPaths = result.paths;
      if (allowMultiple && rawPaths.length > maxCount) {
        rawPaths = rawPaths.take(maxCount).toList();
      }

      List<String> validPaths = [];
      for (String? path in rawPaths) {
        if (path != null) {
          final file = File(path);
          final fileSizeInBytes = await file.length();
          if (fileSizeInBytes <= maxSizeInMB * 1024 * 1024) {
            validPaths.add(path);
          } else {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("${path.split('/').last}${L10n.of(context)!.fileTooLarge(maxSizeInMB)}")),
              );
            }
          }
        }
      }

      return validPaths;
    } catch (e) {
      debugPrint('FilePicker Error: $e');
      return [];
    }
  }
}