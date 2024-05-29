import 'dart:math';

import 'package:flutter/material.dart';

import '../config/definition.dart';
import '../enums/preset_address_type.dart';
import '../exceptions/google_map_api_disabled_exception.dart';
import '../l10n/l10n.dart';
import '../models/address.dart';
import '../services/google_map_api.dart';
import '../styles/scroll_behavior.dart';
import '../utils/location.dart';
import '../utils/toast.dart';

/// Search text field with auto complete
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
    this.onChange,
    required this.type,
    this.autoFocus = false,
    this.initialValue,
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
  final Function(String value)? onChange;
  final Type type;
  final bool autoFocus;
  final Address? initialValue;

  final VoidCallback? onCleared;
  String _getDisplayString(Address address) {
    if (address.runtimeType == MapAddress) {
      return '${address.name}, ${(address as MapAddress).formattedAddress}';
    } else if (address is PresetAddress) {
      return address.name.get(AppLocalization.currentLocale!);
    } else {
      return '${address.name}';
    }
  }

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder is needed to make RawAutocomplete's autocomplete list to respect the parent width raints.
    // See: https://stackoverflow.com/a/76134055
    return LayoutBuilder(builder: (context, raints) {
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
                if (error.runtimeType is GoogleMapApiDisabledException) {
                  AppToast.alert(L10n.of(context)!.googleServiceException);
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
              PresetAddressType.street,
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
          if (initialValue != null) {
            textEditingController.text = _getDisplayString(initialValue!);
            onSelected?.call(initialValue!);
          }
          return Container(
            color: backgroundColor ?? Colors.white,
            height: 35.0,
            child: TextFormField(
              controller: textEditingController,
              focusNode: focusNode,
              autofocus: autoFocus,
              style: const TextStyle(fontSize: 14),
              onChanged: (value) {
                onChange?.call(value);
              },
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
        optionsViewBuilder: (BuildContext context, AutocompleteOnSelected<Address> onSelected, Iterable<Address> options) {
          return Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: raints.maxWidth,
                maxHeight: min(
                  options.length * minListHeight,
                  maxListHeight ?? MediaQuery.of(context).size.height,
                ),
              ),
              child: Material(
                elevation: 4.0,
                borderRadius: BorderRadius.circular(5.0),
                child: ScrollConfiguration(
                  behavior: DisableScrollGlow(),
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: options.length,
                    itemBuilder: (BuildContext context, int index) {
                      final Address option = options.elementAt(index);
                      return GestureDetector(
                        onTap: () => onSelected(option),
                        child: ListTile(
                          dense: true,
                          visualDensity: const VisualDensity(horizontal: 0, vertical: -2.5),
                          title: Text(
                            _getDisplayString(option),
                            style: const TextStyle(fontSize: 12.0),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        },
      );
    });
  }
}
