import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';

import '../../enums/applicant_type.dart';
import '../../enums/mystery_deal_status.dart';
import '../../enums/service_type.dart';
import '../../styles/color.dart';
import '../../l10n/l10n.dart';
import '../../models/mystery_deal.dart';
import '../../models/user.dart';
import '../../screens/order/apis/mystery_api.dart';
import '../../screens/order/apis/mystery_order_api.dart';
import '../../screens/user_profile/deal_record/do_mystery_screen.dart';
import '../../utils/common.dart';
import '../../utils/dialog.dart';
import '../../utils/misc.dart';
import '../../utils/toast.dart';


/// 盲盒提出申请页面
class ApplyMysteryScreen extends StatefulWidget {
  final MysteryDeal order;

  const ApplyMysteryScreen({super.key, required this.order});

  @override
  State<ApplyMysteryScreen> createState() => _ApplyMysteryScreenState();
}

class _ApplyMysteryScreenState extends State<ApplyMysteryScreen> {
  final _formKey = GlobalKey<FormState>();

  // 控制器
  final TextEditingController _timeController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _countController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _specialReqController = TextEditingController();

  // 状态变量
  late ServiceType _selectServiceType;

  final ApplicantType _applyType = ApplicantType.person; // 固定为个人
  bool _isSubmitting = false;
  final User _user = GetIt.instance.get<User>();

  @override
  void initState() {
    super.initState();
    // 初始化默认选中(无限制)
    _selectServiceType = ServiceType.noLimit;

    // 默认填入订单时薪（购买金额最低值）
    _amountController.text = widget.order.price.toString();
    // 默认填入1人
    _countController.text = '1';
    // 默认填入最低时长
    _timeController.text = widget.order.minServiceDuration.toString();
    _timeController.addListener(_onTimeChanged);
    _amountController.addListener(_onAmountChanged);
  }

  @override
  void dispose() {
    _timeController.dispose();
    _timeController.removeListener(_onTimeChanged);
    _amountController.dispose();
    _amountController.removeListener(_onAmountChanged);
    _countController.dispose();
    _contentController.dispose();
    _specialReqController.dispose();
    super.dispose();
  }

  void _onTimeChanged() {
    setState(() {});
  }

  void _onAmountChanged() {
    setState(() {});
  }

  double _calculateTotalAmount() {
    final duration = int.tryParse(_timeController.text) ?? 0;
    final purchaseAmount = double.tryParse(_amountController.text) ?? 0;
    return duration * purchaseAmount;
  }

  // 提交逻辑
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final newDeal = await MysteryApi.getDealById(id: widget.order.id);
    if(newDeal.statusId != MysteryDealStatus.post.id){
      if(!mounted)return;
      genericDialog(context: context, title: L10n.of(context)!.failedDeal2, msg: L10n.of(context)!.itemInactive, onDismissed: ()=>Navigator.of(context).pop());
    }
    final body = MysteryOrderApi.makeRequestForApply(
        widget.order.id,
        _user.id ?? 0,
        _calculateTotalAmount(),
        int.parse(_countController.text),
        _contentController.text,
        int.parse(_timeController.text),
        // 直接使用选中的 ID
        _selectServiceType.id,
        1,
        applicationRequire: _specialReqController.text);

    await MysteryOrderApi.apply(body).then((res){
      if(res){
        if (mounted) {
          ScaffoldMessenger.of(this.context).showSnackBar(
            SnackBar(content: Text(L10n.of(this.context)!.applySuccessTip)),
          );
          // 仅 pushReplacement 会留下底下的 ViewMysteryScreen（服务详情），返回会回到详情。
          // 先 pop 掉申请页，再 replace 详情页为「买服务」申请列表，返回不再回到详情。
          final navigator = Navigator.of(context);
          navigator.pop();
          navigator.pushReplacement(
            MaterialPageRoute(
              builder: (context) => const DoMysteryScreen(tabIndex: 0),
            ),
          );
        }
      }else{
        if(mounted) {
          AppToast.alert(L10n.of(this.context)!.applyFailedTip);
        }
      }
    });

