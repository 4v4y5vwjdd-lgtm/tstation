class UnreadCounts {
  final int order;
  final int chat;
  final int system;
  final int totalCount;
  UnreadCounts({this.order = 0, this.chat = 0, this.system = 0, this.totalCount = 0});

  factory UnreadCounts.fromJson(Map<String, dynamic> json){
    return UnreadCounts(
      order: json['order_counts'] ?? 0,
      chat: json['chat_counts'] ?? 0,
      system: json['system_counts'] ?? 0,
      totalCount: json['counts'] ?? 0,
    );
  }
}