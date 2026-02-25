import 'dart:async';
import 'dart:convert';

import '../utils/toast.dart';
import 'api.dart';


class UnipayApi {

  /*static Future<String?> createPayData({
    required int paymentMethodID,
    required String paymentURL,
    required String orderDesc,
    required int totalAmount,
  }) async {
    var res = await Api().post(
      path: paymentURL,
      payload: {
        'paymentMethodID': paymentMethodID,
        'orderDesc': orderDesc,
        'totalAmount': totalAmount,
      },
    );
    if (res?.success ?? false) {
      //AppToast.success(res?.message ?? '');
      return res!.data!['payData'];
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }*/

  static Future<Map<String, dynamic>?> createPayData({
    required String paymentURL,
    required Map<String, dynamic> payload
  }) async {
    var res = await Api().post(
      path: paymentURL,
      payload: payload,
    );
    if (res?.success ?? false) {
      //AppToast.success(res?.message ?? '');
      return res!.data!;
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }



}