    setState(() {
      _isSubmitting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // const int maxPeople = 10;
    return Scaffold(
      appBar: AppBar(
        title:  Text(L10n.of(context)!.purchaseItems),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          // 1. 顶部盲盒简要信息卡片
          _buildOrderInfoCard(),

          // 2. 表单区域
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle(L10n.of(context)!.baseInfo, bottomGap: 4),
                    _buildBasicInfoGrid(),
                    const SizedBox(height: 16),

                    // 申请类型 (个人/企业/公益) - 强制个人
                    /*const Text('申请类型', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildFixedTag(L10n.of(context)!.person, true),
                        const SizedBox(width: 12),
                        _buildFixedTag(L10n.of(context)!.enterPrise, false), // 禁用
                        const SizedBox(width: 12),
                        _buildFixedTag(L10n.of(context)!.welfare, false), // 禁用
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text(
                        "* 当前仅支持个人申请",
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ),
                    const SizedBox(height: 24),*/

                    _buildSectionTitle(L10n.of(context)!.executionContent),

                    // 申请内容 (必填)
                    TextFormField(
                      controller: _contentController,
                      maxLines: 4,
                      maxLength: 500,
                      decoration:  InputDecoration(

                        alignLabelWithHint: true,
                        hintText: L10n.of(context)!.executionContentTip,
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return L10n.of(context)!.applyContentTip;
                        if (value.length < 10) return L10n.of(context)!.minApplyTip(10);
                        if(value.length > 500) return L10n.of(context)!.maxApplyTip(500);
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // 特殊要求 (选填)
                    TextFormField(
                      controller: _specialReqController,
                      maxLines: 2,
                      maxLength: 100,
                      decoration:  InputDecoration(
                        labelText:  L10n.of(context)!.requireTip,
                        alignLabelWithHint: true,
                        hintText: L10n.of(context)!.requireHint,
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value!=null && value.length > 100) return L10n.of(context)!.maxRequireTip(100);
                        return null;
                      },
                    ),

                    const SizedBox(height: 50), // 底部留白
                  ],
                ),
              ),
            ),
          ),

