import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';

import 'package:deal/models/user.dart';
import 'package:deal/widgets/navigation.dart';

import '../../config/definition.dart';
import '../../services/api.dart';
import '../../utils/toast.dart' as toast;

GetIt _getIt = GetIt.instance;

class RegisterPwdScreen extends StatefulWidget {
  const RegisterPwdScreen({super.key});

  @override
  State<RegisterPwdScreen> createState() => _RegisterPwdScreenState();
}

class _RegisterPwdScreenState extends State<RegisterPwdScreen> {
  final GlobalKey _formKey = GlobalKey<FormState>();
  final TextEditingController _pwdController = TextEditingController();
  final TextEditingController _confirmPwdController = TextEditingController();
  // 1 -- pwd; 2 -- confirm pwd
  List<bool> isObsure = [true, true];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        title: const Padding(
          padding: EdgeInsets.only(left: 12.0),
          child: Text(
            '設置密碼',
            style: TextStyle(fontSize: 18.0, color: Colors.white),
          ),
        ),
        automaticallyImplyLeading: false,
        titleSpacing: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(11.5),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  height: 12,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: TextFormField(
                    controller: _pwdController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return '必須填寫';
                      }
                      return null;
                    },
                    obscureText: isObsure[0],
                    decoration: InputDecoration(
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                      labelText: '密碼',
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
                    controller: _confirmPwdController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return '必須填寫';
                      }
                      return null;
                    },
                    obscureText: isObsure[1],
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
                  height: 20,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (!(_formKey.currentState as FormState).validate()) {
                        toast.warn('請輸入資料');
                        return;
                      }
                      var res = await Api().post(
                        path: '/api/user/update-password',
                        payload: {
                          'new_password': _pwdController.text,
                          'confirm_password': _confirmPwdController.text,
                        },
                        headers: Api().defaultHeaders,
                      );
                      if (!res.success) {
                        toast.alert('請確保資料正確');
                      } else {
                        toast.success('已設置密碼');

                        await _getIt.get<User>().fetchUserData().then((_) {
                          if (context.mounted) {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (context) {
                                  return DealAppLayout(index: 0);
                                },
                              ),
                              (route) => false,
                            );
                          }
                        });
                      }
                    },
                    child: const Text(
                      '確認',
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
