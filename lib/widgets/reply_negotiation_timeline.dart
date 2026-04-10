import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../config/definition.dart';
import '../l10n/l10n.dart';
import '../models/translation.dart';
import '../styles/color.dart';
import '../utils/common.dart';
import '../utils/misc.dart';
import 'expandable_label_body_text.dart';
import 'expandable_plain_text.dart';

/// 「提出原因」區塊內：時間線卡片；角色相對當前用戶顯示「您 / 對方」，首條含提出理由 + 詳細說明欄位。
class ReplyNegotiationTimeline extends StatelessWidget {
  const ReplyNegotiationTimeline({
    super.key,
    required this.l,
    required this.currentUserId,
    required this.reasons,
    required this.comment,
    required this.responses,
    /// 後端記錄的「提出未完成」發起人用戶 id（普通單：`dealer_id`；盲盒：`doer_id`）
    required this.openingAuthorUserId,
    required this.openingTimeLabel,
  });

  final L10n l;
  final int? currentUserId;
  final List<dynamic> reasons;
  final String? comment;
  final List<dynamic>? responses;
  final int? openingAuthorUserId;
  final String openingTimeLabel;

  static const Color _entryBg = Color(0xFFF0F2F5);

  String _youOrPartnerForUid(int uid) {
    if (uid == 0 || currentUserId == null) {
      return l.partner;
    }
    return uid == currentUserId ? l.you : l.partner;
  }

  String _openerRoleLabel() {
    final openerUid = openingAuthorUserId;
    if (openerUid != null && openerUid != 0) {
      return _youOrPartnerForUid(openerUid);
    }
    return l.partner;
  }

  String _timeForResponse(Map<dynamic, dynamic> r) {
    final ts = r['timestamp'];
    if (ts == null) {
      return '';
    }
    final raw = ts is int ? ts : int.tryParse(ts.toString());
    if (raw == null || raw <= 0) {
      return '';
    }
    // 後端 PHP `time()` 為秒；若數值小於 1e12 則按秒處理
    final ms = raw < 1000000000000 ? raw * 1000 : raw;
    return localTimezone(DateTime.fromMillisecondsSinceEpoch(ms)) ?? '';
  }

  bool _mapHasImages(Map<dynamic, dynamic> entry) {
    final raw = entry['images'];
    if (raw is! List) {
      return false;
    }
    for (final e in raw) {
      if (e is Map && e['url'] != null && e['url'].toString().trim().isNotEmpty) {
        return true;
      }
    }
    return false;
  }

  Widget _imageWrap(Map<dynamic, dynamic> entry) {
    final raw = entry['images'];
    if (raw is! List || raw.isEmpty) {
      return const SizedBox.shrink();
    }
    final urls = <String>[];
    for (final e in raw) {
      if (e is Map && e['url'] != null) {
        final u = e['url'].toString();
        if (u.isNotEmpty) {
          urls.add(u);
        }
      }
    }
    if (urls.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: urls
            .map(
              (url) => ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              width: 88,
              height: 88,
              child: CachedNetworkImage(
                httpHeaders: getImageHeaders(),
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (_, __) => const ColoredBox(
                  color: Color(0xFFEEEEEE),
                  child: Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
                fadeInDuration: Duration.zero,
                fadeOutDuration: Duration.zero,
              ),
            ),
          ),
        )
            .toList(),
      ),
    );
  }

  static final TextStyle _fieldLabelStyle = TextStyle(fontSize: 14, color: AppColor.primary);
  static final TextStyle _fieldBodyStyle = TextStyle(fontSize: 14, color: AppColor.paragraph);

  Widget _card({
    required String roleLine,
    required List<Widget> bodyChildren,
    required Widget trailingImages,
    required bool hasImages,
  }) {
    if (bodyChildren.isEmpty && !hasImages) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
        decoration: BoxDecoration(
          color: _entryBg,
          borderRadius: BorderRadius.circular(8),
          border: Border(
            left: BorderSide(color: AppColor.primary.withOpacity(0.75), width: 3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              roleLine,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColor.title,
              ),
            ),
            if (bodyChildren.isNotEmpty) ...[
              const SizedBox(height: 6),
              ...bodyChildren,
            ],
            if (hasImages) trailingImages,
          ],
        ),
      ),
    );
  }

  List<Widget> _openingFieldWidgets() {
    final widgets = <Widget>[];
    final hasReasons = reasons.isNotEmpty;
    if (hasReasons) {
      widgets.add(
        Row(
          children: [
            Flexible(
              child: Wrap(
                runSpacing: 5,
                children: [
                  Text(
                    '${l.proposedReasons}: ',
                    style: _fieldLabelStyle,
                  ),
                  for (final r in reasons) ...[
                    Padding(
                      padding: const EdgeInsets.only(right: 5),
                      child: Text(
                        '#${Translation.fromFieldName('name', r).get(AppLocalization.currentLocale!)}',
                        style: _fieldBodyStyle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }
    final c = comment?.trim();
    if (hasReasons) {
      widgets.add(const SizedBox(height: 5));
    }
    widgets.add(
      ExpandableLabelBodyText(
        key: ValueKey('neg_open_dc_${c ?? ''}'),
        label: '${l.detailComment}: ',
        body: (c != null && c.isNotEmpty) ? c : l.noDetailComment,
        labelStyle: _fieldLabelStyle,
        bodyStyle: _fieldBodyStyle,
      ),
    );
    return widgets;
  }

  bool _shouldShowOpening() {
    if (reasons.isNotEmpty) {
      return true;
    }
    return comment != null && comment!.trim().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    if (_shouldShowOpening()) {
      final openerRole = _openerRoleLabel();
      final timePart = openingTimeLabel.trim().isEmpty ? '—' : openingTimeLabel.trim();
      children.add(
        _card(
          roleLine: '$openerRole · $timePart',
          bodyChildren: _openingFieldWidgets(),
          trailingImages: const SizedBox.shrink(),
          hasImages: false,
        ),
      );
    }

    for (final raw in responses ?? const <dynamic>[]) {
      if (raw is! Map) {
        continue;
      }
      final uid = (raw['id'] is int) ? raw['id'] as int : int.tryParse('${raw['id']}') ?? 0;
      final text = raw['text']?.toString() ?? '';
      final t = _timeForResponse(raw);
      final timePart = t.isEmpty ? '—' : t;
      final roleLine = '${_youOrPartnerForUid(uid)} · $timePart';
      final img = _imageWrap(raw);
      final hasImg = _mapHasImages(raw);
      final textTrim = text.trim();
      if (textTrim.isEmpty && !hasImg) {
        continue;
      }
      final responseChildren = <Widget>[];
      if (textTrim.isNotEmpty) {
        responseChildren.add(
          ExpandablePlainText(
            key: ValueKey('neg_resp_${uid}_${textTrim.hashCode}'),
            text: textTrim,
            style: TextStyle(color: AppColor.paragraph, fontSize: 14, height: 1.4),
            l: l,
          ),
        );
      }
      children.add(
        _card(
          roleLine: roleLine,
          bodyChildren: responseChildren,
          trailingImages: img,
          hasImages: hasImg,
        ),
      );
    }

    if (children.isEmpty) {
      return Text(
        l.juryEvidenceNoTimeline,
        style: TextStyle(color: AppColor.paragraph, fontSize: 14),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}
