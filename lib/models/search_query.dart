import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:geolocator/geolocator.dart';

import '../config/definition.dart';
import '../enums/order_status.dart';
import '../enums/sorting_order.dart';
import '../screens/search/enums/sorting_option.dart';
import '../widgets/category/components/category_option.dart';

import 'optional.dart';
import 'tag.dart';

class SearchQuery {
  final Position? position;
  final String? googleMapId;
  Map<SortingOption, SortingOrder>? sortingOptions;
  final List<CategoryOption>? categories;
  final List<Tag>? tags;
  final RangeValues? priceRange;
  final double? radius;
  final String? keyword;
  final OrderStatus? status;
  final Map<String, dynamic>? address;
  final bool? searchCategory;

  SearchQuery({
    this.googleMapId,
    this.sortingOptions,
    this.categories,
    this.tags,
    this.priceRange,
    this.radius,
    this.keyword,
    this.position,
    this.status,
    this.address,
    this.searchCategory,
  });

  Map<String, String?> toQuery() {
    return {
      'pos_lat': position?.latitude.toString(),
      'pos_lng': position?.longitude.toString(),
      'google_map_id': googleMapId,
      'sort_price': sortingOptions?[SortingOption.price]?.queryText,
      'sort_distance': sortingOptions?[SortingOption.distance]?.queryText,
      'sort_time': sortingOptions?[SortingOption.time]?.queryText,
      'radius': radius.toString(),
      'prange_from': priceRange?.start.toString(),
      'prange_to': priceRange?.end.toString(),
      'keywords': keyword,
      'status': status?.id.toString(),
      'categories': categories?.map((e) => jsonEncode('${e.type.queryText},${e.id}')).toList().toString(),
      'tags': jsonEncode(tags?.map((e) => e.text).toList()),
      'address': jsonEncode(address),
      'search_category': (searchCategory ?? false) ? '1' : '0',
      'country_code': AppLocalization.currentCountryCode,
    }..removeWhere((key, value) => value == null || value.isEmpty || value == 'NONE' || value == 'null');
  }

  SearchQuery copyWith({
    Optional<Position>? position,
    Optional<String>? placeId,
    Optional<Map<SortingOption, SortingOrder>>? sortingOptions,
    Optional<List<CategoryOption>>? categories,
    Optional<List<Tag>>? tags,
    Optional<RangeValues>? priceRange,
    Optional<double>? radius,
    Optional<String>? keyword,
    Optional<OrderStatus>? status,
    Optional<Map<String, dynamic>>? address,
    Optional<bool>? searchCategory,
  }) {
    return SearchQuery(
      position: position == null ? this.position : position.value,
      googleMapId: placeId == null ? googleMapId : placeId.value,
      sortingOptions: sortingOptions == null ? this.sortingOptions : sortingOptions.value,
      categories: categories == null ? this.categories : categories.value,
      tags: tags == null ? this.tags : tags.value,
      priceRange: priceRange == null ? this.priceRange : priceRange.value,
      radius: radius == null ? this.radius : radius.value,
      keyword: keyword == null ? this.keyword : keyword.value,
      status: status == null ? this.status : status.value,
      address: address == null ? this.address : address.value,
      searchCategory: searchCategory == null ? this.searchCategory : searchCategory.value,
    );
  }
}
