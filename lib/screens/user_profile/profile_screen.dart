import 'dart:io';

import 'package:deal/styles/text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:get_it/get_it.dart';
import 'package:info_popup/info_popup.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import 'package:deal/enums/order_status.dart';
import 'package:deal/enums/supported_locale.dart';
import 'package:deal/models/order.dart';
import 'package:deal/screens/user_profile/deal_record_screen/accepted_deal_record_screen.dart';
import 'package:deal/screens/user_profile/deal_record_screen/created_deal_record_screen.dart';

import '../../../models/user.dart';
import '../../config/definition.dart';
import '../../widgets/icon_text_button.dart';
import '../order/create_order_screen.dart';

import 'info_edit/info_edit_screen.dart';

GetIt _getIt = GetIt.instance;

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  late final InfoPopupController _controller;

  final User _user = _getIt.get<User>();
  List<Order> _deals = [];

  // For avatar edit display
  Future<File> convertImageToTempFile(String? image, String? fileName) async {
    final tempDir = await getTemporaryDirectory();
    final tempPath = '${tempDir.path}/$fileName';
    if (!File(tempPath).existsSync()) {
      File tempFile = await File(tempPath).create();
      Uint8List? bodyBytes =
          (await NetworkAssetBundle(Uri.parse(_user.avatar)).load(_user.avatar))
              .buffer
              .asUint8List();
      tempFile.writeAsBytesSync(bodyBytes);
      return tempFile;
    }
    return File(tempPath);
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _user.fetchUserData();
      _deals = await Order.getDealHistory(status: OrderStatus.post, all: false);
      if (_controller.isShowing) {
        _controller.dismissInfoPopup();
      }
      if (mounted) {
        setState(() {});
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // Dismiss popup when tap anywhere on screen other than the popup content
    return GestureDetector(
      onTap: () {
        _controller.dismissInfoPopup();
      },
      child: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        padding: const EdgeInsets.fromLTRB(15, 18, 15, 15),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Row(
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.28,
                    child: CircleAvatar(
                      radius: 50.0,
                      backgroundImage: NetworkImage(_user.avatar),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.only(left: 20),
                    width: MediaQuery.of(context).size.width * 0.64,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        UnderlineText(
                          text: _user.username,
                          style: const TextStyle(
                            height: 1.3,
                            fontSize: 18,
                            color: AppColor.primary,
                          ),
                        ),
                        const SizedBox(
                          height: 5,
                        ),
                        Row(
                          children: [
                            Text(
                              '${DateTime.now().year - int.parse(_user.dob.substring(0, _user.dob.indexOf("-")))} 歲',
                            ),
                            Text(_user.title?.name.get(SupportedLocale.zhHk) ??
                                ''),
                          ],
                        ),
                        const SizedBox(
                          height: 4,
                        ),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_month,
                              color: AppColor.theme,
                              size: 18,
                            ),
                            const SizedBox(
                              width: 3,
                            ),
                            Column(
                              children: [
                                // For adjusting text position
                                const SizedBox(
                                  height: 1,
                                ),
                                Text(
                                  DateFormat('yyyy-MM-dd')
                                      .format(DateTime.parse(_user.dob))
                                      .toString(),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 3,
                        ),
                        _user.description == null
                            ? Container()
                            : InfoPopupWidget(
                                onControllerCreated: (controller) {
                                  setState(() {
                                    _controller = controller;
                                  });
                                },
                                contentOffset: Offset(
                                  -MediaQuery.of(context).size.width * 0.1,
                                  3,
                                ),
                                indicatorOffset: Offset(
                                  -MediaQuery.of(context).size.width * 0.165,
                                  3,
                                ),
                                dismissTriggerBehavior:
                                    PopupDismissTriggerBehavior.manuel,
                                customContent: Container(
                                  width:
                                      MediaQuery.of(context).size.width * 0.9,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.grey,
                                    ),
                                  ),
                                  padding: const EdgeInsets.all(8),
                                  child: Text(_user.description!),
                                ),
                                arrowTheme: InfoPopupArrowTheme(
                                  color: AppColor.theme,
                                ),
                                child: GestureDetector(
                                  onTap: () {
                                    _controller.isShowing
                                        ? _controller.dismissInfoPopup()
                                        : _controller.show();
                                  },
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _user.description!,
                                          maxLines: 1,
                                          overflow: TextOverflow.fade,
                                          softWrap: false,
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_drop_down,
                                        color: AppColor.theme,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.28,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context)
                            .push(
                          MaterialPageRoute(
                            builder: (context) => const CreateOrderScreen(),
                          ),
                        )
                            .then((value) {
                          _controller.dismissInfoPopup();
                        });
                      },
                      icon: const Icon(Icons.abc, color: Colors.white),
                      label: const Text(
                        'Create',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.28,
                    child: ElevatedButton.icon(
                      onPressed: () => '',
                      icon: const Icon(Icons.attach_money, color: Colors.white),
                      label: const Text(
                        '款項',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.28,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        // Fetch data for initial values
                        var image = await convertImageToTempFile(
                          _user.avatar,
                          _user.avatarFileName,
                        );
                        setState(() {});
                        if (context.mounted) {
                          Navigator.of(context)
                              .push(
                            MaterialPageRoute(
                              builder: (context) => InfoEditScreen(
                                passedInAvatar: image,
                              ),
                            ),
                          )
                              .then((value) {
                            _controller.dismissInfoPopup();
                          });
                        }
                      },
                      icon: const Icon(Icons.settings, color: Colors.white),
                      label: const Text(
                        '設定',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.fromLTRB(10, 5, 10, 10),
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
                  children: [
                    SizedBox(
                      height: 42,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Padding(
                            padding: EdgeInsets.zero,
                            child: UnderlineText(
                              text: 'Create',
                              style: TextStyle(
                                color: AppColor.theme,
                                fontSize: 19,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.zero,
                            child: TextButton(
                              // Disable splash
                              style: ButtonStyle(
                                overlayColor: MaterialStateProperty.all(
                                  Colors.transparent,
                                ),
                              ),
                              onPressed: () {
                                if (context.mounted) {
                                  Navigator.of(context)
                                      .push(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const CreatedDealRecordScreen(
                                        tabindex: 0,
                                      ),
                                    ),
                                  )
                                      .then((value) {
                                    _controller.dismissInfoPopup();
                                  });
                                }
                              },
                              child: Text(
                                '全部記錄',
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.14,
                          child: IconTextButton(
                            onPress: () {
                              Navigator.of(context)
                                  .push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const CreatedDealRecordScreen(
                                    tabindex: 0,
                                  ),
                                ),
                              )
                                  .then((value) {
                                _controller.dismissInfoPopup();
                              });
                            },
                            image:
                                Image.asset('assets/images/btn/applying.png'),
                            text: const Text(
                              '待刊登',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                            badgeContent: _deals.isNotEmpty
                                ? Padding(
                                    padding:
                                        // Added padding for consistent badge sizing
                                        EdgeInsets.all(
                                            _deals.length > 9 ? 1 : 3),
                                    child: Text(
                                      _deals.length.toString(),
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 11,
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.14,
                          child: IconTextButton(
                            onPress: () {
                              Navigator.of(context)
                                  .push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const CreatedDealRecordScreen(
                                    tabindex: 1,
                                  ),
                                ),
                              )
                                  .then((value) {
                                _controller.dismissInfoPopup();
                              });
                            },
                            image: Image.asset('assets/images/btn/apply.png'),
                            text: const Text(
                              '待申請',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.14,
                          child: IconTextButton(
                            onPress: () {
                              Navigator.of(context)
                                  .push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const CreatedDealRecordScreen(
                                    tabindex: 2,
                                  ),
                                ),
                              )
                                  .then((value) {
                                _controller.dismissInfoPopup();
                              });
                            },
                            image:
                                Image.asset('assets/images/btn/complete.png'),
                            text: const Text(
                              '待完成',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.14,
                          child: IconTextButton(
                            onPress: () {
                              Navigator.of(context)
                                  .push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const CreatedDealRecordScreen(
                                    tabindex: 3,
                                  ),
                                ),
                              )
                                  .then((value) {
                                _controller.dismissInfoPopup();
                              });
                            },
                            image: Image.asset('assets/images/btn/comment.png'),
                            text: const Text(
                              '待評價',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.14,
                          child: IconTextButton(
                            onPress: () {
                              Navigator.of(context)
                                  .push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const CreatedDealRecordScreen(
                                    tabindex: 4,
                                  ),
                                ),
                              )
                                  .then((value) {
                                _controller.dismissInfoPopup();
                              });
                            },
                            image: Image.asset('assets/images/btn/reply.png'),
                            text: const Text(
                              '待回應',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                            badgeContent: Padding(
                              padding: const EdgeInsets.all(1),
                              child: Text(
                                '10',
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.fromLTRB(10, 5, 10, 10),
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
                  children: [
                    SizedBox(
                      height: 42,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          UnderlineText(
                            text: 'Accept',
                            style: TextStyle(
                              color: AppColor.theme,
                              fontSize: 19,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context)
                                  .push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const AcceptedDealRecordScreen(
                                    tabindex: 0,
                                  ),
                                ),
                              )
                                  .then((value) {
                                _controller.dismissInfoPopup();
                              });
                            },
                            child: Text(
                              '全部記錄',
                              style: TextStyle(
                                color: AppColor.paragraph,
                                fontSize: 13,
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.14,
                          child: IconTextButton(
                            onPress: () {
                              Navigator.of(context)
                                  .push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const AcceptedDealRecordScreen(
                                    tabindex: 0,
                                  ),
                                ),
                              )
                                  .then((value) {
                                _controller.dismissInfoPopup();
                              });
                            },
                            image:
                                Image.asset('assets/images/btn/applying.png'),
                            text: const Text(
                              '申請中',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.14,
                          child: IconTextButton(
                            onPress: () {
                              Navigator.of(context)
                                  .push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const AcceptedDealRecordScreen(
                                    tabindex: 1,
                                  ),
                                ),
                              )
                                  .then((value) {
                                _controller.dismissInfoPopup();
                              });
                            },
                            image: Image.asset('assets/images/btn/doing.png'),
                            text: const Text(
                              '進行中',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.14,
                          child: IconTextButton(
                            onPress: () {
                              Navigator.of(context)
                                  .push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const AcceptedDealRecordScreen(
                                    tabindex: 2,
                                  ),
                                ),
                              )
                                  .then((value) {
                                _controller.dismissInfoPopup();
                              });
                            },
                            image: Image.asset('assets/images/btn/pay.png'),
                            text: const Text(
                              '待收款',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.14,
                          child: IconTextButton(
                            onPress: () {
                              Navigator.of(context)
                                  .push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const AcceptedDealRecordScreen(
                                    tabindex: 3,
                                  ),
                                ),
                              )
                                  .then((value) {
                                _controller.dismissInfoPopup();
                              });
                            },
                            image: Image.asset('assets/images/btn/comment.png'),
                            text: const Text(
                              '待評價',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.14,
                          child: IconTextButton(
                            onPress: () {
                              Navigator.of(context)
                                  .push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const AcceptedDealRecordScreen(
                                    tabindex: 4,
                                  ),
                                ),
                              )
                                  .then((value) {
                                _controller.dismissInfoPopup();
                              });
                            },
                            image: Image.asset('assets/images/btn/reply.png'),
                            text: const Text(
                              '待回應',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
