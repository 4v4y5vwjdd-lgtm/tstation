import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:http/http.dart' as http;

import '../../../../services/google_map_api.dart';
import '../../../../utils/toast.dart' as toast;

class PlaceSearchBox extends StatelessWidget {
  const PlaceSearchBox({
    super.key,
    required this.minListHeight,
    this.maxListHeight,
    this.onSelected,
  });

  /// The max height of the autocomplete suggestion list.
  final double minListHeight;

  /// The max height of the autocomplete suggestion list.
  final double? maxListHeight;
  final Function(GoogleAddress address)? onSelected;

  String _getDisplayString(GoogleAddress address) {
    return '${address.name}, ${address.formattedAddress}';
  }

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder is needed to make RawAutocomplete's autocomplete list to respect the parent width constraints.
    // See: https://stackoverflow.com/a/76134055
    return LayoutBuilder(builder: (context, constraints) {
      return RawAutocomplete<GoogleAddress>(
        optionsBuilder: (TextEditingValue textEditingValue) {
          return textSearch(textEditingValue.text).onError(
            (error, stackTrace) {
              if (error.runtimeType is TypeError) {
                // map key does not exists
                toast.info('Google 暫時未能提供服務');
                return [];
              }
              toast.info('未知的錯誤');
              return [];
            },
          );
        },
        displayStringForOption: _getDisplayString,
        fieldViewBuilder: (
          BuildContext context,
          TextEditingController textEditingController,
          FocusNode focusNode,
          VoidCallback onFieldSubmitted,
        ) {
          return TextFormField(
            controller: textEditingController,
            focusNode: focusNode,
            decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5.0)),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: textEditingController.clear,
                )),
            onFieldSubmitted: (String value) {
              onFieldSubmitted();
            },
          );
        },
        optionsViewBuilder: (BuildContext context,
            AutocompleteOnSelected<GoogleAddress> onSelected,
            Iterable<GoogleAddress> options) {
          return Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth,
                minHeight: 50.0,
                maxHeight: min(
                  options.length * minListHeight,
                  maxListHeight ?? MediaQuery.of(context).size.height,
                ),
              ),
              child: Material(
                elevation: 4.0,
                borderRadius: BorderRadius.circular(5.0),
                child: ListView.builder(
                  padding: const EdgeInsets.all(2.0),
                  itemCount: options.length,
                  itemBuilder: (BuildContext context, int index) {
                    final GoogleAddress option = options.elementAt(index);
                    return GestureDetector(
                      onTap: () => onSelected(option),
                      child: ListTile(
                        title: Text(
                          _getDisplayString(option),
                          style: const TextStyle(fontSize: 13.0),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        },
        onSelected: (option) => onSelected?.call(option),
      );
    });
  }
}
