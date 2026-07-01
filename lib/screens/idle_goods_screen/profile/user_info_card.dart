import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../l10n/l10n.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../utils/common.dart';
import '../../../utils/order_route_helper.dart';
import '../widget/idle_profile_verify_badge.dart';
import 'idle_user_info_screen.dart';
import 'mine_provider.dart';

class UserInfoCard extends StatefulWidget {
  const UserInfoCard({
    super.key,
    this.onPostItem,
  });

  final VoidCallback? onPostItem;

  @override
  State<UserInfoCard> createState() => _UserInfoCardState();
}

class _UserInfoCardState extends State<UserInfoCard> {
  final User _user = GetIt.instance.get<User>();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MineProvider>();
    final t = L10n.of(context)!;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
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
                  backgroundImage: appNetworkImage(_user.avatar),
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: _user.username == ''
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
                                  text: _user.username,
                                ),
                                WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: IdleProfileVerifyBadge(
                                    isKycConfirmed: _user.isKycConfirmed,
                                  ),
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
                        if(!_user.hasMembership)
                          IconButton(
                            onPressed: () async {
                              await pushScreen(context, IdleUserInfoScreen(avaterUrl: _user.avatar));
                              if (context.mounted) {
                                setState(() {});
                              }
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
                              _user.registerDate,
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
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 54,
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: widget.onPostItem,
                    icon: const Icon(Icons.add),
                    label: Text(
                      t.postItem,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: AppColor.secondary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () =>
                        OrderRouteHelper.navigateToTimeTradingRegistration(context),
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: AppColor.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      _user.hasMembership
                          ? t.myTimeTrading
                          : t.activateTimeTradingAccount,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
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
}
