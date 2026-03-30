import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../../enums/account_settings.dart';
import '../../../../enums/user_verify_status.dart';
import '../../../../exceptions/no_internet_exception.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/user.dart';
import '../../../../services/api.dart';
import '../../../../styles/box_decoration.dart';
import '../../../../styles/color.dart';
import '../../../../utils/dialog.dart';
import '../../../../utils/misc.dart';
import '../../../../utils/toast.dart';
import '../user_info_screen.dart';

GetIt _getIt = GetIt.instance;

/// User info field update screen
class TextFieldEditScreen extends StatefulWidget {
  final AccountSettings fieldType;
  final dynamic initialValue;
  final String? Function(String?)? validator;
  final Function()? onTap;

  const TextFieldEditScreen({
    super.key,
    required this.fieldType,
    this.initialValue,
    this.validator,
    this.onTap,
  });

  @override
  State<TextFieldEditScreen> createState() => _TextFieldEditScreenState();
}

class _TextFieldEditScreenState extends State<TextFieldEditScreen> {
  final GlobalKey _formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController();
  final User _user = _getIt.get<User>();
  Map<String, dynamic>? errorMsg;
  DateTime? picked = DateTime.now();
  String _selectedDate = '';
  bool showAge = false;


  bool get _isFieldRestricted {
    // 如果用户未认证，则不受限
    if (_user.kyc != UserVerifyStatus.confirmed) return false;

    // 定义认证后禁止修改的字段枚举
    const restrictedFields = [
      AccountSettings.dob,
      AccountSettings.firstname,
      AccountSettings.lastname,
      AccountSettings.email,
      AccountSettings.title,
    ];

    return restrictedFields.contains(widget.fieldType);
  }

  TextInputType _keyboardType() {
    Map<AccountSettings, TextInputType> type = {
      AccountSettings.email: TextInputType.emailAddress,
      AccountSettings.description: TextInputType.multiline,
      AccountSettings.dob: TextInputType.none,
    };
    return type[widget.fieldType] ?? TextInputType.text;
  }

