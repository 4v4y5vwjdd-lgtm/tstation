import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../utils/toast.dart' as toast;
import '../widgets/deal_record.dart';
import '../widgets/no_record.dart';

GetIt _getIt = GetIt.instance;

class AllRecordScreen extends StatefulWidget {
  const AllRecordScreen({super.key});

  @override
  State<AllRecordScreen> createState() => _AllRecordScreenState();
}

class _AllRecordScreenState extends State<AllRecordScreen> {
  List<Order> _order = [];
  User user = _getIt.get<User>();

  bool _hasMore = true;
  int _page = 1; // API pagination
  bool _isLoading = true; // Init & refresh loading
  bool _isFetching = false; // Scroll fetching loading
  final ScrollController _scrollController = ScrollController();

  Future<void> _fetchHistory() async {
    if (_isFetching) return;
    _isFetching = true;

    try {
      PaginatedData<List<Order>>? record = await User.fetchUserDealHistory(page: _page);
      if (record!.data.isNotEmpty) {
        setState(() {
          if (!record.hasNextPage()) {
            _hasMore = false;
          }
          _order.addAll([...record.data]);
          _isFetching = false;
          _page++;
        });
      } else {
        setState(() {
          _hasMore = false;
        });
      }
    } catch (e) {
      toast.warn('無法取得記錄');
    }
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      await _fetchHistory();
      if (context.mounted) context.loaderOverlay.hide();
      _isLoading = false;
      setState(() {});
    });

    _scrollController.addListener(() async {
      if (_scrollController.position.maxScrollExtent == _scrollController.offset) {
        await _fetchHistory();
      }
    });

    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
        title: const Text(
          '發Deal',
          style: TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: !_isLoading
          ? _order.isNotEmpty
              ? SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    controller: _scrollController,
                    itemCount: _order.length + 1,
                    itemBuilder: (context, index) {
                      if (index < _order.length) {
                        return Column(
                          children: [
                            DealRecord(
                              order: _order[index],
                            ),
                            index != _order.length - 1 || _order.length < 4
                                ? const Divider(
                                    thickness: 1.1,
                                    height: 0,
                                    indent: 0,
                                  )
                                : Container(),
                          ],
                        );
                      } else {
                        return _hasMore == true
                            ? const Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            : Container();
                      }
                    },
                  ),
                )
              : const NoRecord()
          : Container(),
    );
  }
}
