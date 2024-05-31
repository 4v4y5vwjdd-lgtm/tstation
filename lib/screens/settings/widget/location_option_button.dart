import 'package:flutter/material.dart';

import '../../../config/definition.dart';
import '../../../enums/preset_address_type.dart';
import '../../../l10n/l10n.dart';
import '../../../models/address.dart';
import '../../../styles/color.dart';

/// User location selection screen button
class LocationOptionButton extends StatefulWidget {
  const LocationOptionButton({
    super.key,
    required this.option,
    this.onPressed,
    this.selected = false,
  });

  final PresetAddress option;
  final bool selected;
  final void Function(PresetAddress address)? onPressed;

  @override
  State<LocationOptionButton> createState() => _LocationOptionButtonState();
}

class _LocationOptionButtonState extends State<LocationOptionButton> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: OutlinedButton(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.all(
            widget.selected ? AppColor.primary : Colors.transparent,
          ),
          side: WidgetStateProperty.all(
            BorderSide(
              color: AppColor.primary,
              width: 1.0,
              style: BorderStyle.solid,
            ),
          ),
        ),
        onPressed: () {
          widget.onPressed?.call(widget.option);
        },
        child: Text(
          widget.option.type == PresetAddressType.country
              ? L10n.of(context)!.all2 + widget.option.name.get(AppLocalization.currentLocale!)
              : widget.option.name.get(AppLocalization.currentLocale!),
          style: TextStyle(
            color: widget.selected ? Colors.white : AppColor.primary,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
