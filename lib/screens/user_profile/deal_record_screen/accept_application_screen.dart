import 'package:flutter/material.dart';

import '../../../config/definition.dart';
import '../../../models/order.dart';
import '../../../styles/scroll_behavior.dart';
import '../../order/view_order_screen.dart';
import '../widgets/deal_record.dart';

import 'created_deal_screen.dart';

class AcceptApplicationScreen extends StatefulWidget {
  final Order order;
  const AcceptApplicationScreen({super.key, required this.order});

  @override
  State<AcceptApplicationScreen> createState() =>
      _AcceptApplicationScreenState();
}

class _AcceptApplicationScreenState extends State<AcceptApplicationScreen> {
  bool _aliPay = false;
  bool _wechatPay = false;
  final GlobalKey<FormState> _formKey = GlobalKey();
  final GlobalKey<FormFieldState> _toggleFieldKey = GlobalKey();
  bool validate = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Image.asset(
          'assets/images/icon_100.png',
          width: 40,
          height: 40,
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color.fromRGBO(255, 255, 255, 1),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.18),
                        spreadRadius: 1,
                        blurRadius: 2,
                        offset: const Offset(0, 0),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(
                          '任務資料',
                          style: TextStyle(
                            fontSize: 18,
                          ),
                        ),
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width * 0.9,
                        height: 1.2,
                        color: AppColor.primary,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: DealRecord(
                          deal: widget.order,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>
                                    ViewOrderScreen(order: widget.order),
                              ),
                            );
                          },
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color.fromRGBO(255, 255, 255, 1),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.18),
                        spreadRadius: 1,
                        blurRadius: 2,
                        offset: const Offset(0, 0),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(10),
                        child: Text(
                          '你選的做Deal者',
                          style: TextStyle(
                            fontSize: 18,
                          ),
                        ),
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width * 0.9,
                        height: 1.2,
                        color: AppColor.primary,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.28,
                              child: const CircleAvatar(
                                radius: 50.0,
                                backgroundImage: AssetImage(
                                    'assets/images/default_avatar.png'),
                              ),
                            ),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text('用戶名稱：'),
                                    Text(
                                      'User1234',
                                      style: TextStyle(color: AppColor.primary),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    Text('用戶稱謂：'),
                                    Text(
                                      '先生',
                                      style: TextStyle(color: AppColor.primary),
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: 10,
                                ),
                                Text(
                                  '將會為你完成任務!',
                                  style: TextStyle(color: AppColor.primary),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color.fromRGBO(255, 255, 255, 1),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.18),
                        spreadRadius: 1,
                        blurRadius: 2,
                        offset: const Offset(0, 0),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(10),
                        child: Text(
                          '請選擇任務費付款方式：',
                          style: TextStyle(
                            fontSize: 18,
                          ),
                        ),
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width * 0.9,
                        height: 1.2,
                        color: AppColor.primary,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 15.0),
                        child: Text(
                          'HKD\$${widget.order.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 23,
                            letterSpacing: 0.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Form(
                        key: _formKey,
                        child: FormField(
                          key: _toggleFieldKey,
                          initialValue: false,
                          validator: (value) {
                            if (value == false) {
                              return '請選擇付款方式';
                            }
                            return null;
                          },
                          builder: (FormFieldState<bool> field) {
                            return InputDecorator(
                              decoration: InputDecoration(
                                isCollapsed: true,
                                border: InputBorder.none,
                                errorBorder: InputBorder.none,
                                error: !validate
                                    ? Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                            10, 0, 0, 10),
                                        child: Text(
                                          field.errorText ?? '',
                                          style: const TextStyle(
                                            color: Colors.red,
                                            fontWeight: FontWeight.w500,
                                            fontSize: 14,
                                          ),
                                        ),
                                      )
                                    : null,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  TextButton(
                                    onPressed: () {
                                      setState(() {
                                        validate = true;
                                        _wechatPay = false;
                                        _aliPay = true;
                                        field.didChange(true);
                                      });
                                    },
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 15),
                                      splashFactory: NoSplash.splashFactory,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: Container(
                                      height: 100,
                                      width: 115,
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        border: Border.all(
                                          color: !validate
                                              ? Colors.red
                                              : _aliPay
                                                  ? AppColor.primary
                                                  : AppColor.paragraph
                                                      .withOpacity(0.2),
                                          width: 1,
                                        ),
                                      ),
                                      child: Image.asset(
                                        'assets/images/alipay.png',
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      setState(() {
                                        validate = true;
                                        _aliPay = false;
                                        _wechatPay = true;
                                        field.didChange(true);
                                      });
                                    },
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 15),
                                      splashFactory: NoSplash.splashFactory,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: Container(
                                      height: 100,
                                      width: 115,
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        border: Border.all(
                                          color: !validate
                                              ? Colors.red
                                              : _wechatPay
                                                  ? AppColor.primary
                                                  : AppColor.paragraph
                                                      .withOpacity(0.2),
                                          width: 1,
                                        ),
                                      ),
                                      child: Image.asset(
                                        'assets/images/wechatpay.jpg',
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) {
                      setState(() {
                        validate = false;
                      });
                      return;
                    }
                    Order.waitingDeal(id: widget.order.id);
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) =>
                            const CreatedDealScreen(tabindex: 2),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    fixedSize: Size(MediaQuery.of(context).size.width, 20),
                  ),
                  child: const Text(
                    '繼續',
                    style: TextStyle(color: Colors.white),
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
