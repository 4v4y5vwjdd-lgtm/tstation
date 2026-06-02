import 'dart:convert';
import 'dart:io';

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';
import 'package:get_it/get_it.dart';
import 'package:keyboard_detection/keyboard_detection.dart';
import 'package:loader_overlay/loader_overlay.dart';
import '../../../config/definition.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/mystery_not_complete.dart';
import '../../../models/mystery_order.dart';
import '../../../models/mystery_payment.dart';
import '../../../models/partner.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/input_decorations.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';
import '../../../widgets/composes/doer_completion_info_box.dart';
import '../../../widgets/layout_box.dart';
import '../../../widgets/reply_negotiation_timeline.dart';
import '../../order/widgets/form_fields/photo_form_field.dart';
import '../../../main.dart';
import '../../jury/jury_dispute_api.dart';
import '../../jury/jury_dispute_entry.dart';
import '../../jury/jury_escalation_section.dart';
import '../../jury/jury_supplement_submit_screen.dart';
import '../../order/apis/mystery_debate_api.dart';
import '../deal_record/do_mystery_screen.dart';
import '../deal_record/post_mystery_screen.dart';
import '../../../widgets/mystery_details_box.dart';



/// 争议回复页面
class MysteryReplyScreen extends StatefulWidget {
  final MysteryOrder order;
  final Partner partner;
  final MysteryNotComplete notCompleted;
  final bool isOwner;
  final MysteryDeal deal;
  final MysteryPayment payment;
  /// 为 true 时（例如从「提出未完成」提交后进入）：返回键落到盲盒订单记录争议 Tab。
  final bool exitToDisputeRecordsTabOnBack;
  final bool partyRequestPrefetched;
  final Map<String, dynamic>? prefetchedPartyRequest;
  const MysteryReplyScreen({
    super.key,
    required this.order,
    required this.partner,
    required this.notCompleted,
    required this.isOwner,
    required this.deal,
    required this.payment,
    this.exitToDisputeRecordsTabOnBack = false,
    this.partyRequestPrefetched = false,
    this.prefetchedPartyRequest,
  });

  @override
  State<MysteryReplyScreen> createState() => _MysteryReplyScreenState();
}

class _MysteryReplyScreenState extends State<MysteryReplyScreen> {
  final TextEditingController _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool agree = true;
  /*int? paymentId;
  String? paymentMethod;
  String? paymentTime;*/
  String? finishTime;
  String? replyTime;
  final User user = GetIt.instance.get<User>();
  int? autoNotCompleteTime;
  int? autoCompleteTime;
  bool notAccept = false;
  final KeyboardDetectionController _debatePhotoKeyboard = KeyboardDetectionController();
  List<File> _debateReplyPhotos = [];
  late MysteryNotComplete _notCompleted;
  bool _juryPartyConsentPendingChecked = false;
  bool _juryPartyConsentPending = false;
  Map<String, dynamic>? _juryPartyRequestMap;

