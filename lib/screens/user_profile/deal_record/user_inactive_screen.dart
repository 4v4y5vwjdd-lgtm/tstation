import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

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
  final bool? cantLogin;
  final Map<String, dynamic>? text;
  const UserInactiveScreen({
    super.key,
    required this.details,
    this.cantLogin,
    this.text,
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
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  banned
                                      ? Translation.fromFieldName('name', text!).get(AppLocalization.currentLocale!)
                                      : '你的帳戶已被禁用，詳細內容如下：',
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
                            height: 8,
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
                  const SizedBox(
                    height: 20,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(right: 5),
                        width: MediaQuery.of(context).size.width * 0.4,
                        child: FloatingActionButton.extended(
                          onPressed: () {
                            userDeclinedCsDialog(
                              context: context,
                            );
                          },
                          heroTag: null,
                          elevation: 0,
                          highlightElevation: 0,
                          backgroundColor: AppColor.primary.withOpacity(0.7),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                          label: const Text(
                            '聯絡客服',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.only(left: 5),
                        width: MediaQuery.of(context).size.width * 0.4,
                        child: FloatingActionButton.extended(
                          onPressed: () {
                            if (user.isLoggedIn && banned) {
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
                          label: const Text(
                            '知道了',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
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
