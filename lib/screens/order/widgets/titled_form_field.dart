import 'package:flutter/material.dart';

class TitledTextFormField extends StatelessWidget {
  final Text title;
  final Widget child;
  final EdgeInsets padding;

  const TitledTextFormField(
      {super.key,
      required this.title,
      required this.padding,
      required this.child});

  factory TitledTextFormField.apad8(
      {required Text title, required Widget child}) {
    return TitledTextFormField(
        title: title, padding: const EdgeInsets.all(8.0), child: child);
  }

  factory TitledTextFormField.nopad(
      {required Text title, required Widget child}) {
    return TitledTextFormField(
        title: title, padding: const EdgeInsets.all(0.0), child: child);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [title, child],
      ),
    );
  }
}
