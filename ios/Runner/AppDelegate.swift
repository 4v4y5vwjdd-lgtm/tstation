import UIKit
import Flutter
import GoogleMaps

import AlipaySDK

@main
@objc class AppDelegate: FlutterAppDelegate {
    
    private func flutterCallNative(){
            let controller:FlutterViewController = window.rootViewController as! FlutterViewController
            let badgeChannel = FlutterMethodChannel(name: "badgeChannel/badge", binaryMessenger: controller.binaryMessenger)
                badgeChannel.setMethodCallHandler({ (call, result) in
                    if call.method == "clearBadge" {
                        UIApplication.shared.applicationIconBadgeNumber = 0
                        result(nil)
                    } else {
                        result(FlutterMethodNotImplemented)
                    }
                })
        }

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("AIzaSyB40ss9Tlgj-zBZxgbYHKpnBVLiJwefdPw")
    GeneratedPluginRegistrant.register(with: self)

      flutterCallNative()

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