  @override
  void initState() {
    _controller.text = widget.initialValue != null ? widget.initialValue.toString() : '';
    showAge = _user.showAge;
    if (widget.fieldType == AccountSettings.dob && _user.dob == null) {
      Future.delayed(Duration.zero, () {
        _selectDate(context);
      });
    }
    super.initState();
  }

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
          L10n.of(context)!.accSettings,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        actions: [
          SizedBox(
            width: 70,
            child: TextButton(
              onPressed: _isFieldRestricted ? null : () async {
                closeKeyboard();
                if (!(_formKey.currentState as FormState).validate()) {
                  return;
                }

                context.loaderOverlay.show();
                try {
                  Map<String, dynamic> payload = {
                    widget.fieldType.fieldName: _controller.text,
                  };
                  if (widget.fieldType == AccountSettings.dob) {
                    payload['show_age'] = showAge ? 1 : 0;
                  }

                  var res = await Api().put(
                    path: '/api/user',
                    payload: payload,
                  );

                  if (!(res?.success ?? false)) {
                    setState(() {
                      errorMsg = formatErrorMap(res?.validationErrors());
                    });
                  } else {
                    if (context.mounted) await _user.fetchUserData(context);
                    setState(() {});
                    if (context.mounted) {
                      AppToast.success(L10n.of(context)!.userProfUpdated);
                      Navigator.of(context).pop();
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => UserInfoScreen(
                            passedInAvatar: _user.avatarImage!,
                          ),
                        ),
                      );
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
              child: Text(
                L10n.of(context)!.save,
                style:  TextStyle(
                  color: _isFieldRestricted ? Colors.white54 : Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          )
        ],
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Form(
                key: _formKey,
                child: TextFormField(
                  autofocus: true,
                  onTap:(_isFieldRestricted || widget.fieldType != AccountSettings.dob)
                      ? null // 如果受限，点击不弹出任何日期选择器或键盘
                      : () async {
                    _selectDate(context);
                  },
                  validator: widget.validator ??
                      (value) {
                        if (value == null || value.isEmpty) {
                          return L10n.of(context)!.required;
                        }
                        return null;
                      },
                  onChanged: (value) {
                    setState(() {
                      errorMsg?[widget.fieldType.fieldName] = null;
                    });
                  },
                  controller: _controller,
                  maxLines: widget.fieldType == AccountSettings.description ? 5 : null,
                  minLines: widget.fieldType == AccountSettings.description ? 5 : null,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  keyboardType: _keyboardType(),
                  readOnly: _isFieldRestricted || widget.fieldType == AccountSettings.dob,
                  maxLength: widget.fieldType == AccountSettings.description ? 500 : null,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    helperText: _isFieldRestricted
                        ? L10n.of(context)!.cannotModifyTip
                        : null,
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: AppColor.paragraph.withOpacity(0.7),
                      ),
                    ),
                    focusedBorder: widget.fieldType == AccountSettings.dob
                        ? OutlineInputBorder(
                            borderSide: BorderSide(
                              color: AppColor.paragraph.withOpacity(0.7),
                            ),
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                    errorText: errorMsg?[widget.fieldType.fieldName],
                    contentPadding: EdgeInsets.all(widget.fieldType == AccountSettings.description ? 12 : 8),
                    counterText: widget.fieldType == AccountSettings.description ? '${_controller.text.length} / 500' : null,
                    counterStyle: TextStyle(
                      color: AppColor.paragraph,
                    ),
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    labelText: widget.fieldType.toLocalizedString(context),
                    labelStyle: TextStyle(
                      color: AppColor.primary,
                      fontSize: 16,
                    ),
                  ),
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            if (widget.fieldType == AccountSettings.dob)
              Container(
                decoration: roundedBoxWithShadow,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Text(
                        L10n.of(context)!.ageShowModel,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                    ),
                    // 选项一：实际年龄 (对应 true)
                    RadioListTile<bool>(
                      activeColor: AppColor.primary,
                      title: Text(L10n.of(context)!.showActualAge),
                      // 动态显示当前真实的岁数作为辅助参考
                      subtitle: _user.dob != null
                          ? Text("${_getActualAge(_user.dob)}${L10n.of(context)!.age}")
                          : null,
                      value: true,
                      groupValue: showAge,
                      onChanged: (value) {

                        setState(() => showAge = value!);
                        // _updateUserAgeMode(true); // 同步后端
                      },
                    ),
                    // 选项二：年龄范围 (对应 false)
                    RadioListTile<bool>(
                      activeColor: AppColor.primary,
                      title: Text(L10n.of(context)!.showRangeAge),
                      // 动态显示当前对应的范围作为辅助参考
                      subtitle: _user.dob != null

                          ? Text('${_getAgeRangeString(_getActualAge(_user.dob), context)}${L10n.of(context)!.age}')
                          : null,
                      value: false,
                      groupValue: showAge,
                      onChanged: (value) {
                        setState(() => showAge = value!);
                        // _updateUserAgeMode(false); // 同步后端
                      },
                    ),
                  ],
                ),
              )
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
      ),
      builder: (context) {
        return Container(
          height: 250,
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      if (picked != null && picked.toString() != _selectedDate) {
                        _selectedDate = picked.toString();
                        _controller.text = _selectedDate.substring(0, _selectedDate.indexOf(' '));
                      }
                      Navigator.of(context).pop();
                    },
                    child: Text(L10n.of(context)!.confirm),
                  ),
                ],
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: DateTime.tryParse(widget.initialValue.toString()),
                  maximumYear: DateTime.now().year,
                  onDateTimeChanged: (value) {
                    setState(() {
                      picked = value;
                    });
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  // 获取纯数字的实际年龄
  int _getActualAge(String? dob) {
    if (dob == null) return 0;
    DateTime birthDate = DateTime.parse(dob);
    DateTime today = DateTime.now();
    int age = today.year - birthDate.year;
    if (today.month < birthDate.month || (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }
    return age;
  }

// 获取范围描述字符串 (例如: "20-24")
  String _getAgeRangeString(int age, BuildContext context) {
    if (age >= 65) return '65${L10n.of(context)!.age}+';
    int start = (age ~/ 5) * 5;
    int end = start + 4;
    return '$start-$end';
  }
}
