import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../models/order.dart';
import '../../models/search_query.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import '../../utils/action_guard_mixin.dart';
import '../../utils/deal.dart';
import '../../utils/dialog.dart';
import '../../utils/location.dart';
import '../../utils/misc.dart';
import '../../widgets/screen/view_order_screen.dart';

class SearchResultMapScreen extends StatefulWidget {
  const SearchResultMapScreen({
    super.key,
    required this.orders,
    required this.query,
  });

  final List<Order> orders;
  final SearchQuery query;

  @override
  State<SearchResultMapScreen> createState() => _SearchResultMapScreenState();
}

class _SearchResultMapScreenState extends State<SearchResultMapScreen>
    with ActionGuardMixin {
  final User _user = GetIt.instance.get<User>();
  final Map<String, Marker> _markers = {};
  GoogleMapController? _mapController;
  BitmapDescriptor? _markerIcon;
  /// 用于绘制「图钉+价格」的底图，与 _markerIcon 同源
  ui.Image? _markerBaseImage;
  LatLng? _initialCenter;
  bool _loadingLocation = true;
  bool _markersBuilt = false;
  Order? _selectedOrder;
  LatLngBounds? _visibleBounds;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  /// 图片加载失败的订单 id，不再显示图片区域（基本资料、当前区域列表共用）
  final Set<int> _failedImageOrderIds = {};

  LatLng get _fallbackPosition {
    if (widget.orders.isNotEmpty) {
      final o = widget.orders.first;
      return LatLng(o.address!.latitude!, o.address!.longitude!);
    }
    return const LatLng(22.3027, 114.1772);
  }

  String _searchKeyword = '';

  @override
  void initState() {
    super.initState();
    _searchKeyword = widget.query.keyword ?? '';
    _searchController.text = _searchKeyword;
    _loadMarkerIcon();
    _resolveInitialCenter();
  }

  /// 按搜索关键词筛选订单（标题、约略地址、详情包含关键词即显示）。
  List<Order> get _filteredOrders {
    final k = _searchKeyword.trim().toLowerCase();
    if (k.isEmpty) return widget.orders;
    return widget.orders.where((o) {
      if (o.title.toLowerCase().contains(k)) return true;
      if ((o.approxAddress ?? '').toLowerCase().contains(k)) return true;
      if ((o.details ?? '').toLowerCase().contains(k)) return true;
      return false;
    }).toList();
  }

  List<Order> get _ordersInVisibleRegion {
    final list = _filteredOrders;
    if (_visibleBounds == null) return list;
    return list.where((o) {
      final lat = o.address!.latitude!;
      final lng = o.address!.longitude!;
      return _visibleBounds!.contains(LatLng(lat, lng));
    }).toList();
  }

  String _getOrderAddressText(BuildContext context, Order order) {
    final fullAddress = order.address?.fullAddress.get(AppLocalization.currentLocale!);
    if (fullAddress != null && fullAddress.trim().isNotEmpty) {
      return fullAddress;
    }
    final approx = order.approxAddress;
    if (approx != null && approx.trim().isNotEmpty) {
      return approx;
    }
    return L10n.of(context)!.anyLocation;
  }

  void _applySearch(String value) {
    final trimmed = value.trim();
    setState(() {
      _searchKeyword = trimmed;
      _selectedOrder = null;
    });
    _buildMarkers();
  }

  Future<void> _updateVisibleBounds() async {
    final controller = _mapController;
    if (controller == null) return;
    try {
      final bounds = await controller.getVisibleRegion();
      if (mounted) setState(() => _visibleBounds = bounds);
    } catch (_) {}
  }

  Future<void> _resolveInitialCenter() async {
    try {
      final position = await getCurrentPosition()
          .timeout(const Duration(seconds: 5), onTimeout: () => null);
      if (!mounted) return;
      setState(() {
        _initialCenter = position != null
            ? LatLng(position.latitude, position.longitude)
            : _fallbackPosition;
        _loadingLocation = false;
      });
      _tryBuildMarkers();
    } catch (_) {
      if (mounted) {
        setState(() {
          _initialCenter = _fallbackPosition;
          _loadingLocation = false;
        });
        _tryBuildMarkers();
      }
    }
  }

  Future<void> _loadMarkerIcon() async {
    final ByteData data = await rootBundle.load('assets/images/dealicon.png');
    final Uint8List raw = data.buffer.asUint8List();
    final codec = await ui.instantiateImageCodec(raw, targetWidth: 60);
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null || !mounted) return;
    final bytes = byteData.buffer.asUint8List();
    setState(() {
      _markerIcon = BitmapDescriptor.fromBytes(bytes);
      _markerBaseImage = image;
    });
    _tryBuildMarkers();
  }

  /// 生成「图钉 + 价格文字」的 Marker 图标，价格显示在图钉下方；长价格时画布自动加宽
  Future<BitmapDescriptor?> _createMarkerIconWithPrice(ui.Image baseImage, String priceText) async {
    const double iconW = 60, iconH = 60;
    const double fontSize = 24;
    const double minTextAreaH = 32;
    const double horizontalPadding = 16;
    const double maxTextWidth = 240;
    final builder = ui.ParagraphBuilder(ui.ParagraphStyle(
      fontSize: fontSize,
      textAlign: ui.TextAlign.center,
    ));
    builder.pushStyle(ui.TextStyle(color: ui.Color(0xFF000000)));
    builder.addText(priceText);
    final paragraph = builder.build()
      ..layout(ui.ParagraphConstraints(width: maxTextWidth));
    final textW = paragraph.width;
    final textH = paragraph.height;
    final totalW = (textW + horizontalPadding * 2).clamp(iconW + horizontalPadding * 2, maxTextWidth + horizontalPadding * 2);
    final totalH = iconH + (minTextAreaH > textH + 4 ? minTextAreaH : textH + 4);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.clipRect(Rect.fromLTWH(0, 0, totalW, totalH));
    canvas.drawImageRect(
      baseImage,
      Rect.fromLTWH(0, 0, baseImage.width.toDouble(), baseImage.height.toDouble()),
      Rect.fromLTWH((totalW - iconW) / 2, 0, iconW, iconH),
      Paint(),
    );
    canvas.drawParagraph(paragraph, Offset((totalW - textW) / 2, iconH));
    final picture = recorder.endRecording();
    final img = await picture.toImage(totalW.floor(), totalH.floor());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) return null;
    return BitmapDescriptor.fromBytes(byteData.buffer.asUint8List());
  }

  void _tryBuildMarkers() {
    if (_markersBuilt ||
        _markerIcon == null ||
        _initialCenter == null ||
        widget.orders.isEmpty) {
      return;
    }
    _markersBuilt = true;
    _buildMarkers();
  }

  Future<void> _buildMarkers() async {
    if (_markerIcon == null) return;
    final list = _filteredOrders;
    final baseImage = _markerBaseImage;
    final Map<String, Marker> markers = {};
    for (final order in list) {
      final lat = order.address!.latitude!;
      final lng = order.address!.longitude!;
      final priceText = formatPrice2(price: order.price);
      BitmapDescriptor? icon = _markerIcon;
      if (baseImage != null) {
        final withPrice = await _createMarkerIconWithPrice(baseImage, priceText);
        if (withPrice != null) icon = withPrice;
      }
      markers['${order.id}'] = Marker(
        markerId: MarkerId('${order.id}'),
        position: LatLng(lat, lng),
        icon: icon!,
        anchor: const Offset(0.5, 1.0),
        infoWindow: InfoWindow(title: order.title, snippet: priceText),
        onTap: () => setState(() => _selectedOrder = order),
      );
    }
    if (!mounted) return;
    setState(() {
      _markers
        ..clear()
        ..addAll(markers);
    });
  }

  /// 与 [SearchResultScreen._itemAction] 对齐：先拉最新订单，再带底部「申请」等按钮进入详情。
  Future<void> _openOrderDetail(Order order) async {
    context.loaderOverlay.show();
    try {
      final deal = await Order.viewDeal(
        context: context,
        order: order,
        query: widget.query,
      );
      if (!mounted) return;
      if (deal == null) return;

      final isOwner = deal.owner?.id == _user.id;
      if (isOwner) {
        final page = await pagePresetByStatus(
          context: context,
          order: deal,
          user: _user,
        );
        if (!mounted) return;
        await Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (context) => page),
        );
        return;
      }

      final apply = applied(deal.applicantsId, _user.id);
      final cancelledDeal = cannotApply(
        deal.cancelRecord,
        deal.cancelApplicantsId,
        _user.id,
      );
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => ViewOrderScreen(
            order: deal,
            enableShare: true,
            reportable: true,
            floatingButtonColor: apply || cancelledDeal
                ? AppColor.paragraph.withOpacity(0.2)
                : AppColor.primary,
            floatingButtonText: apply
                ? Text(
              L10n.of(context)!.applied,
              style: TextStyle(
                color: AppColor.paragraph.withOpacity(0.5),
                fontSize: 14,
              ),
            )
                : cancelledDeal
                ? Text(
              L10n.of(context)!.cannotApply,
              style: TextStyle(
                color: AppColor.paragraph.withOpacity(0.5),
                fontSize: 14,
              ),
            )
                : Text(
              L10n.of(context)!.apply,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
            floatingButtonAction: apply || cancelledDeal
                ? () {}
                : () async {
              guardApply(context, () async {
                applyConfirmationDialog(
                  context: context,
                  order: deal,
                  query: widget.query,
                );
              });
            },
            btnDescription: cancelledDeal
                ? '*${L10n.of(context)!.cannotApplyTip}'
                : null,
          ),
        ),
      );
    } finally {
      if (mounted) {
        context.loaderOverlay.hide();
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  void _openBottomSheetCurrentAreaOrders() {
    final orders = _ordersInVisibleRegion;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.25,
        maxChildSize: 0.9,
        builder: (_, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  '${L10n.of(context)!.currentAreaOrders} (${orders.length})',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    final regionOrAddress = _getOrderAddressText(context, order);
                    final hasDesc = order.details != null && order.details!.trim().isNotEmpty;
                    final hasAddr = regionOrAddress.isNotEmpty;
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Material(
                          color: Colors.white,
                          child: InkWell(
                            onTap: () {
                              Navigator.pop(context);
                              setState(() => _selectedOrder = order);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (order.thumbUrls.isNotEmpty && !_failedImageOrderIds.contains(order.id)) ...[
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        order.thumbUrls.first!.toString(),
                                        width: 64,
                                        height: 64,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) {
                                          WidgetsBinding.instance.addPostFrameCallback((_) {
                                            if (mounted) setState(() => _failedImageOrderIds.add(order.id));
                                          });
                                          return const SizedBox.shrink();
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                  ],
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          order.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 15,
                                          ),
                                        ),
                                        if (hasDesc) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            order.details!.trim(),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.grey[700],
                                            ),
                                          ),
                                        ],
                                        const SizedBox(height: 4),
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            Expanded(
                                              child: hasAddr
                                                  ? Row(
                                                children: [
                                                  Icon(
                                                    Icons.location_on,
                                                    size: 16,
                                                    color: Colors.grey[600],
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Expanded(
                                                    child: Text(
                                                      regionOrAddress,
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: Colors.grey[600],
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              )
                                                  : const SizedBox.shrink(),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              formatPrice2(price: order.price),
                                              style: TextStyle(
                                                color: AppColor.error,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 17,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Divider(height: 1, thickness: 1, color: Colors.grey[200]),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              height: 36,
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                style: const TextStyle(color: Colors.black87, fontSize: 15),
                decoration: InputDecoration(
                  hintText: l10n.searchDeal,
                  hintStyle: TextStyle(color: Colors.grey.shade600, fontSize: 15),
                  prefixIcon: Icon(Icons.search, size: 18, color: Colors.grey.shade600),
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                ),
                onSubmitted: _applySearch,
              ),
            ),
          ),
        ),
      ),
      body: _loadingLocation || _initialCenter == null
          ? const Center(child: CircularProgressIndicator())
          : Stack(
        children: [
          GoogleMap(
            onMapCreated: (GoogleMapController controller) {
              _mapController = controller;
              _updateVisibleBounds();
            },
            onCameraIdle: _updateVisibleBounds,
            initialCameraPosition: CameraPosition(
              target: _initialCenter!,
              zoom: 14.0,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: true,
            markers: _markers.values.toSet(),
            rotateGesturesEnabled: true,
            scrollGesturesEnabled: true,
            zoomGesturesEnabled: true,
            tiltGesturesEnabled: true,
          ),
          if (_selectedOrder != null) _buildInfoCard(context, _selectedOrder!),
        ],
      ),
      bottomNavigationBar: SizedBox(
        height: 56 + MediaQuery.of(context).padding.bottom,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 6,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _openBottomSheetCurrentAreaOrders,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  alignment: Alignment.center,
                  child: Text(
                    '${l10n.viewCurrentAreaOrders} (${_ordersInVisibleRegion.length})',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColor.primary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, Order order) {
    final l10n = L10n.of(context)!;
    final regionOrAddress = _getOrderAddressText(context, order);
    return Positioned(
      left: 12,
      right: 12,
      bottom: 12,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _openOrderDetail(order),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (order.thumbUrls.isNotEmpty && !_failedImageOrderIds.contains(order.id)) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          order.thumbUrls.first!.toString(),
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted) setState(() => _failedImageOrderIds.add(order.id));
                            });
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.max,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (regionOrAddress.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              regionOrAddress,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          const Spacer(),
                          Text(
                            formatPrice2(price: order.price),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColor.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      mainAxisSize: MainAxisSize.max,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Transform.translate(
                          offset: const Offset(6, -6),
                          child: IconButton(
                            icon: const Icon(Icons.close, size: 20),
                            onPressed: () => setState(() => _selectedOrder = null),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          ),
                        ),
                        FilledButton(
                          onPressed: () => _openOrderDetail(order),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColor.primary,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            minimumSize: const Size(0, 34),
                          ),
                          child: Text(
                            l10n.view,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
