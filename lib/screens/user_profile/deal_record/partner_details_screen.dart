import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:info_popup/info_popup.dart';
import 'package:intl/intl.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:photo_view/photo_view.dart';
import 'package:share_plus/share_plus.dart';

import '../../../config/definition.dart';
import '../../../enums/supported_locale.dart';
import '../../../l10n/l10n.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../models/review.dart';
import '../../../models/translation.dart';
import '../../../models/user.dart';
import '../../../styles/box_decoration.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../styles/text.dart';
import '../../../widgets/popup_menu.dart';
import 'partner_do_deal_screen.dart';
import 'partner_post_deal_screen.dart';
import 'report_screen.dart';
import 'static_records/rating_records_screen.dart';

GetIt _getIt = GetIt.instance;

class PartnerDetailsScreen extends StatefulWidget {
  final Partner partner;
  final bool isUser;
  const PartnerDetailsScreen({
    super.key,
    required this.partner,
    this.isUser = false,
  });

  @override
  State<PartnerDetailsScreen> createState() => _PartnerDetailsScreenState();
}

class _PartnerDetailsScreenState extends State<PartnerDetailsScreen> {
  final User user = _getIt.get<User>();
  late final InfoPopupController _controller;
  Map<String, dynamic> count = {};
  Map<String, dynamic> score = {};
  bool isFetching = true;
  List<String> postCriteria = [];
  List<String> doCriteria = [];

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      Map<String, List<dynamic>> criteria = (await Review.getCriteria(context));
      for (var reason in criteria['post'] ?? []) {
        postCriteria.add(
          Translation.fromFieldName('name', reason).get(AppLocalization.currentLocale ?? SupportedLocale.en),
        );
      }
      for (var reason in criteria['do'] ?? []) {
        doCriteria.add(
          Translation.fromFieldName('name', reason).get(AppLocalization.currentLocale ?? SupportedLocale.en),
        );
      }
      await Future.delayed(Duration.zero, () async {
        count = await Order.getStatusCount(id: widget.partner.id);
        if (context.mounted) score = await Partner.fetchPartnerScores(context, id: widget.partner.id);
      });
      if (context.mounted) context.loaderOverlay.hide();
      setState(() {
        isFetching = false;
      });
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        actions: widget.isUser
            ? null
            : <Widget>[
                PopupMenu(
                  items: [
                    PopupMenuItem(
                      value: 0,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => ReportScreen(
                              partner: widget.partner,
                            ),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          Text(
                            L10n.of(context)!.report,
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(
                      height: 5,
                    ),
                    PopupMenuItem(
                      value: 1,
                      onTap: () async {
                        await Share.shareUri(
                          Uri(
                            scheme: 'https',
                            host: AppConnectivity.shareUrl,
                            path: 'user/${widget.partner.id}',
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          Text(
                            L10n.of(context)!.share,
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
        title: Global.logoImagePath != null
            ? Image.network(
                Global.logoImagePath!,
                width: 40,
                height: 40,
              )
            : Image.asset(
                'assets/images/icon_100.png',
                width: 40,
                height: 40,
              ),
        centerTitle: true,
      ),
      // Dismiss popup when tap anywhere on screen other than the popup content
      body: GestureDetector(
        onTap: () {
          if (widget.partner.description != null) {
            _controller.dismissInfoPopup();
          }
        },
        child: ScrollConfiguration(
          behavior: DisableScrollGlow(),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(15, 18, 15, 15),
              child: Column(
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.28,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              PageRouteBuilder(
                                opaque: false,
                                barrierColor: Colors.black.withOpacity(0.7),
                                pageBuilder: (context, animation, secondaryAnimation) => Stack(
                                  children: [
                                    PhotoView.customChild(
                                      backgroundDecoration: const BoxDecoration(color: Colors.transparent),
                                      minScale: 0.7,
                                      maxScale: 3.5,
                                      child: Center(
                                        child: Image.network(
                                          widget.partner.avatar,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 20,
                                      right: 10,
                                      child: TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                        },
                                        style: TextButton.styleFrom(
                                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          minimumSize: const Size(0, 0),
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          color: Colors.white,
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            );
                          },
                          child: CircleAvatar(
                            radius: 50.0,
                            backgroundImage: NetworkImage(widget.partner.avatar),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.only(left: 20),
                        width: MediaQuery.of(context).size.width * 0.64,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                UnderlineText(
                                  text: widget.partner.username,
                                  style: TextStyle(
                                    height: 1.3,
                                    fontSize: 18,
                                    color: AppColor.primary,
                                  ),
                                  color: AppColor.secondary,
                                ),
                                if (widget.partner.showTitle)
                                  widget.partner.title.id == 1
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
                            if (widget.partner.showAge)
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
                                    '${(DateTime.now().year - DateTime.parse(widget.partner.dob).year).toString()}${L10n.of(context)!.age}',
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
                                  DateFormat('yyyy-MM-dd')
                                      .format(DateTime.parse(widget.partner.registerDate))
                                      .toString(),
                                  style: const TextStyle(
                                    fontSize: 14,
                                  ),
                                  strutStyle: const StrutStyle(
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                            widget.partner.description == null || (widget.partner.description?.isEmpty ?? true)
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
                                      child: Text(widget.partner.description!,
                                          style: const TextStyle(
                                            fontSize: 14,
                                          )),
                                    ),
                                    arrowTheme: InfoPopupArrowTheme(
                                      color: AppColor.theme,
                                    ),
                                    child: GestureDetector(
                                      onTap: () {
                                        _controller.isShowing ? _controller.dismissInfoPopup() : _controller.show();
                                      },
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              widget.partner.description!,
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
                  const SizedBox(
                    height: 25,
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: roundedBoxWithShadow,
                    width: MediaQuery.of(context).size.width,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        UnderlineText(
                          text: L10n.of(context)!.ratingsRecord,
                          style: TextStyle(
                            color: AppColor.primary,
                            fontSize: 18,
                          ),
                          color: AppColor.secondary,
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        IntrinsicHeight(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 6.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: AppLocalization.currentLocale == SupportedLocale.en
                                            ? '${L10n.of(context)!.postDeal.split(' ')[0]}\n'
                                            : '${L10n.of(context)!.postDeal.substring(0, 1)}\n',
                                        style: TextStyle(
                                          fontSize: 22,
                                          color: AppColor.primary,
                                        ),
                                      ),
                                      TextSpan(
                                        text: AppLocalization.currentLocale == SupportedLocale.en
                                            ? L10n.of(context)!.postDeal.split(' ')[1]
                                            : L10n.of(context)!.postDeal.substring(1),
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: AppColor.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => RatingRecordsScreen(
                                          tabIndex: 0,
                                          userId: widget.partner.id,
                                          isPost: true,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          Image.asset(
                                            'assets/images/btn/king.png',
                                            height: 30,
                                          ),
                                          Text(
                                            '${!isFetching ? score['create']['good'] : 0}',
                                            style: TextStyle(
                                              color: AppColor.primary,
                                              fontSize: 20,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(
                                        height: 3,
                                      ),
                                      Text(
                                        L10n.of(context)!.good,
                                        style: TextStyle(
                                          color: AppColor.primary,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                VerticalDivider(
                                  thickness: 1.2,
                                  color: AppColor.secondary,
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => RatingRecordsScreen(
                                          tabIndex: 1,
                                          userId: widget.partner.id,
                                          isPost: true,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          Image.asset(
                                            'assets/images/btn/pro.png',
                                            height: 30,
                                          ),
                                          Text(
                                            '${!isFetching ? score['create']['mid'] : 0}',
                                            style: TextStyle(
                                              color: AppColor.primary,
                                              fontSize: 20,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(
                                        height: 3,
                                      ),
                                      Text(
                                        L10n.of(context)!.mid,
                                        style: TextStyle(
                                          color: AppColor.primary,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                VerticalDivider(
                                  thickness: 1.2,
                                  color: AppColor.secondary,
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => RatingRecordsScreen(
                                          tabIndex: 2,
                                          userId: widget.partner.id,
                                          isPost: true,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          Image.asset(
                                            'assets/images/btn/new.png',
                                            height: 30,
                                          ),
                                          Text(
                                            '${!isFetching ? score['create']['bad'] : 0}',
                                            style: TextStyle(
                                              color: AppColor.primary,
                                              fontSize: 20,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(
                                        height: 3,
                                      ),
                                      Text(
                                        L10n.of(context)!.bad,
                                        style: TextStyle(
                                          color: AppColor.primary,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width,
                          child: !isFetching
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    for (int i = 0; i < postCriteria.length; i++)
                                      SizedBox(
                                        width: MediaQuery.of(context).size.width * 0.18,
                                        child: Text(
                                          '${postCriteria[i]} ${score['create']['c${i + 1}']}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColor.paragraph,
                                          ),
                                          textAlign: TextAlign.center,
                                          maxLines: 3,
                                        ),
                                      ),
                                  ],
                                )
                              : Container(),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 10),
                              width: MediaQuery.of(context).size.width * 0.4,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppColor.primary,
                                ),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => PartnerPostDealScreen(
                                        tabIndex: 0,
                                        partnerId: widget.partner.id,
                                      ),
                                    ),
                                  );
                                },
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  '${L10n.of(context)!.completedDeal.split(RegExp(r' '))[0]} ${count['dealer_done'] ?? 0}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              margin: const EdgeInsets.only(top: 10),
                              width: MediaQuery.of(context).size.width * 0.4,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppColor.primary,
                                ),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => PartnerPostDealScreen(
                                        tabIndex: 1,
                                        partnerId: widget.partner.id,
                                      ),
                                    ),
                                  );
                                },
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  '${L10n.of(context)!.cancelledDeal.split(RegExp(r' '))[0]} ${count['dealer_cancel_dealing'] ?? 0}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            )
                          ],
                        ),
                        const Divider(
                          thickness: 1.2,
                          height: 50,
                        ),
                        IntrinsicHeight(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: AppLocalization.currentLocale == SupportedLocale.en
                                          ? '${L10n.of(context)!.doDeal.split(' ')[0]}\n'
                                          : '${L10n.of(context)!.doDeal.substring(0, 1)}\n',
                                      style: TextStyle(
                                        fontSize: 22,
                                        color: AppColor.primary,
                                      ),
                                    ),
                                    TextSpan(
                                      text: AppLocalization.currentLocale == SupportedLocale.en
                                          ? L10n.of(context)!.doDeal.split(' ')[1]
                                          : L10n.of(context)!.doDeal.substring(1),
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: AppColor.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                textAlign: TextAlign.center,
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => RatingRecordsScreen(
                                        tabIndex: 0,
                                        userId: widget.partner.id,
                                        isPost: false,
                                      ),
                                    ),
                                  );
                                },
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Image.asset(
                                          'assets/images/btn/king.png',
                                          height: 30,
                                        ),
                                        Text(
                                          '${!isFetching ? score['accept']['good'] : 0}',
                                          style: TextStyle(
                                            color: AppColor.primary,
                                            fontSize: 20,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(
                                      height: 3,
                                    ),
                                    Text(
                                      L10n.of(context)!.good,
                                      style: TextStyle(
                                        color: AppColor.primary,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              VerticalDivider(
                                thickness: 1.2,
                                color: AppColor.secondary,
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => RatingRecordsScreen(
                                        tabIndex: 1,
                                        userId: widget.partner.id,
                                        isPost: false,
                                      ),
                                    ),
                                  );
                                },
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Image.asset(
                                          'assets/images/btn/pro.png',
                                          height: 30,
                                        ),
                                        Text(
                                          '${!isFetching ? score['accept']['mid'] : 0}',
                                          style: TextStyle(
                                            color: AppColor.primary,
                                            fontSize: 20,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(
                                      height: 3,
                                    ),
                                    Text(
                                      L10n.of(context)!.mid,
                                      style: TextStyle(
                                        color: AppColor.primary,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              VerticalDivider(
                                thickness: 1.2,
                                color: AppColor.secondary,
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => RatingRecordsScreen(
                                        tabIndex: 2,
                                        userId: widget.partner.id,
                                        isPost: false,
                                      ),
                                    ),
                                  );
                                },
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Image.asset(
                                          'assets/images/btn/new.png',
                                          height: 30,
                                        ),
                                        Text(
                                          '${!isFetching ? score['accept']['bad'] : 0}',
                                          style: TextStyle(
                                            color: AppColor.primary,
                                            fontSize: 20,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(
                                      height: 3,
                                    ),
                                    Text(
                                      L10n.of(context)!.bad,
                                      style: TextStyle(
                                        color: AppColor.primary,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width,
                          child: !isFetching
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    for (int i = 0; i < doCriteria.length; i++)
                                      SizedBox(
                                        width: MediaQuery.of(context).size.width * 0.18,
                                        child: Text(
                                          '${doCriteria[i]} ${score['accept']['c${i + 1}']}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColor.paragraph,
                                          ),
                                          textAlign: TextAlign.center,
                                          maxLines: 3,
                                        ),
                                      ),
                                  ],
                                )
                              : Container(),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Container(
                              margin: const EdgeInsets.symmetric(vertical: 10),
                              width: MediaQuery.of(context).size.width * 0.26,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppColor.primary,
                                ),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => PartnerDoDealScreen(
                                        tabIndex: 0,
                                        partnerId: widget.partner.id,
                                      ),
                                    ),
                                  );
                                },
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  '${L10n.of(context)!.completedDeal.split(RegExp(r' '))[0]} ${count['doer_done'] ?? 0}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              margin: const EdgeInsets.symmetric(vertical: 10),
                              width: MediaQuery.of(context).size.width * 0.26,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppColor.primary,
                                ),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => PartnerDoDealScreen(
                                        tabIndex: 1,
                                        partnerId: widget.partner.id,
                                      ),
                                    ),
                                  );
                                },
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  '${L10n.of(context)!.failedDeal.split(RegExp(r' '))[0]} ${count['doer_fail'] ?? 0}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              margin: const EdgeInsets.symmetric(vertical: 10),
                              width: MediaQuery.of(context).size.width * 0.26,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppColor.primary,
                                ),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => PartnerDoDealScreen(
                                        tabIndex: 2,
                                        partnerId: widget.partner.id,
                                      ),
                                    ),
                                  );
                                },
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  '${L10n.of(context)!.cancelledDeal.split(RegExp(r' '))[0]} ${count['doer_cancel_dealing'] ?? 0}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            )
                          ],
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
