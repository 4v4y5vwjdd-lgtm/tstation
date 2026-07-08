import 'dart:convert';
import 'dart:io';

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../enums/account_settings.dart';
import '../../../enums/user_member_status.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../main.dart';
import '../../../models/user.dart';
import '../../../services/api.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/common.dart';
import '../../../utils/dialog.dart';
import '../../../utils/image_picker_util.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';
import '../../../utils/order_route_helper.dart';
import '../../settings/info_edit/phone_number_change_screen.dart';
import '../../settings/info_edit/pwd_auth_screen.dart';
import '../../settings/info_edit/widget/text_field_edit_screen.dart';
import '../../settings/widget/common_setting_tile.dart';
import '../idle_goods_main_screen.dart';
import 'username_edit_screen.dart';

GetIt _getIt = GetIt.instance;

class IdleUserInfoScreen extends StatefulWidget {
  const IdleUserInfoScreen({
    super.key,
    required this.avaterUrl,
  });
  final String? avaterUrl;

  @override
  State<IdleUserInfoScreen> createState() => _IdleUserInfoScreenState();
}

class _IdleUserInfoScreenState extends State<IdleUserInfoScreen> {
  String? _avaterUrl;
  Map<String, dynamic>? errorMsg;

  void _openPicker() async {
    List<File>? pickFiles = await ImagePickerUtil.pickImage(context);
    final finalImg = pickFiles?.firstOrNull;
    if(finalImg == null || pickFiles == null || pickFiles.isEmpty) return;
    if (mounted) context.loaderOverlay.show();
    try {
      if (context.mounted) {
        var res = await Api().put(
          path: '/api/user',
          payload: {
            'photo': base64Encode(finalImg.readAsBytesSync()),
          },
          headers: Api().defaultHeaders,
        );

        if (!(res?.success ?? false)) {
          setState(() {
            errorMsg = formatErrorMap(res?.validationErrors());
          });
        } else {
          if (mounted) {
            await _user.fetchUserData(context);
            setState(() {
              _avaterUrl = _user.avatar;
            });

          }
        }
      }
    } on InternetConnectionException catch (_) {
      if (mounted) {
        showNoInternetDialog(context: context);
      }
    } finally {
      if (mounted) {
        context.loaderOverlay.hide();
      }
    }
  }

  final User _user = _getIt.get<User>();
  @override
  void initState() {
    _avaterUrl = widget.avaterUrl;
    setState(() {});

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;
    return CustomWillPopScope(
      onWillPop: () async {

        return true;
      },
      child: Scaffold(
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
          centerTitle: true,
        ),
        body: ScrollConfiguration(
          behavior: DisableScrollGlow(),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  // Avatar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(22, 15, 0, 0),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: MediaQuery.of(context).size.width * 0.15,
                                backgroundImage: appNetworkImage(_avaterUrl!),
                                backgroundColor: Colors.transparent,
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(0, 95, 0, 0),
                                child: Icon(
                                  Icons.edit,
                                  size: 18,
                                  color: AppColor.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        onTap: () async {
                          _openPicker();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 35,
                  ),
                  // Username
                  CommonSettingTile(title: l10n.username, onTap: _onChangeUsername, trailingText: _user.username,),
                  Divider(
                    height: 0,
                    color: AppColor.paragraph,
                  ),
                  CommonSettingTile(title: l10n.changePhoneNo, onTap: _onChangePhoneNo, trailingText: (maskPhoneNumber(isdCode: _user.phoneCountryCode, phoneNumber: _user.phoneNumber)),),
                  Divider(
                    height: 0,
                    color: AppColor.paragraph,
                  ),
                  CommonSettingTile(title: l10n.changePw, onTap: _onChangePWD,),
                  Divider(
                    height: 0,
                    color: AppColor.paragraph,
                  ),
                  CommonSettingTile(
                    title: l10n.idVerify,
                    trailingText: l10n.identityVerifyIncomplete,
                    onTap: () => OrderRouteHelper.navigateToTimeTradingRegistration(context),
                  ),

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
  Future<void> _onChangePhoneNo()async{
    pushScreen(context, PhoneNumberChangeScreen(callback: (){
      pushReplaceScreen( navigatorKey.currentContext! , IdleGoodsMainScreen(initTab: MainTab.profile,));
    },));
  }

  Future<void> _onChangePWD()async{
    pushScreen(context, const PwdAuthScreen());
  }

  Future<void> _onChangeUsername()async {
    pushScreen(context, UsernameEditScreen(fieldType: AccountSettings.username, initialValue: _user.username,));
  }
}
