import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../models/partner.dart';
import '../../styles/color.dart';
import '../../utils/block_repository.dart';
import '../../utils/dialog.dart';
import '../../utils/toast.dart';

class BlockedUsersScreen extends StatefulWidget {
  const BlockedUsersScreen({super.key});

  @override
  State<BlockedUsersScreen> createState() => _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends State<BlockedUsersScreen> {

  final ScrollController _scrollController = ScrollController();
  List<Partner> _blockedList = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _page = 1;


  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
    _loadBlockedUsers();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {

    if (!_hasMore || _isLoadingMore || _isLoading) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;


    if (maxScroll - currentScroll <= 800) {
      _loadBlockedUsers(loadMore: true);
    }
  }

  // ================== 核心修改：支持分页的网络请求 ==================
  Future<void> _loadBlockedUsers({bool loadMore = false}) async {
    if (loadMore) {
      if (_isLoadingMore || !_hasMore) return;
      setState(() => _isLoadingMore = true);
    } else {
      setState(() {
        _isLoading = true;
        _page = 1;
        _hasMore = true;
      });
    }

    try {
      final res = await BlockRepository.index(page: _page);
      final List<Partner> newUsers = res?.data ?? [];

      setState(() {
        if (loadMore) {
          _blockedList.addAll(newUsers);
        } else {
          _blockedList = newUsers;
        }


        if (newUsers.isEmpty) {
          _hasMore = false;
        } else {
          _page++;
        }
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (e, s) {
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
      });
      logger.e(e, stackTrace: s);
      AppToast.alert(e.toString());
    }
  }

  Future<void> _unblockUser(int blockedUserId, int index) async {
    try {
      await BlockRepository.unblock(blockedUserId);
      setState(() {
        _blockedList.removeAt(index);
      });

      if (mounted) {
        AppToast.success(L10n.of(context)!.saveSuccess);
      }
    } catch (e) {
      if (mounted) {
        AppToast.alert(e.toString());
      }
    }
  }

  // 弹出解黑二次确认弹窗
  Future<void> _showUnblockDialog(Partner user, int index) async {
    final blockedUser = user;
    await twoBtnDialog(
      context: context,
      title: L10n.of(context)!.unblockConfirmTitle,
      msg: L10n.of(context)!.unblockConfirmMsg(blockedUser.username),
      submitText: L10n.of(context)!.confirm,
      onSubmit: () async {
        Navigator.of(context).pop();
        await _unblockUser(blockedUser.id, index);
      },
    );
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
          L10n.of(context)!.blockedUsersTitle,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator.adaptive())
          : RefreshIndicator.adaptive(
        onRefresh: () => _loadBlockedUsers(loadMore: false),
        child: _blockedList.isEmpty
            ? _buildEmptyState()
            : ListView.separated(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          itemCount: _blockedList.length + (_isLoadingMore ? 1 : 0),
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            if (index == _blockedList.length) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: CircularProgressIndicator.adaptive()),
              );
            }
            final item = _blockedList[index];
            final blockedUser = item;

            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  )
                ],
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.grey.shade100,
                  backgroundImage: NetworkImage(blockedUser.avatar),
                ),
                title: Text(
                  blockedUser.username,
                  style: TextStyle(fontSize: 15, color: AppColor.title, fontWeight: FontWeight.w500),
                ),
                trailing: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
                  ),
                  onPressed: () => _showUnblockDialog(item, index),
                  child: Text(
                    L10n.of(context)!.unblock,
                    style: TextStyle(color: AppColor.paragraph, fontSize: 13),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // 优雅的空状态展示 UI
  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.25),
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.block, size: 48, color: Colors.grey.shade400),
              ),
              const SizedBox(height: 16),
              /*Text(
                L10n.of(context)!.blockedListEmptyTitle,
                style: TextStyle(fontSize: 15, color: AppColor.title, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 6),*/
              Text(
                L10n.of(context)!.blockedListEmptySubtitle,
                style: TextStyle(fontSize: 13, color: AppColor.paragraph.withValues(alpha: 0.6)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}