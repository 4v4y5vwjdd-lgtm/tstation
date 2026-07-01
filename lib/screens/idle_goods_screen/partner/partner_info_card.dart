import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../l10n/l10n.dart';
import '../../../styles/color.dart';
import '../../../utils/common.dart';
import '../widget/idle_profile_verify_badge.dart';
import '../widget/product_screen.dart';
import 'partner_detail_provider.dart';


class PartnerInfoCard extends StatelessWidget {

  const PartnerInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PartnerDetailProvider>();
    final t = L10n.of(context)!;
    final partner = provider.partner;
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
                  backgroundImage: appNetworkImage(partner!.avatar),
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: partner.username == ''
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
                                  text: partner.username,
                                ),
                                WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: IdleProfileVerifyBadge(
                                    isKycConfirmed: partner.isKycConfirmed,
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
                              partner.registerDate,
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
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment:
            MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(provider.sellingCount.toString(), t.publishing),
              _buildStatItem(provider.soldCount.toString(), t.soldOut),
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