import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:loader_overlay/loader_overlay.dart';
import '../../../config/definition.dart';
import '../../../enums/user_verify_status.dart';
import '../../../l10n/l10n.dart';
import '../../../models/bank_verify_model.dart';
import '../../../models/user.dart';
import '../../../models/withdraw_bank.dart';
import '../../../styles/color.dart';
import '../../authentication/authentication_screen.dart';

class BankVerifyScreen extends StatefulWidget {
  final BankVerifyModel? initialModel;
  final String? accountHolderName;

  const BankVerifyScreen({super.key, this.initialModel, this.accountHolderName});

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

  final _user = getIt.get<User>();
  AutovalidateMode _autoValidateMode = AutovalidateMode.disabled;

  late UserVerifyStatus _status; // 页面内部状态
  BankVerifyModel? _confirmedModel; // pendingConfirm / verify / confirmed 快照

  @override
  void initState() {
    super.initState();
    _initializeFromUserStatus();
    _fetchBanks();
  }

  void _initializeFromUserStatus() {
    // 根据 user.withdrawStatus 决定页面初始权限
    _status = _user.withdrawStatus;

    final model = widget.initialModel;
    if (model != null) {
      _fpsCtrl.text = model.fpsNumber;
      _bankCodeCtrl.text = model.bankCode ?? '';
      _branchCodeCtrl.text = model.branchCode ?? '';
      _accountNumberCtrl.text = model.accountNumber ?? '';
      _customBankCtrl.text = model.customBankName ?? '';

      if (_status == UserVerifyStatus.verify || _status == UserVerifyStatus.confirmed) {
        _confirmedModel = model;
      }
    }
  }

