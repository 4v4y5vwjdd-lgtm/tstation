import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

import '../../../models/not_completed.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../widgets/layout_box.dart';
import 'reply_screen.dart';

class CustomerSupportScreen extends StatelessWidget {
  final Order order;
  final Partner partner;
  final bool isOwner;
  const CustomerSupportScreen({
    super.key,
    required this.order,
    required this.partner,
    required this.isOwner,
  });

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
          '客服調解',
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.87,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  LayoutBox(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
                      child: Column(
                        children: [
                          Text(
                            '申請客服審核和調解此任務的爭議。 請注意，在過程中客服會與您聯繫。',
                            style: TextStyle(
                              color: AppColor.title,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: MediaQuery.of(context).size.width * 0.8,
                    margin: const EdgeInsets.only(bottom: 30),
                    child: FloatingActionButton.extended(
                      heroTag: null,
                      elevation: 0,
                      highlightElevation: 0,
                      backgroundColor: AppColor.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                      label: const Text(
                        '確認遞交',
                        style: TextStyle(color: Colors.white),
                      ),
                      onPressed: () async {
                        await NotCompleted.requestCustomerSupport(
                          order.id,
                        ).then(
                          (record) {
                            Navigator.of(context).pop();
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (context) => ReplyScreen(
                                  order: order,
                                  partner: partner,
                                  payment: order.payment,
                                  notCompleted: record!,
                                  isOwner: isOwner,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
