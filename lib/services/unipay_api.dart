import 'dart:async';
import 'dart:convert';

import '../utils/toast.dart';
import 'api_mem.dart';


class UnipayApi {

  static Future<String?> createPayData({
    required int paymentMethodID,
    required String paymentURL,
    required String orderDesc,
    required int totalAmount,
  }) async {
    var res = await api_mem().post(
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
  }

}
