import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../../models/address.dart';
import '../../services/api.dart';
import 'preset_city_selection_screen.dart';

Logger _logger = GetIt.instance.get<Logger>();

class PresetProvinceDropdown extends StatefulWidget {
  const PresetProvinceDropdown({
    super.key,
    required this.max,
    required this.exitOnMax,
    required this.showCount,
    required this.forgetOnExit,
    this.onChanged,
  });

  /// Maximum amount of selection
  final int max;

  /// Should the option menu be closed automatically after the selected option count reaches [max]
  final bool exitOnMax;

  /// Whether to display the selected option count for each regions.
  final bool showCount;

  /// Do not remember the selected options
  final bool forgetOnExit;

  final void Function(List<PresetAddress> value)? onChanged;

  @override
  State<PresetProvinceDropdown> createState() => _PresetProvinceDropdownState();
}

class _PresetProvinceDropdownState extends State<PresetProvinceDropdown> {
  List<Map<String, dynamic>>? _countries;
  final List<PresetAddress> _selectedCities = [];

  int _getSelectedCount(int regionId) {
    return _selectedCities.where((e) => e.cityCode == regionId).length;
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Api().get(context: context, path: '/api/location/countries')?.then((res) {
        if (!res.success || res.data == null) {
          return;
        }

        try {
          setState(() {
            _countries = (res.data!['location'] as List).cast<Map<String, dynamic>>();
          });
        } on (NoSuchMethodError, TypeError) {
          _logger.e('Province query result dose not contains Hong Kong.');
        }
      });
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (_countries == null) return const Center(child: CircularProgressIndicator());

    return ListView(
      scrollDirection: Axis.horizontal,
      children: [
        for (var country in _countries!)
          Padding(
            padding: const EdgeInsets.all(4.0),
            child: TextButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => PresetCitySelectionScreen(
                      countryCode: country['id'],
                      max: widget.max,
                      initialOptions: _selectedCities,
                      onChanged: (options) {
                        if (options.length >= widget.max && widget.exitOnMax) {
                          Navigator.of(context).pop();
                        }

                        if (!widget.forgetOnExit) {
                          setState(() {
                            // No direct assignment to aviod shadow copy
                            _selectedCities
                              ..clear()
                              ..addAll(options);
                          });
                        }
                        widget.onChanged?.call(options);
                      },
                    ),
                  ),
                );
              },
              icon: const Icon(
                Icons.keyboard_arrow_down_outlined,
                size: 20,
              ),
              label: widget.showCount && _getSelectedCount(country['id']) > 0
                  ? Text('${country['name']['zh-Hant']} (${_getSelectedCount(country['id'])})')
                  : Text(country['name']['zh-Hant']),
            ),
          ),
      ],
    );
  }
}
