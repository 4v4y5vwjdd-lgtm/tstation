import '../config/definition.dart';
import 'translation.dart';

class NotificationCategoryItem {
  final String category;
  final String categoryName;
  final List<NotificationTypeSubItem> list;

  NotificationCategoryItem({
    required this.category,
    required this.categoryName,
    required this.list,
  });

  factory NotificationCategoryItem.fromJson(Map<String, dynamic> json) {
    var subList = json['list'] as List? ?? [];
    return NotificationCategoryItem(
      category: json['category'] ?? '',
      categoryName: Translation.fromFieldName('category_name', json).get(AppLocalization.currentLocale!),
      list: subList.map((e) => NotificationTypeSubItem.fromJson(e)).toList(),
    );
  }
}

class NotificationTypeSubItem {
  final String typeKey;
  final String name;
  final String detail;
  bool pushEnabled; // 用户可以实时勾选切换

  NotificationTypeSubItem({
    required this.typeKey,
    required this.name,
    required this.pushEnabled,
    required this.detail,
  });

  factory NotificationTypeSubItem.fromJson(Map<String, dynamic> json) {
    return NotificationTypeSubItem(
      typeKey: json['type_key'] ?? '',
      name:  Translation.fromFieldName('name', json).get(AppLocalization.currentLocale!),
      pushEnabled: json['push_enabled'] ?? true,
      detail: Translation.fromFieldName('detail', json).get(AppLocalization.currentLocale!),
    );
  }
}