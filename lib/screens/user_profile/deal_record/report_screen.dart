import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:info_popup/info_popup.dart';
import 'package:intl/intl.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/input_decorations.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';
import '../../../widgets/screen/view_order_screen.dart';
import '../../order/widgets/form_fields/photo_form_field.dart';
import '../widgets/deal_record.dart';
import 'partner_details_screen.dart';

GetIt _getIt = GetIt.instance;

class ReportScreen extends StatefulWidget {
  final Order? order;
  final Partner? partner;
  const ReportScreen({
    super.key,
    this.order,
    this.partner,
  });

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final User user = _getIt.get<User>();
  final TextEditingController _controller = TextEditingController();
  bool validateReason = true;
  final GlobalKey _formKey = GlobalKey<FormState>();

  List<String> reasonText = [];
  List<int> reasonId = [];
  late List<bool> selectedReason = List.generate(reasonText.length, (index) => false);
  List<int> selectedReasonIds = [];

  late DateTime _startTime;
  final Duration minimumTime = const Duration(milliseconds: 700);
  late Future<void> future;

  List<File>? _selectedImages;

  late final InfoPopupController _popupController;

  Future<void> fetchReasons() async {
    setState(() {
      _startTime = DateTime.now();
    });
    reasonText.clear();
    reasonId.clear();
    for (var reason in (widget.partner != null ? await Partner.getReportReason() : await Order.getReportReason())) {
      reasonText.add(reason['name']['zh-Hant']);
      reasonId.add(reason['id']);
    }
    final elapsedTime = DateTime.now().difference(_startTime);
    final remainingTime = minimumTime - elapsedTime;
    if (remainingTime.isNegative) {
      return;
    } else {
      await Future.delayed(remainingTime);
      return;
    }
  }

