// 与 pull_to_refresh 的 [WaterDropHeader] 行为一致。
//
// Nested 下列表已有 [SliverOverlapInjector] 为吸顶 Tab 预留重叠区，若再把
// [RefreshIndicator.height] 设为 44+60，会与 injector 叠出一大段空白。
// 正确做法：height 与包内一致为 60；用 [RefreshIndicator.offset]（包内映射为
// [SliverRefresh.paintOffsetY]）把绘制下移，避免水滴被 Tab 挡住，且不额外撑高布局。

import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide RefreshIndicator, RefreshIndicatorState;
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

/// 与 [HomeScreen] 吸顶市场 Tab 高度一致；与包内 [WaterDropHeader.onOffsetChange] 扣减量一致。
const double kHomeNestedPullRefreshPaintOffset = 44;

/// 水滴区固定高度（与包内 [WaterDropHeader] 一致）。
const double kHomeNestedWaterDropBodyHeight = 60.0;

/// 下拉触发距离：须明显大于 60，并与 [RefreshConfiguration.enableBallisticRefresh: false] 配合，减少误触。
const double kHomeNestedHeaderTriggerDistance = 88.0;

/// 首页 Nested 专用水滴下拉头（逻辑同包内 [WaterDropHeader]）。
class HomeNestedWaterDropHeader extends RefreshIndicator {
  final Widget? refresh;
  final Widget? complete;
  final Widget? failed;
  final Widget idleIcon;
  final Color waterDropColor;

  HomeNestedWaterDropHeader({
    super.key,
    this.refresh,
    this.complete,
    super.completeDuration = const Duration(milliseconds: 600),
    this.failed,
    this.waterDropColor = Colors.grey,
    this.idleIcon = const Icon(
      Icons.autorenew,
      size: 15,
      color: Colors.white,
    ),
  }) : super(
    height: kHomeNestedWaterDropBodyHeight,
    refreshStyle: RefreshStyle.UnFollow,
    offset: kHomeNestedPullRefreshPaintOffset,
  );

  @override
  State<StatefulWidget> createState() => _HomeNestedWaterDropHeaderState();
}

class _HomeNestedWaterDropHeaderState extends RefreshIndicatorState<HomeNestedWaterDropHeader>
    with TickerProviderStateMixin {
  AnimationController? _animationController;
  late AnimationController _dismissCtl;

  @override
  void onOffsetChange(double offset) {
    final double realOffset = offset - kHomeNestedPullRefreshPaintOffset;
    if (!_animationController!.isAnimating) {
      _animationController!.value = realOffset.clamp(0.0, 50.0);
    }
  }

  @override
  Future<void> readyToRefresh() {
    _dismissCtl.animateTo(0.0);
    return _animationController!.animateTo(0.0);
  }

  @override
  void initState() {
    _dismissCtl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400), value: 1.0);
    _animationController = AnimationController(
      vsync: this,
      lowerBound: 0.0,
      upperBound: 50.0,
      duration: const Duration(milliseconds: 400),
    );
    super.initState();
  }

  @override
  bool needReverseAll() => false;

  /// 与包内 [WaterDropHeader] 一致：仅 60 高内容区，下移靠 [widget.offset] → paintOffsetY。
  Widget _bodyBox(Widget child) {
    return SizedBox(
      height: kHomeNestedWaterDropBodyHeight,
      width: double.infinity,
      child: child,
    );
  }

  @override
  Widget buildContent(BuildContext context, RefreshStatus? mode) {
    Widget? child;
    if (mode == RefreshStatus.refreshing) {
      child = widget.refresh ??
          SizedBox(
            width: 25.0,
            height: 25.0,
            child: defaultTargetPlatform == TargetPlatform.iOS
                ? const CupertinoActivityIndicator()
                : const CircularProgressIndicator(strokeWidth: 2.0),
          );
    } else if (mode == RefreshStatus.completed) {
      child = widget.complete ??
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(
                Icons.done,
                color: Colors.grey,
              ),
              Container(
                width: 15.0,
              ),
              Text(
                (RefreshLocalizations.of(context)?.currentLocalization ?? EnRefreshString()).refreshCompleteText!,
                style: const TextStyle(color: Colors.grey),
              )
            ],
          );
    } else if (mode == RefreshStatus.failed) {
      child = widget.failed ??
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(
                Icons.close,
                color: Colors.grey,
              ),
              Container(
                width: 15.0,
              ),
              Text(
                (RefreshLocalizations.of(context)?.currentLocalization ?? EnRefreshString()).refreshFailedText!,
                style: const TextStyle(color: Colors.grey),
              )
            ],
          );
    } else if (mode == RefreshStatus.idle || mode == RefreshStatus.canRefresh) {
      return _bodyBox(
        FadeTransition(
          opacity: _dismissCtl,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              RotatedBox(
                quarterTurns: Scrollable.of(context).axisDirection == AxisDirection.up ? 10 : 0,
                child: CustomPaint(
                  painter: _HomeNestedQqPainter(
                    color: widget.waterDropColor,
                    listener: _animationController,
                  ),
                  child: const SizedBox(
                    height: kHomeNestedWaterDropBodyHeight,
                    width: double.infinity,
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                alignment: Scrollable.of(context).axisDirection == AxisDirection.up
                    ? Alignment.bottomCenter
                    : Alignment.topCenter,
                margin: Scrollable.of(context).axisDirection == AxisDirection.up
                    ? const EdgeInsets.only(bottom: 12.0)
                    : const EdgeInsets.only(top: 12.0),
                child: widget.idleIcon,
              ),
            ],
          ),
        ),
      );
    }
    return _bodyBox(
      Center(child: child),
    );
  }

  @override
  void resetValue() {
    _animationController!.reset();
    _dismissCtl.value = 1.0;
  }

  @override
  void dispose() {
    _dismissCtl.dispose();
    _animationController!.dispose();
    super.dispose();
  }
}

class _HomeNestedQqPainter extends CustomPainter {
  _HomeNestedQqPainter({this.color, this.listener}) : super(repaint: listener);

  final Color? color;
  final Animation<double>? listener;

  double get value => listener!.value;
  final Paint painter = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    const double originH = 20.0;
    final double middleW = size.width / 2;
    const double circleSize = 12.0;
    const double scaleRatio = 0.1;
    final double offset = value;

    painter.color = color!;
    canvas.drawCircle(Offset(middleW, originH), circleSize, painter);
    final Path path = Path();
    path.moveTo(middleW - circleSize, originH);
    path.cubicTo(middleW - circleSize, originH, middleW - circleSize + value * scaleRatio, originH + offset / 5,
        middleW - circleSize + value * scaleRatio * 2, originH + offset);
    path.lineTo(middleW + circleSize - value * scaleRatio * 2, originH + offset);
    path.cubicTo(middleW + circleSize - value * scaleRatio * 2, originH + offset, middleW + circleSize - value * scaleRatio,
        originH + offset / 5, middleW + circleSize, originH);
    path.moveTo(middleW - circleSize, originH);
    path.arcToPoint(Offset(middleW + circleSize, originH), radius: const Radius.circular(circleSize));
    path.moveTo(middleW + circleSize - value * scaleRatio * 2, originH + offset);
    path.arcToPoint(Offset(middleW - circleSize + value * scaleRatio * 2, originH + offset),
        radius: Radius.circular(value * scaleRatio));
    path.close();
    canvas.drawPath(path, painter);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => oldDelegate != this;
}
