package com.jiebujie.app

import androidx.annotation.NonNull
import com.chinaums.pppay.unify.UnifyPayPlugin
import com.chinaums.pppay.unify.UnifyPayRequest
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.GeneratedPluginRegistrant

class MainActivity: FlutterActivity() {

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        GeneratedPluginRegistrant.registerWith(flutterEngine);
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        // 新建一个 Channel 对象
        val payAliPayMiniPro = MethodChannel(messenger, "payAliPayMiniPro")
        // 为 channel 设置回调
        payAliPayMiniPro.setMethodCallHandler { call, res ->
            when (call.method) {
                // Flutter中声明的方法名
                "payAliPayMiniPro" -> {
                    val data = call.argument<String>("data");
                    payAliPayMiniPro(data.toString());
                    res.success("这是执行的结果");
                }
                else -> {
                    // 如未识别，通知执行失败
                    res.error("error_code", "error_message", null);
                }
            }
        }
    }
    /**
     * 支付宝小程序支付方式
     * @param appPayRequest
     */
    private fun payAliPayMiniPro(appPayRequest: String) {
        var appPayRequest = appPayRequest
        //Log.d("AAAAAAA", appPayRequest);
        val msg = UnifyPayRequest()
        msg.payChannel = UnifyPayRequest.CHANNEL_ALIPAY_MINI_PROGRAM
        /*if (appPayRequest.contains("\"appScheme\":\"\"")) {
            appPayRequest = appPayRequest.replace(
                "\"appScheme\":\"\"",
                "\"appScheme\":\"iOS:qmfpppay;Android:qmfpppay\""
            )
        }*/
        //        if(appPayRequest.contains("\"appScheme\":\"iOS:qmfpppay;Android:qmfpppay\"")) {
//            appPayRequest = appPayRequest.replace("\"appScheme\":\"iOS:qmfpppay;Android:qmfpppay\"","\"appSchemAA\":\"\"");
//        }
        msg.payData = appPayRequest
        UnifyPayPlugin.getInstance(this).sendPayRequest(msg)
    }
}
