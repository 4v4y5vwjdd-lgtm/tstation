import 'package:flutter/material.dart';

import 'package:geolocator/geolocator.dart';

import '../enums/order_status.dart';
import '../enums/sorting_order.dart';
import '../screens/search/enums/sporting_option.dart';
import '../widgets/category/components/category_option.dart';

import 'optional.dart';

class SearchQuery {
  final Position? position;
  final String? placeId;
  Map<SortingOption, SortingOrder>? sortingOptions;
  final List<CategoryOption>? categories;
  final RangeValues? priceRange;
  final double? radius;
  final String? keyword;
  final OrderStatus? status;

  SearchQuery({
    this.placeId,
    this.sortingOptions,
    this.categories,
    this.priceRange,
    this.radius,
    this.keyword,
    this.position,
    this.status,
  });

  Map<String, String?> toQuery() {
    return {
      'pos_lat': position?.latitude.toString(),
      'pos_lng': position?.longitude.toString(),
      'place_id': placeId,
      'sort_price': sortingOptions?[SortingOption.price]?.queryText,
      'sort_distance': sortingOptions?[SortingOption.distance]?.queryText,
      'sort_time': sortingOptions?[SortingOption.time]?.queryText,
      'radius': radius.toString(),
      'prange_from': priceRange?.start.toString(),
      'prange_to': priceRange?.end.toString(),
      'keywords': keyword,
      'status': status?.id.toString()
    }
      ..addEntries({
        for (var e in categories ?? [])
          'categories[]': '${e.type.queryText},${e.id}'
      }.entries)
      ..removeWhere(
          (key, value) => value == null || value.isEmpty || value == 'NONE');
  }

  SearchQuery copyWith({
    Optional<Position>? position,
    Optional<String>? placeId,
    Optional<Map<SortingOption, SortingOrder>>? sortingOptions,
    Optional<List<CategoryOption>>? categories,
    Optional<RangeValues>? priceRange,
    Optional<double>? radius,
    Optional<String>? keyword,
    Optional<OrderStatus>? status,
  }) {
    return SearchQuery(
      position: position == null ? this.position : position.value,
      placeId: placeId == null ? this.placeId : placeId.value,
      sortingOptions:
          sortingOptions == null ? this.sortingOptions : sortingOptions.value,
      categories: categories == null ? this.categories : categories.value,
      priceRange: priceRange == null ? this.priceRange : priceRange.value,
      radius: radius == null ? this.radius : radius.value,
      keyword: keyword == null ? this.keyword : keyword.value,
      status: status == null ? this.status : status.value,
    );
  }
}
