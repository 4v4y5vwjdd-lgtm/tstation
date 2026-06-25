package com.jiebujie.app

import android.content.Intent
import android.os.Bundle
import androidx.annotation.NonNull
import androidx.fragment.app.strictmode.FragmentStrictMode
import com.chinaums.pppay.unify.UnifyPayPlugin
import com.chinaums.pppay.unify.UnifyPayRequest
import com.sicpay.sicpaysdk.SicpayCenter
import com.sicpay.sicpaysdk.SicpaySDK
import com.sicpay.utils.SicpayRunningInfo
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.GeneratedPluginRegistrant
import org.json.JSONObject
import java.util.Locale

class MainActivity: FlutterActivity() {
    private val SICPAY_CHANNEL = "com.sicpay.plugin/pay"
    private var sicpayChannelResult: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // 1. 初始化中消金 SDK 运行环境（生产环境请切换为 SicpaySDK.SICPAY_PRODUCT_ENVIRONMENT）
        SicpaySDK.registerRuntimeEnvironment(this, SicpaySDK.SICPAY_PRODUCT_ENVIRONMENT)
        SicpayRunningInfo.setOverallParam(this,
            SicpayRunningInfo.SICPAY_RUNNINFINFO_KEY_PACKET_VERSION,
            SicpayRunningInfo.SICPAY_PACKET_VERSION_V2_0_0)
        // 2. 设置中消金收银台语言
        SicpaySDK.changeLanguage(this, Locale.TRADITIONAL_CHINESE)
        // 3. 关闭中消金 SDK 日志打印
        SicpaySDK.setSicpayEnableLog(this, true)

    }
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
        val sicpayChannel = MethodChannel(messenger, SICPAY_CHANNEL)
        sicpayChannel.setMethodCallHandler { call, res ->
            when (call.method) {
                "startPay" -> {
                    sicpayChannelResult = res // 暂存异步回调

                    val orderMap = call.argument<Map<String, Any>>("orderData")
                    val title = call.argument<String>("title") ?: "银联安全支付"

                    if (orderMap != null) {
                        val requestData = JSONObject(orderMap)
                        // 为防止 SDK 内部解析可选的保留字段报空指针，检查并补齐空字符串
                        if (!requestData.has("reserved1")) requestData.put("reserved1", "")
                        if (!requestData.has("reserved2")) requestData.put("reserved2", "")
                        if (!requestData.has("reserved3")) requestData.put("reserved3", "")

                        try {
                            // 调起中消金/云闪付 SDK
                            SicpayCenter.startSicpay(this, requestData, title)
                        } catch (e: Exception) {
                            res.error("SDK_ERR", "唤起收银台失败: ${e.message}", null)
                            sicpayChannelResult = null
                        }
                    } else {
                        res.error("PARAM_ERROR", "支付数据 orderData 不能为空", null)
                        sicpayChannelResult = null
                    }
                }
                else -> {
                    res.notImplemented()
                }
            }
        }
    }
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)

        // 判断是否为中消金 SDK 的返回标志
        if (requestCode == SicpayCenter.SICPAY_REQUST_PAY) {
            if (data != null && sicpayChannelResult != null) {
                // 获取 SDK 的同步结果 JSON 字符串
                val payResult = data.getStringExtra("sicpayPayResult")
                // 将结果成功回传给 Flutter 的 UnionStrategy
                sicpayChannelResult?.success(payResult)
            } else {
                sicpayChannelResult?.error("CANCEL", "用户取消支付或未收到返回数据", null)
            }
            sicpayChannelResult = null // 释放暂存引用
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
