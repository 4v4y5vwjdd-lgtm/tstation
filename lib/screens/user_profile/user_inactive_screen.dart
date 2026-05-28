import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:get_it/get_it.dart';
import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../models/translation.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../widgets/layout_box.dart';
import '../../widgets/navigation.dart';

class _BannedDetailParts {
  const _BannedDetailParts({this.reasonTags, this.comment});

  final String? reasonTags;
  final String? comment;

  bool get hasContent =>
      (reasonTags != null && reasonTags!.isNotEmpty) ||
          (comment != null && comment!.isNotEmpty);
}

/// 封禁说明
_BannedDetailParts _parseBannedDetail(BuildContext context, Map<String, dynamic> d) {
  final tagParts = <String>[];
  final reasons = d['reason'];
  if (reasons is List) {
    for (final r in reasons) {
      if (r is Map) {
        tagParts.add(
          '#${Translation.fromFieldName('name', Map<String, dynamic>.from(r)).get(AppLocalization.currentLocale!)}',
        );
      }
    }
  }
  final comment = (d['comment'] as String?)?.trim() ?? '';
  return _BannedDetailParts(
    reasonTags: tagParts.isEmpty ? null : tagParts.join(' '),
    comment: comment.isEmpty ? null : comment,
  );
}

Map<String, dynamic> _normalizeDeclined(dynamic declined, {String? fallbackMessage}) {
  if (declined is Map) {
    final m = Map<String, dynamic>.from(declined);
    final rawReason = m['reason'];
    if (rawReason is List && rawReason.isNotEmpty) {
      m['reason'] = List<dynamic>.from(rawReason);
    } else {
      m['reason'] = _reasonListFromDeclinedMap(m);
    }
    final c = m['comment'];
    m['comment'] = c != null ? c.toString().trim() : '';
    return m;
  }
  return {
    'reason': <dynamic>[],
    'comment': '',
  };
}

/// 登录/接口偶发只带 [reasons]（ID 或 Reason 对象）时补全 [reason] 列表。
List<dynamic> _reasonListFromDeclinedMap(Map<String, dynamic> m) {
  final raw = m['reasons'];
  if (raw is List && raw.isNotEmpty) {
    if (raw.first is Map) {
      return List<dynamic>.from(raw);
    }
  }
  if (raw is String && raw.isNotEmpty) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List && decoded.isNotEmpty && decoded.first is Map) {
        return List<dynamic>.from(decoded);
      }
    } catch (_) {}
  }
  return <dynamic>[];
}

// When user is deactivated or banned
class UserInactiveScreen extends StatelessWidget {
  /// 后端可能给 `null`（无 user_declined 记录）；在 [build] 内归一化，调用方无需再包一层。
  final dynamic details;
  final String? fallbackMessage;
  final bool? cantLogin;
  const UserInactiveScreen({
    super.key,
    required this.details,
    this.fallbackMessage,
    this.cantLogin,
  });

  @override
  Widget build(BuildContext context) {
    final d = _normalizeDeclined(details, fallbackMessage: fallbackMessage);
    final User user = GetIt.instance.get<User>();
    final banned =
        (cantLogin ?? false) || user.banned || !user.active;
    final bannedDetail = banned ? _parseBannedDetail(context, d) : null;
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
          title: Text(
            banned
                ? L10n.of(context)!.accountBlockedTitle
                : L10n.of(context)!.reviewAccount,
            style: const TextStyle(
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
                      padding: const EdgeInsets.fromLTRB(8,18,8,18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (banned) ...[
                            Text(
                              L10n.of(context)!.accountBlockedMainLine,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (bannedDetail != null && bannedDetail.hasContent) ...[
                              const SizedBox(height: 8),
                              if (bannedDetail.reasonTags != null &&
                                  bannedDetail.reasonTags!.isNotEmpty)
                                Text(
                                  '${L10n.of(context)!.accountBlockedDetailPrefix}${bannedDetail.reasonTags}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                              if (bannedDetail.comment != null &&
                                  bannedDetail.comment!.isNotEmpty) ...[
                                if (bannedDetail.reasonTags != null &&
                                    bannedDetail.reasonTags!.isNotEmpty)
                                  const SizedBox(height: 4),
                                Text(
                                  bannedDetail.reasonTags != null &&
                                      bannedDetail.reasonTags!.isNotEmpty
                                      ? bannedDetail.comment!
                                      : '${L10n.of(context)!.accountBlockedDetailPrefix}${bannedDetail.comment}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ],
                          ] else ...[
                            Text(
                              L10n.of(context)!.accountBannedTip2,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if ((d['reason'] as List).isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Wrap(
                                runSpacing: 2,
                                children: [
                                  Text(
                                    '${L10n.of(context)!.reason}: ',
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  for (var r in d['reason'])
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
                            ],
                            if ((d['comment'] as String).trim().isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text:
                                      '${L10n.of(context)!.comment.replaceAll(RegExp(r'\.'), '')}: ',
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                    TextSpan(
                                      text: d['comment'],
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.8,
                    child: FloatingActionButton.extended(
                      onPressed: () async {
                        if (user.isLoggedIn && banned) {
                          await user.logout();
                          if (!context.mounted) return;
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
                      label:  Text(
                        L10n.of(context)!.known,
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
