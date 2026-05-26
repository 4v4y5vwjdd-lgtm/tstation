import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../config/definition.dart';
import '../l10n/l10n.dart';
import '../models/payment_method.dart';

class PaymentSelectionSheet extends StatefulWidget {
  final String title;
  final String price;
  final int? initialSelectedId;
  final bool Function(PaymentMethod paymentMethod)? filter;
  final Future<void> Function(PaymentMethod paymentMethod) onConfirm;

  // 私有构造函数，防止外部直接实例化（强制通过 .show 调用）
  const PaymentSelectionSheet._({
    required this.title,
    required this.price,
    this.initialSelectedId,
    required this.onConfirm,
    this.filter
  });

  static Future<void> show({
    required BuildContext context,
    required String title,
    required String price,
    int? initialSelectedId,
    required Future<void> Function(PaymentMethod paymentMethod) onConfirm,
    bool Function(PaymentMethod paymentMethod)? filter,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true, // 允许高度根据内容自适应
      backgroundColor: Colors.transparent,
      builder: (context) => PaymentSelectionSheet._(
        title: title,
        price: price,
        initialSelectedId: initialSelectedId,
        onConfirm: onConfirm,
        filter: filter,
      ),
    );
  }

  @override
  State<PaymentSelectionSheet> createState() => _PaymentSelectionSheetState();
}

class _PaymentSelectionSheetState extends State<PaymentSelectionSheet> {
  late Future<List<PaymentMethod>> _methodsFuture;
  int? _selectedId;
  PaymentMethod? _selectedMethod;
  // 💡 2. 引入加载状态变量
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _methodsFuture = PaymentMethod.fetch();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(25, 20, 25, 40),
        child: FutureBuilder<List<PaymentMethod>>(
          future: _methodsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 300, child: Center(child: CircularProgressIndicator()));
            }

            if (snapshot.hasError || !snapshot.hasData) {
              return SizedBox(height: 150, child: Center(child: Text(L10n.of(context)!.loadPaymentError)));
            }

            final allMethods = snapshot.data!;
            final methods = widget.filter != null
                ? allMethods.where((m) => m.path != null && m.path!.isNotEmpty && widget.filter!(m)).toList()
                : allMethods.where((m) => m.path != null && m.path!.isNotEmpty).toList();

            _selectedMethod ??= methods.first;
            _selectedId = _selectedMethod?.id;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 25),
                Text(L10n.of(context)!.selectPayment, style: const TextStyle(fontSize: 16, color: Colors.black54)),
                const SizedBox(height: 15),

                // 支付列表，加 Flexible 防止内容过多时溢出
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      children: methods.map((method) => _buildItem(method)).toList(),
                    ),
                  ),
                ),

                const SizedBox(height: 30),
                _buildConfirmButton(),
              ],
            );
          },
        ),
      ),
    );
  }

  // 内部 UI 构建模块
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(widget.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
        Text('${dotenv.env['CURRENCY']!}${dotenv.env['CURRENCY_SYMBOL']!}${widget.price}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildItem(PaymentMethod method) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _buildPaymentMethodItem(
        title: method.name.get(AppLocalization.currentLocale!),
        iconPath: method.photoUrl ?? '',
        isSelected: _selectedId == method.id,
        onTap: _isLoading
            ? null // 💡 3. 当处于加载状态时，金刚区置灰/禁止切换支付方式
            : () {
          setState(() {
            _selectedId = method.id;
            _selectedMethod = method;
          });
        },
      ),
    );
  }

  // 支付项组件
  Widget _buildPaymentMethodItem({
    required String title,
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
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)],
              ),
              child: Image.asset(
                'assets/$iconPath',
                width: 20,
                height: 20,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isAvailable ? Colors.black87 : Colors.black26,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 💡 4. 改造成点击后变更为转圈状态的确认按钮
  Widget _buildConfirmButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          // 如果在加载中，可以稍微降低一点颜色饱和度提示不可点击
          backgroundColor: _isLoading ? const Color(0xFFFF2D55).withOpacity(0.7) : const Color(0xFFFF2D55),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: _isLoading ? 0 : 2,
        ),
        // 加载中时 onPressed 传入 null 自动变为不可点击状态
        onPressed: _isLoading
            ? null
            : () async {
          if (_selectedMethod != null) {
            setState(() {
              _isLoading = true; // 开启转圈
            });

            try {
              // 执行外部传入的通用支付通道策略逻辑
              await widget.onConfirm(_selectedMethod!);
            } catch (e) {
              // 捕获异常，防止外部报错导致状态无法复原
            } finally {
              if (mounted) {
                setState(() {
                  _isLoading = false; // 关闭转圈
                });
              }
            }
          }
        },
        child: _isLoading
            ? const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2.5,
          ),
        )
            : Text(
          L10n.of(context)!.goToPay,
          style: const TextStyle(fontSize: 18, color: Colors.white),
        ),
      ),
    );
  }
}