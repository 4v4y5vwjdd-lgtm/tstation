import 'package:flutter/material.dart';

import 'package:flow_builder/flow_builder.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import 'package:deal/services/google_map_api.dart';

import '../../../config/definition.dart';
import '../../../models/map_address.dart';
import '../../../screens/order/widgets/order_map/order_map.dart';
import '../../../utils/toast.dart' as toast;
import '../../../widgets/preset_address/preset_address_selection.dart';
import '../../../widgets/toggle_formfield.dart';
import '../models/new_order.dart';

import 'titled_form_field.dart';

final _msgLog = GetIt.instance.get<Logger>(instanceName: 'msgLogger');

class Page2Form extends StatefulWidget {
  const Page2Form({super.key, this.onPrevious, this.onEntered, this.onNext});

  final VoidCallback? onPrevious;
  final VoidCallback? onEntered;
  final VoidCallback? onNext;

  @override
  State<Page2Form> createState() => _Page2FormState();
}

class _Page2FormState extends State<Page2Form> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<OrderMapState> _mapKey = GlobalKey<OrderMapState>();
  final TextEditingController _locationController = TextEditingController();
  OrderAddress? _selectedAddress;
  bool _isFixedLocation = false;

  void _previousPressed() {
    widget.onPrevious?.call();
    context
        .flow<NewOrder>()
        .update((newOrder) => newOrder.copyWith(address: null, isArea: null));
    Navigator.of(context).pop();
  }

  void _nextPressed() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    widget.onNext?.call();
    context.flow<NewOrder>().complete((newOrder) =>
        newOrder.copyWith(address: _selectedAddress, isArea: _isFixedLocation));
  }

  @override
  void initState() {
    widget.onEntered?.call();
    super.initState();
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
            Container(
              height: 450,
              width: MediaQuery.of(context).size.width,
              padding: const EdgeInsets.all(8.0),
              child: OrderMap(
                key: _mapKey,
                onAddressChanged: (address) {
                  _msgLog.d(address.toString());

                  _selectedAddress = address;
                  _locationController.text = address.name;
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: PresetAddressSelection(
                onSelected: (address) {
                  textSearch(address.name).then((addresses) {
                    if (addresses.isEmpty) {
                      toast.warn('Address not found.');
                      _mapKey.currentState?.zoomCamera(-3.0);
                      return;
                    }

                    _mapKey.currentState?.moveCamera(
                        false,
                        addresses.first.latitude,
                        addresses.first.longitude,
                        16.0);
                  });

                  _selectedAddress = address;
                  _locationController.text = address.name;
                },
              ),
            ),
            TitledTextFormField.apad8(
              title: const Text('已選地點'),
              field: TextFormField(
                style: const TextStyle(color: AppColor.primary),
                readOnly: true,
                enabled: true,
                controller: _locationController,
                validator: (value) => value == '' ? '必填' : null,
              ),
            ),
            ToggleFormField(
              // title: const Text(
              //   '指定範圍 ',
              //   style: TextStyle(color: AppColor.primary),
              // ),
              title: const Text.rich(
                TextSpan(children: [
                  TextSpan(text: '指定範圍'),
                  TextSpan(
                    text: '\n任務地點要在範圍內才可申請',
                    style: TextStyle(color: AppColor.hint, fontSize: 11),
                  ),
                ]),
              ),
              initialValue: _isFixedLocation,
              onChanged: (value) => _isFixedLocation = value!,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: _previousPressed,
                  style: TextButton.styleFrom(foregroundColor: Colors.black),
                  child: const Text(
                    '上一頁',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                ElevatedButton(
                  onPressed: _nextPressed,
                  style: TextButton.styleFrom(foregroundColor: Colors.black),
                  child: const Text(
                    '提交',
                    style: TextStyle(color: Colors.white),
                  ),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }
}
