import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:info_popup/info_popup.dart';
import 'package:intl/intl.dart';

import '../../../models/user.dart';
import '../../config/definition.dart';
import '../../enums/order_status.dart';
import '../../enums/supported_locale.dart';
import '../../l10n/l10n.dart';
import '../../services/api.dart';
import '../../styles/box_decoration.dart';
import '../../styles/color.dart';
import '../../styles/text.dart';
import '../../utils/misc.dart';
import '../../utils/toast.dart';
import '../../widgets/icon_text_button.dart';
import '../order/order_screen.dart';

import 'deal_record/all_record_screen.dart';
import 'deal_record/do_deal_records_screen.dart';
import 'deal_record/favorite_screen.dart';
import 'deal_record/post_deal_records_screen.dart';
import 'info_edit/user_info_screen.dart';
import 'payment_record/payment_history_screen.dart';

GetIt _getIt = GetIt.instance;

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  InfoPopupController? _controller;

  final User _user = _getIt.get<User>();

  Widget? _badgeContent(String status) {
    if (_user.statusCount[status] != 0 && _user.statusCount[status] != null) {
      return Padding(
        padding: const EdgeInsets.all(3),
        child: Text(
          _user.statusCount[status].toString(),
          style: TextStyle(
            color: AppColor.paragraph,
            fontSize: AppLocalization.currentLocale == SupportedLocale.en ? 10 : 11,
          ),
        ),
      );
    }
    return null;
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_user.isLoggedIn) {
        await _user.fetchUserData(context);
      }
      if (_user.description == null) {
        _controller = null;
      }
      setState(() {});
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // Dismiss popup when tap anywhere on screen other than the popup content
    return GestureDetector(
      onTap: () {
        if (_user.description != null) {
          _controller?.dismissInfoPopup();
        }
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
                  _user.avatar == ''
                      ? SizedBox(
                          width: MediaQuery.of(context).size.width * 0.28,
                          child: const CircleAvatar(
                            radius: 50.0,
                            backgroundImage: AssetImage('assets/images/default.png'),
                          ),
                        )
                      : SizedBox(
                          width: MediaQuery.of(context).size.width * 0.28,
                          child: GestureDetector(
                            onTap: () async {
                              await _user.fetchUserData(context);
                              if (context.mounted) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => UserInfoScreen(
                                      passedInAvatar: _user.avatarImage!,
                                    ),
                                  ),
                                );
                              }
                            },
                            child: CircleAvatar(
                              radius: 50.0,
                              backgroundImage: NetworkImage(_user.avatar),
                            ),
                          ),
                        ),
                  Container(
                    padding: const EdgeInsets.only(left: 20),
                    width: MediaQuery.of(context).size.width * 0.64,
                    child: _user.username == ''
                        ? const Center(child: CircularProgressIndicator())
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () async {
                                      await _user.fetchUserData(context);
                                      if (context.mounted) {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) => UserInfoScreen(
                                              passedInAvatar: _user.avatarImage!,
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                    child: UnderlineText(
                                      text: _user.username,
                                      style: TextStyle(
                                        height: 1.3,
                                        fontSize: 18,
                                        color: AppColor.primary,
                                      ),
                                      color: AppColor.secondary,
                                    ),
                                  ),
                                  if (_user.showTitle)
                                    _user.title?.id == 1
                                        ? Icon(
                                            Icons.male,
                                            color: AppColor.primary,
                                            size: 20,
                                          )
                                        : Icon(
                                            Icons.female,
                                            color: Colors.pinkAccent.shade400,
                                            size: 20,
                                          ),
                                ],
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              if (_user.showAge && _user.dob != null)
                                Row(
                                  children: [
                                    Text(
                                      L10n.of(context)!.ageTitle,
                                      style: TextStyle(
                                        color: AppColor.primary,
                                        fontSize: 11,
                                      ),
                                      strutStyle: AppLocalization.currentLocale == SupportedLocale.en
                                          ? const StrutStyle(
                                              height: 1.4,
                                            )
                                          : null,
                                    ),
                                    const SizedBox(
                                      width: 3,
                                    ),
                                    Text(
                                      '${calculateAge(DateTime.parse(_user.dob!))}${L10n.of(context)!.age}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                      ),
                                      strutStyle: const StrutStyle(
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              Row(
                                children: [
                                  Text(
                                    L10n.of(context)!.register,
                                    style: TextStyle(
                                      color: AppColor.primary,
                                      fontSize: 11,
                                    ),
                                    strutStyle: AppLocalization.currentLocale == SupportedLocale.en
                                        ? const StrutStyle(
                                            height: 1.4,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(
                                    width: 3,
                                  ),
                                  Text(
                                    DateFormat('yyyy-MM-dd').format(DateTime.parse(_user.registerDate)).toString(),
                                    style: const TextStyle(
                                      fontSize: 14,
                                    ),
                                    strutStyle: const StrutStyle(
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                              _user.description == null || (_user.description?.isEmpty ?? true)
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
                                      dismissTriggerBehavior: PopupDismissTriggerBehavior.manuel,
                                      customContent: () => Container(
                                        width: MediaQuery.of(context).size.width * 0.9,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: Colors.grey,
                                          ),
                                        ),
                                        padding: const EdgeInsets.all(8),
                                        child: Text(
                                          _user.description!,
                                          style: const TextStyle(
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                      arrowTheme: InfoPopupArrowTheme(
                                        color: AppColor.theme,
                                      ),
                                      child: GestureDetector(
                                        onTap: () {
                                          _controller!.isShowing
                                              ? _controller!.dismissInfoPopup()
                                              : _controller!.show();
                                        },
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                _user.description!,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                ),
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
                    width: MediaQuery.of(context).size.width * 0.29,
                    child: TextButton(
                      onPressed: () async {
                        await Api().get(
                          path: '/api/order/check-limit',
                          queries: {
                            'country_code': AppLocalization.currentCountryCode,
                          },
                        )?.then((res) {
                          if (res.success) {
                            Navigator.of(context)
                                .push(
                              MaterialPageRoute(
                                builder: (context) => const OrderScreen(),
                              ),
                            )
                                .then((value) {
                              _controller?.dismissInfoPopup();
                            });
                          } else {
                            AppToast.info(res.message);
                          }
                        });
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: AppColor.primary,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 16,
                          ),
                          Text(
                            L10n.of(context)!.post,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.29,
                    child: TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const PaymentHistoryScreen(),
                          ),
                        );
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: AppColor.primary,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.attach_money,
                            color: Colors.white,
                            size: 16,
                          ),
                          Text(
                            L10n.of(context)!.payment,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.29,
                    child: TextButton(
                      onPressed: () {
                        Navigator.of(context)
                            .push(
                          MaterialPageRoute(
                            builder: (context) => const FavoriteScreen(),
                          ),
                        )
                            .then((value) {
                          _controller?.dismissInfoPopup();
                        });
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: AppColor.primary,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.bookmark,
                            color: Colors.white,
                            size: 16,
                          ),
                          Text(
                            L10n.of(context)!.favorite,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.fromLTRB(10, 5, 10, 10),
                decoration: roundedBoxWithShadow,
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
                              text: L10n.of(context)!.postDeal,
                              style: TextStyle(
                                color: AppColor.theme,
                                fontSize: 19,
                                fontWeight: FontWeight.w500,
                              ),
                              color: AppColor.secondary,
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
                                      builder: (context) => const AllRecordScreen(
                                        isCreatedDeals: true,
                                      ),
                                    ),
                                  )
                                      .then((value) {
                                    _controller?.dismissInfoPopup();
                                  });
                                }
                              },
                              child: Text(
                                L10n.of(context)!.allRecords,
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: 13,
                                ),
                                textAlign: TextAlign.end,
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.14,
                            child: IconTextButton(
                              onPress: () {
                                Navigator.of(context)
                                    .push(
                                  MaterialPageRoute(
                                    builder: (context) => const PostDealRecordsScreen(
                                      tabIndex: 0,
                                    ),
                                  ),
                                )
                                    .then((value) {
                                  _controller?.dismissInfoPopup();
                                });
                              },
                              image: Image.asset('assets/images/btn/applying.png'),
                              text: Text(
                                L10n.of(context)!.pPost,
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: AppLocalization.currentLocale == SupportedLocale.en ? 10 : 11,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              badgeContent: _badgeContent(OrderStatus.dealerPost.fieldName),
                            ),
                          ),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.14,
                            child: IconTextButton(
                              onPress: () async {
                                Navigator.of(context)
                                    .push(
                                  MaterialPageRoute(
                                    builder: (context) => const PostDealRecordsScreen(
                                      tabIndex: 1,
                                    ),
                                  ),
                                )
                                    .then((value) {
                                  _controller?.dismissInfoPopup();
                                });
                              },
                              image: Image.asset('assets/images/btn/apply.png'),
                              text: Text(
                                L10n.of(context)!.pApply,
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: AppLocalization.currentLocale == SupportedLocale.en ? 10 : 11,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              badgeContent: _badgeContent(OrderStatus.dealerApply.fieldName),
                            ),
                          ),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.14,
                            child: IconTextButton(
                              onPress: () {
                                Navigator.of(context)
                                    .push(
                                  MaterialPageRoute(
                                    builder: (context) => const PostDealRecordsScreen(
                                      tabIndex: 2,
                                    ),
                                  ),
                                )
                                    .then((value) {
                                  _controller?.dismissInfoPopup();
                                });
                              },
                              image: Image.asset('assets/images/btn/complete.png'),
                              text: Text(
                                L10n.of(context)!.pComplete,
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: AppLocalization.currentLocale == SupportedLocale.en ? 10 : 11,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              badgeContent: _badgeContent(OrderStatus.dealerWaiting.fieldName),
                            ),
                          ),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.14,
                            child: IconTextButton(
                              onPress: () {
                                Navigator.of(context)
                                    .push(
                                  MaterialPageRoute(
                                    builder: (context) => const PostDealRecordsScreen(
                                      tabIndex: 3,
                                    ),
                                  ),
                                )
                                    .then((value) {
                                  _controller?.dismissInfoPopup();
                                });
                              },
                              image: Image.asset('assets/images/btn/comment.png'),
                              text: Text(
                                L10n.of(context)!.pRate,
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: AppLocalization.currentLocale == SupportedLocale.en ? 10 : 11,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              badgeContent: _badgeContent(OrderStatus.dealerRate.fieldName),
                            ),
                          ),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.14,
                            child: IconTextButton(
                              onPress: () {
                                Navigator.of(context)
                                    .push(
                                  MaterialPageRoute(
                                    builder: (context) => const PostDealRecordsScreen(
                                      tabIndex: 4,
                                    ),
                                  ),
                                )
                                    .then((value) {
                                  _controller?.dismissInfoPopup();
                                });
                              },
                              image: Image.asset('assets/images/btn/reply.png'),
                              text: Text(
                                L10n.of(context)!.pReply,
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: AppLocalization.currentLocale == SupportedLocale.en ? 10 : 11,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              badgeContent: _badgeContent(OrderStatus.dealerReply.fieldName),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.fromLTRB(10, 5, 10, 10),
                decoration: roundedBoxWithShadow,
                child: Column(
                  children: [
                    SizedBox(
                      height: 42,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          UnderlineText(
                            text: L10n.of(context)!.doDeal,
                            style: TextStyle(
                              color: AppColor.theme,
                              fontSize: 19,
                              fontWeight: FontWeight.w500,
                            ),
                            color: AppColor.secondary,
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context)
                                  .push(
                                MaterialPageRoute(
                                  builder: (context) => const AllRecordScreen(
                                    isCreatedDeals: false,
                                  ),
                                ),
                              )
                                  .then((value) {
                                _controller?.dismissInfoPopup();
                              });
                            },
                            child: Text(
                              L10n.of(context)!.allRecords,
                              style: TextStyle(
                                color: AppColor.paragraph,
                                fontSize: 13,
                              ),
                              textAlign: TextAlign.end,
                            ),
                          )
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.14,
                            child: IconTextButton(
                              onPress: () {
                                Navigator.of(context)
                                    .push(
                                  MaterialPageRoute(
                                    builder: (context) => const DoDealRecordsScreen(
                                      tabIndex: 0,
                                    ),
                                  ),
                                )
                                    .then((value) {
                                  _controller?.dismissInfoPopup();
                                });
                              },
                              image: Image.asset('assets/images/btn/applying.png'),
                              text: Text(
                                L10n.of(context)!.applying,
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: AppLocalization.currentLocale == SupportedLocale.en ? 10 : 11,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              badgeContent: _badgeContent(OrderStatus.doerApplying.fieldName),
                            ),
                          ),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.14,
                            child: IconTextButton(
                              onPress: () {
                                Navigator.of(context)
                                    .push(
                                  MaterialPageRoute(
                                    builder: (context) => const DoDealRecordsScreen(
                                      tabIndex: 1,
                                    ),
                                  ),
                                )
                                    .then((value) {
                                  _controller?.dismissInfoPopup();
                                });
                              },
                              image: Image.asset('assets/images/btn/doing.png'),
                              text: Text(
                                L10n.of(context)!.inProgress,
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: AppLocalization.currentLocale == SupportedLocale.en ? 10 : 11,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              badgeContent: _badgeContent(OrderStatus.doerProcessing.fieldName),
                            ),
                          ),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.14,
                            child: IconTextButton(
                              onPress: () {
                                Navigator.of(context)
                                    .push(
                                  MaterialPageRoute(
                                    builder: (context) => const DoDealRecordsScreen(
                                      tabIndex: 2,
                                    ),
                                  ),
                                )
                                    .then((value) {
                                  _controller?.dismissInfoPopup();
                                });
                              },
                              image: Image.asset('assets/images/btn/pay.png'),
                              text: Text(
                                L10n.of(context)!.waitingPayment,
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: AppLocalization.currentLocale == SupportedLocale.en ? 10 : 11,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              badgeContent: _badgeContent(OrderStatus.doerPaying.fieldName),
                            ),
                          ),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.14,
                            child: IconTextButton(
                              onPress: () {
                                Navigator.of(context)
                                    .push(
                                  MaterialPageRoute(
                                    builder: (context) => const DoDealRecordsScreen(
                                      tabIndex: 3,
                                    ),
                                  ),
                                )
                                    .then((value) {
                                  _controller?.dismissInfoPopup();
                                });
                              },
                              image: Image.asset('assets/images/btn/comment.png'),
                              text: Text(
                                L10n.of(context)!.pRate,
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: AppLocalization.currentLocale == SupportedLocale.en ? 10 : 11,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              badgeContent: _badgeContent(OrderStatus.doerRating.fieldName),
                            ),
                          ),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.14,
                            child: IconTextButton(
                              onPress: () {
                                Navigator.of(context)
                                    .push(
                                  MaterialPageRoute(
                                    builder: (context) => const DoDealRecordsScreen(
                                      tabIndex: 4,
                                    ),
                                  ),
                                )
                                    .then((value) {
                                  _controller?.dismissInfoPopup();
                                });
                              },
                              image: Image.asset('assets/images/btn/reply.png'),
                              text: Text(
                                L10n.of(context)!.pReply,
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: AppLocalization.currentLocale == SupportedLocale.en ? 10 : 11,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              badgeContent: _badgeContent(OrderStatus.doerReplying.fieldName),
                            ),
                          ),
                        ],
                      ),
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
