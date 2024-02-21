import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../l10n/l10n.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../styles/box_decoration.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/deal.dart';
import '../../../utils/misc.dart';
import '../widgets/deal_record.dart';
import 'accept_application_screen.dart';
import 'partner_details_screen.dart';

class ApplicationSelectionScreen extends StatefulWidget {
  final Order order;
  const ApplicationSelectionScreen({super.key, required this.order});

  @override
  State<ApplicationSelectionScreen> createState() => _ApplicationSelectionScreenState();
}

class _ApplicationSelectionScreenState extends State<ApplicationSelectionScreen> {
  List<List<Partner>> _applicants = [];
  late int applicantListLength =
      (widget.order.applicantsId?.length ?? 0) + (widget.order.cancelApplicantsId?.length ?? 0);

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      _applicants = await Order.fetchApplicantsData(id: widget.order.id);
      setState(() {});
      if (context.mounted) context.loaderOverlay.hide();
    });
    super.initState();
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
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          L10n.of(context)!.selectDoer,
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
                Container(
                  decoration: roundedBoxWithShadow,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              L10n.of(context)!.dealDetail,
                              style: const TextStyle(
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
                          order: widget.order,
                          disableDate: true,
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Container(
                  decoration: roundedBoxWithShadow,
                  padding: const EdgeInsets.all(8.0),
                  child: _applicants.isEmpty
                      ? Container()
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Text(
                                  L10n.of(context)!.totalApplication(applicantListLength),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            Container(
                              width: MediaQuery.of(context).size.width,
                              height: 1.2,
                              color: AppColor.secondary,
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            for (int i = 0; i < _applicants[0].length; i++)
                              Padding(
                                padding: EdgeInsets.only(bottom: i != _applicants[0].length - 1 ? 15.0 : 0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(left: 8.0),
                                      child: ElevatedButton(
                                        onPressed: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (context) => AcceptApplicationScreen(
                                                order: widget.order,
                                                partner: _applicants[0][i],
                                              ),
                                            ),
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          elevation: 0,
                                          backgroundColor: AppColor.secondary,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(5),
                                          ),
                                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          padding: EdgeInsets.zero,
                                          minimumSize: const Size(60, 30),
                                        ),
                                        child: Text(
                                          L10n.of(context)!.accept,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w400,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) => PartnerDetailsScreen(partner: _applicants[0][i]),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        margin: const EdgeInsets.only(right: 8),
                                        color: Colors.transparent,
                                        child: Row(
                                          children: [
                                            Container(
                                              margin: const EdgeInsets.only(right: 30),
                                              width: MediaQuery.of(context).size.width * 0.5,
                                              child: Column(
                                                children: [
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                    children: [
                                                      Icon(
                                                        Icons.person,
                                                        size: 18,
                                                        color: AppColor.primary,
                                                      ),
                                                      Expanded(
                                                        child: Text(
                                                          _applicants[0][i].username,
                                                          style: TextStyle(
                                                            color: AppColor.primary,
                                                            fontSize: 13,
                                                          ),
                                                          overflow: TextOverflow.ellipsis,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(
                                                    height: 5,
                                                  ),
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                                    children: [
                                                      Text.rich(
                                                        TextSpan(
                                                          children: [
                                                            TextSpan(
                                                              text: L10n.of(context)!.good,
                                                              style: TextStyle(
                                                                color: AppColor.paragraph,
                                                              ),
                                                            ),
                                                            const WidgetSpan(
                                                              child: SizedBox(width: 2),
                                                            ),
                                                            TextSpan(
                                                              text: countEstimate(
                                                                  _applicants[0][i].scores?['accept']['good']),
                                                              style: TextStyle(
                                                                color: AppColor.primary,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                      Text.rich(
                                                        TextSpan(
                                                          children: [
                                                            TextSpan(
                                                              text: L10n.of(context)!.mid,
                                                              style: TextStyle(
                                                                color: AppColor.paragraph,
                                                              ),
                                                            ),
                                                            const WidgetSpan(
                                                              child: SizedBox(width: 2),
                                                            ),
                                                            TextSpan(
                                                              text: countEstimate(
                                                                  _applicants[0][i].scores?['accept']['mid']),
                                                              style: TextStyle(
                                                                color: AppColor.primary,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                      Text.rich(
                                                        TextSpan(
                                                          children: [
                                                            TextSpan(
                                                              text: L10n.of(context)!.bad,
                                                              style: TextStyle(
                                                                color: AppColor.paragraph,
                                                              ),
                                                            ),
                                                            const WidgetSpan(
                                                              child: SizedBox(width: 2),
                                                            ),
                                                            TextSpan(
                                                              text: countEstimate(
                                                                  _applicants[0][i].scores?['accept']['bad']),
                                                              style: TextStyle(
                                                                color: AppColor.primary,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                    ],
                                                  )
                                                ],
                                              ),
                                            ),
                                            Column(
                                              children: [
                                                Text(
                                                  timeAgoDisplay(
                                                    DateTime.fromMillisecondsSinceEpoch(
                                                      _applicants[0][i].applyTimestamp! * 1000,
                                                    ),
                                                  ),
                                                  style: TextStyle(
                                                    color: AppColor.paragraph,
                                                    fontSize: 10,
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.fade,
                                                  softWrap: false,
                                                  textAlign: TextAlign.center,
                                                ),
                                                const SizedBox(
                                                  height: 5,
                                                ),
                                                Icon(
                                                  Icons.arrow_forward_ios,
                                                  size: 15,
                                                  color: AppColor.paragraph,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (_applicants[1].isNotEmpty)
                              Divider(
                                color: AppColor.paragraph,
                              ),
                            for (int i = 0; i < _applicants[1].length; i++)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 15.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(left: 8.0),
                                      child: ElevatedButton(
                                        onPressed: null,
                                        style: ElevatedButton.styleFrom(
                                          elevation: 0,
                                          backgroundColor: AppColor.paragraph.withOpacity(0.5),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(5),
                                          ),
                                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          padding: EdgeInsets.zero,
                                          minimumSize: const Size(60, 30),
                                        ),
                                        child: Text(
                                          L10n.of(context)!.cancelled,
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: MediaQuery.of(context).size.width * 0.4,
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.person,
                                            size: 18,
                                            color: AppColor.primary,
                                          ),
                                          Expanded(
                                            child: Text(
                                              _applicants[1][i].username,
                                              style: TextStyle(
                                                color: AppColor.primary,
                                                fontSize: 13,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    TextButton(
                                      style: TextButton.styleFrom(
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        minimumSize: const Size(0, 0),
                                      ),
                                      onPressed: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) => PartnerDetailsScreen(partner: _applicants[1][i]),
                                          ),
                                        );
                                      },
                                      child: Column(
                                        children: [
                                          Text(
                                            timeAgoDisplay(
                                              DateTime.fromMillisecondsSinceEpoch(
                                                _applicants[1][i].applyTimestamp! * 1000,
                                              ),
                                            ),
                                            style: TextStyle(
                                              color: AppColor.paragraph,
                                              fontSize: 10,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.fade,
                                            softWrap: false,
                                            textAlign: TextAlign.center,
                                          ),
                                          const SizedBox(
                                            height: 5,
                                          ),
                                          Icon(
                                            Icons.arrow_forward_ios,
                                            size: 15,
                                            color: AppColor.paragraph,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              )
                          ],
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
