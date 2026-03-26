import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../config/definition.dart';
import '../../../enums/user_verify_status.dart';
import '../../../l10n/l10n.dart';

import '../../../models/withdraw_bank.dart';
import '../../../styles/color.dart';

/// 银行验证页面
/// 状态流程与 IdentityVerifyScreen 完全相同：
///   draft / rejected / approved → 可编辑
///   pendingConfirm              → 只读确认
///   pendingReview               → 只读（审核中）
class BankVerifyScreen extends StatefulWidget {
  final UserVerifyStatus initialStatus;
  final String? initialFps;
  final int? initialBankId;
  final String? initialBankCode;
  final String? initialBranchCode;
  final String? initialAccountNumber;
  final String? initialCustomBank;
  final String? rejectedReason;

  /// 从身份验证页带过来的姓名，用于显示收款人
  final String? accountHolderName;

  const BankVerifyScreen({
    super.key,
    this.initialStatus = UserVerifyStatus.draft,
    this.initialFps,
    this.initialBankId,
    this.initialBankCode,
    this.initialBranchCode,
    this.initialAccountNumber,
    this.initialCustomBank,
    this.rejectedReason,
    this.accountHolderName,
  });

  @override
  State<BankVerifyScreen> createState() => _BankVerifyScreenState();
}

