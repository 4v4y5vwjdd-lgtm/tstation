import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../l10n/l10n.dart';
import '../../../services/local_storage.dart';
import '../../../styles/color.dart';
import '../../../utils/toast.dart';
import '../idle_market_search_history.dart';

/// 闲置首页顶栏搜索框：展开最近搜索，并按输入筛选。
class IdleMarketHomeSearchBox extends StatefulWidget {
  const IdleMarketHomeSearchBox({
    super.key,
    required this.hintText,
    required this.onSubmitted,
  });

  final String hintText;
  final ValueChanged<String> onSubmitted;

  @override
  State<IdleMarketHomeSearchBox> createState() =>
      _IdleMarketHomeSearchBoxState();
}

class _IdleMarketHomeSearchBoxState extends State<IdleMarketHomeSearchBox> {
  final LocalStorage _storage = GetIt.instance.get<LocalStorage>();
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<String> _recentKeywords = [];

  @override
  void initState() {
    super.initState();
    _reloadRecent();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus) {
      _reloadRecent();
    }
  }

  Future<void> _reloadRecent() async {
    final list = await IdleMarketSearchHistory.loadRecent(_storage);
    if (!mounted) return;
    setState(() => _recentKeywords = list);
  }

  Iterable<String> _buildOptions(TextEditingValue value) {
    return IdleMarketSearchHistory.filter(_recentKeywords, value.text);
  }

  void _submit(String keyword) {
    final q = keyword.trim();
    if (q.isEmpty) {
      AppToast.info(L10n.of(context)!.keywordEmpty);
      return;
    }
    _focusNode.unfocus();
    widget.onSubmitted(q);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return RawAutocomplete<String>(
          textEditingController: _controller,
          focusNode: _focusNode,
          displayStringForOption: (option) => option,
          optionsBuilder: _buildOptions,
          onSelected: _submit,
          fieldViewBuilder: (
              context,
              textEditingController,
              focusNode,
              onFieldSubmitted,
              ) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                color: Colors.white,
                height: 40,
                child: TextFormField(
                  controller: textEditingController,
                  focusNode: focusNode,
                  style: const TextStyle(fontSize: 14),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 15,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: AppColor.primary),
                    ),
                    hintText: widget.hintText,
                    hintStyle: const TextStyle(fontSize: 14),
                    suffixIcon: Container(
                      margin: const EdgeInsets.all(5),
                      child: TextButton(
                        onPressed: () {
                          _submit(textEditingController.text);
                        },
                        style: TextButton.styleFrom(
                          splashFactory: NoSplash.splashFactory,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(60, 0),
                          backgroundColor: AppColor.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Text(
                          L10n.of(context)!.search,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                  onFieldSubmitted: _submit,
                ),
              ),
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            if (options.isEmpty) {
              return const SizedBox.shrink();
            }
            return Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth,
                  maxHeight: 160,
                ),
                child: Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(5),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (context, index) {
                      final keyword = options.elementAt(index);
                      return ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 0,
                        ),
                        minLeadingWidth: 18,
                        horizontalTitleGap: 8,
                        visualDensity: const VisualDensity(
                          horizontal: 0,
                          vertical: -2,
                        ),
                        leading: Icon(
                          Icons.history,
                          size: 16,
                          color: AppColor.paragraph,
                        ),
                        title: Text(
                          keyword,
                          style: const TextStyle(fontSize: 14),
                        ),
                        onTap: () => onSelected(keyword),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
