import '../../../models/mystery_not_complete.dart';
import '../../../services/api.dart';
import '../../../utils/toast.dart';

class MysteryDebateApi{
  static const _basePath = '/api/mystery_debate';
  static const _getDebatePath = '$_basePath/getMysteryDebate';
  static const _replyPath = '$_basePath/reply';

  static Future<MysteryNotComplete> getDebate({required int orderId}) async{
    var res = await Api().get(path: '$_getDebatePath/$orderId');
    if (res?.success ?? false) {
      return MysteryNotComplete.fromJson(res!.data!['debate']);
    }else{
      throw Exception(res?.message);
    }
  }

  static Future<MysteryNotComplete> reply(
      {required int orderId,
        required int agree,
        String? response,
        String? password,
        List<String>? responseImagesBase64}) async {
    final payload = <String, dynamic>{
      'id': orderId.toString(),
      'agree': agree.toString(),
    };
    if (response != null) {
      payload['response'] = response;
    }
    if (password != null) {
      payload['password'] = password;
    }
    if (responseImagesBase64 != null && responseImagesBase64.isNotEmpty) {
      payload['response_images'] = responseImagesBase64;
    }
    final res = await Api().post(path: _replyPath, payload: payload);
    if (res?.success ?? false) {
      AppToast.success(res?.message ?? '');
      return MysteryNotComplete.fromJson(res!.data!['debate']);
    } else {
      throw Exception(res?.message);
    }
  }
}