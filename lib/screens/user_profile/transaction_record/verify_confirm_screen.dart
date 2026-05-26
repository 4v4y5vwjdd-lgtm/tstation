import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:path/path.dart';

import '../../../config/definition.dart';
import '../../../enums/user_verify_status.dart';
import '../../../l10n/l10n.dart';
import '../../../models/user.dart';
import '../../../models/user_verify_data.dart';
import '../../../styles/color.dart';
import '../../../utils/common.dart';
import '../../../utils/toast.dart';
import '../../authentication/authentication_screen.dart';

class VerifyConfirmScreen extends StatelessWidget {
  final UserVerifyData model;
  final String? errorMessage;
  final Function()? returnEdit;
  const VerifyConfirmScreen({
    super.key,
    required this.model,
    this.errorMessage,
    this.returnEdit
  });

  @override
  Widget build(BuildContext context) {
    final user = getIt.get<User>();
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
          L10n.of(context)!.idVerify,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 Align(
                   alignment: Alignment.center,
                   child: Text(
                     errorMessage == null
                        ? user.kyc == UserVerifyStatus.pending
                            ? L10n.of(context)!.auditingTip
                            : L10n.of(context)!.reviewYourData
                        : errorMessage!,
                    style: TextStyle(
                       fontSize: 14,
                       color: AppColor.secondary,
                     ),
                   ),
                 ),
                const SizedBox(height: 24),

                _sectionCard(
                  title: L10n.of(context)!.idVerify,
                  children: [
                    _infoRow(L10n.of(context)!.idFullNameTip, model.idName),
                    _infoRow(L10n.of(context)!.idNumberTip, model.idNumber),
                    _infoRow(L10n.of(context)!.emailTip, model.email),
                  ],
                ),

                const SizedBox(height: 20),

                _sectionCard(
                  title: L10n.of(context)!.bankInfo,
                  children: [
                    _infoRow(L10n.of(context)!.fpsAccount, model.fpsNumber),
                    if(model.bankName != null)...[
                      _infoRow(L10n.of(context)!.bankName2, model.bankInfo?.name.get(AppLocalization.currentLocale!)),
                      if(model.customBank != null)
                        _infoRow(L10n.of(context)!.otherBankNameTip, model.customBank),
                      _infoRow(L10n.of(context)!.bankCode, model.bankCode),
                      _infoRow(L10n.of(context)!.branchCode, model.branchCode),
                      _infoRow(
                          L10n.of(context)!.bankAccount,
                          (model.accountNumber)),
                    ],
                  ],
                ),



                const SizedBox(height: 20,),

                _imageCard(context),

                if(model.status != 'confirmed' && !(user.kyc == UserVerifyStatus.pending))...[
                  const SizedBox(height: 20),
                  InkWell(
                    onTap: () => returnEdit != null ? returnEdit!() : Navigator.pop(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        L10n.of(context)!.returnEdit,
                        style: TextStyle(
                          color: Colors.blue,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 40),
              ],
            ),
          ),

          /// 底部固定按钮
          if(!(user.kyc == UserVerifyStatus.pending) && errorMessage == null)
              _bottomButton(context),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value ?? '-',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           Text(
            L10n.of(context)!.idFrontImage,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: model.idFrontFile != null
                  ? Image.file(model.idFrontFile!)
                  : model.idFrontUrl != null ?appImage(model.idFrontUrl!,
                      height: 180, width: double.infinity, fit: BoxFit.cover) : null),
        ],
      ),
    );
  }

  Widget _bottomButton(BuildContext context) {
    return Positioned(
      bottom: 20,
      left: 20,
      right: 20,
      child: SizedBox(
        height: 54,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          onPressed: () async{
            // 提交逻辑
            context.loaderOverlay.show();
            try{
              if(await UserVerifyData.userVerify(data: model)){
                if(!context.mounted)return;
                Navigator.of(context).pop('withdraw');
              }
            }catch(e){
              GetIt.instance.get<Logger>().e(e.toString(), error: e);
              if(context.mounted) {
                AppToast.alert(L10n.of(context)!.unknownError);
              }
            }finally{
              if(context.mounted) context.loaderOverlay.hide();
            }
          },
          child:  Text(
            L10n.of(context)!.submit,
            style: TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }

  String _maskAccount(String account) {
    if (account.length <= 4) return account;
    return "•••• ${account.substring(account.length - 4)}";
  }
}
