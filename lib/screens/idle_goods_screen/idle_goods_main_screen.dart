import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../enums/user_member_status.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import '../../styles/material_icon_assets.dart';
import '../../utils/common.dart';
import '../../utils/misc.dart';
import '../../widgets/navigation.dart';
import '../user_profile/user_inactive_screen.dart';
import 'auth/idle_goods_auth_screen.dart';
import 'profile/mine_screen.dart';

class IdleGoodsMainScreen extends StatefulWidget {
  final MainTab initTab;
  const IdleGoodsMainScreen({super.key, this.initTab = MainTab.home});

  @override
  State<IdleGoodsMainScreen> createState() => _IdleGoodsMainScreenState();
}

class _IdleGoodsMainScreenState extends State<IdleGoodsMainScreen> {
  MainTab _currentTab = MainTab.home;

  int _getStackIndex(MainTab tab) {
    switch (tab) {
      case MainTab.home: return 0;
      case MainTab.search: return 1;
      case MainTab.profile: return 2;
      case MainTab.timeTrade: return 0; // 兜底保护，实际上会被 onTap 拦截
    }
  }

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initTab;
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: SafeArea(
        child: IndexedStack(
          index: _getStackIndex(_currentTab),
          children: [
            _buildProductHomeScreen(), // 產品首页
            _buildProductSearchScreen(), // 搜尋物品
            _buildProfileScreen(), // 我的
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentTab.index,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF111111), // 极简黑
        unselectedItemColor: Colors.grey,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        onTap: onTap,
        items:  [
          BottomNavigationBarItem(
              icon: Image.asset(
                'assets/images/btn/home_inactive.png',
                height: 18,
              ),
              activeIcon: ColorFiltered(
                colorFilter:
                ColorFilter.mode(AppColor.primary, BlendMode.srcIn),
                child: Image.asset(
                  MaterialIconAssets.lightbulbActive,
                  width: 20,
                  height: 20,
                  fit: BoxFit.contain,
                ),
              ),
              label: '產品首页'),
          BottomNavigationBarItem(icon: Icon(Icons.search_rounded), label: '搜尋物品'),
          BottomNavigationBarItem(icon: Icon(Icons.hourglass_empty_rounded), label: '時間交易'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), label: '我的'),
        ],
      ),
    );
  }


  void onTap(int index)async{
    closeKeyboard();
    final user = getIt.get<User>();
    final clickTab = MainTab.values[index];

    if (user.isLoggedIn) {
      await user.updateUserStatus();
      if (user.banned) {
        Map<String, dynamic> resData = await user.fetchDeclinedDetails();
        if (!mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => UserInactiveScreen(
              details: resData['declined'],
            ),
          ),
        );
      }
    }
    if (!mounted) return;
    if(clickTab == MainTab.timeTrade){
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => DealAppLayout(index: 0))
      );
      return;
    }
    if(clickTab == MainTab.profile){
      if(!user.isLoggedIn){
        pushScreen(context, IdleGoodsAuthScreen());
        return;
      }
    }
    setState(() {
      _currentTab = clickTab;
    });
  }


  // 1. 產品首页 (极简瀑布流/列表展示相关内容)
  Widget _buildProductHomeScreen() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('推薦闲置物品', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF111111))),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemCount: 6, // 现阶段先只展示相关内容
              itemBuilder: (context, index) => _buildProductCard(index),
            ),
          ),
        ],
      ),
    );
  }

  // 2. 搜尋物品 (简易搜索功能)
  Widget _buildProductSearchScreen() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 4))],
            ),
            child: const TextField(
              decoration: InputDecoration(
                hintText: '搜尋物品...',
                prefixIcon: Icon(Icons.search, color: Colors.grey),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const Expanded(child: Center(child: Text('请输入关键词搜尋物品', style: TextStyle(color: Colors.grey))))
        ],
      ),
    );
  }

  // 3. 時間交易 (根据会员状态拦截)
  Widget _buildTimeTradeScreen() {
    
    return const Center(child: Text('時間交易大厅'));
  }

  // 简易商品卡片组件
  Widget _buildProductCard(int index) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: const Center(child: Icon(Icons.image, color: Colors.grey)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('闲置流转物品 #$index', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                 Text('¥ 99.00', style: TextStyle(color: AppColor.secondary, fontWeight: FontWeight.w600, fontSize: 13)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildProfileScreen() {
    return const MineScreen();
  }
}