import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../enums/user_member_status.dart';
import '../../../l10n/l10n.dart';
import '../../../models/listing_blind_box_summary.dart';
import '../../../styles/color.dart';
import '../../../utils/common.dart';
import '../../../widgets/screen/web_screen.dart';

bool _isListingBlindBoxListUrl(String url) {
  try {
    var path = Uri.parse(url).path;
    if (path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }
    return path.endsWith('/app/blindbox');
  } catch (_) {
    return false;
  }
}

class ListingBlindBoxBanner extends StatelessWidget {
  const ListingBlindBoxBanner({
    super.key,
    required this.summary,
    this.onReturned,
  });

  final ListingBlindBoxSummary summary;
  final VoidCallback? onReturned;

  static const _gradient = LinearGradient(
    colors: [Color(0xFFF97316), Color(0xFFF43F5E), Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const _actionHeight = 28.0;
  static const _actionFontSize = 12.0;
  static const _statusFontSize = 15.0;
  static const _topAreaHeight = 28.0;
  static const _contentGap = 6.0;
  static const _subLabelFontSize = 13.0;
  static TextStyle get _subLabelStyle => TextStyle(
    fontSize: _subLabelFontSize,
    fontWeight: FontWeight.w500,
    color: AppColor.paragraph,
    height: 1.3,
  );

  Future<void> _openBlindBox(BuildContext context) async {
    context.loaderOverlay.show();
    final url = await ListingBlindBoxSummary.launchUrl();
    if (!context.mounted) return;
    context.loaderOverlay.hide();

    if (url == null) return;

    await pushScreen(
      context,
      WebScreen(
        approvalUrl: url,
        title: L10n.of(context)!.listingBlindBoxWebTitle,
        returnActionLabel: L10n.of(context)!.returnIdleGoods,
        onReturnAction: () {
          Navigator.of(context).pop();
        },
        shouldExitOnBack: _isListingBlindBoxListUrl,
      ),
    );
    onReturned?.call();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context)!;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: _gradient,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF43F5E).withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => _openBlindBox(context),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ShaderMask(
                          shaderCallback: (bounds) =>
                              _gradient.createShader(bounds),
                          child: Text(
                            t.listingBlindBoxTitle,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              t.listingBlindBoxProgressLink,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            Transform.translate(
                              offset: const Offset(-2, 0),
                              child: const Icon(
                                Icons.chevron_right,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: _StatBlock(
                            label: t.listingBlindBoxApprovedCount,
                            value: '${summary.approvedListingCount}',
                            topAreaHeight: _topAreaHeight,
                            labelGap: _contentGap,
                          ),
                        ),
                        Container(
                          width: 1,
                          color: const Color(0xFFEEEEEE),
                        ),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              _BannerAction(
                                action: summary.bannerAction,
                                goDrawLabel: t.listingBlindBoxGoDraw,
                                inProgressLabel: t.listingBlindBoxInProgress,
                                allClearedLabel: t.listingBlindBoxAllCleared,
                              ),
                              const SizedBox(height: _contentGap),
                              _PassedLevelsLabel(
                                passed: summary.passedLevels,
                                total: summary.totalLevels,
                                prefix: t.listingBlindBoxPassedPrefix,
                                suffix: t.listingBlindBoxPassedSuffix,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PassedLevelsLabel extends StatelessWidget {
  const _PassedLevelsLabel({
    required this.passed,
    required this.total,
    required this.prefix,
    required this.suffix,
  });

  final int passed;
  final int total;
  final String prefix;
  final String suffix;

  static const _number = Color(0xFF111111);

  static const _subLabelNumberStyle = TextStyle(
    fontSize: ListingBlindBoxBanner._subLabelFontSize,
    fontWeight: FontWeight.w700,
    color: _number,
    height: 1.3,
  );

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: prefix,
            style: ListingBlindBoxBanner._subLabelStyle,
          ),
          TextSpan(
            text: ' $passed/$total ',
            style: _subLabelNumberStyle,
          ),
          TextSpan(
            text: suffix,
            style: ListingBlindBoxBanner._subLabelStyle,
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

class _BannerAction extends StatelessWidget {
  const _BannerAction({
    required this.action,
    required this.goDrawLabel,
    required this.inProgressLabel,
    required this.allClearedLabel,
  });

  final ListingBlindBoxBannerAction action;
  final String goDrawLabel;
  final String inProgressLabel;
  final String allClearedLabel;

  @override
  Widget build(BuildContext context) {
    switch (action) {
      case ListingBlindBoxBannerAction.goDraw:
        return _GoDrawChip(label: goDrawLabel);
      case ListingBlindBoxBannerAction.inProgress:
        return _StatusLabel(
          label: inProgressLabel,
          color: const Color(0xFF14A44D),
        );
      case ListingBlindBoxBannerAction.allCleared:
        return _StatusLabel(
          label: allClearedLabel,
          color: const Color(0xFFF97316),
        );
    }
  }
}

class _StatusLabel extends StatelessWidget {
  const _StatusLabel({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: SizedBox(
        height: ListingBlindBoxBanner._actionHeight,
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: ListingBlindBoxBanner._statusFontSize,
              fontWeight: FontWeight.w800,
              color: color,
              height: 1.2,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _GoDrawChip extends StatelessWidget {
  const _GoDrawChip({required this.label});

  final String label;

  static const _buttonGradient = LinearGradient(
    colors: [Color(0xFFFF3B5C), Color(0xFFFF8C69)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Container(
        width: double.infinity,
        height: ListingBlindBoxBanner._actionHeight,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: _buttonGradient,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF3B5C).withValues(alpha: 0.25),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: ListingBlindBoxBanner._actionFontSize,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({
    required this.label,
    this.value,
    this.topAreaHeight,
    this.labelGap = 4,
  });

  final String label;
  final String? value;
  final double? topAreaHeight;
  final double labelGap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (value != null) ...[
          if (topAreaHeight != null)
            SizedBox(
              height: topAreaHeight,
              child: Center(
                child: Text(
                  value!,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111111),
                  ),
                ),
              ),
            )
          else
            Text(
              value!,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111111),
              ),
            ),
          SizedBox(height: labelGap),
        ],
        Text(
          label,
          textAlign: TextAlign.center,
          style: value != null
              ? ListingBlindBoxBanner._subLabelStyle
              : const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF111111),
            height: 1.3,
          ),
        ),
      ],
    );
  }
}
