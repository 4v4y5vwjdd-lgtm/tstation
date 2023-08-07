import 'package:flutter/material.dart';

import 'package:deal/screens/order/models/preset_address_option.dart';

import '../../../config/definition.dart';
import '../../../enums/supported_locale.dart';

class PresetCityOptionButton extends StatefulWidget {
  const PresetCityOptionButton({
    super.key,
    required this.option,
    this.isSelected = false,
    required this.canSelect,
    this.onPressed,
  });

  final PresetAddressOption option;
  final bool isSelected;
  final bool Function(bool isSelected) canSelect;
  final void Function(bool isSelected, PresetAddressOption option)? onPressed;

  @override
  State<PresetCityOptionButton> createState() => _PresetCityOptionButtonState();
}

class _PresetCityOptionButtonState extends State<PresetCityOptionButton> {
  late bool _isSelected;

  @override
  void initState() {
    _isSelected = widget.isSelected;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () {
        if (widget.canSelect.call(_isSelected)) {
          setState(() {
            _isSelected = !_isSelected;
            widget.onPressed?.call(_isSelected, widget.option);
          });
        }
      },
      child: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.all(18.0),
        decoration: BoxDecoration(
          color: _isSelected ? AppColor.primary : Colors.white,
          border: const Border(
            bottom: BorderSide(width: 1.0, color: Colors.grey),
          ),
        ),
        child: Text(
          widget.option.name.get(SupportedLocale.zhHk),
          style:
              TextStyle(color: _isSelected ? Colors.white : AppColor.primary),
        ),
      ),
    );
  }
}
