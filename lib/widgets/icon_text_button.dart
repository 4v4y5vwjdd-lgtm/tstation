import 'package:deal/config/definition.dart';
import 'package:flutter/material.dart';
import 'package:badges/badges.dart' as badges;

/// A two-row button composed with an icon and text.
/// The first row is icon and the second row is text
class IconTextButton extends StatelessWidget {
  /// [image] has higher presidency than [icon], if both [image] and [icon]
  /// is supplied, [image] will be displayed.
  ///
  /// If both [image] and [icon] is null, only [text] will be displayed.
  const IconTextButton({
    super.key,
    required this.onPress,
    this.icon,
    this.image,
    required this.text,
    this.badgeContent,
  });

  final VoidCallback onPress;
  final Icon? icon;
  final Image? image;
  final Text text;
  final String? badgeContent;

  @override
  Widget build(BuildContext context) {
    return badges.Badge(
      showBadge: badgeContent != null && badgeContent != '0',
      badgeStyle: const badges.BadgeStyle(
        badgeColor: AppColor.secondary,
        padding: EdgeInsets.all(6.5),
      ),
      badgeAnimation: const badges.BadgeAnimation.fade(
        animationDuration: Duration(seconds: 0),
      ),
      badgeContent: Text(
        badgeContent ?? '',
        style: TextStyle(
          fontSize: 12,
          color: AppColor.paragraph,
        ),
      ),
      child: TextButton(
        style: ButtonStyle(
          padding: MaterialStateProperty.all(const EdgeInsets.all(3)),
          // Disable splash
          overlayColor: MaterialStateProperty.all(Colors.transparent),
        ),
        onPressed: onPress,
        child: Column(
          children: [
            image != null
                ? Image(
                    image: image!.image,
                    frameBuilder: null,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const CircularProgressIndicator();
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Image.asset(
                        'assets/images/btn/file_not_found.png',
                        width: 50,
                        height: 50,
                      );
                    },
                    semanticLabel: image?.semanticLabel,
                    excludeFromSemantics: image!.excludeFromSemantics,
                    width: 50,
                    height: 50,
                    color: image?.color,
                    opacity: image?.opacity,
                    colorBlendMode: image?.colorBlendMode,
                    fit: image?.fit,
                    alignment: Alignment.center,
                    repeat: ImageRepeat.noRepeat,
                    centerSlice: image?.centerSlice,
                    matchTextDirection: image!.matchTextDirection,
                    gaplessPlayback: image!.gaplessPlayback,
                    isAntiAlias: image!.isAntiAlias,
                    filterQuality: image!.filterQuality,
                  )
                : Icon(
                    icon?.icon,
                    size: 48,
                    fill: icon?.fill,
                    weight: icon?.weight,
                    grade: icon?.grade,
                    opticalSize: icon?.opticalSize,
                    color: icon?.color,
                    shadows: icon?.shadows,
                    semanticLabel: icon?.semanticLabel,
                    textDirection: icon?.textDirection,
                  ),
            text
          ],
        ),
      ),
    );
  }
}
