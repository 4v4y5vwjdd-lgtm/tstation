
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../../config/definition.dart';
import '../../../enums/page_component.dart';
import '../../../enums/user_verify_status.dart';
import '../../../l10n/l10n.dart';
import '../../../main.dart';
import '../../../models/bank_verify_model.dart';
import '../../../models/identity_verify_model.dart';
import '../../../models/translation.dart';
import '../../../models/user.dart';
import '../../../models/wallet_info.dart';
import '../../../services/api.dart';
import '../../../styles/color.dart';
import '../../../styles/material_icon_assets.dart';
import '../../../utils/common.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';
import '../../authentication/authentication_screen.dart';
import '../../settings/verify/bank_verify_screen.dart';
import '../../settings/verify/identity_verify_screen.dart';
import 'transactions_history_screen.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  final TextEditingController _amountController = TextEditingController();
  WalletInfo? walletInfo;
  final _formKey = GlobalKey<FormState>();
  double settlementAmount = 0.0;
  bool _isSumbitting = false;
  AutovalidateMode _autoValidateMode = AutovalidateMode.disabled;
  late final future;

  @override
  void initState() {
    super.initState();
    fetchWalletInfo();
    future  = fetchWithdrawDta();
  }

  void fetchWalletInfo() async {
    final res = await Api().get(path: 'api/verify/wallet');
    if(res?.success ?? false){
      setState(() {
        walletInfo = WalletInfo.formJson(res!.data!['wallet']);
      });
    }
  }

  void calculateSettlementAmount(String value) {
    if (walletInfo == null) return;
    double amount = double.tryParse(value) ?? 0;
    double result = amount - walletInfo!.withdrawFee;
    setState(() {
      settlementAmount = result < 0 ? 0 : result;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (walletInfo == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final minWithdraw = int.parse(Global.settings['minimum_withdraw'].toString());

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
            L10n.of(context)!.buildWithdraw,
            style: const TextStyle(fontSize: 18.0, color: Colors.white),
          ),
          centerTitle: true,
        ),
        body: SafeArea(child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(L10n.of(context)!.myWallet, style: TextStyle(color: AppColor.paragraph, fontSize: 18)),
                const SizedBox(height: 8),
                Text(
                  formatPrice2(price: walletInfo!.balance),
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                _buildWithdrawButton(null, L10n.of(context)!.checkPayment, _navigateToWithdrawHistory),
                const SizedBox(height: 24),
                Form(
                  key: _formKey,
                  child: TextFormField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}$'),
                      ),
                    ],

                    decoration:  InputDecoration(
                      labelText: L10n.of(context)!.withdrawAmountTip,
                      border: OutlineInputBorder(),
                    ),
                    onChanged: calculateSettlementAmount,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return L10n.of(context)!.withdrawAmountTip2;
                      }

                      final amount = double.tryParse(value);
                      if (amount == null) {
                        return L10n.of(context)!.validAmountTip;
                      }

                      if (amount <= 0) {
                        return L10n.of(context)!.minAmountTip;
                      }

                      if (amount > walletInfo!.balance) {
                        return L10n.of(context)!.noBalanceTip;
                      }
                      double result = amount;
                      if(result < minWithdraw){
                        return L10n.of(context)!.minBalanceTip(minWithdraw);
                      }

                      return null;
                    },
                    autovalidateMode: _autoValidateMode,
                  ),
                ),
                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8)),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(L10n.of(context)!.withdrawFee),
                          Text(formatPrice2(price: walletInfo!.withdrawFee)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Divider(height: 8,),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(L10n.of(context)!.finalAmount, style: TextStyle(fontWeight: FontWeight.bold)),
                          Text(formatPrice2(price: settlementAmount),
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Align(
                  alignment: Alignment.center,
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildWithdrawButton(const Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 18,
                        ), L10n.of(context)!.myWalletInfo, _navigateToAccountPage),

                      ],
                    ),
                  ),
                ),
                /*Text(
                L10n.of(context)!.bankAndAccount(walletInfo!.bankTail, walletInfo!.bankName),
                style: const TextStyle(fontSize: 16),
              ),*/
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isSumbitting ? null : ()async {
                      // TODO: 提现逻辑
                      if(!_formKey.currentState!.validate()){
                        if(_autoValidateMode != AutovalidateMode.onUserInteraction){
                          _autoValidateMode = AutovalidateMode.onUserInteraction;
                        }
                        return;
                      }
                      setState(() {
                        _isSumbitting = true;
                      });
                      context.loaderOverlay.show();
                      try{
                        final res = await Api().post(path: '/api/verify/withdraw', payload: {
                          'amount': double.parse(_amountController.text)
                        });
                        if(res?.success ?? false){
                          if(!context.mounted)return;
                          AppToast.success(L10n.of(context)!.withdrawSuccess);
                          await GetIt.instance.get<User>().fetchUserData(context);
                          if(!context.mounted)return;
                          Navigator.of(context).pop();
                        }
                      }catch(e){
                        GetIt.instance.get<Logger>().e(e.toString(), error: e);
                      }finally{
                        setState(() {
                          _isSumbitting = false;
                        });
                        if(context.mounted)context.loaderOverlay.hide();
                      }
                    },
                    child:  Text(L10n.of(context)!.confirmWithdraw),
                  ),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child:  FutureBuilder<Map<PageComponent, Translation>?>(
                    future: future,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const SizedBox(
                          height: 20,
                          child: Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      }

                      if (snapshot.hasError) {
                        return  Text(
                          L10n.of(context)!.failedDeal2,
                          style: TextStyle(color: Colors.red, fontSize: 12),
                        );
                      }

                      final content = snapshot.data;

                      List<String> items = [];
                      if(content != null){

                        final title = content[PageComponent.title]?.get(AppLocalization.getCurrentLocale(context)) ?? '';
                        final detailRaw = content[PageComponent.details]?.get(AppLocalization.getCurrentLocale(context)) ?? '';
                        try {
                          final decoded = jsonDecode(detailRaw);
                          items = List<String>.from(decoded['items'] ?? []);
                        } catch (e) {
                          debugPrint('解析失败: $e');
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /// 标题
                            Text(
                              title,
                              style:  TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColor.secondary,
                              ),
                            ),

                            const SizedBox(height: 6),

                            /// 列表
                            ...items.map(
                                  (e) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  e,
                                  style:  TextStyle(
                                    fontSize: 12,
                                    color: AppColor.paragraph,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      }else{
                        return SizedBox();
                      }

                    },
                  ),)
              ],
            ),
          ),
        ))
    );
  }

  Future<Map<PageComponent, Translation>?> fetchWithdrawDta()async{
    final res = await Api().post(path: '/api/settings/getMultiplePages', payload: {
      'remarks': ['WithDraw Info']
    });
    if(res?.success ?? false){
      final pageData = res!.data!['pages'][0];
      return {
        PageComponent.title: Translation.fromFieldName('page', pageData),
        PageComponent.details: Translation.fromFieldName('details', pageData),
      };
    }
    return null;
  }

  Future<void> _navigateToAccountPage()async{
    final User user = getIt.get<User>();
    bool isConfirmed = user.kyc == UserVerifyStatus.confirmed;
    bool withdrawPending = user.withdrawStatus == UserVerifyStatus.pending;
    //  银行信息界面
    if(!isConfirmed){
      twoBtnDialog(context: context, title:L10n.of(context)!.cannotVerifyBank, msg: L10n.of(context)!.cannotVerifyBankTip, submitText: L10n.of(context)!.gotoVerify, onSubmit: ()async{
        // 关闭弹窗
        Navigator.of(context).pop();
        await _navigateToIdentity(context);
        setState(() {

        });
      });
      return;
    }
    if(withdrawPending){
      context.loaderOverlay.show();
      try{
        final model  = await IdentityVerifyModel.getLasterModel();
        if(!mounted)return;
        context.loaderOverlay.hide();
        if(model == null)return;
        pushScreen(context, BankVerifyScreen(accountHolderName: model.idName,));
      }finally{

      }

    }else{
      context.loaderOverlay.show();
      try{
        final res = await Future.wait([
          BankVerifyModel.getModel(),
          IdentityVerifyModel.getLasterModel()
        ]);
        final bank = res[0] as BankVerifyModel?;
        final identity = res[1] as IdentityVerifyModel;

        if(!mounted)return;
        if(bank != null){
          pushScreen(context, BankVerifyScreen(initialModel: bank, accountHolderName: identity.idName,));
        }
      }catch(e,s){
        getIt.get<Logger>().d(e);
        getIt.get<Logger>().d(s);
      }finally{
        context.loaderOverlay.hide();
      }
    }
    setState(() {});
  }
  Future<void> _navigateToIdentity(BuildContext context)async{
    final User user = getIt.get<User>();
    bool isPending  = user.kyc == UserVerifyStatus.pending;
    if(isPending){
      await pushScreen(context, IdentityVerifyScreen());
    }else{
      // 审核中 或 已认证
      context.loaderOverlay.show();
      try{
        final model  = await IdentityVerifyModel.getLasterModel();
        if(!context.mounted)return;
        context.loaderOverlay.hide();
        if(model == null)return;
        await pushScreen(context, IdentityVerifyScreen(initialStatus: user.kyc, model: model,));
      }catch (e){
        if(!context.mounted)return;
        context.loaderOverlay.hide();
      }
    }
    setState(() {});
  }
  Future<void> _navigateToWithdrawHistory()async{
    await pushScreen(context, TransactionsHistoryScreen());
  }

  Widget _buildWithdrawButton(Widget? icon, String text, VoidCallback? onPressed){
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColor.paragraph,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        visualDensity: VisualDensity.compact,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if(icon != null)...[
            icon,
            const SizedBox(width: 3),
          ],
          Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.2,
            ),
          ),
          const SizedBox(width: 2),
          const Icon(
            Icons.arrow_forward_ios,
            size: 10,
          ),
        ],
      ),
    );
  }
}