import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';

import '../../../config/definition.dart';
import '../../../enums/mystery_order_status.dart';
import '../../../enums/network_status.dart';
import '../../../l10n/l10n.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/network.dart';
import '../../../widgets/network_aware.dart';
import '../widgets/mystery_list_tab.dart';
import '../widgets/no_record.dart';

/// 个人玩盲盒页面
class DoMysteryScreen extends StatefulWidget {
  final int tabIndex;
  final bool refreshTargetTabOnOpen;

  const DoMysteryScreen({
    super.key,
    required this.tabIndex,
    this.refreshTargetTabOnOpen = false,
  });

  @override
  State<DoMysteryScreen> createState() => _DoMysteryScreenState();
}

class _DoMysteryScreenState extends State<DoMysteryScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
      length: 5, vsync: this, initialIndex: widget.tabIndex);


  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      // await User.checkFailedOrCompleted(context);
      /*for (int i = 0; i < 5; i++) {
        await _fetch(_getStatusFromIndex(i));
      }*/
      if (mounted) context.loaderOverlay.hide();
    });
    super.initState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomWillPopScope(
      onWillPop: () async {
        // Navigator.of(context).popUntil((ModalRoute.withName('/profile')));
        // Navigator.of(context).pop();
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            L10n.of(context)!.profileMineCardInvitedExperts,
            style: const TextStyle(fontSize: 18.0, color: Colors.white),
          ),
          centerTitle: true,
          backgroundColor: AppColor.primary,
          elevation: 0.0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () {
              // Navigator.of(context).popUntil((ModalRoute.withName('/profile')));
              Navigator.of(context).pop();
            },
          ),
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              height: 40,
              alignment: Alignment.center,
              color: Colors.grey.shade100,
              child: Theme(
                data: ThemeData(
                  textTheme: GoogleFonts.getTextTheme(
                      Global.settings['google_font_family'])
                      .merge(const TextTheme(
                    bodySmall: TextStyle(letterSpacing: -0.3),
                    bodyMedium: TextStyle(letterSpacing: -0.3),
                    bodyLarge: TextStyle(letterSpacing: -0.3),
                  )),
                ),
                child: TabBar(
                    controller: _tabController,
                    indicatorColor: AppColor.secondary,
                    tabAlignment: TabAlignment.fill,
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelPadding: EdgeInsets.zero,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      color: AppColor.paragraph,
                    ),
                    tabs: _buildTab([
                      MysteryOrderStatus.applying.getLocalizedLabel(context),
                      MysteryOrderStatus.pending.getLocalizedLabel(context),
                      MysteryOrderStatus.confirm.getLocalizedLabel(context),
                      MysteryOrderStatus.rate.getLocalizedLabel(context),
                      MysteryOrderStatus.debatable.getLocalizedLabel(context)
                    ])
                ),
              ),
            ),
            Expanded(
                child:StreamProvider<NetworkStatus>(
                  create: (context)=>NetworkStatusService.instance.networkStream,
                  initialData: NetworkStatus.online,
                  child: NetworkAware(
                    /*action: (){
                      _reconnect(context);
                    },*/
                      onlineChild: ScrollConfiguration(
                        behavior: DisableScrollGlow(),
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            const MysteryListTab(status: MysteryOrderStatus.applying),
                            const MysteryListTab(status: MysteryOrderStatus.pending), // 待支付
                            const MysteryListTab(status: MysteryOrderStatus.executing),
                            const MysteryListTab(status: MysteryOrderStatus.rate),
                            MysteryListTab(
                              status: MysteryOrderStatus.debatable,
                              extraListRefreshAfterMs: widget.refreshTargetTabOnOpen && widget.tabIndex == 4
                                  ? 400
                                  : null,
                            ),
                          ],
                        ),
                      ),
                      offlineChild:
                      //  离线页面
                      const NoRecord()
                  ),
                )
            )
          ],
        ),
      ),
    );
  }

  List<Widget> _buildTab(List<String> labels){
    List<Widget> tabs = [];
    for(final label in labels){
      tabs.add(Tab(
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppColor.paragraph,
          ),
          softWrap: false,
          overflow: TextOverflow.fade,
        ),
      )
      );
    }
    return tabs;
  }

  void _reconnect(BuildContext context){
    // 重新加载页面
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) =>
            DoMysteryScreen(tabIndex: _tabController.index),
      ),
    );
  }
}