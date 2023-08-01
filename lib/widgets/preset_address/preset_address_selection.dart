import 'package:flutter/material.dart';

import 'package:deal/config/definition.dart';
import 'package:deal/models/map_address.dart';
import 'package:deal/services/api.dart';

class PresetAddressSelection extends StatefulWidget {
  const PresetAddressSelection({super.key, this.onSelected});

  final void Function(PresetAddress value)? onSelected;

  @override
  State<PresetAddressSelection> createState() => _PresetAddressSelectionState();
}

class _PresetAddressSelectionState extends State<PresetAddressSelection> {
  Future<Widget> _locationOptions() async {
    List regions =
        (await Api().get(path: '/api/location/places')).data!['city'];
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
  Widget build(BuildContext context) {
    return FutureBuilder(
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            if (snapshot.hasError) {
              return Text('Error: ${snapshot.error}');
            }
            return snapshot.data!;
          } else {
            return const CircularProgressIndicator();
          }
        },
        future: _locationOptions());
  }
}
