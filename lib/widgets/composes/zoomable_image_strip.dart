import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../styles/color.dart';
import '../../utils/remote_image_urls.dart';
import 'zoomable_preview_image.dart';

/// API `images` 数组：缩略图展示，点击放大原图；超过 [collapsedCount] 可展开。
class ZoomableImageStrip extends StatefulWidget {
  const ZoomableImageStrip({
    super.key,
    required this.images,
    required this.l,
    this.tileSize = 88,
    this.collapsedCount = 2,
    this.borderRadius = 6,
    this.needZoom = false,
    this.protectScreenOnPreview = false,
    this.topPadding = 0,
  });

  final List<dynamic>? images;
  final L10n l;
  final double tileSize;
  final int collapsedCount;
  final double borderRadius;
  final bool needZoom;
  final bool protectScreenOnPreview;
  final double topPadding;

  @override
  State<ZoomableImageStrip> createState() => _ZoomableImageStripState();
}

class _ZoomableImageStripState extends State<ZoomableImageStrip> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final maps = remoteImageMapsFromList(widget.images);
    if (maps.isEmpty) {
      return const SizedBox.shrink();
    }
    final showToggle = maps.length > widget.collapsedCount;
    final visible = (!showToggle || _expanded)
        ? maps
        : maps.take(widget.collapsedCount).toList();

    final tiles = visible
        .map(
          (map) => ZoomablePreviewImage.fromMap(
            map,
            width: widget.tileSize,
            height: widget.tileSize,
            borderRadius: widget.borderRadius,
            needZoom: widget.needZoom,
            protectScreenOnPreview: widget.protectScreenOnPreview,
          ),
        )
        .toList();

    return Padding(
      padding: EdgeInsets.only(top: widget.topPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: tiles,
          ),
          if (showToggle)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => setState(() => _expanded = !_expanded),
                icon: Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  size: 20,
                ),
                label: Text(
                  _expanded ? widget.l.juryCollapse : widget.l.juryExpand,
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColor.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
