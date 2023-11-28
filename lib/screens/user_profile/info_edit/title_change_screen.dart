import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../l10n/l10n.dart';
import '../../../models/user.dart';
import '../../../services/api.dart';
import '../../../styles/color.dart';
import '../../../utils/dialog.dart';
import '../../../utils/exception.dart';
import '../../../utils/fileio.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';
import 'user_info_screen.dart';

GetIt _getIt = GetIt.instance;

class TitleChangeScreen extends StatefulWidget {
  final bool initialValue;
  const TitleChangeScreen({
    super.key,
    required this.initialValue,
  });

  @override
  State<TitleChangeScreen> createState() => _TitleChangeScreenState();
}

class _TitleChangeScreenState extends State<TitleChangeScreen> {
  bool showTitle = false;
  bool _isMale = false;
  final User _user = _getIt.get<User>();

  @override
  void initState() {
    _isMale = widget.initialValue;
    showTitle = _user.showTitle;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          L10n.of(context)!.accSettings,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          SizedBox(
            width: 70,
            child: TextButton(
              onPressed: () async {
                closeKeyboard();
                context.loaderOverlay.show();
                try {
                  var res = await Api().put(
                    path: '/api/user',
                    payload: {
                      'title_id': _isMale ? 1 : 2,
                      'show_title': showTitle ? 1 : 0,
                    },
                  );

                  if (!(res?.success ?? false)) {
                    AppToast.alert('Error');
                  } else {
                    await _user.fetchUserData();
                    var image = await networkImageToTempFile(
                      _user.avatar,
                      _user.avatarFileName,
                    );
                    setState(() {});
                    if (context.mounted) {
                      AppToast.success(L10n.of(context)!.userProfUpdated);
                      Navigator.of(context).pop();
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => UserInfoScreen(
                            passedInAvatar: image,
                          ),
                        ),
                      );
                    }
                  }
                } on InternetConnectionException catch (_) {
                  if (context.mounted) {
                    showNoInternetDialog(context: context);
                  }
                } finally {
                  if (context.mounted) {
                    context.loaderOverlay.hide();
                  }
                }
              },
              child: Text(
                L10n.of(context)!.save,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color.fromRGBO(255, 255, 255, 1),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.18),
                  spreadRadius: 1,
                  blurRadius: 2,
                  offset: const Offset(0, 0),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    minimumSize: const Size(0, 0),
                    splashFactory: NoSplash.splashFactory,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    setState(() {
                      _isMale = true;
                    });
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        L10n.of(context)!.mr,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Icon(
                        Icons.check_rounded,
                        color: _isMale ? AppColor.primary : Colors.white,
                        size: 20,
                      )
                    ],
                  ),
                ),
                Divider(
                  height: 0,
                  color: AppColor.paragraph,
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    minimumSize: const Size(0, 0),
                    splashFactory: NoSplash.splashFactory,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    setState(() {
                      _isMale = false;
                    });
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        L10n.of(context)!.ms,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Icon(
                        Icons.check_rounded,
                        color: _isMale ? Colors.white : AppColor.primary,
                        size: 20,
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color.fromRGBO(255, 255, 255, 1),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.18),
                  spreadRadius: 1,
                  blurRadius: 2,
                  offset: const Offset(0, 0),
                ),
              ],
            ),
            child: SwitchListTile(
              value: showTitle,
              title: Text(L10n.of(context)!.showTitle),
              onChanged: (value) {
                setState(() {
                  showTitle = value;
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}
