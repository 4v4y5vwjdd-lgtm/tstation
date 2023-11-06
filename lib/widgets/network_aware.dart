import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_dialogs/dialogs.dart';
import 'package:provider/provider.dart';

import '../enums/network_status.dart';
import '../styles/color.dart';
import '../utils/toast.dart';

/// Return a different widget if network is offline
class NetworkAware extends StatelessWidget {
  final Widget onlineChild;
  final Widget offlineChild;
  const NetworkAware({
    super.key,
    required this.onlineChild,
    required this.offlineChild,
  });
  @override
  Widget build(BuildContext context) {
    NetworkStatus networkStatus = Provider.of<NetworkStatus>(context);
    if (networkStatus == NetworkStatus.online) {
      return onlineChild;
    } else {
      // This timer is for getting the BuildContext in order to show the dialog
      Timer(const Duration(milliseconds: 100), () {
        Dialogs.materialDialog(
          context: context,
          title: '未連接網絡',
          msg: '請連接網絡後繼續',
          actions: [
            ElevatedButton(
              onPressed: () async {
                context.loaderOverlay.show();
                // This timer is for checking connectivity repeatedly until available / no connection after 10 seconds
                Timer.periodic(const Duration(seconds: 1), (timer) async {
                  if (timer.tick == 10) {
                    AppToast.alert('連接失敗');
                    timer.cancel();
                    context.loaderOverlay.hide();
                  }
                  ConnectivityResult res = await Connectivity().checkConnectivity();
                  if (res != ConnectivityResult.none) {
                    timer.cancel(); // Stop the timer if connection is available
                    if (context.mounted) {
                      Navigator.of(context).pop();
                      context.loaderOverlay.hide();
                    }
                  }
                });
              },
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: AppColor.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                padding: EdgeInsets.zero,
                fixedSize: const Size(75, 5),
              ),
              child: const Text(
                '重試',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        );
      });
      return offlineChild;
    }
  }
}
