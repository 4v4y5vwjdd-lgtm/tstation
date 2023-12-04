import 'package:flutter/material.dart';

import '../../enums/supported_locale.dart';
import '../../models/address.dart';
import '../../models/translation.dart';
import '../../services/api.dart';

import 'component/preset_city_option_button.dart';

class PresetCitySelectionScreen extends StatefulWidget {
  const PresetCitySelectionScreen({
    super.key,
    required this.countryCode,
    required this.max,
    required this.initialOptions,
    this.onChanged,
    this.onClosed,
  });

  final int countryCode;

  /// Maximum amount of selection
  final int max;

  final List<PresetAddress> initialOptions;

  final Function(List<PresetAddress> options)? onChanged;
  final Function(List<PresetAddress> options)? onClosed;

  @override
  State<PresetCitySelectionScreen> createState() => _PresetCitySelectionScreenState();
}

class _PresetCitySelectionScreenState extends State<PresetCitySelectionScreen> {
  final List<PresetAddress> _selectedOptions = [];

  Future<List<dynamic>?> _fetchCity() async {
    var locationTypes = ['provinces', 'cities', 'areas', 'streets'];

    for (var locationType in locationTypes) {
      var res = await Api().get(
        path: '/api/location/$locationType',
        queries: {
          'country_code': widget.countryCode.toString(),
        },
      );
      if (res?.data?['location'].isNotEmpty) {
        return res?.data?['location']
            .where(
              (city) => city['name'] != null,
            )
            .map(
              (city) => PresetAddress(
                name: Translation.fromFieldName('name', city).get(SupportedLocale.zhHk),
                countryCode: int.tryParse(city['country_code']),
                provinceCode:
                    int.tryParse(locationType == 'provinces' ? city['code'] : city['province_code'] ?? 'null'),
                cityCode: int.tryParse(locationType == 'cities' ? city['code'] : city['city_code'] ?? 'null'),
                areaCode: int.tryParse(locationType == 'areas' ? city['code'] : city['area_code'] ?? 'null'),
                streetCode: int.tryParse(locationType == 'streets' ? city['code'] : 'null'),
              ),
            )
            .toList();
      }
    }
    return null;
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
          icon: const Icon(Icons.arrow_back_ios_outlined, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          '選擇區域',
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
                    canSelect: (isSelected) => isSelected || _selectedOptions.length < widget.max,
                    onPressed: (isSelected, option) {
                      if (isSelected) {
                        _selectedOptions.add(option);
                      } else {
                        _selectedOptions.remove(option);
                      }

                      print(_selectedOptions.first.cityCode);

                      widget.onChanged?.call(_selectedOptions);
                    },
                  )
              ],
            );
          } else {
            return const CircularProgressIndicator();
          }
        },
      ),
    );
  }
}
