import 'package:timeago/timeago.dart';

/// Config for packages / plugins

/// Custom localization for timeago package
/// Removed '約' and unnecessary separator spaces
/// Remark: month and year are unused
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
