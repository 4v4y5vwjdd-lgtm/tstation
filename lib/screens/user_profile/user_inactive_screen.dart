import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../models/translation.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/dialog.dart';
import '../../widgets/layout_box.dart';
import '../../widgets/navigation.dart';

class UserInactiveScreen extends StatelessWidget {
  final Map<String, dynamic> details;
  final bool? cantLogin;
  const UserInactiveScreen({
    super.key,
    required this.details,
    this.cantLogin,
  });

  @override
  Widget build(BuildContext context) {
    final User user = GetIt.instance.get<User>();
    final banned = (cantLogin ?? false) || user.banned;
    return CustomWillPopScope(
      onWillPop: () async {
        return !banned;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColor.primary,
          elevation: 0.0,
          leading: banned
              ? Container()
              : IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
          title: const Text(
            '審核賬戶',
            style: TextStyle(
              fontSize: 18.0,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        body: ScrollConfiguration(
          behavior: DisableScrollGlow(),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  LayoutBox(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  banned
                                      ? '您的帳戶已被封鎖，詳細內容如下。如有任何問題，請聯絡客服。'
                                      : '您的帳戶已被禁用，詳細內容如下：',
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 8,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Flexible(
                                child: Wrap(
                                  runSpacing: 2,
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
                            height: 8,
                          ),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text:
                                      '${L10n.of(context)!.comment.replaceAll(RegExp(r'\.'), '')}: ',
                                  style: const TextStyle(
                                    fontSize: 14,
                                  ),
                                ),
                                TextSpan(
                                  text: details['comment'],
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                  TextButton(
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
                          '聯絡客服',
                          style: TextStyle(
                            color: AppColor.primary,
                            fontSize: 14,
                          ),
                        )
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.8,
                    child: FloatingActionButton.extended(
                      onPressed: () {
                        if (user.isLoggedIn && banned) {
                          user.logout();
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (context) =>
                                  const DealAppLayout(index: 0),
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
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5)),
                      label: const Text(
                        '知道了',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
