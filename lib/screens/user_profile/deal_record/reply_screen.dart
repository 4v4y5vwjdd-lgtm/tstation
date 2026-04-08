import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';
import 'package:get_it/get_it.dart';
import 'package:keyboard_detection/keyboard_detection.dart';
import 'package:loader_overlay/loader_overlay.dart';
import '../../../config/definition.dart';
import '../../../l10n/l10n.dart';
import '../../../models/not_completed.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../models/payment.dart';
import '../../../models/translation.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/input_decorations.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/common.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../widgets/layout_box.dart';
import '../../order/widgets/form_fields/photo_form_field.dart';
import '../widgets/deal_record.dart';
import '../../jury/jury_dispute_api.dart';
import '../../jury/jury_escalation_section.dart';
import '../../jury/jury_party_case_screen.dart';

import 'do_deal_records_screen.dart';
import 'post_deal_records_screen.dart';


/// 争议回复页面
class ReplyScreen extends StatefulWidget {
  final Order order;
  final Partner partner;
  final Payment? payment;
  final NotCompleted notCompleted;
  final bool isOwner;
  const ReplyScreen({
    super.key,
    required this.order,
    required this.partner,
    required this.payment,
    required this.notCompleted,
    required this.isOwner,
  });

  @override
  State<ReplyScreen> createState() => _ReplyScreenState();
}

class _ReplyScreenState extends State<ReplyScreen> {
  final TextEditingController _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool agree = true;
  String? paymentId;
  String? paymentMethod;
  String? paymentTime;
  String? finishTime;
  String? replyTime;
  late bool proposedByDealer;
  final User user = GetIt.instance.get<User>();
  int? autoNotCompleteTime;
  int? autoCompleteTime;
  bool notAccept = false;
  final KeyboardDetectionController _debatePhotoKeyboard = KeyboardDetectionController();
  List<File> _debateReplyPhotos = [];

  @override
  void initState() {
    paymentId = widget.payment?.paymentId;
    paymentMethod = widget.payment?.paymentMethod;
    paymentTime = widget.payment?.paymentTime;
    finishTime = localTimezone(widget.order.completeTime);
    replyTime = localTimezone(widget.notCompleted.createTime);
    proposedByDealer = widget.order.owner?.id == widget.partner.id;
    autoNotCompleteTime = (widget.notCompleted.updateTime.millisecondsSinceEpoch +
        (int.tryParse(Global.settings['not_complete_time']) ?? 0) * 86400000);
    autoCompleteTime = (widget.notCompleted.updateTime.millisecondsSinceEpoch +
        (int.tryParse(Global.settings['complete_time']) ?? 0) * 86400000);
    super.initState();
  }

