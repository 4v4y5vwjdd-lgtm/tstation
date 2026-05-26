import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:geolocator/geolocator.dart';

import '../config/definition.dart';
import '../enums/order_status.dart';
import '../enums/sorting_order.dart';
import '../screens/search/enums/distance_filter_option.dart';
import '../screens/search/enums/sorting_option.dart';

import 'optional.dart';
import 'tag.dart';

class SearchQuery {
  final Position? position;
  Map<SortingOption, SortingOrder>? sortingOptions;
  final List<Tag>? tags;
  final RangeValues? priceRange;
  final double? radius;
  final String? keyword;
  final OrderStatus? status;
  final Map<String, dynamic>? address;
  /// 发单人称谓/性别：`title_id`，1 男 2 女；`null` 表示不限。
  final int? publisherTitleId;
  /// 发单人年龄区间（周岁）；`null` 表示不按年龄筛选。
  final RangeValues? publisherAgeRange;
  /// 被动卖单 / 非盲盒专区的 `categories.id`；`null` 表示不按专区筛选。
  final int? dealCategoryId;
  /// 仅筛选極速變現任務單（`deals.speed = 1`）。
  final bool speedOnly;
  /// 仅筛选王牌專區（`promote` 有有效数值）。
  final bool promoteOnly;
  /// 与当前位置相关的距离筛选（离我最近 / 500m / 800m / 1km）。
  final DistanceFilterOption distanceFilter;

  SearchQuery({
    this.sortingOptions,
    this.tags,
    this.priceRange,
    this.radius,
    this.keyword,
    this.position,
    this.status,
    this.address,
    this.publisherTitleId,
    this.publisherAgeRange,
    this.dealCategoryId,
    this.speedOnly = false,
    this.promoteOnly = false,
    this.distanceFilter = DistanceFilterOption.none,
  });

  /// 地区筛选 JSON 含 [address] 的 `country_code` 时优先（如「全中国」），否则用 App 当前国家。
  String? get _effectiveCountryCode {
    final fromAddress = address?['country_code'];
    if (fromAddress != null && fromAddress.toString().isNotEmpty) {
      return fromAddress.toString();
    }
    return AppLocalization.currentCountryCode;
  }

  Map<String, String?> toQuery() {
    return {
      'pos_lat': position?.latitude.toString(),
      'pos_lng': position?.longitude.toString(),
      'sort_price': sortingOptions?[SortingOption.price]?.queryText,
      'sort_distance': _sortDistanceQueryText(),
      'max_distance_m': distanceFilter.maxDistanceMeters?.toString(),
      'sort_time': sortingOptions?[SortingOption.time]?.queryText,
      'radius': radius.toString(),
      'prange_from': priceRange?.start.toString(),
      'prange_to': priceRange?.end.toString(),
      'keywords': keyword,
      'status': status?.id.toString(),
      'tags': jsonEncode(tags?.map((e) => e.text).toList()),
      'address': jsonEncode(address),
      'deal_location_filter':
      (address != null && address!.isNotEmpty) ? '1' : null,
      'country_code': _effectiveCountryCode,
      'publisher_title_id': publisherTitleId?.toString(),
      'publisher_age_min': publisherAgeRange?.start.round().toString(),
      'publisher_age_max': publisherAgeRange?.end.round().toString(),
      'category_id': dealCategoryId?.toString(),
      'speed': speedOnly ? '1' : null,
      'promote_only': promoteOnly ? '1' : null,
    }..removeWhere((key, value) => value == null || value.isEmpty || value == 'NONE' || value == 'null');
  }

  SearchQuery copyWith({
    Optional<Position>? position,
    Optional<String>? placeId,
    Optional<Map<SortingOption, SortingOrder>>? sortingOptions,
    Optional<List<Tag>>? tags,
    Optional<RangeValues>? priceRange,
    Optional<double>? radius,
    Optional<String>? keyword,
    Optional<OrderStatus>? status,
    Optional<Map<String, dynamic>>? address,
    Optional<int?>? publisherTitleId,
    Optional<RangeValues?>? publisherAgeRange,
    Optional<int?>? dealCategoryId,
    Optional<bool>? speedOnly,
    Optional<bool>? promoteOnly,
    Optional<DistanceFilterOption>? distanceFilter,
  }) {
    return SearchQuery(
      position: position == null ? this.position : position.value,
      sortingOptions: sortingOptions == null ? this.sortingOptions : sortingOptions.value,
      tags: tags == null ? this.tags : tags.value,
      priceRange: priceRange == null ? this.priceRange : priceRange.value,
      radius: radius == null ? this.radius : radius.value,
      keyword: keyword == null ? this.keyword : keyword.value,
      status: status == null ? this.status : status.value,
      address: address == null ? this.address : address.value,
      publisherTitleId: publisherTitleId == null ? this.publisherTitleId : publisherTitleId.value,
      publisherAgeRange: publisherAgeRange == null ? this.publisherAgeRange : publisherAgeRange.value,
      dealCategoryId: dealCategoryId == null ? this.dealCategoryId : dealCategoryId.value,
      speedOnly: speedOnly == null ? this.speedOnly : (speedOnly.value ?? false),
      promoteOnly:
      promoteOnly == null ? this.promoteOnly : (promoteOnly.value ?? false),
      distanceFilter: distanceFilter == null
          ? this.distanceFilter
          : (distanceFilter.value ?? DistanceFilterOption.none),
    );
  }

  String? _sortDistanceQueryText() {
    if (distanceFilter == DistanceFilterOption.nearest) {
      return SortingOrder.ascending.queryText;
    }
    final order = sortingOptions?[SortingOption.distance];
    if (order == null || order == SortingOrder.none) {
      return null;
    }
    return order.queryText;
  }

  bool get needsUserPosition =>
      distanceFilter.requiresLocation ||
          (sortingOptions?[SortingOption.distance] != null &&
              sortingOptions![SortingOption.distance] != SortingOrder.none);
}
