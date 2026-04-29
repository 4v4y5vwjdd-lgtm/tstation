import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;

import '../../../l10n/l10n.dart';
import '../../../models/cv_model.dart';
import '../../../models/user.dart';
import '../../../services/api.dart';
import '../../../styles/box_decoration.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';
import '../../../widgets/custom_deal_button.dart';
import '../../../widgets/screen/web_screen.dart';
import '../../authentication/authentication_screen.dart';
import '../widgets/no_record.dart';
import 'cv_record_per_month.dart';

// ── biz_type 常量（與後端 user_cvs / biz_types.id 1–8 一致）──────────────
const int bizTypeDeal    = 1;
const int bizTypeMystery = 2;
const int bizTypeSystem  = 3;
const int bizTypeJury    = 4;
const int bizTypeDealReview      = 5; // 提交任务评价
const int bizTypeDealGoodReview  = 6; // 获得任务好评
const int bizTypeMysteryReview   = 7; // 提交服务评价
const int bizTypeMysteryGoodReview = 8; // 获得服务好评

const int statusPending   = 0;
const int statusCompleted = 1;

// ── Tab 枚举：全部 / 交易(deal+mystery) / 評價 / 獎勵(陪審員) ──
enum _Tab { all, trade, review, reward }

extension _TabX on _Tab {
  String label(BuildContext context) {
    switch (this) {
      case _Tab.all:
        return L10n.of(context)!.all;
      case _Tab.trade:
        return L10n.of(context)!.cvHistoryTabTrade;
      case _Tab.review:
        return L10n.of(context)!.cvHistoryTabReview;
      case _Tab.reward:
        return L10n.of(context)!.cvHistoryTabReward;
    }
  }
}

class ContributionHistoryScreen extends StatefulWidget {
  const ContributionHistoryScreen({super.key});

  @override
  State<ContributionHistoryScreen> createState() =>
      _ContributionHistoryScreenState();
}

