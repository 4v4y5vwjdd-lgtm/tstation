import 'package:flutter/material.dart';

import '../../../enums/applicant_type.dart';
import '../../../enums/mystery_order_status.dart';
import '../../../enums/service_type.dart';
import '../../../models/filter_options.dart';
import '../../../models/mystery_deal.dart';
import '../../../styles/color.dart';
import 'applicant_list_tab.dart';

/// 申请管理页面
class MysteryApplicantsScreen extends StatefulWidget {
  final MysteryDeal deal;
  const MysteryApplicantsScreen({super.key, required this.deal});

  @override
  State<MysteryApplicantsScreen> createState() => _MysteryApplicantsScreenState();
}

class _MysteryApplicantsScreenState extends State<MysteryApplicantsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  FilterOptions _filters = FilterOptions();
  // 用于显示总申请数
  int _totalApplicants = 0;


  void _applyFilters(FilterOptions newFilters) {
    setState(() {
      _filters = newFilters;
    });
  }
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("申请管理"),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        actions: [
          // 筛选按钮 (UI实现，逻辑待定)
          IconButton(
            onPressed: () {
              _showFilterDialog();
            },
            icon: const Icon(Icons.filter_list_alt),
          )
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(40),
          child: Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              labelColor: Colors.black,
              unselectedLabelColor: Colors.grey,
              indicatorColor: Colors.black,
              indicatorSize: TabBarIndicatorSize.label,
              tabs:
                _buildTab([
                  MysteryOrderStatus.applying.getLocalizedLabel(context),
                  MysteryOrderStatus.executing.getLocalizedLabel(context),
                  MysteryOrderStatus.settlement.getLocalizedLabel(context),
                  MysteryOrderStatus.completed.getLocalizedLabel(context),
                  MysteryOrderStatus.debatable.getLocalizedLabel(context)
                ]),

            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Tab 内容区域
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Tab 1: 申请中 (status = 1)
                ApplicantListTab(
                  key: ValueKey(MysteryOrderStatus.applying.id),
                  status: 1,
                  mysteryId: widget.deal.id,
                  filters: _filters,
                  onCountChanged: (count) => setState(() => _totalApplicants = count),
                  onActionCompleted: ()=> _tabController.animateTo(1),
                ),
                // Tab 3: 执行中 (status = 3)
                ApplicantListTab(
                  key:ValueKey(MysteryOrderStatus.executing.id),
                  status: MysteryOrderStatus.executing.id,
                  mysteryId: widget.deal.id,
                  onCountChanged: (count) => setState(() => _totalApplicants = count),
                  filters: _filters,
                ),
                // Tab 1: 待结算 (status = 4)
                ApplicantListTab(
                  key:ValueKey(MysteryOrderStatus.settlement.id),
                  status: MysteryOrderStatus.settlement.id,
                  mysteryId: widget.deal.id,
                  filters: _filters,
                  onCountChanged: (count) => setState(() => _totalApplicants = count),
                ),
                // Tab 1: 已完成 (status = 5)
                ApplicantListTab(
                  key:ValueKey(MysteryOrderStatus.completed.id),
                  status: MysteryOrderStatus.completed.id,
                  mysteryId: widget.deal.id,
                  filters: _filters,
                  onCountChanged: (count) => setState(() => _totalApplicants = count),
                ),
                // Tab 1: 有争议 (status = 6)
                ApplicantListTab(
                  key:ValueKey(MysteryOrderStatus.debatable.id),
                  status: MysteryOrderStatus.debatable.id,
                  mysteryId: widget.deal.id,
                  filters: _filters,
                  onCountChanged: (count) => setState(() => _totalApplicants = count),
                ),
              ],
            ),
          ),
        ],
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

  void _showFilterDialog() {
    ServiceType? selectedService = _filters.serviceType;
    ApplicantType? selectedApplicant = _filters.applicantType;

    // 获取当前主题的强调色或自定义一个深色
    final Color selectedChipColor = AppColor.secondary;
    final Color unselectedChipColor = Colors.white;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('筛选条件', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),

                    // 服务类型
                    const Text('服务类型', style: TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: ServiceType.values.map((type) {
                        final isSelected = selectedService == type;
                        return ChoiceChip(
                          // *** 修正点 1: 增加 selectedColor 使选中背景色更深 ***
                          selectedColor: selectedChipColor,
                          // *** 修正点 2: 调整非选中时的背景色 ***
                          backgroundColor: unselectedChipColor,
                          // *** 修正点 3: 调整文本颜色以适应深色背景 ***
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontSize: 14,
                            fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                          ),

                          label: Text(type.getLocalizedLabel(context)),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              selectedService = selected ? type : null;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // 申请人类型
                    const Text("申请人类型", style: TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: ApplicantType.values.map((type) {
                        final isSelected = selectedApplicant == type;
                        return ChoiceChip(
                          // *** 修正点 1: 增加 selectedColor 使选中背景色更深 ***
                          selectedColor: selectedChipColor,
                          // *** 修正点 2: 调整非选中时的背景色 ***
                          backgroundColor: unselectedChipColor,
                          // *** 修正点 3: 调整文本颜色以适应深色背景 ***
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontSize: 14,
                            fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                          ),

                          label: Text(type.getLocalizedLabel(context)),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              selectedApplicant = selected ? type : null;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // 按钮区域保持不变
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              _applyFilters(FilterOptions(
                                serviceType: selectedService,
                                applicantType: selectedApplicant,
                              ));
                            },
                            icon: const Icon(Icons.check, size: 16),
                            label: const Text("确定"),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _applyFilters(FilterOptions());
                            },
                            child: const Text("重置"),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
