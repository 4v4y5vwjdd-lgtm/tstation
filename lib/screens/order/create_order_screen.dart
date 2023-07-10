import 'package:flutter/material.dart';

import 'package:flow_builder/flow_builder.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../services/api.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            Navigator.popUntil(context, ModalRoute.withName('/'));
          },
        ),
        // actions: [],
      ),
      body: FlowBuilder<NewOrder>(
        state: _flowState,
        onGeneratePages: (order, pages) {
          return [
            const MaterialPage(child: Page1Form()),
            if (order.isPage1Filled()) const MaterialPage(child: Page2Form()),
          ];
        },
        onComplete: (order) {
          context.loaderOverlay.show();
          Api()
              .post(
                  path: '/api/order',
                  payload: order.toJson()
                    ..removeWhere((key, value) => value == null))
              .then((res) {
            context.loaderOverlay.hide();

            if (res.success) {
              Navigator.of(context).popUntil((route) => route.isFirst);
            } else {
              print(res.data);
              setState(() {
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
