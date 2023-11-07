import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import 'package:email_validator/email_validator.dart';
import 'package:get_it/get_it.dart';
import 'package:hl_image_picker/hl_image_picker.dart';
import 'package:intl/intl.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../l10n/l10n.dart';
import '../../../models/user.dart';
import '../../../services/api.dart';
import '../../../styles/color.dart';
import '../../../styles/input_decorations.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/dialog.dart';
import '../../../utils/exception.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';
import '../../../widgets/navigation.dart';

import 'phone_number_change_screen.dart';
import 'pwd_change_screen.dart';

GetIt _getIt = GetIt.instance;

class InfoEditScreen extends StatefulWidget {
  const InfoEditScreen({
    super.key,
    required this.passedInAvatar,
  });
  final File passedInAvatar;

  @override
  State<InfoEditScreen> createState() => _InfoEditScreenState();
}

class _InfoEditScreenState extends State<InfoEditScreen> {
  final GlobalKey _formKey = GlobalKey<FormState>();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _firstnameController = TextEditingController();
  final TextEditingController _lastnameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String _selectedDate = '';
  File? _image;
  String? _imageUpload;
  bool _newAvatar = false;
  late bool _isMale;
  final _picker = HLImagePicker();
  Map<String, dynamic>? errorMsg;

  void _openPicker(FormFieldState<File> state) async {
    final images = await _picker.openPicker(
      pickerOptions: HLPickerOptions(
        maxSelectedAssets: 1,
        mediaType: MediaType.image,
      ),
      localized: LocalizedImagePicker(
        doneText: '完成',
        maxSelectedAssetsErrorText: '最多只能選擇3張照片',
        okText: '確定',
        defaultAlbumName: '最近',
      ),
    );

    setState(() {
      _image = File(images[0].path);
      errorMsg?['photo'] = null;
      _newAvatar = true;
      state.didChange(_image);
    });
  }

  User user = _getIt.get<User>();
  @override
  void initState() {
    // Initial value for form fields
    _usernameController.text = user.username;
    _lastnameController.text = user.lastname ?? '';
    _firstnameController.text = user.firstname ?? '';
    _isMale = user.title!.id == 1;
    _dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.parse(user.dob)).toString();
    _emailController.text = user.email ?? '';
    _descriptionController.text = user.description ?? '';
    _image = widget.passedInAvatar;
    setState(() {});

