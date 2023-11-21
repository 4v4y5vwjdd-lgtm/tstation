import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../l10n/l10n.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/dialog.dart';
import '../../../utils/exception.dart';
import '../../../utils/fileio.dart';
import '../../../widgets/navigation.dart';
import '../info_edit/info_edit_screen.dart';
import 'language_screen.dart';
import 'security_screen.dart';

GetIt _getIt = GetIt.instance;

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  final User _user = _getIt.get<User>();
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_user.isLoggedIn) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => DealAppLayout(index: 4),
            ),
            (route) => false,
          );
        } else {
          Navigator.of(context).pop();
        }
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          elevation: 0.0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () {
              if (_user.isLoggedIn) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => DealAppLayout(index: 4),
                  ),
                  (route) => false,
                );
              } else {
                Navigator.of(context).pop();
              }
            },
          ),
          title: Text(
            L10n.of(context)!.setting,
            style: const TextStyle(fontSize: 18.0, color: Colors.white),
          ),
        ),
        body: ScrollConfiguration(
          behavior: DisableScrollGlow(),
          child: SingleChildScrollView(
            child: Column(
              children: [
                if (_user.isLoggedIn)
                  Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color.fromRGBO(255, 255, 255, 1),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.18),
                          spreadRadius: 1,
                          blurRadius: 2,
                          offset: const Offset(0, 0),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            minimumSize: const Size(0, 0),
                            splashFactory: NoSplash.splashFactory,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () async {
                            // For avatar edit display
                            try {
                              var image = await networkImageToTempFile(
                                _user.avatar,
                                _user.avatarFileName,
                              );
                              setState(() {});
                              if (context.mounted) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => InfoEditScreen(
                                      passedInAvatar: image,
                                    ),
                                  ),
                                );
                              }
                            } on InternetConnectionException catch (_) {
                              if (context.mounted) {
                                noInternetConnectionDialog(
                                  context: context,
                                  // Call initState again -> refresh the page to fetch the data again when connected
                                  action: () {
                                    Navigator.of(context).pushAndRemoveUntil(
                                      MaterialPageRoute(
                                        builder: (context) => DealAppLayout(index: 4),
                                      ),
                                      (route) => false,
                                    );
                                  },
                                );
                              }
                            }
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                L10n.of(context)!.personalInformation,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                color: AppColor.paragraph,
                                size: 16,
                              )
                            ],
                          ),
                        ),
                        Divider(
                          height: 0,
                          color: AppColor.paragraph,
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            minimumSize: const Size(0, 0),
                            splashFactory: NoSplash.splashFactory,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () async {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const SecurityScreen(),
                              ),
                            );
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                L10n.of(context)!.privacy,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                color: AppColor.paragraph,
                                size: 16,
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color.fromRGBO(255, 255, 255, 1),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.18),
                        spreadRadius: 1,
                        blurRadius: 2,
                        offset: const Offset(0, 0),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          minimumSize: const Size(0, 0),
                          splashFactory: NoSplash.splashFactory,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () async {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const LanguageScreen(),
                            ),
                          );
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              L10n.of(context)!.language,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: AppColor.paragraph,
                              size: 16,
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (_user.isLoggedIn)
                  Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color.fromRGBO(255, 255, 255, 1),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.18),
                          spreadRadius: 1,
                          blurRadius: 2,
                          offset: const Offset(0, 0),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        TextButton(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            minimumSize: const Size(0, 0),
                            splashFactory: NoSplash.splashFactory,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () async {
                            _user.logout();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => DealAppLayout(index: 0),
                              ),
                            );
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                L10n.of(context)!.logout,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Icon(
                                Icons.logout_rounded,
                                color: AppColor.paragraph,
                                size: 16,
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
