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
class PlaceSearchBox extends StatefulWidget {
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

  @override
  State<PlaceSearchBox> createState() => _PlaceSearchBoxState();
}

class _PlaceSearchBoxState extends State<PlaceSearchBox> {
  bool _initialTextApplied = false;

  @override
  void didUpdateWidget(PlaceSearchBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue) {
      _initialTextApplied = false;
    }
  }

  String _getDisplayString(Address address) {
    if (address.runtimeType == MapAddress) {
      return '${address.name}, ${(address as MapAddress).formattedAddress}';
    } else if (address is PresetAddress) {
      return address.name.get(AppLocalization.currentLocale!);
    } else {
      return '${address.name}';
    }
  }

  void _applyInitialTextIfNeeded(TextEditingController controller) {
    final initial = widget.initialValue;
    if (initial == null || _initialTextApplied) return;
    final display = _getDisplayString(initial);
    if (controller.text != display) {
      controller.text = display;
    }
    _initialTextApplied = true;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, raints) {
      return RawAutocomplete<Address>(
        optionsBuilder: (TextEditingValue textEditingValue) {
          if (widget.type == MapAddress) {
            return textSearch(
              textEditingValue.text,
              language: Localizations.localeOf(context).toString(),
            ).onError(
                  (error, stackTrace) {
                if (error.runtimeType is TypeError) {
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
        textEditingController: widget.textEditingController,
        focusNode: widget.focusNode,
        onSelected: (option) => widget.onSelected?.call(option),
        displayStringForOption: _getDisplayString,
        fieldViewBuilder: (
            BuildContext context,
            TextEditingController textEditingController,
            FocusNode focusNode,
            VoidCallback onFieldSubmitted,
            ) {
          _applyInitialTextIfNeeded(textEditingController);
          return Container(
            color: widget.backgroundColor ?? Colors.white,
            height: 35.0,
            child: TextFormField(
              controller: textEditingController,
              focusNode: focusNode,
              autofocus: widget.autoFocus,
              style: const TextStyle(fontSize: 14),
              onChanged: (value) {
                widget.onChange?.call(value);
              },
              decoration: widget.decoration ??
                  InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 6.0,
                      horizontal: 15.0,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        textEditingController.clear();
                        widget.onCleared?.call();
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
        optionsViewBuilder: (
            BuildContext context,
            AutocompleteOnSelected<Address> onSelected,
            Iterable<Address> options,
            ) {
          return Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: raints.maxWidth,
                maxHeight: min(
                  options.length * widget.minListHeight,
                  widget.maxListHeight ?? MediaQuery.of(context).size.height,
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
                          visualDensity: const VisualDensity(
                            horizontal: 0,
                            vertical: -2.5,
                          ),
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
