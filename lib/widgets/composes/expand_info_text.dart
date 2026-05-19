import 'package:flutter/material.dart';
import 'package:info_popup/info_popup.dart';

class ExpandableInfoText extends StatefulWidget {
  const ExpandableInfoText({
    super.key,

    /// 行内显示文字
    required this.text,

    /// 弹窗显示内容
    /// 不传则默认使用 text
    this.popupText,

    this.textStyle,
    this.popupTextStyle,

    this.maxLines = 1,

    this.widthFactor = 0.9,

    this.icon,

    this.popupPadding = const EdgeInsets.all(8),

    this.borderRadius = 8,

    this.borderColor,

    this.backgroundColor = Colors.white,
  });

  final String text;

  final String? popupText;

  final TextStyle? textStyle;

  final TextStyle? popupTextStyle;

  final int maxLines;

  final double widthFactor;

  final Widget? icon;

  final EdgeInsets popupPadding;

  final double borderRadius;

  final Color? borderColor;

  final Color backgroundColor;

  @override
  State<ExpandableInfoText> createState() =>
      _ExpandableInfoTextState();
}

class _ExpandableInfoTextState
    extends State<ExpandableInfoText> {
  InfoPopupController? _controller;

  @override
  Widget build(BuildContext context) {
    final popupContent =
        widget.popupText ?? widget.text;

    return InfoPopupWidget(
      onControllerCreated: (controller) {
        _controller = controller;
      },

      dismissTriggerBehavior:
      PopupDismissTriggerBehavior.manuel,

      contentOffset: const Offset(0, 6),

      indicatorOffset: const Offset(0, 0),

      arrowTheme: InfoPopupArrowTheme(
        color: widget.backgroundColor,
      ),

      customContent: () => Container(
        width:
        MediaQuery.of(context).size.width *
            widget.widthFactor,

        padding: widget.popupPadding,

        decoration: BoxDecoration(
          color: widget.backgroundColor,

          borderRadius: BorderRadius.circular(
            widget.borderRadius,
          ),

          border: Border.all(
            color:
            widget.borderColor ??
                Colors.grey.shade300,
          ),

          boxShadow: [
            BoxShadow(
              blurRadius: 8,
              offset: const Offset(0, 2),
              color: Colors.black.withOpacity(0.08),
            ),
          ],
        ),

        child: Text(
          popupContent,
          style:
          widget.popupTextStyle ??
              const TextStyle(
                fontSize: 14,
              ),
        ),
      ),

      child: GestureDetector(
        behavior: HitTestBehavior.translucent,

        onTap: () {
          final controller = _controller;

          if (controller == null) return;

          if (controller.isShowing) {
            controller.dismissInfoPopup();
          } else {
            controller.show();
          }
        },

        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                widget.text,

                style:
                widget.textStyle ??
                    const TextStyle(
                      fontSize: 14,
                    ),

                maxLines: widget.maxLines,

                overflow: TextOverflow.ellipsis,

                softWrap: false,
              ),
            ),

            widget.icon ??
                const Padding(
                  padding: EdgeInsets.only(left: 2),
                  child: Icon(
                    Icons.arrow_drop_down,
                    size: 18,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}