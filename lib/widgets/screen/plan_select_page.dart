import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../config/definition.dart';
import '../../enums/plan_mode.dart';
import '../../l10n/l10n.dart';
import '../../models/payment_method.dart';
import '../../models/user.dart';
import '../../screens/authentication/register_pwd_screen.dart';
import '../../services/api.dart';
import '../../utils/toast.dart';
import 'otp_input_screen.dart';
import 'paypal_payment_screen.dart';
final _logger = GetIt.instance.get<Logger>();
class PlanSelectionPage extends StatefulWidget {
  final PhoneNumber phone;
  const PlanSelectionPage({super.key, required this.phone});

  @override
  State<PlanSelectionPage> createState() => _PlanSelectionPageState();
}

class _PlanSelectionPageState extends State<PlanSelectionPage> {
  // 记录选中的索引：0为普通，1为尊享
  PlanMode _mode = PlanMode.Normal;
  int _selectedMethodId = 3; // 3 Paypal
  final TextEditingController _referrerController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: Text(dotenv.env['APP_NAME']!),
      ),
      body: SafeArea(child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
             Text(
               L10n.of(context)!.registerUser,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 40),

            // 计划卡片容器
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                // 如果需要外层橙色边框可以取消下面注释
                // border: Border.all(color: Colors.orange.withOpacity(0.5), width: 2),
              ),
              child: Row(
                children: [
                  // 普通计划
                  Expanded(
                    child: _buildCard(
                      title: PlanMode.Normal.getLocalizedLabel(context),
                      price: "\$10",
                      index: PlanMode.Normal.id,
                    ),
                  ),
                  const SizedBox(width: 15),
                  // 尊享计划
                  Expanded(
                    child: _buildCard(
                      title: PlanMode.Vip.getLocalizedLabel(context),
                      price: "\$100",
                      index: PlanMode.Vip.id,
                      isLimited: true, // 开启限时选购标签
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 Text(
                  L10n.of(context)!.introducerPhone,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _referrerController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    hintText:  L10n.of(context)!.introducerPhone,
                    hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    // 默认边框
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    // 聚焦边框
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.black, width: 1),
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),

            // 提交按钮
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  String selectedPlan = _mode.label;
                  String price =  PlanMode.getPrice(_mode);

                  _showPaymentSelection(context, selectedPlan, price);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child:  Text(
                  L10n.of(context)!.tabled,
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
            )
          ],
        ),
      )),
    );
  }

  Widget _buildCard({
    required String title,
    required String price,
    required int index,
    bool isLimited = false,
  }) {
    bool isSelected = _mode.id == index;
    const Color primaryRed = Color(0xFFE94C6E); // 图片中的红色

    return GestureDetector(
      onTap: () => setState(() => _mode = PlanMode.fromId(index)),
      child: Container(
        width: 160, // 根据你的布局调整宽度
        height: 110,
        // 使用 ClipRRect 裁切内部溢出的旋转标签
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              // 1. 底层卡片主体
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? primaryRed : Colors.grey.shade300,
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        price,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 2. 右上角斜角标签
              if (isLimited)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    width: 70, // 控制标签可见部分的跨度
                    height: 70,
                    child: Stack(
                      children: [
                        Positioned(
                          top: 10,  // 调整这个值来控制标签距离顶角的远近
                          right: -25, // 调整这个值控制标签横跨的长度
                          child: Transform.rotate(
                            angle: 0.785, // 45度弧度 (pi/4)
                            child: Container(
                              color: primaryRed,
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              width: 100, // 足够长以覆盖角落
                              child: const Text(
                                "限时选购",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // 弹出支付选择器的方法
 /* void _showPaymentSelection(BuildContext context, String planTitle, String price) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent, // 设置透明以便自定义圆角
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.fromLTRB(25, 20, 25, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 标题和金额
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    planTitle,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  Text(
                    "\$$price",
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.black),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              const Text("选择付款方式", style: TextStyle(fontSize: 16, color: Colors.black54)),
              const SizedBox(height: 15),

              // PayPal 支付选项
              _buildPaymentMethodItem(
                title: "信用卡 | PayPal",
                subtitle: "Visa / Mastercard",
                iconPath: 'assets/paypal_logo.png', // 替换为你项目中的 PayPal 图标路径
                isSelected: true,
                onTap: () {
                  // 处理 PayPal 选中逻辑
                },
              ),
              const SizedBox(height: 12),

              // FPS 选项 (即将推出)
              _buildPaymentMethodItem(
                title: "即将推出",
                subtitle: "FPS转数快 - 香港快速支付系统",
                iconPath: 'assets/fps_logo.png', // 替换为你项目中的 FPS 图标路径
                isAvailable: false,
                onTap: null,
              ),
              const SizedBox(height: 35),

              // 去付款按钮
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    _handlePayment(context); // 执行你之前的 WebView 支付逻辑
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF2D55), // 匹配图片中的红色
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: const Text(
                    "去付款",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }*/
  void _showPaymentSelection(BuildContext context, String planTitle, String price) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        // 使用 StatefulBuilder 可以在弹窗内切换选中状态
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return SafeArea(child:  Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              padding: const EdgeInsets.fromLTRB(25, 20, 25, 40),
              child: FutureBuilder<List<PaymentMethod>>(
                future: PaymentMethod.fetch(), // 请求数据库的方法
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
                  }

                  if (snapshot.hasError || !snapshot.hasData) {
                    return const SizedBox(height: 100, child: Center(child: Text('无法加载支付方式')));
                  }

                  final methods = snapshot.data!;

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. 标题和金额
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            planTitle,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                          Text(
                            "\$$price",
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500, color: Colors.black),
                          ),
                        ],
                      ),
                      const SizedBox(height: 25),
                       Text( L10n.of(context)!.selectPayment, style: TextStyle(fontSize: 16, color: Colors.black54)),
                      const SizedBox(height: 15),

                      // 2. 动态构建列表
                      ...methods.map((method) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildPaymentMethodItem(
                          title: method.name.get(AppLocalization.currentLocale!),
                          subtitle: '',
                          iconPath: method.photoUrl ?? '',
                          isAvailable: true,
                          isSelected: _selectedMethodId == method.id,
                          onTap:  () {
                            if(_selectedMethodId != method.id){
                              setModalState(() {
                                _selectedMethodId = method.id;
                              });
                            }
                          },
                        ),
                      )),

                      const SizedBox(height: 35),

                      // 3. 去付款按钮
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: () async {
                            Navigator.of(context).pop(); // 放下弹窗
                            String countryCode = widget.phone.countryCode
                                .replaceAll(RegExp(r'\D'), '');
                            String number = widget.phone.number;
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (otpContext) => OtpInputScreen(
                                  countryCode: widget.phone.countryCode,
                                  number: widget.phone.number,
                                  title: L10n.of(otpContext)!.newAccReg,
                                  onCompleted: (pin) async {
                                    var res_ = await Api().post(
                                      path: '/api/auth/check-otp',
                                      payload: {
                                        'phone': {
                                          'country': countryCode,
                                          'number': number,
                                        },
                                        'otp': pin,
                                      },
                                    );
                                    return res_;
                                  },
                                  onSuccess: (completedRes) async{
                                    // 给 UI 线程一点点时间处理路由关闭
                                    await Future.delayed(const Duration(milliseconds: 100));
                                    if (_selectedMethodId == 3) {
                                      if(context.mounted){
                                        _handlePayment(otpContext);
                                      }
                                    } else if (_selectedMethodId == 0) {
                                      // 执行 AliPay 逻辑
                                    }
                                  },
                                ),
                              ),
                            );

                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF2D55),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child:  Text( L10n.of(context)!.goToPay,style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ));
          },
        );
      },
    );
  }
