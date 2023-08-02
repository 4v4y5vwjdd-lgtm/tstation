import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import 'package:deal/config/definition.dart';
import 'package:deal/models/map_address.dart';
import 'package:deal/services/api.dart';
import 'package:deal/widgets/preset_address/preset_region_screen.dart';

Logger _logger = GetIt.instance.get<Logger>();

class PresetProvinceScreen extends StatefulWidget {
  const PresetProvinceScreen({super.key, this.onSelected});

  final void Function(PresetAddress value)? onSelected;

  @override
  State<PresetProvinceScreen> createState() => _PresetProvinceScreenState();
}

class _PresetProvinceScreenState extends State<PresetProvinceScreen> {
  List<Map<String, dynamic>>? _regions;

  Future<Widget> _locationOptions() async {
    List regions =
        (await Api().get(path: '/api/location/cities')).data!['city'];
    Map<String, List<PresetAddress>> options = {};

    for (Map region in regions) {
      options[region['name']['en']] = ((region['cities'] as List).map((e) {
        return PresetAddress(name: e['name']['zh-Hant'], cityId: e['id']);
      }).toList());
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        for (var region in options.keys)
          Padding(
            padding: const EdgeInsets.all(4.0),
            child: DropdownButton<String>(
              hint: Text(regions
                  .where((e) => e['name']['en'] == region)
                  .first['name']['zh-Hant']),
              elevation: 0,
              iconEnabledColor: AppColor.primary,
              style: const TextStyle(color: AppColor.primary),
              underline: Container(
                height: 1.0,
                color: AppColor.primary,
              ),
              borderRadius: BorderRadius.circular(5.0),
              focusColor: Colors.transparent,
              // value: options[region]!.first.name,
              items: options[region]!
                  .map((e) => DropdownMenuItem<String>(
                      value: e.name, child: Text(e.name)))
                  .toList(),
              onChanged: (value) {
                widget.onSelected?.call(
                    options[region]!.firstWhere((el) => value == el.name));
              },
            ),
          )
      ],
    );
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
                  builder: (context) => PresetRegionScreen(provinceId: 1),
                ));
              },
              icon: Icon(Icons.arrow_drop_down),
              label: Text(region['name']['zh-Hant']),
            ),
          ),
      ],
    );
  }
}
