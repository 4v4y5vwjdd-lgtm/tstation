import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:keyboard_detection/keyboard_detection.dart';

import '../../utils/dialog.dart';
import '../../l10n/l10n.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../order/widgets/form_fields/photo_form_field.dart';

/// 陪審申請／接受確認前的最終補充資料（文字 + 圖片）。
class JurySupplementSubmitResult {
  const JurySupplementSubmitResult({
    required this.remarks,
    this.imagesBase64,
  });

  final String remarks;
  final List<String>? imagesBase64;
}

class JurySupplementSubmitScreen extends StatefulWidget {
  const JurySupplementSubmitScreen({
    super.key,
    required this.title,
    required this.hintText,
    this.message,
  });

  final String title;
  final String? message;
  final String hintText;

  static Future<JurySupplementSubmitResult?> open(
      BuildContext context, {
        required String title,
        required String hintText,
        String? message,
      }) {
    return Navigator.of(context).push<JurySupplementSubmitResult>(
      MaterialPageRoute(
        builder: (_) => JurySupplementSubmitScreen(
          title: title,
          message: message,
          hintText: hintText,
        ),
      ),
    );
  }

  @override
  State<JurySupplementSubmitScreen> createState() => _JurySupplementSubmitScreenState();
}

class _JurySupplementSubmitScreenState extends State<JurySupplementSubmitScreen> {
  final _controller = TextEditingController();
  final _photoKeyboard = KeyboardDetectionController();
  List<File> _photos = [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onConfirm() async {
    final l = L10n.of(context)!;
    final confirmed = await showMaterialConfirmDialog(
      context,
      title: l.confirmSubmit,
      message: l.jurySupplementSubmitConfirmMsg,
    );
    if (!confirmed || !mounted) {
      return;
    }

    final remarks = _controller.text.trim();
    List<String>? imagesBase64;
    if (_photos.isNotEmpty) {
      imagesBase64 = _photos.map((f) => base64Encode(f.readAsBytesSync())).toList();
    }
    Navigator.of(context).pop(
      JurySupplementSubmitResult(
        remarks: remarks,
        imagesBase64: imagesBase64,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.title,
          style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.message != null) ...[
                Text(
                  widget.message!,
                  style: TextStyle(fontSize: 14, color: AppColor.paragraph, height: 1.45),
                ),
                const SizedBox(height: 16),
              ],
              TextField(
                controller: _controller,
                maxLength: 500,
                maxLines: 5,
                keyboardType: TextInputType.multiline,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: widget.hintText,
                  hintStyle: TextStyle(
                    fontSize: 14,
                    color: AppColor.paragraph.withOpacity(0.85),
                  ),
                  counterStyle: TextStyle(color: AppColor.paragraph, fontSize: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              Text(
                l.jurySupplementPhotosCaption,
                style: TextStyle(fontSize: 13, color: AppColor.paragraph.withOpacity(0.9)),
              ),
              const SizedBox(height: 8),
              PhotoFormField(
                keyboardController: _photoKeyboard,
                boxWidth: 100,
                boxHeight: 100,
                capacity: 2,
                thumbnails: null,
                initialValues: null,
                onChanged: (images) => setState(() {
                  _photos = images ?? [];
                }),
                onLoaded: (_) {},
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    foregroundColor: AppColor.paragraph,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l.cancel, style: const TextStyle(fontSize: 15)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    elevation: 0,
                    backgroundColor: AppColor.primary,
                  ),
                  onPressed: _onConfirm,
                  child: Text(
                    l.confirm,
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
