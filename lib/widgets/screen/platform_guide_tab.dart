import 'package:flutter/foundation.dart' show Factory;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../l10n/l10n.dart';
import '../../services/api.dart';
import 'web_screen.dart';

/// 主頁底部導航「平台說明」頁：在 [IndexedStack] 內顯示 WebView，與主殼共用底部欄。
class PlatformGuideTab extends StatefulWidget {
  const PlatformGuideTab({
    super.key,
    this.initialAppIntroTab,
  });

  /// appintro H5 首次載入後要切到的分頁 key（如 `activate`），由 [DealAppLayout.initialAppIntroTab] 傳入。
  final String? initialAppIntroTab;

  @override
  State<PlatformGuideTab> createState() => PlatformGuideTabState();
}

class PlatformGuideTabState extends State<PlatformGuideTab> {
  WebViewController? _controller;
  bool _loading = true;
  String? _error;
  bool _appliedPendingH5Tab = false;

  @override
  void initState() {
    super.initState();
    _load();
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

    final pendingTab = widget.initialAppIntroTab;
    final hasPending = pendingTab != null &&
        pendingTab.isNotEmpty &&
        RegExp(r'^[a-z]+$').hasMatch(pendingTab);

    final controller = createAppIntroWebViewController(
      context,
      url,
      onPageFinished: hasPending
          ? (_) {
        Future.microtask(() {
          if (!mounted || _appliedPendingH5Tab) return;
          final c = _controller;
          if (c == null) return;
          _appliedPendingH5Tab = true;
          c.runJavaScript(
            '(function(){var b=document.querySelector(".category-btn[data-category=\\"$pendingTab\\"]");if(b)b.click();})();',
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
