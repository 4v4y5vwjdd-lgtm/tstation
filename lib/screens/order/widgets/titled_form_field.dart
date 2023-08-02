import 'package:flutter/material.dart';

class TitledTextFormField extends StatelessWidget {
  const TitledTextFormField({
    super.key,
    required this.title,
    required this.field,
    this.spacing = 5.0,
    required this.padding,
  });

  factory TitledTextFormField.apad6(
      {required Widget title, required Widget field, double spacing = 5.0}) {
    return TitledTextFormField(
      title: title,
      field: field,
      spacing: spacing,
      padding: const EdgeInsets.all(6.0),
    );
  }

  factory TitledTextFormField.apad8(
      {required Widget title, required Widget field, double spacing = 5.0}) {
    return TitledTextFormField(
      title: title,
      field: field,
      spacing: spacing,
      padding: const EdgeInsets.all(8.0),
    );
  }

  factory TitledTextFormField.apad12(
      {required Widget title, required Widget field, double spacing = 5.0}) {
    return TitledTextFormField(
      title: title,
      field: field,
      spacing: spacing,
      padding: const EdgeInsets.all(12.0),
    );
  }

  factory TitledTextFormField.nopad(
      {required Widget title, required Widget field, double spacing = 5.0}) {
    return TitledTextFormField(
      title: title,
      field: field,
      spacing: spacing,
      padding: const EdgeInsets.all(0.0),
    );
  }

  final Widget title;
  final Widget field;
  final double spacing;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title,
          SizedBox(height: spacing),
          field,
        ],
      ),
    );
  }
}
