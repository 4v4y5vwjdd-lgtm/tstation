import 'package:flutter/material.dart';

import '../config/definition.dart';

mixin WhiteTextMixin {
  TextStyle? get style => const TextStyle(color: Colors.white);
}

mixin GreyTextMixin {
  TextStyle? get style => const TextStyle(color: Colors.grey);
}

mixin HintTextMixin {
  TextStyle? get style => const TextStyle(color: AppColor.hint);
}

class WhiteText = Text with WhiteTextMixin;
class GreyText = Text with GreyTextMixin;
class HintText = Text with HintTextMixin;