    super.initState();
  }

  // Date select calendar popup
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(_dateController.text),
      firstDate: DateTime(0),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColor.primary, // header background color
              onPrimary: Colors.white, // header text color
              onSurface: Colors.black, // body text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColor.primary, // button text color
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked.toString() != _selectedDate) {
      _selectedDate = picked.toString();
      _dateController.text = _selectedDate.substring(0, _selectedDate.indexOf(' '));
    }
    setState(() {});
  }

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
        title: Text(
          L10n.of(context)!.accSettings,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Avatar
                      FormField(
                        builder: (FormFieldState<File> state) {
                          return GestureDetector(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(22, 15, 0, 0),
                              child: Row(
                                children: [
                                  Container(
                                    decoration: errorMsg?['photo'] != null
                                        ? BoxDecoration(
                                            border: Border.all(
                                              color: AppColor.error,
                                            ),
                                          )
                                        : null,
                                    child: CircleAvatar(
                                      radius: MediaQuery.of(context).size.width * 0.15,
                                      backgroundImage: FileImage(_image!),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(0, 95, 0, 0),
                                    child: Icon(
                                      Icons.edit,
                                      size: 18,
                                      color: AppColor.theme,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            onTap: () async {
                              _openPicker(state);
                            },
                          );
                        },
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(
                            height: 10,
                          ),
                          // Username
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.44,
                            child: TextFormField(
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return L10n.of(context)!.required;
                                }
                                if (value.length > 15) {
                                  return L10n.of(context)!.username15Char;
                                }
                                return null;
                              },
                              onChanged: (value) {
                                setState(() {
                                  errorMsg?['username'] = null;
                                });
                              },
                              controller: _usernameController,
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              decoration: InputDecoration(
                                errorText: errorMsg?['username'],
                                errorMaxLines: 2,
                                contentPadding: EdgeInsets.zero,
                                floatingLabelBehavior: FloatingLabelBehavior.always,
                                labelText: L10n.of(context)!.username,
                                labelStyle: TextStyle(
                                  color: AppColor.theme,
                                  fontSize: 16,
                                ),
                              ),
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                  errorMsg?['photo'] != null
                      ? Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                errorMsg?['photo'],
                                style: const TextStyle(
                                  color: AppColor.error,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        )
                      : Container(),
                  const SizedBox(
                    height: 12,
                  ),
                  // Date of Birth
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.44,
                        child: TextFormField(
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return L10n.of(context)!.username;
                            }
                            return null;
                          },
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          decoration: InputDecoration(
                            contentPadding: EdgeInsets.zero,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            labelText: L10n.of(context)!.birth,
                            labelStyle: TextStyle(
                              color: AppColor.theme,
                              fontSize: 16,
                            ),
                          ),
                          style: const TextStyle(fontSize: 16),
                          keyboardType: TextInputType.none,
                          onTap: () => _selectDate(context),
                          controller: _dateController,
                        ),
                      ),
                      // Gender
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.2,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: _isMale ? AppColor.theme : Colors.grey,
                            ),
                            splashFactory: NoSplash.splashFactory,
                          ),
                          onPressed: () {
                            if (!_isMale) {
                              setState(() {
                                _isMale = true;
                              });
                            }
                          },
                          child: Text(
                            L10n.of(context)!.mr,
                            style: TextStyle(
                              color: _isMale ? AppColor.theme : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.2,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: !_isMale ? AppColor.theme : Colors.grey,
                            ),
                            splashFactory: NoSplash.splashFactory,
                          ),
                          onPressed: () {
                            if (_isMale) {
                              setState(() {
                                _isMale = false;
                              });
                            }
                          },
                          child: Text(
                            L10n.of(context)!.miss,
                            style: TextStyle(
                              color: !_isMale ? AppColor.theme : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  // Last name
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.44,
                        child: TextFormField(
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return L10n.of(context)!.required;
                            }
                            return null;
                          },
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          controller: _lastnameController,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            contentPadding: EdgeInsets.zero,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            labelText: L10n.of(context)!.lastname,
                            labelStyle: TextStyle(
                              color: AppColor.theme,
                              fontSize: 16,
                            ),
                          ),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                      // First name
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.44,
                        child: TextFormField(
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return L10n.of(context)!.required;
                            }
                            return null;
                          },
                          textCapitalization: TextCapitalization.sentences,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          controller: _firstnameController,
                          decoration: InputDecoration(
                            contentPadding: EdgeInsets.zero,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            labelText: L10n.of(context)!.firstname,
                            labelStyle: TextStyle(
                              color: AppColor.theme,
                              fontSize: 16,
                            ),
                          ),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  // Email
                  SizedBox(
                    width: MediaQuery.of(context).size.width,
                    child: TextFormField(
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return L10n.of(context)!.required;
                        }
                        if (!EmailValidator.validate(value)) {
                          return L10n.of(context)!.validEmail;
                        }
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          errorMsg?['email'] = null;
                        });
                      },
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        errorText: errorMsg?['email'],
                        contentPadding: EdgeInsets.zero,
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                        labelText: L10n.of(context)!.email,
                        labelStyle: TextStyle(
                          color: AppColor.theme,
                          fontSize: 16,
                        ),
                      ),
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  // Intro
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              L10n.of(context)!.des,
                              style: TextStyle(
                                color: AppColor.theme,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      TextFormField(
                        maxLength: 800,
                        controller: _descriptionController,
                        onChanged: (_) => setState(() {
                          // to update the counterText
                        }),
                        maxLines: 5,
                        keyboardType: TextInputType.multiline,
                        decoration: OlDealInputDecoration(
                          counterText: '${_descriptionController.text.length} / 800',
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10.0,
                            horizontal: 10.0,
                          ),
                        ),
                        style: const TextStyle(
                          fontSize: 16,
                        ),
                        minLines: 5,
                        validator: (String? value) => null,
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                  // Save changes
                  SizedBox(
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
                          return;
                        }
                        _imageUpload = _newAvatar ? base64Encode(_image!.readAsBytesSync()) : null;

                        Map<String, dynamic> payload = {
                          'username': _usernameController.text,
                          'lastname': _lastnameController.text,
                          'firstname': _firstnameController.text,
                          'title_id': _isMale ? 1 : 2,
                          'dob': _dateController.text,
                          'email': _emailController.text,
                          'des': _descriptionController.text,
                        };
                        if (_imageUpload != null) {
                          payload['photo'] = _imageUpload;
                        }

                        context.loaderOverlay.show();
                        try {
                          var res = await Api().put(
                            path: '/api/user',
                            payload: payload,
                            headers: Api().defaultHeaders,
                          );

                          if (!(res?.success ?? false)) {
                            setState(() {
                              errorMsg = formatErrorMap(res?.validationErrors());
                            });
                          } else {
                            await user.fetchUserData();
                            if (context.mounted) {
                              AppToast.success(L10n.of(context)!.userProfUpdated);
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (context) {
                                    return DealAppLayout(index: 4);
                                  },
                                ),
                                (route) => false,
                              );
                            }
                          }
                        } on InternetConnectionException catch (_) {
                          if (context.mounted) {
                            noInternetConnectionDialog(context: context);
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
                  const SizedBox(
                    height: 14,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.45,
                        child: FloatingActionButton.extended(
                          heroTag: null,
                          elevation: 0,
                          highlightElevation: 0,
                          backgroundColor: AppColor.primary.withOpacity(0.7),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) {
                                  return const PhoneNumberChangeScreen();
                                },
                              ),
                            );
                          },
                          label: Text(
                            L10n.of(context)!.changePhoneNo,
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.45,
                        child: FloatingActionButton.extended(
                          heroTag: null,
                          elevation: 0,
                          highlightElevation: 0,
                          backgroundColor: AppColor.primary.withOpacity(0.7),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) {
                                  return const PwdChangeScreen();
                                },
                              ),
                            );
                          },
                          label: Text(
                            L10n.of(context)!.changePw,
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 14,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
