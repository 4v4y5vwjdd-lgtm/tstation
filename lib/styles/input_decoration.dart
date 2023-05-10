import 'package:flutter/material.dart';

import '../config/definition.dart';

mixin InputDecorationMixin {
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

class DealtInputDecoration = InputDecoration with InputDecorationMixin;