// 支付项组件
  Widget _buildPaymentMethodItem({
    required String title,
    required String subtitle,
    required String iconPath,
    bool isSelected = false,
    bool isAvailable = true,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          color: isAvailable ? const Color(0xFFF0F7FF) : const Color(0xFFF8F8F8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF0070BA) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)],
              ),
              child: const Icon(Icons.payment, size: 20, color: Colors.blue), // 临时图标
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isAvailable ? Colors.black87 : Colors.black26,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 13, color: isAvailable ? Colors.black45 : Colors.black26),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 处理支付逻辑
  Future<void> _handlePayment(BuildContext context) async {
    // 1. 获取用户选择的计划数据
    final Map<String, String> registerData = {
      'phone': widget.phone.number,
      'countryCode': widget.phone.countryCode,
      'type': _mode.label,
      'price':  PlanMode.getPrice(_mode),
      'referral_code': _referrerController.text
    };
    try{
      context.loaderOverlay.show(
        widgetBuilder: (progress) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: Colors.white),
              const SizedBox(height: 15),
              const Text(
                '正在跳转到支付页面...',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      );
      // 请求后端 PayPalController@createPayment
      final response = await Api().get(path: '/paypal/create', queries: registerData);

      if (response?.success ?? false) {
        final data = response!.data!;
        final String? approvalUrl = data['approval_url'];
        final String? orderId = data['order_id'];
        _logger.d('url: $approvalUrl');
        if (approvalUrl != null) {
          if (!context.mounted) {
            _logger.e('context is NULL ');
            return;
          }
          if(context.mounted)context.loaderOverlay.hide();
          final res = await Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => PayPalPaymentScreen(approvalUrl: approvalUrl),
            ),
          );
          // 支付成功, 去后端查询是否成功,防止网络问题.
          if(res == 'success'){
            _verifyPaymentStatus(orderId!);
          }else if(res == 'cancel'){
            AppToast.alert('支付已取消');
          }
        }
      } else {
        _logger.e('后端创建订单失败: ${response?.message}');
        _showSnackBar('创建支付订单失败，请稍后再试');
      }
    }catch(e){
      _logger.e(e.toString());
    }finally{
      if(context.mounted) context.loaderOverlay.hide();
    }

  }

  void _verifyPaymentStatus(String orderId) {
    context.loaderOverlay.show(
      widgetBuilder: (progress) => const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 15),
            Text('正在同步支付结果...', style: TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );

    int timerCount = 0;
    Timer.periodic(const Duration(seconds: 3), (timer) async {
      timerCount++;

      // 如果轮询超过 1 分钟 (20次)，停止
      if (timerCount > 20) {
        timer.cancel();
        context.loaderOverlay.hide();
        AppToast.alert('支付处理中，请稍后检查账户状态');
        return;
      }

      try {
        // 请求后端 check-status 接口
        var checkRes = await Api().post(
          path: '/api/user_payment/check-status',
          payload: {'order_id': orderId},
        );

        if (checkRes?.success ?? false) {
          timer.cancel();

          if(mounted)context.loaderOverlay.hide();

          // 保存 Token 自动登录
          String token = checkRes!.data!['token'];
          //存储 token
          GetIt.instance.get<User>().login(token: token);
          AppToast.success('支付成功！已为您自动登录');

          // 跳转到设置密码
          if (mounted) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const RegisterPwdScreen()),
                  (route) => false,
            );
          }
        }else{
          AppToast.alert('支付失败');
          _logger.e(checkRes?.message);
        }
      } catch (e) {
        _logger.e('轮询出错: $e');
      }finally{
        if(mounted)context.loaderOverlay.hide();
      }
    });
  }

// 辅助方法：显示提示
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}