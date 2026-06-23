import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../config/definition.dart';
import '../l10n/l10n.dart';
import '../models/user.dart';
import '../screens/authentication/authentication_screen.dart';
import '../screens/settings/setting_screen.dart';
import '../screens/user_profile/deal_record/legal_document_page.dart';
import '../styles/color.dart';
import '../styles/material_icon_assets.dart';
import '../utils/dialog.dart';

/// 首页 [HomeAppbarSearch] 右侧三点菜单（时间交易 / 闲置物品共用）。
List<PopupMenuEntry<dynamic>> buildHomeAppbarPopupMenuItems(
    BuildContext context, {
      required User user,
      bool includePlayHow = true,
      bool includeSettings = true,
      bool includeLegalDocuments = false,
      VoidCallback? onPlayHowTap,
      VoidCallback? onOpenSettings,
      VoidCallback? onProfileWhenLoggedOut,
      required VoidCallback onProfileWhenLoggedIn,
      required VoidCallback onAfterLogout,
      void Function(BuildContext context)? onAfterLanguageSwitch,
    }) {
  final l10n = L10n.of(context)!;
  final locale =
      AppLocalization.currentLocale ?? AppLocalization.getCurrentLocale(context);
  final userAgreementTitle =
      Global.settings['terms_conditions_title']?.get(locale) ?? '';
  final privacyTitle =
      Global.settings['privacy_policy_title']?.get(locale) ?? '';

  return [
    PopupMenuItem(
      value: 1,
      onTap: () {
        if (user.isLoggedIn) {
          onProfileWhenLoggedIn();
        } else if (onProfileWhenLoggedOut != null) {
          onProfileWhenLoggedOut();
        } else {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const AuthenticationScreen(),
            ),
          );
        }
      },
      child: Row(
        children: [
          Image.asset(
            'assets/images/btn/user_inactive.png',
            height: 15,
            width: 15,
          ),
          const SizedBox(width: 5),
          Text.rich(
            TextSpan(
              text: l10n.profile2,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    ),
    const PopupMenuDivider(height: 5),
    if (includePlayHow) ...[
      PopupMenuItem(
        value: 7,
        onTap: onPlayHowTap,
        child: Row(
          children: [
            Image.asset(
              MaterialIconAssets.lightbulbInactive,
              width: 15,
              height: 15,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 5),
            Text.rich(
              TextSpan(
                text: l10n.playHow,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
      const PopupMenuDivider(height: 5),
    ],
    if (includeSettings && user.isLoggedIn) ...[
      PopupMenuItem(
        value: 2,
        onTap: () {
          if (onOpenSettings != null) {
            onOpenSettings!();
          } else {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const SettingScreen(),
              ),
            );
          }
        },
        child: Row(
          children: [
            Image.asset(
              MaterialIconAssets.settingsMenu,
              width: 15,
              height: 15,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 5),
            Text.rich(
              TextSpan(
                text: l10n.setting,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
      const PopupMenuDivider(height: 5),
    ],
    PopupMenuItem(
      value: 3,
      onTap: () => languageSwitch(
        context,
        afterLocaleChanged: onAfterLanguageSwitch,
      ),
      child: Row(
        children: [
          Image.asset(
            MaterialIconAssets.languageMenu,
            width: 15,
            height: 15,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 5),
          Text.rich(
            TextSpan(
              text: l10n.language,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    ),

    if (!user.isLoggedIn || includeLegalDocuments) ...[
      const PopupMenuDivider(height: 5),
      PopupMenuItem(
        value: 5,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => LegalDocumentPage(
                title: userAgreementTitle,
                remark: 'Terms and Conditions',
              ),
            ),
          );
        },
        child: Row(
          children: [
            Icon(
              Icons.info_outline,
              color: AppColor.paragraph,
              size: 15,
            ),
            const SizedBox(width: 5),
            Text.rich(
              TextSpan(
                text: userAgreementTitle,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    ],
    if (!user.isLoggedIn || includeLegalDocuments) ...[
      const PopupMenuDivider(height: 5),
      PopupMenuItem(
        value: 6,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => LegalDocumentPage(
                title: privacyTitle,
                remark: 'Privacy Policy',
              ),
            ),
          );
        },
        child: Row(
          children: [
            Icon(
              Icons.info_outline,
              color: AppColor.paragraph,
              size: 15,
            ),
            const SizedBox(width: 5),
            Text.rich(
              TextSpan(
                text: privacyTitle,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    ],
    if (user.isLoggedIn) ...[
      const PopupMenuDivider(height: 5),
      PopupMenuItem(
        value: 4,
        onTap: () async {
          context.loaderOverlay.show();
          await user.logout().then((_) {
            if (!context.mounted) return;
            onAfterLogout();
            context.loaderOverlay.hide();
          });
        },
        child: Row(
          children: [
            Image.asset(
              MaterialIconAssets.logoutMenu,
              width: 15,
              height: 15,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 5),
            Text.rich(
              TextSpan(
                text: l10n.logout,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  ];
}
