import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../l10n/l10n.dart';
import '../../../models/plan.dart';
import '../../../models/user.dart';
import '../../../services/api.dart';
import '../../../styles/color.dart';
import '../../../utils/misc.dart';
import '../../../utils/payment/PaymentStrategy.dart';
import '../../../utils/payment/alipay_hk_strategy.dart';
import '../../../utils/payment/balance_strategy.dart';
import '../../../utils/payment/credit_card_strategy.dart';
import '../../../utils/payment/membership_handler.dart';
import '../../../utils/payment/payme_strategy.dart';
import '../../../utils/payment/payment_context.dart';
import '../../../utils/payment/paypal_strategy.dart';
import '../../../utils/payment/wechat_app_strategy.dart';
import '../../../utils/payment/wechat_fpay_strategy.dart';
import '../../../utils/toast.dart';
import '../../payment_selection_sheet.dart';

class MembershipFeeDialog {
  static Future<void> show(
    BuildContext context,
  ) async {
    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Title
                Text(
                  L10n.of(context)!.friendlyReminder,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 12),

                /// Content
                Text(
                  L10n.of(context)!.membershipExpiredMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: AppColor.paragraph,
                  ),
                ),

                const SizedBox(height: 28),

                /// Buttons
                Row(
                  children: [
                    /// Cancel
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: AppColor.primary,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            L10n.of(context)!.cancel,
                            style: TextStyle(
                              color: AppColor.primary,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    /// Pay
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColor.primary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            Navigator.pop(context);

                            await _openPayment(context);
                          },
                          child: Text(
                            L10n.of(context)!.toRenewal,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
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
  }

  static Future<void> _openPayment(
    BuildContext context,
  ) async {
    final user = GetIt.I<User>();

    context.loaderOverlay.show();

    try {
      /// 获取当前会员费用
      final plan = await Plan.fetchMyPlan();

      final amount = plan.price;

      if (!context.mounted) return;
      context.loaderOverlay.hide();
      if (user.balance >= amount) {
        /// 余额充足，显示确认对话框
        await _showBalanceConfirmDialog(context, amount);
      } else {
        /// 余额不足，显示支付方式选择
        await _showPaymentSelectionSheet(context, amount);
      }

    } catch (e) {
      context.loaderOverlay.hide();

      AppToast.alert(
        e.toString(),
      );
    }
  }

  static Future<void> _showBalanceConfirmDialog(
      BuildContext context,
      int amount,
      ) async {
    final user = GetIt.I<User>();
    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Title
                Text(
                  L10n.of(context)!.membershipFee,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 16),

                /// Content
                Text(
                  L10n.of(context)!.balanceDeductMessage(formatPrice2(price: amount)),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: AppColor.paragraph,
                  ),
                ),

                const SizedBox(height: 28),

                /// Buttons
                Row(
                  children: [
                    /// Cancel
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: AppColor.primary,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            L10n.of(context)!.cancel,
                            style: TextStyle(
                              color: AppColor.primary,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    /// Confirm
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColor.primary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            Navigator.pop(context);
                            //  支付
                            context.loaderOverlay.show();
                            final res = await Api().post(path: 'api/balance/membership');
                            if(!context.mounted)return;
                            if(res?.success ?? false){

                              AppToast.success(L10n.of(context)!.paymentSuccess);
                              user.updateUserStatus();
                              context.loaderOverlay.hide();
                              return;
                            }else{
                              context.loaderOverlay.hide();
                              AppToast.alert(L10n.of(context)!.paymentFailed);
                            }
                          },
                          child: Text(
                            L10n.of(context)!.confirm,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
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
  }

  static Future<void> _showPaymentSelectionSheet(
    BuildContext context,
      int amount,
  )async{
    final user = GetIt.I<User>();
    await PaymentSelectionSheet.show(
      context: context,
      title: L10n.of(context)!.membershipFee,
      price: amount.toString(),
      onConfirm: (selectedPaymentMethod) async {
        Navigator.of(context).pop();
        final Map<String, dynamic> registerData = {
          'price': amount,
        };
        // TODO 接受订单,要先付款
        if (selectedPaymentMethod.id == 3) {
          // paypal
          final payCxt = PaymentContext(
              strategy: PayPalStrategy(PaymentBusinessType.membership),
              handler: MembershipHandler());

          payCxt.pay(context, selectedPaymentMethod, registerData);
        } else if (selectedPaymentMethod.id == 6) {
          final payCxt = PaymentContext(
              strategy: PayMeStrategy(PaymentBusinessType.membership),
              handler: MembershipHandler());
          payCxt.pay(context, selectedPaymentMethod, registerData);
          // payme
        } else if (selectedPaymentMethod.id == 10) {
          // union
        } else if (selectedPaymentMethod.id == 7) {
          final payCxt = PaymentContext(
              strategy: AliPayHKStrategy(PaymentBusinessType.membership),
              handler: MembershipHandler());

          payCxt.pay(context, selectedPaymentMethod, registerData);
        } else if (selectedPaymentMethod.id == 8) {
          final payCxt = PaymentContext(
              strategy: CreditCardStrategy(PaymentBusinessType.membership),
              handler: MembershipHandler());
          payCxt.pay(context, selectedPaymentMethod, registerData);
        } else if (selectedPaymentMethod.id == 9) {
          final payCxt = PaymentContext(
              strategy: WechatFPayStrategy(PaymentBusinessType.membership),
              handler: MembershipHandler());

          payCxt.pay(context, selectedPaymentMethod, registerData);
        } else if (selectedPaymentMethod.id == 1) {
          final payCxt = PaymentContext(
              strategy: BalanceStrategy(PaymentBusinessType.membership),
              handler: MembershipHandler());

          payCxt.pay(context, selectedPaymentMethod, registerData);
        }else if (selectedPaymentMethod.id == 16) {
          final payCxt = PaymentContext(
              strategy: WechatAppStrategy(PaymentBusinessType.membership),
              handler: MembershipHandler());
          payCxt.pay(context, selectedPaymentMethod, registerData);
        }
      },
      filter: (paymentMethod) {
        return !(paymentMethod.id == 1 && user.balance < amount);
      },
    );
  }
}
