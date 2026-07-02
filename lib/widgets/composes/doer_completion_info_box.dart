import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../styles/color.dart';
import '../../utils/misc.dart';
import '../../utils/remote_image_urls.dart';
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
    this.images,
    this.needZoom = false,
    this.borderRadius,
    this.showShadow = true,
  });

  final String? title;
  final DateTime? finishTime;
  final String? remarks;
  final String? evidentUrl;
  final List<String>? evidentUrls;
  /// API `completion_evidence.images` 或同等结构。
  final List<dynamic>? images;
  final bool needZoom;

  final double? borderRadius;
  final bool showShadow;

  List<Map<dynamic, dynamic>> get _imageMaps {
    final fromApi = remoteImageMapsFromList(images);
    if (fromApi.isNotEmpty) return fromApi;
    if (evidentUrls != null && evidentUrls!.isNotEmpty) {
      return [
        for (final u in evidentUrls!)
          if (u.trim().isNotEmpty) {'url': u.trim()},
      ];
    }
    if (evidentUrl != null && evidentUrl!.trim().isNotEmpty) {
      return [
        {'url': evidentUrl!.trim()},
      ];
    }
    return const [];
  }

  bool get _hasContent =>
      finishTime != null ||
          (remarks != null && remarks!.trim().isNotEmpty) ||
          _imageMaps.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    if (!_hasContent) {
      return const SizedBox.shrink();
    }

    final l = L10n.of(context)!;
    final finishTimeLabel = finishTime == null ? null : localTimezone(finishTime);
    final imageMaps = _imageMaps;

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
            if (imageMaps.isNotEmpty) ...[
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
                children: imageMaps
                    .map(
                      (map) => ZoomablePreviewImage.fromMap(
                    map,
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
