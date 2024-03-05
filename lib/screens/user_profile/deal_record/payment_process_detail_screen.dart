import 'package:flutter/material.dart';

import '../../../config/definition.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../widgets/layout_box.dart';

class PaymentProcessDetailScreen extends StatelessWidget {
  const PaymentProcessDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final egCommission = (50 * (double.parse(Global.commissionPercentage!) / 100));
    final egCommissionText = egCommission.toStringAsFixed(egCommission.truncateToDouble() == egCommission ? 0 : 1);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: const Text(
          '費用細明',
          style: TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: LayoutBox(
              title: '費用',
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          '• 發佈任務是免費。',
                          style: TextStyle(
                            color: AppColor.title,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 15,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '• 當發單者接受某用戶進行任務時，發單者需要支付該任務費和平台費。而平台會代保管該筆款項，直到任務確認完成後支付任務費給接單者。',
                            style: TextStyle(
                              color: AppColor.title,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 15,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '• 如任務未能完成，該任務費和平台費會退回給發單者。',
                            style: TextStyle(
                              color: AppColor.title,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 15,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '• 平台費是按每個任務金額收取發單者${Global.commissionPercentage}%作為營運平台支出。',
                            style: TextStyle(
                              color: AppColor.title,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '例：任務金額是\$50，即平台費是\$$egCommissionText',
                            style: TextStyle(
                              color: AppColor.title,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
