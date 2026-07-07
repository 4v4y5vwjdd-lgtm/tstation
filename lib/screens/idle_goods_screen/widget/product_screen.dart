import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:keyboard_detection/keyboard_detection.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:requests/requests.dart';

import '../../../config/definition.dart';
import '../../../l10n/l10n.dart';
import '../../../models/idle/product_category_node.dart';
import 'product_category_picker_sheet.dart';
import '../../../models/idle/editable_product_image.dart';
import '../../../models/idle/product_model.dart';
import '../../../models/user.dart';
import '../../../services/api.dart';
import '../../../styles/color.dart';
import '../../../styles/input_decorations.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/misc.dart';
import '../../../utils/validation.dart';
import '../../../widgets/custom_deal_button.dart';
import '../../authentication/authentication_screen.dart';
import '../../order/widgets/form_fields/photo_form_field.dart';
import '../../order/widgets/titled_form_field.dart';
import '../profile/mine_provider.dart';
import 'package:provider/provider.dart';

// 动态状态模型
class DynamicConditionItem {
  final int id;
  final String label;
  final String description;

  DynamicConditionItem({required this.id, required this.label, required this.description});

  factory DynamicConditionItem.fromJson(Map<String, dynamic> json) {
    return DynamicConditionItem(
      id: json['id'] ?? 0,
      label: json['label'] ?? '',
      description: json['description'] ?? '',
    );
  }
}

