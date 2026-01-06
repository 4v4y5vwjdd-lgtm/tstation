import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';

import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../models/user.dart';
import '../../services/api.dart';
import '../../styles/color.dart';
import '../../utils/misc.dart';
import '../../utils/toast.dart';
import '../../widgets/navigation.dart';
import '../../widgets/screen/plan_select_page.dart';
import '../../widgets/tag/tag_selection_screen.dart';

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
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        title: Text(
          L10n.of(context)!.pwdSetting,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        centerTitle: true,
      ),
      body: SafeArea(child: Stack(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height,
            child: Padding(
              padding: const EdgeInsets.all(16),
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
                        autofocus: true,
                        controller: _pwdController,
                        validator: (value) {
                          if (value == null || value.isEmpty || value.length < 6 || value.length > 16) {
                            return L10n.of(context)!.pwdRequirement;
                          }
                          if (!RegExp(r'[a-zA-Z]').hasMatch(value) || !RegExp(r'[0-9]').hasMatch(value)) {
                            return L10n.of(context)!.passwordRule;
                          }
                          return null;
                        },
                        obscureText: isObsure[0],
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
                          labelText: L10n.of(context)!.pwd,
                          labelStyle: TextStyle(
                            color: AppColor.primary,
                            fontSize: 16,
                          ),
                          errorMaxLines: 2,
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
                      height: 25,
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width,
                      child: TextFormField(
                        controller: _confirmPwdController,
                        validator: (value) {
                          if (value == null || value.isEmpty || value != _pwdController.text) {
                            return L10n.of(context)!.confirmPwdException;
                          }
                          return null;
                        },
                        obscureText: isObsure[1],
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
                          labelText: L10n.of(context)!.confirmPwd,
                          labelStyle: TextStyle(
                            color: AppColor.primary,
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
                      height: 5,
                    ),
                    Text(
                      L10n.of(context)!.pwdTip,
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
                  if (!(_formKey.currentState as FormState).validate()) {
                    AppToast.warn(L10n.of(context)!.generalFieldException);
                    return;
                  }
                  var res = await Api().put(
                    path: '/api/user',
                    payload: {
                      'new_password': _pwdController.text,
                      'confirm_password': _confirmPwdController.text,
                    },
                    headers: Api().defaultHeaders,
                  );
                  if (!(res?.success ?? false)) {
                    AppToast.alert(res?.message ?? '');
                  } else {
                    if (context.mounted) {
                      AppToast.success(L10n.of(context)!.pwdSet);
                    }

                    if (context.mounted) {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => TagSelectionScreen(
                            capacity: int.tryParse(Global.settings['tag_capacity']) ?? 10,
                            canSkip: true,
                            canCreate: false,
                            title: L10n.of(context)!.chooseInterest,
                            description: L10n.of(context)!.maxInterest(10),
                            onSubmitted: (selectedOptions) async {
                              String interest = selectedOptions.map((e) => jsonEncode(e.text)).toList().toString();
                              var res = await Api().put(
                                path: '/api/user',
                                payload: {
                                  'interest': interest,
                                },
                              );
                              if (!(res?.success ?? false)) {
                                AppToast.alert(res?.validationErrors()['interest']);
                              } else {
                                if (context.mounted) {
                                  AppToast.success(L10n.of(context)!.userProfUpdated);
                                  await _getIt.get<User>().fetchUserData(context).then((_) {
                                    if(context.mounted) {
                                      Navigator.of(context).pushAndRemoveUntil(
                                        MaterialPageRoute(
                                          builder: (context) {
                                            return  DealAppLayout(index: 0);
                                          },
                                        ),
                                            (route) => false,
                                      );
                                    }
                                  });
                                }
                              }
                            },
                          ),
                        ),
                      );
                    }
                  }
                },
                label: Text(
                  L10n.of(context)!.confirm,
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
