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
    super.onSaved,
    super.validator,
    bool super.initialValue = false,
    super.enabled,
    super.autovalidateMode,
    Function(bool? value)? onChanged,
  }) : super(
          builder: (FormFieldState<bool> state) {
            return CheckboxListTile(
              dense: state.hasError,
              title: title,
              value: state.value,
              onChanged: (value) {
                onChanged?.call(value);
                state.didChange(value);
              },
              activeColor: AppColor.primary,
              subtitle: state.hasError
                  ? Builder(
                      builder: (BuildContext context) => Text(
                        state.errorText ?? L10n.of(context)!.required,
                        style: TextStyle(color: AppColor.error),
                      ),
                    )
                  : null,
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            );
          },
        );
}