  Future<void> _onRequestJuryDeal() async {
    final go = await showJuryDisputeConfirmDialog(context);
    if (go != true || !mounted) {
      return;
    }
    context.loaderOverlay.show();
    final opened = await JuryDisputeApi.openDealCase(widget.order.id);
    if (mounted) {
      context.loaderOverlay.hide();
    }
    if (!mounted || opened == null) {
      return;
    }
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => JuryPartyCaseScreen.deal(dealId: widget.order.id),
      ),
    );
  }

  Widget _responseEntryImagesRow(dynamic entry) {
    if (entry is! Map) {
      return const SizedBox.shrink();
    }
    final raw = entry['images'];
    if (raw is! List || raw.isEmpty) {
      return const SizedBox.shrink();
    }
    final urls = <String>[];
    for (final e in raw) {
      if (e is Map && e['url'] != null) {
        final u = e['url'].toString();
        if (u.isNotEmpty) {
          urls.add(u);
        }
      }
    }
    if (urls.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: urls
            .map(
              (url) => ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              width: 72,
              height: 72,
              child: CachedNetworkImage(
                httpHeaders: getImageHeaders(),
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (_, __) => const ColoredBox(
                  color: Color(0xFFEEEEEE),
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
                fadeInDuration: Duration.zero,
                fadeOutDuration: Duration.zero,
              ),
            ),
          ),
        )
            .toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) {
                return widget.isOwner
                    ? const PostDealRecordsScreen(tabIndex: 4)
                    : const DoDealRecordsScreen(tabIndex: 4);
              }),
            );
          },
        ),
        title: Text(
          widget.isOwner ? L10n.of(context)!.postDeal : L10n.of(context)!.doDeal,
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
                                  '${L10n.of(context)!.transactionNumber}: ',
                                  style: TextStyle(
                                    color: AppColor.title,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '${widget.payment?.orderId}',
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
                                  localTimezone(widget.order.startTime) ?? '',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                            if (widget.order.completeTime != null) ...[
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
                                    localTimezone(widget.order.completeTime) ?? '',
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
                LayoutBox(
                  title: L10n.of(context)!.dealDetail,
                  child: DealRecord(
                    order: widget.order,
                    disableDate: true,
                  ),
                ),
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
                        if (widget.notCompleted.csSupport) ...[
                          Text(
                            L10n.of(context)!.csProcessing,
                            style: TextStyle(
                              color: AppColor.secondary,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          Text(
                            L10n.of(context)!.csProcessingTip,
                            style: TextStyle(
                              color: AppColor.secondary,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                        ],
                        Row(
                          children: [
                            Flexible(
                              child: Wrap(
                                runSpacing: 5,
                                spacing: 5,
                                children: [
                                  Text(
                                    '${L10n.of(context)!.proposedReasons}: ',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColor.primary,
                                    ),
                                  ),
                                  for (var reason in widget.notCompleted.reasons) ...[
                                    Text(
                                      '#${Translation.fromFieldName('name', reason).get(AppLocalization.currentLocale!)}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: AppColor.paragraph,
                                      ),
                                    ),
                                  ]
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 5,
                        ),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '${L10n.of(context)!.detailComment}: ',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColor.primary,
                                ),
                              ),
                              TextSpan(
                                text: widget.notCompleted.comment ??
                                    L10n.of(context)!.haveNo + L10n.of(context)!.detailComment,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColor.paragraph,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (widget.notCompleted.responses != null) ...[
                          for (int i = 0; i < (widget.notCompleted.responses ?? []).length; i++) ...[
                            if (i.isEven) ...[
                              Divider(
                                color: AppColor.paragraph,
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                            ],
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: widget.notCompleted.responses?[i]['id'] != user.id
                                        ? '${L10n.of(context)!.partner}: '
                                        : '${L10n.of(context)!.you}: ',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColor.primary,
                                    ),
                                  ),
                                  TextSpan(
                                    text: widget.notCompleted.responses?[i]['text'].toString(),
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColor.paragraph,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _responseEntryImagesRow(widget.notCompleted.responses![i]),
                            const SizedBox(
                              height: 8,
                            )
                          ]
                        ],
                        if (widget.notCompleted.lastResponseId == user.id) ...[
                          const SizedBox(
                            height: 8,
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                L10n.of(context)!
                                    .waitingRespond(widget.isOwner ? L10n.of(context)!.doer : L10n.of(context)!.dealer),
                                style: TextStyle(
                                  color: AppColor.secondary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(
                                width: 5,
                              ),
                              CountdownTimer(
                                endTime: widget.isOwner ? autoNotCompleteTime : autoCompleteTime,
                                widgetBuilder: (context, time) => Text(
                                  durationFormat(
                                    Duration(
                                        milliseconds: (widget.isOwner ? autoNotCompleteTime : autoCompleteTime)! -
                                            DateTime.now().millisecondsSinceEpoch),
                                    TimeFormat.units,
                                  ),
                                  style: TextStyle(
                                    color: AppColor.title,
                                    fontSize: 14,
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
                                  ? L10n.of(context)!.dealerWaitingRespondTip
                                  : L10n.of(context)!.doerWaitingRespondTip,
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
                              Flexible(
                                child: CountdownTimer(
                                  endTime: widget.isOwner ? autoCompleteTime : autoNotCompleteTime,
                                  widgetBuilder: (context, time) => Text(
                                    durationFormat(
                                      Duration(
                                        milliseconds: (widget.isOwner ? autoCompleteTime : autoNotCompleteTime)! -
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
                                  ? L10n.of(context)!.dealerNoRespondTip
                                  : L10n.of(context)!.doerNoRespondTip,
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
                                    maxLength: 100,
                                    controller: _controller,
                                    onChanged: (_) => setState(() {
                                      // to update the counterText
                                    }),
                                    maxLines: 5,
                                    keyboardType: TextInputType.multiline,
                                    decoration: OlDealInputDecoration(
                                      counterText: '${_controller.text.length} / 100',
                                      counterStyle: TextStyle(
                                        color: AppColor.paragraph,
                                      ),
                                      contentPadding: const EdgeInsets.symmetric(
                                        vertical: 10.0,
                                        horizontal: 10.0,
                                      ),
                                      hintText: '${L10n.of(context)!.respond}...',
                                      hintStyle: const TextStyle(
                                        fontSize: 15,
                                      ),
                                    ),
                                    style: const TextStyle(
                                      fontSize: 15,
                                    ),
                                    minLines: 5,
                                    validator: (value) {
                                      if (_debateReplyPhotos.isNotEmpty) {
                                        return null;
                                      }
                                      if (value == null || value.isEmpty || value.length < 10) {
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
                if (widget.notCompleted.lastResponseId != user.id) ...[
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      '*${widget.isOwner ? L10n.of(context)!.dealerAgreeNotCompleteTip : L10n.of(context)!.doerAgreeNotCompleteTip}',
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
                            if (notAccept) {
                              if (!_formKey.currentState!.validate()) return;
                              setState(() {});
                              context.loaderOverlay.show();
                              await Order.replyToNotCompleted(
                                id: widget.order.id,
                                accept: 0,
                                response: _controller.text,
                                responseImagesBase64: _debateReplyPhotos.isEmpty
                                    ? null
                                    : _debateReplyPhotos.map((f) => base64Encode(f.readAsBytesSync())).toList(),
                              ).then((value) {
                                context.loaderOverlay.hide();
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (context) => widget.isOwner
                                        ? const PostDealRecordsScreen(tabIndex: 4)
                                        : const DoDealRecordsScreen(tabIndex: 4),
                                  ),
                                );
                              });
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
                            acceptReplyDialog(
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
                // 陪審入口勿僅在「輪到己方回覆」時顯示；自己已回覆、等待對方時也應可見。
                if (juryEscalationEligible(
                  agree: widget.notCompleted.agree,
                  csSupport: widget.notCompleted.csSupport,
                  responses: widget.notCompleted.responses,
                ))
                  JuryEscalationSection(onRequestJury: _onRequestJuryDeal),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
