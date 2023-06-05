import 'package:flutter/material.dart';

import 'widgets/page1_form.dart';

class CreateOrderScreen extends StatelessWidget {
  CreateOrderScreen({super.key});

  final p1FormKey = GlobalKey<FormState>();
  final p2FormKey = GlobalKey<FormState>();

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
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Text(
                'CREATE',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              Page1Form(
                formKey: p1FormKey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
