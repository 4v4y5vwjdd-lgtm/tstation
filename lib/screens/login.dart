import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:url_launcher/url_launcher.dart' as url_launch;
import 'package:deal/widgets/form_checkbox.dart';
import 'package:deal/config/definition.dart' as def;

import '../templates/input_decoration.dart';

class AuthenticationScreen extends StatefulWidget {
  const AuthenticationScreen({super.key});

  @override
  State<AuthenticationScreen> createState() => _AuthenticationScreenState();
}

class _AuthenticationScreenState extends State<AuthenticationScreen> {
  final _formKey = GlobalKey<FormState>();
  PhoneNumber _phoneNumber = PhoneNumber(
      countryISOCode: def.defaultCtryIso,
      countryCode: '+${def.defaultCtryCode}',
      number: '');

  late TextEditingController _phoneController;

  @override
  void initState() {
    _phoneController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    _phoneController.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => print(''),
            child: const Text('幫助'),
          )
        ],
      ),
      body: Container(
        padding: const EdgeInsets.all(30.0),
        child: SafeArea(
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '歡迎登入',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                Center(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: IntlPhoneField(
                            autofocus: true,
                            controller: _phoneController,
                            initialCountryCode: def.defaultCtryIso,
                            decoration: const DealtInputDecoration(
                              label: Text('電話號碼'),
                            ),
                            onChanged: (phone) => _phoneNumber = phone,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(8.0),
                                child: ElevatedButton(
                                  onPressed: () {
                                    // Navigator.pop(context);
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute<void>(
                                          builder: (BuildContext context) =>
                                              LoginScreen(
                                                  phoneNumber: _phoneNumber),
                                        ));
                                  },
                                  child: const Text('登入'),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(8.0),
                                child: ElevatedButton(
                                  onPressed: () =>
                                      _formKey.currentState?.validate(),
                                  child: const Text('注冊'),
                                ),
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _LoginMode {
  password('驗證碼登入'),
  sms('密碼登入');

  final String text;
  const _LoginMode(this.text);
}

class LoginScreen extends StatefulWidget {
  final PhoneNumber phoneNumber;

  const LoginScreen({super.key, required this.phoneNumber});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _passwdObscure = false;
  _LoginMode _loginMode = _LoginMode.password;

  late PhoneNumber _phoneNumber;
  late TextEditingController _passwdController;

  @override
  void initState() {
    _phoneNumber = widget.phoneNumber;
    _passwdController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    _passwdController.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            Navigator.popUntil(context, ModalRoute.withName('/'));
          },
        ),
        actions: [
          TextButton(
            onPressed: () => print(''),
            child: const Text('幫助'),
          )
        ],
      ),
      body: Container(
        padding: const EdgeInsets.all(30.0),
        child: SafeArea(
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '歡迎登入',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                Center(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: IntlPhoneField(
                            autofocus: true,
                            initialValue: _phoneNumber.completeNumber,
                            decoration: const DealtInputDecoration(
                              label: Text('電話號碼'),
                            ),
                            // onChanged: (phone) => null,
                          ),
                        ),
                        Visibility(
                          visible: _loginMode == _LoginMode.password,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: TextFormField(
                              autofocus: true,
                              controller: _passwdController,
                              obscureText: _passwdObscure,
                              decoration: DealtInputDecoration(
                                label: const Text('密碼'),
                                suffixIcon: IconButton(
                                  icon: _passwdObscure
                                      ? const Icon(Icons.visibility)
                                      : const Icon(Icons.visibility_off),
                                  onPressed: () {
                                    setState(
                                        () => _passwdObscure = !_passwdObscure);
                                  },
                                ),
                              ),
                              onChanged: (String text) {
                                setState(() {});
                              },
                              validator: (String? value) => null,
                            ),
                          ),
                        ),
                        CheckboxFormField(
                          title: RichText(
                            text: TextSpan(
                              children: [
                                const TextSpan(
                                  style: TextStyle(color: Colors.black),
                                  text: '我已閱讀並同意',
                                ),
                                TextSpan(
                                    style: TextStyle(color: def.AppColor.url),
                                    text: '【條款】',
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () async {
                                        if (!await url_launch.launchUrl(
                                          Uri(
                                              scheme: 'https',
                                              host: 'www.cylog.org',
                                              path: 'headers/'),
                                          mode: url_launch
                                              .LaunchMode.inAppWebView,
                                        )) {
                                          // TODO: handle error
                                          return;
                                        }
                                      })
                              ],
                            ),
                          ),
                          validator: (value) {
                            if (!(value ?? false)) return "需同意條款才能繼續";
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                _loginMode == _LoginMode.password
                    ? Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(8.0),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size.fromHeight(45),
                          ),
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              // TODO: validate state
                            }
                          },
                          child: const Text('登入'),
                        ),
                      )
                    : Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(8.0),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size.fromHeight(45),
                          ),
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              // TODO: request sms code
                            }
                          },
                          child: const Text('發送驗證碼'),
                        ),
                      ),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => setState(() {
                        _loginMode = _loginMode == _LoginMode.password
                            ? _LoginMode.sms
                            : _LoginMode.password;
                      }),
                      style:
                          TextButton.styleFrom(foregroundColor: Colors.black),
                      child: Text(_loginMode.text),
                    ),
                    TextButton(
                      onPressed: () {},
                      style:
                          TextButton.styleFrom(foregroundColor: Colors.black),
                      child: const Text('遇到問題'),
                    )
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
