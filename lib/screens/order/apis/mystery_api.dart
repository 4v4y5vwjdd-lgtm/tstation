
import '../../../services/api.dart';

typedef  RequestBody = Map<String, dynamic>;
/// 处理盲盒相关的API
class MysteryApi {

  /// *
  /// 发布盲盒任务
  /// post mystery boxes Deal
  Future<int> postDeal(RequestBody body) {
    const path = '/api/mystery_order';
    return  _requestMysteryDeal(path, body);
  }

  /// 保存到草稿
  /// save to draft
  Future<int> draftDeal(RequestBody body) {
    const path  = '/api/mystery_order/draft';
    return  _requestMysteryDeal(path, body);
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

}
