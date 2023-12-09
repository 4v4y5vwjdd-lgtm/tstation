import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../styles/color.dart';

/// A toggle button `FormField`
///
/// reference: https://medium.com/@danvickmiller/turn-any-flutter-widget-into-a-form-input-c23223042e3b
class ToggleFormField extends FormField<bool> {
  ToggleFormField({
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
              return SwitchListTile(
                title: title,
                dense: state.hasError,
                contentPadding: const EdgeInsets.symmetric(horizontal: 0.0),
                value: state.value ?? initialValue,
                subtitle: state.hasError
                    ? Builder(
                        builder: (BuildContext context) => Text(
                          state.errorText ?? L10n.of(context)!.required,
                          style: const TextStyle(color: AppColor.error),
                        ),
                      )
                    : null,
                onChanged: (value) {
                  onChanged?.call(value);
                  state.didChange(value);
                },
              );
            });
}
