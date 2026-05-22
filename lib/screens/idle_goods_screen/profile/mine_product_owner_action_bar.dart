import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/idle/product_model.dart';
import '../../../styles/color.dart';
import '../widget/product_screen.dart';
import 'user_provider.dart';

/// 「我的」物品详情底部固定操作栏。
class MineProductOwnerActionBar extends StatefulWidget {
  const MineProductOwnerActionBar({
    super.key,
    required this.product,
  });

  final ProductModel product;

  /// 已售出无操作项时不展示底栏。
  static Widget? maybeFor(ProductModel product) {
    if (product.status == ProductStatus.sold) {
      return null;
    }
    return MineProductOwnerActionBar(product: product);
  }

  @override
  State<MineProductOwnerActionBar> createState() =>
      _MineProductOwnerActionBarState();
}

class _MineProductOwnerActionBarState extends State<MineProductOwnerActionBar> {
  static const double _buttonHeight = 44;

  bool _busy = false;

  Widget _actionButton({
    required Color color,
    required String text,
    required VoidCallback? onPressed,
  }) {
    return OutlinedButton(
      onPressed: onPressed,
      style: ButtonStyle(
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        ),
        side: WidgetStateProperty.all(BorderSide(color: color)),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: WidgetStateProperty.all(Colors.white),
        padding: WidgetStateProperty.all(
          const EdgeInsets.symmetric(horizontal: 10),
        ),
        minimumSize: WidgetStateProperty.all(const Size(0, _buttonHeight)),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 14),
        textAlign: TextAlign.center,
      ),
    );
  }

  Future<void> _run(Future<bool> Function() action) async {
    if (_busy) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _busy = true);
    final ok = await action();
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final provider = context.read<MineProvider>();

    return Material(
      elevation: 8,
      color: Colors.white,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottom),
        child: _busy
            ? const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        )
            : _buildButtons(provider),
      ),
    );
  }

  Widget _buildButtons(MineProvider provider) {
    switch (widget.product.status) {
      case ProductStatus.selling:
        return Row(
          children: [
            Expanded(
              child: _actionButton(
                color: AppColor.secondary,
                text: '下架',
                onPressed: () => _run(() => provider.updateProductStatus(
                  widget.product,
                  ProductStatus.off,
                )),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _actionButton(
                color: AppColor.url,
                text: '售出',
                onPressed: () => _run(() => provider.updateProductStatus(
                  widget.product,
                  ProductStatus.sold,
                )),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _actionButton(
                color: AppColor.primary,
                text: '编辑',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ProductScreen(
                        product: widget.product,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      case ProductStatus.sold:
        return const SizedBox.shrink();
      case ProductStatus.off:
        return _actionButton(
          color: AppColor.url,
          text: '重新上架',
          onPressed: () => _run(() => provider.updateProductStatus(
            widget.product,
            ProductStatus.selling,
          )),
        );
    }
  }
}
