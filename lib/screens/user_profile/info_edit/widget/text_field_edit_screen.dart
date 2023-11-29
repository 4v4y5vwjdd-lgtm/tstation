import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../../enums/account_settings.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/user.dart';
import '../../../../services/api.dart';
import '../../../../styles/color.dart';
import '../../../../utils/dialog.dart';
import '../../../../utils/exception.dart';
import '../../../../utils/fileio.dart';
import '../../../../utils/misc.dart';
import '../../../../utils/toast.dart';
import '../user_info_screen.dart';

GetIt _getIt = GetIt.instance;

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

  String _selectedDate = '';
  bool showAge = false;

  TextInputType _keyboardType() {
    switch (widget.fieldType) {
      case AccountSettings.email:
        return TextInputType.emailAddress;
      case AccountSettings.description:
        return TextInputType.multiline;
      case AccountSettings.dob:
        return TextInputType.none;
      default:
        return TextInputType.text;
    }
  }

  @override
  void initState() {
    _controller.text = widget.initialValue != null ? widget.initialValue.toString() : '';
    showAge = _user.showAge;
    if (widget.fieldType == AccountSettings.dob) {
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
              onPressed: () async {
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
                    await _user.fetchUserData();
                    var image = await networkImageToTempFile(
                      _user.avatar,
                      _user.avatarFileName,
                    );
                    setState(() {});
                    if (context.mounted) {
                      AppToast.success(L10n.of(context)!.userProfUpdated);
                      Navigator.of(context).pop();
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => UserInfoScreen(
                            passedInAvatar: image,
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
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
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
                  onTap: widget.fieldType == AccountSettings.dob
                      ? () async {
                          _selectDate(context);
                        }
                      : null,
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
                  readOnly: widget.fieldType == AccountSettings.dob ? true : false,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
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
                    counterText:
                        widget.fieldType == AccountSettings.description ? '${_controller.text.length} / 800' : null,
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                    labelText: widget.fieldType.toLocalizedString(context),
                    labelStyle: TextStyle(
                      color: AppColor.theme,
                      fontSize: 16,
                    ),
                  ),
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            if (widget.fieldType == AccountSettings.dob)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color.fromRGBO(255, 255, 255, 1),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.18),
                      spreadRadius: 1,
                      blurRadius: 2,
                      offset: const Offset(0, 0),
                    ),
                  ],
                ),
                child: SwitchListTile(
                  value: showAge,
                  title: Text(L10n.of(context)!.showAge),
                  onChanged: (value) {
                    setState(() {
                      showAge = value;
                    });
                  },
                ),
              )
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? picked;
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
                      Navigator.of(context).pop();
                    },
                    child: Text(L10n.of(context)!.confirm),
                  ),
                ],
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: DateTime.tryParse(widget.initialValue),
                  maximumYear: DateTime.now().year,
                  onDateTimeChanged: (value) {
                    setState(() {
                      picked = value;
                      if (picked != null && picked.toString() != _selectedDate) {
                        _selectedDate = picked.toString();
                        _controller.text = _selectedDate.substring(0, _selectedDate.indexOf(' '));
                      }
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
}
