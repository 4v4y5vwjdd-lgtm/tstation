import 'dart:convert';

import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../../../services/api.dart';
import '../../../utils/toast.dart';

final Logger _logger = GetIt.instance.get<Logger>();
class MysteryFavoritesApi{
  static const String _basePath = '/api/mystery_favorites';
  static const String _favoritesPath = '$_basePath/favorites';
  static const String _removeFavoritesPath = '$_basePath/removeFavorites';
  static const String _checkFavoritesPath = '$_basePath/check';

  static Future<bool> checkFavorites({required int mysteryId}) async{
    final res = await Api().get(path: '$_checkFavoritesPath/$mysteryId');
    if(res?.success ?? false){
      return res?.data!['favorite'] as bool;
    }
    throw Exception('Check Favorites Error');
  }

  static Future<void> favorites({required int mysteryId}) async{
    final res = await Api().get(path: '$_favoritesPath/$mysteryId');
    if(res?.success ?? false){
      AppToast.success('收藏成功');
    }else{
      AppToast.alert('收藏失敗');
      _logger.e(res?.message);
    }
  }

  static Future<void> removeFavorites({required int mysteryId})async{
    final res = await Api().delete(path: '$_removeFavoritesPath/$mysteryId');
    if(res?.success ?? false){
      AppToast.success('取消收藏成功');
    }else{
      AppToast.success('取消收藏失敗');
      _logger.e(res?.message);
    }
  }
  static Future<List<Map<String, dynamic>>> fetchFavorites() async {
    try {
      var res = await Api().get(
        path: '/api/mystery_favorites/getFavorites',
      );
      if (res?.success ?? false) {
        return List<Map<String, dynamic>>.from(json.decode(res?.data!['favorites']['mystery_ids']));
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  static Future<bool> massRemoveFavorites({required List<String> ids}) async {
    try {
      List<int> idList = ids.map<int>((e) => int.parse(e)).toList();
      var res = await Api().delete(
        path: '/api/mystery_favorites/favorites',
        payload: {
          'ids':idList
        }
      );
      if (res?.success ?? false) {
        AppToast.success(res!.message);
        return true;
      } else {
        return false;
      }
    } catch (e) {
      _logger.e(e.toString(), error: e);
      return false;
    }
  }
}