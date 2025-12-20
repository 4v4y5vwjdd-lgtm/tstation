import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../config/definition.dart';
import '../../models/payment_method.dart';
import '../../services/api.dart';
import 'paypal_payment_screen.dart';
final _logger = GetIt.instance.get<Logger>();
class PlanSelectionPage extends StatefulWidget {
  final int userId;
  const PlanSelectionPage({super.key, required this.userId});

  @override
  State<PlanSelectionPage> createState() => _PlanSelectionPageState();
}

class _PlanSelectionPageState extends State<PlanSelectionPage> {
  // 记录选中的索引：0为普通，1为尊享
  int _selectedPlanIndex = 0;
  int _selectedMethodId = 0;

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
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            const Text(
              "注册用户",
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
                      title: "普通计划",
                      price: "\$10",
                      index: 0,
                    ),
                  ),
                  const SizedBox(width: 15),
                  // 尊享计划
                  Expanded(
                    child: _buildCard(
                      title: "尊享计划",
                      price: "\$100",
                      index: 1,
                      isLimited: true, // 开启限时选购标签
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // 提交按钮
            Padding(
              padding: const EdgeInsets.only(bottom: 50),
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    String selectedPlan = _selectedPlanIndex == 1 ? "尊享计划" : "普通计划";
                    String price = _selectedPlanIndex == 1 ? "100.00" : "10.00";

                    _showPaymentSelection(context, selectedPlan, price);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "提交",
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required String price,
    required int index,
    bool isLimited = false,
  }) {
    bool isSelected = _selectedPlanIndex == index;

    return GestureDetector(
      onTap: () => setState(() => _selectedPlanIndex = index),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 卡片主体
          Container(
            height: 110,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? Colors.redAccent : Colors.grey.shade200,
                width: 2,
              ),
              boxShadow: isSelected
                  ? [BoxShadow(color: Colors.redAccent.withOpacity(0.1), blurRadius: 10)]
                  : [],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  price,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                ),
              ],
            ),
          ),

          // 右上角斜角标签
          if (isLimited)
            Positioned(
              top: 0,
              right: 0,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(10),
                ),
                child: Banner(
                  message: "限时选购",
                  location: BannerLocation.topEnd,
                  color: Colors.redAccent,
                  textStyle: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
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
            return Container(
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
                    return const SizedBox(height: 100, child: Center(child: Text("无法加载支付方式")));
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
                      const Text("选择付款方式", style: TextStyle(fontSize: 16, color: Colors.black54)),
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
                            setModalState(() {
                              _selectedMethodId = method.id;
                            });
                          },
                        ),
                      )).toList(),

                      const SizedBox(height: 35),

                      // 3. 去付款按钮
                      SizedBox(
                      width: double.infinity,
                      height: 55,
                  child: ElevatedButton(
                  onPressed: () {
                  if (_selectedMethodId == 3) {
                  _handlePayment(context);
                  } else if (_selectedMethodId == 0) {
                  // 执行 AliPay 逻辑
                  }
                  },
                  style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF2D55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("去付款", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                  ),
                    ],
                  );
                },
              ),
            );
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
            // 图标占位 (建议使用 Image.asset)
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

  Future<void> _handlePayment(BuildContext context) async {
    // 1. 获取用户选择的计划数据
    final Map<String, String> registerData = {
      'user_id': widget.userId.toString(),
      'type': _selectedPlanIndex == 1 ? '尊享计划' : '普通计划',
      'price':  _selectedPlanIndex == 1 ? '100' : '10',
    };
    try{
      context.loaderOverlay.show();
      // 3. 请求后端 PayPalController@createPayment
      final response = await Api().get(path: '/paypal/create', queries: registerData);
      if(context.mounted)context.loaderOverlay.hide();
      if (response?.success ?? false) {
        final data = response!.data!;
        final String? approvalUrl = data['approval_url'];
        _logger.d('url: $approvalUrl');
        if (approvalUrl != null) {
          if (!context.mounted) {
            _logger.e('context is NULL ');
            return;
          }
          final result = Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => PayPalPaymentScreen(approvalUrl: approvalUrl),
            ),
          );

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

// 辅助方法：显示提示
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

// 辅助方法：支付后的 UI 跳转
  void _onPaymentFinished(bool isSuccess) {
    if (isSuccess) {
      // 成功后跳转到登录页或会员中心
      // Navigator.pushReplacementNamed(context, '/login');
    }
  }
}