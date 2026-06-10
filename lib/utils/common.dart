import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:timezone/timezone.dart';

import '../screens/authentication/authentication_screen.dart';
import '../styles/color.dart';

// 构建规则项
Widget buildRuleItem(String index, String title, String content) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 16.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          index,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColor.secondary.withOpacity(0.5),
            fontFamily: 'monospace',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColor.title,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                content,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColor.paragraph,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

String parseLocale(String? locale) {
  // GetIt.instance.get<Logger>().i(locale);
  if (locale == null || locale == 'zhHK' || locale == 'zh_HK' || locale == 'hk') {
    return 'zh-Hant';
  } else {
    return locale;
  }
}

String normalizeLocaleCode(String? code) {
  if (code == null || code.isEmpty) {
    return 'zhHK';
  }

  switch (code.toLowerCase()) {
    case 'hk':
    case 'zh-Hant':
      return 'zhHK';

    case 'tw':
      return 'zhTW';

    case 'cn':
      return 'zhCN';
    default:
      return code;
  }
}


Widget appImage(String url, {
  Image? errorImage,
  Widget Function(BuildContext, Widget, ImageChunkEvent?)? loadingBuilder,
  BoxFit? fit,
  double? height,
  double? width,
  ImageFrameBuilder? frameBuilder,
}) {
  return Image.network(
    url,
    headers: getImageHeaders(),
    errorBuilder: (context, error, stackTrace){
      getIt.get<Logger>().e(error, stackTrace: stackTrace);
      return errorImage ?? Icon(Icons.broken_image, size: height,);
    },
    loadingBuilder: loadingBuilder,
    fit: fit,
    height: height,
    width: width,
    frameBuilder: frameBuilder,
  );
}

ImageProvider appNetworkImage(String url) {
  String cleanCacheKey = url.contains('?') ? url.split('?').first : url;
  return CachedNetworkImageProvider(url, headers: getImageHeaders(),cacheKey: cleanCacheKey);
}

Map<String, String> getImageHeaders() {
  final timestamp = (DateTime
      .now()
      .millisecondsSinceEpoch / 1000).round();

  return {
    'X-App-Name': dotenv.env['APP_ID'] ?? '',
    'X-Timestamp': timestamp.toString(),
  };
}


Future<T?> pushScreen<T extends Object?>(BuildContext context, Widget screen) async {
  return await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen));
}


Future<T?> pushReplaceScreen<T extends Object?>(BuildContext context, Widget screen) async {
  return await Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => screen));
}

