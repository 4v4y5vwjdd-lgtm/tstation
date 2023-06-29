import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart' as url_launch;

import '../../../config/definition.dart';
import '../../../widgets/checkbox_formfield.dart';

class TermsCheckboxFormField extends StatelessWidget {
  const TermsCheckboxFormField({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return CheckboxFormField(
      title: RichText(
        text: TextSpan(
          children: [
            const TextSpan(
              style: TextStyle(color: Colors.black),
              text: '我已閱讀並同意',
            ),
            TextSpan(
                style: const TextStyle(color: Colors.black),
                text: '【條款】',
                recognizer: TapGestureRecognizer()
                  ..onTap = () async {
                    if (!await url_launch.launchUrl(
                      // DEBUG: fake url
                      Uri(
                          scheme: 'https',
                          host: 'www.cylog.org',
                          path: 'headers/'),
                      mode: url_launch.LaunchMode.inAppWebView,
                    )) {
                      // TODO: handle open failure
                      return;
                    }
                  })
          ],
        ),
      ),
      validator: (value) {
        return value! ? null : '需同意條款才能繼續';
      },
    );
  }
}
