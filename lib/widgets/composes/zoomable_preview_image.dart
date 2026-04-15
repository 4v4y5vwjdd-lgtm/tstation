import 'package:flutter/material.dart';
import 'package:screen_protector/screen_protector.dart';

import '../../utils/common.dart';

class ZoomablePreviewImage extends StatelessWidget {
  final String imageUrl;
  final double height;
  final double width;
  final double borderRadius;
  final BoxFit fit;
  final bool protectScreenOnPreview;

  const ZoomablePreviewImage({
    super.key,
    required this.imageUrl,
    required this.height,
    required this.width,
    this.borderRadius = 8,
    this.fit = BoxFit.cover,
    this.protectScreenOnPreview = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openPreview(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: appImage(
          imageUrl,
          height: height,
          width: width,
          fit: fit,
        ),
      ),
    );
  }

  Future<void> _openPreview(BuildContext context) async {
    if (protectScreenOnPreview) {
      await ScreenProtector.preventScreenshotOn();
    }
    try {
      await showDialog(
        context: context,
        barrierColor: Colors.black.withOpacity(0.75),
        builder: (_) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(context).pop(),
          child: SafeArea(
            child: Center(
              child: GestureDetector(
                onTap: () {},
                onLongPress: () {},
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 4,
                  child: appImage(
                    imageUrl,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    } finally {
      if (protectScreenOnPreview) {
        await ScreenProtector.preventScreenshotOff();
      }
    }
  }
}