import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../styles/color.dart';
import '../../../utils/common.dart';
import '../../../widgets/layout_box.dart';

class NotificationLayout extends StatefulWidget {
  final String title;
  final String time;
  final String? subtitle;
  final String? imageUrl;
  final bool unread;
  final VoidCallback onTap;
  final bool expandable;

  const NotificationLayout({
    super.key,
    required this.title,
    required this.time,
    this.subtitle,
    this.imageUrl,
    required this.unread,
    required this.onTap,
    this.expandable = false,
  });

  @override
  State<NotificationLayout> createState() => _NotificationLayoutState();
}

class _NotificationLayoutState extends State<NotificationLayout> {
  bool _isExpanded = false;
  bool _needsExpand = false;
  final GlobalKey _textKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkTextOverflow();
    });
  }

  void _checkTextOverflow() {
    if (!widget.expandable || widget.subtitle == null) return;
    
    final RenderBox? renderBox = _textKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: widget.subtitle,
          style:  TextStyle(
            color: AppColor.paragraph,
            fontSize: 12,
          ),
        ),
        maxLines: 1,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout(maxWidth: renderBox.size.width);
      
      setState(() {
        _needsExpand = textPainter.didExceedMaxLines;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: GestureDetector(
        onTap:widget.onTap,
        onSecondaryTap: widget.expandable && _needsExpand ? () {
          setState(() {
            _isExpanded = !_isExpanded;
          });
        } : null,
        child: Stack(
          children: [
            LayoutBox(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    /// 标题 + 时间
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: Text(
                              widget.title,
                              style: const TextStyle(fontSize: 17),
                            ),
                          ),
                        ),
                        Text(
                          widget.time,
                          style: const TextStyle(fontSize: 10),
                        ),
                      ],
                    ),

                    const SizedBox(height: 5),

                    /// 图片 + 副标题
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (widget.imageUrl != null)
                          Container(
                            height: 50,
                            width: 50,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: appNetworkImage(widget.imageUrl!),
                                fit: BoxFit.cover,
                              ),
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),

                        if (widget.subtitle != null)
                          Expanded(
                            child: GestureDetector(
                              onTap: widget.expandable && _needsExpand ? () {
                                setState(() {
                                  _isExpanded = !_isExpanded;
                                });
                              } : null,
                              child: Text(
                                widget.subtitle!,
                                key: _textKey,
                                overflow: _isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                                maxLines: _isExpanded ? null : 1,
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: 12,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          )
                      ],
                    ),
                  ],
                ),
              ),
            ),

            /// 未读点
            if (widget.unread)
              Positioned(
                left: 3,
                top: 3,
                child: Container(
                  height: 8,
                  width: 8,
                  decoration: BoxDecoration(
                    color: AppColor.secondary,
                    shape: BoxShape.circle,
                  ),
                ),
              )
          ],
        ),
      ),
    );
  }
}