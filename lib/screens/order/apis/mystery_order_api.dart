


import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../../../config/definition.dart';
import '../../../enums/mystery_order_status.dart';
import '../../../enums/sort_options.dart';
import '../../../models/filter_options.dart';
import '../../../models/mystery_applicant.dart';
import '../../../models/mystery_not_complete.dart';
import '../../../models/mystery_order.dart';
import '../../../models/paginated_data.dart';
import '../../../services/api.dart';
import '../../../utils/toast.dart';
import 'mystery_api.dart';


class MysteryOrderApi{


  static const _basePath = 'api/mystery_order';
  static const _applyPath = '$_basePath/apply';
  static const _getApplicantsPath = '$_basePath/applicants';
  static const _acceptPath = '$_basePath/accept/';
  static const _getOrdersPath = '$_basePath/orders';
  static const _getMyOrdersByStatusPath = '$_basePath/myOrders';
  static const _getAcceptOrderPath = '$_basePath/orders/accept';
  static const _getFailedOrderPath = '$_basePath/orders/failed';
  static const _finishedPath = '$_basePath/finished';
  static const _doExecutingPath = '$_basePath/doExecuting';
  static const _settledPath = '$_basePath/settle';
  static const _getStatusCountPath = '$_basePath/getStatusCount';
  static const _getReceivedOrderStatusCountPath = '$_basePath/getReceivedOrderStatusCount';
  static const _submitDisputePath = '$_basePath/submitDispute';
  static const _cancelApplyPath = '$_basePath/cancelApply';
  static const _getOrderById = '$_basePath/order';
  static const _cancelOrderPath = '$_basePath/cancelOrder';
  static const _doReminderPath = '$_basePath/reminder';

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
      int mysteryId, int statusId, int page, FilterOptions filter) async {
    final request = {
      'page':page.toString(),
    };
    if(filter.serviceType != null){
      request['server_id'] = filter.serviceType!.id.toString();
    }
    if(filter.applicantType != null){
      request['applicant_type_id'] = filter.applicantType!.id.toString();
    }
    var res = await Api().get(
      path:'$_getApplicantsPath/$statusId/$mysteryId',
      queries:request,
    );
    if (res?.success ?? false) {

      return PaginatedData.fromDealResponse(res!.data!['orders'], [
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
      path:'$_getOrdersPath/${status.id}',
      queries:request,
    );
    if (res?.success ?? false) {

      return PaginatedData.fromDealResponse(res!.data!['orders'], [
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
  {required MysteryOrderStatus status, required int page, String? sort,}) async{

    final request = {
      'page':page.toString(),
    };
    if(sort != null){
      request['sort'] = sort;
    }
    var res = await Api().get(
      path:'$_getMyOrdersByStatusPath/${status.id}',
      queries:request,
    );
    if (res?.success ?? false) {
      return PaginatedData.fromDealResponse(res!.data!['orders'], [
        for (var mysteryOrder in res.data!['orders']['data'])
          MysteryOrder.fromJson(mysteryOrder)
      ]);
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }

  // 获取我发布的已完成的盲盒
  static Future<PaginatedData<List<MysteryOrder>>?> getCompletedMysteryOrders(
      {required int page, required int userId}) async{

    final request = {
      'page':page.toString(),
      'user_id': userId.toString()
    };

    var res = await Api().get(
      path:_getAcceptOrderPath,
      queries:request,
    );
    if (res?.success ?? false) {
      return PaginatedData.fromDealResponse(res!.data!['orders'], [
        for (var mysteryOrder in res.data!['orders']['data'])
          MysteryOrder.fromJson(mysteryOrder)
      ]);
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }
  // 获取我发布的已失败的盲盒
  static Future<PaginatedData<List<MysteryOrder>>?> getFailedMysteryOrders(
      {required int page, required int userId}) async{

    final request = {
      'page':page.toString(),
      'user_id': userId.toString()
    };

    var res = await Api().get(
      path:_getFailedOrderPath,
      queries:request,
    );
    if (res?.success ?? false) {
      return PaginatedData.fromDealResponse(res!.data!['orders'], [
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

    return MysteryOrder.fromJson(res.data!['order']);
  }

  // 进行中 ---> 待确认
  static Future<MysteryOrder?> finished({required int orderId, required String completedRemark, String? image}) async{
    final queries = {
      'order_id': orderId,
      'completed_remark': completedRemark,
      'image': image
    };
    var res = await Api().post(path: _finishedPath, payload: queries);
    if(res == null || !res.success) return null;

    return MysteryOrder.fromJson(res.data!['order']);
  }

  // 从待执行到执行中的状态
  static Future<MysteryOrder?> doExecuting({required int orderId}) async{
    var res = await Api().get(path: '$_doExecutingPath/$orderId');
    if(res == null || !res.success) return null;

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
      return result;
    }else{
      throw Exception(res?.message);
    }
  }

  // 获取用户订单的各个状态的盲盒数量
  static Future<Map<MysteryOrderStatus, int>> getReceivedOrderStatusCount()async{
    final res = await Api().get(path: _getReceivedOrderStatusCountPath);
    if(res?.success ?? false){
      final counts = res!.data!['counts'] as Map<String, dynamic>? ?? {};

      final result = counts.map((key, value) =>
          MapEntry(MysteryOrderStatus.fromId(int.parse(key)), value as int)
      );
      return result;
    }else{
      throw Exception(res?.message);
    }
  }

  // 获取所有我申请的订单
  static Future<PaginatedData<List<MysteryOrder>>?> getMyAppliedOrders(
      {required int page}) async{

    final request = {
      'page':page.toString(),
    };
    var res = await Api().get(
      path:_getOrdersPath,
      queries:request,
    );
    if (res?.success ?? false) {
      return PaginatedData.fromDealResponse(res!.data!['orders'], [
        for (var mysteryOrder in res.data!['orders']['data'])
          MysteryOrder.fromJson(mysteryOrder)
      ]);
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }

  // 发起争议
  static Future<MysteryNotComplete?> notCompletedOrder({
    required int id,
    String? comment,
    required String reasonId,
  }) async {
    var res = await Api().post(path: _submitDisputePath, payload: {
      'id': id,
      'comment': comment,
      'reason_id': reasonId,
    });
    if (res?.success ?? false) {
      AppToast.success(res?.message ?? '');
      return MysteryNotComplete.fromJson(res!.data!);
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }

  // 取消申请
  static Future<MysteryOrder> cancelApply({required int orderId})async{
    final res = await Api().get(path: '$_cancelApplyPath/$orderId');
    if(res?.success ?? false){
      return MysteryOrder.fromJson(res!.data!['order']);
    }else{
      throw Exception(res?.message ?? '');
    }
  }

  // 取消订单
  static Future<MysteryOrder> cancelOrder(
      {required int orderId, String? comment, required String reasonId}) async {
    final payload = {
      'order_id': orderId,
      'comment': comment,
      'reason': reasonId
    };
    final res = await Api().post(path: _cancelOrderPath, payload: payload);
    if (res?.success ?? false) {
      return MysteryOrder.fromJson(res!.data!['order']);
    } else {
      throw Exception(res?.message ?? '');
    }
  }

  static Future<PaginatedData<List<MysteryApplicant>>?> getApplicantsData(
      {required int page, required int dealId, SortOption? option}) async{

    final request = {
      'page':page.toString(),
      'country_code': AppLocalization.currentCountryCode,
      if(option != null) 'sort':option.name
    };
    var res = await Api().get(
      path:'/api/mystery_order/getApplicantsData/$dealId',
      queries:request,
    );
    if (res?.success ?? false) {
      GetIt.instance.get<Logger>().i(res!.data!);
      return PaginatedData.fromDealResponse(res!.data!, [
        for (var mysteryApplicant in res.data!['data'])
          MysteryApplicant.fromJson(mysteryApplicant)
      ]);
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }

  static Future<MysteryOrder> getOrderById({required int orderId})async{
    final res = await Api().get(path: '$_getOrderById/$orderId');
    if(res?.success ?? false){
      return MysteryOrder.fromJson(res!.data!['order']);
    }else{
      throw Exception(res?.message ?? '');
    }
  }
  static Future<String> doReminder({required int orderId})async{
    final res = await Api().get(path: '$_doReminderPath/$orderId');
    return res?.message ?? '';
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