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
  final VoidCallback? onDisplayed;

  const ZoomablePreviewImage({
    super.key,
    required this.imageUrl,
    required this.height,
    required this.width,
    this.borderRadius = 8,
    this.fit = BoxFit.cover,
    this.protectScreenOnPreview = true,
    this.onDisplayed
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
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (frame != null) {
              onDisplayed?.call();
            }
            return child;
          }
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
        barrierColor: Colors.black.withValues(alpha: 0.9),
        builder: (_) => Material(
          type: MaterialType.transparency,
          child: SafeArea(
            child: Stack(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(),
                  child: Center(
                    child: GestureDetector(
                      onTap: () {},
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

                // 2. 右上角关闭按钮
                Positioned(
                  top: 30,
                  right: 30,
                  child: IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 30,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black26, // 给按钮加一点半透明背景，防止在白图下看不见
                      shape: const CircleBorder(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        )
      );
    } finally {
      if (protectScreenOnPreview) {
        await ScreenProtector.preventScreenshotOff();
      }
    }
  }
}