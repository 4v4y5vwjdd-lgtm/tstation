import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:keyboard_detection/keyboard_detection.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../enums/salary_type.dart';
import '../../exceptions/no_internet_exception.dart';
import '../../l10n/l10n.dart';
import '../../models/mystery_deal.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import '../../utils/dialog.dart';
import '../../utils/misc.dart';
import '../../utils/toast.dart';
import '../user_profile/deal_record/post_mystery_screen.dart';
import 'apis/mystery_api.dart';
import 'models/mystery_order_request.dart';

///  发布卖盲盒页面
final _logger = GetIt.instance.get<Logger>();
class MysteryOrderScreen extends StatefulWidget {
  final MysteryDeal? order;

  const MysteryOrderScreen({super.key, this.order});

  @override
  State<MysteryOrderScreen> createState() => _MysteryOrderScreenState();
}

class _MysteryOrderScreenState extends State<MysteryOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _minServiceController = TextEditingController();
  final _limitController = TextEditingController();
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
              title: _titleController.text,
              price: double.tryParse(_priceController.text),
              salaryType: _selectSalaryType,
              maxParticipants: int.tryParse(_limitController.text) ?? 1,
              minServiceDuration: int.tryParse(_minServiceController.text) ?? 1)
          .toJson()
        ..removeWhere((k, v) => v == null);
      if (widget.order == null) {
        await MysteryApi.draftDeal(body).then((id) {
          completer.complete(id);
        });
      } else {
        // TODO 修改任务
        if (widget.order!.applicantsId != null &&
            widget.order!.applicantsId!.isNotEmpty) {
          context.loaderOverlay.hide();
          genericDialog(
              context: context,
              title: L10n.of(context)!.cantEdit,
              msg: L10n.of(context)!.checkNow,
              onDismissed: () async {
                // TODO 弹窗关闭
              });
           completer.complete(null);
        }
        await MysteryApi()
            .updateDeals(id: widget.order!.id, requestBody: body)
            .then((id) {
          completer.complete(id);
        });
      }
    } catch (e) {
      if (e is InternetConnectionException) {
        if (context.mounted) {
          showNoInternetDialog(context: context);
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Save Success')));
          completer.complete(null);
        }
      }
      if (e is TimeoutException) {
        if (context.mounted) AppToast.alert(L10n.of(context)!.timeout);
        completer.complete(null);
      }else {
        // 其他错误
        if (context.mounted) {
          AppToast.alert('Unknow Error');
          _logger.e(e.toString());
        }
        completer.complete(null);
      }
    }
    return completer.future;
  }

  /// 发布任务
  Future<int?> _postDeal(BuildContext context) async {
    final completer = Completer<int?>();
    try {
      final body = MysteryOrderRequest(
          title: _titleController.text,
          price: double.tryParse(_priceController.text),
          salaryType: _selectSalaryType,
          maxParticipants: int.tryParse(_limitController.text) ?? 1,
          minServiceDuration: int.tryParse(_minServiceController.text) ?? 1)
          .toJson()
        ..removeWhere((k, v) => v == null);
      await MysteryApi.postDeal(body).then((id) {
        completer.complete(id);
      });
    } on InternetConnectionException catch (_) {
      if (context.mounted) {
        showNoInternetDialog(context: context);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Post Success')));
        completer.complete(null);
      }
    } on TimeoutException catch (_) {
      if (context.mounted) AppToast.alert(L10n.of(context)!.timeout);
      completer.complete(null);
    }
    return completer.future;
  }

  @override
  void initState() {
    if (widget.order != null) {
      _titleController.text = widget.order!.title;
      _priceController.text = widget.order!.price.toString();
      _selectSalaryType = widget.order!.salaryType;
    }
    super.initState();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _minServiceController.dispose();
    _limitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardDetection(controller: _keyboardController,
        child: GestureDetector(
          onTap: (){closeKeyboard();},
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
                widget.order != null ? L10n.of(context)!.editDeal
                    : L10n.of(context)!.sellMystery,
                style: const TextStyle(fontSize: 18.0, color: Colors.white),
              ),
              centerTitle: true,
            ),
            body: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. 产品名称
                            _buildLabel("产品名称"),
                            TextFormField(
                              controller: _titleController,
                              maxLength: 50, // 限制50字符
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                hintText: "请输入产品标题 (1-50字)",
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) return "产品名称不能为空";
                                if (value.length > 50) return "名称不能超过50个字符";
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // 2. 金额
                            _buildLabel("金额"),
                            TextFormField(
                              controller: _priceController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              textInputAction: TextInputAction.next,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')), // 限制小数
                              ],
                              decoration: InputDecoration(
                                hintText: "0.00",
                                prefixText: "¥ ",
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) return "请输入金额";
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // 3. 参与人数限制
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _buildLabel("参与人数"),
                                      TextFormField(
                                        controller: _limitController,
                                        keyboardType: TextInputType.number,
                                        textInputAction: TextInputAction.next,
                                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                        decoration: InputDecoration(
                                          hintText: "如: 1",
                                          suffixText: "人",
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                        ),
                                        validator: (value) => value!.isEmpty ? "必填" : null,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // 4. 最低服务时长 (选填)
                            Row(
                              children: [
                                _buildLabel("最低服务时长"),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                      color: Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(4)
                                  ),
                                  child: const Text("选填", style: TextStyle(fontSize: 10, color: Colors.grey)),
                                )
                              ],
                            ),
                            TextFormField(
                              controller: _minServiceController,
                              textInputAction: TextInputAction.done,
                              decoration: InputDecoration(
                                hintText: "请输入最低服务时长",
                                helperText: "如果不填，则默认无限制",
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // 底部按钮区域
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            offset: const Offset(0, -2),
                            blurRadius: 10,
                          )
                        ]
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          // 保存草稿
                          child: FloatingActionButton.extended(
                            onPressed: () async {
                              if (!_canPost) return;
                              if (!await _isActive(context)) return;
                              if (!context.mounted) return;
                              context.loaderOverlay.show();
                              try{
                                await _saveDraft(context).then((dealId) async {
                                  if (!context.mounted) return;
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                      const PostMysteryScreen(tabIndex: 0),
                                    ),
                                  );
                                  if (!context.mounted) return;
                                  context.loaderOverlay.hide();
                                });
                              }finally{
                                if(context.mounted) context.loaderOverlay.hide();
                              }
                            }
                            ,
                            heroTag: null,
                            elevation: 0,
                            highlightElevation: 0,
                            backgroundColor:  AppColor.secondary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                            label: Text(
                              L10n.of(context)!.draft,
                              style: const TextStyle(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          // 确定发布
                          child: FloatingActionButton.extended(
                            onPressed:() async{
                              closeKeyboard();
                              //  发布任务
                              if (!_canPost) return;
                              if (!await _isActive(context)) return;
                              if (!context.mounted) return;
                              context.loaderOverlay.show();
                              try{
                                await _postDeal(context).then((dealId) {
                                  if (!context.mounted) return;
                                  //  发布成功后跳转页面
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                      const PostMysteryScreen(tabIndex: 1),
                                    ),
                                  );
                                  if (!context.mounted) return;
                                  context.loaderOverlay.hide();
                                });
                              }finally{
                                if(context.mounted) context.loaderOverlay.hide();
                              }
                            },
                            heroTag: null,
                            elevation: 0,
                            highlightElevation: 0,
                            backgroundColor:AppColor.primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                            label: Text(
                              L10n.of(context)!.publish,
                              style: const TextStyle(
                                color:  Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        )
    );
  }

  // 辅助方法：构建标签
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }
}
