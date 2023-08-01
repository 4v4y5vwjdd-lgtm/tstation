import 'package:flutter/material.dart';

import 'package:flow_builder/flow_builder.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../services/api.dart';
import '../../utils/toast.dart' as toast;

import 'models/new_order.dart';
import 'widgets/page1_form.dart';
import 'widgets/page2_form.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  NewOrder _flowState = const NewOrder();
  int _targetPage = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () {
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
        title: const Text('建立任務',
            style: TextStyle(fontSize: 18.0, color: Colors.white)),
      ),
      body: FlowBuilder<NewOrder>(
        state: _flowState,
        onGeneratePages: (order, pages) {
          return [
            MaterialPage(
                child: Page1Form(
              onEntered: () => _targetPage = 1,
              onNext: () => _targetPage = 2,
            )),
            if (order.isPage1Filled() && _targetPage == 2)
              MaterialPage(
                  child: Page2Form(
                onPrevious: () => _targetPage = 1,
                onEntered: () => _targetPage = 2,
                onNext: () => _targetPage = 2,
              )),
          ];
        },
        onComplete: (order) {
          context.loaderOverlay.show();
          Api()
              .post(
                  path: '/api/order',
                  payload: order.toJson()..removeWhere((k, v) => v == null))
              .then((res) {
            context.loaderOverlay.hide();

            if (res.success) {
              Navigator.of(context).popUntil((route) => route.isFirst);
            } else {
              setState(() {
                toast.warn(res.message);
                _flowState = order;
              });
            }
          }).onError((error, stackTrace) {
            context.loaderOverlay.hide();

            setState(() {
              _flowState = order;
            });
          });
        },
      ),
    );
  }
}
