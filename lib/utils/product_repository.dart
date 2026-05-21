import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:requests/requests.dart';

import '../config/definition.dart';
import '../models/idle/product_image_model.dart';
import '../services/api.dart';

class ProductRepository {
  static Future<bool> store({
    required String title,
    required String price,
    required String description,
    required String contact,
    required List<File> newImages,
    required List<ProductImageModel> keepImages,
    int? id,
  }) async {
    try {
      final uri = Uri.https(
        AppConnectivity.appHost,
        '/api/idle/product/store',
      );

      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll(Api().defaultHeaders);

      // ======================
      // 1. 基础字段
      // ======================
      request.fields['title'] = title.trim();
      request.fields['price'] = price.trim();
      request.fields['description'] = description.trim();
      request.fields['contact'] = contact.trim();

      if (id != null) {
        request.fields['id'] = id.toString();
      }

      // ======================
      // 2. 旧图片（保证顺序）
      // ======================


      request.fields['keep_images'] = jsonEncode(
        keepImages.map((e) => e.toJson()).toList(),
      );

      // ======================
      // 3. 新图片（保持顺序）
      // ======================
      for (final file in newImages) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'images', // ❗统一，不要 images[]
            file.path,
          ),
        );
      }

      // ======================
      // 4. 请求发送
      // ======================
      final response = await request.send();
      final res = await http.Response.fromStream(response);

      final dealResponse = DealResponse.fromJson(
        res.json(),
        ResponseInfo.fromResponse(res),
      );

      if (dealResponse.success) return true;

      print('Upload failed: $dealResponse');
      return false;
    } catch (e) {
      print('store error: $e');
      return false;
    }
  }
}