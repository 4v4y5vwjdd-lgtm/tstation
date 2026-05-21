/// 首页 UI 预览数据（联调前展示用，非业务模型 / API）。
typedef IdleMarketPreviewRow = ({
String title,
num price,
List<String> imageUrls,
DateTime publishedAt,
});

/// 按标题过滤预览数据。
List<IdleMarketPreviewRow> filterIdleMarketPreviewRows(String keyword) {
  final q = keyword.trim().toLowerCase();
  var rows = idleMarketPreviewRows();
  if (q.isNotEmpty) {
    rows = rows.where((row) => row.title.toLowerCase().contains(q)).toList();
  }
  return rows;
}

List<IdleMarketPreviewRow> idleMarketPreviewRows() => [
  (
  title: '九成新單車，送鎖',
  price: 380,
  imageUrls: ['https://picsum.photos/seed/idle1/400/400'],
  publishedAt: DateTime.now().subtract(const Duration(hours: 2)),
  ),
  (
  title: 'IKEA 書桌連椅IKEA書桌連椅IKEA書桌連椅IKEA書桌連椅IKEA書桌連椅IKEA 書桌連椅IKEA 書桌連椅IKEA 書桌連椅IKEA 書桌連椅IKEA 書桌連椅IKEA 書桌連椅IKEA 書桌連椅',
  price: 200,
  imageUrls: [
    'https://picsum.photos/seed/idle2a/300/300',
    'https://picsum.photos/seed/idle2b/300/300',
  ],
  publishedAt: DateTime.now().subtract(const Duration(days: 1)),
  ),
  (
  title: '嬰兒推車，可面交',
  price: 650,
  imageUrls: [
    'https://picsum.photos/seed/idle3a/280/280',
    'https://picsum.photos/seed/idle3b/280/280',
    'https://picsum.photos/seed/idle3c/280/280',
  ],
  publishedAt: DateTime.now().subtract(const Duration(days: 3)),
  ),
  (
  title: '咖啡機，少用',
  price: 1200,
  imageUrls: <String>[],
  publishedAt: DateTime.now().subtract(const Duration(hours: 5)),
  ),
  (
  title: 'Switch 遊戲機連兩隻手掣',
  price: 1680,
  imageUrls: ['https://picsum.photos/seed/idle5/400/400'],
  publishedAt: DateTime.now().subtract(const Duration(minutes: 35)),
  ),
  (
  title: '北歐風檯燈，暖光',
  price: 88,
  imageUrls: [
    'https://picsum.photos/seed/idle6a/300/300',
    'https://picsum.photos/seed/idle6b/300/300',
  ],
  publishedAt: DateTime.now().subtract(const Duration(hours: 12)),
  ),
  (
  title: '兒童繪本一套共20本',
  price: 150,
  imageUrls: ['https://picsum.photos/seed/idle7/400/400'],
  publishedAt: DateTime.now().subtract(const Duration(days: 5)),
  ),
  (
  title: '摺疊式跑步機，自取',
  price: 2200,
  imageUrls: ['https://picsum.photos/seed/idle8/400/400'],
  publishedAt: DateTime.now().subtract(const Duration(days: 7)),
  ),
  (
  title: 'Muji 收納箱四個',
  price: 60,
  imageUrls: <String>[],
  publishedAt: DateTime.now().subtract(const Duration(days: 2)),
  ),
];
