import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart' as url_launch;

import '../../../l10n/l10n.dart';
import '../../../styles/color.dart';
import '../../../widgets/checkbox_formfield.dart';

class TermsCheckboxFormField extends StatelessWidget {
  const TermsCheckboxFormField({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return CheckboxFormField(
      title: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              style: const TextStyle(color: Colors.black, fontSize: 14),
              text: L10n.of(context)!.agreeTerms1,
            ),
            TextSpan(
                style: TextStyle(color: AppColor.primary, fontSize: 14),
                text: L10n.of(context)!.agreeTerms2,
                recognizer: TapGestureRecognizer()
                  ..onTap = () async {
                    if (!await url_launch.launchUrl(
                      // DEBUG: fake url
                      Uri(scheme: 'https', host: 'www.cylog.org', path: 'headers/'),
                      mode: url_launch.LaunchMode.inAppWebView,
                    )) {
                      return;
                    }
                  })
          ],
        ),
      ),
      validator: (value) {
        return value! ? null : L10n.of(context)!.agreeTermsValidate;
      },
    );
  }
}
