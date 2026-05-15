import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:keyboard_detection/keyboard_detection.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../../enums/user_verify_status.dart';
import '../../../l10n/l10n.dart';
import '../../../models/identity_verify_model.dart';
import '../../../models/user.dart';
import '../../../services/api.dart';
import '../../../styles/color.dart';
import '../../../styles/input_decorations.dart';
import '../../../utils/common.dart';
import '../../../utils/toast.dart';
import '../../authentication/authentication_screen.dart';
import '../../order/widgets/form_fields/photo_form_field.dart';
import '../../order/widgets/titled_form_field.dart';

class IdentityVerifyScreen extends StatefulWidget {
  final UserVerifyStatus initialStatus;
  final IdentityVerifyModel? model;

  const IdentityVerifyScreen({
    super.key,
    this.initialStatus = UserVerifyStatus.pending,
    this.model,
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

  DateTime? _dateOfBirth;
  bool _isMale = true;
  List<File>? _selfieImage;
  List<File>? _idFrontImage;
  bool _isImageLoading = false;
  AutovalidateMode _autoValidateMode = AutovalidateMode.disabled;

  late UserVerifyStatus _status;

  // pendingConfirm 快照数据 (用于在预览页锁定显示的数据)
  String? _confirmedName;
  String? _confirmedIdNumber;
  String? _confirmedEmail;
  DateTime? _confirmedDob;
  bool? _confirmedIsMale;
  File? _confirmedSelfie;
  List<File>? _confirmedImages;

  String? webIdFront;

  // ─── 计算属性 (Getters) ──────────────────────────────────────────

  String get _currentName => _status == UserVerifyStatus.pendingConfirm
      ? (_confirmedName ?? '')
      : (_idNameCtrl.text.isNotEmpty ? _idNameCtrl.text : (widget.model?.idName ?? ''));

  DateTime? get _currentDob => _status == UserVerifyStatus.pendingConfirm
      ? _confirmedDob
      : (_dateOfBirth ?? widget.model?.dateOfBirth);

  bool get _currentIsMale => _status == UserVerifyStatus.pendingConfirm
      ? (_confirmedIsMale ?? true)
      : (_isMale);

  String get _currentEmail => _status == UserVerifyStatus.pendingConfirm
      ? (_confirmedEmail ?? '')
      : (_emailCtrl.text.isNotEmpty ? _emailCtrl.text : (widget.model?.email ?? ''));

  @override
  void initState() {
    super.initState();
    if(widget.model == null){
      getWebIdFront();
    }
    _status = widget.initialStatus;
    _idNameCtrl.text = widget.model?.idName ?? '';
    _idNumberCtrl.text = widget.model?.idNumber ?? '';
    _emailCtrl.text = widget.model?.email ?? '';
    _isMale = widget.model?.isMale ?? true;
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

  Future<void> getWebIdFront()async{
    final res = await Api().get(path: 'api/verify/web/id_front');
    if(res?.success ?? false){
      getIt.get<Logger>().d(res!.data!['web_id_front']);
      setState(() {
        webIdFront = res!.data!['web_id_front'];
      });
    }
  }

  // ─── 逻辑分流 (不昏庸的核心) ──────────────────────────────────────

  /// 情况 A：初次提交（或驳回后）—— 图片必须新上传
  void _onSubmitDraft() {
    setState(() => _autoValidateMode = AutovalidateMode.onUserInteraction);

    // 1. 基础字段校验 (姓名、身份证号、邮箱等)
    if (!_formKey.currentState!.validate() || _isImageLoading) return;

    // 满足以下任一条件即视为“有图”：
    //   - _idFrontImage 有值 (用户新选了图)
    //   - widget.model?.idFrontUrl 不为空 (进入页面时带入的旧图)
    final hasFront = (_idFrontImage?.isNotEmpty ?? false) || (widget.model?.idFrontUrl != null) || (webIdFront != null && webIdFront!.isNotEmpty);
    final hasSelfie = (_selfieImage?.isNotEmpty ?? false) || (widget.model?.selfieUrl != null);

    if (!hasFront) {
      AppToast.alert(L10n.of(context)!.idFrontImageValid);
      return;
    }

    if (_dateOfBirth == null) {
      AppToast.alert(L10n.of(context)!.selectDobTip);
      return;
    }

    if (!hasSelfie) {
      AppToast.alert(L10n.of(context)!.selfiePostTip);
      return;
    }

    // 校验通过，进入预览快照状态
    _enterConfirmStatus();
  }

  /// 情况 B：验证通过后的“重新提交” —— 允许不改图（即使用旧 URL）
  void _onReSubmitDraft() {
    setState(() => _autoValidateMode = AutovalidateMode.onUserInteraction);
    if (!_formKey.currentState!.validate() || _isImageLoading) return;

    // 只要（新选的文件）或（原本的 URL）有一个存在即为有效
    final hasFront = (_idFrontImage?.isNotEmpty ?? false) || (widget.model?.idFrontUrl != null);
    final hasSelfie = (_selfieImage?.isNotEmpty ?? false) || (widget.model?.selfieUrl != null);

    if (!hasFront || !hasSelfie) {
      AppToast.alert(L10n.of(context)!.idFrontImageValid);
      return;
    }

    _enterConfirmStatus();
  }

  /// 统一快照逻辑：点击提交按钮后，将当前状态“锁定”到预览变量中
  void _enterConfirmStatus() {
    setState(() {
      _confirmedName = _idNameCtrl.text.trim();
      _confirmedIdNumber = _idNumberCtrl.text.trim();
      _confirmedEmail = _emailCtrl.text.trim();
      _confirmedDob = _currentDob;
      _confirmedIsMale = _isMale;
      _confirmedSelfie = _selfieImage?.firstOrNull;
      _confirmedImages = _idFrontImage;
      _status = UserVerifyStatus.pendingConfirm;
    });
  }

  /// 最终调用 API 提交数据 (这里 File? 为空后端就不会更新图片)
  Future<void> _onConfirmSubmit() async {
    final model = IdentityVerifyModel(
      idName: _confirmedName ?? '',
      idNumber: _confirmedIdNumber ?? '',
      dateOfBirth: _confirmedDob!,
      isMale: _confirmedIsMale ?? true,
      email: _confirmedEmail ?? '',
      idFrontFile: _confirmedImages?.firstOrNull,
      selfieFile: _confirmedSelfie,
    );

    context.loaderOverlay.show();
    try {
      final res = await model.identityVerify(webIdFront != null);
      if (res?.success ?? false) {
        getIt.get<User>().kyc = UserVerifyStatus.verify;
        if (mounted) setState(() => _status = UserVerifyStatus.verify);
      }else{
        if (mounted) AppToast.alert(res?.message ?? L10n.of(context)!.unknownError);
      }
    } finally {
      if (mounted) context.loaderOverlay.hide();
    }
  }

  void _onBackToEdit() => setState(() => _status = UserVerifyStatus.pending);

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
        title: Text(L10n.of(context)!.idVerify, style: const TextStyle(fontSize: 18, color: Colors.white)),
        centerTitle: true,
      ),
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          children: [
            _buildCard(),
          ],
        ),
      )),
    );
  }

  Widget _buildCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      padding: const EdgeInsets.all(20),
      child: switch (_status) {
        UserVerifyStatus.pending || UserVerifyStatus.reverify || UserVerifyStatus.confirmed => _buildEditableForm(),
        UserVerifyStatus.pendingConfirm => _buildConfirmView(),
        UserVerifyStatus.verify ||  UserVerifyStatus.rejected => _buildReadOnlyView(),
        _ => const SizedBox.shrink(),
      },
    );
  }

  // ─── 各状态视图构建 ───────────────────────────────────────────


  /// 表单页 (编辑模式)
  Widget _buildEditableForm() {
    return Form(
      key: _formKey,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        _buildRejectedBox(),

        _buildTextField(
          controller: _idNameCtrl,
          label: L10n.of(context)!.idFullNameTip,
          hint: L10n.of(context)!.idFullNameHint,
          validator: (v) => v!.trim().length < 2 ? L10n.of(context)!.minCharacters(2) : null,
        ),
        _buildTextField(
          controller: _idNumberCtrl,
          label: L10n.of(context)!.idNumberTip,
          hint: L10n.of(context)!.idNumberHint,
          validator: (v) => RegExp(r'^([A-Z]{1,2}[0-9]{6}[0-9A]|[0-9]{8})$').hasMatch(v!) ? null : L10n.of(context)!.idNumberValid,
          onChanged: (v) {
            final val = v.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
            _idNumberCtrl.value = _idNumberCtrl.value.copyWith(text: val, selection: TextSelection.collapsed(offset: val.length));
          },
        ),
        _buildFieldLabel(L10n.of(context)!.dateOfBirth),
        const SizedBox(height: 6),
        _buildDatePickerTrigger(),
        const SizedBox(height: 16),
        _buildFieldLabel(L10n.of(context)!.gender),
        const SizedBox(height: 8),
        _buildGenderToggle(),
        const SizedBox(height: 16),
        if(!(webIdFront != null && webIdFront!.isNotEmpty && (_idFrontImage == null || _idFrontImage!.isEmpty)))
          TitledTextFormField(
            spacing: 0,
            title: Text(L10n.of(context)!.idFrontImage, style:  TextStyle(
              fontSize: 15,
              color: AppColor.title,
            )),
            field: PhotoFormField(
              keyboardController: _keyboardController,
              initialValues: widget.model != null ? {'imageUrls': [widget.model?.idFrontUrl], 'imageNames': [widget.model?.idFrontFileName]} : null,
              boxWidth: 120, boxHeight: 120, capacity: 1, autoValidateMode: _autoValidateMode,
              onChanged: (images) => _idFrontImage = images,
              onLoaded: (loading) => setState(() => _isImageLoading = loading),
            ), padding: EdgeInsets.zero,
          ),
        const SizedBox(height: 20),
        TitledTextFormField(
          spacing: 0,
          title: Text(L10n.of(context)!.selfie, style:  TextStyle(
            fontSize: 15,
            color: AppColor.title,
          )),
          field: PhotoFormField(
            keyboardController: _keyboardController,
            initialValues: widget.model != null ? {'imageUrls': [widget.model?.selfieUrl], 'imageNames': [widget.model?.selfieFileName]} : null,
            boxWidth: 120, boxHeight: 120, capacity: 1, autoValidateMode: _autoValidateMode,
            onChanged: (images) => _selfieImage = images,
            onLoaded: (loading) => setState(() => _isImageLoading = loading),
          ), padding: EdgeInsets.zero,
        ),
        const SizedBox(height: 8),
        _buildSelfieNotice(),
        const SizedBox(height: 16),
        _buildTextField(
          controller: _emailCtrl,
          label: L10n.of(context)!.emailTip,
          hint: L10n.of(context)!.emailHint,
          keyboardType: TextInputType.emailAddress,
          validator: (v) => RegExp(r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$').hasMatch(v?.trim() ?? '') ? null : L10n.of(context)!.emailValid,
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _status == UserVerifyStatus.confirmed ? _onReSubmitDraft : _onSubmitDraft,
            style: ElevatedButton.styleFrom(backgroundColor: AppColor.secondary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: Text(_status == UserVerifyStatus.confirmed ? L10n.of(context)!.returnSubmit : L10n.of(context)!.submitData),
          ),
        ),
      ]),
    );
  }

  /// 预览确认页 (用户点击提交后的快照预览)
  Widget _buildConfirmView() {
    final dob = _confirmedDob;
    final dobText = dob != null ? '${dob.year}年${dob.month.toString().padLeft(2, '0')}月${dob.day.toString().padLeft(2, '0')}日' : '';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _buildReadOnlyRow(L10n.of(context)!.idFullNameTip, _confirmedName ?? ''),
      _buildReadOnlyRow(L10n.of(context)!.idNumberTip, _confirmedIdNumber ?? ''),
      _buildReadOnlyRow(L10n.of(context)!.dateOfBirth, dobText),
      _buildReadOnlyRow(L10n.of(context)!.gender, (_confirmedIsMale ?? true) ? L10n.of(context)!.male : L10n.of(context)!.female),
      _buildReadOnlyRow(L10n.of(context)!.emailTip, _confirmedEmail ?? ''),
      _buildSmartPhotoPreview(label: L10n.of(context)!.idFrontImage, localFile: _confirmedImages?.firstOrNull, remoteUrl: widget.model?.idFrontUrl ?? webIdFront),
      _buildSmartPhotoPreview(label: L10n.of(context)!.selfie, localFile: _confirmedSelfie, remoteUrl: widget.model?.selfieUrl, isSelfie: true),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: OutlinedButton(onPressed: _onBackToEdit, style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), side: BorderSide(color: AppColor.primary)), child: Text(L10n.of(context)!.returnEdit))),
        const SizedBox(width: 12),
        Expanded(child: ElevatedButton(onPressed: _onConfirmSubmit, style: ElevatedButton.styleFrom(backgroundColor: AppColor.secondary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)), child: Text(L10n.of(context)!.confirmedSubmit))),
      ]),
    ]);
  }

  /// 只读视图 (管理员审核中)
  Widget _buildReadOnlyView() {
    final dob = _currentDob;
    final dobText = dob != null ? '${dob.year}年${dob.month.toString().padLeft(2, '0')}月${dob.day.toString().padLeft(2, '0')}日' : '-';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _buildRejectedBox(),
      _buildReadOnlyRow(L10n.of(context)!.idFullNameTip, _currentName),
      _buildReadOnlyRow(L10n.of(context)!.idNumberTip, _idNumberCtrl.text.isNotEmpty ? _idNumberCtrl.text : (widget.model?.idNumber ?? '')),
      _buildReadOnlyRow(L10n.of(context)!.dateOfBirth, dobText),
      _buildReadOnlyRow(L10n.of(context)!.gender, _currentIsMale ? L10n.of(context)!.male : L10n.of(context)!.female),
      _buildReadOnlyRow(L10n.of(context)!.emailTip, _currentEmail),
      _buildSmartPhotoPreview(label: L10n.of(context)!.idFrontImage, localFile: _idFrontImage?.firstOrNull ?? _confirmedImages?.firstOrNull, remoteUrl: widget.model?.idFrontUrl ?? webIdFront),
      _buildSmartPhotoPreview(label: L10n.of(context)!.selfie, localFile: _selfieImage?.firstOrNull ?? _confirmedSelfie, remoteUrl: widget.model?.selfieUrl, isSelfie: true),
      if(_status ==UserVerifyStatus.verify)...[
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8)), child: Row(children: [
          const Icon(Icons.info_outline, size: 16, color: Colors.blueGrey), const SizedBox(width: 8),
          Text(L10n.of(context)!.auditingTip, style: const TextStyle(fontSize: 13, color: Colors.blueGrey)),
        ])),
      ]
    ]);
  }

  // ─── 核心工具方法 ───────────────────────────────────────────────

  /// 智能图片预览：优先显示本地新选的文件，无文件则尝试显示远程 URL
  Widget _buildSmartPhotoPreview({required String label, File? localFile, String? remoteUrl, bool isSelfie = false}) {
    if (localFile == null && (remoteUrl == null || remoteUrl.isEmpty)) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w500)),
      const SizedBox(height: 6),
      ClipRRect(borderRadius: BorderRadius.circular(8), child: localFile != null
          ? Image.file(localFile, width: isSelfie ? 100 : 140, height: isSelfie ? 120 : 100, fit: BoxFit.cover)
          : appImage(remoteUrl!, width: isSelfie ? 100 : 140, height: isSelfie ? 120 : 100, fit: BoxFit.cover)),
      const Divider(height: 24),
    ]);
  }

  Widget _buildDatePickerTrigger() {
    return GestureDetector(
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(context: context, initialDate: _dateOfBirth ?? DateTime(now.year - 18), firstDate: DateTime(1900), lastDate: DateTime(now.year - 10));
        if (picked != null) setState(() => _dateOfBirth = picked);
      },
      child: Container(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14), decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(10)), child: Row(children: [
        Expanded(child: Text(_dateOfBirth != null ? '${_dateOfBirth!.year}-${_dateOfBirth!.month.toString().padLeft(2, '0')}-${_dateOfBirth!.day.toString().padLeft(2, '0')}' : L10n.of(context)!.selectDobTip, style: TextStyle(color: _dateOfBirth != null ? Colors.black87 : Colors.grey))),
        const Icon(Icons.calendar_today_outlined, size: 18, color: Colors.grey),
      ])),
    );
  }

  Widget _buildGenderToggle() {
    return Row(children: [
      _buildGenderBtn(label: L10n.of(context)!.male, selected: _isMale, onTap: () => setState(() => _isMale = true)),
      const SizedBox(width: 12),
      _buildGenderBtn(label: L10n.of(context)!.female, selected: !_isMale, onTap: () => setState(() => _isMale = false)),
    ]);
  }

  Widget _buildGenderBtn({required String label, required bool selected, required VoidCallback onTap}) {
    return GestureDetector(onTap: onTap, child: AnimatedContainer(duration: const Duration(milliseconds: 180), padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10), decoration: BoxDecoration(color: selected ? AppColor.primary : Colors.white, border: Border.all(color: selected ? AppColor.primary : Colors.grey.shade300), borderRadius: BorderRadius.circular(24)), child: Text(label, style: TextStyle(color: selected ? Colors.white : Colors.grey.shade600))));
  }

  Widget _buildSelfieNotice() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8DD),
        border: Border.all(color: const Color(0xFFFFE082)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.info_outline,
                size: 16,
                color: Color(0xFF8A5A00),
              ),
              const SizedBox(width: 6),
              Text(
                L10n.of(context)!.selfieTip,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF8A5A00),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '• ${L10n.of(context)!.selfieTip2}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF8A5A00),
            ),
          ),
          Text(
            '• ${L10n.of(context)!.selfieTip3}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF8A5A00),
            ),
          ),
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
    int? maxLength,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TitledTextFormField(
      title: Text(
        label,
        style: TextStyle(
          fontSize: 15,
          color: AppColor.title,
        ),
      ),
      field: TextFormField(
        maxLength: maxLength,
        controller: controller,
        autovalidateMode: _autoValidateMode,
        textInputAction: TextInputAction.done,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        onChanged: (value) {
          setState(() {
            // 触发重绘以更新 counterText

          });
          if (onChanged != null) onChanged(value);
        },
        decoration: OlDealInputDecoration(
          counterText: maxLength != null ? '${controller.text.length} / $maxLength' : null,
          counterStyle: TextStyle(
            color: AppColor.paragraph,
          ),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 10.0,
            horizontal: 10.0,
          ),
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
        ),
        validator: validator,
      ),
      padding: const EdgeInsets.symmetric(vertical: 6.0),
    );
  }

  Widget _buildReadOnlyRow(String label, String value) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey)),
      const SizedBox(height: 4),
      Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
      const Divider(height: 20),
    ]);
  }

  Widget _buildFieldLabel(String label) =>  Text(

    label,
    style: TextStyle(
      fontSize: 15,
      color: AppColor.title,
    ),
  );

  Widget _buildRejectedBox() {
    if ((_status != UserVerifyStatus.rejected &&
        _status != UserVerifyStatus.reverify) ||
        widget.model?.rejectedReason == null) {
      return const SizedBox.shrink();
    }

    return Padding(padding: EdgeInsets.only(bottom: 10), child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColor.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColor.error.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline,
            color: AppColor.error,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  L10n.of(context)!.rejectedTip,
                  style: TextStyle(
                    color: AppColor.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  L10n.of(context)!.rejectedTip2(
                    widget.model?.rejectedReason ?? '',
                  ),
                  style: TextStyle(
                    color: AppColor.error,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ));
  }
}