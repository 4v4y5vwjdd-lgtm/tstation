import 'dart:async';
import '../../models/payment_method.dart';
import '../../services/api.dart';
import 'PaymentStrategy.dart';
import 'payment_context.dart';

/// 内部积分支付策略
class BalanceStrategy implements PaymentStrategy {
  final PaymentBusinessType businessType;

  BalanceStrategy(this.businessType);

  @override
  Future<Map<String, dynamic>?> createPayment(PaymentMethod method, Map<String, dynamic> registerData) async {
    String? requestPath;
    switch (businessType) {
      case PaymentBusinessType.mission:
        requestPath = method.missionPath;
        break;
      case PaymentBusinessType.mystery:
        requestPath = method.mysteryPath;
        break;
      case PaymentBusinessType.register:
        requestPath = method.path; // 积分不支持这些场景，数据库中为 null
        break;
      case PaymentBusinessType.membershipUpgrade:
        requestPath = 'api/balance/upgrade';
        break;
        default:
        break;
    }

    if (requestPath == null) return null;

    // 这一步直接向后端发起积分扣减请求
    final response = await Api().post(path: requestPath, payload: registerData);
    if (response?.success ?? false) {
      // 后端积分扣减成功，返回的数据结构中包含订单状态或订单流水号
      return response!.data!;
    } else {
      return null;
    }
  }

  @override
  Future<String?> jumpToPay(Map<String, dynamic> payData) async {
    // 积分支付是内部接口直接扣款，在 createPayment 阶段其实已经完成了支付
    // 隐藏这里不需要跳转任何 WebView，直接返回成功状态
    return STATUS_SUCCESS;
  }

  @override
  Future<Map<String, dynamic>?> verifyPayment(Map<String, dynamic> payData) async {
    // 纯内部资产扣减，无需轮询服务器，直接将创建成功的数据原样丢给 handler 渲染成功页
    return payData;
  }
}