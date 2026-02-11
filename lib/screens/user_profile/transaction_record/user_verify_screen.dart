import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../styles/color.dart';
import '../../../utils/image_picker_util.dart';

class UserVerifyScreen extends StatefulWidget {
  final String? initialName;

  const UserVerifyScreen({super.key, this.initialName});

  @override
  State<UserVerifyScreen> createState() => _UserVerifyScreenState();
}

class _UserVerifyScreenState extends State<UserVerifyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idNameCtrl = TextEditingController();
  final _idNumberCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _bankCodeCtrl = TextEditingController();
  final _branchCodeCtrl = TextEditingController();
  final _accountNumberCtrl = TextEditingController();
  final _fpsNumberCtrl = TextEditingController();
  final _customBankCtrl = TextEditingController();

  String? _selectedBank;
  File? _idFrontImage;
  String _displayedAccountName = '';

  @override
  void initState() {
    super.initState();
    if (widget.initialName != null) {
      _idNameCtrl.text = widget.initialName!;
      _updateAccountName(widget.initialName!);
    }
  }

  void _updateAccountName(String value) {
    final trimmed = value.trim();
    setState(() {
      _displayedAccountName = trimmed.length >= 2 ? trimmed : '';
    });
  }

  Future<void> _pickImage() async {
    final image = await ImagePickerUtil.pickImage(context);
    if (image != null && image.isNotEmpty) {
      setState(() {
        _idFrontImage = File(image.first.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('身份驗證'),
        backgroundColor: AppColor.paragraph,
        foregroundColor: Colors.black,
        elevation: 0,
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
                  label: '身份證英文全名',
                  hint: '請輸入英文全名例: CHAN Siu Ming',
                  validator: (v) => v!.trim().length < 2 ? '至少2個字符' : null,
                  onChanged: _updateAccountName,
                  maxLength: 25,
                ),

                // 身份证号码
                _buildTextField(
                  controller: _idNumberCtrl,
                  label: '身份證號碼',
                  hint: '例如：A1234567',
                  validator: (v) {
                    if (!RegExp(r'^[A-Z]{1,2}[0-9]{6}[0-9A]?$').hasMatch(v!)) {
                      return '請輸入正確的香港身份證格式（如：A1234567）';
                    }
                    return null;
                  },
                  onChanged: (v) => _idNumberCtrl.text = v.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), ''),
                  maxLength: 9,
                ),

                // 身份证正面
                _buildFileUploadField(
                  label: '身份證正面',
                  onPick: _pickImage,
                  hasFile: _idFrontImage != null,
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 8, top: 4),
                  child: Text(
                    '請上傳身份證正面照片 (支持格式: JPG, PNG, 最大: 5MB)',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ),

                // 邮箱
                _buildTextField(
                  controller: _emailCtrl,
                  label: '電郵地址',
                  hint: '請輸入電子郵件地址',
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => !v!.contains('@') ? '請輸入有效電郵' : null,
                  maxLength: 100,
                ),

                // 银行信息区
                Container(
                  margin: const EdgeInsets.only(top: 20),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          text: '銀行戶口名稱：',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          children: [
                            TextSpan(
                              text: _displayedAccountName,
                              style: const TextStyle(fontWeight: FontWeight.normal, fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 银行名称
                      _buildDropdownField(
                        label: '銀行名稱',
                        items: const [
                          '滙豐銀行',
                          '恒生銀行',
                          '中國銀行',
                          '渣打銀行',
                          '花旗銀行',
                          '其他銀行',
                        ],
                        onChanged: (val) {
                          setState(() {
                            _selectedBank = val;
                          });
                        },
                      ),

                      // 自定义银行（条件显示）
                      if (_selectedBank == '其他銀行')
                        _buildTextField(
                          controller: _customBankCtrl,
                          label: '自定義銀行名稱',
                          hint: '請輸入銀行名稱',
                          maxLength: 50,
                        ),

                      // 银行代码
                      _buildTextField(
                        controller: _bankCodeCtrl,
                        label: '銀行代碼',
                        hint: '請輸入3位銀行代碼',
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        validator: (v) => v!.length != 3 ? '必須為3位數字' : null,
                        maxLength: 3,
                      ),

                      // 分行代码
                      _buildTextField(
                        controller: _branchCodeCtrl,
                        label: '分行代碼',
                        hint: '請輸入3位分行代碼',
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        validator: (v) => v!.length != 3 ? '必須為3位數字' : null,
                        maxLength: 3,
                      ),

                      // 户口号码
                      _buildTextField(
                        controller: _accountNumberCtrl,
                        label: '銀行戶口號碼',
                        hint: '請輸入銀行戶口號碼',
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        validator: (v) {
                          final len = v!.length;
                          return (len < 7 || len > 12) ? '必須為7-12位數字' : null;
                        },
                        maxLength: 12,
                      ),

                      // FPS
                      _buildTextField(
                        controller: _fpsNumberCtrl,
                        label: '轉數快號碼 (選填)',
                        hint: '請輸入轉數快識別碼或手機號碼',
                        maxLength: 20,
                      ),
                    ],
                  ),
                ),

                // 提交按钮
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        // TODO: 提交逻辑
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.secondary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('提交資料', style: TextStyle(fontSize: 16)),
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
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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
              contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
            ),
            validator: validator,
            onTap: onTap,
            onChanged: onChanged,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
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
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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
              contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
            ),
            items: items.map((item) {
              return DropdownMenuItem(value: item, child: Text(item));
            }).toList(),
            onChanged: onChanged,
            validator: (v) => v == null ? '請選擇銀行' : null,
            hint: const Text('請選擇銀行'),
          ),
        ],
      ),
    );
  }

  Widget _buildFileUploadField({
    required String label,
    required VoidCallback onPick,
    required bool hasFile,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 6),
          OutlinedButton.icon(
            onPressed: onPick,
            icon: const Icon(Icons.upload, size: 18),
            label: Text(hasFile ? '已選擇檔案' : '選擇檔案'),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.grey),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}