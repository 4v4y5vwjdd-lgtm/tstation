import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart'; // 建议引入用于图片缓存


/// 玩盲盒页面
class MysteryDealPageView extends StatefulWidget {
  const MysteryDealPageView({super.key});

  @override
  State<MysteryDealPageView> createState() => _MysteryDealPageViewState();
}

class _MysteryDealPageViewState extends State<MysteryDealPageView> {
  // 模拟数据模型TODO 修改为真实数据来源
  final List<Map<String, dynamic>> _mysteryBoxes = List.generate(10, (index) {
    return {
      "image": "https://picsum.photos/300/300?random=$index", // 随机图片
      "title": "超级惊喜盲盒 No.${index + 1} - 必出隐藏款限量手办",
      "publisher": "潮玩大亨",
      "avatar": "https://i.pravatar.cc/150?u=$index",
      "time": "${index + 1}小时前",
      "price": "99.00",
    };
  });

  @override
  Widget build(BuildContext context) {
    // 使用 GridView 展示商品卡片
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      // 设置网格布局：2列，间距10，长宽比0.75（让卡片稍微高一点以容纳信息）
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.72,
      ),
      itemCount: _mysteryBoxes.length,
      itemBuilder: (context, index) {
        final item = _mysteryBoxes[index];
        return _buildMysteryBoxCard(item);
      },
    );
  }

  Widget _buildMysteryBoxCard(Map<String, dynamic> item) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. 图片区域 (占卡片上半部分)
          Expanded(
            flex: 6,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.network(
                      item['image'],
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Container(color: Colors.grey[200], child: const Icon(Icons.error)),
                    ),
                  ),
                  // 可选：左上角加一个“盲盒”标签
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        "Mystery",
                        style: TextStyle(color: Colors.white, fontSize: 10),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),

          // 下半部分信息区域
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // 2. 标题
                  Text(
                    item['title'],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 4),

                  // 3. 发布者信息 + 4. 发布时间
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 8,
                        backgroundImage: NetworkImage(item['avatar']),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item['publisher'],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                        ),
                      ),
                      Text(
                        item['time'],
                        style: TextStyle(fontSize: 10, color: Colors.grey[400]),
                      ),
                    ],
                  ),

                  const Spacer(),

                  // 5. 价格
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        "\$",
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.red,
                            fontWeight: FontWeight.bold
                        ),
                      ),
                      Text(
                        item['price'],
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                          height: 1, // 调整行高对齐
                        ),
                      ),
                      const Spacer(),
                      // 购买按钮/图标
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.add_shopping_cart, size: 16, color: Colors.red),
                      )
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}