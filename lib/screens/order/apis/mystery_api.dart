
import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../../../config/definition.dart';
import '../../../enums/mystery_deal_status.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_count_model.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/zone_category.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../services/api.dart';
import '../../../utils/toast.dart';

typedef  RequestBody = Map<String, dynamic>;
final _logger =  GetIt.instance.get<Logger>();
/// 处理盲盒相关的API
class MysteryApi {
  static const _basePath = '/api/mystery';
  static const _draftPath  = '$_basePath/draft';
  static const _postPath = _basePath;
  static const _getDealsPath = '$_basePath/deals';
  static const _updateDealsPath = '$_basePath/update';
  static const _deleteDealPath = '$_basePath/delete/';
  static const _publishDealPath = '$_basePath/publish';
  static const _closeDealPath = '$_basePath/close';
  static const _unpublishPath = '$_basePath/unpublish/';
  static const _allPublishedPath = '$_basePath/all';
  static const _getMysteryDetailsPath= '$_basePath/mysteryDetails';
  static const _getMyDealsPath = '$_basePath/getMyDeals';
  static const _getDealByIdPath = '$_basePath/getMysteryDealById';
  static const _checkLimitPath = '$_basePath/check-limit';
  static const _hasMysteryPath = '$_basePath/hasMystery';
  static const _detailsByMysteryId = '$_basePath/mysteryByMysteryId';
  static const _reportMysteryPath = '/api/report/mystery';
  static const _searchPath = '$_basePath/mysteryDeals';
  static const _allCountsPath = '$_basePath/all-status-count';
  static const _categoriesPath = '$_basePath/categories';

  static Future<List<ZoneCategory>> listCategories() async {
    try {
      final res = await Api().get(path: _categoriesPath);
      if (res?.success ?? false) {
        final raw = res!.data!['categories'];
        if (raw is! List) return [];
        return [
          for (final e in raw)
            if (e is Map &&
                ((Map<String, dynamic>.from(e)['active'] as num?)?.toInt() ?? 1) != 0)
              ZoneCategory.fromJson(Map<String, dynamic>.from(e)),
        ];
      }
    } catch (_) {}
    return [];
  }

  /// *
  /// 发布盲盒任务
  /// post mystery boxes Deal
  static Future<int> postDeal(RequestBody body) async {
    body['country_code'] = AppLocalization.currentCountryCode;
    final id = await _requestMysteryDeal(_postPath, body);
    await GetIt.instance.get<User>().touchQualifiedWindowStartIfNeeded();
    return id;
  }

  /// 保存到草稿
  /// save to draft
  static Future<int> draftDeal(RequestBody body) {
    body['country_code'] = AppLocalization.currentCountryCode;
    return  _requestMysteryDeal(_draftPath, body);
  }

  static Future<int> _requestMysteryDeal(String path, RequestBody body) async{
    final res = await Api().post(
      path: path,
      payload: body,
    );
    if(res == null || !res.success){
      throw Exception('error');
    }
    return res.data!['mysteryDeal']['id'];
  }

