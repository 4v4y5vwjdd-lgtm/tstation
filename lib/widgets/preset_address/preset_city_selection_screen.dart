import 'package:flutter/material.dart';

import 'package:deal/enums/preset_address_type.dart';

import '../../models/translation.dart';
import '../../screens/order/models/preset_address_option.dart';
import '../../services/api.dart';

import 'component/preset_city_option_button.dart';

class PresetCitySelectionScreen extends StatefulWidget {
  const PresetCitySelectionScreen({
    super.key,
    required this.provinceId,
    required this.max,
    required this.exitOnMax,
    required this.initialOptions,
    this.onChanged,
    this.onClosed,
  });

  final int provinceId;

  /// Maximum amount of selection
  final int max;

  /// Should the option menu be closed automatically after the selected option count reaches [max]
  final bool exitOnMax;

  final List<PresetAddressOption> initialOptions;

  final Function(List<PresetAddressOption> options)? onChanged;
  final Function(List<PresetAddressOption> options)? onClosed;

  @override
  State<PresetCitySelectionScreen> createState() =>
      _PresetCitySelectionScreenState();
}

class _PresetCitySelectionScreenState extends State<PresetCitySelectionScreen> {
  List<PresetAddressOption> _selectedOptions = [];

  Future<List<PresetAddressOption>> _fetchCity() {
    return Api().get(path: '/api/location/city/${widget.provinceId}').then(
      (res) {
        List<PresetAddressOption> options = [];
        for (Map<String, dynamic> city in res.data?['city']) {
          options.add(
            PresetAddressOption(
              type: PresetAddressType.city,
              id: city['id'],
              name: Translation.fromFieldName('name', city),
            ),
          );
        }
        return options;
      },
    );
  }

  @override
  void initState() {
    _selectedOptions = widget.initialOptions;
    super.initState();
  }

  @override
  void dispose() {
    widget.onClosed?.call(_selectedOptions);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          elevation: 0.0,
          leading: IconButton(
            icon:
                const Icon(Icons.arrow_back_ios_outlined, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: const Text(
            '繼續',
            style: TextStyle(fontSize: 18.0, color: Colors.white),
          ),
        ),
        body: FutureBuilder(
          future: _fetchCity(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              return ListView(
                children: [
                  for (var option in snapshot.data!)
                    PresetCityOptionButton(
                      option: option,
                      isSelected: _selectedOptions.contains(option),
                      canSelect: (isSelected) =>
                          isSelected || _selectedOptions.length < widget.max,
                      onPressed: (isSelected, option) {
                        if (isSelected) {
                          _selectedOptions.add(option);
                        } else {
                          _selectedOptions.remove(option);
                        }

                        widget.onChanged?.call(_selectedOptions);

                        if (_selectedOptions.length >= widget.max &&
                            widget.exitOnMax) {
                          Navigator.of(context).pop();
                        }
                      },
                    )
                ],
              );
            } else {
              return const CircularProgressIndicator();
            }
          },
        ));
  }
}
