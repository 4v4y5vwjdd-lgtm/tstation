import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import '../../../models/notification_setting_model.dart';
import '../../../services/api.dart';


class NotificationSettingsProvider extends ChangeNotifier {
  bool isLoading = true;

  // 全局开关与免打扰状态
  bool enablePush = true;
  String? quietStart;
  String? quietEnd;
  bool get isQuietModeEnabled => quietStart != null && quietEnd != null;
  // 动态多语言分类菜单列表
  List<NotificationCategoryItem> categories = [];

  /// 1. 初始化拉取后端配置
  Future<void> fetchSettings() async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await Api().get(path: 'api/notification/settings');
      if (response?.success ?? false) {
        final data = response?.data;
        GetIt.I.get<Logger>().d(data);
        if (data != null) {
          // 解析全局配置
          final global = data['global'];
          enablePush = global['enable_push'] ?? true;
          quietStart = global['quiet_start'];
          quietEnd = global['quiet_end'];

          // 解析大分类及子开关
          final List<dynamic> catList = data['categories'] ?? [];
          categories = catList.map((e) => NotificationCategoryItem.fromJson(e)).toList();
        }
      }
    } catch (e) {
      debugPrint('Fetch notification settings error: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleQuietMode(bool enabled) async {
    if (enabled) {
      // 开启时：若原本为空，则赋予默认时间段 22:00 ~ 08:00
      quietStart = '22:00:00';
      quietEnd = '08:00:00';
    } else {
      // 关闭时：全部清空
      quietStart = null;
      quietEnd = null;
    }
    notifyListeners();

    // 同步到后端数据库
    try {
      await Api().post(
        path: 'api/notification/settings/global',
        payload: {
          'enable_push': enablePush,
          'quiet_start': quietStart,
          'quiet_end': quietEnd,
        },
      );
    } catch (e) {
      debugPrint('Toggle quiet mode error: $e');
    }
  }

  /// 2. 切换单个子类型的通知开关 (直接 update 即可)
  Future<void> toggleType(NotificationTypeSubItem item, bool newValue) async {
    // 乐观更新：先改变 UI 状态，让用户感觉丝滑不卡顿
    item.pushEnabled = newValue;
    notifyListeners();

    try {
      final response = await Api().post(
        path: 'api/notification/settings/toggle',
        payload: {
          'type_key': item.typeKey,
          'push_enabled': newValue,
        },
      );

      // 如果后端判定失败，则回滚状态
      if (response == null || !response.success) {
        item.pushEnabled = !newValue;
        notifyListeners();
      }
    } catch (e) {
      item.pushEnabled = !newValue;
      notifyListeners();
      debugPrint('Toggle type error: $e');
    }
  }

  /// 3. 更新全局总开关或免打扰时间
  Future<void> updateGlobalSettings({bool? push, String? start, String? end}) async {
    if (push != null) enablePush = push;
    if (start != null) quietStart = start;
    if (end != null) quietEnd = end;
    notifyListeners();

    try {
      await Api().post(
        path: 'api/notification/settings/global',
        payload: {
          'enable_push': enablePush,
          'quiet_start': quietStart,
          'quiet_end': quietEnd,
        },
      );
    } catch (e) {
      debugPrint('Update global settings error: $e');
    }
  }
}