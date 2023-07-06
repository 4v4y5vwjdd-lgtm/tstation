import 'package:deal/config/definition.dart';
import 'package:deal/screens/order/widgets/order_map/order_map.dart';
import 'package:flow_builder/flow_builder.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../services/location.dart';
import '../../../widgets/toggle_formfield.dart';
import '../models/new_order.dart';
import 'order_map/location_selection.dart';
import 'titled_form_field.dart';

class Page2Form extends StatefulWidget {
  const Page2Form({super.key});

  @override
  State<Page2Form> createState() => _Page2FormState();
}

class _Page2FormState extends State<Page2Form> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<OrderMapState> _mapKey = GlobalKey<OrderMapState>();
  final TextEditingController _locationController = TextEditingController();
  bool _isFixedLocation = true;

  void _nextPressed() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    context.flow<NewOrder>().update((newOrder) => newOrder.copyWith());
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: LocationSelection(
                onSelected: (value) {
                  _mapKey.currentState?.input(value);
                },
              ),
            ),
            Container(
                height: 450,
                width: MediaQuery.of(context).size.width,
                padding: const EdgeInsets.all(8.0),
                child: OrderMap(
                  key: _mapKey,
                  onAddressChanged: (address) {
                    _locationController.text = address.name;
                  },
                )),
            TitledTextFormField.apad8(
              title: Text('已選地點'),
              field: TextFormField(
                controller: _locationController,
                style: const TextStyle(color: AppColor.primary),
                readOnly: true,
                enabled: true,
              ),
            ),
            ToggleFormField(
              title: Text(
                '指定範圍 ',
                style: TextStyle(color: AppColor.primary),
              ),
              initialValue: _isFixedLocation,
              onChanged: (value) => _isFixedLocation = value!,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: Navigator.of(context).pop,
                  style: TextButton.styleFrom(foregroundColor: Colors.black),
                  child: Text('上一頁'),
                ),
                ElevatedButton(
                  onPressed: _nextPressed,
                  style: TextButton.styleFrom(foregroundColor: Colors.black),
                  child: Text('下一步'),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }
}
