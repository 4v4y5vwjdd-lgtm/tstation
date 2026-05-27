import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../../enums/account_settings.dart';
import '../../../../exceptions/no_internet_exception.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/user.dart';
import '../../../../services/api.dart';
import '../../../../styles/color.dart';
import '../../../../utils/dialog.dart';
import '../../../../utils/misc.dart';
import '../../../../utils/toast.dart';
import '../../../enums/user_member_status.dart';
import '../../../utils/common.dart';
import '../idle_goods_main_screen.dart';

GetIt _getIt = GetIt.instance;

/// 专属用户名/昵称修改界面
class UsernameEditScreen extends StatefulWidget {
  final AccountSettings fieldType;
  final dynamic initialValue;
  final String? Function(String?)? validator;

  const UsernameEditScreen({
    super.key,
    required this.fieldType,
    this.initialValue,
    this.validator,
  });

  @override
  State<UsernameEditScreen> createState() => _UsernameEditScreenState();
}

class _UsernameEditScreenState extends State<UsernameEditScreen> {
  final GlobalKey _formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController();
  final User _user = _getIt.get<User>();
  Map<String, dynamic>? errorMsg;

  @override
  void initState() {
    super.initState();
    _controller.text = widget.initialValue != null ? widget.initialValue.toString() : '';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context)!;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          L10n.of(context)!.accSettings,
          style: const TextStyle(fontSize: 17.0, color: Colors.white, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: ()async=>_saveUsername(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                L10n.of(context)!.save,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.fieldType.toLocalizedString(context),
              style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Form(
              key: _formKey,
              child: TextFormField(
                autofocus: true,
                controller: _controller,
                validator: widget.validator ?? (value) {
                  if (value == null || value.isEmpty) {
                    return L10n.of(context)!.required;
                  }
                  if (value.length < 2) {
                    return L10n.of(context)!.username2Char;
                  }
                  if (value.length > 15) {
                    return L10n.of(context)!.username15Char;
                  }
                  if (value.contains(RegExp(r'\s'))) {
                    return L10n.of(context)!.usernameNoSpace;
                  }
                  if (value.contains(
                    RegExp(r'(\u00a9|\u00ae|[\u2000-\u3300]|\ud83c[\ud000-\udfff]|\ud83d[\ud000-\udfff]|\ud83e[\ud000-\udfff])'),
                  )) {
                    return L10n.of(context)!.usernameNoEmoji;
                  }
                  return null;
                },
                onChanged: (value) {
                  if (errorMsg != null) {
                    setState(() => errorMsg = null);
                  }
                },
                style: const TextStyle(fontSize: 15, color: Colors.black87),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  errorText: errorMsg?[widget.fieldType.fieldName],
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black.withOpacity(0.06)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: AppColor.primary.withOpacity(0.7), width: 1.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            /*const SizedBox(height: 32),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black.withOpacity(0.04)),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    closeKeyboard();
                    pushReplaceScreen(context, PhoneNumberChangeScreen(callback: (){
                      pushReplaceScreen( navigatorKey.currentContext! , IdleGoodsMainScreen(initTab: MainTab.profile,));
                    },));
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColor.primary.withOpacity(0.08),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.phone_iphone_rounded, color: AppColor.primary, size: 20),
                        ),
                        const SizedBox(width: 14),
                         Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.changeBoundPhone,
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87),
                              ),
                              SizedBox(height: 2),
                              Text(
                                t.phoneUpdateTip,
                                style: TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey.shade400, size: 14),
                      ],
                    ),
                  ),
                ),
              ),
            ),*/
          ],
        ),
      ),
    );
  }

  Future<void> _saveUsername(BuildContext context) async {
    closeKeyboard();
    if (!(_formKey.currentState as FormState).validate()) return;

    context.loaderOverlay.show();
    try {
      Map<String, dynamic> payload = {
        widget.fieldType.fieldName: _controller.text.trim(),
      };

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
        if (context.mounted) {
          AppToast.success(L10n.of(context)!.userProfUpdated);
          pushReplaceScreen(context, IdleGoodsMainScreen(initTab: MainTab.profile,));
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
  }
}