import 'package:flutter/material.dart';

import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../models/mystery_deal.dart';
import '../../screens/order/apis/mystery_api.dart';
import '../../utils/misc.dart';
import '../../utils/package.dart';
import 'apply_mystery_screen.dart';

/// 盲盒详情页面你
class ViewMysteryScreen extends StatefulWidget {
  final MysteryDeal order;
  const ViewMysteryScreen({super.key, required this.order});

  @override
  State<ViewMysteryScreen> createState() => _ViewMysteryScreenState();
}

class _ViewMysteryScreenState extends State<ViewMysteryScreen> {
  bool _isFavorited = false; // 收藏状态

  bool _isLoading = true;
  bool _hasApplied = false;
  MysteryDeal? _dealDetail;
  MysteryDeal get _currentDisplayOrder => _dealDetail ?? widget.order;
  bool get applied => _currentDisplayOrder.hasApplied == null;

  @override
  void initState() {
    super.initState();
    // 2. 初始化时请求详情
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    try {
      var detail = await MysteryApi.getMysteryDetails(id: widget.order.id);
      if (mounted && detail != null) {
        setState(() {
          _dealDetail = detail;
          _hasApplied = detail.hasApplied!; // 获取申请状态
          _isLoading = false;
        });
      }
    } catch (e) {
      // 错误处理
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // 模拟数据
  final Map<String, dynamic> _data = {
    "image": "https://picsum.photos/600/600",
    "title": "急需！！品牌盲盒测评任务，包含隐藏款，需要在店内拍摄30分钟以上",
    "price": "150.00",
    "max_participants": 5,
    "current_participants": 2, // 当前已申请人数
    "min_duration": "45分钟",
    "publish_time": "2小时前",
    "view_count": 1205,
    "publisher_name": "潮玩社长",
    "description": "任务描述：\n1. 需要前往指定商圈的门店。\n2. 拍摄不少于5张高清图片。\n3. 需要和店员进行简单的互动并记录。\n\n注意事项：\n请保持着装整洁，拍摄时不要影响正常营业。",
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 使用透明 AppBar 让图片沉浸式，或者标准 AppBar
      appBar: AppBar(
        title: const Text("盲盒详情"),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black, // 图标和文字颜色
      ),
      backgroundColor: Colors.white,
      // 底部固定栏
      bottomNavigationBar: _buildBottomBar(),
      // 滚动内容区域
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. 顶部大图
            _buildHeaderImage(),

            // 2. 价格与标题
            _buildPriceAndTitle(),

            const Divider(height: 1, thickness: 8, color: Color(0xFFF5F5F5)),

            // 3. 详细参数 (参与人数、时长等)
            _buildInfoSection(),

            const Divider(height: 1, thickness: 8, color: Color(0xFFF5F5F5)),

            // 4. 任务/商品描述
            _buildDescription(),

            // 底部留白，防止内容被底部栏遮挡(如果没用bottomNavigationBar而是用的Stack)
            // 这里因为用了Scaffold的bottomNavigationBar，所以不需要额外留白
          ],
        ),
      ),
    );
  }

  // --- 组件构建方法 ---

  // 1. 顶部图片
  Widget _buildHeaderImage() {
    return AspectRatio(
      aspectRatio: 1, // 1:1 正方形图片，或者 4/3
      child:Image.asset(
        'assets/images/captcha_image.png',
        fit: BoxFit.cover,
      ),
    );
  }

  // 2. 价格、标题、浏览量
  Widget _buildPriceAndTitle() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 价格行
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [

              Text(
                priceFormat(
                    price: _currentDisplayOrder.price,
                    locale: AppLocalization.currentLocale!,
                    context: context),
                style: const TextStyle(
                    fontSize: 28,
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                    height: 1),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  "任务赏金",
                  style: TextStyle(fontSize: 10, color: Colors.red),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 标题
          Text(
            _currentDisplayOrder.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          // 浏览量与发布时间
          Row(
            children: [
              Text(
                '发布于 ${timeAgoDisplay(_currentDisplayOrder.updateTime)}',
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
              const Spacer(),
              Icon(Icons.visibility,
                  size: 14, color: Colors.grey[500]),
              const SizedBox(width: 4),
              Text(
                '${_currentDisplayOrder.views}人看过',
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 3. 核心参数信息
  Widget _buildInfoSection() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildInfoRow(
            icon: Icons.group,
            label: '参与人数',
            value: "${_data['current_participants']} / ${_data['max_participants']} 人",
            highlight: true,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1),
          ),
          _buildInfoRow(
            icon: Icons.access_time_filled,
            label: '最低服务时长',
            value: _currentDisplayOrder.minServiceDuration.toString(),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1),
          ),
          _buildInfoRow(
            icon: Icons.verified_user,
            label: '发布者',
            value: _currentDisplayOrder.owner?.username ?? '',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    bool highlight = false,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: highlight ? Colors.black87 : Colors.grey[800],
          ),
        ),
      ],
    );
  }

  // 4. 描述
  Widget _buildDescription() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '详情说明',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text(
            _data['description'],
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 30), // 底部多给点空隙
        ],
      ),
    );
  }

  // --- 底部固定栏 ---
  Widget _buildBottomBar() {

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              // 1. 发布者/客服
              _buildIconAction(
                icon: Icons.person_outline,
                label: L10n.of(context)!.dealer2,
                onTap: () {
                  // TODO 处理点击发布者事件

                },
              ),
              const SizedBox(width: 4),
              // 2. 分享
              _buildIconAction(
                icon: Icons.share,
                label: L10n.of(context)!.share,
                onTap: () {
                  // TODO 分享
                },
              ),
              const SizedBox(width: 4),
              // 3. 收藏
              _buildIconAction(
                icon: _isFavorited ? Icons.star : Icons.star_border,
                label: "收藏",
                color: _isFavorited ? Colors.orange : null,
                onTap: () {
                  setState(() {
                    _isFavorited = !_isFavorited;
                  });
                },
              ),

              const SizedBox(width: 12), // 间距

              // 4. 提出申请 (占据剩余宽度)
              Expanded(
                child: ElevatedButton(
                  onPressed: _hasApplied ? null : () {
                    //  跳转申请弹窗或页面
                    Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => ApplyMysteryScreen(order: _currentDisplayOrder))
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                  child:  Text(
                    _hasApplied ? '已申请': L10n.of(context)!.apply,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 底部小图标按钮封装
  Widget _buildIconAction({
    required IconData icon,
    required String label,
    VoidCallback? onTap,
    Color? color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 50, // 固定宽度确保对齐
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: color ?? Colors.black87),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: color ?? Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }
}