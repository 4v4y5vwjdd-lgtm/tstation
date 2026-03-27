import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:keyboard_detection/keyboard_detection.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../enums/user_verify_status.dart';
import '../../../l10n/l10n.dart';
import '../../../models/identity_verify_model.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../utils/common.dart';
import '../../authentication/authentication_screen.dart';
import '../../order/widgets/form_fields/photo_form_field.dart';
import '../../order/widgets/titled_form_field.dart';

/// 身份验证页面
/// 状态流程：
///   draft / rejected / approved  → 可编辑表单
///   pendingConfirm               → 只读预览 + 确认/返回修改 按钮
///   pendingReview                → 只读预览（管理员审核中，无法修改）
class IdentityVerifyScreen extends StatefulWidget {
  final UserVerifyStatus initialStatus;
  final IdentityVerifyModel? model;

  const IdentityVerifyScreen({
    super.key,
    this.initialStatus = UserVerifyStatus.pending,
    this.model
  });

  @override
  State<IdentityVerifyScreen> createState() => _IdentityVerifyScreenState();
}

class _IdentityVerifyScreenState extends State<IdentityVerifyScreen> {
  final _keyboardController = KeyboardDetectionController();
  final _formKey = GlobalKey<FormState>();
  final _idNameCtrl = TextEditingController();
  final _idNumberCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  // 新增字段
  DateTime? _dateOfBirth;
  bool _isMale = true; // 默认男
  List<File>?  _selfieImage; // 个人近照

  List<File>? _idFrontImage;
  bool _isImageLoading = false;
  AutovalidateMode _autoValidateMode = AutovalidateMode.disabled;

  late UserVerifyStatus _status;

  // pendingConfirm 快照
  String? _confirmedName;
  String? _confirmedIdNumber;
  String? _confirmedEmail;
  DateTime? _confirmedDob;
  bool? _confirmedIsMale;
  File? _confirmedSelfie;
  List<File>? _confirmedImages;

  // 在 _IdentityVerifyScreenState 类中添加以下逻辑

// 统一获取当前显示的姓名
  String get _currentName => _status == UserVerifyStatus.pendingConfirm
      ? (_confirmedName ?? '')
      : (_idNameCtrl.text.isNotEmpty ? _idNameCtrl.text : (widget.model?.idName ?? ''));

// 统一获取出生日期 (解决 Null Check 报错的关键)
  DateTime? get _currentDob => _status == UserVerifyStatus.pendingConfirm
      ? _confirmedDob
      : (_dateOfBirth ?? widget.model?.dateOfBirth);

// 统一获取性别
  bool get _currentIsMale => _status == UserVerifyStatus.pendingConfirm
      ? (_confirmedIsMale ?? true)
      : (_isMale);

// 统一获取邮箱
  String get _currentEmail => _status == UserVerifyStatus.pendingConfirm
      ? (_confirmedEmail ?? '')
      : (_emailCtrl.text.isNotEmpty ? _emailCtrl.text : (widget.model?.email ?? ''));

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
    _idNameCtrl.text = widget.model?.idName ?? '';
    _idNumberCtrl.text = widget.model?.idNumber ?? '';
    _emailCtrl.text = widget.model?.email ?? '';

