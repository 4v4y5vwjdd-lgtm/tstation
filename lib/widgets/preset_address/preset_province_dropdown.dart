import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import 'package:deal/models/map_address.dart';
import 'package:deal/services/api.dart';
import 'package:deal/widgets/preset_address/preset_city_selection_screen.dart';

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
  List<Map<String, dynamic>>? _regions;
  final List<PresetAddress> _selectedCities = [];

  int _getSelectedCount(int regionId) {
    return _selectedCities.where((e) => e.regionId == regionId).length;
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Api().get(path: '/api/location/provinces').then((res) {
        if (!res.success || res.data == null) {
          return;
        }

        try {
          setState(() {
            _regions = ((res.data!['province'] as List)
                    .where((e) => e['name']['en'] == 'Hong Kong')
                    .toList()
                    .firstOrNull?['regions'] as List)
                .cast<Map<String, dynamic>>();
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
    if (_regions == null) return const CircularProgressIndicator();

    return ListView(
      scrollDirection: Axis.horizontal,
      children: [
        for (var region in _regions!)
          Padding(
            padding: const EdgeInsets.all(4.0),
            child: TextButton.icon(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => PresetCitySelectionScreen(
                    regionId: region['id'],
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
                ));
              },
              icon: const Icon(Icons.arrow_drop_down),
              label: widget.showCount && _getSelectedCount(region['id']) > 0
                  ? Text(
                      '${region['name']['zh-Hant']} (${_getSelectedCount(region['id'])})')
                  : Text(region['name']['zh-Hant']),
            ),
          ),
      ],
    );
  }
}
