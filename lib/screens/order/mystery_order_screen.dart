import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:keyboard_detection/keyboard_detection.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../config/definition.dart';
import '../../enums/page_component.dart';
import '../../enums/salary_type.dart';
import '../../exceptions/no_internet_exception.dart';
import '../../l10n/l10n.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import '../../styles/input_decorations.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/dialog.dart';
import '../../utils/misc.dart';
import '../../utils/toast.dart';
import '../../utils/validation.dart';
import '../user_profile/deal_record/payment_process_detail_screen.dart';
import '../user_profile/deal_record/post_deal_records_screen.dart';
import 'apis/mystery_api.dart';
import 'models/mystery_order_request.dart';
import 'widgets/titled_form_field.dart';

///  盲盒页面 TODO 从草稿页面到该页面

class MysteryOrderScreen extends StatefulWidget {
  const MysteryOrderScreen({super.key});

  @override
  State<MysteryOrderScreen> createState() => _MysteryOrderScreenState();
}

class _MysteryOrderScreenState extends State<MysteryOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _keyboardController = KeyboardDetectionController();
  final User user = GetIt.instance.get<User>();
  SalaryType _selectSalaryType = SalaryType.daily;

  /// 判断用户是否填写完毕
  bool get _canPost {
    return _formKey.currentState!.validate();
  }

  /// 判断用户是否有权限保存或发布任务
  Future<bool> _isActive(BuildContext context) async {
    await user.updateUserStatus();
    if (user.active) {
      return true;
    } else {
      if (!context.mounted) return false;
      genericDialog(
        context: context,
        title: L10n.of(context)!.cannotCreate,
        msg: L10n.of(context)!.inactiveUser,
      );
      return false;
    }
  }

  /// 保存到草稿
  Future<int?> _saveDraft(BuildContext context) async {
    final completer = Completer<int?>();
    try {
      final body = MysteryOrderRequest(
              title:  _titleController.text,
              price: double.tryParse(_amountController.text),
              salaryType: _selectSalaryType)
          .toJson()
        ..removeWhere((k, v) => v == null);
      await MysteryApi().draftDeal(body).then((id) {
        completer.complete(id);
      });
    } on InternetConnectionException catch (_) {
      if (context.mounted) {
        showNoInternetDialog(context: context);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('保存成功')));
        completer.complete(null);
      }
    } on TimeoutException catch (_) {
      if (context.mounted) AppToast.alert(L10n.of(context)!.timeout);
      completer.complete(null);
    }
    return completer.future;
  }

  /// 发布任务
  Future<int?> _postDeal(BuildContext context) async{
    final completer = Completer<int?>();
    try {
      final body = MysteryOrderRequest(
          title:  _titleController.text,
          price: double.tryParse(_amountController.text),
          salaryType: _selectSalaryType)
          .toJson()
        ..removeWhere((k, v) => v == null);
      await MysteryApi().postDeal(body).then((id) {
        completer.complete(id);
      });
    } on InternetConnectionException catch (_) {
      if (context.mounted) {
        showNoInternetDialog(context: context);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('发布成功')));
        completer.complete(null);
      }
    } on TimeoutException catch (_) {
      if (context.mounted) AppToast.alert(L10n.of(context)!.timeout);
      completer.complete(null);
    }
    return completer.future;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardDetection(
        controller: _keyboardController,
        child: GestureDetector(
          onTap: () {
            closeKeyboard();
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
                L10n.of(context)!.sellMystery,
                style: const TextStyle(fontSize: 18.0, color: Colors.white),
              ),
              centerTitle: true,
            ),
            body: ScrollConfiguration(
              behavior: DisableScrollGlow(),
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(vertical: 6.0, horizontal: 18.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TitledTextFormField(
                        title: Text(
                          L10n.of(context)!.title,
                          style: TextStyle(
                            fontSize: 15,
                            color: AppColor.title,
                          ),
                        ),
                        field: TextFormField(
                          maxLength: 30,
                          controller: _titleController,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          textInputAction: TextInputAction.done,
                          onChanged: (_) => setState(() {
                            // to update the counterText
                          }),
                          decoration: OlDealInputDecoration(
                            counterText: '${_titleController.text.length} / 30',
                            counterStyle: TextStyle(
                              color: AppColor.paragraph,
                            ),
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 10.0,
                              horizontal: 10.0,
                            ),
                          ),
                          validator: (String? value) {
                            if (value == null || value.trim().length < 5) {
                              return L10n.of(context)!.orderTitleAlert;
                            }
                            return null;
                          },
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                      ),

                      const SizedBox(height: 20),

                      // 薪资类型选择（分段按钮）
                      const Text(
                        '薪资类型 *',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<SalaryType>(
                        segments: const [
                          ButtonSegment<SalaryType>(
                            value: SalaryType.daily,
                            label: Text('日薪'),
                            icon: Icon(Icons.calendar_today_outlined),
                          ),
                          ButtonSegment<SalaryType>(
                            value: SalaryType.hourly,
                            label: Text('时薪'),
                            icon: Icon(Icons.access_time_outlined),
                          ),
                        ],
                        selected: <SalaryType>{_selectSalaryType},
                        onSelectionChanged: (Set<SalaryType> newSelection) {
                          setState(() {
                            _selectSalaryType = newSelection.first;
                          });
                        },
                      ),
                      const SizedBox(height: 20),

                      TitledTextFormField(
                        title: Text(
                          L10n.of(context)!.price,
                          style: TextStyle(
                            fontSize: 15,
                            color: AppColor.title,
                          ),
                        ),
                        field: TextFormField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'^\d+\.?\d{0,2}')),
                          ],
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          textInputAction: TextInputAction.done,
                          decoration: OlDealInputDecoration(
                            label: Text(L10n.of(context)!.hkd),
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 10.0,
                              horizontal: 10.0,
                            ),
                          ),
                          validator: (String? value) {
                            if (value == '' || value == null) {
                              return L10n.of(context)!.required;
                            }
                            if (!isNumeric(value)) {
                              return L10n.of(context)!.inputNumber;
                            }
                            if (double.tryParse(value) == null ||
                                double.tryParse(value)! < 1) {
                              return L10n.of(context)!.priceLimit;
                            }
                            return null;
                          },
                        ),
                        padding: const EdgeInsets.only(bottom: 6),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  const PaymentProcessDetailScreen(),
                            ),
                          );
                        },
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '*${Global.settings['payment_page'][PageComponent.title]?.get(AppLocalization.currentLocale!) ?? ''}',
                              style: TextStyle(
                                color: AppColor.paragraph,
                                fontSize: 12,
                              ),
                            ),
                            Icon(
                              Symbols.chevron_right,
                              color: AppColor.paragraph,
                              size: 15,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 5.0),
                            child: SizedBox(
                              width: MediaQuery.of(context).size.width * 0.3,
                              child: FloatingActionButton.extended(
                                onPressed: () async {
                                  closeKeyboard();
                                  // todo 草稿任务
                                  if (!_canPost) return;
                                  if(!await _isActive(context)) return;
                                  if(!context.mounted) return;
                                  context.loaderOverlay.show();
                                  await _saveDraft(context).then((dealId){
                                    if (!context.mounted) return;
                                    // TODO 保存草稿后跳转页面
                                    Navigator.of(context).pushReplacement(
                                      MaterialPageRoute(
                                        builder: (context) => const PostDealRecordsScreen(tabIndex: 0),
                                      ),
                                    );
                                    if (!context.mounted) return;
                                    context.loaderOverlay.hide();
                                  });
                                },
                                heroTag: null,
                                elevation: 0,
                                highlightElevation: 0,
                                backgroundColor: AppColor.secondary,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5)),
                                label: Text(
                                  L10n.of(context)!.draft,
                                  style: const TextStyle(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: FloatingActionButton.extended(
                              onPressed: () async {
                                closeKeyboard();
                                if (!_canPost) return;
                                // todo 发布任务
                                if (!_canPost) return;
                                if(!await _isActive(context)) return;
                                if(!context.mounted) return;
                                context.loaderOverlay.show();
                                await _postDeal(context).then((dealId){
                                  if (!context.mounted) return;
                                  // TODO 发布成功后跳转页面
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (context) => const PostDealRecordsScreen(tabIndex: 1),
                                    ),
                                  );
                                  if (!context.mounted) return;
                                  context.loaderOverlay.hide();
                                });
                              },
                              heroTag: null,
                              elevation: 0,
                              highlightElevation: 0,
                              backgroundColor: AppColor.primary,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5)),
                              label: Text(
                                L10n.of(context)!.publish,
                                style: const TextStyle(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 15,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ));
  }
}
