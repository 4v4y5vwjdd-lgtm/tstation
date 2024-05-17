import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../config/definition.dart';
import '../../../l10n/l10n.dart';
import '../../../models/translation.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/dialog.dart';
import '../../../widgets/layout_box.dart';
import '../../../widgets/navigation.dart';

class UserInactiveScreen extends StatelessWidget {
  final Map<String, dynamic> details;
  const UserInactiveScreen({
    super.key,
    required this.details,
  });

  @override
  Widget build(BuildContext context) {
    final User user = GetIt.instance.get<User>();
    return CustomWillPopScope(
      onWillPop: () async {
        return !user.banned;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColor.primary,
          elevation: 0.0,
          leading: user.banned
              ? Container()
              : IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
          title: const Text(
            '審核結果',
            style: TextStyle(
              fontSize: 18.0,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        floatingActionButton: Container(
          margin: const EdgeInsets.only(bottom: 20),
          width: MediaQuery.of(context).size.width * 0.8,
          child: FloatingActionButton.extended(
            onPressed: () {
              if (user.isLoggedIn && user.banned) {
                user.logout();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => const DealAppLayout(index: 0),
                  ),
                  (route) => false,
                );
              } else {
                Navigator.of(context).pop();
              }
            },
            heroTag: null,
            elevation: 0,
            highlightElevation: 0,
            backgroundColor: AppColor.primary.withOpacity(0.7),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
            label: Text(
              user.isLoggedIn && user.banned ? '確定並登出' : '確定',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        body: ScrollConfiguration(
          behavior: DisableScrollGlow(),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  LayoutBox(
                    title: user.banned ? '封鎖賬戶' : '禁用賬戶',
                    subtitleWidget: user.banned
                        ? TextButton(
                            onPressed: () {
                              userDeclinedCsDialog(
                                context: context,
                              );
                            },
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              minimumSize: const Size(0, 0),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Symbols.support_agent,
                                  color: AppColor.primary,
                                  size: 20,
                                ),
                                const SizedBox(
                                  width: 3,
                                ),
                                Text(
                                  L10n.of(context)!.contactCs2,
                                  style: TextStyle(
                                    color: AppColor.primary,
                                    fontSize: 13,
                                  ),
                                )
                              ],
                            ),
                          )
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  user.banned ? '您的帳戶已被封鎖，如有任何問題，請聯絡客服。' : '您的帳戶已被禁用',
                                  style: TextStyle(
                                    color: AppColor.secondary,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          Row(
                            children: [
                              Flexible(
                                child: Wrap(
                                  runSpacing: 5,
                                  children: [
                                    Text(
                                      '${L10n.of(context)!.reason}: ',
                                      style: const TextStyle(
                                        fontSize: 14,
                                      ),
                                    ),
                                    for (var r in details['reason'])
                                      Container(
                                        margin: const EdgeInsets.only(right: 5),
                                        child: Text(
                                          '#${Translation.fromFieldName('name', r).get(AppLocalization.currentLocale!)}',
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              )
                            ],
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          Row(
                            children: [
                              Text(
                                '${L10n.of(context)!.comment.replaceAll(RegExp(r'\.'), '')}: ',
                                style: const TextStyle(
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                details['comment'],
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
