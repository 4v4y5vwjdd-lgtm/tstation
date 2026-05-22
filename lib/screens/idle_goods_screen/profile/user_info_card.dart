import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:provider/provider.dart';

import '../../../l10n/l10n.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../utils/common.dart';
import '../../../widgets/composes/expand_info_text.dart';
import '../../authentication/authentication_screen.dart';
import '../widget/product_screen.dart';
import 'user_provider.dart';

class UserInfoCard extends StatelessWidget{
  const UserInfoCard({super.key});
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MineProvider>();
    final user = getIt.get<User>();
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () async {

                },
                child: CircleAvatar(
                  radius: 38,
                  backgroundImage: appNetworkImage(user.avatar),
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: user.username == ''
                    ? const Center(
                  child: CircularProgressIndicator(),
                )
                    : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// 用户名 + 认证
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: user.username,
                          ),
                        ],
                      ),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColor.title,
                        height: 1.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 8),
                    /// 注册时间
                    Row(
                      children: [
                        Text(
                          L10n.of(context)!.register,
                          style: TextStyle(
                            color: AppColor.paragraph,
                            fontSize: 12,
                          ),
                        ),

                        const SizedBox(width: 4),

                        Text(
                          DateFormat('yyyy-MM-dd')
                              .format(
                            DateTime.parse(
                              user.registerDate,
                            ),
                          )
                              .toString(),
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColor.title,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),

                    /// 简介
                    if (user.description != null &&
                        user.description!.isNotEmpty) ...[
                      const SizedBox(height: 10),

                      ExpandableInfoText(text: user.description!)
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment:
            MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(provider.sellingCount.toString(), '发布中'),
              _buildStatItem(provider.soldCount.toString(), '已售出'),
              _buildStatItem(provider.offShelfCount.toString(), '已下架'),
            ],
          ),
          Container(
            margin:
            const EdgeInsets.symmetric(horizontal: 16),
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: ()=> onPost(context),
              icon: const Icon(Icons.add),
              label:  Text(
                '物品发布',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: AppColor.secondary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
  void onPost(BuildContext context){
    pushScreen(context, ProductScreen());
  }

}