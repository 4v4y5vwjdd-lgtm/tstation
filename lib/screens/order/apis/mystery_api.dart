
import 'package:flutter/cupertino.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../../../enums/order_status.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_order.dart';
import '../../../models/paginated_data.dart';
import '../../../services/api.dart';
import '../../../utils/toast.dart';

typedef  RequestBody = Map<String, dynamic>;
final Logger _logger = GetIt.instance.get<Logger>();
/// 处理盲盒相关的API
class MysteryApi {
  static const basePath = '/api/mystery_order';
  static const draftPath  = '$basePath/draft';
  static const postPath = basePath;
  static const getDealsPath = '$basePath/orders';
  static const updateDealsPath = '$basePath/update';
  static const deleteDealPath = '$basePath/delete/';
  static const publishDealPath = '$basePath/publish/';
  static const closeDealPath = '$basePath/close';
  static const unpublishPath = '$basePath/unpublish/';
  static const priceUpdatePath = '$basePath/price-update';
  /// *
  /// 发布盲盒任务
  /// post mystery boxes Deal
  Future<int> postDeal(RequestBody body) {
    return  _requestMysteryDeal(postPath, body);
  }

  /// 保存到草稿
  /// save to draft
  Future<int> draftDeal(RequestBody body) {

    return  _requestMysteryDeal(draftPath, body);
  }

  Future<int> _requestMysteryDeal(String path, RequestBody body) async{
    final res = await Api().post(
      path: path,
      payload: body,
    );
    if(res == null || !res.success){
      throw Exception('error');
    }
    return res.data!['mysteryDeal']['id'];
  }

  Future<PaginatedData<List<MysteryOrder>>?> getDealsByStatus( {
    required OrderStatus status}) async{
    Map<String, String?> queries = {
      'deal_status_id': status.id.toString(),
    };
    var res = await Api().get(
      path: getDealsPath,
      queries: queries,
    );
    if(res?.success ?? false){
      _logger.d(res!.data!['mysteryDeals']);
      return PaginatedData.fromDealResponse(res.data!['mysteryDeals'],
      [for (var mysteryOrder in res.data!['mysteryDeals']['data']) MysteryOrder.fromJson(mysteryOrder)]
      );
    }else{
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }

  Future<int?> updateDeals({
    required int id,
    required RequestBody requestBody,
  }) async {
    requestBody['id'] = id;
    return _requestMysteryDeal(updateDealsPath, requestBody);
  }

  Future<void> deleteDeals({required int id}) async{
    var res = await Api().delete(path: deleteDealPath + id.toString());

    if(res?.success ?? false){
      AppToast.success(res?.message ?? '');
    }else{
      AppToast.alert(res?.message ?? '');
    }
  }

  Future<void> publishDeal(BuildContext context,
  {required int id}) async{
    var res = await Api().get(path: publishDealPath + id.toString());
    if(!(res?.success ?? false)){
      AppToast.alert(res?.message ?? '');
    }else{
      if(context.mounted) {
        AppToast.success(L10n.of(context)!.published);
      }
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
      path: '/api/order/close',
      payload: body,
    );
    if (res?.success ?? false) {
      AppToast.success(res?.message ?? '');
    } else {
      throw Exception(res?.message);
    }
  }

  Future<bool> unpublishDeal(BuildContext context, {required int id}) async{
    var res = await Api().get(path: unpublishPath + id.toString());
    if(!(res?.success ?? false)){
      return false;
    }else{
      if(context.mounted) {
        AppToast.success(L10n.of(context)!.published);
      }
      return true;
    }
  }

  static Future<void> priceUpdate({required int id,
    required double price,
  }) async{
    RequestBody body = {
      'id': id,
      'price': price,
    };
    var res = await  Api().post(path: priceUpdatePath, payload: body);
    if(res?.success ?? false){
      AppToast.success(res?.message ?? '');
    }else{
      AppToast.alert(res?.message ?? '');
    }
  }
}
