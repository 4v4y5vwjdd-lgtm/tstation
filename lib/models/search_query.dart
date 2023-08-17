import 'package:flutter/material.dart';

import 'package:geolocator/geolocator.dart';

import 'package:deal/enums/sorting_order.dart';

import '../screens/search/enums/sporting_option.dart';
import '../widgets/category/components/category_option.dart';

class SearchQuery {
  final Position? position;
  final String? placeId;
  Map<SortingOption, SortingOrder>? sortingOptions;
  final List<CategoryOption>? categories;
  final RangeValues? priceRange;
  final double? radius;
  final String? keyword;

  SearchQuery({
    this.placeId,
    this.sortingOptions,
    this.categories,
    this.priceRange,
    this.radius,
    this.keyword,
    this.position,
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
    }
      ..addEntries({
        for (var e in categories ?? [])
          'categories[]': '${e.type.queryText},${e.id}'
      }.entries)
      ..removeWhere(
          (key, value) => value == null || value.isEmpty || value == 'NONE');
  }

  SearchQuery copyWith({
    Position? position,
    String? placeId,
    Map<SortingOption, SortingOrder>? sortingOptions,
    List<CategoryOption>? categories,
    RangeValues? priceRange,
    double? radius,
    String? keyword,
  }) {
    return SearchQuery(
        position: position ?? this.position,
        placeId: placeId ?? this.placeId,
        sortingOptions: sortingOptions ?? this.sortingOptions,
        categories: categories ?? this.categories,
        priceRange: priceRange ?? this.priceRange,
        radius: radius ?? this.radius,
        keyword: keyword ?? this.keyword);
  }
}
