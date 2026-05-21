import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../l10n/l10n.dart';
import '../../services/local_storage.dart';
import '../../styles/color.dart';
import '../../utils/toast.dart';
import '../../widgets/keyword_box.dart';
import 'idle_market_search_history.dart';
import 'idle_market_search_result_screen.dart';

/// 闲置物品 — 搜寻物品 Tab（搜索框 + 最近搜索 + 热门搜索）。
class IdleMarketSearchScreen extends StatefulWidget {
  const IdleMarketSearchScreen({super.key});

  @override
  State<IdleMarketSearchScreen> createState() => _IdleMarketSearchScreenState();
}

class _IdleMarketSearchScreenState extends State<IdleMarketSearchScreen> {
  final TextEditingController _keywordController = TextEditingController();
  final LocalStorage _storage = GetIt.instance.get<LocalStorage>();

  List<String> _recentKeywords = [];
  bool _loadingRecent = true;

  @override
  void initState() {
    super.initState();
    _reloadRecent();
  }

  @override
  void dispose() {
    _keywordController.dispose();
    super.dispose();
  }

  Future<void> _reloadRecent() async {
    final list = await IdleMarketSearchHistory.loadRecent(_storage);
    if (!mounted) return;
    setState(() {
      _recentKeywords = list;
      _loadingRecent = false;
    });
  }

  Future<void> _openResult(String keyword) async {
    final l10n = L10n.of(context)!;
    final q = keyword.trim();
    if (q.isEmpty) {
      AppToast.info(l10n.keywordEmpty);
      return;
    }
    await IdleMarketSearchHistory.addRecent(_storage, q);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => IdleMarketSearchResultScreen(keyword: q),
      ),
    );
    await _reloadRecent();
  }

  Future<void> _clearRecent() async {
    await IdleMarketSearchHistory.clearRecent(_storage);
    await _reloadRecent();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Icon(Icons.search, color: AppColor.primary, size: 22),
            const SizedBox(width: 8),
            Text(
              l10n.idleMarketTabSearch,
              style: TextStyle(
                color: AppColor.title,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            SizedBox(
              height: 40,
              child: KeywordBox(
                minListHeight: 40,
                maxListHeight: 160,
                textEditingController: _keywordController,
                hintText: l10n.idleMarketTabSearch,
                onSubmitted: _openResult,
              ),
            ),
            const SizedBox(height: 24),
            if (!_loadingRecent && _recentKeywords.isNotEmpty) ...[
              _SectionHeader(
                title: l10n.idleMarketRecentSearch,
                trailing: TextButton(
                  onPressed: _clearRecent,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColor.paragraph,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    l10n.idleMarketClearRecent,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _KeywordChips(
                keywords: _recentKeywords,
                filled: true,
                onTap: _openResult,
              ),
              const SizedBox(height: 28),
            ],
            _SectionHeader(title: l10n.idleMarketHotSearch),
            const SizedBox(height: 12),
            _KeywordChips(
              keywords: IdleMarketSearchHistory.hotKeywords,
              filled: false,
              onTap: _openResult,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.trailing,
  });

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColor.title,
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _KeywordChips extends StatelessWidget {
  const _KeywordChips({
    required this.keywords,
    required this.filled,
    required this.onTap,
  });

  final List<String> keywords;
  final bool filled;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: keywords.map((word) {
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onTap(word),
            borderRadius: BorderRadius.circular(4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: filled ? AppColor.primary.withValues(alpha: 0.08) : Colors.transparent,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: filled ? Colors.transparent : AppColor.primary,
                  width: 1,
                ),
              ),
              child: Text(
                word,
                style: TextStyle(
                  fontSize: 14,
                  color: filled ? AppColor.title : AppColor.primary,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