class _ContributionHistoryScreenState
    extends State<ContributionHistoryScreen> {
  final User _user = GetIt.instance.get<User>();
  final List<List<CVModel>> _groups = [];
  final ptr.RefreshController _refreshController =
  ptr.RefreshController(initialRefresh: false);
  final ScrollController _scrollController = ScrollController();

  bool _isFetching = false;
  bool _initLoad   = true;
  bool _canScroll  = true;
  int  _page       = 1;

  // Tab 和日期筛选完全独立——切换 tab 不影响日期，选日期不影响 tab 高亮
  _Tab      _selectedTab    = _Tab.all;
  bool      _isDateFiltering = false;
  DateTime? _dateFilter;

  // ── 生命周期 ───────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    _refreshController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    setState(() {
      _canScroll = _scrollController.hasClients &&
          _scrollController.position.maxScrollExtent > 0;
    });
  }

  // ── 数据操作 ───────────────────────────────────────────────────

  /// 與後端 `CVController`：`jury_reward_only` 時忽略 bizType。
  dynamic _cvBizTypeForTab(_Tab tab) {
    switch (tab) {
      case _Tab.all:
        return null;
      case _Tab.trade:
        return [bizTypeDeal, bizTypeMystery];
      case _Tab.review:
        return [
          bizTypeDealReview,
          bizTypeDealGoodReview,
          bizTypeMysteryReview,
          bizTypeMysteryGoodReview,
        ];
      case _Tab.reward:
        return null;
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _groups.clear();
      _page            = 1;
      _isDateFiltering = false;
      _dateFilter      = null;
    });
    await _fetch();
    _refreshController.refreshCompleted(resetFooterState: false);
  }

  Future<void> _fetch() async {
    if (_isFetching) return;
    setState(() => _isFetching = true);

    try {
      final response = await CVModel.fetchList(
        page: _page,
        dateFilter: _dateFilter,
        bizType: _cvBizTypeForTab(_selectedTab),
        juryRewardOnly: _selectedTab == _Tab.reward,
      );

      if (response != null) {
        setState(() {
          _groups.addAll(response.data);
          _page++;
        });
        response.hasNextPage()
            ? _refreshController.loadComplete()
            : _refreshController.loadNoData();
      }

      // 等 layout 完成后更新 scroll 状态
      await Future.delayed(const Duration(milliseconds: 50));
      _scrollListener();
    } catch (e) {
      debugPrint('ContributionHistory fetch error: $e');
    } finally {
      setState(() {
        _isFetching = false;
        _initLoad   = false;
      });
    }
  }

  // ── 日期筛选（独立于 Tab）─────────────────────────────────────

  Future<void> _handleDateSelection() async {
    DateTime tempPicked = _dateFilter ?? DateTime.now();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
      ),
      builder: (ctx) {
        return Container(
          height: 280,
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Column(
            children: [
              // 顶部操作栏（与 TransactionsHistoryScreen 保持一致）
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(
                      L10n.of(context)!.cancel,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _dateFilter      = tempPicked;
                        _isDateFiltering = true;
                        // 注意：不清除 _selectedTab，保留 tab 高亮
                        _groups.clear();
                        _page = 1;
                      });
                      Navigator.pop(ctx);
                    },
                    child: Text(L10n.of(context)!.confirm),
                  ),
                ],
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.monthYear,
                  initialDateTime: tempPicked,
                  maximumDate: DateTime.now(),
                  minimumYear: 2020,
                  onDateTimeChanged: (value) => tempPicked = value,
                ),
              ),
            ],
          ),
        );
      },
    );

    // 弹窗关闭后，若日期已更新则拉取
    if (_isDateFiltering) await _fetch();
  }

  void _clearDateFilter() {
    setState(() {
      _dateFilter      = null;
      _isDateFiltering = false;
      _groups.clear();
      _page = 1;
    });
    _fetch();
  }

  // ── 月份标签（与 TransactionsHistoryScreen 保持一致）──────────

  String _monthLabel(DateTime dt) {
    final now = DateTime.now();
    if (dt.year == now.year && dt.month == now.month) {
      return L10n.of(context)!.thisMonth;
    }
    return '${dt.month.toString().padLeft(2, '0')}/${dt.year}';
  }

  // ── Build ──────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          L10n.of(context)!.cvCenter2,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
      ),
      body: SafeArea(child: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: _initLoad
            ? const Center(child: CircularProgressIndicator())
            : SizedBox(
          height: MediaQuery.of(context).size.height * 0.9 - 15,
          child: ptr.SmartRefresher(
            enablePullDown: true,
            enablePullUp: true,
            onRefresh: _refresh,
            onLoading: _fetch,
            footer: customFooter(
              hide: !_canScroll || _groups.isEmpty,
            ),
            controller: _refreshController,
            child: ListView(
              controller: _scrollController,
              children: [
                _buildHeaderCard(),
                _buildFilterBar(),
                _buildListSection(),
              ],
            ),
          ),
        ),
      )),
    );
  }

  // ── 顶部贡献值卡片 ─────────────────────────────────────────────

  Widget _buildHeaderCard() {
    return Container(
      margin: const EdgeInsets.all(15),
      padding: const EdgeInsets.all(15),
      decoration: roundedBoxWithShadow,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                L10n.of(context)!.cv,
                style: TextStyle(color: AppColor.paragraph, fontSize: 14),
              ),
              const SizedBox(width: 10),
              Text(
                currency.format(_user.cvBalance),
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 18),
              ),
              const SizedBox(width: 4),
            ],
          ),
          CustomDealButton(text: L10n.of(context)!.totalCv, onPressed: ()async{
            context.loaderOverlay.show();
            try{
              final res = await Api().get(path: '/api/user/cv');
              final url = res!.data!['url'];
              getIt.get<Logger>().d(url);
              if(!mounted)return;
              context.loaderOverlay.hide();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => WebScreen(approvalUrl: url, title: L10n.of(context)!.cvCenter,),
                ),
              );
            }catch(e){
              if(!context.mounted)return;
              context.loaderOverlay.hide();
            }
          }, color: AppColor.secondary, isOutlined: false,),
          // Icon(Icons.military_tech_rounded,
          //     color: AppColor.warning, size: 32),
        ],
      ),
    );
  }

  // ── 过滤工具栏 ─────────────────────────────────────────────────

  Widget _buildFilterBar() {
    return Container(
      height: 50,
      margin: const EdgeInsets.fromLTRB(15, 0, 15, 5),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          // Tab 芯片（全部 / 交易 / 評價 / 獎勵）
          for (final tab in _Tab.values) ...[
            _buildTabChip(tab),
            const SizedBox(width: 5),
          ],
          // 日期筛选（独立，不影响 tab 高亮）
          _buildDateFilterChip(),
        ],
      ),
    );
  }

  Widget _buildTabChip(_Tab tab) {
    // Tab 高亮：只看 _selectedTab，不受日期筛选影响
    final selected = _selectedTab == tab;
    return TextButton(
      onPressed: () {
        if (_selectedTab == tab && !_isDateFiltering) return;
        setState(() {
          _selectedTab     = tab;
          // 不清除日期筛选，两者独立
          _groups.clear();
          _page = 1;
        });
        _fetch();
      },
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        minimumSize: Size.zero,
        splashFactory: NoSplash.splashFactory,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? AppColor.primary : Colors.transparent,
          border: Border.all(color: AppColor.primary),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(
          tab.label(context),
          style: TextStyle(
            color: selected ? Colors.white : AppColor.primary,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildDateFilterChip() {
    return TextButton(
      onPressed: _isDateFiltering ? _clearDateFilter : _handleDateSelection,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        minimumSize: Size.zero,
        splashFactory: NoSplash.splashFactory,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: _isDateFiltering ? AppColor.primary : Colors.transparent,
          border: Border.all(color: AppColor.primary),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _isDateFiltering && _dateFilter != null
                  ? '${_dateFilter!.month.toString().padLeft(2, '0')}/${_dateFilter!.year}'
                  : L10n.of(context)!.filter,
              style: TextStyle(
                color: _isDateFiltering ? Colors.white : AppColor.primary,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              _isDateFiltering ? Icons.close : Icons.tune,
              size: 14,
              color: _isDateFiltering ? Colors.white : AppColor.primary,
            ),
          ],
        ),
      ),
    );
  }

  // ── 列表区域 ───────────────────────────────────────────────────

  Widget _buildListSection() {
    if (_groups.isEmpty) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * 0.9 - 250,
        child: _isFetching
            ? const Center(child: CircularProgressIndicator())
            : const NoRecord(),
      );
    }

    return Column(
      children: [
        for (final group in _groups) ...[
          // 月份标题行（可点击打开日期选择，与 TransactionsHistoryScreen 一致）
          TextButton(
            onPressed: () => _handleDateSelection(),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              minimumSize: Size.zero,
            ),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    _monthLabel(group.first.createdAt),
                    style: TextStyle(color: AppColor.paragraph),
                  ),
                  const Icon(Symbols.keyboard_arrow_down_rounded),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          CvRecordPerMonth(cvs: group),
        ],
      ],
    );
  }
}