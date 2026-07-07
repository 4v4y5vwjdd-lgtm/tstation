import 'dart:async';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:collection/collection.dart';
import 'package:get_it/get_it.dart';
import 'package:keyboard_detection/keyboard_detection.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../utils/toast.dart';
import '../../config/definition.dart';
import '../../enums/verify_status.dart';
import '../../exceptions/no_internet_exception.dart';
import '../../l10n/l10n.dart';
import '../../models/address.dart';
import '../../models/zone_category.dart';
import '../../models/order.dart';
import '../../models/tag.dart';
import '../../models/user.dart';
import '../../services/api.dart';
import '../../styles/color.dart';
import '../../styles/input_decorations.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/dialog.dart';
import '../../utils/misc.dart';
import '../../utils/validation.dart';
import '../../widgets/deal/applicant_requirements.dart';
import '../../widgets/tag/component/tag_form_field.dart';
import '../../widgets/zone_category_picker_sheet.dart';
import '../user_profile/deal_record/application_selection/application_selection_screen.dart';
import '../user_profile/deal_record/post_deal_records_screen.dart';

import 'apis/mystery_api.dart';
import 'models/new_order.dart';
import 'widgets/address_selection_button.dart';
import 'widgets/form_fields/photo_form_field.dart';
import 'widgets/titled_form_field.dart';

