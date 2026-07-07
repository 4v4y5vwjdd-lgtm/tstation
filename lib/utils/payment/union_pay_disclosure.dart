import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../config/definition.dart';
import '../../enums/supported_locale.dart';
import '../../services/local_storage.dart';
import '../../styles/color.dart';
import 'alipay_hk_app_strategy.dart';
import 'PaymentStrategy.dart';
import 'union_strategy.dart';

const _consentStorageKey = 'unionpay_disclosure_agreed';

class _DisclosureCopy {
  final String title;
  final String body;
  final String footer;
  final String disagree;
  final String agree;

  const _DisclosureCopy({
    required this.title,
    required this.body,
    required this.footer,
    required this.disagree,
    required this.agree,
  });
}

const _copyEn = _DisclosureCopy(
  title: 'Important Notice about Phone Number Collection',
  body:
  'To complete UnionPay payment verification, our UnionPay SDK will collect and transmit your phone number for identity authentication and transaction security. '
      'This data is only used for payment processing and will not be shared with third parties for marketing purposes.',
  footer:
  'By clicking "Agree", you authorize us to collect your phone number via UnionPay SDK. If you disagree, you cannot proceed with UnionPay payment.',
  disagree: 'Disagree',
  agree: 'Agree',
);

const _copyZhHk = _DisclosureCopy(
  title: '手機號碼收集重要告知',
  body:
  '為完成銀聯支付身份核驗，本應用銀聯支付 SDK 將收集並傳輸您的手機號，僅用於交易安全驗證，不會用於營銷或向第三方洩露。',
  footer: '點擊「同意」即授權銀聯 SDK 獲取您的手機號；若選擇取消，將無法使用銀聯支付。',
  disagree: '取消',
  agree: '同意',
);

const _copyZhCn = _DisclosureCopy(
  title: '手机号收集重要告知',
  body:
  '为完成银联支付身份核验，本应用银联支付 SDK 将收集并传输您的手机号，仅用于交易安全验证，不会用于营销或向第三方泄露。',
  footer: '点击「同意」即授权银联 SDK 获取您的手机号；若选择取消，将无法使用银联支付。',
  disagree: '取消',
  agree: '同意',
);

_DisclosureCopy _copyFor(SupportedLocale locale) {
  switch (locale) {
    case SupportedLocale.en:
      return _copyEn;
    case SupportedLocale.zhCn:
      return _copyZhCn;
    case SupportedLocale.zhHk:
      return _copyZhHk;
  }
}

bool requiresUnionPayDisclosure(PaymentStrategy strategy) {
  return strategy is UnionStrategy || strategy is AliPayHKAppStrategy;
}

class DisclosureStorage {
  static LocalStorage get _storage => GetIt.instance.get<LocalStorage>();

  static Future<bool> isAgreed() async {
    return (await _storage.read(key: _consentStorageKey)) == 'true';
  }

  static Future<void> saveAgree() async {
    await _storage.write(key: _consentStorageKey, value: 'true');
  }
}

class _UnionPayDisclosureBody extends StatelessWidget {
  final _DisclosureCopy copy;

  const _UnionPayDisclosureBody({required this.copy});

  TextStyle get _bodyStyle => TextStyle(
    fontSize: 14,
    height: 1.5,
    color: AppColor.paragraph,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(copy.body, textAlign: TextAlign.start, style: _bodyStyle),
        const SizedBox(height: 12),
        Text(copy.footer, textAlign: TextAlign.start, style: _bodyStyle),
      ],
    );
  }
}

Future<bool> showUnionPayProminentDisclosure(BuildContext context) async {
  if (!Platform.isAndroid) return true;

  final copy = _copyFor(AppLocalization.getCurrentLocale(context));
  final screenWidth = MediaQuery.sizeOf(context).width;

  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      return Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                copy.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(ctx).height * 0.48,
                ),
                child: SingleChildScrollView(
                  child: _UnionPayDisclosureBody(copy: copy),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  SizedBox(
                    width: screenWidth * 0.32,
                    height: 35,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: AppColor.paragraph,
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: Text(
                        copy.disagree,
                        style: TextStyle(
                          color: AppColor.paragraph,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: screenWidth * 0.32,
                    height: 35,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: AppColor.secondary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: Text(
                        copy.agree,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );

  return result ?? false;
}

/// 首次银联支付前弹窗并持久化同意；已同意则跳过。
/// 必须在 [PaymentStrategy.createPayment] / SDK 调用之前执行。
Future<bool> ensureUnionPayDisclosureConsent(BuildContext context) async {
  if (!Platform.isAndroid) return true;
  if (await DisclosureStorage.isAgreed()) return true;
  if (!context.mounted) return false;

  final agreed = await showUnionPayProminentDisclosure(context);
  if (agreed) {
    await DisclosureStorage.saveAgree();
  }
  return agreed;
}
