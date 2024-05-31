import 'package:flutter/material.dart';

import '../../../config/definition.dart';
import '../../../l10n/l10n.dart';
import '../../../models/address.dart';
import '../../../styles/color.dart';

class PresetAddressOptionButton extends StatefulWidget {
  const PresetAddressOptionButton({
    super.key,
    required this.option,
    this.isSelected = false,
    this.all = false,
    required this.canSelect,
    this.onPressed,
  });

  final PresetAddress? option;
  final bool isSelected;
  final bool all;
  final bool Function(bool isSelected) canSelect;
  final void Function(bool isSelected, PresetAddress? option)? onPressed;

  @override
  State<PresetAddressOptionButton> createState() => _PresetAddressOptionButtonState();
}

class _PresetAddressOptionButtonState extends State<PresetAddressOptionButton> {
  late bool _isSelected;

  @override
  void initState() {
    _isSelected = widget.isSelected;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (widget.canSelect.call(_isSelected)) {
          setState(() {
            _isSelected = !_isSelected;
          });
          widget.onPressed?.call(_isSelected, widget.option);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: _isSelected ? AppColor.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(5.0),
          border: Border.all(
            color: AppColor.primary,
          ),
        ),
        padding: const EdgeInsets.all(8),
        child: Text(
          widget.all
              ? '${L10n.of(context)!.entire}${widget.option!.name.get(AppLocalization.currentLocale!)}'
              : widget.option!.name.get(AppLocalization.currentLocale!),
          style: TextStyle(
            color: _isSelected ? Colors.white : AppColor.primary,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
