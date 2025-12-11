import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../../../services/api.dart';
import '../../../utils/toast.dart';

Logger _logger = GetIt.instance.get<Logger>();

class MysteryFavoritesApi{
  static const String _basePath = '/api/mystery_favorites';
  static const String _favoritesPath = '$_basePath/favorites';
  static const String _removeFavoritesPath = '$_basePath/removeFavorites';
  static const String _checkFavoritesPath = '$_basePath/check';

  static Future<bool> checkFavorites({required int mysteryId}) async{
    final res = await Api().get(path: '$_checkFavoritesPath/$mysteryId');
    if(res?.success ?? false){
      _logger.d(res?.data);
      return res?.data!['favorite'] as bool;
    }
    throw Exception('Check Favorites Error');
  }

  static Future<void> favorites({required int mysteryId}) async{
    final res = await Api().get(path: '$_favoritesPath/$mysteryId');
    if(res?.success ?? false){
      AppToast.success('收藏成功');
      _logger.d(res?.data);
    }else{
      AppToast.alert('收藏失敗');
      _logger.e(res?.message);
    }
  }

  static Future<void> removeFavorites({required int mysteryId})async{
    final res = await Api().delete(path: '$_removeFavoritesPath/$mysteryId');
    if(res?.success ?? false){
      AppToast.success('取消收藏成功');
      _logger.d(res?.data);
    }else{
      AppToast.success('取消收藏失敗');
      _logger.e(res?.message);
    }
  }

}