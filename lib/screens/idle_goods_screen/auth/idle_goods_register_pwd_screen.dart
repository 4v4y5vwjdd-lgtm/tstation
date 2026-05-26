import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../enums/user_member_status.dart';
import '../../../l10n/l10n.dart';
import '../../../models/user.dart';
import '../../../services/api.dart';
import '../../../styles/color.dart';
import '../../../styles/input_decorations.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';
import '../idle_goods_main_screen.dart';


GetIt _getIt = GetIt.instance;

class IdleGoodsRegisterPwdScreen extends StatefulWidget {
  final PhoneNumber phone; // 💡 承接上一个Auth页面传过来的唯一用户名

  const IdleGoodsRegisterPwdScreen({super.key, required this.phone});

  @override
  State<IdleGoodsRegisterPwdScreen> createState() => _IdleGoodsRegisterPwdScreenState();
}

class _IdleGoodsRegisterPwdScreenState extends State<IdleGoodsRegisterPwdScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _pwdController = TextEditingController();
  final TextEditingController _confirmPwdController = TextEditingController();

  // 💡 控制密码明暗显示状态
  bool _pwdObscure = true;
  bool _confirmPwdObscure = true;

  @override
  void dispose() {
    _pwdController.dispose();
    _confirmPwdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final phone = widget.phone;
    if (l10n == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        title: Text(
          l10n.pwdSetting,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        centerTitle: true,
      ),
      body: SafeArea(
          child: Stack(
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 12),

                          // 💡 额外扩充：只读展示刚刚在Auth页面确定的用户名（防止用户忘记）
                          SizedBox(
                            width: MediaQuery.of(context).size.width,
                            child: IntlPhoneField(
                              readOnly: true,
                              enabled: false,
                              initialValue: widget.phone.completeNumber,
                              decoration: UlDealInputDecoration(
                                label: Text(L10n.of(context)!.phoneNumber),
                                contentPadding: const EdgeInsets.only(bottom: 16.0),
                              ),
                              // countries: AppLocalization.supportedCountries,
                            ),
                          ),
                          const SizedBox(height: 25),

                          // 1. 密码输入框
                          SizedBox(
                            width: MediaQuery.of(context).size.width,
                            child: TextFormField(
                              autofocus: true,
                              controller: _pwdController,
                              validator: (value) {
                                if (value == null || value.isEmpty || value.length < 6 || value.length > 16) {
                                  return l10n.pwdRequirement;
                                }
                                if (!RegExp(r'[a-zA-Z]').hasMatch(value) || !RegExp(r'[0-9]').hasMatch(value)) {
                                  return l10n.passwordRule;
                                }
                                return null;
                              },
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              obscureText: _pwdObscure,
                              decoration: InputDecoration(
                                contentPadding: const EdgeInsets.all(8),
                                filled: true,
                                fillColor: Colors.white,
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: AppColor.paragraph.withOpacity(0.7),
                                  ),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(5.0),
                                ),
                                floatingLabelBehavior: FloatingLabelBehavior.always,
                                labelText: l10n.pwd,
                                labelStyle: TextStyle(
                                  color: AppColor.primary,
                                  fontSize: 16,
                                ),
                                errorMaxLines: 2,
                                suffixIcon: IconButton(
                                  splashColor: Colors.transparent,
                                  onPressed: () {
                                    setState(() {
                                      _pwdObscure = !_pwdObscure;
                                    });
                                  },
                                  icon: Icon(
                                    _pwdObscure ? Icons.visibility : Icons.visibility_off,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 25),

                          // 2. 确认密码输入框
                          SizedBox(
                            width: MediaQuery.of(context).size.width,
                            child: TextFormField(
                              controller: _confirmPwdController,
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              validator: (value) {
                                if (value == null || value.isEmpty || value != _pwdController.text) {
                                  return l10n.confirmPwdException;
                                }
                                return null;
                              },
                              obscureText: _confirmPwdObscure,
                              decoration: InputDecoration(
                                contentPadding: const EdgeInsets.all(8),
                                filled: true,
                                fillColor: Colors.white,
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: AppColor.paragraph.withOpacity(0.7),
                                  ),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(5.0),
                                ),
                                floatingLabelBehavior: FloatingLabelBehavior.always,
                                labelText: l10n.confirmPwd,
                                labelStyle: TextStyle(
                                  color: AppColor.primary,
                                  fontSize: 16,
                                ),
                                suffixIcon: IconButton(
                                  splashColor: Colors.transparent,
                                  onPressed: () {
                                    setState(() {
                                      _confirmPwdObscure = !_confirmPwdObscure;
                                    });
                                  },
                                  icon: Icon(
                                    _confirmPwdObscure ? Icons.visibility : Icons.visibility_off,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            l10n.pwdTip,
                            style: TextStyle(
                              color: AppColor.paragraph,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),


              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.9,
                  margin: const EdgeInsets.only(bottom: 20),
                  child: FloatingActionButton.extended(
                    heroTag: null,
                    elevation: 0,
                    highlightElevation: 0,
                    backgroundColor: AppColor.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                    onPressed: () async {
                      closeKeyboard();
                      if (!(_formKey.currentState!.validate())) {
                        AppToast.warn(l10n.generalFieldException);
                        return;
                      }


                      context.loaderOverlay.show();

                      var res = await Api().post(
                        path: '/api/idle/auth/register',
                        payload: {
                          'phone': {
                            'country': phone.countryCode.replaceAll(RegExp(r'\D'), ''),
                            'number': phone.number,
                          },
                          'password': _pwdController.text,
                          'password_confirmation': _confirmPwdController.text,
                        },
                      );

                      if (context.mounted) context.loaderOverlay.hide();

                      if (!(res?.success ?? false)) {
                        AppToast.alert(res?.message ?? '');
                      } else {
                        if (context.mounted) {
                          AppToast.success(l10n.pwdSet);
                        }


                        User user = _getIt.get<User>();
                        user.login(token: res!.data!['token']);

                        if (context.mounted) {

                          await user.fetchUserData(context).then((_) {
                            if (context.mounted) {
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (context) => const IdleGoodsMainScreen(
                                    initTab: MainTab.profile,
                                  ),
                                ),
                                    (route) => false,
                              );
                            }
                          });
                        }
                      }
                    },
                    label: Text(
                      l10n.confirm,
                      style: const TextStyle(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          )),
    );
  }
}