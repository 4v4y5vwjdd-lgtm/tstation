import 'package:flutter/material.dart';

class TitledTextFormField extends StatelessWidget {
  const TitledTextFormField(
      {super.key,
      required this.title,
      required this.padding,
      required this.field});

  factory TitledTextFormField.apad6(
      {required Widget title, required Widget field}) {
    return TitledTextFormField(
        title: title, padding: const EdgeInsets.all(6.0), field: field);
  }

  factory TitledTextFormField.apad8(
      {required Widget title, required Widget field}) {
    return TitledTextFormField(
        title: title, padding: const EdgeInsets.all(8.0), field: field);
  }

  factory TitledTextFormField.apad12(
      {required Widget title, required Widget field}) {
    return TitledTextFormField(
        title: title, padding: const EdgeInsets.all(12.0), field: field);
  }

  factory TitledTextFormField.nopad(
      {required Widget title, required Widget field}) {
    return TitledTextFormField(
        title: title, padding: const EdgeInsets.all(0.0), field: field);
  }

  final Widget title;
  final Widget field;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title,
          const SizedBox(
            height: 5.0,
          ),
          field,
        ],
      ),
    );
  }
}
