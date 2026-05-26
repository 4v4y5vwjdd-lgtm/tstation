import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/l10n.dart';
import '../../../../models/withdraw_detail_model.dart';
import '../../../../styles/color.dart';
import '../../../../utils/misc.dart';
import '../../../../widgets/composes/app_tag.dart';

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
            '- ${formatPrice2(price: data.amount)}',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColor.title),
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
          _detailRow(t.orderNumber, data.tranNo),
          _detailRow(t.withdrawNo, data.withdrawNo),
          _detailRow(t.transType, t.withdraw),

          _detailRow(t.proposeTime, _formatDate(data.createTime)),
          // _detailRow(L10n.of(context)!.fpsAccount, data.fps, valueColor: AppColor.title),
          _detailRow(L10n.of(context)!.receivingAccount, data.accountBank),
          _detailRow(L10n.of(context)!.accountNo, data.accountNo)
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
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(t.transStatus, style: TextStyle(color: AppColor.paragraph, fontSize: 16)),
                _buildStatusBadge(context, data.status),
              ],
            ),
          ),
          if(data.payRemark != null)_detailRow(t.withdrawMessage, data.payRemark),
          _detailRow(t.withdrawAmount, formatPrice2(price: data.amount)),
          _detailRow(t.withdrawFee, '-${formatPrice2(price: data.withdrawFee)}'),
          if (data.tax != null && data.tax! > 0)
            _detailRow(t.taxFee, '-${formatPrice2(price: data.tax!)}'),
          _detailRow(t.finalReceivedAmount, formatPrice2(price: data.finalAmount), valueColor: AppColor.secondary, fontSize: 20),
          if(data.paidAt != null)_detailRow(t.settlement, _formatDate(data.paidAt))
        ],
      ),
    );
  }


  // 辅助方法：详情行
  Widget _detailRow(String label, String? value, {bool isSmall = false, Color? valueColor, double? fontSize}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(color: AppColor.paragraph, fontSize: isSmall ? 14 : 15),
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            flex: 3,
            child: Text(
              value ?? '-',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: valueColor ?? AppColor.primary,
                fontSize: fontSize ?? (isSmall ? 14 : 15),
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
      case 'settlement':
        bgColor = AppColor.warning;
        label = t.paying;
      case 'processing':
        bgColor = AppColor.warning;
        label = t.processing;
      case 'completed':
        bgColor = AppColor.success;
        label = t.paid;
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
        label = t.paying;
    }

    return AppTag(text: label, fontSize: 14,);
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
    if (account == null || account.length < 4) return account ?? '-';
    return account.substring(account.length - 4);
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