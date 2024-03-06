import 'package:flutter/material.dart';

import '../../../../config/definition.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/payment_method.dart';
import '../../../../models/translation.dart';
import '../../../../styles/color.dart';

class PaymentMethodScreen extends StatefulWidget {
  final Function(PaymentMethod method) onSubmitted;
  final int? initialValue;
  const PaymentMethodScreen({
    super.key,
    required this.onSubmitted,
    this.initialValue,
  });

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  List<PaymentMethod> methods = [];
  PaymentMethod? _value;
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      methods.addAll(await PaymentMethod.fetch());
      _value = methods.where((e) => e.id == widget.initialValue).firstOrNull;
      setState(() {});
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Align(
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          width: 300,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 20.0),
            child: FloatingActionButton.extended(
              // Disable scaling animation
              heroTag: null,
              elevation: 0,
              highlightElevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
              backgroundColor: AppColor.primary,
              onPressed: () async {
                if (_value != null) {
                  widget.onSubmitted.call(_value!);
                }
                Navigator.of(context).pop();
              },
              label: Text(
                L10n.of(context)!.confirm,
                style: const TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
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
          L10n.of(context)!.selectPaymentMethod,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ListView.builder(
          itemCount: methods.length,
          itemBuilder: (context, index) {
            Translation name = methods[index].name;
            print(name.en.replaceAll(RegExp(r' '), '').toLowerCase());
            return ListTile(
              dense: true,
              visualDensity: const VisualDensity(
                vertical: -2,
              ),
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/${name.en.replaceAll(RegExp(r' '), '').toLowerCase()}.png',
                    height: 15,
                    errorBuilder: (context, error, stackTrace) => Image.asset(
                      'assets/images/${name.en.replaceAll(RegExp(r' '), '').toLowerCase()}.jpg',
                      height: 15,
                    ),
                  ),
                  const SizedBox(
                    width: 5,
                  ),
                  Text(
                    name.get(AppLocalization.currentLocale!),
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColor.title,
                    ),
                  ),
                ],
              ),
              onTap: () {
                setState(() {
                  _value = methods[index];
                });
              },
              trailing: Radio<PaymentMethod>(
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                activeColor: AppColor.primary,
                value: methods[index],
                groupValue: _value,
                onChanged: (PaymentMethod? value) {
                  setState(() {
                    _value = value;
                  });
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