class _BankVerifyScreenState extends State<BankVerifyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fpsCtrl = TextEditingController();
  final _bankCodeCtrl = TextEditingController();
  final _branchCodeCtrl = TextEditingController();
  final _accountNumberCtrl = TextEditingController();
  final _customBankCtrl = TextEditingController();

  WithdrawBank? _selectedBank;
  List<WithdrawBank> _banks = [];
  bool _loadingBanks = true;
  AutovalidateMode _autoValidateMode = AutovalidateMode.disabled;

  late UserVerifyStatus _status;

  // pendingConfirm 快照
  String? _snapFps;
  String? _snapBankCode;
  String? _snapBranchCode;
  String? _snapAccountNumber;
  WithdrawBank? _snapBank;
  String? _snapCustomBank;

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
    _fpsCtrl.text = widget.initialFps ?? '';
    _bankCodeCtrl.text = widget.initialBankCode ?? '';
    _branchCodeCtrl.text = widget.initialBranchCode ?? '';
    _accountNumberCtrl.text = widget.initialAccountNumber ?? '';
    _customBankCtrl.text = widget.initialCustomBank ?? '';
    _fetchBanks();
  }

  void _fetchBanks() async {
    final banks = await WithdrawBank.fetchBanks();
    setState(() {
      _banks = banks;
      _loadingBanks = false;
      if (widget.initialBankId != null) {
        _selectedBank = banks.firstWhereOrNull(
                (b) => b.id == widget.initialBankId);
      }
    });
  }

  @override
  void dispose() {
    _fpsCtrl.dispose();
    _bankCodeCtrl.dispose();
    _branchCodeCtrl.dispose();
    _accountNumberCtrl.dispose();
    _customBankCtrl.dispose();
    super.dispose();
  }

  // ─── 状态流转 ────────────────────────────────────────────────

  void _onSubmitDraft() {
    setState(() => _autoValidateMode = AutovalidateMode.onUserInteraction);
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _snapFps = _fpsCtrl.text.trim();
      _snapBankCode = _bankCodeCtrl.text.trim();
      _snapBranchCode = _branchCodeCtrl.text.trim();
      _snapAccountNumber = _accountNumberCtrl.text.trim();
      _snapBank = _selectedBank;
      _snapCustomBank = _customBankCtrl.text.trim();
      _status = UserVerifyStatus.pendingConfirm;
    });
  }

  void _onBackToEdit() => setState(() => _status = UserVerifyStatus.draft);

  Future<void> _onConfirmSubmit() async {
    // TODO: 调用 API 提交银行验证数据
    // await BankVerifyApi.submit(...);
    setState(() => _status = UserVerifyStatus.pending);
  }

  void _onResubmit() => setState(() {
    _status = UserVerifyStatus.draft;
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
        title: const Text('银行账户验证',
            style: TextStyle(fontSize: 18, color: Colors.white)),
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

  Widget _buildStatusBanner() {
    Color bg;
    IconData icon;
    String text;
    switch (_status) {
      case UserVerifyStatus.draft:
        bg = Colors.blue.shade50;
        icon = Icons.edit_outlined;
        text = '请填写您的银行账户信息';
        break;
      case UserVerifyStatus.pendingConfirm:
        bg = Colors.orange.shade50;
        icon = Icons.preview_outlined;
        text = '请核对以下银行信息，确认无误后提交';
        break;
      case UserVerifyStatus.pending:
        bg = Colors.blue.shade50;
        icon = Icons.hourglass_empty_rounded;
        text = '银行信息已提交，等待管理员审核';
        break;
      case UserVerifyStatus.confirmed:
        bg = Colors.green.shade50;
        icon = Icons.check_circle_outline;
        text = '银行账户验证已通过';
        break;
      case UserVerifyStatus.rejected:
        bg = Colors.red.shade50;
        icon = Icons.cancel_outlined;
        text = widget.rejectedReason != null
            ? '审核未通过：${widget.rejectedReason}'
            : '审核未通过，请重新填写';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
          color: bg, borderRadius: BorderRadius.circular(8)),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.black54),
          const SizedBox(width: 8),
          Expanded(
              child: Text(text,
                  style:
                  const TextStyle(fontSize: 13, color: Colors.black87))),
        ],
      ),
    );
  }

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
        UserVerifyStatus.draft ||
        UserVerifyStatus.rejected ||
        UserVerifyStatus.confirmed =>
            _buildEditableForm(),
        UserVerifyStatus.pendingConfirm => _buildConfirmView(),
        UserVerifyStatus.pending => _buildReadOnlyView(),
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
          // 收款人（来自身份验证，只读展示）
          if (widget.accountHolderName != null &&
              widget.accountHolderName!.isNotEmpty) ...[
            Text.rich(TextSpan(
              text: '${L10n.of(context)!.bankName} ',
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: AppColor.paragraph),
              children: [
                TextSpan(
                    text: widget.accountHolderName,
                    style: const TextStyle(
                        fontWeight: FontWeight.normal, fontSize: 16))
              ],
            )),
            const SizedBox(height: 16),
          ],

          // FPS
          _buildTextField(
            controller: _fpsCtrl,
            label: L10n.of(context)!.fpsAccount,
            hint: L10n.of(context)!.fpsAccountTip,
            maxLength: 8,
            validator: (v) => v == null || v.isEmpty
                ? L10n.of(context)!.fpsAccountTip
                : null,
          ),

          // 银行选择
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(L10n.of(context)!.bankName2,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColor.paragraph,
                      fontSize: 16)),
              const SizedBox(height: 6),
              _loadingBanks
                  ? const CircularProgressIndicator()
                  : DropdownButtonFormField<WithdrawBank?>(
                value: _selectedBank,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                      horizontal: 12, vertical: 14),
                ),
                items: [
                  DropdownMenuItem<WithdrawBank?>(
                    value: null,
                    child: Text(L10n.of(context)!.bankSelectTip),
                  ),
                  ..._banks.map((b) => DropdownMenuItem<WithdrawBank>(
                    value: b,
                    child: Text(b.name.get(
                        AppLocalization.getCurrentLocale(context))),
                  ))
                ],
                onChanged: (val) => setState(() {
                  _selectedBank = val;
                  if (val != null && !val.isOther) {
                    _customBankCtrl.clear();
                  }
                }),
                validator: (val) {
                  if (val == null) {
                    return L10n.of(context)!.bankSelectTip;
                  }
                  if (val.isOther && _customBankCtrl.text.isEmpty) {
                    return L10n.of(context)!.otherBankNameHint;
                  }
                  return null;
                },
              ),
            ],
          ),

          if (_selectedBank != null) ...[
            const SizedBox(height: 16),
            if (_selectedBank!.isOther)
              _buildTextField(
                controller: _customBankCtrl,
                label: L10n.of(context)!.otherBankNameTip,
                hint: L10n.of(context)!.otherBankNameHint,
                maxLength: 50,
                validator: (v) => (_selectedBank?.isOther ?? false) &&
                    (v == null || v.isEmpty)
                    ? L10n.of(context)!.otherBankNameHint
                    : null,
              ),
            _buildTextField(
              controller: _bankCodeCtrl,
              label: L10n.of(context)!.bankCode,
              hint: L10n.of(context)!.bankCodeHint,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 3,
              validator: (v) =>
              v!.length != 3 ? L10n.of(context)!.bankCodeValid : null,
            ),
            _buildTextField(
              controller: _branchCodeCtrl,
              label: L10n.of(context)!.branchCode,
              hint: L10n.of(context)!.branchCodeTip,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 3,
              validator: (v) =>
              v!.length != 3 ? L10n.of(context)!.bankCodeValid : null,
            ),
            _buildTextField(
              controller: _accountNumberCtrl,
              label: L10n.of(context)!.bankAccount,
              hint: L10n.of(context)!.bankAccountTip,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 24,
              validator: (v) {
                final len = v!.length;
                return (len < 7 || len > 24)
                    ? L10n.of(context)!.bankAccountValid
                    : null;
              },
            ),
          ],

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
                _status == UserVerifyStatus.confirmed ? '重新提交' : L10n.of(context)!.submitData,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── 确认预览 ────────────────────────────────────────────────

  Widget _buildConfirmView() {
    final bankDisplay = _snapBank?.isOther == true && _snapCustomBank != null
        ? _snapCustomBank!
        : _snapBank?.name.get(AppLocalization.getCurrentLocale(context)) ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.accountHolderName != null)
          _buildReadOnlyRow('收款人', widget.accountHolderName!),
        _buildReadOnlyRow('FPS 号码', _snapFps ?? ''),
        _buildReadOnlyRow('银行', bankDisplay),
        _buildReadOnlyRow('银行代码', _snapBankCode ?? ''),
        _buildReadOnlyRow('分行代码', _snapBranchCode ?? ''),
        _buildReadOnlyRow('账户号码', _snapAccountNumber ?? ''),
        const SizedBox(height: 24),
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

  // ─── 只读视图（审核中）──────────────────────────────────────

  Widget _buildReadOnlyView() {
    final bankDisplay = _snapBank?.isOther == true && _snapCustomBank != null
        ? _snapCustomBank!
        : _snapBank?.name.get(AppLocalization.getCurrentLocale(context)) ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.accountHolderName != null)
          _buildReadOnlyRow('收款人', widget.accountHolderName!),
        _buildReadOnlyRow('FPS 号码', _snapFps ?? _fpsCtrl.text),
        _buildReadOnlyRow('银行', bankDisplay),
        _buildReadOnlyRow('银行代码', _snapBankCode ?? _bankCodeCtrl.text),
        _buildReadOnlyRow('分行代码', _snapBranchCode ?? _branchCodeCtrl.text),
        _buildReadOnlyRow('账户号码', _snapAccountNumber ?? _accountNumberCtrl.text),
        const SizedBox(height: 20),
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
}

// 简单的 firstWhereOrNull 扩展，如果项目没有引入 collection package
extension _ListX<T> on List<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (final e in this) {
      if (test(e)) return e;
    }
    return null;
  }
}