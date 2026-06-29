import 'package:flutter/foundation.dart' show Factory;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../l10n/l10n.dart';
import '../../services/api.dart';
import '../../utils/misc.dart';
import 'web_screen.dart';

/// 主頁底部導航「平台說明」頁：在 [IndexedStack] 內顯示 WebView，與主殼共用底部欄。
class PlatformGuideTab extends StatefulWidget {
  const PlatformGuideTab({
    super.key,
    this.initialAppIntroTab,
    this.initialAppIntroRevealJuryQa = false,
  });

  /// appintro H5 首次載入後要切到的分頁 key（如 `activate`），由 [DealAppLayout.initialAppIntroTab] 傳入。
  final String? initialAppIntroTab;

  /// 切到常見問題後是否自動展開陪審相關區塊（見 [DealAppLayout.initialAppIntroRevealJuryQa]）。
  final bool initialAppIntroRevealJuryQa;

  @override
  State<PlatformGuideTab> createState() => PlatformGuideTabState();
}

class PlatformGuideTabState extends State<PlatformGuideTab> {
  WebViewController? _controller;
  bool _loading = true;
  String? _error;
  bool _appliedPendingH5Tab = false;

  /// API 回傳的 `/appintro` 基底（無語種段），供切換語言後重新 [loadRequest]
  String? _baseIntroUrl;

  /// 當前 WebView 載入網址所對應的語言（用於 [didChangeDependencies] 檢測變更）
  Locale? _loadedLocale;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final loc = Localizations.localeOf(context);
    if (_controller == null ||
        _loading ||
        _error != null ||
        _baseIntroUrl == null ||
        _loadedLocale == null ||
        _loadedLocale == loc) {
      return;
    }
    _reloadForLocale(loc);
  }

  Future<void> _reloadForLocale(Locale loc) async {
    final c = _controller;
    if (c == null || !mounted) return;
    final lang = webAppIntroLangCode(loc);
    final fullUrl = appendAppIntroWebLang(_baseIntroUrl!, lang);
    _loadedLocale = loc;
    _appliedPendingH5Tab = false;
    await c.loadRequest(Uri.parse(fullUrl));
  }

  Future<void> _load() async {
    String? url;
    final resIntro = await Api().get(path: '/api/user/appintro-url');
    if (resIntro != null &&
        resIntro.success &&
        resIntro.data?['url'] != null) {
      url = resIntro.data!['url'].toString();
    }
    if (!mounted) return;
    if (url == null || url.isEmpty) {
      setState(() {
        _loading = false;
        _error = L10n.of(context)!.failDisplay;
      });
      return;
    }
    if (!mounted) return;

    _baseIntroUrl = url;
    final loc = Localizations.localeOf(context);
    final lang = webAppIntroLangCode(loc);
    final fullUrl = appendAppIntroWebLang(url, lang);
    _loadedLocale = loc;

    final pendingTab = widget.initialAppIntroTab;
    final revealJury = widget.initialAppIntroRevealJuryQa;
    final hasPendingTab = pendingTab != null &&
        pendingTab.isNotEmpty &&
        RegExp(r'^[a-z]+$').hasMatch(pendingTab);
    final String? categoryToClick = revealJury
        ? 'qa'
        : (hasPendingTab ? pendingTab : null);
    final needsIntroScript = categoryToClick != null || revealJury;

    final controller = await createAppIntroWebViewController(
      context,
      fullUrl,
      onPageFinished: needsIntroScript
          ? (_) {
        Future.microtask(() {
          if (!mounted || _appliedPendingH5Tab) return;
          final c = _controller;
          if (c == null) return;
          _appliedPendingH5Tab = true;
          final cat = categoryToClick ?? '';
          final rev = revealJury ? '1' : '0';
          c.runJavaScript(
            '(function(){var t="$cat",r="$rev";if(t==="activate"){if(typeof window.appintroGoToCategory==="function"){window.appintroGoToCategory("activate");}else if(typeof window.appintroShowCategory==="function"){window.appintroShowCategory("activate");history.replaceState(null,"","/appintro/activate");}}else if(t){var b=document.querySelector(".category-btn[data-category=\\""+t+"\\"]");if(b)b.click();}if(r==="1"){setTimeout(function(){var block=document.querySelector("[data-qa-jury-target=\\"1\\"]");if(!block)return;var btn=block.querySelector(".qa-block-chevron-btn:not(.show-popup)");if(btn)btn.click();try{block.scrollIntoView({behavior:"smooth",block:"start"});}catch(e){block.scrollIntoView(true);}},800);}})();',
          );
        });
      }
          : null,
    );

    setState(() {
      _controller = controller;
      _loading = false;
      _error = null;
    });
  }

  /// 系統返回鍵：WebView 可後退時消耗事件返回 true。
  Future<bool> tryGoBackInWebView() async {
    final c = _controller;
    if (c == null) return false;
    if (await c.canGoBack()) {
      await c.goBack();
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_error!, textAlign: TextAlign.center),
        ),
      );
    }
    final c = _controller!;
    // IndexedStack 內 WebView 若未鋪滿可用區域，部分機型上原生層高度為 0 或手勢被攔截，導致無法上下滑動。
    return SizedBox.expand(
      child: WebViewWidget(
        controller: c,
        gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
          Factory<VerticalDragGestureRecognizer>(
                () => VerticalDragGestureRecognizer(),
          ),
          Factory<HorizontalDragGestureRecognizer>(
                () => HorizontalDragGestureRecognizer(),
          ),
        },
      ),
    );
  }
}
