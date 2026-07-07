import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/notification_setting_model.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../l10n/l10n.dart';
import '../blocked_users_screen.dart';
import './notification_settings_provider.dart';


class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  final _provider = NotificationSettingsProvider();
  @override
  void initState() {
    super.initState();
    // 页面进入时拉取最新后端配置
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _provider.fetchSettings();
    });
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  // 弹出选择免打扰时间
  Future<void> _selectTime(BuildContext context, bool isStart, String currentTime) async {
    final provider = _provider;

    // 将 "22:00:00" 解析为 TimeOfDay 供选取器初始化
    final parts = currentTime.split(':');
    final initialTime = TimeOfDay(
      hour: parts.isNotEmpty ? int.parse(parts[0]) : 22,
      minute: parts.length > 1 ? int.parse(parts[1]) : 0,
    );

    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: AppColor.secondary),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      // 格式化回 "HH:mm:00" 传给后端
      final String formattedTime = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}:00';
      if (isStart) {
        provider.updateGlobalSettings(start: formattedTime);
      } else {
        provider.updateGlobalSettings(end: formattedTime);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;

    return ChangeNotifierProvider.value(
      value: _provider,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColor.primary,
          elevation: 0.0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            l10n.notificationSettings,
            style: const TextStyle(fontSize: 18.0, color: Colors.white),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: Consumer<NotificationSettingsProvider>(
            builder: (context, provider, child) {
              // 后端多语言配置未加载出来前，优雅骨架屏幕等待
              if (provider.isLoading) {
                return Center(child: CircularProgressIndicator(color: AppColor.primary));
              }

              return ScrollConfiguration(
                behavior: DisableScrollGlow(),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...provider.categories.map((NotificationCategoryItem catItem) {
                        if (catItem.list.isEmpty) return const SizedBox.shrink();

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 分类大标题 (直接渲染后端下发的多语言文本)
                            Padding(
                              padding: const EdgeInsets.only(left: 4.0, bottom: 8.0, top: 24.0),
                              key: ValueKey(catItem.category),
                              child: Text(
                                catItem.categoryName,
                                style: TextStyle(fontSize: 14, color: AppColor.paragraph, fontWeight: FontWeight.bold),
                              ),
                            ),
                            // 子列表卡片组
                            Card(
                              elevation: 0,
                              color: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: BorderSide(color: Colors.grey.shade200, width: 0.8),
                              ),
                              child: Column(
                                children: catItem.list.asMap().entries.map((entry) {
                                  int idx = entry.key;
                                  NotificationTypeSubItem subItem = entry.value;

                                  return Column(
                                    children: [
                                      if(subItem.typeKey == 'chat_block')...[
                                        ListTile(
                                          onTap: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(builder: (context) => const BlockedUsersScreen()),
                                            );
                                          },
                                          title: Text(
                                            subItem.name,
                                            style: TextStyle(fontSize: 15, color: AppColor.title),
                                          ),
                                          subtitle: subItem.detail.isNotEmpty
                                              ? Padding(
                                            padding: const EdgeInsets.only(top: 2.0),
                                            child: Text(
                                              subItem.detail,
                                              style: TextStyle(fontSize: 12, color: AppColor.paragraph.withValues(alpha: 0.8)),
                                            ),
                                          )
                                              : null,
                                          trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                                        ),
                                      ]else...[
                                        SwitchListTile.adaptive(
                                          activeColor: AppColor.secondary,
                                          thumbColor: WidgetStateProperty.all(Colors.white),
                                          trackColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
                                            if (states.contains(WidgetState.selected)) {
                                              return AppColor.secondary;
                                            }
                                            return AppColor.paragraph;
                                          }),
                                          onChanged: provider.enablePush
                                              ? (bool newValue) => provider.toggleType(subItem, newValue)
                                              : null,
                                          value: provider.enablePush ? subItem.pushEnabled : false,
                                          title: Text(
                                            subItem.name,
                                            style: TextStyle(fontSize: 15, color: AppColor.title),
                                          ),
                                          subtitle: subItem.detail.isNotEmpty
                                              ? Padding(
                                            padding: const EdgeInsets.only(top: 2.0),
                                            child: Text(
                                              subItem.detail,
                                              style: TextStyle(fontSize: 12, color: AppColor.paragraph.withValues(alpha: 0.8)),
                                            ),
                                          )
                                              : null,
                                        ),
                                      ],
                                      if (idx < catItem.list.length - 1)
                                        const Divider(height: 1, indent: 16, endIndent: 16),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        );
                      }),

                      // ==========================================
                      // 二、 免打擾時間段落 (样式、边框、对齐已完全同步)
                      // ==========================================
                      Padding(
                        padding: const EdgeInsets.only(left: 4.0, bottom: 8.0, top: 24.0),
                        child: Text(
                          l10n.quietMode,
                          style: TextStyle(fontSize: 14, color: AppColor.paragraph, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Card(
                        elevation: 0,
                        color: Colors.white, // 调整为与上方一致的白色背景
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(color: Colors.grey.shade200, width: 0.8), // 加上同步的灰色微边框
                        ),
                        child: Column(
                          children: [
                            // 1. 免打扰主选择开关行
                            SwitchListTile.adaptive(
                              activeColor: AppColor.secondary,
                              thumbColor: WidgetStateProperty.all(Colors.white),
                              trackColor: WidgetStateProperty.resolveWith<Color?>((Set<WidgetState> states) {
                                if (states.contains(WidgetState.selected)) {
                                  return AppColor.secondary;
                                }
                                return AppColor.paragraph;
                              }),
                              title: Text(
                                l10n.enableQuietMode,
                                style: TextStyle(fontSize: 15, color: AppColor.title),
                              ),
                              subtitle: Text(
                                provider.isQuietModeEnabled ? l10n.quietModeActiveDesc : l10n.quietModeInactiveDesc,
                                style: TextStyle(fontSize: 12, color: AppColor.paragraph.withValues(alpha: 0.8)),
                              ),
                              value: provider.isQuietModeEnabled,
                              onChanged: (bool value) {
                                provider.toggleQuietMode(value);
                              },
                            ),

                            // 2. 时间选择子项
                            if (provider.isQuietModeEnabled) ...[
                              const Divider(height: 1, indent: 16, endIndent: 16),
                              ListTile(
                                title: Text(l10n.startTime, style: TextStyle(fontSize: 15, color: AppColor.title)),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      provider.quietStart!.substring(0, 5),
                                      style: TextStyle(fontSize: 15, color: AppColor.secondary, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                                  ],
                                ),
                                onTap: () => _selectTime(context, true, provider.quietStart!),
                              ),
                              const Divider(height: 1, indent: 16, endIndent: 16),
                              ListTile(
                                title: Text(l10n.endTime, style: TextStyle(fontSize: 15, color: AppColor.title)),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      provider.quietEnd!.substring(0, 5),
                                      style: TextStyle(fontSize: 15, color: AppColor.secondary, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                                  ],
                                ),
                                onTap: () => _selectTime(context, false, provider.quietEnd!),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}