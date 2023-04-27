import 'package:flutter/material.dart';

import '../config/definition.dart' as def;

mixin WhiteTextMixin {
  TextStyle? get style => const TextStyle(color: Colors.white);
}

mixin GreyTextMixin {
  TextStyle? get style => const TextStyle(color: Colors.grey);
}

mixin HintTextMixin {
  TextStyle? get style => const TextStyle(color: def.AppColor.hint);
}

class WhiteText = Text with WhiteTextMixin;
class GreyText = Text with GreyTextMixin;
class HintText = Text with HintTextMixin;