/// Create and update order
class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key, this.product});

  final ProductModel? product;

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _categoryFieldKey = GlobalKey<FormFieldState<ProductCategoryNode?>>();
  final User user = GetIt.instance.get<User>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _deliveryController = TextEditingController();
  List<EditableProductImage>? images = [];
  bool _isLoading = true; // 页面及配置数据统一的加载锁
  bool _speedEnabled = false;

  // ✨ 核心全动态交互状态
  List<DynamicConditionItem> _remoteConditions = []; // 从后端拉取过来的全部状态列表
  DynamicConditionItem? _selectedCondition;          // 当前选中的状态对象
  bool _isPriceFree = false;                         // 是否免费状态

  List<ProductCategoryNode> _categories = [];
  ProductCategoryNode? _selectedCategory;

  final _keyboardController = KeyboardDetectionController();

  @override
  void initState() {
    _titleController.text = widget.product?.title ?? '';
    _contentController.text = widget.product?.description ?? '';
    _contactController.text = widget.product?.contact ?? '';
    _deliveryController.text = widget.product?.deliveryMethod ?? '';

    // 初始化价格与免费切换胶囊状态
    if (widget.product != null && widget.product!.price == 0) {
      _isPriceFree = true;
      _priceController.text = '0';
    } else {
      _isPriceFree = false;
      _priceController.text = widget.product?.price.toString() ?? '';
    }

    images = (widget.product?.images ?? [])
        .asMap()
        .entries.map((e) => EditableProductImage(
        url: e.value.url,
        path: e.value.path,
        thumbUrl: e.value.thumbnailUrl,
        thumbPath: e.value.thumbnailPath,
        sort: e.key
    ))
        .toList();

    super.initState();

    //  页面初始化时拉取后端配置
    _fetchInitialData();
  }

  int? get _effectiveCategoryId => _selectedCategory?.id;

  void _initCategorySelection() {
    final categoryId = widget.product?.categoryId;
    if (categoryId == null) return;
    _selectedCategory = ProductCategoryNode.findById(_categories, categoryId);
    _categoryFieldKey.currentState?.didChange(_selectedCategory);
  }

  void _syncCategoryField() {
    _categoryFieldKey.currentState?.didChange(_selectedCategory);
    _categoryFieldKey.currentState?.validate();
  }

  Future<void> _showCategoryPicker() async {
    closeKeyboard();
    if (_categories.isEmpty) return;

    final picked = await ProductCategoryPickerSheet.show(
      context: context,
      roots: _categories,
      initialSelection: _selectedCategory,
    );
    if (picked != null && mounted) {
      setState(() => _selectedCategory = picked);
      _syncCategoryField();
    }
  }

  Future<void> _fetchInitialData() async {
    try {
      final conditionsRes = await Api().get(path: 'api/idle/product/conditions');
      final categoriesRes = await Api().get(path: 'api/idle/product/categories');

      if (conditionsRes?.success ?? false) {
        final resData = conditionsRes?.data?['conditions'];
        final List<dynamic> list = resData ?? [];
        _remoteConditions =
            list.map((e) => DynamicConditionItem.fromJson(e)).toList();

        if (widget.product != null) {
          _selectedCondition = _remoteConditions.firstWhere(
                (item) => item.id == widget.product!.condition,
            orElse: () => _remoteConditions.isNotEmpty
                ? _remoteConditions.first
                : DynamicConditionItem(id: 1, label: '', description: ''),
          );
        } else if (_remoteConditions.isNotEmpty) {
          _selectedCondition = _remoteConditions.first;
        }
      }

      if (categoriesRes?.success ?? false) {
        final list = categoriesRes?.data?['categories'] as List<dynamic>? ?? [];
        _categories = [
          for (final item in list)
            ProductCategoryNode.fromJson(item as Map<String, dynamic>),
        ];
        _initCategorySelection();
      }
    } catch (e) {
      debugPrint('Fetch product form data error: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _contentController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  // ✨ 动态渲染仿 Carousell 的半屏底部选择器（完全盲刷后端传回的 List）
  void _showConditionPicker() {
    closeKeyboard();
    if (_remoteConditions.isEmpty) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                title:  Text(L10n.of(context)!.condition, style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
                centerTitle: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                automaticallyImplyLeading: false,
                leading: IconButton(
                  icon: const Icon(Icons.close, color: Colors.black),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const Divider(),
              ..._remoteConditions.map((item) {
                final isSelected = _selectedCondition?.id == item.id;
                return InkWell(
                  onTap: () {
                    setState(() => _selectedCondition = item);
                    Navigator.pop(context);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.label, // 动态渲染后端下发的翻译好文本
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  color: isSelected ? AppColor.secondary : Colors.black,
                                ),
                              ),
                              if (item.description.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  item.description, // 动态说明文案
                                  style: TextStyle(fontSize: 12, color: AppColor.paragraph),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? AppColor.secondary : Colors.grey,
                              width: isSelected ? 6 : 2,
                            ),
                          ),
                          width: 20,
                          height: 20,
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 15,
        color: AppColor.title,
      ),
    );
  }

  // 胶囊组件
  Widget _buildCapsuleButton({required String title, required bool isSelected, required VoidCallback onTap}) {
    final themeColor = AppColor.secondary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? themeColor.withValues(alpha: 0.12) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? themeColor : AppColor.paragraph,
            width: 1,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? themeColor : AppColor.paragraph,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;
    // 状态接口还未返回时，整页优雅骨架等待
    if (_isLoading && _remoteConditions.isEmpty && _categories.isEmpty) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColor.primary)),
      );
    }

    return KeyboardDetection(
      controller: _keyboardController,
      child: GestureDetector(
        onTap: () {
          closeKeyboard();
        },
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: AppColor.primary,
            elevation: 0.0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
            title: Text(
              widget.product != null ? L10n.of(context)!.editItem : L10n.of(context)!.postItem,
              style: const TextStyle(fontSize: 18.0, color: Colors.white),
            ),
            centerTitle: true,
          ),
          body: SafeArea(child: ScrollConfiguration(
            behavior: DisableScrollGlow(),
            child: SafeArea(child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 18.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 標題
                    TitledTextFormField(
                      title: Text(
                        L10n.of(context)!.title,
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColor.title,
                        ),
                      ),
                      field: TextFormField(
                        maxLength: 30,
                        controller: _titleController,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        textInputAction: TextInputAction.done,
                        decoration: OlDealInputDecoration(
                          counterText: '',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10.0,
                            horizontal: 10.0,
                          ),
                        ),
                        validator: (String? value) {
                          if (value == null || value.trim().length < 5) {
                            return L10n.of(context)!.orderTitleAlert;
                          }
                          return null;
                        },
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                    ),
                    const SizedBox(height: 12),

                    // 價格
                    TitledTextFormField(
                      title: _sectionTitle(l10n.price),
                      field: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _buildCapsuleButton(
                                title: l10n.forSaleCapsule,
                                isSelected: !_isPriceFree,
                                onTap: () {
                                  setState(() {
                                    _isPriceFree = false;
                                    _priceController.clear();
                                  });
                                },
                              ),
                              const SizedBox(width: 10),
                              _buildCapsuleButton(
                                title: l10n.forFreeCapsule,
                                isSelected: _isPriceFree,
                                onTap: () {
                                  setState(() {
                                    _isPriceFree = true;
                                    _priceController.text = '0';
                                  });
                                },
                              ),
                            ],
                          ),
                          if (!_isPriceFree) ...[
                            const SizedBox(height: 10),
                            TextFormField(
                              controller: _priceController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                              ],
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              textInputAction: TextInputAction.done,
                              decoration: OlDealInputDecoration(
                                label: Text(L10n.of(context)!.hkd),
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 10.0,
                                  horizontal: 10.0,
                                ),
                              ),
                              validator: (String? value) {
                                if (_isPriceFree) return null;
                                if (value == '' || value == null) {
                                  return L10n.of(context)!.required;
                                }
                                if (!isNumeric(value)) {
                                  return L10n.of(context)!.inputNumber;
                                }
                                final parsed = double.parse(value);
                                if (parsed < 0) {
                                  return L10n.of(context)!.validAmountTip;
                                }
                                if (parsed > DealPriceLimits.maxHkd) {
                                  return L10n.of(context)!.dealPriceTooHigh(DealPriceLimits.maxHkdDisplay);
                                }
                                return null;
                              },
                            ),
                          ],
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                    ),
                    const SizedBox(height: 12),

                    // 分类
                    TitledTextFormField(
                      title: _sectionTitle(l10n.category),
                      field: FormField<ProductCategoryNode?>(
                        key: _categoryFieldKey,
                        initialValue: _selectedCategory,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (value) {
                          if (value == null) {
                            return L10n.of(context)!.required;
                          }
                          return null;
                        },
                        builder: (state) {
                          return InkWell(
                            onTap: _showCategoryPicker,
                            borderRadius: BorderRadius.circular(4),
                            child: InputDecorator(
                              decoration: OlDealInputDecoration(
                                isDense: true,
                                errorText: state.errorText,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 10.0,
                                  horizontal: 10.0,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _selectedCategory != null
                                          ? _selectedCategory!.localizedPath(
                                        _categories,
                                      )
                                          : l10n.category,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: _selectedCategory != null
                                            ? AppColor.title
                                            : AppColor.paragraph,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_forward_ios,
                                    size: 14,
                                    color: AppColor.paragraph,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                    ),
                    const SizedBox(height: 12),

                    // 物品狀況
                    TitledTextFormField(
                      title: _sectionTitle(l10n.condition),
                      field: InkWell(
                        onTap: _showConditionPicker,
                        borderRadius: BorderRadius.circular(4),
                        child: InputDecorator(
                          decoration: const OlDealInputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              vertical: 10.0,
                              horizontal: 10.0,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _selectedCondition != null
                                      ? _selectedCondition!.label
                                      : l10n.selectCondition,
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: _selectedCondition != null
                                        ? AppColor.title
                                        : AppColor.paragraph,
                                  ),
                                ),
                              ),
                              Icon(Icons.arrow_forward_ios, size: 14, color: AppColor.paragraph),
                            ],
                          ),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                    ),
                    const SizedBox(height: 12),

                    // 内容
                    TitledTextFormField(
                      title: _sectionTitle(L10n.of(context)!.content),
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
                      padding: const EdgeInsets.symmetric(vertical: 0),
                    ),
                    const SizedBox(height: 12),
                    // 交收
                    TitledTextFormField(
                      title: _sectionTitle(l10n.deliveryMethod),

                      field: TextFormField(
                        controller: _deliveryController,
                        maxLength: 30,
                        textInputAction: TextInputAction.done,
                        decoration: OlDealInputDecoration(
                          label: Text(l10n.deliveryHint),
                          isDense: true,
                          counterText: '',
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10.0,
                            horizontal: 10.0,
                          ),
                        ),
                        validator: (String? value) => null,
                      ),
                      padding: const EdgeInsets.only(bottom: 6),
                    ),
                    const SizedBox(height: 32),
                    // 联络
                    TitledTextFormField(
                      title: _sectionTitle(L10n.of(context)!.contactInfo),
                      field: TextFormField(
                        controller: _contactController,
                        maxLength: 30,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        textInputAction: TextInputAction.done,
                        decoration: OlDealInputDecoration(
                          label: Text('WhatsApp / IG / Facebook / Email'),
                          isDense: true,
                          counterText: '',
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10.0,
                            horizontal: 10.0,
                          ),
                        ),
                        validator: (String? value) {
                          if (value == '' || value == null) {
                            return L10n.of(context)!.required;
                          }
                          return null;
                        },
                      ),
                      padding: const EdgeInsets.only(bottom: 6),
                    ),
                    const SizedBox(height: 32),

                    // 图片
                    TitledTextFormField(
                      title: Row(
                        children: [
                          Text(
                            L10n.of(context)!.photoWithNumber(3),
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
                        thumbnails: (widget.product?.images.isNotEmpty ?? false)
                            ? widget.product?.images
                            .map((e) => Uri.parse(e.displayUrl))
                            .toList()
                            : null,
                        initialValues: widget.product?.images != null
                            ? {
                          'imageUrls': widget.product?.images.map((e)=>e.url).toList(),
                          'imageNames': widget.product?.images.map((e)=>e.path).toList(),
                        }
                            : null,
                        boxWidth: 120,
                        boxHeight: 120,
                        validator: (List<File>? files) {
                          if (files == null || files.isEmpty) {
                            return L10n.of(context)!.uploadImageRequired;
                          }
                          return null;
                        },
                        onChanged: (files) {
                          setState(() {
                            images = files?.asMap().entries.map((e) {
                              return EditableProductImage(
                                file: e.value,
                                sort: e.key,
                              );
                            }).toList();
                          });
                        },
                        onLoaded: (isLoading) {
                          setState(() {
                            _isLoading = isLoading;
                          });
                        },
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    const SizedBox(
                      height: 18,
                    ),
                    Row(
                      children: [
                        // 主提交按钮（发布 / 保存修改）
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: FloatingActionButton.extended(
                              onPressed: _isLoading
                                  ? null
                                  : () async { await _submit(); },
                              heroTag: null,
                              elevation: 0,
                              highlightElevation: 0,
                              backgroundColor: _isLoading
                                  ? AppColor.primary.withOpacity(0.3)
                                  : AppColor.primary,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                              label: Text(
                                widget.product != null ? L10n.of(context)!.save : L10n.of(context)!.publish,
                                style: TextStyle(
                                  color: _isLoading ? Colors.white.withOpacity(0.7) : Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 15,
                    ),
                  ],
                ),
              ),
            )),
          )),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedCondition == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select item condition')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      context.loaderOverlay.show();

      if ((images == null || images!.isEmpty) && widget.product?.images != null) {
        images = widget.product!.images.asMap().entries.map((e) {
          return EditableProductImage(
            url: e.value.url,
            path: e.value.path,
            sort: e.key,
            file: null,
          );
        }).toList();
      }

      images?.sort((a, b) => a.sort.compareTo(b.sort));

      final imageConfigs = <Map<String, dynamic>>[];
      int newFileCounter = 0;

      final uri = Uri.https(AppConnectivity.appHost, '/api/idle/product/store');
      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll(Api().defaultHeaders);

      request.fields['title'] = _titleController.text.trim();
      request.fields['price'] = _isPriceFree ? '0' : _priceController.text.trim();
      request.fields['description'] = _contentController.text.trim();
      request.fields['contact'] = _contactController.text.trim();

      // ✨ 将当前选中的动态 id 传给后端
      request.fields['condition'] = _selectedCondition!.id.toString();
      request.fields['delivery_method'] = _deliveryController.text.trim();
      request.fields['category_id'] = _effectiveCategoryId!.toString();

      if (widget.product?.id != null) {
        request.fields['id'] = widget.product!.id.toString();
      }
      for (int i = 0; i < (images?.length ?? 0); i++) {
        final img = images![i];
        img.sort = i;

        if (img.file == null) {
          imageConfigs.add({
            'type': 'old',
            'url': img.url,
            'path': img.path,
            'thumbnail_url': img.thumbUrl,
            'thumbnail_path': img.thumbPath,
            'sort': img.sort,
          });
        } else {
          final fileKey = 'new_file_$newFileCounter';
          imageConfigs.add({
            'type': 'new',
            'file_key': fileKey,
            'sort': img.sort,
          });
          request.files.add(
            await http.MultipartFile.fromPath(
              fileKey,
              img.file!.path,
            ),
          );
          newFileCounter++;
        }
      }

      request.fields['image_configs'] = jsonEncode(imageConfigs);

      final response = await request.send();
      final res = await http.Response.fromStream(response);

      final dealResponse = DealResponse.fromJson(
        res.json(),
        ResponseInfo.fromResponse(res),
      );
      getIt.get<Logger>().d(dealResponse.success);
      if (dealResponse.success) {
        if(!mounted)return;
        context.loaderOverlay.hide();
        Navigator.of(context).pop(true);
        return;
      }
    } catch (e) {
      debugPrint('submit error: $e');
    } finally {
      if (mounted) {
        context.loaderOverlay.hide();
        setState(() => _isLoading = false);
      }
    }
  }
}