import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../config/definition.dart';
import '../../main.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../../services/api.dart';
import '../common.dart';
import '../misc.dart';
import '../toast.dart';
import 'deep_link_handler.dart';

class MPLinkHandler extends DeepLinkHandler{
  @override
  bool canHandle(Uri uri) => uri.host == 'mp';

  @override
  Future<void> handle(String path) async{
    final jbjNo = path.split('/').last;
    final context = navigatorKey.currentContext;
    if(context == null || (!context.mounted))return;
    try{
      // context.loaderOverlay.show();
      final res = await Api().get(path: 'api/user/refer/$jbjNo');
      if(res?.success ?? false){
        final refer = res!.data;
        if(refer == null)return;
        getIt.get<Logger>().i(refer);
        final referCode = refer['refer_code'];
        final referNumber = refer['refer_phone'];
        // await waitUntil(() => (Global.settings['terms_conditions_title'] != null) && (Global.settings['privacy_policy_title'] != null));
        if(!context.mounted) return;
        pushScreen(context, AuthenticationScreen(referralCode: referCode.toString(), referralNumber: referNumber,));
      }
    }catch(e, s){
      getIt.get<Logger>().e(e, stackTrace: s);
      if(!context.mounted) return;
      pushScreen(context, AuthenticationScreen());
    }finally{
      // if(context.mounted) context.loaderOverlay.hide();
    }
  }

}