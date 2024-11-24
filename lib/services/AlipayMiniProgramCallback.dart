import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AlipayMiniProgramCallback extends StatefulWidget {
  @override
  _AlipayMiniProgramCallbackPageState createState() => _AlipayMiniProgramCallbackPageState();
}

class _AlipayMiniProgramCallbackPageState extends State<AlipayMiniProgramCallback> {
  String _resultMessage = "内容为空的";
  final Map<String, String> _payResultCode = {};

  @override
  void initState() {
    super.initState();
    _initPayResultCode();
    _showMsg();
  }

  void _initPayResultCode() {
    _payResultCode['0000'] = "支付请求发送成功。商户订单是否成功支付应该以商户后台收到支付结果。";
    _payResultCode['1000'] = "用户取消支付";
    _payResultCode['1001'] = "参数错误";
    _payResultCode['1002'] = "网络连接错误";
    _payResultCode['1003'] = "支付客户端未安装";
    _payResultCode['2001'] = "订单处理中，支付结果未知(有可能已经支付成功)，请通过后台接口查询订单状态";
    _payResultCode['2002'] = "订单号重复";
    _payResultCode['2003'] = "订单支付失败";
    _payResultCode['9999'] = "其他支付错误";
  }

  String _getResultMsg(String code) {
    if (code.isNotEmpty) {
      code = code.trim();
    }
    return _payResultCode[code] ?? "状态不存在";
  }

  void _showMsg() async {
    try {
      final uri = Uri.parse("your_scheme_url_here"); // Replace with actual incoming URL
      final String errCode = uri.queryParameters['errCode'] ?? '';
      final String errStr = uri.queryParameters['errStr'] ?? '';

      setState(() {
        _resultMessage = "支付结果 ===》 errCode = $errCode ------ errStr = $errStr\n支付状态 ---> ${_getResultMsg(errCode)}";
      });
    } catch (e) {
      _showMsgDialog(e.toString());
    }
  }

  void _showMsgDialog(String msg) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Text(msg),
          actions: <Widget>[
            TextButton(
              child: Text("确定"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("支付结果")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Text(_resultMessage, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}