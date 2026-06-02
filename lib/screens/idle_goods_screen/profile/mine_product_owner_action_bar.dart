import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';

import '../../../enums/user_member_status.dart';
import '../../../l10n/l10n.dart';
import '../../../models/idle/product_model.dart';
import '../../../styles/color.dart';
import '../../../utils/common.dart';
import '../../../utils/dialog.dart';
import '../../../widgets/custom_deal_button.dart';
import '../idle_goods_main_screen.dart';
import '../widget/product_screen.dart';
import 'mine_provider.dart';

/// 「我的」物品详情底部固定操作栏。
class MineProductOwnerActionBar extends StatefulWidget {
  const MineProductOwnerActionBar({
    super.key,
    required this.product,
  });

  final ProductModel product;

  /// 已售出无操作项时不展示底栏。
  static Widget? maybeFor(ProductModel product) {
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
    return CustomDealButton(height: 48, onPressed: onPressed, color: color, text: text, isOutlined: false,);
  }

  Future<void> _run(Future<bool> Function() action) async {
    if (_busy) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _busy = true);
    final ok = await action();
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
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
            ? const SizedBox(
          height: 48, // 保持与原本 CustomDealButton 一致的高度
          child: Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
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
                text: L10n.of(context)!.soldOut,
                onPressed: () async=>  _run(() async=>  provider.updateProductStatus(
                  widget.product,
                  ProductStatus.sold,
                )),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _actionButton(
                color: AppColor.primary,
                text: L10n.of(context)!.delist,
                onPressed: () async=>  _run(() async=>  provider.updateProductStatus(
                  widget.product,
                  ProductStatus.off,
                )),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _actionButton(
                color: AppColor.primary,
                text: L10n.of(context)!.edit2,
                onPressed: () async{
                  final res = await pushScreen<bool>(context, ProductScreen(product: widget.product,));
                  if(res == true){
                    if(!mounted)return;
                    pushReplaceScreen(context, IdleGoodsMainScreen(initTab: MainTab.profile,));
                  }
                },
              ),
            ),
          ],
        );
      case ProductStatus.sold:
        return _actionButton(color: AppColor.primary, text: L10n.of(context)!.delete, onPressed: ()async=> _onDeleteProduct(provider));
      case ProductStatus.off:
        return Row(children: [
          Expanded(child: _actionButton(
            color: AppColor.primary,
            text: L10n.of(context)!.delete,
            onPressed: () async=>_onDeleteProduct(provider),
          )),
          SizedBox(width: 10),
          Expanded(child: _actionButton(
            color: AppColor.primary,
            text:L10n.of(context)!.relist,
            onPressed: () async=>  _run(() async=>  provider.updateProductStatus(
              widget.product,
              ProductStatus.selling,
            )),
          )),
        ],);
    }
  }

  Future<void> _onDeleteProduct(MineProvider provider) async {
    await twoBtnDialog(context: context, title: L10n.of(context)!.deleteItemTitle, msg:L10n.of(context)!.deleteItemWarning, submitText: L10n.of(context)!.delete,
    onSubmit: ()async{
      Navigator.of(context).pop();
      context.loaderOverlay.show();
      await provider.deleteProduct(widget.product);
      if(!mounted)return;
      context.loaderOverlay.hide();
      pushReplaceScreen(context, IdleGoodsMainScreen(initTab: MainTab.profile,));
    }, onDismissed: (){
      setState(() {
        _busy = false;
      });
        });
  }
}
