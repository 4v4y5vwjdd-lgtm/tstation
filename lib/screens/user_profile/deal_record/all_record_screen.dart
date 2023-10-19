import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_dialogs/dialogs.dart';
import 'package:material_dialogs/shared/types.dart';

import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/partner.dart';
import '../../../models/review.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart' as toast;
import '../../order/order_screen.dart';
import '../../order/view_order_screen.dart';
import '../widgets/deal_record.dart';
import '../widgets/no_record.dart';

import 'post_deal_records_screen.dart';
import 'reply_screen.dart';
import 'review_screen.dart';
import 'static_records/cancelled_deal_screen.dart';
import 'static_records/closed_deal_screen.dart';
import 'static_records/completed_deal_screen.dart';
import 'static_records/failed_deal_screen.dart';
import 'waiting_deal_screen.dart';

GetIt _getIt = GetIt.instance;

class AllRecordScreen extends StatefulWidget {
  final bool isCreatedDeals;
  const AllRecordScreen({
    super.key,
    required this.isCreatedDeals,
  });

  @override
  State<AllRecordScreen> createState() => _AllRecordScreenState();
}

class _AllRecordScreenState extends State<AllRecordScreen> {
  final List<Order> _order = [];

  bool _hasMore = true;
  int _page = 1; // API pagination
  bool _isLoading = true; // Init & refresh loading
  bool _isFetching = false; // Scroll fetching loading
  final ScrollController _scrollController = ScrollController();

  User user = _getIt.get<User>();

