import 'package:flutter/material.dart';

import 'package:loader_overlay/loader_overlay.dart';

import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../services/api.dart';
import '../../../styles/color.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';

class PwdChangeScreen extends StatefulWidget {
  final bool oldPwd; // If true, there will be an extra field for confirming old password
  const PwdChangeScreen({
    super.key,
    required this.oldPwd,
  });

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
  Map<String, dynamic>? errorMsg;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          L10n.of(context)!.changePw,
          style: const TextStyle(
            fontSize: 18.0,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(child: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(
                      height: 5,
                    ),
                    if (widget.oldPwd) ...[
                      SizedBox(
                        width: MediaQuery.of(context).size.width,
                        child: TextFormField(
                          controller: _oldPwdController,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return L10n.of(context)!.required;
                            }
                            return null;
                          },
                          onChanged: (value) {
                            setState(() {
                              errorMsg?['old_password'] = null;
                            });
                          },
                          obscureText: isObsure[0],
                          style: const TextStyle(fontSize: 14),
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
                            labelText: L10n.of(context)!.oldPwd,
                            errorText: errorMsg?['old_password'],
                            labelStyle: TextStyle(
                              color: AppColor.primary,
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
                        height: 25,
                      ),
                    ],
                    SizedBox(
                      width: MediaQuery.of(context).size.width,
                      child: TextFormField(
                        controller: _newPwdController,
                        validator: (value) {
                          if (value == null || value.isEmpty || value.length < 6 || value.length > 16) {
                            return L10n.of(context)!.pwdRequirement;
                          }
                          if (!RegExp(r'[a-zA-Z]').hasMatch(value) || !RegExp(r'[0-9]').hasMatch(value)) {
                            return L10n.of(context)!.passwordRule;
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
                          labelText: L10n.of(context)!.newPwd,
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
                      height: 25,
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width,
                      child: TextFormField(
                        controller: _confirmPwdController,
                        validator: (value) {
                          if (value == null || value.isEmpty || value != _newPwdController.text) {
                            return L10n.of(context)!.confirmPwdException;
                          }
                          return null;
                        },
                        obscureText: isObsure[2],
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
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: MediaQuery.of(context).size.width,
                child: FloatingActionButton.extended(
                  heroTag: null,
                  elevation: 0,
                  highlightElevation: 0,
                  backgroundColor: AppColor.primary.withOpacity(0.7),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                  onPressed: () async {
                    closeKeyboard();
                    if (!(_formKey.currentState as FormState).validate()) {
                      // AppToast.warn(L10n.of(context)!.generalFieldException);
                      return;
                    }
                    context.loaderOverlay.show();
                    try {
                      var res = await Api().put(
                        path: '/api/user',
                        payload: {
                          'old_password': _oldPwdController.text,
                          'new_password': _newPwdController.text,
                          'confirm_password': _confirmPwdController.text,
                        },
                        headers: Api().defaultHeaders,
                      );
                      if (!(res?.success ?? false)) {
                        setState(() {
                          errorMsg = formatErrorMap(res?.validationErrors());
                        });
                      } else {
                        if (context.mounted) {
                          AppToast.success(L10n.of(context)!.pwdUpdated);
                          Navigator.of(context).pop();
                        }
                      }
                    } on InternetConnectionException catch (_) {
                      if (context.mounted) {
                        showNoInternetDialog(context: context);
                      }
                    } finally {
                      if (context.mounted) {
                        context.loaderOverlay.hide();
                      }
                    }
                  },
                  label: Text(
                    L10n.of(context)!.save,
                    style: const TextStyle(
                      color: Colors.white,
                    ),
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
