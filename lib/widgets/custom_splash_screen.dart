import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';

import '../main.dart';
import '../models/review.dart';
import '../models/user.dart';
import '../services/api.dart';
import '../utils/dialog.dart';
import '../utils/network.dart';

class CustomSplashScreen extends StatefulWidget {
  /// Logo of the splash view.
  final Widget logo;

  /// Loading indicator of the splash view.
  final Widget loadingIndicator;

  /// Show and hide app status/navigation bar on the splash view.
  final bool showStatusBar;

  final Future future;
  final Locale locale;

  final Widget done;
  final Uri? initialUri;
  const CustomSplashScreen({
    super.key,
    required this.logo,
    required this.loadingIndicator,
    required this.future,
    required this.done,
    this.showStatusBar = true,
    this.initialUri,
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
        DealApp.setLocale(context, widget.locale);
        if (GetIt.instance.get<User>().isLoggedIn) {
          var res = await Api().get(
            path: '/api/review/check-unpublished',
          );
          Review? review;
          String? days;
          if (res?.success ?? false) {
            if (res?.data?['review'] != null) {
              review = Review.fromJson(res!.data!['review']);
            }
            days = res?.data?['delay_days'].toString();
          }
          if (review != null && navigatorKey.currentContext!.mounted) {
            unpublishedReviewDialog(
              context: navigatorKey.currentContext!,
              review: review,
              days: days!,
            );
          }
          if (widget.initialUri != null) {
            handleDeepLink(widget.initialUri!);
          }
        }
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
