import 'package:easy_image_viewer/easy_image_viewer.dart';
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:timeago/timeago.dart';

import '../styles/color.dart';
import '../styles/scroll_behavior.dart';

/// Config for packages / plugins

/// Custom localization for timeago package
/// Removed '約' and unnecessary separator spaces
/// Remark: month and year are unused
class CustomEnMessages implements LookupMessages {
  @override
  String prefixAgo() => '';
  @override
  String prefixFromNow() => '';
  @override
  String suffixAgo() => 'ago';
  @override
  String suffixFromNow() => 'later';
  @override
  String lessThanOneMinute(int seconds) => '$seconds ${seconds == 1 ? "second" : "seconds"} ';
  @override
  String aboutAMinute(int minutes) => '1 minute ';
  @override
  String minutes(int minutes) => '$minutes minutes ';
  @override
  String aboutAnHour(int minutes) => '1 hour ';
  @override
  String hours(int hours) => '$hours hours ';
  @override
  String aDay(int hours) => '1 day ';
  @override
  String days(int days) => '$days days ';
  @override
  String aboutAMonth(int days) => '1 month ';
  @override
  String months(int months) => '$months months ';
  @override
  String aboutAYear(int year) => '1 year ';
  @override
  String years(int years) => '$years years ';
  @override
  String wordSeparator() => '';
}

class CustomZhHKMessages implements LookupMessages {
  @override
  String prefixAgo() => '';
  @override
  String prefixFromNow() => '';
  @override
  String suffixAgo() => '前';
  @override
  String suffixFromNow() => '後';
  @override
  String lessThanOneMinute(int seconds) => '$seconds秒';
  @override
  String aboutAMinute(int minutes) => '1分鐘';
  @override
  String minutes(int minutes) => '$minutes分鐘';
  @override
  String aboutAnHour(int minutes) => '1小時';
  @override
  String hours(int hours) => '$hours小時';
  @override
  String aDay(int hours) => '1天';
  @override
  String days(int days) => '$days日';
  @override
  String aboutAMonth(int days) => '1個月';
  @override
  String months(int months) => '$months個月';
  @override
  String aboutAYear(int year) => '1年';
  @override
  String years(int years) => '$years年';
  @override
  String wordSeparator() => '';
}

class CustomZhMessages implements LookupMessages {
  @override
  String prefixAgo() => '';
  @override
  String prefixFromNow() => '';
  @override
  String suffixAgo() => '前';
  @override
  String suffixFromNow() => '后';
  @override
  String lessThanOneMinute(int seconds) => '$seconds秒';
  @override
  String aboutAMinute(int minutes) => '1分钟';
  @override
  String minutes(int minutes) => '$minutes分钟';
  @override
  String aboutAnHour(int minutes) => '1小时';
  @override
  String hours(int hours) => '$hours小时';
  @override
  String aDay(int hours) => '1天';
  @override
  String days(int days) => '$days日';
  @override
  String aboutAMonth(int days) => '1个月';
  @override
  String months(int months) => '$months个月';
  @override
  String aboutAYear(int year) => '1年';
  @override
  String years(int years) => '$years年';
  @override
  String wordSeparator() => '';
}

/// Theme for the SMS package
final defaultPinTheme = PinTheme(
  width: 45,
  height: 45,
  textStyle: const TextStyle(
    fontSize: 18,
    color: Colors.black,
    fontWeight: FontWeight.w400,
  ),
  decoration: BoxDecoration(
    border: Border.all(
      color: AppColor.paragraph.withOpacity(0.5),
      width: 0.5,
    ),
    borderRadius: BorderRadius.circular(5),
  ),
);
final focusedPinTheme = defaultPinTheme.copyDecorationWith(
  border: Border.all(
    color: AppColor.primary.withOpacity(0.7),
  ),
  borderRadius: BorderRadius.circular(8),
);

final submittedPinTheme = defaultPinTheme.copyWith(
  decoration: defaultPinTheme.decoration!.copyWith(
    color: AppColor.primary.withOpacity(0.1),
  ),
);
final errorPinTheme = defaultPinTheme.copyDecorationWith(
  border: Border.all(
    color: AppColor.error.withOpacity(0.7),
  ),
  borderRadius: BorderRadius.circular(8),
);

class CustomImageViewPager extends StatefulWidget {
  final EasyImageProvider easyImageProvider;
  final PageController pageController;
  final bool doubleTapZoomable;

  /// Callback for when the scale has changed, only invoked at the end of
  /// an interaction.
  final void Function(double)? onScaleChanged;

  /// Create new instance, using the [easyImageProvider] to populate the [PageView],
  /// and the [pageController] to control the initial image index to display.
  /// The optional [doubleTapZoomable] boolean defaults to false and allows double tap to zoom.
  const CustomImageViewPager({
    super.key,
    required this.easyImageProvider,
    required this.pageController,
    this.doubleTapZoomable = false,
    this.onScaleChanged,
  });

  @override
  State<CustomImageViewPager> createState() => _CustomImageViewPagerState();
}

class _CustomImageViewPagerState extends State<CustomImageViewPager> {
  bool _pagingEnabled = true;

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      physics: _pagingEnabled ? const PageScrollPhysics() : const NeverScrollableScrollPhysics(),
      key: GlobalObjectKey(widget.easyImageProvider),
      itemCount: widget.easyImageProvider.imageCount,
      controller: widget.pageController,
      scrollBehavior: DisableScrollGlow(),
      itemBuilder: (context, index) {
        return EasyImageView.imageWidget(
          widget.easyImageProvider.imageWidgetBuilder(context, index),
          key: Key('easy_image_view_$index'),
          doubleTapZoomable: widget.doubleTapZoomable,
          onScaleChanged: (scale) {
            if (widget.onScaleChanged != null) {
              widget.onScaleChanged!(scale);
            }

            setState(() {
              _pagingEnabled = scale <= 1.0;
            });
          },
        );
      },
    );
  }
}
