import 'package:flutter/material.dart';

import '../../../config/definition.dart';
import '../../../enums/category_type.dart';
import '../../../enums/supported_locale.dart';
import '../models/category_option.dart';

class CategoryOptionButton extends StatefulWidget {
  const CategoryOptionButton({
    super.key,
    required this.option,
    this.isSelected = false,
    this.onPressed,
    this.canSelect,
  });

  final CategoryOption option;
  final bool isSelected;
  final void Function(bool isSelected, CategoryOption option)? onPressed;
  final bool Function(bool isSelected)? canSelect;

  @override
  State<CategoryOptionButton> createState() => _CategoryOptionButtonState();
}

class _CategoryOptionButtonState extends State<CategoryOptionButton> {
  late bool _isSelected;

  Color _color() {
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
        onPressed: () {
          if (widget.canSelect?.call(_isSelected) ?? true) {
            setState(() {
              _isSelected = !_isSelected;
            });
            widget.onPressed?.call(_isSelected, widget.option);
          }
        },
        style: ButtonStyle(
            side: MaterialStateProperty.all(BorderSide(
                color: _color(), width: 1.0, style: BorderStyle.solid)),
            backgroundColor: _isSelected
                ? MaterialStateProperty.all<Color>(_color())
                : null),
        child: Text(
          widget.option.description.text(SupportedLocale.zhHk),
          style: TextStyle(
              color: _isSelected && _color() == AppColor.primary
                  ? Colors.white
                  : null),
        ),
      ),
    );
  }
}
