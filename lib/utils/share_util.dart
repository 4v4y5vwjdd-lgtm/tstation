import 'package:flutter/cupertino.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:share_plus/share_plus.dart';

import '../config/definition.dart';
import '../l10n/l10n.dart';
import '../models/idle/product_model.dart';
import '../models/mystery_deal.dart';
import '../models/order.dart';
import '../models/partner.dart';
import 'misc.dart';

class ShareUtil{
  static Future<void> shareOrder(
  BuildContext context,
  { required Order order,}) async {
    // 1. 构建分享链接
    final String shareLink = Uri(
      scheme: 'https',
      host: AppConnectivity.shareUrl,
      path: '/app/deal/${order.dealId}',
    ).toString();

    // 2. 格式化价格
    final String priceText = formatPrice(order.price);



    final String titleStr = order.title;
    final String labelStr =  L10n.of(context)!.reward;
    final String appName = dotenv.env['APP_NAME']!;

    // 4. 拼接最终文本
    final String content = '$titleStr\n'
        '$labelStr $priceText\n'
        '$appName: $shareLink';

    // 5. 执行分享
    await SharePlus.instance.share(
      ShareParams(text: content, subject: titleStr)
    );
  }

  static Future<void> shareService(
      BuildContext context,
      { required MysteryDeal deal,}) async {
    // 1. 构建分享链接
    final String shareLink = Uri(
      scheme: 'https',
      host: AppConnectivity.shareUrl,
      path: '/app/mystery/${deal.mysteryId}',
    ).toString();

    // 2. 格式化价格
    final String priceText = formatPrice(deal.price * deal.minServiceDuration);



    final String titleStr = deal.title;
    final String labelStr =  L10n.of(context)!.quote;
    final String appName = dotenv.env['APP_NAME']!;

    // 4. 拼接最终文本
    final String content = '$titleStr\n'
        '$labelStr $priceText\n'
        '$appName: $shareLink';

    // 5. 执行分享
    await SharePlus.instance.share(
        ShareParams(text: content, subject: titleStr)
    );
  }
  static Future<void> shareRegister(
      BuildContext context,
      { required Map<String, dynamic> json,}) async {
    final String labelStr =  json['text'] ?? '';
    final String url = json['url'] ?? '';

    // 4. 拼接最终文本
    final String content = '$labelStr\n$url';

    // 5. 执行分享
    await SharePlus.instance.share(
        ShareParams(text: content, subject: labelStr)
    );
  }


  static Future<void> shareUser({Partner? partner, int? partnerId}) async {
    if (partner == null && partnerId == null) {
      throw ArgumentError('Either partner or partnerId must be provided');
    }

    var jbjNo = partner?.jbjNo;

    if (jbjNo == null) {
      final id = partner?.id ?? partnerId;
      final p = await Partner.fetchPartnerById(id!);
      jbjNo = p?.jbjNo;
    }

    if (jbjNo == null) {
      throw Exception('Failed to get user JBJ number');
    }

    final String shareLink = Uri(
      scheme: 'https',
      host: AppConnectivity.shareUrl,
      path: '/app/$jbjNo',
    ).toString();

    await SharePlus.instance.share(
      ShareParams(text: shareLink),
    );
  }

  static Future<void> shareProduct(
      BuildContext context,
      { required ProductModel product,}) async {
    // 1. 构建分享链接
    final String shareLink = Uri(
      scheme: 'https',
      host: AppConnectivity.shareUrl,
      path: '/app/product/${product.productId}',
    ).toString();

    // 2. 格式化价格
    String priceText = formatPrice(product.price);
    if(product.isFree){
      priceText = L10n.of(context)!.forFree;
    }

    final String titleStr = product.title;
    final String labelStr =  L10n.of(context)!.forSale;
    final String appName = dotenv.env['APP_NAME']!;

    // 4. 拼接最终文本
    final String content = '$titleStr\n'
        '$labelStr $priceText\n'
        '$appName: $shareLink';

    // 5. 执行分享
    await SharePlus.instance.share(
        ShareParams(text: content, subject: titleStr)
    );
  }
}