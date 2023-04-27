import 'package:flutter/material.dart';

import '../config/definition.dart' as def;

mixin InputDecorationMixin {
  TextStyle? get labelStyle => const TextStyle(color: def.AppColor.hint);
  Color? get fillColor => Colors.white;
  InputBorder? get focusedBorder => const UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.grey),
      );
  TextStyle? get errorStyle => const TextStyle(color: def.AppColor.error);
  InputBorder? get errorBorder => const UnderlineInputBorder(
        borderSide: BorderSide(color: def.AppColor.error, width: 1.5),
      );
  InputBorder? get focusedErrorBorder => const UnderlineInputBorder(
        borderSide: BorderSide(color: def.AppColor.error, width: 1.5),
      );
  FloatingLabelBehavior? get floatingLabelBehavior =>
      FloatingLabelBehavior.never;
}

class DealtInputDecoration = InputDecoration with InputDecorationMixin;
