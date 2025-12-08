


import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../../../enums/mystery_order_status.dart';
import '../../../models/mystery_order.dart';
import '../../../models/paginated_data.dart';
import '../../../services/api.dart';
import '../../../utils/toast.dart';
import 'mystery_api.dart';

final _logger = GetIt.instance.get<Logger>();
class MysteryOrderApi{


  static const _basePath = 'api/mystery_order';
  static const _applyPath = '$_basePath/apply';
  static const _getApplicantsPath = '$_basePath/applicants';
  static const _acceptPath = '$_basePath/accept/';
  static const _getOrdersByStatusPath = '$_basePath/orders';
  static const _getMyOrdersByStatusPath = '$_basePath/myOrders';
  static const _finishedPath = '$_basePath/finished';
  static const _doExecutingPath = '$_basePath/doExecuting';
  static const _doDisputePath = '$_basePath/dispute';
  static const _settledPath = '$_basePath/settle';
  static const _getStatusCountPath = '$_basePath/getStatusCount';

  // 申请盲盒
  static Future<bool> apply(RequestBody body) async {
    var res = await Api().post(
      path: _applyPath,
      payload: body,
    );
    if (res == null || !res.success) {
      return false;
    }
    return true;
  }

  // 获取申请者的信息
  static Future<PaginatedData<List<MysteryOrder>>?> getApplicants(
      int mysteryId, int statusId, int page) async {
    final request = {
      'page':page.toString(),
    };
    var res = await Api().get(
      path:'$_getApplicantsPath/$statusId/$mysteryId',
      queries:request,
    );
    if (res?.success ?? false) {
      _logger.d(res!.data!['orders']['data']);
      return PaginatedData.fromDealResponse(res.data!['orders'], [
        for (var mysteryOrder in res.data!['orders']['data'])
          MysteryOrder.fromJson(mysteryOrder)
      ]);
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }

  static Future<bool> acceptById(int id) async{
    var res = await Api().post(path: _acceptPath + id.toString());
    if (res == null || !res.success) {
      return false;
    }
    return true;
  }
// 获取用户发布的所有订单信息(根据状态)
  static Future<PaginatedData<List<MysteryOrder>>?> getOrdersByStatus(
  {required MysteryOrderStatus status,required int page}) async {
    final request = {
      'page':page.toString(),
    };
    var res = await Api().get(
      path:'$_getOrdersByStatusPath/${status.id}',
      queries:request,
    );
    if (res?.success ?? false) {
      _logger.d(res!.data!['orders']['data']);
      return PaginatedData.fromDealResponse(res.data!['orders'], [
        for (var mysteryOrder in res.data!['orders']['data'])
          MysteryOrder.fromJson(mysteryOrder)
      ]);
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }

 // 获取用户申请的所有订单(根据状态)
  static Future<PaginatedData<List<MysteryOrder>>?> getMyOrdersByStatus(
  {required MysteryOrderStatus status, required int page}) async{

    final request = {
      'page':page.toString(),
    };
    var res = await Api().get(
      path:'$_getMyOrdersByStatusPath/${status.id}',
      queries:request,
    );
    if (res?.success ?? false) {
      _logger.d(res!.data!['orders']['data']);
      return PaginatedData.fromDealResponse(res.data!['orders'], [
        for (var mysteryOrder in res.data!['orders']['data'])
          MysteryOrder.fromJson(mysteryOrder)
      ]);
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }
  // 结算订单
  static Future<MysteryOrder?> settled({required int orderId})async{
    var res = await Api().get(path: '$_settledPath/$orderId');
    if(res == null || !res.success) return null;
    _logger.d(res.data!['order']);
    return MysteryOrder.fromJson(res.data!['order']);
  }

  static Future<MysteryOrder?> finished({required int orderId}) async{
    var res = await Api().get(path: '$_finishedPath/$orderId');
    if(res == null || !res.success) return null;
    _logger.d(res.data!['order']);
    return MysteryOrder.fromJson(res.data!['order']);
  }

  // 从待执行到执行中的状态
  static Future<MysteryOrder?> doExecuting({required int orderId}) async{
    var res = await Api().get(path: '$_doExecutingPath/$orderId');
    if(res == null || !res.success) return null;
    _logger.d(res.data!['order']);
    return MysteryOrder.fromJson(res.data!['order']);
  }

  // 有争议
  static Future<MysteryOrder?> doDispute({required int orderId, required String disputeContent})async{
    final body = {
      'dispute_content': disputeContent
    };
    var res = await Api().post(path: '$_doDisputePath/$orderId', payload: body);
    if(res == null || !res.success) return null;
    _logger.d(res.data!['order']);
    return MysteryOrder.fromJson(res.data!['order']);
  }

  // 获取用户申请的各个状态的盲盒数量
  static Future<Map<MysteryOrderStatus, int>> getStatusCount()async{
    final res = await Api().get(path: _getStatusCountPath);
    if(res?.success ?? false){
      final counts = res!.data!['counts'] as Map<String, dynamic>? ?? {};

      final result = counts.map((key, value) =>
          MapEntry(MysteryOrderStatus.fromId(int.parse(key)), value as int)
      );
      _logger.d(result);
      return result;
    }else{
      throw Exception(res?.message);
    }
  }

  static RequestBody makeRequestForApply(
      int mysteryId,
      int applicantId,
      double price,
      int applicantCount,
      String applicationContent,
      int applicantTime,
      int serviceType,
      int applicantType,
      {required String? applicationRequire}) {
    return {
      'mystery_id': mysteryId,
      'applicant_id': applicantId,
      'price': price,
      'applicant_count': applicantCount,
      'application_content': applicationContent,
      'application_require': applicationRequire,
      'applicant_time': applicantTime,
      'service_type': serviceType,
      'applicant_type': applicantType,
    };
  }
}