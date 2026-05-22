import 'package:flutter/cupertino.dart';

class TabDataProvider extends ChangeNotifier {
  final Map<int, List<Map<String, dynamic>>> _tabData = {};
  final Set<int> _loadedTabs = {};

  List<Map<String, dynamic>> getTabData(int index) => _tabData[index] ?? [];

  bool isTabLoaded(int index) => _loadedTabs.contains(index);

  Future<void> loadTabData(int index) async {
    if (_loadedTabs.contains(index)) return; // 已加载，缓存
    try {
      // 模拟接口请求
      await Future.delayed(const Duration(seconds: 1));
      _tabData[index] = List.generate(5, (i) => {
        'title': '商品 $i (Tab $index)',
        'price': '${100 + i * 10}',
        'image': 'https://picsum.photos/200/200?random=$i',
        'time': '${i + 1}天前',
      });
      _loadedTabs.add(index);
      notifyListeners();
    } catch (_) {}
  }
}