  static Future<PaginatedData<List<MysteryDeal>>?> getDealsByStatus( {
    required MysteryDealStatus status, required int page}) async{
    Map<String, String?> queries = {
      'status': status.id.toString(),
      'page': page.toString()
    };
    var res = await Api().get(
      path: _getDealsPath,
      queries: queries,
    );
    if(res?.success ?? false){
      // GetIt.instance.get<Logger>().d(res!.data!['mysteryDeals']);
      return PaginatedData.fromDealResponse(res!.data!['mysteryDeals'],
          [for (var mysteryOrder in res.data!['mysteryDeals']['data']) MysteryDeal.fromJson(mysteryOrder)]
      );
    }else{
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }

  // 更新草稿
  Future<int?> updateDeals({
    required int id,
    required RequestBody requestBody,
  }) async {
    requestBody['id'] = id;
    return _requestMysteryDeal(_updateDealsPath, requestBody);
  }

  Future<void> deleteDeals({required int id}) async{
    var res = await Api().delete(path: _deleteDealPath + id.toString());

    if(res?.success ?? false){
      /*AppToast.success(res?.message ?? '');*/
    }else{
      // AppToast.alert(res?.message ?? '');
    }
  }

  // 从草稿发布
  static Future<MysteryDeal> publishDeal(RequestBody request) async{
    var res = await Api().post(path: _publishDealPath, payload: request);
    if(!(res?.success ?? false)){
      // AppToast.alert(res?.message ?? '');
      throw Exception(res?.message);
    }else{
      await GetIt.instance.get<User>().touchQualifiedWindowStartIfNeeded();
      final deal = MysteryDeal.fromJson(res!.data!['mysteryDeal']);
      return deal;
    }
  }

  Future<void> closeDeal({
    required int id,
    required String password}) async{
    RequestBody body = {
      'id': id,
      'password': password
    };
    var res = await Api().post(
      path: _closeDealPath,
      payload: body,
    );
    if (res?.success ?? false) {
      // AppToast.success(res?.message ?? '');
    } else {
      throw Exception(res?.message);
    }
  }
  // 取消发布状态
  Future<bool> unpublishDeal(BuildContext context, {required int id}) async{
    var res = await Api().get(path: _unpublishPath + id.toString());
    if(!(res?.success ?? false)){
      final msg = (res != null && res.message.trim().isNotEmpty)
          ? res.message
          : L10n.of(context)!.unknownError;
      AppToast.alert(msg);
      return false;
    }else{
      if(context.mounted) {
        AppToast.success(L10n.of(context)!.unpublished);
      }
      return true;
    }
  }


  static Future<PaginatedData<List<MysteryDeal>>?> getAllPublished({required int page}) async{
    final body = {
      'page':page.toString(),
      'random_seed': Global.globalSeed.toString()
    };
    var res = await Api().get(path: _allPublishedPath, queries: body);
    if(res?.success ?? false){
      return PaginatedData.fromDealResponse(res!.data!['mysteryDeals'],
          [for (var mysteryOrder in res.data!['mysteryDeals']['data']) MysteryDeal.fromJson(mysteryOrder)]
      );
    }else{
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }

  static Future<MysteryDeal?> getMysteryDetails({required int id}) async {
    final res = await Api().get(path: '$_getMysteryDetailsPath/$id');
    if (res?.success ?? false) {
      // GetIt.instance.get<Logger>().d(res!.data!['mysteryDeal']);
      return MysteryDeal.fromJson(res!.data!['mysteryDeal']);
    }
    return null;
  }
  static Future<MysteryDeal?> hasMystery() async {
    final res = await Api().get(path: _hasMysteryPath);
    if (res?.success ?? false) {
      // GetIt.instance.get<Logger>().d(res!.data!['mysteryDeal']);
      if(res!.data!['mysteryDeal'] == null) return null;
      return MysteryDeal.fromJson(res!.data!['mysteryDeal']);
    }
    return null;
  }

  // 获取所有我的盲盒
  static Future<PaginatedData<List<MysteryDeal>>?> getMyMysteryDeals({required int page}) async{
    final body = {
      'page':page.toString()
    };
    var res = await Api().get(path: _getMyDealsPath, queries: body);
    if(res?.success ?? false){
      return PaginatedData.fromDealResponse(res!.data!['mysteryDeals'],
          [for (var mysteryOrder in res.data!['mysteryDeals']['data']) MysteryDeal.fromJson(mysteryOrder)]
      );
    }else{
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }

  static Future<MysteryDeal> getDealById({required int id}) async{
    var res = await Api().get(path: '$_getDealByIdPath/$id');
    if (res?.success ?? false) {
      // GetIt.instance.get<Logger>().d(res!.data!['mysteryDeal']);
      return MysteryDeal.fromJson(res!.data!['mysteryDeal']);
    }else{
      throw Exception(res?.message);
    }
  }

  static Future<MysteryDeal> getDealByMysteryId({required String id}) async{
    var res = await Api().get(path: '$_detailsByMysteryId/$id');
    if (res?.success ?? false) {
      // GetIt.instance.get<Logger>().d(res!.data!['mysteryDeal']);
      return MysteryDeal.fromJson(res!.data!['mysteryDeal']);
    }else{
      throw Exception(res?.message);
    }
  }

  static Future<DealResponse?> checkLimit() async{
    return await Api().get(path: _checkLimitPath);
  }

  // 根据id列表获取mysteryDeal
  static Future<PaginatedData<List<MysteryDeal>>?> getDealsByIds( {
    required List<dynamic> ids, required int page}) async{
    Map<String, dynamic> payload = {
      'ids': ids,
      'page': page
    };
    var res = await Api().post(
      path: '$_getDealsPath/ids',
      payload: payload,
    );
    if(res?.success ?? false){
      // GetIt.instance.get<Logger>().d(res!.data!['mysteryDeals']);
      return PaginatedData.fromDealResponse(res!.data!['mysteryDeals'],
          [for (var mysteryOrder in res.data!['mysteryDeals']['data']) MysteryDeal.fromJson(mysteryOrder)]
      );
    }else{
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }

  static Future<PaginatedData<List<MysteryDeal>>?> search({
    Map<String, String?>? query,
  }) async {
    var res = await Api().get(path: _searchPath, queries: query);
    if (res == null) return null;
    final payload = res.data!['mysteryDeals'];
    final items = <MysteryDeal>[
      for (final deal in payload['data'] as List)
        MysteryDeal.fromJson(Map<String, dynamic>.from(deal as Map)),
    ];
    return PaginatedData.fromDealResponse(payload, items);
  }


  static Future<bool> reportMystery({
    required int id,
    int? userId,
    String? comment,
    required List<int> reasons,
    List<String>? images,
  }) async {
    try {
      var res = await Api().post(path:_reportMysteryPath, payload: {
        'id': id,
        'reporter_id': userId,
        'comment': comment,
        'reasons': reasons,
        'images': images,
      });
      if (res?.success ?? false) {
        AppToast.success(res?.message ?? '');
        return true;
      } else {
        AppToast.alert(res?.message ?? '');
        return false;
      }
    } on TimeoutException catch (_) {
      AppToast.alert('Timeout');
      return false;
    }
  }

  static Future<MysteryCountModel> getAllStatusCount() async {
    try {
      final res = await Api().get(path: _allCountsPath);
      return MysteryCountModel.fromJson(res?.data);
    } catch (e) {
      _logger.e(e.toString(), error: e);
      return MysteryCountModel(
          dealCounts: {}, orderCounts: {}, receivedCounts: {});
    }
  }
}
