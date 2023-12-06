import 'package:flutter/material.dart';

import '../../../models/address.dart';
import '../../../styles/color.dart';

class PresetCityOptionButton extends StatefulWidget {
  const PresetCityOptionButton({
    super.key,
    required this.option,
    this.isSelected = false,
    required this.focus,
    required this.canSelect,
    this.onPressed,
  });

  final PresetAddress? option;
  final bool isSelected;
  final bool focus;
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
        ? OutlinedButton(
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
                BorderSide(
                  color: widget.focus ? AppColor.primary : AppColor.primary.withOpacity(0.3),
                ),
              ),
              padding: MaterialStateProperty.all(
                const EdgeInsets.only(left: 5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                  child: Text(
                    widget.option!.name,
                    style: TextStyle(
                      color: widget.focus ? AppColor.primary : AppColor.primary.withOpacity(0.3),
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
