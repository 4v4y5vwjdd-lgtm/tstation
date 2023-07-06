import 'package:deal/config/definition.dart';
import 'package:deal/services/api.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class LocationSelection extends StatefulWidget {
  const LocationSelection({super.key, this.onSelected});

  final void Function(String value)? onSelected;

  @override
  State<LocationSelection> createState() => _LocationSelectionState();
}

class _LocationSelectionState extends State<LocationSelection> {
  Future<Widget> _locationOptions() async {
    List cities = (await Api().get(path: '/api/location/places')).data!['city'];
    List<List<String>> options = [];

    for (Map city in cities) {
      options.add((city['places'] as List)
          .map((e) => e['name']['zh-Hant'] as String)
          .toList());
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        for (var items in options)
          Padding(
            padding: const EdgeInsets.all(4.0),
            child: DropdownButton<String>(
              elevation: 0,
              iconEnabledColor: AppColor.primary,
              style: const TextStyle(color: AppColor.primary),
              underline: Container(
                height: 1.0,
                color: AppColor.primary,
              ),
              borderRadius: BorderRadius.circular(5.0),
              focusColor: Colors.transparent,
              value: items.first,
              items: items
                  .map(
                      (e) => DropdownMenuItem<String>(value: e, child: Text(e)))
                  .toList(),
              onChanged: (value) {
                widget.onSelected?.call(value!);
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
