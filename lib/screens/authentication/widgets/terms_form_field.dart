import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../../config/definition.dart';
import '../../../enums/page_component.dart';
import '../../../l10n/l10n.dart';
import '../../../widgets/checkbox_formfield.dart';
import '../../user_profile/deal_record/legal_document_page.dart';

class TermsCheckboxFormField extends StatelessWidget {
  const TermsCheckboxFormField({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    /*final userAgreementTitle = Global.settings['user_agreement_page']
                [PageComponent.title]
            ?.get(AppLocalization.currentLocale!) ??
        '';
    final userAgreementDetails = Global.settings['user_agreement_page']
                [PageComponent.details]
            ?.get(AppLocalization.currentLocale!) ??
        '';
    final privacyTitle = Global.settings['privacy_page'][PageComponent.title]
            ?.get(AppLocalization.currentLocale!) ??
        '';
    final privacyDetails = Global.settings['privacy_page']
                [PageComponent.details]
            ?.get(AppLocalization.currentLocale!) ??
        '';*/
    final userAgreementTitle =Global.settings['terms_conditions_title'].get(AppLocalization.currentLocale!) ?? '';

    final privacyTitle = Global.settings['privacy_policy_title'].get(AppLocalization.currentLocale!) ??'';
    return CheckboxFormField(
      title: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              style: const TextStyle(color: Colors.black, fontSize: 14),
              text: L10n.of(context)!.agreeTerms1,
            ),
            TextSpan(
                style: TextStyle(color: Colors.blue, fontSize: 14),
                text: '《${dotenv.env['APP_NAME']!}$userAgreementTitle》',
                recognizer: TapGestureRecognizer()
                  ..onTap = () async {
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => LegalDocumentPage(
                            title: userAgreementTitle,
                            remark: 'Terms and Conditions')));
                  }),
            TextSpan(
              style: const TextStyle(color: Colors.black, fontSize: 14),
              text: '和',
            ),
            TextSpan(
                style: TextStyle(color: Colors.blue, fontSize: 14),
                text: '《$privacyTitle》',
                recognizer: TapGestureRecognizer()
                  ..onTap = () async {
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => LegalDocumentPage(
                            title: privacyTitle, remark: 'Privacy Policy')));
                  }),
          ],
        ),
      ),
      validator: (value) {
        return value! ? null : L10n.of(context)!.agreeTermsValidate;
      },
    );
  }
}