          // 3. 底部提示 + 提交
          SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.order.isMystery) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        L10n.of(context)!.mysteryApplyPrivacyBanner,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: Colors.blue.shade900,
                        ),
                      ),
                    ),
                  ],
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : Text(
                        widget.order.isMystery
                            ? L10n.of(context)!.submitMysteryTask
                            : L10n.of(context)!.submitApplication,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- 组件封装 ---

  Widget _buildOrderInfoCard() {
    bool hasImage = widget.order.imageUrls.isNotEmpty || widget.order.thumbUrls.isNotEmpty;
    String? imageUrl;
    if (hasImage) {
      if (widget.order.thumbUrls.isNotEmpty) {
        imageUrl = widget.order.thumbUrls.first.toString();
      } else {
        imageUrl = widget.order.imageUrls.first.toString();
      }
    }

    return Container(
      width: double.infinity,
      color: Colors.grey.shade50,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // 小图：如果有图则显示
          if (hasImage && imageUrl != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                httpHeaders: getImageHeaders(),
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(color: Colors.grey[200]),
                errorWidget: (context, url, error) => const SizedBox(),
              ),
            ),
            const SizedBox(width: 12),
          ],

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.order.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.order.isMystery ? '${L10n.of(this.context)!.minPrice}: ${formatPrice2(price: widget.order.price)}':
                  '${L10n.of(this.context)!.itemHourlyWage}: ${formatPrice2(price: widget.order.price)}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  // --- 基本信息（标签在上、固定高度边框框）---

  static const double _infoBoxHeight = 40;
  static const TextStyle _infoLabelStyle =
  TextStyle(fontSize: 11, color: Colors.black87);
  static const TextStyle _infoInputStyle =
  TextStyle(fontSize: 12, color: Colors.black87);
  static const InputDecoration _infoInputDecoration = InputDecoration(
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    errorBorder: InputBorder.none,
    focusedErrorBorder: InputBorder.none,
    isDense: true,
    isCollapsed: true,
    contentPadding: EdgeInsets.zero,
    errorStyle: TextStyle(fontSize: 0, height: 0),
  );

  Widget _buildBasicInfoGrid() {
    if (widget.order.isMystery) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _buildAmountBox()),
          const SizedBox(width: 12),
          Expanded(child: _buildExecutionFormBox()),
        ],
      );
    }
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildParticipantsBox()),
            const SizedBox(width: 12),
            Expanded(child: _buildExecutionFormBox()),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildDurationBox()),
            const SizedBox(width: 12),
            Expanded(child: _buildAmountBox()),
          ],
        ),
        const SizedBox(height: 8),
        _buildTotalAmountLine(),
      ],
    );
  }

  Widget _infoField({
    required String label,
    required Widget child,
    String? helperText,
    String? errorText,
  }) {
    final hasError = errorText != null && errorText.isNotEmpty;
    final errorColor = Theme.of(context).colorScheme.error;
    final borderColor = hasError ? errorColor : AppColor.paragraph;
    final labelColor = hasError ? errorColor : AppColor.paragraph;
    final pageBackgroundColor = Theme.of(context).scaffoldBackgroundColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Container(
                height: _infoBoxHeight,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: borderColor),
                ),
                alignment: Alignment.centerLeft,
                child: child,
              ),
            ),
            Positioned(
              left: 8,
              top: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                color: pageBackgroundColor,
                child: Text(
                  label,
                  style: _infoLabelStyle.copyWith(color: labelColor),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 22,
          child: Align(
            alignment: Alignment.topLeft,
            child: Text(
              hasError
                  ? errorText!
                  : (helperText ?? ''),
              style: TextStyle(
                fontSize: 11,
                height: 1.3,
                color: hasError ? errorColor : AppColor.paragraph,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildParticipantsBox() {
    return FormField<String>(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (_) {
        final value = _countController.text;
        if (value.isEmpty) return L10n.of(context)!.peopleTip;
        final int? val = int.tryParse(value);
        if (val == null) return L10n.of(context)!.formatError;
        if (val < 1) return L10n.of(context)!.minParticipantsTip(1);
        if (widget.order.maxParticipants != null &&
            val > widget.order.maxParticipants!) {
          return L10n.of(context)!
              .maxParticipantsTip(widget.order.maxParticipants!);
        }
        return null;
      },
      builder: (state) {
        return _infoField(
          label: L10n.of(context)!.participants,
          helperText: widget.order.maxParticipants != null
              ? L10n.of(context)!
              .limitParticipantsHelper(widget.order.maxParticipants!)
              : null,
          errorText: state.errorText,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _countController,
                  style: _infoInputStyle,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: _infoInputDecoration,
                  onChanged: (value) {
                    state.didChange(value);
                    state.validate();
                  },
                ),
              ),
              Text(L10n.of(context)!.person, style: _infoInputStyle),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDurationBox() {
    return FormField<String>(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (_) {
        final value = _timeController.text;
        if (value.isEmpty) return L10n.of(context)!.durationTip;
        final int? val = int.tryParse(value);
        if (val == null) return L10n.of(context)!.formatError;
        if (val < widget.order.minServiceDuration) {
          return L10n.of(context)!
              .minDurationTip(widget.order.minServiceDuration);
        }
        return null;
      },
      builder: (state) {
        return _infoField(
          label: L10n.of(context)!.serviceDuration,
          helperText: L10n.of(context)!
              .limitDurationHelper(widget.order.minServiceDuration),
          errorText: state.errorText,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _timeController,
                  style: _infoInputStyle,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: _infoInputDecoration,
                  onChanged: (value) {
                    state.didChange(value);
                    state.validate();
                    setState(() {});
                  },
                ),
              ),
              Text(L10n.of(context)!.hour, style: _infoInputStyle),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAmountBox() {
    final minAmount = widget.order.price;
    final currency = dotenv.env['CURRENCY_SYMBOL'] ?? '\$';

    return FormField<String>(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (_) {
        final value = _amountController.text;
        if (value.isEmpty) return L10n.of(context)!.amountTip;
        final double? val = double.tryParse(value);
        if (val == null) return L10n.of(context)!.formatError;
        if (val < minAmount) {
          return L10n.of(context)!
              .amountCantLess(formatPrice2(price: minAmount));
        }
        return null;
      },
      builder: (state) {
        final label = widget.order.isMystery
            ? L10n.of(context)!.purchaseAmount
            : '${L10n.of(context)!.hourlyWage} ($currency)';
        return _infoField(
          label: label,
          helperText: widget.order.isMystery
              ? null
              : L10n.of(context)!.cantLess(formatPrice2(price: minAmount)),
          errorText: state.errorText,
          child: Row(
            children: [
              Text('$currency ', style: _infoInputStyle),
              Expanded(
                child: TextField(
                  controller: _amountController,
                  style: _infoInputStyle,
                  keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: _infoInputDecoration,
                  onChanged: (value) {
                    state.didChange(value);
                    state.validate();
                    setState(() {});
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTotalAmountLine() {
    final totalAmount = _calculateTotalAmount();

    return Align(
      alignment: Alignment.centerRight,
      child: Text.rich(
        TextSpan(
          style: _infoLabelStyle.copyWith(color: AppColor.paragraph),
          children: [
            TextSpan(text: '${L10n.of(context)!.purchaseAmount}：'),
            TextSpan(
              text: formatPrice2(price: totalAmount),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColor.error,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExecutionFormBox() {
    return _infoField(
      label: L10n.of(context)!.executionForm,
      child: DropdownButtonHideUnderline(
        child: DropdownButton<ServiceType>(
          isExpanded: true,
          isDense: true,
          value: _selectServiceType,
          style: _infoInputStyle,
          dropdownColor: Colors.white,
          icon: Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
          padding: EdgeInsets.zero,
          items: ServiceType.values.map((type) {
            return DropdownMenuItem<ServiceType>(
              value: type,
              child: Text(
                type.getLocalizedLabel(context),
                style: _infoInputStyle,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (ServiceType? newValue) {
            if (newValue != null) {
              setState(() => _selectServiceType = newValue);
            }
          },
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, {double bottomGap = 8}) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomGap),
      child: Row(
        children: [
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // 构建固定标签 (申请类型 - 只有个人可选)
  Widget _buildFixedTag(String label, bool isEnabled) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: isEnabled ? Colors.black : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: isEnabled ? Colors.black : Colors.grey.shade300),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isEnabled ? Colors.white : Colors.grey.shade400,
          fontSize: 14,
        ),
      ),
    );
  }
}