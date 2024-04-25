import 'package:flutter/material.dart';

import '../../../config/definition.dart';
import '../../../models/address.dart';
import '../../../styles/color.dart';

class LocationOptionButton extends StatefulWidget {
  const LocationOptionButton({
    super.key,
    required this.option,
    this.onPressed,
    this.selected = false,
    this.willFetch = true,
  });

  final PresetAddress option;
  final bool selected;
  final bool willFetch;
  final void Function(PresetAddress address, {bool willFetch})? onPressed;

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
          backgroundColor: MaterialStateProperty.all(
            widget.selected ? AppColor.primary : Colors.transparent,
          ),
          side: MaterialStateProperty.all(
            BorderSide(
              color: AppColor.primary,
              width: 1.0,
              style: BorderStyle.solid,
            ),
          ),
        ),
        onPressed: () {
          widget.onPressed?.call(widget.option, willFetch: widget.willFetch);
        },
        child: Text(
          widget.option.name.get(AppLocalization.currentLocale!),
          style: TextStyle(
            color: widget.selected ? Colors.white : AppColor.primary,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
