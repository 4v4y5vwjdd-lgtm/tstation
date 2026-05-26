import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:path/path.dart';
import 'package:provider/provider.dart';

import '../../../config/definition.dart';
import '../../../enums/account_settings.dart';
import '../../../l10n/l10n.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../utils/common.dart';
import '../../../utils/order_route_helper.dart';
import '../../../widgets/composes/expand_info_text.dart';
import '../../../widgets/screen/plan_select_page.dart';
import '../../authentication/authentication_screen.dart';
import '../../settings/info_edit/phone_number_change_screen.dart';
import '../widget/product_screen.dart';
import 'user_provider.dart';
import 'username_edit_screen.dart';

class UserInfoCard extends StatelessWidget {
  const UserInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MineProvider>();
    final user = getIt.get<User>();
    final t = L10n.of(context)!;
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
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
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
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text.rich(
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
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>
                                    UsernameEditScreen(
                                        fieldType: AccountSettings.username),
                              ),
                            );
                          },
                          icon: Icon(
                            Icons.edit,
                            color: AppColor.primary,
                            size: 20,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),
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
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed:()=> OrderRouteHelper.navigateToTimeTradingRegistration(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              child: Text(
                user.hasMembership ? L10n.of(context)!.myTimeTrading : L10n.of(context)!
                    .activateTimeTradingAccount,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment:
            MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(provider.sellingCount.toString(), t.publishing),
              _buildStatItem(provider.soldCount.toString(), t.soldOut),
              _buildStatItem(provider.offShelfCount.toString(), t.delisted),
            ],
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

  void onPost(BuildContext context) {
    pushScreen(context, ProductScreen());
  }
}