    if (widget.model?.dateOfBirth != null) {
      _dateOfBirth = widget.model!.dateOfBirth;
    }
  }

  @override
  void dispose() {
    _idNameCtrl.dispose();
    _idNumberCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  // ─── 日期选择 ────────────────────────────────────────────────

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.model?.dateOfBirth ?? DateTime(now.year - 18),
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year - 10, now.month, now.day),
      helpText: '选择出生日期',
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(primary: AppColor.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dateOfBirth = picked);
  }


  // ─── 状态流转 ────────────────────────────────────────────────

  void _onSubmitDraft() {
    setState(() => _autoValidateMode = AutovalidateMode.onUserInteraction);
    if (!_formKey.currentState!.validate() || _isImageLoading) return;
    if (_idFrontImage == null || _idFrontImage!.isEmpty) return;
    if (_dateOfBirth == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('请选择出生日期')));
      return;
    }
    if (_selfieImage == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('请上传个人近照')));
      return;
    }

    setState(() {
      _confirmedName = _idNameCtrl.text.trim();
      _confirmedIdNumber = _idNumberCtrl.text.trim();
      _confirmedEmail = _emailCtrl.text.trim();
      _confirmedDob = _dateOfBirth;
      _confirmedIsMale = _isMale;
      _confirmedSelfie = _selfieImage?.first;
      _confirmedImages = List.from(_idFrontImage!);
      _status = UserVerifyStatus.pendingConfirm;
    });
  }

  void _onBackToEdit() => setState(() => _status = UserVerifyStatus.pending);

  Future<void> _onConfirmSubmit() async {
    // TODO: 调用 API 提交
    final model = IdentityVerifyModel(
        idName: _idNameCtrl.text,
        idNumber: _idNumberCtrl.text,
        dateOfBirth: _dateOfBirth!,
        isMale: _isMale,
        email: _emailCtrl.text,
        idFrontFile: _idFrontImage!.first,
        selfieFile: _selfieImage!.first
    );
    context.loaderOverlay.show();
    try{
      final res = await model.identityVerify();
      if(res){
        var user = getIt.get<User>();
        user.kyc = UserVerifyStatus.verify;
        setState(() => _status = UserVerifyStatus.verify);
      }
    }finally{
      if(mounted)context.loaderOverlay.hide();
    }


  }

  void _onResubmit() => setState(() {
    _status = UserVerifyStatus.pending;
    _autoValidateMode = AutovalidateMode.disabled;
  });

  // ─── Build ────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          L10n.of(context)!.settingReceive,
          style: const TextStyle(fontSize: 18, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          children: [
            _buildStatusBanner(),
            const SizedBox(height: 12),
            _buildCard(),
          ],
        ),
      ),
    );
  }

  // ─── 状态横幅 ─────────────────────────────────────────────────

  Widget _buildStatusBanner() {
    Color bg;
    IconData icon;
    String text;
    switch (_status) {
      case UserVerifyStatus.pending:
        bg = Colors.blue.shade50;
        icon = Icons.edit_outlined;
        text = '请填写您的身份信息';
        break;
      case UserVerifyStatus.pendingConfirm:
        bg = Colors.orange.shade50;
        icon = Icons.preview_outlined;
        text = '请核对以下信息，确认无误后提交';
        break;
      case UserVerifyStatus.verify:
        bg = Colors.blue.shade50;
        icon = Icons.hourglass_empty_rounded;
        text = '身份信息已提交，等待管理员审核';
        break;
      case UserVerifyStatus.confirmed:
        bg = Colors.green.shade50;
        icon = Icons.check_circle_outline;
        text = '身份验证已通过';
        break;
      case UserVerifyStatus.rejected:
        bg = Colors.red.shade50;
        icon = Icons.cancel_outlined;
        text = widget.model?.rejectedReason != null
            ? '审核未通过：${widget.model?.rejectedReason}'
            : '审核未通过，请重新填写';
        break;
        default:
          bg = Colors.red.shade50;
          icon = Icons.cancel_outlined;
          text = widget.model?.rejectedReason != null
              ? '审核未通过：${widget.model?.rejectedReason}'
              : '审核未通过，请重新填写';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration:
      BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.black54),
          const SizedBox(width: 8),
          Expanded(
              child: Text(text,
                  style: const TextStyle(fontSize: 13, color: Colors.black87))),
        ],
      ),
    );
  }

  // ─── 主卡片 ───────────────────────────────────────────────────

  Widget _buildCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 2))
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: switch (_status) {
        UserVerifyStatus.pending ||
        UserVerifyStatus.rejected ||
        UserVerifyStatus.confirmed =>
            _buildEditableForm(),
        UserVerifyStatus.pendingConfirm => _buildConfirmView(),
        UserVerifyStatus.verify => _buildReadOnlyView(),
      UserVerifyStatus.unknown => Container(),
      },
    );
  }

  // ─── 可编辑表单 ──────────────────────────────────────────────

  Widget _buildEditableForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 姓名
          _buildTextField(
            controller: _idNameCtrl,
            label: L10n.of(context)!.idFullNameTip,
            hint: L10n.of(context)!.idFullNameHint,
            validator: (v) =>
            v!.trim().length < 2 ? L10n.of(context)!.minCharacters(2) : null,
            maxLength: 25,
          ),

          // 证件号
          _buildTextField(
            controller: _idNumberCtrl,
            label: L10n.of(context)!.idNumberTip,
            hint: L10n.of(context)!.idNumberHint,
            validator: (v) {
              if (!RegExp(r'^([A-Z]{1,2}[0-9]{6}[0-9A]|[0-9]{8})$')
                  .hasMatch(v!)) {
                return L10n.of(context)!.idNumberValid;
              }
              return null;
            },
            onChanged: (v) => _idNumberCtrl.value = _idNumberCtrl.value.copyWith(
              text: v.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), ''),
              selection: TextSelection.collapsed(
                  offset:
                  v.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '').length),
            ),
            maxLength: 9,
          ),

          // 出生日期
          _buildFieldLabel('出生日期'),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: _pickDateOfBirth,
            child: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(10),
                color: Colors.white,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _dateOfBirth != null
                          ? '${_dateOfBirth!.year}年${_dateOfBirth!.month.toString().padLeft(2, '0')}月${_dateOfBirth!.day.toString().padLeft(2, '0')}日'
                          : '请选择出生日期',
                      style: TextStyle(
                          fontSize: 15,
                          color: _dateOfBirth != null
                              ? Colors.black87
                              : Colors.grey),
                    ),
                  ),
                  Icon(Icons.calendar_today_outlined,
                      size: 18, color: Colors.grey.shade500),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 性别
          _buildFieldLabel('性别'),
          const SizedBox(height: 8),
          _buildGenderToggle(),
          const SizedBox(height: 16),

          // 身份证正面照
          TitledTextFormField(
            spacing: 0,
            title: Text(
              L10n.of(context)!.idFrontImage,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            field: PhotoFormField(
              keyboardController: _keyboardController,
              thumbnails: null,
              initialValues: widget.model != null ?{
                'imageUrls': [widget.model?.idFrontUrl],
                'imageNames': [widget.model?.idFrontFileName],
              } : null,
              boxWidth: 120,
              boxHeight: 120,
              capacity: 1,
              autoValidateMode: _autoValidateMode,
              validator: (images) {
                if (images == null || images.isEmpty) {
                  return L10n.of(context)!.idFrontImageValid;
                }
                return null;
              },
              onChanged: (images) => _idFrontImage = images,
              onLoaded: (isLoading) =>
                  setState(() => _isImageLoading = isLoading),
            ),
            padding: EdgeInsets.zero,
          ),
          const Padding(
            padding: EdgeInsets.only(left: 8, top: 4),
            child: Text(
              '请上传清晰的身份证正面照片',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ),
          const SizedBox(height: 20),

          // 个人近照
          TitledTextFormField(
            spacing: 0,
            title: Text(
              L10n.of(context)!.idFrontImage,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            field: PhotoFormField(
              keyboardController: _keyboardController,
              thumbnails: null,
              initialValues: widget.model != null ?{
                'imageUrls':[ widget.model?.selfieUrl],
                'imageNames':[ widget.model?.selfieFileName],
              } : null,
              boxWidth: 120,
              boxHeight: 120,
              capacity: 1,
              autoValidateMode: _autoValidateMode,
              validator: (images) {
                if (images == null || images.isEmpty) {
                  return L10n.of(context)!.idFrontImageValid;
                }
                return null;
              },
              onChanged: (images) => _selfieImage = images,
              onLoaded: (isLoading) =>
                  setState(() => _isImageLoading = isLoading),
            ),
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: 8),
          // 近照说明提示
          _buildSelfieNotice(),
          const SizedBox(height: 16),

          // 邮箱
          _buildTextField(
            controller: _emailCtrl,
            label: L10n.of(context)!.emailTip,
            hint: L10n.of(context)!.emailHint,
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return L10n.of(context)!.emailHint;
              }
              if (!RegExp(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
                  .hasMatch(v.trim())) {
                return L10n.of(context)!.emailValid;
              }
              return null;
            },
            maxLength: 100,
          ),

          const SizedBox(height: 8),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _onSubmitDraft,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.secondary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(
                _status == UserVerifyStatus.confirmed
                    ? '重新提交'
                    : L10n.of(context)!.submitData,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── 性别 On/Off 切换 ────────────────────────────────────────

  Widget _buildGenderToggle() {
    return Row(
      children: [
        _buildGenderButton(label: '男', selected: _isMale, onTap: () => setState(() => _isMale = true)),
        const SizedBox(width: 12),
        _buildGenderButton(label: '女', selected: !_isMale, onTap: () => setState(() => _isMale = false)),
      ],
    );
  }

  Widget _buildGenderButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColor.primary : Colors.white,
          border: Border.all(
            color: selected ? AppColor.primary : Colors.grey.shade300,
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: selected ? Colors.white : Colors.grey.shade600,
          ),
        ),
      ),
    );
  }
  // ─── 近照说明提示 ────────────────────────────────────────────

  Widget _buildSelfieNotice() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        border: Border.all(color: Colors.amber.shade200),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: Colors.amber.shade800),
              const SizedBox(width: 6),
              Text(
                '个人近照用途说明',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber.shade900),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildNoticeItem(
            icon: Icons.visibility_off_outlined,
            text: '照片仅用于需线下见面的交易，约见面时供双方核对身份，不会公开。',
          ),
          const SizedBox(height: 6),
          _buildNoticeItem(
            icon: Icons.shield_outlined,
            text: '保障双方安全：如见面交易、上门服务等，若容貌不符请提高警觉或终止交易。',
          ),
        ],
      ),
    );
  }

  Widget _buildNoticeItem({required IconData icon, required String text}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 14, color: Colors.amber.shade700),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 12, color: Colors.amber.shade900, height: 1.5),
          ),
        ),
      ],
    );
  }

  // ─── 确认预览（pendingConfirm）──────────────────────────────

  Widget _buildConfirmView() {
    final dobText = _confirmedDob != null
        ? '${_confirmedDob!.year}年${_confirmedDob!.month.toString().padLeft(2, '0')}月${_confirmedDob!.day.toString().padLeft(2, '0')}日'
        : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildReadOnlyRow('姓名', _confirmedName ?? ''),
        _buildReadOnlyRow('证件号码', _confirmedIdNumber ?? ''),
        _buildReadOnlyRow('出生日期', dobText),
        _buildReadOnlyRow('性别', (_confirmedIsMale ?? true) ? '男' : '女'),
        _buildReadOnlyRow('电子邮件', _confirmedEmail ?? ''),

        // 身份证正面
        if (_confirmedImages != null && _confirmedImages!.isNotEmpty) ...[
          const Text('身份证正面',
              style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(_confirmedImages!.first,
                width: 140, height: 100, fit: BoxFit.cover),
          ),
          const Divider(height: 24),
        ],

        // 个人近照
        if (_confirmedSelfie != null) ...[
          const Text('个人近照',
              style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(_confirmedSelfie!,
                width: 100, height: 120, fit: BoxFit.cover),
          ),
          const Divider(height: 24),
        ],

        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _onBackToEdit,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: BorderSide(color: AppColor.primary),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: Text('返回修改',
                    style: TextStyle(fontSize: 15, color: AppColor.primary)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _onConfirmSubmit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.secondary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('确认提交', style: TextStyle(fontSize: 15)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ─── 只读视图（pendingReview）──────────────────────────────

  Widget _buildReadOnlyView() {
    // 使用安全获取的日期
    final dob = _currentDob;
    final dobText = dob != null
        ? '${dob.year}年${dob.month.toString().padLeft(2, '0')}月${dob.day.toString().padLeft(2, '0')}日'
        : '-';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildReadOnlyRow('姓名', _currentName),
        _buildReadOnlyRow('证件号码', _idNumberCtrl.text.isNotEmpty ? _idNumberCtrl.text : (widget.model?.idNumber ?? '')),
        _buildReadOnlyRow('出生日期', dobText),
        _buildReadOnlyRow('性别', _currentIsMale ? '男' : '女'),
        _buildReadOnlyRow('电子邮件', _currentEmail),

        // 身份证正面：区分本地文件和网络URL
        _buildPhotoPreview(
          label: '身份证正面',
          localFile: _idFrontImage?.firstOrNull ?? _confirmedImages?.firstOrNull,
          remoteUrl: widget.model?.idFrontUrl,
        ),

        // 个人近照：区分本地文件和网络URL
        _buildPhotoPreview(
          label: '个人近照',
          localFile: _selfieImage?.firstOrNull ?? _confirmedSelfie,
          remoteUrl: widget.model?.selfieUrl,
          isSelfie: true,
        ),

        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8)),
          child: const Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: Colors.blueGrey),
              SizedBox(width: 8),
              Text('审核期间无法修改，请耐心等待',
                  style: TextStyle(fontSize: 13, color: Colors.blueGrey)),
            ],
          ),
        ),
      ],
    );
  }

  // ─── 工具方法 ─────────────────────────────────────────────────

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: TextStyle(
          fontWeight: FontWeight.bold, fontSize: 16, color: AppColor.paragraph),
    );
  }

  Widget _buildReadOnlyRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(value,
              style:
              const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          const Divider(height: 20),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? Function(String?)? validator,
    ValueChanged<String>? onChanged,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColor.paragraph)),
          const SizedBox(height: 6),
          TextFormField(
            controller: controller,
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: Colors.white,
              errorMaxLines: 2,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Colors.transparent),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: AppColor.secondary),
              ),
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
            ),
            validator: validator,
            onChanged: onChanged,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            autovalidateMode: _autoValidateMode,
            maxLength: maxLength,

            maxLengthEnforcement: MaxLengthEnforcement.enforced,
          ),
        ],
      ),
    );
  }
  Widget _buildPhotoPreview({
    required String label,
    File? localFile,
    String? remoteUrl,
    bool isSelfie = false,
  }) {
    if (localFile == null && remoteUrl == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: localFile != null
              ? Image.file(localFile,
              width: isSelfie ? 100 : 140,
              height: isSelfie ? 120 : 100,
              fit: BoxFit.cover)
              : appImage(remoteUrl!,
              width: isSelfie ? 100 : 140,
              height: isSelfie ? 120 : 100,
              fit: BoxFit.cover),
        ),
        const Divider(height: 24),
      ],
    );
  }
}