  @override
  void initState() {
    _notCompleted = widget.notCompleted;
    /*paymentId = widget.payment?.id;
    paymentMethod = widget.payment?.paymentMethod;
    paymentTime = widget.payment?.paymentTime;*/

    // TODO 改成完成时间
    finishTime = localTimezone(widget.order.updatedAt);
    replyTime = localTimezone(_notCompleted.createTime);
    autoNotCompleteTime = (_notCompleted.updateTime.millisecondsSinceEpoch +
        (int.tryParse(Global.settings['not_complete_time']?.toString() ?? '') ?? 0) * 60 * 1000);
    autoCompleteTime = (_notCompleted.updateTime.millisecondsSinceEpoch +
        (int.tryParse(Global.settings['complete_time']?.toString() ?? '') ?? 0) * 60 * 1000);
    super.initState();
    if (widget.partyRequestPrefetched) {
      _applyPrefetchedPartyRequest(widget.prefetchedPartyRequest);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final pr = await JuryDisputeApi.getPartyRequestByOrder(
          widget.order.id,
          showErrorToast: false,
        );
        if (!mounted) {
          return;
        }
        _applyPrefetchedPartyRequest(pr);
      });
    }
  }

  void _applyPrefetchedPartyRequest(Map<String, dynamic>? prSnap) {
    if (!mounted) {
      return;
    }
    final pending = JuryDisputeApi.isPartyRequestMapPending(prSnap);
    setState(() {
      _juryPartyConsentPendingChecked = true;
      _juryPartyConsentPending = pending;
      _juryPartyRequestMap = pending && prSnap != null
          ? Map<String, dynamic>.from(prSnap)
          : null;
    });
  }

  String _juryPartyConsentPendingLabel(BuildContext context) {
    final l = L10n.of(context)!;
    final m = _juryPartyRequestMap;
    if (m != null && JuryDisputeApi.isPartyConsentRequestedByUser(m, user.id)) {
      return l.juryPartyCasePendingCounterpartyTitle;
    }
    if (m != null) {
      return l.juryPartyCasePendingYourConsentTitle;
    }
    return l.juryPartyCasePendingCounterpartyTitle;
  }

  Future<void> _onRequestJuryMystery() async {
    final l = L10n.of(context)!;
    final supplement = await JurySupplementSubmitScreen.open(
      context,
      title: l.juryDisputeConfirmTitle,
      message: l.juryDisputeConfirmMsg,
      hintText: l.juryPartyConsentAcceptSupplementHint,
    );
    if (supplement == null) {
      return;
    }
    Map<String, dynamic>? pr;
    final overlayCtx = navigatorKey.currentContext ?? context;
    try {
      overlayCtx.loaderOverlay.show();
      pr = await JuryDisputeApi.requestMysteryPartyConsent(
        widget.order.id,
        supplementRemarks: supplement.remarks.isEmpty ? null : supplement.remarks,
        supplementImagesBase64: supplement.imagesBase64,
      );
    } finally {
      overlayCtx.loaderOverlay.hide();
    }
    if (pr == null) {
      return;
    }
    if (!JuryDisputeApi.isPartyConsentResultOpenJuryCase(pr)) {
      AppToast.info(L10n.of(context)!.juryPartyConsentRequestedToast);
    }
    await JuryDisputeEntry.openMysteryJuryProgress(
      widget.order.id,
      initialPartyRequest:
      JuryDisputeApi.isPartyConsentResultOpenJuryCase(pr) ? null : pr,
    );
  }

  void _exitToDisputeRecordsTab() {
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (context) => widget.isOwner
            ? const PostMysteryScreen(tabIndex: 4)
            : const DoMysteryScreen(tabIndex: 4),
      ),
          (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scaffold = Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            if (widget.exitToDisputeRecordsTabOnBack) {
              _exitToDisputeRecordsTab();
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
        title: Text(
          L10n.of(context)!.orderContent,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                LayoutBox(
                  title: L10n.of(context)!.notComplete,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
                    child: Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '${L10n.of(context)!.orderNumber}: ',
                                  style: TextStyle(
                                    color: AppColor.title,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '${widget.payment.orderId}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            Row(
                              children: [
                                Text(
                                  '${L10n.of(context)!.startTime}: ',
                                  style: TextStyle(
                                    color: AppColor.title,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(

                                  localTimezone(widget.order.createdAt) ?? '',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                            //  完成时间
                            if (widget.order.completedAt != null) ...[
                              const SizedBox(
                                height: 5,
                              ),
                              Row(
                                children: [
                                  Text(
                                    '${L10n.of(context)!.finishTime}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    //  完成时间
                                    localTimezone(widget.order.completedAt) ?? '',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(
                              height: 5,
                            ),
                            Row(
                              children: [
                                Text(
                                  '${L10n.of(context)!.proposeTime}: ',
                                  style: TextStyle(
                                    color: AppColor.title,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  replyTime ?? '',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                MysteryDetailsBox(
                  order: widget.order,
                  isOwner: widget.isOwner,
                  counterparty: widget.partner,
                  showBackground: false,
                  showContent: false,
                  titleAlignedWithPrice: true,
                ),
                if (widget.order.evident != null ||
                    widget.order.completedRemark != null) ...[
                  const SizedBox(height: 10),
                  DoerCompletionInfoBox(
                    finishTime: widget.order.completedAt,
                    remarks: widget.order.completedRemark,
                    evidentUrl: widget.order.evident,
                  ),
                ],
                const SizedBox(
                  height: 10,
                ),
                LayoutBox(
                  title: L10n.of(context)!.proposedReasons2,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ReplyNegotiationTimeline(
                          l: L10n.of(context)!,
                          currentUserId: user.id,
                          reasons: _notCompleted.reasons,
                          comment: _notCompleted.comment,
                          responses: _notCompleted.responses,
                          openingAuthorUserId: _notCompleted.doerId,
                          openingTimeLabel: replyTime ?? '',
                        ),
                        if (_notCompleted.lastResponseId == user.id) ...[
                          const SizedBox(
                            height: 8,
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                L10n.of(context)!
                                    .waitingRespond(widget.isOwner ? L10n.of(context)!.dealer : L10n.of(context)!.doer),
                                style: TextStyle(
                                  color: AppColor.secondary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(
                                width: 5,
                              ),
                              if (_juryPartyConsentPendingChecked && _juryPartyConsentPending)
                                Expanded(
                                  child: Text(
                                    _juryPartyConsentPendingLabel(context),
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 13,
                                      height: 1.3,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                )
                              else
                                CountdownTimer(
                                  endTime: widget.isOwner ? autoNotCompleteTime : autoCompleteTime,
                                  widgetBuilder: (context, time) => Text(
                                    durationFormat(
                                      Duration(
                                        milliseconds: (widget.isOwner ? autoNotCompleteTime : autoCompleteTime)! -
                                            DateTime.now().millisecondsSinceEpoch,
                                      ),
                                      TimeFormat.units,
                                    ),
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.9,
                            child: Text(
                              widget.isOwner
                                  ? L10n.of(context)!.doerWaitingRespondTip2
                                  : L10n.of(context)!.dealerWaitingRespondTip2,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.paragraph,
                              ),
                              maxLines: 2,
                            ),
                          ),
                        ] else ...[
                          const SizedBox(
                            height: 8,
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                L10n.of(context)!.respondNow,
                                style: TextStyle(
                                  color: AppColor.secondary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(
                                width: 5,
                              ),
                              if (_juryPartyConsentPendingChecked && _juryPartyConsentPending)
                                Expanded(
                                  child: Text(
                                    _juryPartyConsentPendingLabel(context),
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 13,
                                      height: 1.3,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                )
                              else
                                Flexible(
                                  child: CountdownTimer(
                                    endTime: widget.isOwner ? autoNotCompleteTime : autoCompleteTime,
                                    widgetBuilder: (context, time) => Text(
                                      durationFormat(
                                        Duration(
                                          milliseconds: (widget.isOwner ? autoNotCompleteTime : autoCompleteTime)! -
                                              DateTime.now().millisecondsSinceEpoch,
                                        ),
                                        TimeFormat.units,
                                      ),
                                      style: TextStyle(
                                        color: AppColor.title,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                )
                            ],
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.9,
                            child: Text(
                              widget.isOwner
                                  ? L10n.of(context)!.doerNoRespondTip2
                                  : L10n.of(context)!.dealerNoRespondTip2,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.paragraph,
                              ),
                              maxLines: 2,
                            ),
                          ),
                          const SizedBox(
                            height: 8,
                          ),
                          if (notAccept)
                            Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  PhotoFormField(
                                    keyboardController: _debatePhotoKeyboard,
                                    boxWidth: 120,
                                    boxHeight: 120,
                                    capacity: 2,
                                    thumbnails: null,
                                    initialValues: null,
                                    onChanged: (images) => setState(() {
                                      _debateReplyPhotos = images ?? [];
                                    }),
                                    onLoaded: (_) {},
                                  ),
                                  const SizedBox(height: 12),
                                  TextFormField(
                                    maxLength: 500,
                                    controller: _controller,
                                    onChanged: (_) => setState(() {
                                      // to update the counterText
                                    }),
                                    maxLines: 5,
                                    keyboardType: TextInputType.multiline,
                                    decoration: OlDealInputDecoration(
                                      counterText: '${_controller.text.length} / 500',
                                      counterStyle: TextStyle(
                                        color: AppColor.paragraph,
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(
                                        vertical: 10.0,
                                        horizontal: 10.0,
                                      ),
                                      hintText: L10n.of(context)!.disputeReplyHint,
                                      hintStyle: const TextStyle(
                                        fontSize: 15,
                                      ),
                                    ),
                                    style: const TextStyle(
                                      fontSize: 15,
                                    ),
                                    minLines: 5,
                                    validator: (value) {
                                      if (value == null || value.trim().isEmpty || value.trim().length < 10) {
                                        return L10n.of(context)!.responseLimit;
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (_notCompleted.lastResponseId != user.id) ...[
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      '*${widget.isOwner ? L10n.of(context)!.doerAgreeNotCompleteTip2 : L10n.of(context)!.dealerAgreeNotCompleteTip2}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColor.paragraph,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 150,
                        child: FloatingActionButton.extended(
                          heroTag: null,
                          elevation: 0,
                          highlightElevation: 0,
                          backgroundColor: AppColor.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                          onPressed: () async {
                            // 不接受
                            if (notAccept) {
                              if (!_formKey.currentState!.validate()) return;
                              final l = L10n.of(context)!;
                              final confirmed = await showMaterialConfirmDialog(
                                context,
                                title: l.reject,
                                message: l.rejectNotCompleteConfirmMsg,
                                confirmLabel: l.submit,
                              );
                              if (!confirmed || !context.mounted) return;
                              setState(() {});
                              try {
                                context.loaderOverlay.show();
                                final updated = await MysteryDebateApi.reply(
                                  orderId: widget.order.id,
                                  agree: 0,
                                  response: _controller.text,
                                  responseImagesBase64: _debateReplyPhotos.isEmpty
                                      ? null
                                      : _debateReplyPhotos.map((f) => base64Encode(f.readAsBytesSync())).toList(),
                                );
                                if (!context.mounted) return;
                                setState(() {
                                  _notCompleted = updated;
                                  notAccept = false;
                                  _controller.clear();
                                  _debateReplyPhotos = [];
                                  replyTime = localTimezone(updated.createTime);
                                  autoNotCompleteTime = (updated.updateTime.millisecondsSinceEpoch +
                                      (int.tryParse(Global.settings['not_complete_time']?.toString() ?? '') ??
                                          0) *
                                          60 *
                                          1000);
                                  autoCompleteTime = (updated.updateTime.millisecondsSinceEpoch +
                                      (int.tryParse(Global.settings['complete_time']?.toString() ?? '') ?? 0) *
                                          60 *
                                          1000);
                                });
                                _formKey.currentState?.reset();
                              } catch (e) {
                                AppToast.alert(e.toString());
                              } finally {
                                if (context.mounted) context.loaderOverlay.hide();
                              }
                            } else {
                              setState(() {
                                notAccept = true;
                              });
                            }
                          },
                          label: Text(
                            L10n.of(context)!.reject,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      SizedBox(
                        width: 150,
                        child: FloatingActionButton.extended(
                          heroTag: null,
                          elevation: 0,
                          highlightElevation: 0,
                          backgroundColor: AppColor.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                          onPressed: () async {
                            // TODO 接受
                            mysteryAcceptReplyDialog(
                              context: context,
                              order: widget.order,
                              formKey: GlobalKey<FormState>(),
                              controller: TextEditingController(),
                              isOwner: widget.isOwner,
                            );
                          },
                          label: Text(
                            L10n.of(context)!.accept,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (juryEscalationEligible(
                  agree: _notCompleted.agree,
                  juryRequested: _notCompleted.juryRequested,
                  responses: _notCompleted.responses,
                ))
                  JuryEscalationSection(onRequestJury: _onRequestJuryMystery),
                SizedBox(height: MediaQuery.of(context).padding.bottom + 36),
              ],
            ),
          ),
        ),
      ),
    );
    if (!widget.exitToDisputeRecordsTabOnBack) {
      return scaffold;
    }
    return CustomWillPopScope(
      onWillPop: () async {
        _exitToDisputeRecordsTab();
        return false;
      },
      child: scaffold,
    );
  }
}
