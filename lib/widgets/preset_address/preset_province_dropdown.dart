import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import 'package:deal/config/definition.dart';
import 'package:deal/models/map_address.dart';
import 'package:deal/screens/order/models/preset_address_option.dart';
import 'package:deal/services/api.dart';
import 'package:deal/widgets/preset_address/preset_city_selection_screen.dart';

Logger _logger = GetIt.instance.get<Logger>();

class PresetProvinceDropdown extends StatefulWidget {
  const PresetProvinceDropdown({
    super.key,
    required this.exitOnMax,
    required this.selectionCount,
    this.onChanged,
  });

  /// Should the option menu be closed automatically after the selected option count reaches [max]
  final bool exitOnMax;

  /// Whether to display the selected option count for each regions.
  final bool selectionCount;

  final void Function(List<PresetAddressOption> value)? onChanged;

  @override
  State<PresetProvinceDropdown> createState() => _PresetProvinceDropdownState();
}

class _PresetProvinceDropdownState extends State<PresetProvinceDropdown> {
  List<Map<String, dynamic>>? _regions;
  List<PresetAddressOption> _selectedCities = [];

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
                    provinceId: region['id'],
                    max: 3,
                    exitOnMax: widget.exitOnMax,
                    initialOptions: _selectedCities,
                    onChanged: (options) {
                      _selectedCities = options;
                      widget.onChanged?.call(options);
                    },
                  ),
                ));
              },
              icon: widget.selectionCount ||
                      _selectedCities.where((e) => false).isEmpty
                  ? const Icon(Icons.arrow_drop_down)
                  : Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Text('3'),
                    ), // TODO
              label: Text(region['name']['zh-Hant']),
            ),
          ),
      ],
    );
  }
}
