import 'package:flutter/material.dart';

import 'package:deal/config/definition.dart';
import 'package:deal/services/api.dart';
import 'package:deal/utils/toast.dart' as toast;

class PwdChangeScreen extends StatefulWidget {
  const PwdChangeScreen({super.key});

  @override
  State<PwdChangeScreen> createState() => _PwdChangeScreenState();
}

class _PwdChangeScreenState extends State<PwdChangeScreen> {
  final GlobalKey _formKey = GlobalKey<FormState>();
  // 0 -- old pwd; 1 -- new pwd; 2 -- confirm pwd
  List<bool> isObsure = [true, true, true];
  final TextEditingController _oldPwdController = TextEditingController();
  final TextEditingController _newPwdController = TextEditingController();
  final TextEditingController _confirmPwdController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: const Text(
          '更改密碼',
          style: TextStyle(fontSize: 18.0, color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: TextFormField(
                    controller: _oldPwdController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return '必須填寫';
                      }
                      return null;
                    },
                    obscureText: isObsure[0],
                    decoration: InputDecoration(
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                      labelText: '現有密碼',
                      labelStyle: TextStyle(
                        color: AppColor.theme,
                        fontSize: 16,
                      ),
                      suffixIcon: IconButton(
                        splashColor: Colors.transparent,
                        onPressed: () {
                          setState(() {
                            isObsure[0] = !isObsure[0];
                          });
                        },
                        icon: Icon(
                          isObsure[0] ? Icons.visibility : Icons.visibility_off,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 12,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: TextFormField(
                    controller: _newPwdController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return '必須填寫';
                      }
                      return null;
                    },
                    obscureText: isObsure[1],
                    decoration: InputDecoration(
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                      labelText: '新密碼',
                      labelStyle: TextStyle(
                        color: AppColor.theme,
                        fontSize: 16,
                      ),
                      suffixIcon: IconButton(
                        splashColor: Colors.transparent,
                        onPressed: () {
                          setState(() {
                            isObsure[1] = !isObsure[1];
                          });
                        },
                        icon: Icon(
                          isObsure[1] ? Icons.visibility : Icons.visibility_off,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 12,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: TextFormField(
                    controller: _confirmPwdController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return '必須填寫';
                      }
                      return null;
                    },
                    obscureText: isObsure[2],
                    decoration: InputDecoration(
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                      labelText: '確認密碼',
                      labelStyle: TextStyle(
                        color: AppColor.theme,
                        fontSize: 16,
                      ),
                      suffixIcon: IconButton(
                        splashColor: Colors.transparent,
                        onPressed: () {
                          setState(() {
                            isObsure[2] = !isObsure[2];
                          });
                        },
                        icon: Icon(
                          isObsure[2] ? Icons.visibility : Icons.visibility_off,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: ElevatedButton(
                    onPressed: () async {
                      FocusManager.instance.primaryFocus?.unfocus();
                      if (!(_formKey.currentState as FormState).validate()) {
                        toast.warn('請輸入資料');
                        return;
                      }
                      if (_newPwdController.text !=
                          _confirmPwdController.text) {
                        toast.alert('密碼不一致');
                        return;
                      }
                      var res = await Api().post(
                        path: '/api/user/update-password',
                        payload: {
                          'old_password': _oldPwdController.text,
                          'new_password': _newPwdController.text,
                          'confirm_password': _confirmPwdController.text,
                        },
                        headers: Api().defaultHeaders,
                      );
                      if (!res.success) {
                        toast.alert('請確保資料正確');
                      } else {
                        toast.success('已更改密碼');
                        if (context.mounted) {
                          Navigator.of(context).popUntil(
                            (route) => route.isFirst,
                          );
                        }
                      }
                    },
                    child: const Text(
                      '保存更改',
                      style: TextStyle(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
