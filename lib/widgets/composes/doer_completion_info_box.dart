import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../styles/color.dart';
import '../../utils/misc.dart';
import '../expandable_label_body_text.dart';
import '../layout_box.dart';
import 'zoomable_preview_image.dart';

/// 展示做者提交「确认完成」时的留言、完成时间与证明图片。
class DoerCompletionInfoBox extends StatelessWidget {
  const DoerCompletionInfoBox({
    super.key,
    this.title,
    this.finishTime,
    this.remarks,
    this.evidentUrl,
    this.evidentUrls,
    this.needZoom = false,
    this.borderRadius,
    this.showShadow = true,
  });

  final String? title;
  final DateTime? finishTime;
  final String? remarks;
  final String? evidentUrl;
  final List<String>? evidentUrls;
  final bool needZoom;

  /// 外框圆角；未传时 [LayoutBox] 默认 5。
  final double? borderRadius;

  /// 外框阴影；陪審頁可设 false，与同页其它卡片一致。
  final bool showShadow;

  List<String> get _imageUrls {
    if (evidentUrls != null && evidentUrls!.isNotEmpty) {
      return evidentUrls!.where((u) => u.trim().isNotEmpty).toList();
    }
    if (evidentUrl != null && evidentUrl!.trim().isNotEmpty) {
      return [evidentUrl!.trim()];
    }
    return const [];
  }

  bool get _hasContent =>
      finishTime != null ||
          (remarks != null && remarks!.trim().isNotEmpty) ||
          _imageUrls.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    if (!_hasContent) {
      return const SizedBox.shrink();
    }

    final l = L10n.of(context)!;
    final finishTimeLabel = finishTime == null ? null : localTimezone(finishTime);

    return LayoutBox(
      title: title ?? l.completionInfo,
      borderRadius: borderRadius,
      showShadow: showShadow,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (finishTimeLabel != null) ...[
              Row(
                children: [
                  Text(
                    '${l.finishTime}: ',
                    style: TextStyle(
                      color: AppColor.title,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    finishTimeLabel,
                    style: TextStyle(
                      color: AppColor.paragraph,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
            ],
            if (remarks != null && remarks!.trim().isNotEmpty)
              ExpandableLabelBodyText(
                key: ValueKey('doer_completion_dc_${remarks!.trim()}'),
                label: '${l.detailComment}: ',
                body: remarks!.trim(),
                labelStyle: TextStyle(
                  color: AppColor.title,
                  fontSize: 14,
                ),
                bodyStyle: TextStyle(
                  color: AppColor.paragraph,
                  fontSize: 14,
                ),
              ),
            if (_imageUrls.isNotEmpty) ...[
              const SizedBox(height: 5),
              Text(
                '${l.finishImage}: ',
                style: TextStyle(
                  color: AppColor.title,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _imageUrls
                    .map(
                      (url) => ZoomablePreviewImage(
                    imageUrl: url,
                    height: 100,
                    width: 100,
                    needZoom: needZoom,
                  ),
                )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
