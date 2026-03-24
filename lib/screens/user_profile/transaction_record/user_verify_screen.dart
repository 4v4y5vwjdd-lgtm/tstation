import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:keyboard_detection/keyboard_detection.dart';

import '../../../config/definition.dart';
import '../../../l10n/l10n.dart';
import '../../../models/user_verify_data.dart';
import '../../../models/withdraw_bank.dart';
import '../../../styles/color.dart';
import '../../order/widgets/form_fields/photo_form_field.dart';
import '../../order/widgets/titled_form_field.dart';
import 'verify_confirm_screen.dart';
class UserVerifyScreen extends StatefulWidget {
  final String? initialName;

  const UserVerifyScreen({super.key, this.initialName});

  @override
  State<UserVerifyScreen> createState() => _UserVerifyScreenState();
}

class _UserVerifyScreenState extends State<UserVerifyScreen> {
  final _keyboardController = KeyboardDetectionController();
  final _formKey = GlobalKey<FormState>();
  final _idNameCtrl = TextEditingController();
  final _idNumberCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _bankCodeCtrl = TextEditingController();
  final _branchCodeCtrl = TextEditingController();
  final _accountNumberCtrl = TextEditingController();
  final _fpsNumberCtrl = TextEditingController();
  final _customBankCtrl = TextEditingController();

  WithdrawBank? _selectedBank;
  List<File>? _idFrontImage;
  String _displayedAccountName = '';
  bool _isImageLoading = false;
  List<WithdrawBank> _banks = [];
  AutovalidateMode _autoValidateMode = AutovalidateMode.disabled;
  bool _loadingBanks = true;
  @override
  void initState() {
    super.initState();
    _fetchBanks();
    if (widget.initialName != null) {
      _idNameCtrl.text = widget.initialName!;
      _updateAccountName(widget.initialName!);
    }
  }

  void _fetchBanks() async{
    _banks = await WithdrawBank.fetchBanks();
    setState(() {
      _loadingBanks = false;
    });
  }
  void _updateAccountName(String value) {
    final trimmed = value.trim();
    setState(() {
      _displayedAccountName = trimmed.length >= 2 ? trimmed : '';
    });
  }

  @override
  Widget build(BuildContext context) {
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
          L10n.of(context)!.settingReceive,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Form(
          key: _formKey,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 身份证姓名
                _buildTextField(
                  controller: _idNameCtrl,
                  label:L10n.of(context)!.idFullNameTip,
                  hint: L10n.of(context)!.idFullNameHint,
                  validator: (v) => v!.trim().length < 2 ? L10n.of(context)!.minCharacters(2) : null,
                  onChanged: _updateAccountName,
                  maxLength: 25,
                ),

                // 身份证号码
                _buildTextField(
                  controller: _idNumberCtrl,
                  label: L10n.of(context)!.idNumberTip,
                  hint: L10n.of(context)!.idNumberHint,
                  validator: (v) {
                    if (!RegExp(r'^([A-Z]{1,2}[0-9]{6}[0-9A]|[0-9]{8})$').hasMatch(v!)) {
                      return L10n.of(context)!.idNumberValid;
                    }
                    return null;
                  },
                  onChanged: (v) => _idNumberCtrl.text =
                      v.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), ''),
                  maxLength: 9,
                ),

                // 身份证正面
                TitledTextFormField(
                  spacing: 0,
                  title: Text(L10n.of(context)!.idFrontImage,
                    style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  field: PhotoFormField(
                    keyboardController: _keyboardController,
                    thumbnails: null,
                    initialValues: null,
                    boxWidth: 120,
                    boxHeight: 120,
                    capacity: 1,
                    autoValidateMode: _autoValidateMode,
                    validator: (images){
                      if(images == null || images.isEmpty){
                        return L10n.of(context)!.idFrontImageValid;
                      }
                      return null;
                    },
                    onChanged: (images) => _idFrontImage = images,
                    onLoaded: (isLoading) {
                      setState(() {
                        _isImageLoading = isLoading;
                      });
                    },
                  ),
                  padding: EdgeInsets.zero,
                ),
                 Padding(
                  padding: EdgeInsets.only(left: 8, top: 4),
                  child: Text(
                    L10n.of(context)!.idFrontImageTip,
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ),
                SizedBox(height: 16,),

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

                    final emailRegExp = RegExp(
                      r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
                    );

                    if (!emailRegExp.hasMatch(v.trim())) {
                      return L10n.of(context)!.emailValid;
                    }

                    return null;
                  },
                  maxLength: 100,
                ),

