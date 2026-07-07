import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../models/paginated_data.dart';
import '../models/partner.dart';
import '../services/api.dart';
final logger = GetIt.instance.get<Logger>();
class BlockRepository{
  static Future<PaginatedData<List<Partner>>?> index({required int page})async{
    final queries = {
      'page': page.toString()
    };
    final res = await Api().get(path: 'api/blocks', queries: queries);
    if(res?.success ?? false){
      return PaginatedData.fromDealResponse(
        res!.data!['blocks'],
        [for (var order in res.data!['blocks']['data']) Partner.fromJson(order['blocked_user'])],
      );
    }
    return null;
  }
  static Future<bool> block(int userId)async{
    final res = await Api().post(path: 'api/blocks/block', payload: {'blocked_user_id': userId});
    return res?.success ?? false;
  }
  static Future<bool> unblock(int userId)async{
    final res = await Api().post(path: 'api/blocks/unblock', payload: {'blocked_user_id': userId});
    return res?.success ?? false;
  }
}