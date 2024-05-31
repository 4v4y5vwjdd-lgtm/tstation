import 'package:flutter/material.dart';

import '../../../config/definition.dart';
import '../../../enums/page_component.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../widgets/layout_box.dart';

class PaymentProcessDetailScreen extends StatelessWidget {
  const PaymentProcessDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
        title: Text(
          Global.settings['payment_page'][PageComponent.title]?.get(AppLocalization.currentLocale!) ?? '',
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: LayoutBox(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            Global.settings['payment_page'][PageComponent.details]
                                    ?.get(AppLocalization.currentLocale!) ??
                                '',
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
