import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../config/definition.dart';
import '../l10n/l10n.dart';
import '../models/payment_method.dart';

class PaymentSelectionSheet extends StatefulWidget {
  final String title;
  final String price;
  final int? initialSelectedId;
  final Function(int selectedMethodId) onConfirm;

  // 私有构造函数，防止外部直接实例化（强制通过 .show 调用）
  const PaymentSelectionSheet._({
    required this.title,
    required this.price,
    this.initialSelectedId,
    required this.onConfirm,
  });


  static Future<void> show({
    required BuildContext context,
    required String title,
    required String price,
    int? initialSelectedId,
    required Function(int selectedMethodId) onConfirm,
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
      ),
    );
  }

  @override
  State<PaymentSelectionSheet> createState() => _PaymentSelectionSheetState();
}

class _PaymentSelectionSheetState extends State<PaymentSelectionSheet> {
  late Future<List<PaymentMethod>> _methodsFuture;
  late int _selectedId;

  @override
  void initState() {
    super.initState();
    _methodsFuture = PaymentMethod.fetch();
    _selectedId = widget.initialSelectedId ?? 3;
  }

  @override
  Widget build(BuildContext context) {
    // 这里保留你原有的 UI 结构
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

            final methods = snapshot.data!;

            return Column(
              mainAxisSize: MainAxisSize.min, // 关键：让高度自适应内容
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
      child: _buildPaymentMethodItem( // 这里调用你原有的具体 item UI
        title: method.name.get(AppLocalization.currentLocale!),
        iconPath: method.photoUrl ?? '',
        isSelected: _selectedId == method.id,
        onTap: () => setState(() => _selectedId = method.id),
        subtitle: '',
      ),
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

  Widget _buildConfirmButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFF2D55),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: (){
          widget.onConfirm(_selectedId);
        },
        child: Text(L10n.of(context)!.goToPay, style: const TextStyle(fontSize: 18, color: Colors.white)),
      ),
    );
  }
}