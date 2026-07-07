import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../config/definition.dart';
import '../../models/tag.dart';
import '../../styles/input_decorations.dart';
import '../../widgets/tag/component/tag_form_field.dart';
import 'widgets/form_fields/photo_form_field.dart';
import 'widgets/titled_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:keyboard_detection/keyboard_detection.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../exceptions/no_internet_exception.dart';
import '../../l10n/l10n.dart';
import '../../models/zone_category.dart';
import '../../models/mystery_deal.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import '../../widgets/zone_category_picker_sheet.dart';
import '../../utils/dialog.dart';
import '../../utils/misc.dart';
import '../../utils/toast.dart';
import '../user_profile/deal_record/post_mystery_screen.dart';
import 'apis/mystery_api.dart';
import 'models/mystery_order_request.dart';

///  发布卖盲盒页面
final _logger = GetIt.instance.get<Logger>();
const _maxMinServiceDuration = 1000;
const _maxParticipants = 100000;
class MysteryOrderScreen extends StatefulWidget {
  final MysteryDeal? deal;
  final bool isMystery;
  const MysteryOrderScreen({super.key, this.deal, this.isMystery = false});

  @override
  State<MysteryOrderScreen> createState() => _MysteryOrderScreenState();
}

class _MysteryOrderScreenState extends State<MysteryOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _minServiceController = TextEditingController(text: '1');
  final _limitController = TextEditingController();
  final _keyboardController = KeyboardDetectionController();
  final _contentController = TextEditingController();
  List<Tag>? _selectedTags = [];
  final User user = GetIt.instance.get<User>();
  List<File>? _selectedFiles; // 用来接收 PhotoFormField 选中的文件
  bool _isImageLoading = true;
  bool _isSubmiting = false;

  List<ZoneCategory> _zoneCategories = [];
  int? _selectedCategoryId;

  int titleMinLen = 0;
  int titleMaxLen = 0;
  int photoNumber = 0;

  /// 判断用户是否填写完毕
  bool get _canPost {
    return _formKey.currentState!.validate();
  }

  /// 判断用户是否有权限保存或发布任务
  Future<bool> _isActive(BuildContext context) async {
    await user.updateUserStatus();
    if (user.active) {
      return true;
    } else {
      if (!context.mounted) return false;
      genericDialog(
        context: context,
        title: L10n.of(context)!.cannotCreate,
        msg: L10n.of(context)!.inactiveUser,
      );
      return false;
    }
  }
  // 获取图片base
  Future<List<String>?> _getImagesBase64() async {
    // 如果 _selectedFiles 为 null，说明用户没有修改过图片（或者初始加载回显中），
    // 此时返回 null，告诉后端不要更新图片字段
    if (_selectedFiles == null) {
      return null;
    }

    // 如果列表为空（用户删除了图片），返回空数组
    if (_selectedFiles!.isEmpty) {
      return [];
    }

    // 有新选中的图片，转 Base64
    List<String> base64List = [];
    for (var file in _selectedFiles!) {
      try {
        List<int> imageBytes = await file.readAsBytes();
        base64List.add(base64Encode(imageBytes));
      } catch (e) {
        _logger.e('Image encode error: $e');
      }
    }
    return base64List;
  }

  Map<String, dynamic>? _getInitialImages() {
    if (widget.deal == null ||
        widget.deal!.imageUrls.isEmpty) {
      return null;
    }

    // 确保 imageNames 和 imageUrls 长度一致，防止组件崩溃
    List<Uri?> urls = widget.deal!.imageUrls;
    List<String> names = widget.deal!.imageNames ?? [];

    return {
      'imageUrls': urls,
      'imageNames': names,
    };
  }

  /// 保存到草稿
  Future<int?> _saveDraft(BuildContext context) async {
    if (_isImageLoading) return null;
    final completer = Completer<int?>();
    try {
      final body = MysteryOrderRequest(
        title: _titleController.text,
        price: double.tryParse(_priceController.text),
        maxParticipants: _parseMaxParticipants(),
        // 改为无限制,可空
        minServiceDuration: _parseMinServiceDuration(),
        isMystery: widget.isMystery,
        images: await _getImagesBase64(),
        details: _contentController.text,
        tags: _selectedTags,
        categoryId: widget.isMystery ? null : _selectedCategoryId,
      )
          .toJson()
        ..removeWhere((k, v) => v == null);
      if (widget.deal == null) {
        await MysteryApi.draftDeal(body).then((id) {
          completer.complete(id);
        });
      } else {
        await MysteryApi()
            .updateDeals(id: widget.deal!.id, requestBody: body)
            .then((id) {
          completer.complete(id);
        });
      }
    } catch (e) {
      if (e is InternetConnectionException) {
        if (context.mounted) {
          showNoInternetDialog(context: context);
          ScaffoldMessenger.of(context)
              .showSnackBar( SnackBar(content: Text(L10n.of(context)!.saveSuccess)));
          completer.complete(null);
        }
      }
      if (e is TimeoutException) {
        if (context.mounted) AppToast.alert(L10n.of(context)!.timeout);
        completer.complete(null);
      }else {
        // 其他错误
        if (context.mounted) {
          AppToast.alert(L10n.of(context)!.unknownError);
          _logger.e(e.toString());
        }
        completer.complete(null);
      }
    }
    return completer.future;
  }

  /// 发布任务
  Future<int?> _postDeal(BuildContext context) async {
    if (_isImageLoading) return null;
    final completer = Completer<int?>();
    try {
      final body = MysteryOrderRequest(
        title: _titleController.text,
        price: double.tryParse(_priceController.text),
        maxParticipants: _parseMaxParticipants(),
        // 改为无限制,可空
        minServiceDuration: _parseMinServiceDuration(),
        isMystery: widget.isMystery,
        images: await _getImagesBase64(),
        details: _contentController.text,
        tags: _selectedTags,
        categoryId: widget.isMystery ? null : _selectedCategoryId,
      )
          .toJson()
        ..removeWhere((k, v) => v == null);
      if(widget.deal == null){
        await MysteryApi.postDeal(body).then((id) {
          completer.complete(id);
        });
      }else{
        body['id'] = widget.deal!.id;
        final deal = await MysteryApi.publishDeal(body);
        completer.complete(deal.id);
      }
      if(context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar( SnackBar(content: Text(L10n.of(context)!.postSuccess)));
      }
    }catch(e){
      if(e is InternetConnectionException){
        if (context.mounted) {
          showNoInternetDialog(context: context);
          ScaffoldMessenger.of(context)
              .showSnackBar( SnackBar(content: Text(L10n.of(context)!.postFailed)));
          completer.complete(null);
        }
      } else if(e is TimeoutException){
        if (context.mounted) AppToast.alert(L10n.of(context)!.timeout);
        completer.complete(null);
      }else{
        AppToast.alert(e.toString());
        _logger.e(e.toString());
        completer.complete(null);
      }
    }
    return completer.future;
  }

  bool gtePrice(num minimumPrice){
    final int price = int.tryParse(_priceController.text) ?? 0;

    final int duration = widget.isMystery
        ? 1
        : _parseMinServiceDuration();
    final int totalPrice = price * duration;

    return totalPrice >= minimumPrice ;
  }

  int _parseMinServiceDuration() {
    final parsed = int.tryParse(_minServiceController.text);
    if (parsed == null || parsed < 1) return 1;
    return min(parsed, _maxMinServiceDuration);
  }

  int? _parseMaxParticipants() {
    final parsed = int.tryParse(_limitController.text);
    if (parsed == null) return null;
    return min(parsed, _maxParticipants);
  }

  @override
  void initState() {
    if (widget.deal != null) {
      _titleController.text = widget.deal!.title;
      _priceController.text = widget.deal!.price.toString();
      var maxParticipants = '';
      _contentController.text = widget.deal?.details ?? '';
      if(widget.deal?.maxParticipants != null) {
        maxParticipants = min(widget.deal!.maxParticipants!, _maxParticipants).toString();
      }
      _limitController.text = maxParticipants;
      _minServiceController.text =
          min(widget.deal!.minServiceDuration, _maxMinServiceDuration).toString();
    }
    titleMinLen = widget.isMystery ? 10 : 5;
    titleMaxLen = widget.isMystery ? 100 : 30;
    photoNumber = widget.isMystery ? 3 : 3;
    _selectedCategoryId = widget.isMystery ? null : widget.deal?.categoryId;
    if (!widget.isMystery) {
      MysteryApi.listCategories().then((list) {
        if (!mounted) return;
        setState(() => _zoneCategories = list);
      });
    }
    super.initState();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _minServiceController.dispose();
    _limitController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minimumPrice = num.parse(Global.settings['minimum_price']);
    return KeyboardDetection(controller: _keyboardController,
        child: GestureDetector(
          onTap: (){closeKeyboard();},
          child: Scaffold(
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
                widget.isMystery
                    ? (widget.deal != null
                    ? L10n.of(context)!.editMystery
                    : L10n.of(context)!.establishMystery)
                    : (widget.deal != null
                    ? L10n.of(context)!.editService
                    : L10n.of(context)!.sellMystery),
                style: const TextStyle(fontSize: 18.0, color: Colors.white),
              ),
              centerTitle: true,

            ),
            body: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            if(widget.isMystery)...[
                              Container(
                                padding: const EdgeInsets.all(16),
                                margin: const EdgeInsets.only(bottom: 20),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.info_outline, size: 18, color: Colors.blue),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        L10n.of(context)!.mysteryPostTip,
                                        style: TextStyle(
                                          fontSize: 14,
                                          height: 1.45,
                                          color: Colors.blue.shade900,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            ],
                            SizedBox(height: 10,),
                            // 1. 标题
                            _buildLabel(L10n.of(context)!.title),
                            TextFormField(
                              controller: _titleController,
                              maxLength: titleMaxLen,
                              maxLines: 3,
                              // autovalidateMode: AutovalidateMode.onUserInteraction,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                hintText: widget.isMystery ? L10n.of(context)!.mysteryTitleTip : L10n.of(context)!.serviceTitleTip,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) return L10n.of(context)!.titleEmptyTip;
                                if (value.length > titleMaxLen) return L10n.of(context)!.titleMaxTip(titleMaxLen);
                                if(value.length < titleMinLen) return L10n.of(context)!.titleMinTip(titleMinLen);
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // 2. 時薪、最低時長、最多人數（同一行）
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _buildLabel(
                                        widget.isMystery ? L10n.of(context)!.minPrice : L10n.of(context)!.hourlyWage,
                                        fontSize: widget.isMystery ? 14 : 12,
                                      ),
                                      TextFormField(
                                        controller: _priceController,
                                        keyboardType: TextInputType.number,
                                        textInputAction: TextInputAction.next,
                                        style: TextStyle(fontSize: widget.isMystery ? 16 : 12),
                                        inputFormatters: [
                                          FilteringTextInputFormatter.digitsOnly,
                                        ],
                                        decoration: widget.isMystery
                                            ? InputDecoration(
                                          hintText: '0',
                                          prefixText: dotenv.env['CURRENCY_SYMBOL'],
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                        )
                                            : _compactMetricDecoration(
                                          hintText: '0',
                                          prefixText: dotenv.env['CURRENCY_SYMBOL'],
                                        ),
                                        validator: (value) {
                                          if (value == null || value.isEmpty) return L10n.of(context)!.minPriceTip;
                                          if((int.tryParse(value) ?? 0) <= 0) return L10n.of(context)!.minPriceTip;
                                          return null;
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                if(!widget.isMystery)...[
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        _buildLabel(L10n.of(context)!.miniDuration, fontSize: 12),
                                        TextFormField(
                                          controller: _minServiceController,
                                          keyboardType: TextInputType.number,
                                          textInputAction: TextInputAction.next,
                                          style: const TextStyle(fontSize: 12),
                                          inputFormatters: [
                                            FilteringTextInputFormatter.digitsOnly,
                                            const _MaxIntTextInputFormatter(_maxMinServiceDuration),
                                          ],
                                          decoration: _compactMetricDecoration(
                                            hintText: '1',
                                            suffixText: L10n.of(context)!.hour,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        _buildLabel(L10n.of(context)!.maxPeople, fontSize: 12),
                                        TextFormField(
                                          controller: _limitController,
                                          keyboardType: TextInputType.number,
                                          textInputAction: TextInputAction.done,
                                          style: const TextStyle(fontSize: 12),
                                          inputFormatters: [
                                            FilteringTextInputFormatter.digitsOnly,
                                            const _MaxIntTextInputFormatter(_maxParticipants),
                                          ],
                                          decoration: _compactMetricDecoration(
                                            hintText: L10n.of(context)!.defaultUnlimited,
                                            suffixText: L10n.of(context)!.person,
                                          ),
                                          validator: null,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),

                            if(!widget.isMystery)...[
                              const SizedBox(height: 32),
                              _buildZoneCategoryRow(),
                              const SizedBox(height: 24),
                              TitledTextFormField(
                                title: Text(
                                  '${L10n.of(context)!.category}/${L10n.of(context)!.tags}',
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: AppColor.title,
                                  ),
                                ),
                                field: TagFormField(
                                  initialValues: widget.deal?.tags,
                                  canCreate: isOrderTagCreateEnabled(),
                                  capacity: int.tryParse(Global.settings['tag_capacity']) ?? 10,
                                  boxHeight: 30,
                                  onChanged: (values) {
                                    _selectedTags = values.toList();
                                  },
                                  onDeleted: (values) {
                                    setState(() {
                                      _selectedTags!.remove(values);
                                    });
                                  },
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 6.0),
                              ),
                              const SizedBox(height: 20),
                              TitledTextFormField(
                                title: Text(
                                  L10n.of(context)!.content,
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: AppColor.title,
                                  ),
                                ),
                                field: TextFormField(
                                  maxLength: 500,
                                  controller: _contentController,
                                  onChanged: (_) => setState(() {
                                    // to update the counterText
                                  }),
                                  maxLines: 5,
                                  keyboardType: TextInputType.multiline,
                                  decoration: OlDealInputDecoration(
                                    counterText: '${_contentController.text.length} / 500',
                                    counterStyle: TextStyle(
                                      color: AppColor.paragraph,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 13.0,
                                      horizontal: 10.0,
                                    ),
                                  ),
                                  minLines: 5,
                                  validator: (String? value) => null,
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 6.0),
                              ),
                            ],

                            if(widget.isMystery)
                              const SizedBox(height: 16),
                            TitledTextFormField(
                              title: Row(
                                children: [
                                  Text(
                                    L10n.of(context)!.photoWithNumber(photoNumber),
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: AppColor.title,
                                    ),
                                  ),
                                  SizedBox(width: 4,),
                                  Text(
                                    L10n.of(context)!.dragTip,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColor.paragraph,
                                    ),
                                  ),
                                ],
                              ),
                              field: PhotoFormField(
                                keyboardController: _keyboardController,
                                thumbnails: (widget.deal?.thumbUrls.isNotEmpty ?? false) ? widget.deal?.thumbUrls : null,
                                initialValues: _getInitialImages(),
                                boxWidth: 120,
                                boxHeight: 120,
                                capacity: photoNumber,
                                onChanged: (images) => _selectedFiles = images,
                                onLoaded: (isLoading) {
                                  setState(() {
                                    _isImageLoading = isLoading;
                                  });
                                },
                              ),
                              padding: EdgeInsets.zero,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),


                  // 底部按钮区域
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            offset: const Offset(0, -2),
                            blurRadius: 10,
                          )
                        ]
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          // 保存草稿
                          child: FloatingActionButton.extended(
                            onPressed:(_isImageLoading || _isSubmiting) ? null :  () async {
                              if (!_canPost) return;
                              if(_isSubmiting) return;
                              _isSubmiting = true;
                              if(!gtePrice(minimumPrice)){
                                AppToast.alert(L10n.of(context)!.priceLimit(minimumPrice));
                                _isSubmiting = false;
                                return;
                              }

                              if (!await _isActive(context)) return;
                              if (!context.mounted) return;
                              context.loaderOverlay.show();
                              try{
                                await _saveDraft(context).then((dealId) async {
                                  if (!context.mounted) return;
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                      const PostMysteryScreen(tabIndex: 0),
                                    ),
                                  );
                                  if (!context.mounted) return;
                                  context.loaderOverlay.hide();
                                });
                              }finally{
                                _isSubmiting = false;
                                if(context.mounted) context.loaderOverlay.hide();
                              }
                            }
                            ,
                            heroTag: null,
                            elevation: 0,
                            highlightElevation: 0,
                            backgroundColor:  AppColor.secondary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                            label: Text(
                              L10n.of(context)!.draft,
                              style: const TextStyle(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          // 确定发布
                          child: FloatingActionButton.extended(
                            onPressed:(_isImageLoading || _isImageLoading) ? null : () async{
                              if (!_canPost) return;
                              if(_isSubmiting) return;
                              _isSubmiting = true;
                              if(!gtePrice(minimumPrice)){
                                AppToast.alert(L10n.of(context)!.priceLimit(minimumPrice));
                                _isSubmiting = false;
                                return;
                              }
                              closeKeyboard();
                              //  发布任务
                              if (!await _isActive(context)) return;
                              if (!context.mounted) return;
                              context.loaderOverlay.show();
                              try{
                                await _postDeal(context).then((dealId) {
                                  if (!context.mounted) return;
                                  //  发布成功后跳转页面
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                      const PostMysteryScreen(tabIndex: 1),
                                    ),
                                  );
                                  if (!context.mounted) return;
                                  context.loaderOverlay.hide();
                                });
                              }on Exception catch(e){
                                _logger.e(e.toString());
                              }
                              finally{
                                _isSubmiting = false;
                                if(context.mounted) context.loaderOverlay.hide();
                              }
                            },
                            heroTag: null,
                            elevation: 0,
                            highlightElevation: 0,
                            backgroundColor:AppColor.primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                            label: Text(
                              L10n.of(context)!.publish,
                              style: const TextStyle(
                                color:  Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        )
    );
  }

  // 辅助方法：构建标签
  String _zoneCategoryButtonLabel(L10n l10n) {
    if (_selectedCategoryId == null) return l10n.haveNo;
    for (final c in _zoneCategories) {
      if (c.id == _selectedCategoryId) return c.name;
    }
    return l10n.haveNo;
  }

  Future<void> _openZoneCategoryPicker() async {
    if (_zoneCategories.isEmpty) return;
    final result = await showZoneCategoryPickerSheet(
      context: context,
      categories: _zoneCategories,
      selectedCategoryId: _selectedCategoryId,
    );
    if (!mounted || result == null) return;
    if (result.categoryId == _selectedCategoryId) return;
    setState(() => _selectedCategoryId = result.categoryId);
  }

  Widget _buildZoneCategoryRow() {
    final l10n = L10n.of(context)!;
    final loading = _zoneCategories.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.publishDealZoneLabel,
          style: TextStyle(
            fontSize: 15,
            color: AppColor.title,
          ),
        ),
        const SizedBox(height: 8),
        if (loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          )
        else
          ZoneCategoryPickerButton(
            label: _zoneCategoryButtonLabel(l10n),
            hasZoneSelected: _selectedCategoryId != null,
            onTap: _openZoneCategoryPicker,
          ),
      ],
    );
  }

  Widget _buildLabel(String text, {double fontSize = 14}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }

  InputDecoration _compactMetricDecoration({
    String? hintText,
    String? prefixText,
    String? suffixText,
  }) {
    const compactStyle = TextStyle(fontSize: 12);
    return InputDecoration(
      hintText: hintText,
      hintStyle: compactStyle.copyWith(color: Colors.grey),
      prefixText: prefixText,
      prefixStyle: compactStyle,
      suffixText: suffixText,
      suffixStyle: compactStyle,
      isDense: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
    );
  }
}

class _MaxIntTextInputFormatter extends TextInputFormatter {
  const _MaxIntTextInputFormatter(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final text = newValue.text;
    if (text.isEmpty) return newValue;
    final value = int.tryParse(text);
    if (value == null || value > max) return oldValue;
    return newValue;
  }
}
