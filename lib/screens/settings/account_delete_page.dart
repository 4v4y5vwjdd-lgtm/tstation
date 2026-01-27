import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import '../../utils/toast.dart';
import '../../widgets/navigation.dart';
import '../user_profile/deal_record/legal_document_page.dart';

class AccountDeletionPage extends StatefulWidget {
  const AccountDeletionPage({super.key});

  @override
  State<AccountDeletionPage> createState() => _AccountDeletionPageState();
}

class _AccountDeletionPageState extends State<AccountDeletionPage> {
  bool _isAgreed = false;
  final User _user = GetIt.instance.get<User>();
  @override
  Widget build(BuildContext context) {
    final  phoneNumber = '${_user.phoneCountryCode} ${_user.phoneNumber}';
    final String fullText = L10n.of(context)!.terminationConfirm(phoneNumber);
    //  找到电话号码在翻译后的字符串中的位置
    final int startIndex = fullText.indexOf(phoneNumber);
    final int endIndex = startIndex + phoneNumber.length;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          L10n.of(context)!.terminationAccount,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0,vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Text(
              L10n.of(context)!.terminationCurrent,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            // 提示信息区域
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF5F6), // 浅粉色背景
                borderRadius: BorderRadius.circular(12),
              ),
              child: RichText(
                text:  TextSpan(
                  style: TextStyle(color: Color(0xFF666666), fontSize: 15, height: 1.5),
                  children: [
                    TextSpan(text: fullText.substring(0, startIndex)),
                    TextSpan(
                        text: phoneNumber,
                        style: TextStyle(color: Color(0xFFE94C6E), fontWeight: FontWeight.bold)
                    ),
                    TextSpan(text: fullText.substring(endIndex)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
             Text(
              L10n.of(context)!.terminationNotice2,
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),

            const Spacer(),
          ],
        ),
      ),
      // 底部操作区：通过底部固定位并配合 SafeArea 实现避让
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.only(bottom: 12), // 额外增加一点离底部的边距
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min, // 确保 Column 只占用必要的高度
            children: [
              // 同意勾选框
              Row(
                children: [
                  Checkbox(
                    value: _isAgreed,
                    activeColor: const Color(0xFFE94C6E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    onChanged: (val) => setState(() => _isAgreed = val!),
                  ),
                   Text(L10n.of(context)!.readAndAgree),
                  GestureDetector(
                    onTap: () {
                      /*final terminationTitle = Global.settings['account_termination']
                      [PageComponent.title]
                          ?.get(AppLocalization.currentLocale!) ??
                          '';
                      final terminationDetails = Global.settings['account_termination']
                      [PageComponent.details]
                          ?.get(AppLocalization.currentLocale!) ??
                          '';*/
                      final terminationTitle =Global.settings['account_termination_title'].get(AppLocalization.currentLocale!) ?? '';

                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => LegalDocumentPage(
                              title: terminationTitle,
                              remark: 'Account Termination')));
                    },
                    child:  Text(
                      '《${L10n.of(context)!.terminationNotice}》',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // 注销按钮
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isAgreed ? () { showDeleteAccountDialog(context); } : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text(
                    L10n.of(context)!.terminationAccount,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),

                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void showDeleteAccountDialog(BuildContext context) {
    final TextEditingController passwordController = TextEditingController();
    // 初始状态为隐藏密码
    bool isPasswordVisible = false;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error,
                      size: 60,
                      color: Color(0xFF4A5559),
                    ),
                    const SizedBox(height: 20),
                     Text(
                      L10n.of(context)!.terminationTip,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // --- 密码输入框 ---
                    TextField(
                      controller: passwordController,
                      obscureText: !isPasswordVisible,
                      onChanged: (value) {
                        setState(() {}); // 更新注销按钮状态
                      },
                      decoration: InputDecoration(
                        hintText: L10n.of(context)!.terminationTip2,
                        hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                        filled: true,
                        fillColor: const Color(0xFFF5F5F5),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                        // --- 新增：小眼睛图标按钮 ---
                        suffixIcon: IconButton(
                          icon: Icon(
                            isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            // 切换显示/隐藏状态
                            setState(() {
                              isPasswordVisible = !isPasswordVisible;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: () => Navigator.pop(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0D1417),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child:  Text(L10n.of(context)!.cancel),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: passwordController.text.isNotEmpty
                                  ? () async{
                                // 处理注销逻辑
                                _handleTermination(context, passwordController.text);
                              }
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFF2D55),
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: Colors.grey.shade300,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Text(L10n.of(context)!.termination),
                            ),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
  void _handleTermination(BuildContext context, String password) async{
    try{
      context.loaderOverlay.show();
      final res = await _user.termination(password: password);
      if(res){
        if(context.mounted){
          AppToast.alert(L10n.of(context)!.cancellationSuccess);
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => DealAppLayout(index: 0)),
                (route) => false,
          );
        }
      }
    }catch(e){
      GetIt.instance.get<Logger>().e(e.toString());
    }finally{
      if(context.mounted)context.loaderOverlay.hide();
    }
  }
}