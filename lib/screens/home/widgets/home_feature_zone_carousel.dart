import 'package:flutter/material.dart';

import '../../../enums/order_status.dart';
import '../../../enums/sorting_order.dart';
import '../../../l10n/l10n.dart';
import '../../../models/optional.dart';
import '../../../models/search_query.dart';
import '../../../styles/color.dart';
import '../../search/enums/sorting_option.dart';
import '../../search/search_result_screen.dart';
import '../../search/search_screen.dart' show SearchType;

/// 首页公告下方：極速變現 / 王牌專區并排展示，同屏可见无需滑动。
class HomeFeatureZoneCarousel extends StatelessWidget {
  const HomeFeatureZoneCarousel({super.key});

  SearchQuery _baseQuery({bool speedOnly = false, bool promoteOnly = false}) {
    return SearchQuery(
      radius: 0,
      speedOnly: speedOnly,
      promoteOnly: promoteOnly,
      sortingOptions: Map.fromIterable(
        SortingOption.values,
        value: (_) => SortingOrder.none,
      ),
    );
  }

  void _openInstantCash(BuildContext context) {
    final query = _baseQuery(speedOnly: true)
        .copyWith(status: Optional(OrderStatus.dealerApply));
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => SearchResultScreen(
          type: SearchType.speed,
          query: query,
        ),
      ),
    );
  }

  void _openAceZone(BuildContext context) {
    final query = _baseQuery(promoteOnly: true)
        .copyWith(status: Optional(OrderStatus.dealerApply));
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => SearchResultScreen(
          type: SearchType.all,
          query: query,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;
    final cards = [
      _FeatureCardData(
        title: l10n.instantCash,
        subtitle: l10n.homeFeatureInstantCashSubtitle,
        iconAsset: 'assets/images/bolt.png',
        gradient: const LinearGradient(
          colors: [Color(0xFFFDAB5F), Color(0xFFFADC9E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: () => _openInstantCash(context),
      ),
      _FeatureCardData(
        title: l10n.homeFeatureAceZoneTitle,
        subtitle: l10n.homeFeatureAceZoneSubtitle,
        iconAsset: 'assets/images/crown.png',
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6779), Color(0xFFF8D1BF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: () => _openAceZone(context),
      ),
    ];

    return Material(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: _FeatureZoneCard(data: cards[i])),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureCardData {
  const _FeatureCardData({
    required this.title,
    required this.subtitle,
    required this.iconAsset,
    required this.gradient,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String iconAsset;
  final Gradient gradient;
  final VoidCallback onTap;
}

class _FeatureZoneCard extends StatelessWidget {
  const _FeatureZoneCard({required this.data});

  final _FeatureCardData data;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: data.onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration: BoxDecoration(
            gradient: data.gradient,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Image.asset(
                      data.iconAsset,
                      width: 26,
                      height: 26,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        data.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:  TextStyle(
                          color: AppColor.title,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: AppColor.title,
                      size: 18,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Padding(
                  padding: const EdgeInsets.only(left: 0),
                  child: Text(
                    data.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColor.title,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
