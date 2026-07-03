import 'package:flutter/foundation.dart' show Factory;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../l10n/l10n.dart';
import '../../services/api.dart';
import '../../utils/misc.dart';
import 'web_screen.dart';

/// 主頁底部導航「平台說明」頁：在 [IndexedStack] 內常駐 WebView，與主殼共用底部欄。
/// activate / 四 Tab 切換由 Dart 狀態驅動，不依賴 WebView history。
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

  String? _baseIntroUrl;
  Locale? _loadedLocale;
  String? _appIntroTab;

  /// 當前是否顯示 activate 獨立頁（由 App 狀態維護，非 WebView history）。
  bool _isActivateView = false;

  /// 從 activate 返回時 loadRequest 的四 Tab 地址。
  String? _activateReturnUrl;

  /// 最近一次四 Tab appintro 完整 URL（H5 內跳 activate 前記錄來源 Tab）。
  String? _lastFourTabUrl;

  @override
  void initState() {
    super.initState();
    _appIntroTab = widget.initialAppIntroTab;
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

  String _mainAppIntroUrl([Locale? loc]) {
    final effective = loc ?? _loadedLocale ?? Localizations.localeOf(context);
    return appendAppIntroWebLang(
      _baseIntroUrl!,
      webAppIntroLangCode(effective),
    );
  }

  Future<void> _reloadForLocale(Locale loc) async {
    final c = _controller;
    if (c == null || !mounted) return;
    final lang = webAppIntroLangCode(loc);
    final fullUrl = _isActivateView
        ? appendAppIntroWebLang(_baseIntroUrl!, lang, tab: 'activate')
        : appendAppIntroWebLang(_baseIntroUrl!, lang, tab: _appIntroTab);
    if (_isActivateView) {
      _activateReturnUrl = appendAppIntroWebLang(_baseIntroUrl!, lang);
    }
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
    final pendingTab = widget.initialAppIntroTab;
    final revealJury = widget.initialAppIntroRevealJuryQa;
    final hasPendingTab = pendingTab != null &&
        pendingTab.isNotEmpty &&
        RegExp(r'^[a-z]+$').hasMatch(pendingTab);
    _appIntroTab = revealJury
        ? 'qa'
        : (hasPendingTab ? pendingTab : null);

    final openActivate = _appIntroTab == 'activate';
    if (openActivate) {
      _isActivateView = true;
      _activateReturnUrl = appendAppIntroWebLang(url, lang);
    }

    final fullUrl = appendAppIntroWebLang(url, lang, tab: _appIntroTab);
    _loadedLocale = loc;

    final needsIntroScript = (_appIntroTab != null &&
        _appIntroTab != 'activate') ||
        revealJury;

    final controller = createAppIntroWebViewController(
      context,
      fullUrl,
      onPageFinished: (finishedUrl) => _onPageFinished(
        finishedUrl,
        needsIntroScript: needsIntroScript,
        revealJury: revealJury,
      ),
      appIntroNavigationHandler: _handleAppIntroNavigation,
    );

    setState(() {
      _controller = controller;
      _loading = false;
      _error = null;
    });
  }

  void _onPageFinished(
      String url, {
        required bool needsIntroScript,
        required bool revealJury,
      }) {
    if (_isActivateAppIntroUrl(url)) {
      _isActivateView = true;
    } else if (_isAppIntroFourTabUrl(url)) {
      _isActivateView = false;
      _lastFourTabUrl = url;
    }

    if (!needsIntroScript) return;
    Future.microtask(() {
      if (!mounted || _appliedPendingH5Tab) return;
      final c = _controller;
      if (c == null) return;
      _appliedPendingH5Tab = true;
      final cat = _appIntroTab ?? '';
      final rev = revealJury ? '1' : '0';
      c.runJavaScript(
        '(function(){var t="$cat",r="$rev";if(t){var b=document.querySelector(".category-btn[data-category=\\""+t+"\\"]");if(b)b.click();}if(r==="1"){setTimeout(function(){var block=document.querySelector("[data-qa-jury-target=\\"1\\"]");if(!block)return;var btn=block.querySelector(".qa-block-chevron-btn:not(.show-popup)");if(btn)btn.click();try{block.scrollIntoView({behavior:"smooth",block:"start"});}catch(e){block.scrollIntoView(true);}},800);}})();',
      );
    });
  }

  /// 攔截 H5 跳 activate / services / jiebplan：留在 appintro 四 Tab 內導航。
  Future<NavigationDecision?> _handleAppIntroNavigation(
      NavigationRequest request,
      ) async {
    final c = _controller;
    if (c == null) return null;

    final current = await c.currentUrl();

    if (current != null &&
        _isAppIntroFourTabUrl(current) &&
        (_isJiebplanUrl(request.url) ||
            _isPromotersRewardsUrl(request.url))) {
      _lastFourTabUrl = current;
      return null;
    }

    final inlineTarget = _inAppIntroInlineNavTarget(request.url);
    if (inlineTarget != null &&
        current != null &&
        (_isAppIntroFourTabUrl(current) || _isServicesPlanUrl(current))) {
      if (_isAppIntroFourTabUrl(current)) {
        _lastFourTabUrl = current;
      }
      await _runAppIntroQaNavigate(inlineTarget);
      return NavigationDecision.prevent;
    }

    if (!_isActivateAppIntroUrl(request.url)) return null;

    if (current == null || _isActivateAppIntroUrl(current)) {
      return null;
    }

    if (_isAppIntroFourTabUrl(current)) {
      _activateReturnUrl = current;
    } else if (_lastFourTabUrl != null) {
      _activateReturnUrl = _lastFourTabUrl;
    } else {
      _activateReturnUrl = _mainAppIntroUrl();
    }

    _isActivateView = true;
    await c.loadRequest(Uri.parse(request.url));
    return NavigationDecision.prevent;
  }

  Future<void> _runAppIntroQaNavigate(String target) async {
    final c = _controller;
    if (c == null) return;
    final escaped = target.replaceAll('\\', '\\\\').replaceAll('"', '\\"');
    await c.runJavaScript(
      '(function(){if(typeof window.appintroQaNavigate==="function"){window.appintroQaNavigate("$escaped");return;}if(typeof window.appintroGoToCategory==="function"&&"$escaped"==="qa"){window.appintroGoToCategory("qa");}})();',
    );
  }

  Future<void> _restoreFourTabAppIntro({String? tab}) async {
    final c = _controller;
    if (c == null || _baseIntroUrl == null) return;
    final backUrl = _lastFourTabUrl ?? _mainAppIntroUrl();
    _isActivateView = false;
    _appliedPendingH5Tab = false;
    _lastFourTabUrl = backUrl;
    await c.loadRequest(Uri.parse(backUrl));
    if (tab != null && tab.isNotEmpty) {
      final escapedTab = tab.replaceAll('\\', '\\\\').replaceAll('"', '\\"');
      await c.runJavaScript(
        '(function(){var b=document.querySelector(".category-btn[data-category=\\"$escapedTab\\"]");if(b)b.click();})();',
      );
    }
  }

  /// 系統返回：activate → loadRequest 回四 Tab；四 Tab → 交給外層回首页。
  Future<bool> tryGoBackInWebView() async {
    final c = _controller;
    if (c == null) return false;

    final currentUrl = await c.currentUrl();
    final onActivate = _isActivateView ||
        (currentUrl != null && _isActivateAppIntroUrl(currentUrl));

    if (onActivate) {
      if (_baseIntroUrl == null || !mounted) return false;
      final backUrl = _activateReturnUrl ?? _mainAppIntroUrl();
      _isActivateView = false;
      _appIntroTab = null;
      _appliedPendingH5Tab = false;
      _lastFourTabUrl = backUrl;
      await c.loadRequest(Uri.parse(backUrl));
      return true;
    }

    if (currentUrl != null && _isAppIntroFourTabUrl(currentUrl)) {
      return false;
    }

    if (currentUrl != null && _isPromotersRewardsUrl(currentUrl)) {
      await _restoreFourTabAppIntro(tab: 'invite');
      return true;
    }

    if (currentUrl != null && _isServicesPlanUrl(currentUrl)) {
      await _restoreFourTabAppIntro(tab: 'invite');
      return true;
    }

    if (currentUrl != null && _isJiebplanUrl(currentUrl)) {
      await _restoreFourTabAppIntro(tab: 'invite');
      return true;
    }

    if (await c.canGoBack()) {
      await c.goBack();
      final after = await c.currentUrl();
      if (after != null && _isServicesPlanUrl(after)) {
        await _restoreFourTabAppIntro(tab: 'invite');
      }
      return true;
    }
    return false;
  }

  static String? _inAppIntroInlineNavTarget(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    final path = uri.path;
    if (RegExp(r'/services(/|$)').hasMatch(path)) {
      if (RegExp(r'/services/promoters/rewards/?$').hasMatch(path)) {
        return null;
      }
      if (uri.fragment == 'common-prosperity' ||
          path.contains('user-plans') ||
          path == '/services' ||
          path.endsWith('/services/')) {
        return 'common-prosperity';
      }
      return 'common-prosperity';
    }
    return null;
  }

  static bool _isJiebplanUrl(String url) {
    final path = Uri.tryParse(url)?.path ?? '';
    return RegExp(r'/jiebplan/?$').hasMatch(path);
  }

  static bool _isPromotersRewardsUrl(String url) {
    final path = Uri.tryParse(url)?.path ?? '';
    return RegExp(r'/services/promoters/rewards/?$').hasMatch(path);
  }

  static bool _isServicesPlanUrl(String url) {
    if (_isPromotersRewardsUrl(url)) return false;
    final path = Uri.tryParse(url)?.path ?? '';
    return RegExp(r'/services(/|$)').hasMatch(path);
  }

  static bool _isActivateAppIntroUrl(String url) {
    final path = Uri.tryParse(url)?.path ?? '';
    return RegExp(r'/appintro/activate(/|$)').hasMatch(path);
  }

  static bool _isAppIntroFourTabUrl(String url) {
    final path = Uri.tryParse(url)?.path ?? '';
    if (!RegExp(r'/appintro(/|$)').hasMatch(path)) return false;
    return !_isActivateAppIntroUrl(url);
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
