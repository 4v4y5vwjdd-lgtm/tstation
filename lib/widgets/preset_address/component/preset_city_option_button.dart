import 'package:flutter/material.dart';

import '../../../models/address.dart';
import '../../../styles/color.dart';

class PresetCityOptionButton extends StatefulWidget {
  const PresetCityOptionButton({
    super.key,
    required this.option,
    this.isSelected = false,
    required this.canSelect,
    this.onPressed,
  });

  final PresetAddress option;
  final bool isSelected;
  final bool Function(bool isSelected) canSelect;
  final void Function(bool isSelected, PresetAddress option)? onPressed;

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
        height: 50,
        padding: const EdgeInsets.all(8),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppColor.primary,
          ),
        ),
        child: Text(
          widget.option.name,
          style: TextStyle(color: _isSelected ? Colors.white : AppColor.primary),
        ),
      ),
    );
  }
}
