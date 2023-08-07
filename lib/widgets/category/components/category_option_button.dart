import 'package:flutter/material.dart';

import '../../../config/definition.dart';
import '../../../enums/category_type.dart';
import '../../../enums/supported_locale.dart';

import 'category_option.dart';

class CategoryOptionButton extends StatefulWidget {
  const CategoryOptionButton({
    super.key,
    required this.option,
    this.isSelected = false,
    required this.canSelect,
    this.onPressed,
  });

  final CategoryOption option;
  final bool isSelected;
  final bool Function(bool isSelected) canSelect;
  final void Function(bool isSelected, CategoryOption option)? onPressed;

  @override
  State<CategoryOptionButton> createState() => _CategoryOptionButtonState();
}

class _CategoryOptionButtonState extends State<CategoryOptionButton> {
  late bool _isSelected;

  Color _typeColor() {
    return widget.option.type == CategoryType.mainCategory
        ? AppColor.secondary
        : AppColor.primary;
  }

  @override
  void initState() {
    _isSelected = widget.isSelected;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: OutlinedButton(
        style: ButtonStyle(
            side: MaterialStateProperty.all(
              BorderSide(
                  color: _typeColor(), width: 1.0, style: BorderStyle.solid),
            ),
            backgroundColor: _isSelected
                ? MaterialStateProperty.all<Color>(_typeColor())
                : null),
        onPressed: () {
          if (widget.canSelect?.call(_isSelected) ?? true) {
            setState(() {
              _isSelected = !_isSelected;
            });
            widget.onPressed?.call(_isSelected, widget.option);
          }
        },
        child: Text(
          widget.option.name.get(SupportedLocale.zhHk),
          style: TextStyle(
              color: _isSelected && _typeColor() == AppColor.primary
                  ? Colors.white
                  : null),
        ),
      ),
    );
  }
}
