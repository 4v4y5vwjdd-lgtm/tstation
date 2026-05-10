/// 用接口下发的「服务器时刻」作锚点，之后用单调时钟 [Stopwatch] 推算当前服务器时间，
/// 避免用户修改手机系统时间后首页倒计时被误导（仍受休眠/杀进程后未重新同步影响）。
class ServerClock {
  static DateTime? _anchorUtc;
  static Stopwatch? _mono;

  /// [isoUtc] 为 ISO8601（建议带 `Z` 或时区偏移），解析失败则忽略。
  static void syncFromIso(String? isoUtc) {
    if (isoUtc == null || isoUtc.isEmpty) return;
    final parsed = DateTime.tryParse(isoUtc);
    if (parsed == null) return;
    _anchorUtc = parsed.toUtc();
    _mono = Stopwatch()..start();
  }

  /// 未同步前回退为 [DateTime.now]。
  static DateTime get now {
    final a = _anchorUtc;
    final m = _mono;
    if (a == null || m == null) return DateTime.now();
    return a.add(m.elapsed);
  }
}
