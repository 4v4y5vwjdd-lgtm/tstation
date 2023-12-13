import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/address.dart';
import '../services/google_map_api.dart';
import '../utils/location.dart';
import '../utils/toast.dart';

class PlaceSearchBox extends StatelessWidget {
  const PlaceSearchBox({
    super.key,
    required this.minListHeight,
    this.maxListHeight,
    this.textEditingController,
    this.focusNode,
    this.backgroundColor,
    this.decoration,
    this.onSelected,
    this.onCleared,
    required this.type,
  });

  /// The min height of the autocomplete suggestion list.
  final double minListHeight;

  /// The max height of the autocomplete suggestion list.
  final double? maxListHeight;
  final TextEditingController? textEditingController;
  final FocusNode? focusNode;
  final Color? backgroundColor;
  final InputDecoration? decoration;
  final Function(Address address)? onSelected;
  final Type type;

  final VoidCallback? onCleared;
  String _getDisplayString(Address address) {
    if (address.runtimeType == MapAddress) {
      return '${address.name}, ${(address as MapAddress).formattedAddress}';
    } else {
      return '${address.name}';
    }
  }

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder is needed to make RawAutocomplete's autocomplete list to respect the parent width constraints.
    // See: https://stackoverflow.com/a/76134055
    return LayoutBuilder(builder: (context, constraints) {
      return RawAutocomplete<Address>(
        optionsBuilder: (TextEditingValue textEditingValue) {
          if (type == MapAddress) {
            return textSearch(
              textEditingValue.text,
              language: Localizations.localeOf(context).toString(),
            ).onError(
              (error, stackTrace) {
                if (error.runtimeType is TypeError) {
                  // map key does not exists
                  AppToast.info(L10n.of(context)!.googleServiceException);
                  return [];
                }
                AppToast.info(L10n.of(context)!.unknownError);
                return [];
              },
            );
          } else {
            return locationSearchAutoComplete(
              context,
              textEditingValue.text,
            );
          }
        },
        textEditingController: textEditingController,
        focusNode: focusNode,
        onSelected: (option) => onSelected?.call(option),
        displayStringForOption: _getDisplayString,
        fieldViewBuilder: (
          BuildContext context,
          TextEditingController textEditingController,
          FocusNode focusNode,
          VoidCallback onFieldSubmitted,
        ) {
          return Container(
            color: backgroundColor ?? Colors.white,
            height: 35.0,
            child: TextFormField(
              controller: textEditingController,
              focusNode: focusNode,
              style: const TextStyle(fontSize: 14),
              decoration: decoration ??
                  InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 6.0,
                      horizontal: 15.0,
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(5.0)),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        textEditingController.clear();
                        onCleared?.call();
                      },
                    ),
                    hintText: L10n.of(context)!.searchLocation,
                    hintStyle: const TextStyle(
                      fontSize: 14,
                    ),
                  ),
              onFieldSubmitted: (String value) {
                onFieldSubmitted();
              },
            ),
          );
        },
        optionsViewBuilder:
            (BuildContext context, AutocompleteOnSelected<Address> onSelected, Iterable<Address> options) {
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
                    final Address option = options.elementAt(index);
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
      );
    });
  }
}
