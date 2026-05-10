import UIKit
import Flutter
import GoogleMaps

import AlipaySDK

@main
@objc class AppDelegate: FlutterAppDelegate {
    
    private func flutterCallNative(){
            // 注册渠道
            let controller:FlutterViewController = window.rootViewController as! FlutterViewController
            // flutterCallNative 为Flutter中的声明的渠道名
            let channel = FlutterMethodChannel(name: "UnipayChannel", binaryMessenger: controller.binaryMessenger)
            channel.setMethodCallHandler { (call, res) in
             print("正在执行原生方法，传入的参数是：" + call.method)
                // 根据函数名做不同的处理
                switch(call.method) {
                    // 这里就是Flutter中声名的方法名
                    case "payAliPayMiniPro":
                        // 这里为了减少方法里的内容又创建了一个新得方法，其实完全可以下面方法的完全的放入到此处
                        self.payAliPayMiniPro(call: call, result: res)
                    default:
                        res(nil)
                }
            }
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
    
    private func payAliPayMiniPro(call: FlutterMethodCall, result: @escaping FlutterResult) {
        if let params = call.arguments as? [String: Any],
           let dataString = params["data"] as? String {

            // Convert JSON string to Data
            if let data = dataString.data(using: .utf8) {
                do {
                    // Deserialize the JSON data into a dictionary
                    if let dataDict = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                        // Now you can use dataDict
                        //print("Parsed JSON Dictionary: \(dataDict)")

                        // Call the payment method with the parsed data
                        let payDataJsonData = try JSONSerialization.data(withJSONObject: dataDict, options: .prettyPrinted)
                        if let payDataJsonStr = String(data: payDataJsonData, encoding: .utf8) {
                            // Use payDataJsonStr
                            print(payDataJsonStr)
                            
                            // Call the payment method
                            UMSPPPayUnifyPayPlugin.pay(withPayChannel: CHANNEL_ALIMINIPAY, payData: payDataJsonStr) { resultCode, resultInfo in

                                if let resultCodeUnwrapped = resultCode {
                                    if resultCodeUnwrapped == "1003" {
                                        // Safely handle resultInfo
                                        self.showAlert(title: "通知", message: "请安装支付宝APP")
                                    } else {
                                        self.showToast(message: resultInfo ?? "Unknown result")
                                    }
                                }
                                // Handle the result here, e.g., show an alert
                                //self.showAlert(title: "resultCode = \(resultCode)\nresultInfo = \(resultInfo)")
                            }
                        }
                    } else {
                        print("Failed to convert JSON string to dictionary")
                        result(FlutterError(code: "INVALID_JSON", message: "Could not convert JSON string to dictionary", details: nil))
                    }
                } catch {
                    print("Error serializing JSON: \(error.localizedDescription)")
                    result(FlutterError(code: "JSON_SERIALIZATION_ERROR", message: "Failed to serialize JSON", details: nil))
                }
            } else {
                print("Could not convert string to data")
                result(FlutterError(code: "DATA_CONVERSION_ERROR", message: "Could not convert string to data", details: nil))
            }
        } else {
            print("Invalid parameters or data format")
            result(FlutterError(code: "INVALID_ARGUMENT", message: "Invalid parameters or data format", details: nil))
        }
        
        result("调用成功了") // Optionally call this after processing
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
extension AppDelegate {
    /*func showAlert(title: String) {
        guard let rootViewController = window?.rootViewController else { return }
        
        let alert = UIAlertController(title: title, message: nil, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        
        rootViewController.present(alert, animated: true, completion: nil)
    }*/
    
    // Function to show alert
    func showAlert(title: String, message: String) {
        guard let rootViewController = window?.rootViewController else { return }
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "知道", style: .default, handler: nil))
        rootViewController.present(alert, animated: true, completion: nil)
    }

    // Function to show toast message
    func showToast(message: String, duration: Double = 2.0) {
        guard let rootViewController = window?.rootViewController else { return }
        
        // Create a label for the toast
        let toastLabel = UILabel(frame: CGRect(x: rootViewController.view.frame.size.width / 2 - 75,
                                               y: rootViewController.view.frame.size.height - 100,
                                               width: 150,
                                               height: 35))
        toastLabel.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        toastLabel.textColor = UIColor.white
        toastLabel.textAlignment = .center
        toastLabel.font = UIFont.systemFont(ofSize: 12.0)
        toastLabel.text = message
        toastLabel.alpha = 1.0
        toastLabel.layer.cornerRadius = 10
        toastLabel.clipsToBounds = true
        
        // Add the toast label to the current view
        rootViewController.view.addSubview(toastLabel)

        // Animate the toast to fade out
        UIView.animate(withDuration: duration, delay: 0.1, options: .curveEaseOut, animations: {
            toastLabel.alpha = 0.0
        }) { (isCompleted) in
            toastLabel.removeFromSuperview()
        }
    }
}
