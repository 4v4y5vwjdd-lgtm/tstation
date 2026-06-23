import '../../../services/api.dart';

class ListingBlindBoxSummary {
  const ListingBlindBoxSummary({
    required this.approvedListingCount,
    required this.passedLevels,
    required this.totalLevels,
    required this.hasPendingDraw,
    this.nextDrawLevel,
  });

  final int approvedListingCount;
  final int passedLevels;
  final int totalLevels;
  final bool hasPendingDraw;
  final int? nextDrawLevel;

  bool get isAllCleared => passedLevels >= totalLevels;

  ListingBlindBoxBannerAction get bannerAction {
    if (isAllCleared) return ListingBlindBoxBannerAction.allCleared;
    if (hasPendingDraw) return ListingBlindBoxBannerAction.goDraw;
    return ListingBlindBoxBannerAction.inProgress;
  }

  factory ListingBlindBoxSummary.fromJson(Map<String, dynamic> json) {
    return ListingBlindBoxSummary(
      approvedListingCount: json['approved_listing_count'] as int? ?? 0,
      passedLevels: json['passed_levels'] as int? ?? 0,
      totalLevels: json['total_levels'] as int? ?? 10,
      hasPendingDraw: json['has_pending_draw'] as bool? ?? false,
      nextDrawLevel: json['next_draw_level'] as int?,
    );
  }

  static const empty = ListingBlindBoxSummary(
    approvedListingCount: 0,
    passedLevels: 0,
    totalLevels: 10,
    hasPendingDraw: false,
  );

  static Future<ListingBlindBoxSummary?> fetch() async {
    final res = await Api().get(path: 'api/user/listing-blind-box');
    if (res?.success != true || res?.data == null) {
      return null;
    }
    return ListingBlindBoxSummary.fromJson(
      Map<String, dynamic>.from(res!.data! as Map),
    );
  }

  static Future<String?> launchUrl() async {
    final res = await Api().post(path: 'api/user/listing-blind-box/launch');
    if (res?.success != true || res?.data == null) {
      return null;
    }
    return res!.data!['url'] as String?;
  }
}

enum ListingBlindBoxBannerAction { goDraw, inProgress, allCleared }
