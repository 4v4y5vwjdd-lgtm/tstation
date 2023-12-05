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

  final PresetAddress? option;
  final bool isSelected;
  final bool Function(bool isSelected) canSelect;
  final void Function(bool isSelected, PresetAddress? option)? onPressed;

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
    return widget.option != null
        ? TextButton(
            onPressed: () {
              if (widget.canSelect.call(_isSelected)) {
                setState(() {
                  _isSelected = !_isSelected;
                });
                widget.onPressed?.call(_isSelected, widget.option);
              }
            },
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 0),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 25),
                  child: Text(
                    widget.option!.name,
                    style: const TextStyle(
                      color: AppColor.primary,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          )
        : const Center(
            child: CircularProgressIndicator(),
          );
  }
}
