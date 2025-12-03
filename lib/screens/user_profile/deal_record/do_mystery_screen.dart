import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../config/definition.dart';
import '../../../enums/mystery_order_status.dart';
import '../../../enums/network_status.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/network.dart';
import '../../../widgets/navigation.dart';
import '../../../widgets/network_aware.dart';
import '../widgets/mystery_list_tab.dart';
import '../widgets/no_record.dart';

/// 个人玩盲盒页面
class DoMysteryScreen extends StatefulWidget {
  final int tabIndex;
  const DoMysteryScreen({super.key, required this.tabIndex});

  @override
  State<DoMysteryScreen> createState() => _DoMysteryScreenState();
}

class _DoMysteryScreenState extends State<DoMysteryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> _tabs = ["申请中", "待执行", "执行中", "待结算", "已完成", '有争议'];

  @override
  void initState() {
    super.initState();
    // 初始化 5 个 Tab
    _tabController = TabController(length: _tabs.length, vsync: this, initialIndex: widget.tabIndex);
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
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            '我的盲盒',
            style: TextStyle(fontSize: 18.0, color: Colors.white),
          ),
          centerTitle: true,
          backgroundColor: AppColor.primary,
          elevation: 0.0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  // 返回 "我的"页面
                  builder: (context) => const DealAppLayout(index: 4),
                ),
                (route) => false,
              );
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
                // 强制应用字体样式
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
                  tabs: _tabs.map((e) => Tab(text: e)).toList(),
                ),
              ),
            ),
            Expanded(
                child:StreamProvider<NetworkStatus>(
                  create: (context)=>NetworkStatusService.instance.networkStream,
                  initialData: NetworkStatus.online,
                  child: NetworkAware(
                    action: (){
                      _reconnect(context);
                    },
                      onlineChild: ScrollConfiguration(
                        behavior: DisableScrollGlow(),
                        child: TabBarView(
                          controller: _tabController,
                          children: const [
                            MysteryListTab(status: MysteryOrderStatus.applying),
                            MysteryListTab(status: MysteryOrderStatus.pending),
                            MysteryListTab(status: MysteryOrderStatus.executing),
                            MysteryListTab(status: MysteryOrderStatus.settlement),
                            MysteryListTab(status: MysteryOrderStatus.completed),
                            MysteryListTab(status: MysteryOrderStatus.debatable)
                          ],
                        ),
                      ),
                      offlineChild:
                      // TODO 离线页面
                    const NoRecord()
                  ),
                )
            )
          ],
        ),
      ),
    );
  }

  void _reconnect(BuildContext context){
    // 重新加载页面
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => DoMysteryScreen(tabIndex: _tabController.index),
      ),
    );
  }
}