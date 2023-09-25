import 'package:flutter/material.dart';

import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:ribbon_widget/ribbon_widget.dart';

import '../../../utils/toast.dart' as toast;
import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../models/order.dart';
import '../../models/paginated_data.dart';
import '../../models/user.dart';
import '../../services/location.dart';
import '../../styles/scroll_behavior.dart';
import '../../styles/text.dart';
import '../../widgets/icon_text_button.dart';
import '../../widgets/navigation.dart';
import '../order/view_order_screen.dart';

import 'widgets/deal_item.dart';

GetIt _getIt = GetIt.instance;

Future<double?> getLat() async {
  final position = await getCurrentPosition();
  return position?.latitude;
}

Future<double?> getLng() async {
  final position = await getCurrentPosition();
  return position?.longitude;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scrollController = ScrollController();
  final User _user = _getIt.get<User>();

  int _page = 0;
  List<Order> _orders = [];
  PaginatedData<List<Order>>? _response;
  late double? mylat;
  late double? mylng;

  Future<PaginatedData<List<Order>>?> _searchNextPage() async {
    _page++;
    PaginatedData<List<Order>>? response;
    try {
      response = await Order.search(query: {
        'limit': '10',
        'page': _page.toString(),
        'sort_time': 'DESC',
      });
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
    } catch (e) {
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      toast.warn('沒有結果');
    }
    return response;
  }

  Future<double> calculateDistance(
      double lat1, double lon1, double lat2, double lon2) async {
    double distanceInMeters =
        await Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
    double distanceInKm =
        double.parse((distanceInMeters / 1000).toStringAsFixed(3));
    return distanceInKm;
  }

  bool isUserIdInApplicants(List<Map<String, num>>? applicantsId, int? userId) {
    if (applicantsId == null) {
      return false;
    }

    for (var applicantId in applicantsId) {
      if (applicantId.containsValue(userId)) {
        return true;
      }
    }

    return false;
  }

  bool isUserTwiceInCancelApplication(
      List<Map<String, num>>? cancelapplicantsId, int? userId) {
    int count = 0;
    if (cancelapplicantsId == null) {
      return false;
    }

    for (var cancelapplicantId in cancelapplicantsId) {
      if (cancelapplicantId.containsKey('id') &&
          cancelapplicantId['id'] == userId) {
        count++;
      }
    }

    if (count >= 2) {
      return true;
    }

    return false;
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _searchNextPage().then((response) => setState(() {
            _response = response;

            if (_response != null) _orders = response!.data;
          }));
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
    });

    // Controller for fetching on scroll
    _scrollController.addListener(() {
      if (_response == null ||
          (_response != null && !_response!.hasNextPage())) {
        return;
      }

      if (_scrollController.position.maxScrollExtent ==
          _scrollController.offset) {
        _searchNextPage().then((response) {
          if (!mounted) return;
          setState(() {
            _response = response;

            if (_response != null) _orders.addAll(_response!.data);
          });
        });
      }
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final word = L10n.of(context);
    return ScrollConfiguration(
      behavior: DisableScrollGlow(),
      child: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          children: [
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 0, 0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Column(
                            children: [
                              Text(
                                '附近',
                                style: TextStyle(color: AppColor.paragraph),
                              ),
                              Text(
                                'ORDER',
                                style: TextStyle(color: AppColor.paragraph),
                              ),
                            ],
                          ),
                          const Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.yellow,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 5, 0, 0),
                    child: Column(
                      children: [
                        IntrinsicHeight(
                          // VerticalDivider needs a IntrinsicHeight to properly display the divider bar
                          // see: https://stackoverflow.com/a/49388387
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              IconTextButton(
                                  onPress: () {},
                                  image: Image.asset(
                                    'assets/images/btn/nearmap.png',
                                  ),
                                  text: const Text('地圖顯示')),
                              const VerticalDivider(
                                thickness: 1.5,
                                color: AppColor.secondary,
                              ),
                              IconTextButton(
                                  onPress: () {
                                    print(_orders);
                                  },
                                  image: Image.asset(
                                    'assets/images/btn/nearinfo.png',
                                  ),
                                  text: const Text('資料顯示')),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              color: AppColor.primary,
              child: Column(
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(10, 5, 0, 0),
                      child: WhiteText(
                        '快速搜尋',
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            fixedSize: Size(
                                MediaQuery.of(context).size.width * 0.3, 30),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/images/btn/search.png',
                                height: 25,
                              ),
                              const Text(
                                '搜尋',
                                style: TextStyle(
                                  color: AppColor.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            fixedSize: Size(
                                MediaQuery.of(context).size.width * 0.3, 30),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/images/btn/cat.png',
                                height: 25,
                              ),
                              const Text(
                                '類別',
                                style: TextStyle(color: AppColor.primary),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            fixedSize: Size(
                                MediaQuery.of(context).size.width * 0.3, 30),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/images/btn/area.png',
                                height: 25,
                              ),
                              const Text(
                                '區域',
                                style: TextStyle(color: AppColor.primary),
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
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(8, 0, 0, 0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.watch_later_outlined,
                            color: Colors.yellow,
                          ),
                          Text('最新', style: TextStyle(color: AppColor.primary)),
                        ],
                      )
                    ],
                  ),
                ),
                Column(
                  children: [
                    Row(
                      children: [
                        TextButton(
                          onPressed: () {},
                          child: Row(
                            children: [
                              const GreyText('更多'),
                              Icon(
                                Icons.arrow_forward_ios,
                                color: AppColor.paragraph,
                                size: 12,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              ],
            ),
            const Divider(
              thickness: 1.2,
              height: 0,
            ),
            ListView.builder(
              shrinkWrap: true,
              primary: false,
              itemCount: _orders.length,
              itemBuilder: (context, index) {
                int priceHistoryLength = _orders[index].priceHistory.length;
                bool isPriceUpdated = priceHistoryLength > 1 &&
                    _orders[index].priceHistory[priceHistoryLength - 2]
                            ['price']! <
                        _orders[index].price;
                bool isOwner = _orders[index].ownerId == _user.id;

                bool isUserInApp =
                    isUserIdInApplicants(_orders[index].applicantsId, _user.id);

                bool isUserTwiceInCancel = isUserTwiceInCancelApplication(
                    _orders[index].cancelApplicantsId, _user.id);

                return isPriceUpdated
                    ? Ribbon(
                        farLength: 48,
                        nearLength: 0,
                        title: word!.extra,
                        titleStyle: TextStyle(
                          fontSize: 12,
                          color: AppColor.paragraph,
                          fontWeight: FontWeight.bold,
                        ),
                        color: AppColor.secondary,
                        child: DealItem(
                          order: _orders[index],
                          isLast: index == _orders.length - 1,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => ViewOrderScreen(
                                  order: _orders[index],
                                  floatingButtonColor: isUserTwiceInCancel
                                      ? AppColor.paragraph
                                      : AppColor.primary,
                                  floatingButtonText: !isOwner
                                      ? isUserInApp
                                          ? Text(
                                              word.applied,
                                              style: TextStyle(
                                                  color: Colors.white),
                                            )
                                          : isUserTwiceInCancel
                                              ? Text(
                                                  '無法申請',
                                                  style: TextStyle(
                                                      color: Colors.white),
                                                )
                                              : Text(
                                                  word.apply,
                                                  style: TextStyle(
                                                      color: Colors.white),
                                                )
                                      : null,
                                  floatingButtonAction: !isOwner
                                      ? isUserInApp
                                          ? null
                                          : isUserTwiceInCancel
                                              ? null
                                              : () async {
                                                  context.loaderOverlay.show();
                                                  try {
                                                    mylat = await getLat();
                                                    mylng = await getLng();
                                                  } catch (_) {
                                                    if (context.mounted) {
                                                      context.loaderOverlay
                                                          .hide();
                                                    }
                                                  }
                                                  if (context.mounted) {
                                                    context.loaderOverlay
                                                        .hide();
                                                  }
                                                  if (_orders[index]
                                                          .address
                                                          ?.latitude !=
                                                      null) {
                                                    double distance =
                                                        await calculateDistance(
                                                            mylat!,
                                                            mylng!,
                                                            _orders[index]
                                                                .address!
                                                                .latitude!,
                                                            _orders[index]
                                                                .address!
                                                                .longitude!);
                                                    double remainingDis =
                                                        double.parse((distance -
                                                                0.8)
                                                            .toStringAsFixed(
                                                                3));
                                                    distance > 0.08
                                                        ? showDialog(
                                                            context: context,
                                                            builder:
                                                                (BuildContext
                                                                    context) {
                                                              return AlertDialog(
                                                                title:
                                                                    Container(
                                                                  child: Text(
                                                                    word!
                                                                        .apply800Alert,
                                                                    textAlign:
                                                                        TextAlign
                                                                            .center,
                                                                    style:
                                                                        TextStyle(
                                                                      color: AppColor
                                                                          .primary,
                                                                    ),
                                                                  ),
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    border:
                                                                        Border(
                                                                      bottom:
                                                                          BorderSide(
                                                                        color: Colors
                                                                            .yellow,
                                                                        width:
                                                                            2.0,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                                content: Text(
                                                                  '${remainingDis} Km ${word.enter800Area}',
                                                                  textAlign:
                                                                      TextAlign
                                                                          .center,
                                                                ),
                                                                actions: [
                                                                  Center(
                                                                    child:
                                                                        Container(
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        color: AppColor
                                                                            .primary,
                                                                        borderRadius:
                                                                            BorderRadius.circular(10.0),
                                                                      ),
                                                                      child:
                                                                          TextButton(
                                                                        child:
                                                                            Text(
                                                                          word.close,
                                                                          textAlign:
                                                                              TextAlign.center,
                                                                          style:
                                                                              TextStyle(color: Colors.white),
                                                                        ),
                                                                        onPressed:
                                                                            () {
                                                                          Navigator.of(context)
                                                                              .pop();
                                                                        },
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              );
                                                            },
                                                          )
                                                        : await Order.applyDeal(
                                                                id: _orders[
                                                                        index]
                                                                    .id)
                                                            .then((value) {
                                                            Navigator.of(
                                                                    context)
                                                                .pushAndRemoveUntil(
                                                              MaterialPageRoute(
                                                                builder: (context) =>
                                                                    DealAppLayout(
                                                                        index:
                                                                            0),
                                                              ),
                                                              (route) => false,
                                                            );
                                                          });
                                                    ;
                                                  } else {
                                                    await Order.applyDeal(
                                                            id: _orders[index]
                                                                .id)
                                                        .then((value) {
                                                      Navigator.of(context)
                                                          .pushAndRemoveUntil(
                                                        MaterialPageRoute(
                                                          builder: (context) =>
                                                              DealAppLayout(
                                                                  index: 0),
                                                        ),
                                                        (route) => false,
                                                      );
                                                    });
                                                  }
                                                }
                                      : null,
                                ),
                              ),
                            );
                          },
                        ),
                      )
                    : DealItem(
                        order: _orders[index],
                        isLast: index == _orders.length - 1,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => ViewOrderScreen(
                                order: _orders[index],
                                floatingButtonColor: !isOwner
                                    ? isUserTwiceInCancel
                                        ? AppColor.paragraph
                                        : null
                                    : null,
                                floatingButtonText: !isOwner
                                    ? isUserInApp
                                        ? Text(
                                            word!.applied,
                                            style:
                                                TextStyle(color: Colors.white),
                                          )
                                        : isUserTwiceInCancel
                                            ? Text(
                                                '無法申請',
                                                style: TextStyle(
                                                    color: Colors.white),
                                              )
                                            : Text(
                                                word!.apply,
                                                style: TextStyle(
                                                    color: Colors.white),
                                              )
                                    : null,
                                floatingButtonAction: !isOwner
                                    ? isUserInApp
                                        ? null
                                        : isUserTwiceInCancel
                                            ? null
                                            : () async {
                                                context.loaderOverlay.show();
                                                try {
                                                  mylat = await getLat();
                                                  mylng = await getLng();
                                                } catch (_) {
                                                  if (context.mounted) {
                                                    context.loaderOverlay
                                                        .hide();
                                                  }
                                                }
                                                if (context.mounted) {
                                                  context.loaderOverlay.hide();
                                                }
                                                if (_orders[index]
                                                        .address
                                                        ?.latitude !=
                                                    null) {
                                                  double distance =
                                                      await calculateDistance(
                                                          mylat!,
                                                          mylng!,
                                                          _orders[index]
                                                              .address!
                                                              .latitude!,
                                                          _orders[index]
                                                              .address!
                                                              .longitude!);
                                                  double remainingDis =
                                                      double.parse((distance -
                                                              0.8)
                                                          .toStringAsFixed(3));
                                                  distance > 0.08
                                                      ? showDialog(
                                                          context: context,
                                                          builder: (BuildContext
                                                              context) {
                                                            return AlertDialog(
                                                              title: Container(
                                                                child: Text(
                                                                  word!
                                                                      .apply800Alert,
                                                                  textAlign:
                                                                      TextAlign
                                                                          .center,
                                                                  style:
                                                                      TextStyle(
                                                                    color: AppColor
                                                                        .primary,
                                                                  ),
                                                                ),
                                                                decoration:
                                                                    BoxDecoration(
                                                                  border:
                                                                      Border(
                                                                    bottom:
                                                                        BorderSide(
                                                                      color: Colors
                                                                          .yellow,
                                                                      width:
                                                                          2.0,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                              content: Text(
                                                                '${remainingDis} Km ${word.enter800Area}',
                                                                textAlign:
                                                                    TextAlign
                                                                        .center,
                                                              ),
                                                              actions: [
                                                                Center(
                                                                  child:
                                                                      Container(
                                                                    decoration:
                                                                        BoxDecoration(
                                                                      color: AppColor
                                                                          .primary,
                                                                      borderRadius:
                                                                          BorderRadius.circular(
                                                                              10.0),
                                                                    ),
                                                                    child:
                                                                        TextButton(
                                                                      child:
                                                                          Text(
                                                                        word.close,
                                                                        textAlign:
                                                                            TextAlign.center,
                                                                        style: TextStyle(
                                                                            color:
                                                                                Colors.white),
                                                                      ),
                                                                      onPressed:
                                                                          () {
                                                                        Navigator.of(context)
                                                                            .pop();
                                                                      },
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            );
                                                          },
                                                        )
                                                      : await Order.applyDeal(
                                                              id: _orders[index]
                                                                  .id)
                                                          .then((value) {
                                                          Navigator.of(context)
                                                              .pushAndRemoveUntil(
                                                            MaterialPageRoute(
                                                              builder: (context) =>
                                                                  DealAppLayout(
                                                                      index: 0),
                                                            ),
                                                            (route) => false,
                                                          );
                                                        });
                                                  ;
                                                } else {
                                                  await Order.applyDeal(
                                                          id: _orders[index].id)
                                                      .then((value) {
                                                    Navigator.of(context)
                                                        .pushAndRemoveUntil(
                                                      MaterialPageRoute(
                                                        builder: (context) =>
                                                            DealAppLayout(
                                                                index: 0),
                                                      ),
                                                      (route) => false,
                                                    );
                                                  });
                                                }
                                              }
                                    : null,
                              ),
                            ),
                          );
                        },
                      );
              },
            )
          ],
        ),
      ),
    );
  }
}
