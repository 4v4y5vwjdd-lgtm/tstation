import 'package:flutter/material.dart';

import 'package:deal/enums/preset_address_type.dart';
import 'package:deal/enums/supported_locale.dart';

import '../../models/map_address.dart';
import '../../models/translation.dart';
import '../../services/api.dart';

import 'component/preset_city_option_button.dart';

class PresetCitySelectionScreen extends StatefulWidget {
  const PresetCitySelectionScreen({
    super.key,
    required this.regionId,
    required this.max,
    required this.initialOptions,
    this.onChanged,
    this.onClosed,
  });

  final int regionId;

  /// Maximum amount of selection
  final int max;

  final List<PresetAddress> initialOptions;

  final Function(List<PresetAddress> options)? onChanged;
  final Function(List<PresetAddress> options)? onClosed;

  @override
  State<PresetCitySelectionScreen> createState() =>
      _PresetCitySelectionScreenState();
}

class _PresetCitySelectionScreenState extends State<PresetCitySelectionScreen> {
  final List<PresetAddress> _selectedOptions = [];

  Future<List<PresetAddress>> _fetchCity() {
    return Api().get(path: '/api/location/city/${widget.regionId}').then(
      (res) {
        List<PresetAddress> options = [];
        for (Map<String, dynamic> city in res.data?['city']) {
          options.add(
            PresetAddress(
                name: Translation.fromFieldName('name', city)
                    .get(SupportedLocale.zhHk),
                regionId: city['region_id'],
                cityId: city['id']),
          );
        }
        return options;
      },
    );
  }

  @override
  void initState() {
    _selectedOptions.addAll(widget.initialOptions);
    super.initState();
  }

  @override
  void dispose() {
    widget.onClosed?.call(_selectedOptions..clear());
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
