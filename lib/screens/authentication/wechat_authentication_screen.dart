import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:fluwx/fluwx.dart' as fluwx;

//Fluwx fluwx = Fluwx();

class WechatAuthenticationScreen extends StatefulWidget {
  const WechatAuthenticationScreen({
    super.key,
  });

  @override
  State<WechatAuthenticationScreen> createState() => _WechatAuthenticationScreen();
}

class _WechatAuthenticationScreen extends State<WechatAuthenticationScreen> {

  @override
  void initState() {
    super.initState();
    _initFluwx();
  }

  _initFluwx() async {
    await fluwx.registerWxApi(
      appId: 'wxb87f5b9ce9a9d1ef',
      doOnAndroid: true,
      doOnIOS: true,
      universalLink: 'https://deal5deal.com/',
    );
    var result = await fluwx.isWeChatInstalled;
    debugPrint('is installed $result');
  }

  // Platform messages are asynchronous, so we initialize in an async method.
  Future<void> initPlatformState() async {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: const Text('Fluwx sample')),
        body: ShareSelectorPage(),
      );
      //theme: ThemeData.light(useMaterial3: true),

  }
}


class ShareSelectorPage extends StatelessWidget {
  ShareSelectorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ListView(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: OutlinedButton(
              onPressed: () async {
                String? extMsg = await fluwx.getExtMsg();
                debugPrint('extMsg:$extMsg\n');
              },
              child: const Text('Get ExtMessage'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).pushNamed('shareText');
              },
              child: const Text('share text'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).pushNamed('shareImage');
              },
              child: const Text('share image'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).pushNamed('shareWebPage');
              },
              child: const Text('share webpage'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).pushNamed('shareMusic');
              },
              child: const Text('share music'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).pushNamed('shareVideo');
              },
              child: const Text('share video'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).pushNamed('shareMiniProgram');
              },
              child: const Text('share mini program'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: OutlinedButton(
              onPressed: () {
                wxlogin();
                //bool authMsg = await fluwx.authBy(which: NormalAuth(scope: 'snsapi_userinfo', state: 'wechat_sdk_demo_test'));
                //debugPrint('extMsg:$authMsg\n');
              },
              child: const Text('send auth'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).pushNamed('pay');
              },
              child: const Text('pay'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).pushNamed('launchMiniProgram');
              },
              child: const Text('Launch MiniProgram'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).pushNamed('coldBoot');
              },
              child: const Text('Open app from WeChat'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).pushNamed('subscribeMessage');
              },
              child: const Text('SubscribeMessage'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).pushNamed('AuthByQRCode');
              },
              child: const Text('AuthByQRCode'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: OutlinedButton(
              onPressed: () {
                Navigator.of(context).pushNamed('AutoDeduct');
              },
              child: const Text('SignAuto-deduct'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: OutlinedButton(
              onPressed: () {
                fluwx.openWeChatApp();
              },
              child: const Text('Open WeChat App'),
            ),
          ),
        ],
      ),
    );
  }
}

void wxlogin() async {
  fluwx.sendWeChatAuth(scope: "snsapi_userinfo", state: "wechat_sdk_demo_test").then((data) {
    if (!data) {
      String msg = data.toString() == 'false' ? '请先下载微信app' : '请授权登录';
      Fluttertoast.showToast(msg: msg);
    }
    fluwx.weChatResponseEventHandler.distinct((a, b) => a == b).listen((res) { print(res);
      if (res is fluwx.WeChatAuthResponse) {
        print(res);

        int errCode = res.errCode ?? 888;
        if (errCode == 0) {
          String code = res.code ?? "";
          //把微信登录返回的code传给后台，剩下的事就交给后台处理
          //首次未注册的用户引导去手机号填写页面
          //已注册的用户直接跳转首页
        } else if (errCode == -4) {
          Fluttertoast.showToast(msg: "用户拒绝授权");
        } else if (errCode == -2) {
          Fluttertoast.showToast(msg: "用户取消授权");
        }
      }
    });
  });
}