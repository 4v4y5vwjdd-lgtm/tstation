import 'package:intl/intl.dart';

/// 陪審相關 API 多為 ISO8601；解析後用裝置本地時區顯示。
String formatJuryDateTimeForDisplay(String? raw) {
  if (raw == null || raw.isEmpty) {
    return '';
  }
  try {
    final dt = DateTime.parse(raw);
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(dt.toLocal());
  } catch (_) {
    return raw;
  }
}
