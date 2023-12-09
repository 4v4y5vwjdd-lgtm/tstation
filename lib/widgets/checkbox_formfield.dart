import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../styles/color.dart';

/// A checkbox `FormField`
///
/// reference: https://stackoverflow.com/a/57897318
class CheckboxFormField extends FormField<bool> {
  CheckboxFormField({
    super.key,
    required Widget title,
    FormFieldSetter<bool>? onSaved,
    FormFieldValidator<bool>? validator,
    bool initialValue = false,
    bool enabled = true,
    AutovalidateMode? autovalidateMode,
    Function(bool? value)? onChanged,
  }) : super(
            onSaved: onSaved,
            validator: validator,
            initialValue: initialValue,
            enabled: enabled,
            autovalidateMode: autovalidateMode,
            builder: (FormFieldState<bool> state) {
              return CheckboxListTile(
                dense: state.hasError,
                title: title,
                value: state.value,
                onChanged: (value) {
                  onChanged?.call(value);
                  state.didChange(value);
                },
                subtitle: state.hasError
                    ? Builder(
                        builder: (BuildContext context) => Text(
                          state.errorText ?? L10n.of(context)!.required,
                          style: const TextStyle(color: AppColor.error),
                        ),
                      )
                    : null,
                controlAffinity: ListTileControlAffinity.leading,
              );
            });
}
