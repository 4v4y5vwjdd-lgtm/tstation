import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../enums/network_status.dart';
import '../../../enums/payment_type.dart';
import '../../../models/payment.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/network.dart';
import '../../../widgets/navigation.dart';
import '../../../widgets/network_aware.dart';
import 'widget/payment_record.dart';

class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({super.key});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 3,
    vsync: this,
  );
  late final PageController _pageController = PageController(
    initialPage: 0,
  );

  List<Payment> _payments = [];
  int _currentPage = 0;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      print(await User.fetchPaymentHistory(PaymentType.pay));
      _payments = await User.fetchPaymentHistory(PaymentType.pay);
      setState(() {});
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return CustomWillPopScope(
      onWillPop: () async {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => DealAppLayout(index: 4),
          ),
          (route) => false,
        );
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          elevation: 0.0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => DealAppLayout(index: 4),
                ),
                (route) => false,
              );
            },
          ),
          title: const Text(
            '款項紀錄',
            style: TextStyle(fontSize: 18.0, color: Colors.white),
          ),
          centerTitle: true,
        ),
        body: ScrollConfiguration(
          behavior: DisableScrollGlow(),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  width: MediaQuery.of(context).size.width,
                  height: 40,
                  alignment: Alignment.center,
                  color: Colors.grey.shade100,
                  child: TabBar(
                    controller: _tabController,
                    indicatorColor: AppColor.secondary,
                    tabAlignment: TabAlignment.fill,
                    tabs: [
                      Tab(
                        child: Text(
                          '付款',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColor.paragraph,
                          ),
                        ),
                      ),
                      Tab(
                        child: Text(
                          '收款',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColor.paragraph,
                          ),
                        ),
                      ),
                      Tab(
                        child: Text(
                          '退款',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColor.paragraph,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                StreamProvider<NetworkStatus>(
                  create: (context) => NetworkStatusService.instance.myStream,
                  initialData: NetworkStatus.online,
                  child: NetworkAware(
                    onlineChild: ExpandablePageView(
                      pageSnapping: true,
                      onPageChanged: (value) {
                        // For page snapping -> avoid animate to 2 tabs away from current page on 1 swipe
                        setState(() {
                          _currentPage = value;
                          _tabController.animateTo(
                            _currentPage,
                            duration: const Duration(
                              milliseconds: 300,
                            ),
                          );
                        });
                      },
                      scrollBehavior: DisableScrollGlow(),
                      controller: _pageController,
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.9 - 40,
                          width: MediaQuery.of(context).size.width,
                          child: ListView.builder(
                            itemCount: _payments.length,
                            itemBuilder: (context, index) {
                              Payment payment = _payments[index];
                              return PaymentRecord(payment: payment);
                            },
                          ),
                        )
                      ],
                    ),
                    offlineChild: Container(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