  void _fetchBanks() async {
    final banks = await WithdrawBank.fetchBanks();
    setState(() {
      _banks = banks;
      _loadingBanks = false;

      final model = widget.initialModel;
      if (model?.bankId != null) {
        _selectedBank = banks.firstWhereOrNull((b) => b.id == model!.bankId);
      } else if (model?.bank != null) {
        _selectedBank = banks.firstWhereOrNull((b) => b.id == model!.bank!.id);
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

  /// ─── 状态流转 ─────────────────────────────
  void _onSubmitDraft() {
    setState(() => _autoValidateMode = AutovalidateMode.onUserInteraction);
    if (!_formKey.currentState!.validate()) return;

    final model = _createModelFromForm();
    setState(() {
      _confirmedModel = model.copyWith(status: UserVerifyStatus.pendingConfirm);
      _status = UserVerifyStatus.pendingConfirm;
    });
  }

  void _onBackToEdit() => setState(() => _status = UserVerifyStatus.pending);

  Future<void> _onConfirmSubmit() async {
    if (_confirmedModel == null) return;
    try {
      context.loaderOverlay.show();
      final success = await _confirmedModel!.submit();
      if (success) {
        _user.withdrawStatus = UserVerifyStatus.verify;
        setState(() {
          _confirmedModel = _confirmedModel!.copyWith(status: UserVerifyStatus.verify);
          _status = UserVerifyStatus.verify;
        });
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('提交成功，等待审核')));
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(L10n.of(context)!.unknownError)),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('提交失败: $e')),
        );
      }
    }finally
    {
      if(context.mounted) context.loaderOverlay.hide();
    }
  }

  void _onResubmit() => setState(() {
    _status = UserVerifyStatus.pending;
    _autoValidateMode = AutovalidateMode.disabled;
    _confirmedModel = null;
  });

  BankVerifyModel _createModelFromForm() {
    return BankVerifyModel(
      userId: widget.initialModel?.userId ?? _user.id!,
      status: _status,
      fpsNumber: _fpsCtrl.text.trim(),
      accountName: widget.accountHolderName ?? widget.initialModel?.accountName ?? '',
      bankId: _selectedBank?.id,
      customBankName: _selectedBank?.isOther == true ? _customBankCtrl.text.trim() : null,
      bankCode: _bankCodeCtrl.text.trim().isEmpty ? null : _bankCodeCtrl.text.trim(),
      branchCode: _branchCodeCtrl.text.trim().isEmpty ? null : _branchCodeCtrl.text.trim(),
      accountNumber: _accountNumberCtrl.text.trim().isEmpty ? null : _accountNumberCtrl.text.trim(),
      bank: _selectedBank,
      rejectedReason: widget.initialModel?.rejectedReason,
      reviewedBy: widget.initialModel?.reviewedBy,
      reviewedAt: widget.initialModel?.reviewedAt,

    );
  }

  /// ─── Build ─────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        title: const Text('银行账户验证', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        leading: BackButton(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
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
    String text;
    Color bg;
    IconData icon;

    switch (_status) {
      case UserVerifyStatus.pending:
        text = '请填写您的银行账户信息';
        bg = Colors.blue.shade50;
        icon = Icons.edit_outlined;
        break;
      case UserVerifyStatus.pendingConfirm:
        text = '请核对信息并提交';
        bg = Colors.orange.shade50;
        icon = Icons.preview_outlined;
        break;
      case UserVerifyStatus.verify:
        text = '已提交，等待审核';
        bg = Colors.blue.shade50;
        icon = Icons.hourglass_empty_rounded;
        break;
      case UserVerifyStatus.confirmed:
        text = '银行账户已通过验证';
        bg = Colors.green.shade50;
        icon = Icons.check_circle_outline;
        break;
      case UserVerifyStatus.rejected:
        text = _confirmedModel?.rejectedReason != null
            ? '审核未通过：${_confirmedModel!.rejectedReason}'
            : '审核未通过，请重新填写';
        bg = Colors.red.shade50;
        icon = Icons.cancel_outlined;
        break;
      default:
        text = '状态未知';
        bg = Colors.grey.shade50;
        icon = Icons.help_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Row(children: [Icon(icon), const SizedBox(width: 8), Expanded(child: Text(text))]),
    );
  }

  Widget _buildCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      padding: const EdgeInsets.all(20),
      child: switch (_status) {
        UserVerifyStatus.pending  => _buildEditableForm(),
      UserVerifyStatus.pendingConfirm => _buildConfirmView(),
        UserVerifyStatus.verify => _buildReadOnlyView(),
        UserVerifyStatus.confirmed || UserVerifyStatus.rejected => _buildReadOnlyWithResubmit(),
        _ => const SizedBox(),
      },
    );
  }

  // ─── 可编辑表单 ─────────────────────────────
  Widget _buildEditableForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.accountHolderName != null)
            Text('收款人: ${widget.accountHolderName!}', style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _fpsCtrl,
            label: 'FPS 号码',
            hint: '请输入FPS号码',
            maxLength: 8,
            validator: (v) => v == null || v.isEmpty ? '请输入FPS号码' : null,
          ),
          const SizedBox(height: 16),
          Text('选择银行', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _loadingBanks
              ? const CircularProgressIndicator()
              : DropdownButtonFormField<WithdrawBank?>(
            value: _selectedBank,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            items: [DropdownMenuItem<WithdrawBank?>(value: null, child: Text('请选择银行'))] +
                _banks
                    .map((b) => DropdownMenuItem(
                  value: b,
                  child: Text(b.name.get(AppLocalization.getCurrentLocale(context))),
                ))
                    .toList(),
            onChanged: (val) => setState(() {
              _selectedBank = val;
              if (val != null && !val.isOther) _customBankCtrl.clear();
            }),
            validator: (val) {
              if (val != null && val.isOther && _customBankCtrl.text.isEmpty) {
                return '请输入自定义银行名称';
              }
              return null;
            },
          ),
          if (_selectedBank?.isOther ?? false)...[
            _buildTextField(
              controller: _customBankCtrl,
              label: '其他银行名称',
              hint: '请输入银行名称',
              maxLength: 50,
              validator: (v) => (v == null || v.isEmpty) ? '请输入银行名称' : null,
            ),
          ],
          if(_selectedBank != null)...[
            _buildTextField(
              controller: _bankCodeCtrl,
              label: '银行代码',
              hint: '3位数字',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 3,
              validator: (v) {
                if (v != null && v.isNotEmpty && v.length != 3) return '请输入3位银行代码';
                return null;
              },
            ),
            _buildTextField(
              controller: _branchCodeCtrl,
              label: '分行代码',
              hint: '3位数字',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 3,
              validator: (v) {
                if (v != null && v.isNotEmpty && v.length != 3) return '请输入3位分行代码';
                return null;
              },
            ),
            _buildTextField(
              controller: _accountNumberCtrl,
              label: '账户号码',
              hint: '7-24位数字',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 24,
              validator: (v) {
                if (v != null && v.isNotEmpty && (v.length < 7 || v.length > 24)) {
                  return '账户号码长度应在7-24位';
                }
                return null;
              },
            ),
          ],

          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _onSubmitDraft,
              child: Text(_status == UserVerifyStatus.rejected ? '重新提交' : '提交'),
            ),
          ),
        ],
      ),
    );
  }

  // ─── 确认预览 ─────────────────────────────
  Widget _buildConfirmView() {
    if (_confirmedModel == null) return const SizedBox();
    final model = _confirmedModel!;
    final bankDisplay = model.bank?.isOther == true
        ? model.customBankName ?? ''
        : model.bank?.name.get(AppLocalization.getCurrentLocale(context)) ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildReadOnlyRow('收款人', widget.accountHolderName ?? ''),
        _buildReadOnlyRow('FPS号码', model.fpsNumber),
        if (bankDisplay.isNotEmpty) _buildReadOnlyRow('银行', bankDisplay),
        if (model.bankCode?.isNotEmpty ?? false) _buildReadOnlyRow('银行代码', model.bankCode!),
        if (model.branchCode?.isNotEmpty ?? false) _buildReadOnlyRow('分行代码', model.branchCode!),
        if (model.accountNumber?.isNotEmpty ?? false) _buildReadOnlyRow('账户号码', model.accountNumber!),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(onPressed: _onBackToEdit, child: const Text('返回修改')),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(onPressed: _onConfirmSubmit, child: const Text('确认提交')),
            ),
          ],
        ),
      ],
    );
  }

  // ─── 只读视图 ─────────────────────────────
  Widget _buildReadOnlyView() {
    final model = _confirmedModel ?? widget.initialModel;
    if (model == null) return const SizedBox();
    final bankDisplay = model.bank?.isOther == true ? model.customBankName ?? '' : model.bank?.name.get(AppLocalization.getCurrentLocale(context)) ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildReadOnlyRow('收款人', widget.accountHolderName ?? ''),
        _buildReadOnlyRow('FPS号码', model.fpsNumber),
        if (bankDisplay.isNotEmpty) _buildReadOnlyRow('银行', bankDisplay),
        if (model.bankCode?.isNotEmpty ?? false) _buildReadOnlyRow('银行代码', model.bankCode!),
        if (model.branchCode?.isNotEmpty ?? false) _buildReadOnlyRow('分行代码', model.branchCode!),
        if (model.accountNumber?.isNotEmpty ?? false) _buildReadOnlyRow('账户号码', model.accountNumber!),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8)),
          child: const Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: Colors.blueGrey),
              SizedBox(width: 8),
              Expanded(child: Text('审核期间无法修改，请耐心等待', style: TextStyle(fontSize: 13, color: Colors.blueGrey))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReadOnlyRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        const Divider(height: 20),
      ]),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(hintText: hint, border: OutlineInputBorder()),
          validator: validator,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          autovalidateMode: _autoValidateMode,
          maxLength: maxLength,
        ),
      ]),
    );
  }
  Widget _buildReadOnlyWithResubmit() {
    final model = _confirmedModel ?? widget.initialModel;
    if (model == null) return const SizedBox();
    final bankDisplay = model.bank?.isOther == true
        ? model.customBankName ?? ''
        : model.bank?.name.get(AppLocalization.getCurrentLocale(context)) ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 原来只读内容
        _buildReadOnlyRow('收款人', widget.accountHolderName ?? ''),
        _buildReadOnlyRow('FPS号码', model.fpsNumber),
        if (bankDisplay.isNotEmpty) _buildReadOnlyRow('银行', bankDisplay),
        if (model.bankCode?.isNotEmpty ?? false) _buildReadOnlyRow('银行代码', model.bankCode!),
        if (model.branchCode?.isNotEmpty ?? false) _buildReadOnlyRow('分行代码', model.branchCode!),
        if (model.accountNumber?.isNotEmpty ?? false) _buildReadOnlyRow('账户号码', model.accountNumber!),
        const SizedBox(height: 20),
        // 提示
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8)),
          child: Row(
            children: [
              const Icon(Icons.info_outline, size: 16, color: Colors.blueGrey),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _status == UserVerifyStatus.confirmed
                      ? '已通过验证，如需修改请重新提交'
                      : model.rejectedReason ?? '',
                  style: const TextStyle(fontSize: 13, color: Colors.blueGrey),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _onResubmit,
            child: const Text('重新提交'),
          ),
        ),
      ],
    );
  }
}



// ─── 扩展 ─────────────────────────────
extension _ListX<T> on List<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (final e in this) if (test(e)) return e;
    return null;
  }
}