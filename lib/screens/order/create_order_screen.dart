import 'package:flow_builder/flow_builder.dart';
import 'package:flutter/material.dart';

import 'models/new_order.dart';
import 'widgets/page1_form.dart';
import 'widgets/page2_form.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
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
        actions: [],
      ),
      body: FlowBuilder<NewOrder>(
        state: const NewOrder(),
        onGeneratePages: (order, pages) {
          return [
            const MaterialPage(child: Page1Form()),
            if (order.isPage1Filled()) const MaterialPage(child: Page2Form()),
          ];
        },
      ),
    );
  }
}
