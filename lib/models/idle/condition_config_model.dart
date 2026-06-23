class ConditionConfigItem {
  final int value;
  final String title;
  final String description;

  ConditionConfigItem({
    required this.value,
    required this.title,
    required this.description,
  });

  factory ConditionConfigItem.fromJson(Map<String, dynamic> json) {
    return ConditionConfigItem(
      value: json['value'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
    );
  }
}