  Future<Widget> _pagePresetByStatus(Order order) async {
    int? statusId = widget.isCreatedDeals ? order.statusId : order.acceptStatusId;
    switch (statusId) {
      case 11:
        return ViewOrderScreen(
          order: order,
          floatingButtonText: Text(
            '更改資料',
            style: TextStyle(
              color: AppColor.paragraph,
            ),
          ),
          floatingButtonColor: AppColor.secondary.withOpacity(0.7),
          floatingButtonAction: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => OrderScreen(
                  order: order,
                ),
              ),
            );
          },
          secondaryButtonText: const Text(
            '確定刊登',
            style: TextStyle(color: Colors.white),
          ),
          secondaryButtonColor: AppColor.primary.withOpacity(0.7),
          secondaryButtonAction: () async {
            await Order.publishDeal(id: order.id);
            if (context.mounted) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => const PostDealRecordsScreen(tabIndex: 1),
                ),
              );
            }
          },
        );
      case 12:
        bool applied = order.applicantsId != null && order.applicantsId!.isNotEmpty;
        return ViewOrderScreen(
          order: order,
          floatingButtonText: Text(
            applied ? '關閉任務' : '取消刊登',
            style: const TextStyle(
              color: Colors.white,
            ),
          ),
          floatingButtonColor: AppColor.error.withOpacity(0.9),
          floatingButtonAction: () async {
            if (applied) {
              String? errorMsg;
              final GlobalKey formKey = GlobalKey<FormState>();
              final TextEditingController controller = TextEditingController();
              passwordDialog(
                context: context,
                title: '關閉任務',
                titleStyle: const TextStyle(
                  color: Colors.black,
                  fontSize: 17,
                ),
                controller: controller,
                formKey: formKey as GlobalKey<FormState>,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '密碼不得爲空';
                  }
                  if (errorMsg != null) {
                    return errorMsg;
                  }
                  return null;
                },
                mainButton: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: AppColor.error,
                  ),
                  onPressed: () async {
                    errorMsg = null;
                    closeKeyboard();
                    if (!((formKey.currentState as FormState).validate())) {
                      return;
                    }
                    await Order.closeDeal(
                      id: order.id,
                      password: controller.text,
                    ).then((value) {
                      Navigator.of(context).pop();
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => const AllRecordScreen(
                            isCreatedDeals: true,
                          ),
                        ),
                      );
                    }).catchError((error) {
                      setState(() {
                        errorMsg = error.toString().replaceFirst('Exception: ', '');
                      });
                      (formKey.currentState as FormState).validate();
                    });
                  },
                  child: const Text(
                    '確定',
                    style: TextStyle(
                      color: Colors.white,
                    ),
                  ),
                ),
                backButtonColor: Colors.transparent,
                backButtonTextColor: AppColor.paragraph,
              );
            } else {
              await Order.unpublishDeal(id: order.id);
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => const PostDealRecordsScreen(tabIndex: 0),
                  ),
                );
              }
            }
          },
          secondaryButtonText: applied
              ? Text(
                  '查看${(order.applicantsId?.length ?? 0) + (order.cancelApplicantsId?.length ?? 0)}個申請',
                  style: TextStyle(color: AppColor.paragraph),
                )
              : const Text(
                  '任務費加碼',
                  style: TextStyle(color: Colors.white),
                ),
          secondaryButtonAction: applied
              ? () {
                  viewApplicationDialog(
                    order: order,
                    context: context,
                  );
                }
              : () {
                  // Apply page bottom modal
                  showPriceUpdateModal(
                    order: order,
                    originalPrice: order.price,
                    formKey: GlobalKey<FormState>(),
                    context: context,
                  );
                },
          secondaryButtonColor: applied ? AppColor.secondary.withOpacity(0.7) : AppColor.primary.withOpacity(0.7),
        );
      case 14:
        context.loaderOverlay.show();
        Map<String, dynamic> paymentDetails = await Order.getDealPaymentDetails(id: order.id);
        Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(id: order.id);
        Partner partner = (await Order.fetchApplicantsData(id: order.id))[0][0];
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return WaitingDealScreen(
          order: order,
          paymentDetails: paymentDetails,
          replyDetails: replyDetails,
          partner: partner,
          isOwner: true,
        );
      case 15:
        if (context.mounted) {
          context.loaderOverlay.show();
        }
        Map<String, dynamic> paymentDetails = (await Order.getDealPaymentDetails(id: order.id));
        Partner partner = (await Order.fetchApplicantsData(id: order.id))[0][0];
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return ReviewScreen(
          order: order,
          partner: partner,
          paymentDetails: paymentDetails,
          isOwner: true,
        );
      case 16:
        if (context.mounted) {
          context.loaderOverlay.show();
        }
        Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(id: order.id);
        Map<String, dynamic> paymentDetails = {};
        Order? cancelledOrder;
        if (replyDetails != null) {
          paymentDetails = await Order.getDealPaymentDetails(id: replyDetails['deal_id']);
          cancelledOrder = (await Order.getDealById(id: replyDetails['deal_id']));
        }
        Partner partner = (await Order.fetchApplicantsData(id: order.id))[0][0];
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return ReplyScreen(
          order: order,
          partner: partner,
          paymentDetails: paymentDetails,
          replyDetails: replyDetails,
          cancelledOrder: cancelledOrder,
          isOwner: true,
        );
      case 17:
      case 25:
        if (context.mounted) {
          context.loaderOverlay.show();
        }
        Map<String, dynamic>? declinedDetails = await Order.getDeclinedDetails(id: order.id);
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return ClosedDealScreen(
          order: order,
          declinedDetails: declinedDetails,
        );
      case 18:
        if (context.mounted) {
          context.loaderOverlay.show();
        }
        Map<String, dynamic> paymentDetails = (await Order.getDealPaymentDetails(id: order.id));
        Review? review = (await Order.getReview(userId: user.id!, dealId: order.id));
        Partner partner = (await Order.fetchApplicantsData(id: order.id))[0][0];
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return CompletedDealScreen(
          order: order,
          partner: partner,
          paymentDetails: paymentDetails,
          review: review,
        );
      case 19:
        if (context.mounted) {
          context.loaderOverlay.show();
        }
        Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(id: order.id);
        Map<String, dynamic> paymentDetails = {};
        Order? cancelledOrder;
        if (replyDetails != null) {
          paymentDetails = await Order.getDealPaymentDetails(id: replyDetails['deal_id']);
          cancelledOrder = (await Order.getDealById(id: replyDetails['deal_id']));
        }
        Partner dealer = (await Order.fetchOwnerData(id: order.id))[0];
        Partner doer = (await Order.fetchApplicantsData(id: order.id))[0][0];
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return CancelledDealScreen(
          order: cancelledOrder,
          paymentDetails: paymentDetails,
          replyDetails: replyDetails ?? {},
          dealer: dealer,
          doer: doer,
        );
      case 20:
        return ViewOrderScreen(
          order: order,
          floatingButtonText: const Text(
            '取消申請',
            style: TextStyle(color: Colors.white),
          ),
          floatingButtonAction: () {
            Dialogs.materialDialog(
              context: context,
              customViewPosition: CustomViewPosition.BEFORE_ACTION,
              customView: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  children: [
                    const Text(
                      '取消申請',
                      style: TextStyle(
                        color: AppColor.primary,
                        fontSize: 20,
                      ),
                    ),
                    const Divider(
                      color: AppColor.secondary,
                      thickness: 2,
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    Text(
                      '確定要取消申請任務?',
                      style: TextStyle(color: AppColor.paragraph),
                    ),
                    const SizedBox(
                      height: 8,
                    ),
                    Text(
                      '*同一任務最多只能申請兩次',
                      style: TextStyle(
                        color: AppColor.paragraph.withOpacity(0.7),
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.32,
                      height: 35,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: Text(
                          '否',
                          style: TextStyle(
                            color: AppColor.paragraph,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.32,
                      height: 35,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: AppColor.secondary,
                        ),
                        onPressed: () async {
                          await Order.cancelApplication(id: order.id).then((value) {
                            Navigator.of(context).popUntil(
                              (route) => route.isFirst,
                            );
                          });
                        },
                        child: Text(
                          '是',
                          style: TextStyle(
                            color: AppColor.paragraph,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
          floatingButtonColor: AppColor.primary,
        );
      case 21:
        if (context.mounted) {
          context.loaderOverlay.show();
        }
        Map<String, dynamic> paymentDetails = await Order.getDealPaymentDetails(id: order.id);
        Partner partner = (await Order.fetchOwnerData(id: order.id))[0];
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return WaitingDealScreen(
          order: order,
          partner: partner,
          replyDetails: null,
          paymentDetails: paymentDetails,
          isOwner: false,
        );
      case 22:
        if (context.mounted) {
          context.loaderOverlay.show();
        }
        Map<String, dynamic> paymentDetails = await Order.getDealPaymentDetails(id: order.id);
        Partner partner = (await Order.fetchOwnerData(id: order.id))[0];
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return WaitingDealScreen(
          order: order,
          partner: partner,
          replyDetails: null,
          paymentDetails: paymentDetails,
          isOwner: false,
          enableReminder: true,
        );
      case 23:
        if (context.mounted) {
          context.loaderOverlay.show();
        }
        Partner partner = (await Order.fetchOwnerData(id: order.id))[0];
        Map<String, dynamic> paymentDetails = (await Order.getDealPaymentDetails(id: order.id));
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return ReviewScreen(
          order: order,
          partner: partner,
          isOwner: false,
          paymentDetails: paymentDetails,
        );
      case 26:
        if (context.mounted) {
          context.loaderOverlay.show();
        }
        Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(id: order.id);
        Map<String, dynamic> paymentDetails = {};
        Order? cancelledOrder;
        if (replyDetails != null) {
          paymentDetails = await Order.getDealPaymentDetails(id: replyDetails['deal_id']);
          cancelledOrder = (await Order.getDealById(id: replyDetails['deal_id']));
        }
        Partner dealer = (await Order.fetchOwnerData(id: order.id))[0];
        Partner doer = (await Order.fetchApplicantsData(id: order.id))[0][0];
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return CancelledDealScreen(
          order: cancelledOrder,
          paymentDetails: paymentDetails,
          replyDetails: replyDetails ?? {},
          dealer: dealer,
          doer: doer,
        );
      case 28:
        if (context.mounted) {
          context.loaderOverlay.show();
        }
        Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(id: order.id);
        Map<String, dynamic> paymentDetails = {};
        if (replyDetails != null) {
          paymentDetails = await Order.getDealPaymentDetails(id: replyDetails['deal_id']);
        }
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return FailedDealScreen(
          order: order,
          paymentDetails: paymentDetails,
          isOwner: true,
          replyDetails: replyDetails ?? {},
        );
      case 29:
        if (context.mounted) {
          context.loaderOverlay.show();
        }
        Map<String, dynamic> paymentDetails = (await Order.getDealPaymentDetails(id: order.id));
        Review? review = (await Order.getReview(userId: user.id!, dealId: order.id));
        Partner partner = (await Order.fetchOwnerData(id: order.id))[0];
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return CompletedDealScreen(
          order: order,
          partner: partner,
          paymentDetails: paymentDetails,
          review: review,
        );
      case 30:
        if (context.mounted) {
          context.loaderOverlay.show();
        }
        Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(id: order.id);
        Map<String, dynamic> paymentDetails = {};
        if (replyDetails != null) {
          paymentDetails = await Order.getDealPaymentDetails(id: replyDetails['deal_id']);
        }
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return FailedDealScreen(
          order: order,
          paymentDetails: paymentDetails,
          isOwner: false,
          replyDetails: replyDetails ?? {},
        );
      case 32:
        if (context.mounted) {
          context.loaderOverlay.show();
        }
        Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(id: order.id);
        Map<String, dynamic> paymentDetails = {};
        Order? cancelledOrder;
        if (replyDetails != null) {
          paymentDetails = await Order.getDealPaymentDetails(id: replyDetails['deal_id']);
          cancelledOrder = order.statusId == 19 ? (await Order.getDealById(id: replyDetails['deal_id'])) : null;
        }
        Partner partner = (await Order.fetchOwnerData(id: order.id))[0];
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return ReplyScreen(
          order: order,
          partner: partner,
          paymentDetails: paymentDetails,
          replyDetails: replyDetails,
          cancelledOrder: cancelledOrder,
          isOwner: false,
        );
      default:
        return Container();
    }
  }

  Future<void> _fetchHistory() async {
    if (_isFetching) return;
    _isFetching = true;

    try {
      PaginatedData<List<Order>>? record = widget.isCreatedDeals
          ? await User.fetchUserDealHistory(
              page: _page,
              userId: user.id!,
            )
          : await User.fetchUserAcceptDealHistory(
              page: _page,
              userId: user.id!,
            );
      if (record!.data.isNotEmpty) {
        setState(() {
          if (!record.hasNextPage()) {
            _hasMore = false;
          }
          _order.addAll([...record.data]);
          _isFetching = false;
          _page++;
        });
      } else {
        setState(() {
          _hasMore = false;
        });
      }
    } catch (e) {
      toast.warn('無法取得記錄');
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _isLoading = true;
      _isFetching = false;
      _hasMore = true;
      _page = 1;
      _order.clear();
    });
    context.loaderOverlay.show();
    await _fetchHistory();
    _isLoading = false;
    if (context.mounted) context.loaderOverlay.hide();
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      await _fetchHistory();
      if (context.mounted) context.loaderOverlay.hide();
      _isLoading = false;
      setState(() {});
    });

    _scrollController.addListener(() async {
      if (_scrollController.position.extentAfter < 300) {
        await _fetchHistory();
      }
    });

    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          elevation: 0.0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
          title: Text(
            widget.isCreatedDeals ? '發DEAL' : '做DEAL',
            style: const TextStyle(fontSize: 18.0, color: Colors.white),
          ),
          centerTitle: true,
        ),
        body: ScrollConfiguration(
          behavior: DisableScrollGlow(),
          child: SingleChildScrollView(
            child: !_isLoading
                ? _order.isNotEmpty
                    ? RefreshIndicator.adaptive(
                        onRefresh: _refresh,
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width,
                          height: MediaQuery.of(context).size.height * 0.9,
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            controller: _scrollController,
                            itemCount: _order.length + 1,
                            itemBuilder: (context, index) {
                              if (index < _order.length) {
                                return Column(
                                  children: [
                                    DealRecord(
                                      order: _order[index],
                                      displayStatus: widget.isCreatedDeals
                                          ? _order[index].statusName
                                          : _order[index].acceptStatusName,
                                      onTap: () async {
                                        Widget page = await _pagePresetByStatus(_order[index]);
                                        if (context.mounted) {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (context) => page,
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                    index != _order.length - 1 || _order.length < 4
                                        ? const Divider(
                                            thickness: 1.1,
                                            height: 0,
                                            indent: 0,
                                          )
                                        : Container(),
                                  ],
                                );
                              } else {
                                return _hasMore == true
                                    ? const Padding(
                                        padding: EdgeInsets.all(20.0),
                                        child: Center(
                                          child: CircularProgressIndicator.adaptive(),
                                        ),
                                      )
                                    : Container();
                              }
                            },
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _refresh,
                        child: const NoRecord(),
                      )
                : Container(),
          ),
        ));
  }
}
