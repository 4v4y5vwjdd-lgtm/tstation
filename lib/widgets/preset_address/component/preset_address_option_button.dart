import 'package:flutter/material.dart';

import '../../../models/address.dart';
import '../../../styles/color.dart';

class PresetAddressOptionButton extends StatefulWidget {
  const PresetAddressOptionButton({
    super.key,
    required this.option,
    this.isSelected = false,
    required this.canSelect,
    this.onPressed,
  });

  final PresetAddress? option;
  final bool isSelected;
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
    return OutlinedButton(
      onPressed: () {
        if (widget.canSelect.call(_isSelected)) {
          setState(() {
            _isSelected = !_isSelected;
          });
          widget.onPressed?.call(_isSelected, widget.option);
        }
      },
      style: ButtonStyle(
        shape: MaterialStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5.0),
          ),
        ),
        side: MaterialStateProperty.all(
          const BorderSide(
            color: AppColor.primary,
          ),
        ),
        padding: MaterialStateProperty.all(
          const EdgeInsets.only(left: 5),
        ),
        backgroundColor: MaterialStateProperty.all(
          _isSelected ? AppColor.primary : Colors.transparent,
        ),
        splashFactory: NoSplash.splashFactory,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
            child: Text(
              widget.option!.name,
              style: TextStyle(
                color: _isSelected ? Colors.white : AppColor.primary,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