/// Create and update order
class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key, this.order});

  final Order? order;

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final User user = GetIt.instance.get<User>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  List<Tag>? _selectedTags = [];
  List<File>? _selectedImages = [];
  Address? _selectedAddress;
  bool _isLoading = true;
  bool _notUpdated = false;
  bool _isSubmiting = false;
  List<ZoneCategory> _zoneCategories = [];
  int? _selectedCategoryId;
  bool _speedEnabled = false;
  bool _isContinuous = true; // 任务模式: 默认持续
  ApplicantRequirementsData _applicantRequirements =
  const ApplicantRequirementsData();
  final _applicantRequirementsFormKey =
  GlobalKey<ApplicantRequirementsFormState>();

  final _keyboardController = KeyboardDetectionController();
  NewOrder _getOrder() {
    return NewOrder(
      title: _titleController.text,
      price: double.tryParse(_priceController.text),
      details: _contentController.text,
      images: _selectedImages,
      address: _selectedAddress,
      tags: _selectedTags,
      categoryId: _selectedCategoryId,
      speed: _speedEnabled ? 1 : null,
      continuous: _isContinuous,
      requiredGender: _applicantRequirements.requiredGender,
      minAge: _applicantRequirements.minAge,
      maxAge: _applicantRequirements.maxAge,
      applicantRequirement: _applicantRequirements.requirementNote,
    );
  }

  @override
  void initState() {
    _titleController.text = widget.order?.title ?? '';
    _priceController.text = widget.order?.price.toString() ?? '';
    _contentController.text = widget.order?.details ?? '';
    _selectedAddress = widget.order?.address;
    _selectedTags = widget.order?.tags;
    _selectedCategoryId = widget.order?.categoryId;
    _speedEnabled = widget.order?.isInstantCash ?? false;
    // Initialize task mode from existing order if available
    try {
      _isContinuous = widget.order?.continuous ?? true;
    } catch (_) {
      // ignore
    }
    if (widget.order != null) {
      _applicantRequirements = ApplicantRequirementsData.fromOrder(widget.order!);
    }
    MysteryApi.listCategories().then((list) {
      if (!mounted) return;
      setState(() => _zoneCategories = list);
    });
    super.initState();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minimumPrice = num.parse(Global.settings['minimum_price']);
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
                Navigator.of(context).pop();
              },
            ),
            title: Text(
              widget.order != null ? L10n.of(context)!.editDeal : L10n.of(context)!.buyTime,
              style: const TextStyle(fontSize: 18.0, color: Colors.white),
            ),
            centerTitle: true,
          ),
          body: ScrollConfiguration(
            behavior: DisableScrollGlow(),
            child: SafeArea(child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 18.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                        onChanged: (_) => setState(() {
                          // to update the counterText
                        }),
                        decoration: OlDealInputDecoration(
                          counterText: '${_titleController.text.length} / 30',
                          counterStyle: TextStyle(
                            color: AppColor.paragraph,
                          ),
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
                    TitledTextFormField(
                      title: Text(
                        L10n.of(context)!.rewardAmount,
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColor.title,
                        ),
                      ),
                      field: TextFormField(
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
                          if (value == '' || value == null) {
                            return L10n.of(context)!.required;
                          }
                          if (!isNumeric(value)) {
                            return L10n.of(context)!.inputNumber;
                          }
                          final parsed = double.tryParse(value);
                          if (parsed == null || parsed < minimumPrice) {
                            return L10n.of(context)!.priceLimit(minimumPrice);
                          }
                          if (parsed > DealPriceLimits.maxHkd) {
                            return L10n.of(context)!.dealPriceTooHigh(DealPriceLimits.maxHkdDisplay);
                          }
                          return null;
                        },
                      ),
                      padding: const EdgeInsets.only(bottom: 6),
                    ),
                    const SizedBox(height: 32),
                    _buildInstantCashRow(),
                    const SizedBox(height: 36),
                    _buildZoneCategoryRow(),
                    const SizedBox(height: 32),
                    TitledTextFormField(
                      title: Text(
                        '${L10n.of(context)!.category}/${L10n.of(context)!.tags}',
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColor.title,
                        ),
                      ),
                      field: TagFormField(
                        initialValues: widget.order?.tags,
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
                    const SizedBox(height: 32),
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
                      padding: const EdgeInsets.symmetric(vertical: 0),
                    ),
                    const SizedBox(height: 12),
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
                        thumbnails: (widget.order?.thumbUrls.isNotEmpty ?? false) ? widget.order?.thumbUrls : null,
                        initialValues: widget.order?.imageUrls != null
                            ? {
                          'imageUrls': widget.order?.imageUrls,
                          'imageNames': widget.order?.imageNames,
                        }
                            : null,
                        boxWidth: 120,
                        boxHeight: 120,
                        onChanged: (images) => _selectedImages = images,
                        onLoaded: (isLoading) {
                          setState(() {
                            _isLoading = isLoading;
                          });
                        },
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    const SizedBox(height: 32),
                    ApplicantRequirementsForm(
                      key: _applicantRequirementsFormKey,
                      initial: _applicantRequirements,
                      onChanged: (value) {
                        setState(() => _applicantRequirements = value);
                      },
                    ),
                    const SizedBox(
                      height: 18,
                    ),
                    AddressSelectionButton(
                      context: context,
                      order: _getOrder(),
                      onChanged: (order) => _selectedAddress = order.address,
                    ),
                    const SizedBox(height: 12),
                    // 任務模式
                    Padding(
                      padding: const EdgeInsets.only(bottom: 0.0),
                      child: Text(
                        L10n.of(context)!.taskMode,
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColor.title,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(2.0),
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: _isContinuous ? AppColor.primary : Colors.transparent,
                                side: BorderSide(color: AppColor.primary),
                                splashFactory: NoSplash.splashFactory,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isContinuous = true;
                                });
                              },
                              child: Text(
                                L10n.of(context)!.continuousMode,
                                style: TextStyle(
                                  color: _isContinuous ? Colors.white : AppColor.primary,
                                  fontSize: 13.0,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(2.0),
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: !_isContinuous ? AppColor.primary : Colors.transparent,
                                side: BorderSide(color: AppColor.primary),
                                splashFactory: NoSplash.splashFactory,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isContinuous = false;
                                });
                              },
                              child: Text(
                                L10n.of(context)!.singleMode,
                                style: TextStyle(
                                  color: !_isContinuous ? Colors.white : AppColor.primary,
                                  fontSize: 13.0,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 25,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if ((widget.order?.statusId == 11 || widget.order == null) ||
                            widget.order?.verify == VerifyStatus.warning ||
                            widget.order?.verify == VerifyStatus.checking)
                          Padding(
                            padding: const EdgeInsets.only(right: 5.0),
                            child: SizedBox(
                              width: MediaQuery.of(context).size.width * 0.3,
                              child: FloatingActionButton.extended(
                                onPressed: _isLoading
                                    ? null
                                    : () async {
                                  closeKeyboard();
                                  if (!_formKey.currentState!.validate()) return;
                                  if (!_validateApplicantRequirements(context)) {
                                    return;
                                  }
                                  if(_isSubmiting) return;
                                  _isSubmiting = true;
                                  await user.updateUserStatus();
                                  if (!context.mounted) return;
                                  if (!user.active) {
                                    genericDialog(
                                      context: context,
                                      title: L10n.of(context)!.cannotCreate,
                                      msg: L10n.of(context)!.inactiveUser,
                                    );
                                    return;
                                  }
                                  context.loaderOverlay.show();
                                  await updateDeal(context).then((dealId) async {
                                    if (!context.mounted) return;
                                    context.loaderOverlay.hide();
                                    if (dealId != null) {
                                      if (widget.order != null) {
                                        Navigator.of(context).pop<int>(0);
                                      } else {
                                        Navigator.of(context).pushReplacement(
                                          MaterialPageRoute(
                                            builder: (context) => const PostDealRecordsScreen(tabIndex: 0),
                                          ),
                                        );
                                      }
                                    }
                                  });
                                  _isSubmiting =false;
                                },
                                heroTag: null,
                                elevation: 0,
                                highlightElevation: 0,
                                backgroundColor: _isLoading ? AppColor.secondary.withOpacity(0.3) : AppColor.secondary,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                label: Text(
                                  L10n.of(context)!.draft,
                                  style: TextStyle(
                                    color: _isLoading ? Colors.white.withOpacity(0.7) : Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Expanded(
                          child: FloatingActionButton.extended(
                            onPressed: _isLoading
                                ? null
                                : () async {
                              closeKeyboard();
                              if (!_formKey.currentState!.validate()) return;
                              if (!_validateApplicantRequirements(context)) {
                                return;
                              }
                              if(_isSubmiting)return;
                              _isSubmiting = true;
                              await user.updateUserStatus();
                              if (!context.mounted) return;
                              if (!user.active) {
                                genericDialog(
                                  context: context,
                                  title: L10n.of(context)!.cannotCreate,
                                  msg: L10n.of(context)!.inactiveUser,
                                );
                                return;
                              }
                              context.loaderOverlay.show();
                              await updateDeal(context).then((dealId) async {
                                if (!_notUpdated && dealId != null) {
                                  if (!context.mounted) return;
                                  await Order.publishDeal(
                                    context,
                                    id: dealId,
                                    fromCreate: true,
                                    edit: widget.order != null,
                                  );

                                  if (!context.mounted) return;
                                  if (widget.order != null) {
                                    Navigator.of(context).pop<int>(1);
                                  } else {
                                    Navigator.of(context).pushReplacement(
                                      MaterialPageRoute(
                                        builder: (context) => const PostDealRecordsScreen(tabIndex: 1),
                                      ),
                                    );
                                  }
                                }
                                if (context.mounted) {
                                  context.loaderOverlay.hide();
                                }
                              });
                              _isSubmiting = false;
                            },
                            heroTag: null,
                            elevation: 0,
                            highlightElevation: 0,
                            backgroundColor: _isLoading ? AppColor.primary.withOpacity(0.3) : AppColor.primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                            label: Text(
                              L10n.of(context)!.publish,
                              style: TextStyle(
                                color: _isLoading ? Colors.white.withOpacity(0.7) : Colors.white,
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
          ),
        ),
      ),
    );
  }

  String _zoneCategoryButtonLabel(L10n l10n) {
    if (_selectedCategoryId == null) return l10n.haveNo;
    final match = _zoneCategories.firstWhereOrNull(
          (c) => c.id == _selectedCategoryId,
    );
    return match?.name ?? l10n.haveNo;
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
            padding: EdgeInsets.symmetric(vertical: 0),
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

  Widget _buildInstantCashRow() {
    final l10n = L10n.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    l10n.instantCash,
                    style: TextStyle(
                      fontSize: 15,
                      color: AppColor.title,
                    ),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => showInstantCashInfoDialog(context),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.info_outline,
                        size: 18,
                        color: AppColor.paragraph,
                      ),
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => showInstantCashInfoDialog(context),
                behavior: HitTestBehavior.opaque,
                child: Text(
                  l10n.instantCashDialogDescription,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color: AppColor.paragraph,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        CupertinoSwitch(
          value: _speedEnabled,
          activeTrackColor: AppColor.secondary,
          onChanged: (value) => setState(() => _speedEnabled = value),
        ),
      ],
    );
  }

  bool _validateApplicantRequirements(BuildContext context) {
    if (_applicantRequirements.isAgeRangeValid) {
      return true;
    }
    _applicantRequirementsFormKey.currentState?.expandIfCollapsed();
    AppToast.alert(L10n.of(context)!.applicantRequirementsAgeRangeInvalid);
    return false;
  }

  Future<int?> updateDeal(
      BuildContext context,
      ) async {
    setState(() {
      _isLoading = true;
    });
    final completer = Completer<int?>();
    if (widget.order == null) {
      try {
        await Api()
            .post(
          path: '/api/order',
          payload: _getOrder().toJson()..removeWhere((k, v) => v == null),
        )
            ?.then((res) async {
          if (res.success) {
            completer.complete(res.data!['order']['id']);
          } else {
            AppToast.warn(res.message);
            completer.complete(null);
          }
        });
      } on InternetConnectionException catch (_) {
        if (context.mounted) {
          showNoInternetDialog(context: context);
          setState(() {
            _isLoading = false;
          });
          completer.complete(null);
        }
      } on TimeoutException catch (_) {
        setState(() {
          _isLoading = false;
        });
        if (context.mounted) AppToast.alert(L10n.of(context)!.timeout);
        completer.complete(null);
      }
    } else {
      await Order.getDealById(
        context: context,
        ids: widget.order!.id,
      ).then((deal) {
        if (deal.applicantsId != null && deal.applicantsId!.isNotEmpty) {
          context.loaderOverlay.hide();
          genericDialog(
            context: context,
            title: L10n.of(context)!.cantEdit,
            msg: L10n.of(context)!.userApplying,
            buttonText: L10n.of(context)!.checkNow,
            onDismissed: () async {
              await Order.getDealById(context: context, ids: deal.id).then((newOrder) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => ApplicationSelectionScreen(order: newOrder),
                  ),
                );
              });
            },
          );
          setState(() {
            _notUpdated = true;
          });
        }
      });
      var order = _getOrder().toJson()..removeWhere((k, v) => v == null);
      order['id'] = widget.order!.id;
      order['required_gender'] = _applicantRequirements.requiredGender;
      order['min_age'] = _applicantRequirements.minAge;
      order['max_age'] = _applicantRequirements.maxAge;
      order['applicant_requirement'] =
          _applicantRequirements.requirementNote?.trim();
      if (const DeepCollectionEquality().equals(_getOrder().address?.toJson(), widget.order?.address?.toJson())) {
        // To indicate that the address do not need to be updated
        order['address'] = null;
      } else {
        if (order['address'] != null && order['address']['google_map_id'] != null) {
          order['address']['country_code'] = null;
          order['address']['province_code'] = null;
          order['address']['region_code'] = null;
          order['address']['city_code'] = null;
        }
      }
      if (const DeepCollectionEquality().equals(_getOrder().tags, widget.order?.tags)) {
        // To indicate that the tags do not need to be updated
        order['tags'] = null;
      }
      try {
        await Api()
            .post(
          path: '/api/order/update',
          payload: order,
        )
            ?.then((res) {
          if (res.success) {
            completer.complete(res.data!['order']['id']);
          } else {
            AppToast.warn(res.message);
            completer.complete(null);
          }
        });
      } on InternetConnectionException catch (_) {
        if (context.mounted) {
          showNoInternetDialog(context: context);
          setState(() {
            _isLoading = false;
          });
        }
        completer.complete(null);
      } on TimeoutException catch (_) {
        setState(() {
          _isLoading = false;
        });
        if (context.mounted) AppToast.alert(L10n.of(context)!.timeout);
        completer.complete(null);
      }
    }
    return completer.future;
  }
}
