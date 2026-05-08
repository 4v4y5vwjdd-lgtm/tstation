import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/l10n.dart';
import '../../../../models/withdraw_detail_model.dart';
import '../../../../styles/color.dart';
import '../../../../utils/misc.dart';

class WithdrawDetailScreen extends StatefulWidget {
  final int transactionId;

  const WithdrawDetailScreen({super.key, required this.transactionId});

  @override
  State<WithdrawDetailScreen> createState() => _WithdrawDetailScreenState();
}

class _WithdrawDetailScreenState extends State<WithdrawDetailScreen> {
  late Future<WithdrawDetailModel?> _detailFuture;

  @override
  void initState() {
    super.initState();
    _detailFuture = _fetchData();
  }

  Future<WithdrawDetailModel?> _fetchData() async {
    return await WithdrawDetailModel.fetch(widget.transactionId);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFB),
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          L10n.of(context)!.paymentRecord,
          style: const TextStyle(
            fontSize: 18.0,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<WithdrawDetailModel?>(
        future: _detailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || snapshot.data == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: AppColor.error),
                  const SizedBox(height: 16),
                  Text(t.unknownError),
                  TextButton(
                    onPressed: () => setState(() { _detailFuture = _fetchData(); }),
                    child: Text(t.retry),
                  )
                ],
              ),
            );
          }

          final data = snapshot.data!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              decoration: _cardDecoration(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeaderSection(context, data),
                  Divider(height: 1, color: AppColor.paragraph.withValues(alpha: 0.1), indent: 16, endIndent: 16),
                  _buildInfoSection(context, data),
                  Divider(height: 1, color: AppColor.paragraph.withValues(alpha: 0.1), indent: 16, endIndent: 16),
                  _buildSettlementSection(context, data),
                  Divider(height: 1, color: AppColor.paragraph.withValues(alpha: 0.1), indent: 16, endIndent: 16),
                  _buildBankSection(context, data),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          );
        },
      ),
    );
  }


  Widget _buildHeaderSection(BuildContext context, WithdrawDetailModel data) {
    final t = L10n.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            t.transDetail,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColor.title),
          ),
          Text(
            '+ ${formatPrice2(price: data.amount)}',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColor.url),
          ),
        ],
      ),
    );
  }

  // 2. 基础信息区域
  Widget _buildInfoSection(BuildContext context, WithdrawDetailModel data) {
    final t = L10n.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _detailRow(t.transactionNumber, data.tranNo),

          _detailRow(t.transType, t.withdraw),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(t.transStatus, style: TextStyle(color: AppColor.paragraph, fontSize: 14)),
                _buildStatusBadge(context, data.status),
              ],
            ),
          ),
          _detailRow(t.proposeTime, _formatDate(data.createTime)),
        ],
      ),
    );
  }


  Widget _buildSettlementSection(BuildContext context, WithdrawDetailModel data) {
    final t = L10n.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.withdrawSummary, style: TextStyle(fontWeight: FontWeight.bold, color: AppColor.title, fontSize: 16)),
          const SizedBox(height: 12),
          _detailRow(t.withdrawAmount, formatPrice2(price: data.amount), isSmall: true),
          _detailRow(t.withdrawFee, '-${formatPrice2(price: data.withdrawFee)}', isSmall: true, valueColor: AppColor.secondary),
          if (data.tax != null && data.tax! > 0)
            _detailRow(t.taxFee, '-${formatPrice2(price: data.tax!)}', isSmall: true, valueColor: AppColor.secondary),
          _detailRow(t.finalReceivedAmount, formatPrice2(price: data.finalAmount)),
        ],
      ),
    );
  }

  Widget _buildBankSection(BuildContext context, WithdrawDetailModel data) {
    final t = L10n.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.receivingAccount, style: TextStyle(fontWeight: FontWeight.bold, color: AppColor.title, fontSize: 16)),
          const SizedBox(height: 12),
          if (data.bankName != null) _detailRow(t.bankName2, data.bankName),
          if (data.bankAccount != null) _detailRow(t.bankAccount, _maskAccount(data.bankAccount)),
          if (data.fps.isNotEmpty)
            _detailRow('FPS', data.fps, valueColor: AppColor.url),
        ],
      ),
    );
  }

  // 辅助方法：详情行
  Widget _detailRow(String label, String? value, {bool isSmall = false, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: AppColor.paragraph, fontSize: isSmall ? 13 : 14)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value ?? '-',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: valueColor ?? AppColor.primary,
                fontSize: isSmall ? 13 : 14,
                fontWeight: isSmall ? FontWeight.normal : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 辅助方法：状态标签
  Widget _buildStatusBadge(BuildContext context, String? status) {
    Color bgColor;
    String label;
    final t = L10n.of(context)!;

    switch (status) {
      case 'completed':
        bgColor = AppColor.success;
        label = t.completeDeal; // 需对应多语言
        break;
      case 'failed':
        bgColor = AppColor.error;
        label = t.failedDeal2;
        break;
      case 'cancelled':
        bgColor = AppColor.paragraph;
        label = t.cancelled;
        break;
      default:
        bgColor = AppColor.warning;
        label = t.processing;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: bgColor.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(color: bgColor, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: AppColor.primary.withValues(alpha: 0.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        )
      ],
    );
  }

  String _maskAccount(String? account) {
    if (account == null || account.length < 8) return account ?? '-';
    return '${account.substring(0, 4)} **** ${account.substring(account.length - 4)}';
  }

  String _formatDate(dynamic date) {
    if (date == null) return '-';
    try {
      DateTime dt = date is DateTime ? date : DateTime.parse(date.toString());
      return DateFormat('yyyy-MM-dd HH:mm:ss').format(dt);
    } catch (e) {
      return date.toString();
    }
  }
}