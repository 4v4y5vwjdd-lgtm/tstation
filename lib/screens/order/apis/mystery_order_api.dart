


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