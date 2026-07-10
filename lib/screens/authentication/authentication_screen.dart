import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../services/api.dart';
import '../../styles/color.dart';
import '../../styles/input_decorations.dart';
import '../../styles/text.dart';
import '../../utils/dialog.dart';
import '../../utils/launch_utils.dart';
import '../../utils/misc.dart';
import '../../utils/toast.dart';
import '../../widgets/navigation.dart';
import '../../widgets/screen/membership_upgrade_page.dart';
import '../../widgets/screen/plan_select_page.dart';
import 'login_screen.dart';
import 'widgets/terms_form_field.dart';

GetIt getIt = GetIt.instance;

class AuthenticationScreen extends StatefulWidget {
  final String? referralCode;
  final String? referralNumber;
  const AuthenticationScreen({
    super.key,
    this.referralNumber,
    this.referralCode
  });

  @override
  State<AuthenticationScreen> createState() => _AuthenticationScreenState();
}

class _AuthenticationScreenState extends State<AuthenticationScreen> {
  late PhoneNumber _phoneNumber;

  @override
  void initState() {
    _phoneNumber = PhoneNumber(
      countryISOCode: AppLocalization.defaultCountry.code,
      countryCode: '+${AppLocalization.defaultCountry.dialCode}',
      number: '',
    );
    super.initState();
  }

  final _formKey = GlobalKey<FormState>();
  Map<String, dynamic>? errorMsg = {};

  Future<void> _proceed(PhoneNumber phoneNumber) async {
    String countryCode = phoneNumber.countryCode.replaceAll(RegExp(r'\D'), '');
    String number = phoneNumber.number;
    Api().post(
      path: '/api/auth/check-registration',
      payload: {'country': countryCode, 'number': number},
    )?.then((res) async {
      if (!mounted) {
        return;
      } else if (!res.success) {
        AppToast.warn(res.message);
        return;
      }

      if (res.data!['is_registered']) {
        final userType = int.tryParse(res.data!['user_type']?.toString() ?? '');

        // （type 3）→ 开通时间买卖页，携带邀请人
        if (userType == 3) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => PlanSelectionPage(
                phone: phoneNumber,
                referralCode: widget.referralCode,
                referralNumber: widget.referralNumber,
                isRegister: false,
              ),
            ),
          );
          return;
        }

        // 基本会员（type 1）→ 用户升级页，携带邀请人（无需先登录）
        if (userType == 1) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => MembershipUpgradePage(
                phone: phoneNumber,
                referralCode: widget.referralCode,
                referralNumber: widget.referralNumber,
              ),
            ),
          );
          return;
        }

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (BuildContext context) => LoginScreen(
              phoneNumber: phoneNumber,
            ),
          ),
        );
      } else {
        // 禁止web已有账号的进行注册
        if(res.data!['is_web_registered']){
          closeKeyboard();
          AppToast.warn(L10n.of(context)!.registeredOnWebOnly);
          return ;
        }else{
          captchaDialog(
            context: context,
            onConfirm: () {
              Navigator.of(context).push(
                  MaterialPageRoute(builder: (context)=>PlanSelectionPage(phone: phoneNumber, referralCode: widget.referralCode, referralNumber: widget.referralNumber,))
              );
              /*Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OtpInputScreen(
                  countryCode: phoneNumber.countryCode,
                  number: phoneNumber.number,
                  title: L10n.of(context)!.newAccReg,
                  onCompleted: (pin) async {
                    var res_ = await Api().post(
                      path: '/api/auth/register',
                      payload: {
                        'phone': {
                          'country': countryCode,
                          'number': number,
                        },
                        'otp': pin,
                      },
                    );
                    return res_;
                  },
                  onSuccess: (completedRes) {
                    getIt.get<User>().login(token: completedRes.data!['token']);

                    if (context.mounted) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) {
                            return const RegisterPwdScreen();
                          },
                        ),
                      );
                    }
                  },
                ),
              ),
            );*/
            },
          );
        }
      }
    }).onError((error, stackTrace) {
      // AppToast.alert(L10n.of(context)!.networkError);
    });
  }

  @override
  Widget build(BuildContext context) {

    // return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final l10n = L10n.of(context);
    // 如果 l10n 还没准备好，显示一个加载中或者空白，防止崩溃
    if (l10n == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(
            Icons.close,
            color: Colors.black,
          ),
          onPressed: () {
            Navigator.of(context).pop();
            /*Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) {
                  return const DealAppLayout(index: 0);
                },
              ),
              (route) => false,
            );*/
          },
        ),
        actions: [
          TextButton(
            onPressed: (){LaunchUtils.openWhatsApp();},
            child: Text(
              L10n.of(context)!.help,
              style: const TextStyle(color: Colors.grey),
            ),
          )
        ],
      ),
      body: Container(
        padding: const EdgeInsets.all(30.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  L10n.of(context)!.loginRegister,
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(height: 48),
                Center(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                        child: IntlPhoneField(
                          dropdownIcon: Icon(
                            Icons.arrow_drop_down,
                            color: AppColor.primary,
                          ),
                          autofocus: true,
                          invalidNumberMessage: L10n.of(context)!.invalidPhoneNumber,
                          initialCountryCode: AppLocalization.defaultCountry.code,
                          countries: AppLocalization.supportedCountries,
                          pickerDialogStyle: PickerDialogStyle(
                            searchFieldInputDecoration: InputDecoration(
                              hintText: L10n.of(context)!.searchCountry,
                            ),
                          ),
                          languageCode: AppLocalization.currentLanguageCode,
                          decoration: UlDealInputDecoration(
                            counterText: '',
                            label: Text(L10n.of(context)!.phoneNumber),
                            errorText: errorMsg?['phone'],
                            contentPadding: const EdgeInsets.only(bottom: 16.0),
                          ),
                          onChanged: (phone) {
                            setState(() {
                              _phoneNumber = phone;
                              errorMsg?['phone'] = null;
                            });
                          },
                          onCountryChanged: (country) {
                            _phoneNumber = PhoneNumber(
                              countryISOCode: country.code,
                              countryCode: country.dialCode,
                              number: _phoneNumber.number,
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                L10n.of(context)!.unregisterPhoneNumber,
                                style: TextStyle(color: AppColor.paragraph, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const TermsCheckboxFormField(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: SizedBox(
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: FloatingActionButton.extended(
                                  heroTag: null,
                                  elevation: 0,
                                  highlightElevation: 0,
                                  backgroundColor: AppColor.primary,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                  onPressed: () {
                                    if (!(_formKey.currentState?.validate() ?? false) ) return;
                                    if (_phoneNumber.number.isEmpty) {
                                      setState(() {
                                        errorMsg?['phone'] = L10n.of(context)!.enterPhoneNumber;
                                      });
                                      return;
                                    } else if (!(_formKey.currentState?.validate() ?? false)) {
                                      return;
                                    }

                                    context.loaderOverlay.show();
                                    _proceed(_phoneNumber).then((value) => context.loaderOverlay.hide());
                                  },
                                  label: WhiteText(L10n.of(context)!.proceed),
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
