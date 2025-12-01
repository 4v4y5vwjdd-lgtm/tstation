import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../models/mystery_deal.dart';
import 'applicant_list_tab.dart';

class MysteryApplicantsScreen extends StatefulWidget {
  final MysteryDeal deal;
  const MysteryApplicantsScreen({super.key, required this.deal});

  @override
  State<MysteryApplicantsScreen> createState() => _MysteryApplicantsScreenState();
}

class _MysteryApplicantsScreenState extends State<MysteryApplicantsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // 用于显示总申请数 (通常由API返回，这里模拟一下)
  int _totalApplicants = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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
              labelColor: Colors.black,
              unselectedLabelColor: Colors.grey,
              indicatorColor: Colors.black,
              indicatorSize: TabBarIndicatorSize.label,
              tabs: const [
                Tab(text: "申请中"),
                Tab(text: "已接受"),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // 顶部统计栏
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.blue.shade50,
            width: double.infinity,
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 16, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  "当前共有 $_totalApplicants 条相关记录",
                  style: const TextStyle(color: Colors.blue, fontSize: 12),
                ),
              ],
            ),
          ),

          // Tab 内容区域
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Tab 1: 申请中 (status = 1)
                ApplicantListTab(
                  status: 1,
                  mysteryId: widget.deal.id,
                  onCountChanged: (count) => setState(() => _totalApplicants = count),
                ),
                // Tab 2: 已接受 (status = 2)
                ApplicantListTab(
                  status: 2,
                  mysteryId: widget.deal.id,
                  onCountChanged: (count) => setState(() => _totalApplicants = count), // 已接受的数量通常单独统计，这里演示略
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        height: 200,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("筛选 (UI演示)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              children: [
                FilterChip(label: const Text("线上"), onSelected: (v){}),
                FilterChip(label: const Text("线下"), onSelected: (v){}),
                FilterChip(label: const Text("个人"), onSelected: (v){}),
                FilterChip(label: const Text("企业"), onSelected: (v){}),
              ],
            )
          ],
        ),
      ),
    );
  }
}
