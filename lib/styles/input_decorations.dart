import 'package:flutter/material.dart';

import '../config/definition.dart';

mixin UlInputDecorationMixin {
  TextStyle? get labelStyle => const TextStyle(color: AppColor.hint);

  Color? get fillColor => Colors.white;

  InputBorder? get focusedBorder => const UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.grey),
      );

  TextStyle? get errorStyle => const TextStyle(color: AppColor.error);

  InputBorder? get errorBorder => const UnderlineInputBorder(
        borderSide: BorderSide(color: AppColor.error, width: 1.5),
      );

  InputBorder? get focusedErrorBorder => const UnderlineInputBorder(
        borderSide: BorderSide(color: AppColor.error, width: 1.5),
      );

  FloatingLabelBehavior? get floatingLabelBehavior =>
      FloatingLabelBehavior.never;
}

class UlDealtInputDecoration = InputDecoration with UlInputDecorationMixin;

mixin OlInputDecorationMixin {
  TextStyle? get labelStyle => const TextStyle(color: AppColor.hint);

  Color? get fillColor => Colors.white;

  InputBorder? get border => const OutlineInputBorder();

  InputBorder? get focusedBorder => const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.grey),
      );

  TextStyle? get errorStyle => const TextStyle(color: AppColor.error);

  InputBorder? get errorBorder => const OutlineInputBorder(
        borderSide: BorderSide(color: AppColor.error, width: 1.5),
      );

  InputBorder? get focusedErrorBorder => const OutlineInputBorder(
        borderSide: BorderSide(color: AppColor.error, width: 1.5),
      );

  FloatingLabelBehavior? get floatingLabelBehavior =>
      FloatingLabelBehavior.never;
}

class OlDealtInputDecoration = InputDecoration with OlInputDecorationMixin;
