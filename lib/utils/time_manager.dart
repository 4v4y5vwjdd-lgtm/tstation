
class TimeManager {
  static Duration _offset = Duration.zero;

  /// 在初始化页面获取数据后，调用此方法同步服务器时间
  static void sync({required DateTime serverTime}) {
    _offset = serverTime.difference(DateTime.now());
  }

  static DateTime get now => DateTime.now().add(_offset);
}