                // 银行信息区
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      L10n.of(context)!.receivingAccount,
                      style: TextStyle(
                          fontSize: 14, fontWeight: FontWeight.bold, color: AppColor.primary),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(0),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              text: L10n.of(context)!.bankName,
                              style:  TextStyle(fontWeight: FontWeight.bold, color: AppColor.paragraph),
                              children: [
                                TextSpan(
                                  text: _displayedAccountName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.normal, fontSize: 16),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          // FPS
                          _buildTextField(
                            controller: _fpsNumberCtrl,
                            label: L10n.of(context)!.fpsAccount,
                            hint: L10n.of(context)!.fpsAccountTip,
                            maxLength: 8,
                            validator: (v) => v == null || v.isEmpty ? L10n.of(context)!.fpsAccountTip : null,
                          ),

                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                L10n.of(context)!.bankName2,
                                style:  TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColor.paragraph,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 6),
                              _loadingBanks
                                  ? const CircularProgressIndicator()
                                  : DropdownButtonFormField<WithdrawBank?>(
                                value: _selectedBank,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                ),
                                items: [
                                  // 空选项
                                  DropdownMenuItem<WithdrawBank?>(
                                    value: null,
                                    child: Text(L10n.of(context)!.bankSelectTip),
                                  ),
                                  ..._banks
                                      .map((bank) => DropdownMenuItem<WithdrawBank>(
                                    value: bank,
                                    child: Text(bank.name.get(AppLocalization.getCurrentLocale(context))),
                                  ))
                                ],
                                onChanged: (val) {
                                  setState(() {
                                    _selectedBank = val;
                                    if (val != null && !val.isOther) {
                                      _customBankCtrl.clear();
                                    }
                                  });
                                },
                                validator: (val) {
                                  if (val != null && val.isOther && _customBankCtrl.text.isEmpty) {
                                    return L10n.of(context)!.otherBankNameHint;
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),

                          if(_selectedBank != null)...[
                            SizedBox(height: 20,),
                            if(_selectedBank?.isOther ?? false)
                              _buildTextField(
                                controller: _customBankCtrl,
                                label: L10n.of(context)!.otherBankNameTip,
                                hint:L10n.of(context)!.otherBankNameHint,
                                keyboardType: TextInputType.text,
                                maxLength: 50,
                                validator: (v) {
                                  if (_selectedBank?.isOther ?? false) {
                                    return (v == null || v.isEmpty) ? L10n.of(context)!.otherBankNameHint : null;
                                  }
                                  return null;
                                },
                              ),

                            // 银行代码
                            _buildTextField(
                              controller: _bankCodeCtrl,
                              label: L10n.of(context)!.bankCode,
                              hint:L10n.of(context)!.bankCodeHint,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                              validator: (v){
                                if(_selectedBank != null){
                                  return v!.length != 3 ?L10n.of(context)!.bankCodeValid : null;
                                }
                                return null;
                              },
                              maxLength: 3,
                            ),


                            // 分行代码
                            _buildTextField(
                              controller: _branchCodeCtrl,
                              label: L10n.of(context)!.branchCode,
                              hint: L10n.of(context)!.branchCodeTip,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                              validator: (v) {
                                if(_selectedBank != null){
                                  return  v!.length != 3 ? L10n.of(context)!.bankCodeValid : null;
                                }
                                return null;
                              },
                              maxLength: 3,
                            ),

                            // 户口号码
                            _buildTextField(
                              controller: _accountNumberCtrl,
                              label: L10n.of(context)!.bankAccount,
                              hint: L10n.of(context)!.bankAccountTip,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                              validator: (v) {
                                final len = v!.length;
                                return (len < 7 || len > 24) ? L10n.of(context)!.bankAccountValid : null;
                              },
                              maxLength: 24,
                            ),
                          ]else...[
                            const SizedBox(height: 10)
                          ]
                        ],
                      ),
                    ),
                  ],
                ),

                // 提交按钮
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async{
                      setState(() {
                        _autoValidateMode = AutovalidateMode.onUserInteraction;
                      });
                      if (_formKey.currentState!.validate() && !_isImageLoading) {
                        // TODO: 提交逻辑
                        await _confirm();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.secondary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child:  Text(L10n.of(context)!.submitData, style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? Function(String?)? validator,
    VoidCallback? onTap,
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
              style:
                   TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColor.paragraph,)),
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
            onTap: onTap,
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

  Widget _buildDropdownField({
    required String label,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Colors.transparent),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: AppColor.primary),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
            ),
            items: items.map((item) {
              return DropdownMenuItem(value: item, child: Text(item));
            }).toList(),
            onChanged: onChanged,
            validator: (v) => v == null ? L10n.of(context)!.bankSelectTip : null,
            hint:  Text(L10n.of(context)!.bankSelectTip),
          ),
        ],
      ),
    );
  }
  Future<void> _confirm()async{
    final model = UserVerifyData(
        bankName: _selectedBank?.id,
        idName: _idNameCtrl.text,
        idNumber: _idNumberCtrl.text,
        email: _emailCtrl.text,
        bankCode: _bankCodeCtrl.text,
        branchCode: _branchCodeCtrl.text,
        accountNumber: _accountNumberCtrl.text,
        fpsNumber: _fpsNumberCtrl.text,
        idFrontFile: _idFrontImage!.first,
        bankInfo: _selectedBank,
        customBank: _customBankCtrl.text.isNotEmpty ? _customBankCtrl.text : null);
    if(!mounted) return;
    final res = await Navigator.of(context).push(MaterialPageRoute(builder: (_)=> VerifyConfirmScreen(model: model)));
    if(res == 'withdraw'){
      if(!mounted) {
        debugPrint('withdraw');
        return;
      }
      else{
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_)=> VerifyConfirmScreen(model: model)));
      }
    }
  }
}
