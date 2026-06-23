import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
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
  final bool isCircle;
  final bool needZoom;
  final double previewBarrierAlpha; // 放大后背景的透明度 (0.0 到 1.0,)
  final bool canZoom;

  const ZoomablePreviewImage(
      {super.key,
      required this.imageUrl,
      required this.height,
      required this.width,
      this.borderRadius = 8,
      this.fit = BoxFit.cover,
      this.protectScreenOnPreview = true,
      this.onDisplayed,
      this.isCircle = false,
      this.needZoom = true,
      this.previewBarrierAlpha=0.9,
      this.canZoom =true});


  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: canZoom ? () => _openPreview(context) : null,
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          borderRadius: isCircle ? null : BorderRadius.circular(borderRadius),
          shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: appImage(
                imageUrl,
                fit: fit,
                frameBuilder:
                    (context, child, frame, wasSynchronouslyLoaded) {
                  if (frame != null) {
                    onDisplayed?.call();
                  }
                  return child;
                },
              ),
            ),

            // 2. 顶层放大的图标
            if(needZoom)
              IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black38,
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset(
                    'assets/images/btn/zoom_in.png', // 替换为你实际的资源路径
                    width: 40, // 对应之前的 size: 40
                    height: 40,
                    color: Colors.white70, // 如果你的图片是单色位图，可以用 color 属性直接着色
                    fit: BoxFit.contain,
                  ),
                ),
              )
          ],
        ),
      )
    );
  }

  Future<void> _openPreview(BuildContext context) async {
    if (protectScreenOnPreview) {
      await ScreenProtector.preventScreenshotOn();
    }
    await showDialog(
        context: context,
        barrierColor: Colors.black.withValues(alpha: previewBarrierAlpha),
        builder: (_) => Material(
              type: MaterialType.transparency,
              child: SafeArea(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Padding(

                        padding: const EdgeInsets.only(top: 100, bottom: 40, left: 24, right: 24),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.of(context).pop(),
                          child: Center(
                            child: GestureDetector(
                              onTap: () {}, // 阻止点击图片关闭
                              child: InteractiveViewer(
                                minScale: 0.8,
                                maxScale: 4,
                                child: appImage(
                                  imageUrl,
                                  fit: BoxFit.contain, // 确保图片按比例缩放在安全区内
                                ),
                              ),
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
                          Icons.close, // 你的自定义图标
                          color: Colors.white, // 图标颜色为白色
                          size: 30, // 图标大小
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black26,
                          // 给按钮加一点半透明背景，防止在白图下看不见
                          shape: const CircleBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ));
  }
}
