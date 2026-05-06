import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config/definition.dart';
import '../main.dart';
import '../services/notification_handler.dart';

/// The page that is shown when the app's initialization is in progress
class CustomSplashScreen extends StatefulWidget {
  /// Logo of the splash view.
  final Widget logo;

  /// Loading indicator of the splash view.
  final Widget loadingIndicator;

  /// Show and hide app status/navigation bar on the splash view.
  final bool showStatusBar;

  /// The future to call for initialization
  final Future future;

  /// For google font to correctly identify the initial app language
  final Locale locale;

  /// Page to be pushed after initialization
  final Widget done;

  const CustomSplashScreen({
    super.key,
    required this.logo,
    required this.loadingIndicator,
    required this.future,
    required this.done,
    this.showStatusBar = true,
    required this.locale,
  });

  @override
  State<CustomSplashScreen> createState() => _CustomSplashScreenState();
}

class _CustomSplashScreenState extends State<CustomSplashScreen> {
  /// [hideStatusBar] is used to hide status bar on the splash view.
  void hideStatusBar(bool value) {
    if (value == false) {
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: [],
      );
    } else {
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: [
          SystemUiOverlay.bottom,
          SystemUiOverlay.top,
        ],
      );
    }
  }

  @override
  void initState() {
    hideStatusBar(widget.showStatusBar);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await widget.future.then((value) async {
        Navigator.of(navigatorKey.currentContext!).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => widget.done,
          ),
          (route) => false,
        );
        // For google font to correctly identify the initial app language
        DealApp.setLocale(navigatorKey.currentContext!, widget.locale);
        Global.initialized = true;

        Future.delayed(const Duration(milliseconds: 100), () {
          NotificationHandler.releasePendingNotifications();
        });

      });
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Align(
            alignment: Alignment.center,
            child: widget.logo,
          ),
          Positioned(
            top: MediaQuery.of(context).size.height / 2 + 60,
            left: 0,
            right: 0,
            child: Align(
              alignment: Alignment.center,
              child: widget.loadingIndicator,
            ),
          ),
        ],
      ),
    );
  }
}
