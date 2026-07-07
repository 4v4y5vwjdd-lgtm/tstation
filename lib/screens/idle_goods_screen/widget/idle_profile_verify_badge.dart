import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../styles/material_icon_assets.dart';
import '../../../utils/toast.dart';

/// 物品档案页用户名旁：展示是否已完成 KYC 认证。
class IdleProfileVerifyBadge extends StatelessWidget {
  const IdleProfileVerifyBadge({
    super.key,
    required this.isKycConfirmed,
  });

  final bool isKycConfirmed;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;
    if (isKycConfirmed) {
      return Padding(
        padding: const EdgeInsets.only(left: 6),
        child: GestureDetector(
          onTap: () => AppToast.info(l10n.completedVerify),
          behavior: HitTestBehavior.opaque,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                MaterialIconAssets.verified,
                width: 22,
                height: 22,
                fit: BoxFit.contain,
              ),
            ],
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
