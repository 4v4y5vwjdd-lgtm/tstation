
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../../config/definition.dart';
import '../../../enums/page_component.dart';
import '../../../l10n/l10n.dart';
import '../../../models/translation.dart';
import '../../../models/user.dart';
import '../../../models/wallet_info.dart';
import '../../../services/api.dart';
import '../../../styles/color.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';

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
    final res = await Api().get(path: 'api/user-verify/wallet');
    if(res?.success ?? false){
      setState(() {
        walletInfo = WalletInfo.formJson(res!.data!['wallet']);
      });
    }
  }

  void calculateSettlementAmount(String value) {
    if (walletInfo == null) return;
    double amount = double.tryParse(value) ?? 0;
    double platformFee = (amount-walletInfo!.withdrawFee) * 0.06;
    double result = amount - walletInfo!.withdrawFee - platformFee;
    setState(() {
      settlementAmount = result < 0 ? 0 : result;
    });
  }
  double calculatePlatformFee(String value) {
    if (walletInfo == null) return 0;
    double amount = double.tryParse(value) ?? 0;
    double res =  (amount-walletInfo!.withdrawFee) * 0.06;
    return res < 0 ? 0 : res;

  }

  @override
  Widget build(BuildContext context) {
    if (walletInfo == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final inputAmount = calculatePlatformFee(_amountController.text);

    return Scaffold(
      appBar: AppBar(
        title:  Text(L10n.of(context)!.buildWithdraw),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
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
                    double platformFee = (amount-walletInfo!.withdrawFee) * 0.06;
                    double result = amount - walletInfo!.withdrawFee - platformFee;
                    if(result < 10){
                      return L10n.of(context)!.minBalanceTip(10);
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(L10n.of(context)!.platformFee),
                        Text(
                            formatPrice2(price: inputAmount))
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
              Text(
                L10n.of(context)!.bankAndAccount(walletInfo!.bankTail, walletInfo!.bankName),
                style: const TextStyle(fontSize: 16),
              ),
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
                      final res = await Api().post(path: '/api/user-verify/withdraw', payload: {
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
}