  @override
  void initState() {
    future = fetchReasons();
    print(widget.partner);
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
        title: const Text(
          '舉報',
          style: TextStyle(fontSize: 18.0, color: Colors.white),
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
                Container(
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
                  child: widget.partner != null
                      ? Column(
                          children: [
                            const Row(
                              children: [
                                Padding(
                                  padding: EdgeInsets.all(10),
                                  child: Text(
                                    '用戶資料',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              width: MediaQuery.of(context).size.width * 0.9,
                              height: 1.2,
                              color: AppColor.secondary,
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => PartnerDetailsScreen(partner: widget.partner!),
                                  ),
                                );
                              },
                              child: Container(
                                color: Colors.transparent,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      SizedBox(
                                        width: MediaQuery.of(context).size.width * 0.28,
                                        child: CircleAvatar(
                                          radius: 50.0,
                                          backgroundImage: NetworkImage(widget.partner!.avatar),
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              const Text('用戶名稱: '),
                                              Text(
                                                widget.partner!.username,
                                                style: const TextStyle(
                                                  color: AppColor.primary,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            children: [
                                              const Text(
                                                '注冊日期: ',
                                                style: TextStyle(color: Colors.black),
                                                strutStyle: StrutStyle(
                                                  height: 1.4,
                                                ),
                                              ),
                                              Text(
                                                DateFormat('yyyy-MM-dd')
                                                    .format(DateTime.parse(widget.partner!.registerDate))
                                                    .toString(),
                                                style: const TextStyle(color: AppColor.primary),
                                                strutStyle: const StrutStyle(
                                                  height: 1.4,
                                                ),
                                              ),
                                            ],
                                          ),
                                          widget.partner!.description == null ||
                                                  (widget.partner!.description?.isEmpty ?? true)
                                              ? Container()
                                              : InfoPopupWidget(
                                                  onControllerCreated: (controller) {
                                                    setState(() {
                                                      _popupController = controller;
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
                                                  customContent: Container(
                                                    width: MediaQuery.of(context).size.width * 0.9,
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      borderRadius: BorderRadius.circular(8),
                                                      border: Border.all(
                                                        color: Colors.grey,
                                                      ),
                                                    ),
                                                    padding: const EdgeInsets.all(8),
                                                    child: Text(widget.partner!.description!),
                                                  ),
                                                  arrowTheme: InfoPopupArrowTheme(
                                                    color: AppColor.theme,
                                                  ),
                                                  child: GestureDetector(
                                                    onTap: () {
                                                      _popupController.isShowing
                                                          ? _popupController.dismissInfoPopup()
                                                          : _popupController.show();
                                                    },
                                                    child: SizedBox(
                                                      width: 200,
                                                      child: Row(
                                                        children: [
                                                          Expanded(
                                                            child: Text(
                                                              widget.partner!.description!,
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
                                                ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            const Row(
                              children: [
                                Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Text(
                                    '任務資料',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              width: MediaQuery.of(context).size.width * 0.9,
                              height: 1.2,
                              color: AppColor.secondary,
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: DealRecord(
                                order: widget.order!,
                                disableDate: true,
                                onTap: () async {
                                  if ((await Connectivity().checkConnectivity()) != ConnectivityResult.none &&
                                      context.mounted) {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => ViewOrderScreen(
                                          order: widget.order!,
                                        ),
                                      ),
                                    );
                                  } else {
                                    AppToast.alert('未連接網絡');
                                  }
                                },
                              ),
                            )
                          ],
                        ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Container(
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
                      const Row(
                        children: [
                          Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text(
                              '舉報',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width * 0.9,
                        height: 1.2,
                        color: AppColor.secondary,
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: Text(
                                '舉報類型',
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: validateReason ? Colors.transparent : const Color.fromARGB(255, 212, 58, 47),
                                ),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              height: 150,

                              /// Fix when loading is required,
                              /// but the time is too quick for the animation of CircularProgressIndicator to be played out
                              child: FutureBuilder(
                                  future: future,
                                  builder: (context, snapshot) {
                                    if (snapshot.connectionState == ConnectionState.done) {
                                      return GridView.count(
                                        primary: false,
                                        crossAxisCount: 3,
                                        mainAxisSpacing: 10,
                                        crossAxisSpacing: 10,
                                        childAspectRatio: (MediaQuery.of(context).size.width * 0.3) / 40,
                                        padding: EdgeInsets.zero,
                                        children: reasonText.map((text) {
                                          int index = reasonText.indexOf(text);
                                          return Container(
                                            decoration: BoxDecoration(
                                              color: selectedReason[index] ? AppColor.primary : Colors.white,
                                              border: Border.all(color: AppColor.primary),
                                              borderRadius: BorderRadius.circular(5),
                                            ),
                                            child: TextButton(
                                              onPressed: () {
                                                setState(() {
                                                  if (selectedReason[index]) {
                                                    selectedReasonIds.remove(reasonId[index]);
                                                  } else {
                                                    selectedReasonIds.add(reasonId[index]);
                                                  }
                                                  selectedReason[index] = !selectedReason[index];
                                                });
                                              },
                                              child: Text(
                                                text,
                                                style: TextStyle(
                                                  color: selectedReason[index] ? Colors.white : AppColor.primary,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      );
                                    } else {
                                      return const Center(
                                        child: CircularProgressIndicator(),
                                      );
                                    }
                                  }),
                            ),
                            validateReason
                                ? Container()
                                : const Padding(
                                    padding: EdgeInsets.only(bottom: 8.0),
                                    child: Text(
                                      '請選擇原因',
                                      style: TextStyle(
                                        color: Color.fromARGB(255, 212, 58, 47),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                '圖片證據 (最多三張)',
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: PhotoFormField(
                                boxWidth: 120,
                                boxHeight: 120,
                                onChanged: (images) => _selectedImages = images,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                '詳細説明',
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                              child: Form(
                                key: _formKey,
                                child: TextFormField(
                                  maxLength: 800,
                                  controller: _controller,
                                  autovalidateMode: AutovalidateMode.onUserInteraction,
                                  onChanged: (_) => setState(() {
                                    // to update the counterText
                                  }),
                                  maxLines: 5,
                                  keyboardType: TextInputType.multiline,
                                  decoration: OlDealInputDecoration(
                                    counterText: '${_controller.text.length} / 800',
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 10.0,
                                      horizontal: 10.0,
                                    ),
                                    hintText: '寫下詳細説明...',
                                    hintStyle: TextStyle(
                                      fontSize: 14,
                                      color: AppColor.paragraph.withOpacity(0.8),
                                    ),
                                  ),
                                  style: const TextStyle(
                                    fontSize: 14,
                                  ),
                                  minLines: 5,
                                  validator: (String? value) {
                                    if (value == null || value.isEmpty) {
                                      return '請提供詳細説明';
                                    }
                                    return null;
                                  },
                                ),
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
                  width: 300,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: FloatingActionButton.extended(
                      // Disable scaling animation
                      heroTag: null,
                      elevation: 0,
                      highlightElevation: 0,
                      backgroundColor: AppColor.primary.withOpacity(0.7),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                      label: const Text(
                        '遞交',
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                      onPressed: () async {
                        closeKeyboard();
                        setState(() {
                          validateReason = selectedReason.contains(true);
                        });
                        if (!((_formKey.currentState as FormState).validate())) {
                          return;
                        }
                        if (!validateReason) {
                          return;
                        }
                        context.loaderOverlay.show();
                        if (widget.order != null) {
                          await Order.reportDeal(
                            id: widget.order!.id,
                            userId: user.isLoggedIn ? user.id : null,
                            comment: _controller.text,
                            reasonId: json.encode(selectedReasonIds),
                            images: _selectedImages?.map((e) => base64Encode((e.readAsBytesSync()))).toList(),
                          ).then((value) {
                            Navigator.of(context).pop();
                            context.loaderOverlay.hide();
                          });
                        } else if (widget.partner != null) {
                          await Partner.reportUser(
                            id: widget.partner!.id,
                            comment: _controller.text,
                            reasonId: json.encode(selectedReasonIds),
                            images: _selectedImages?.map((e) => base64Encode((e.readAsBytesSync()))).toList(),
                          ).then((value) {
                            Navigator.of(context).pop();
                            context.loaderOverlay.hide();
                          });
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
