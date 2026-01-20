import 'package:flutter/material.dart';

import '../../../config/definition.dart';
import '../../../l10n/l10n.dart';
import '../../../models/translation.dart';
import '../../../services/api.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../widgets/layout_box.dart';

/// 隐私政策和用户协议共用的页面
class LegalDocumentPage extends StatelessWidget {
  final String title;
  final String remark;

  const LegalDocumentPage({
    super.key,
    required this.title,
    required this.remark,
  });

  Future<String?> _fetchDetails() async {
    final res = await Api().get(
      path: '/api/settings/getPageDetails',
      queries: {'remark': remark},
    );

    if (res?.success ?? false) {
      return Translation.fromFieldName('details', res!.data!['page']).get(AppLocalization.currentLocale!);
    }
    throw Exception('Failed to load content');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<String?>(
        future: _fetchDetails(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Text(L10n.of(context)!.loadFailed),
                  TextButton(
                    onPressed: () {
                      // 简单强制刷新的方案
                      Navigator.pushReplacement(context, MaterialPageRoute(
                        builder: (_) => LegalDocumentPage(title: title, remark: remark),
                      ));
                    },
                    child:  Text(L10n.of(context)!.retry),
                  ),
                ],
              ),
            );
          }

          final details = snapshot.data!;


          return SafeArea(
            child: ScrollConfiguration(
              behavior: DisableScrollGlow(),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: LayoutBox(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  details,
                                  style: TextStyle(
                                    color: AppColor.title,
                                    height: 1.6,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}