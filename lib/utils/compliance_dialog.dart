import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../l10n/l10n.dart';

class ComplianceDialog {
  static Future<void> show(BuildContext context, {required VoidCallback onConfirm}) async {

    bool isCNMode =  dotenv.env['APP_MODE'] == 'CN';

    if (!isCNMode) {
      // 如果不是 CN 模式，直接执行后续逻辑，不再弹出合规弹窗
      onConfirm();
      return;
    }

    bool isAgreed = false; // 勾选状态

    return showDialog<void>(
      context: context,
      barrierDismissible: false, // 强制用户操作，点击背景不消失
      builder: (BuildContext context) {
        // 使用 StatefulBuilder 来局部刷新勾选框和按钮状态
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              title:  Text(
              L10n.of(context)!.postTipTitle,
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                     Text(
                      L10n.of(context)!.postTip,
                      style: TextStyle(fontSize: 14, color: Colors.black87),
                    ),
                    const SizedBox(height: 20),
                    // 勾选区域
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Checkbox(
                            value: isAgreed,
                            activeColor: Theme.of(context).primaryColor,
                            onChanged: (value) {
                              setState(() {
                                isAgreed = value ?? false;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                isAgreed = !isAgreed;
                              });
                            },
                            child:  Text(
                             L10n.of(context)!.postTipConfirm,
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actionsPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              actions: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child:  Text(L10n.of(context)!.cancel),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        // 仅在勾选后 onPressed 不为 null（即按钮可用）
                        onPressed: isAgreed
                            ? () {
                          Navigator.pop(context);
                          onConfirm(); // 执行真正的跳转逻辑
                        }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isAgreed ? Theme.of(context).primaryColor : Colors.grey,
                        ),
                        child:  Text(L10n.of(context)!.goToPost, style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }
}