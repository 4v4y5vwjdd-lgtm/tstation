import 'package:flutter/material.dart';

import 'color.dart';

mixin UlInputDecorationMixin {
  TextStyle? get labelStyle => TextStyle(color: AppColor.paragraph);

  Color? get fillColor => Colors.white;

  InputBorder? get focusedBorder => const UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.grey),
      );

  TextStyle? get errorStyle => TextStyle(color: AppColor.error);

  InputBorder? get errorBorder => UnderlineInputBorder(
        borderSide: BorderSide(color: AppColor.error, width: 1.5),
      );

  InputBorder? get focusedErrorBorder => UnderlineInputBorder(
        borderSide: BorderSide(color: AppColor.error, width: 1.5),
      );

  FloatingLabelBehavior? get floatingLabelBehavior => FloatingLabelBehavior.never;
}

class UlDealInputDecoration = InputDecoration with UlInputDecorationMixin;

mixin OlInputDecorationMixin {
  TextStyle? get labelStyle => TextStyle(color: AppColor.paragraph);

  Color? get fillColor => Colors.white;

  InputBorder? get border => const OutlineInputBorder();

  InputBorder? get focusedBorder => const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.grey),
      );

  TextStyle? get errorStyle => TextStyle(color: AppColor.error);

  InputBorder? get errorBorder => OutlineInputBorder(
        borderSide: BorderSide(color: AppColor.error, width: 1.5),
      );

  InputBorder? get focusedErrorBorder => OutlineInputBorder(
        borderSide: BorderSide(color: AppColor.error, width: 1.5),
      );

  FloatingLabelBehavior? get floatingLabelBehavior => FloatingLabelBehavior.never;
}

class OlDealInputDecoration = InputDecoration with OlInputDecorationMixin;
