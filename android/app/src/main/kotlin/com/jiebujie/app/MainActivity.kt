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

        val channel = MethodChannel(messenger, "UnipayChannel")
        channel.setMethodCallHandler { call, res ->
            when (call.method) {
                "payAliPayMiniPro" -> {
                    val data = call.argument<String>("data");
                    payAliPayMiniPro(data.toString());
                    res.success("这是执行的结果");
                }
                else -> {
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
        val msg = UnifyPayRequest()
        msg.payChannel = UnifyPayRequest.CHANNEL_ALIPAY_MINI_PROGRAM
        msg.payData = appPayRequest
        UnifyPayPlugin.getInstance(this).sendPayRequest(msg)
    }
}
