import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import 'package:deal/services/google_map_api.dart';

import '../../config/definition.dart';
import '../../models/map_address.dart';
import '../../services/api.dart';
import '../../utils/toast.dart' as toast;
import '../../widgets/preset_address/preset_address_selection.dart';
import '../../widgets/toggle_formfield.dart';

import 'models/new_order.dart';
import 'widgets/order_map/order_map.dart';
import 'widgets/titled_form_field.dart';

final _msgLog = GetIt.instance.get<Logger>(instanceName: 'msgLogger');

class AddressSelectionScreen extends StatefulWidget {
  const AddressSelectionScreen({super.key, required this.order});

  final NewOrder order;

  @override
  State<AddressSelectionScreen> createState() => _AddressSelectionScreenState();
}

class _AddressSelectionScreenState extends State<AddressSelectionScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<OrderMapState> _mapKey = GlobalKey<OrderMapState>();
  final TextEditingController _locationController = TextEditingController();
  OrderAddress? _selectedAddress;
  bool _isFixedLocation = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_outlined, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          '選擇任務地區或搜尋地點',
          style: TextStyle(fontSize: 18.0, color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(8.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: PresetAddressSelection(
                  onSelected: (address) {
                    textSearch(address.name).then((addresses) {
                      if (addresses.isEmpty) {
                        toast.warn('Address not found.');
                        _mapKey.currentState?.zoomCamera(-3.7);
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
              TitledTextFormField.apad12(
                title: const Text('已選地點'),
                field: TextFormField(
                  style: const TextStyle(color: AppColor.primary),
                  decoration: const InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      errorBorder: UnderlineInputBorder(),
                      hintText: '尚未選擇任務地址',
                      hintStyle: TextStyle(color: Colors.grey)),
                  readOnly: true,
                  enabled: true,
                  controller: _locationController,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: (value) => value == '' ? '必填' : null,
                ),
                spacing: 0.0,
              ),
              ToggleFormField(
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
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(foregroundColor: Colors.black),
                    child: const Text(
                      '上一頁',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (!_formKey.currentState!.validate()) return;

                      Api()
                          .post(
                              path: '/api/order',
                              payload: widget.order
                                  .copyWith(
                                    // isArea: !_isFixedLocation,
                                    address: _selectedAddress,
                                  )
                                  .toJson()
                                ..removeWhere((k, v) => v == null))
                          .then((res) {
                        context.loaderOverlay.hide();

                        if (res.success) {
                          Navigator.of(context)
                              .popUntil((route) => route.isFirst);
                        } else {
                          toast.warn(res.message);
                        }
                      }).onError((error, stackTrace) {
                        context.loaderOverlay.hide();
                      });
                    },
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
      ),
    );
  }
}
