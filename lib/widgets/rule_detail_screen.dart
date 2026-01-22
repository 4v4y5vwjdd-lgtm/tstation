import 'package:flutter/material.dart';

import '../styles/color.dart';

class RuleDetailScreen extends StatelessWidget {
  final String title;
  final List<dynamic> rules;

  const RuleDetailScreen({
    super.key,
    required this.title,
    required this.rules,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: AppColor.primary,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 循环渲染规则项
            ...rules.map((rule) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: _buildRuleItem(
                  rule['index']?.toString() ?? '',
                  rule['title'] ?? '',
                  rule['content'] ?? '',
                ),
              );
            }).toList(),
          ],
        ),
      )),
    );
  }

  Widget _buildRuleItem(String index, String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (index.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 2, right: 8),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColor.secondary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  index,
                  style: TextStyle(color: AppColor.secondary, fontSize: 12),
                ),
              ),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 28, top: 4),
          child: Text(
            content,
            style: TextStyle(color: AppColor.paragraph, height: 1.5),
          ),
        ),
        const Divider(height: 32),
      ],
    );
  }
}