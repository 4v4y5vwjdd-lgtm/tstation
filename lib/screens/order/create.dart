import 'package:flutter/material.dart';

import 'package:deal/screens/order/widgets/content_form.dart';
import '../../screens/order/widgets/titled_form_field.dart';
import '../../styles/input_decoration.dart';

class CreateOrderScreen extends StatelessWidget {
  const CreateOrderScreen({super.key});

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
        scrollDirection: Axis.vertical,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Text(
                'CREATE',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const ContentForm(),
            ],
          ),
        ),
      ),
    );
  }
}
