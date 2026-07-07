import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../../models/translation.dart';
import '../../../utils/toast.dart';
import '../config/definition.dart';
import '../enums/supported_locale.dart';
import '../enums/verify_status.dart';
import '../l10n/l10n.dart';
import '../screens/authentication/authentication_screen.dart';
import '../screens/search/search_result_screen.dart';
import '../services/api.dart';
import '../styles/color.dart';
import '../utils/action_guard_mixin.dart';
import '../utils/deal_factory.dart';
import '../utils/dialog.dart';
import '../utils/misc.dart';
import '../widgets/navigation.dart';
import '../widgets/screen/view_order_screen.dart';
import 'not_completed.dart';
import 'order_address.dart';
import 'paginated_data.dart';
import 'partner.dart';
import 'payment.dart';
import 'review.dart';
import 'search_query.dart';
import 'tag.dart';
import 'user.dart';

/// A dataclass representing table "deals"/deal JSON response.
@immutable
class Order {
  const Order({
    required this.id,
    required this.dealId,
    required this.title,
    required this.priceHistory,
    required this.price,
    this.address,
    this.approxAddress,
    this.applicantsId,
    this.finalApplicant,
    this.cancelApplicantsId,
    this.details,
    this.statusId,
    this.statusName,
    this.acceptStatusId,
    this.acceptStatusName,
    required this.thumbUrls,
    required this.thumbNames,
    required this.imageNames,
    required this.imageUrls,
    this.evident,
    this.tags,
    this.verify,
    this.views,
    this.payment,
    this.cancelRecord,
    this.cancelId,
    this.cancelUserId,
    this.owner,
    required this.reviews,
    required this.createTime,
    required this.updateTime,
    required this.completeTime,
    required this.confirmedTime,
    required this.remindedTime,
    required this.startTime,
    required this.cancelTime,
    required this.completedRemarks,
    required this.continuous,
    this.categoryId,
    this.warningComment,
    this.speed = 0,
    this.promote,
    this.requiredGender,
    this.minAge,
    this.maxAge,
    this.applicantRequirement,
  });

  final int id;
  final String dealId;
  final String title;
  final num price;
  final List<Map<String, num>> priceHistory;
  final OrderAddress? address;
  final String? approxAddress;
  final List<Map<String, num>>? applicantsId;
  final List<Map<String, num>>? cancelApplicantsId;
  final String? details;
  final int? statusId;
  final String? statusName;
  final int? acceptStatusId;
  final String? acceptStatusName;
  final List<String>? thumbNames;
  final List<Uri?> thumbUrls;
  final DateTime? remindedTime;
  final List<String>? imageNames;
  final List<Uri?> imageUrls;
  final Uri? evident;
  final VerifyStatus? verify;
  final int? views;
  final Payment? payment;
  final List<Map<String, dynamic>>? cancelRecord;
  final int? cancelId;
  final int? cancelUserId;
  final Partner? finalApplicant;
  final Partner? owner;
  final List<Tag>? tags;
  final List<Review> reviews;
  final DateTime createTime;
  final DateTime updateTime;
  final DateTime? completeTime;
  final DateTime? confirmedTime;
  final DateTime? startTime;
  final DateTime? cancelTime;
  final String? completedRemarks;
  final int? categoryId;
  final String? warningComment;
  final int speed;
  final int? promote;
  final bool continuous; // 持续性任务
  final int? requiredGender;
  final int? minAge;
  final int? maxAge;
  final String? applicantRequirement;

  bool get isInstantCash => speed == 1;

  static Order fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      dealId: json['deal_id'],
      title: json['title'],
      price: json['price'],
      priceHistory: (json['price_history'] as List).map((e) => Map<String, num>.from(e)).toList(),
      address: json['address'] == null ? null : OrderAddress.fromJson(json['address']),
      approxAddress: json['address'] == null || json['address']['approx_address'] == null
          ? null
          : Translation.fromFieldName('approx_address', json['address']).get(AppLocalization.currentLocale!),
      applicantsId: json['deal_applicants'] == null || json['deal_applicants'] == []
          ? null
          : (json['deal_applicants'] as List).map((e) => Map<String, num>.from(e)).toList(),
      cancelApplicantsId:
      json['cancel_applications'] == null ? null : (json['cancel_applications'] as List).map((e) => Map<String, num>.from(e)).toList(),
      statusId: json['deal_status_id'] ?? (json['status'] == null ? null : json['status']['id']),
      statusName:
      json['status'] == null ? null : Translation.fromFieldName('name', json['status']).get(AppLocalization.currentLocale ?? SupportedLocale.en),
      acceptStatusId: json['accept_status_id'] ?? (json['accept_status'] == null ? null : json['accept_status']['id']),
      acceptStatusName: json['accept_status'] == null
          ? null
          : Translation.fromFieldName('name', json['accept_status']).get(AppLocalization.currentLocale ?? SupportedLocale.en),
      details: json['details'],
      thumbUrls: (json['thumb'] == null || (json['thumb'] as List).isEmpty
          ? []
          : (json['thumb'] as List).map((img) => Uri.parse(img['url'].toString())).toList()),
      thumbNames:
      json['thumb'] == null || (json['thumb'] as List).isEmpty ? [] : (json['thumb'] as List).map((img) => img['name'].toString()).toList(),
      imageUrls: json['images'] == null || (json['images'] as List).isEmpty
          ? []
          : (json['images'] as List)
          .where((img) => !img['name'].toString().toLowerCase().startsWith('evident'))
          .map((img) => Uri.parse(img['url'].toString()))
          .toList(),
      imageNames: json['images'] == null || (json['images'] as List).isEmpty
          ? []
          : (json['images'] as List).map((img) => img['name'].toString()).where((name) => !name.toLowerCase().startsWith('evident')).toList(),
      evident: json['images'] != null && (json['images'] as List).isNotEmpty
          ? (json['images'] as List)
          .map((img) => {
        'name': img['name'].toString(),
        'url': img['url'].toString(),
      })
          .where((img) => img['name'].toString().toLowerCase().startsWith('evident'))
          .map((img) => Uri.tryParse(img['url'] ?? '::Not valid URI::'))
          .firstOrNull
          : null,
      tags: json['tags'] == null || (jsonDecode(json['tags']) as List).isEmpty  || json['tags'] == '[]'
          ? []
          : (jsonDecode(json['tags']) as List).map<Tag>((e) => Tag(text: e)).toList(),
      verify: VerifyStatus.fromFieldName(json['verify']),
      views: json['views'],
      payment: json['payment'] == null ? null : Payment.fromJson(json['payment']),
      cancelRecord: json['cancel_record'] == null ? null : List<Map<String, dynamic>>.from(jsonDecode(json['cancel_record'])),
      cancelId: json['cancel_id'],
      cancelUserId: json['cancel_user_id'],
      owner: json['owner'] == null ? null : Partner.fromJson(json['owner']),
      finalApplicant: json['final_applicant'] == null ? null : Partner.fromJson(json['final_applicant']),
      reviews: json['reviews'] != null && (json['reviews'] as List).isNotEmpty
          ? [for (var review in json['reviews'] as List) Review.fromJson(review)]
          : [],
      createTime: toUtc(json['created_at']),
      updateTime: toUtc(json['updated_at']),
      completeTime: json['completed_at'] != null ? toUtc(json['completed_at']) : null,
      confirmedTime: json['confirmed_at'] != null ? toUtc(json['confirmed_at']) : null,
      startTime: json['started_at'] != null ? toUtc(json['started_at']) : null,
      cancelTime: json['cancelled_at'] != null ? toUtc(json['cancelled_at']) : null,
      remindedTime: json['reminded_at'] != null ? toUtc(json['reminded_at']) : null,
      completedRemarks: json['completed_remarks'],
      categoryId: json['category_id'] == null ? null : (json['category_id'] as num).toInt(),
      warningComment: json['warning_comment'],
      speed: json['speed'] == null
          ? (json['is_instant_cash'] == true || json['is_instant_cash'] == 1 ? 1 : 0)
          : (json['speed'] as num).toInt(),
      promote: json['promote'] == null ? null : (json['promote'] as num).toInt(),
      continuous: json['continuous'] == true || json['continuous'] == 1,
      requiredGender: json['required_gender'] == null
          ? null
          : (json['required_gender'] as num).toInt(),
      minAge: json['min_age'] == null ? null : (json['min_age'] as num).toInt(),
      maxAge: json['max_age'] == null ? null : (json['max_age'] as num).toInt(),
      applicantRequirement: json['applicant_requirement'] as String?,
    );

  }

  /// Deal actions

  static Future<dynamic> getDealById({
    required BuildContext context,
    required dynamic ids,
    bool cancelled = false,
    bool disabledCountry = false,
    int? page,
  }) async {
    try {
      Map<String, String> query;
      if (ids.runtimeType == int) {
        query = {
          'id': ids.toString(),
        };
      } else {
        query = {
          for (var id in ids) 'id[${ids.indexOf(id)}]': id.toString(),
          'page': page.toString(),
        };
      }
      query['cancelled'] = (cancelled ? 1 : 0).toString();
      if (!disabledCountry && AppLocalization.currentCountryCode != null) {
        query['country_code'] = AppLocalization.currentCountryCode!;
      }
      var res = await Api().get(
        path: '/api/order/by-id',
        queries: query,
      );
      if (res?.success ?? false) {
        return ids.runtimeType == int
            ? Order.fromJson(res!.data!['deals']['data'][0])
            : PaginatedData.fromDealResponse(
          res!.data!['deals'],
          [for (var order in res.data!['deals']['data']) Order.fromJson(order)],
        );
      } else {
        AppToast.alert(res?.message ?? '');
      }
    } catch (e) {
      getIt.get<Logger>().e(e);
      if (context.mounted) AppToast.alert(L10n.of(context)!.unknownError);
      return null;
    }
    return null;
  }

  static Future<Order?> getDealByDealId({
    required BuildContext context,
    required String? dealId,
  }) async {
    try {
      if(dealId == null) {
        return null;
      }
      Map<String, String> query;
      query = {
        'deal_id': dealId,
      };

      var res = await Api().get(
        path: '/api/order/by-dealId',
        queries: query,
      );
      if (res?.success ?? false) {
        return Order.fromJson(res!.data!['deal']);
      } else {
        AppToast.alert(res?.message ?? '');
      }
    } catch (e) {
      if (context.mounted) AppToast.alert(L10n.of(context)!.unknownError);
      return null;
    }
    return null;
  }

  static Future<PaginatedData<List<Order>>?> search({Map<String, String?>? query}) async {
    var res = await Api().get(
      path: '/api/order',
      queries: query,
    );

    if (res == null) return null;
    return PaginatedData.fromDealResponse(
      res.data!['deals'],
      [for (var order in res.data!['deals']['data']) Order.fromJson(order)],
    );
  }

  /// 全部：接任务 + 买时间 + 玩盲盒（后端合并排序分页）
  static Future<PaginatedData<List<dynamic>>?> searchAll({
    Map<String, String?>? query,
  }) async {
    final res = await Api().get(
      path: '/api/search/all',
      queries: query,
    );
    if (res == null) return null;
    final dealsPayload = res.data!['deals'];
    return PaginatedData.fromDealResponse(
      dealsPayload,
      [
        for (final item in dealsPayload['data'] as List)
          DealFactory.fromJson(Map<String, dynamic>.from(item as Map)),
      ],
    );
  }

  /// 为地图一次拉取当前筛选下所有带地址的订单（后端 for_map=1，单次最多 500 条）
  static Future<List<Order>> searchForMap({Map<String, String?>? query}) async {
    final q = Map<String, String?>.from(query ?? {});
    q['for_map'] = '1';
    q['page_size'] = '500';
    q.remove('page');
    var res = await Api().get(path: '/api/order', queries: q);
    if (res == null) return [];
    final list = res.data!['deals']?['data'] as List<dynamic>?;
    if (list == null) return [];
    final orders = [for (var o in list) Order.fromJson(o as Map<String, dynamic>)];
    return orders
        .where((o) =>
    o.address?.latitude != null && o.address?.longitude != null)
        .toList();
  }

  static Future<Order?> viewDeal({
    required BuildContext context,
    required Order order,
    SearchQuery? query,
  }) async {
    var res = await Api().get(
      path: '/api/order/view/${order.id}',
    );
    if (!(res?.success ?? false)) {
      /// Deal not found will be handled before entering this function.
      if (context.mounted) {
        genericDialog(
          context: context,
          title: L10n.of(context)!.cannotApply,
          msg: L10n.of(context)!.dealInactive,
          onDismissed: () {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => DealAppLayout(
                  lastIndex: Global.lastIndex,
                  index: 0,
                  sortingOptions: query?.sortingOptions,
                ),
              ),
                  (route) => false,
            );
            if (query != null) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => SearchResultScreen(
                    query: query,
                  ),
                ),
              );
            }
          },
        );
      }
      return null;
    } else {
      return Order.fromJson(res!.data!['deal']);
    }
  }

  static Future<void> publishDeal(
      BuildContext context, {
        required int id,
        required bool fromCreate,
        bool edit = false,
      }) async {
    var res = await Api().get(
      path: '/api/order/toggle-publish/$id',
      queries: {
        'publish': '1',
        'edit': edit ? '1' : '0',
        'country_code': AppLocalization.currentCountryCode,
      },
    );
    if (!(res?.success ?? false)) {
      // AppToast.alert(res?.message ?? '');
    } else {
      await GetIt.instance.get<User>().touchQualifiedWindowStartIfNeeded();
      if (fromCreate) {
        AppToast.success(res?.message ?? '');
      } else {
        if (context.mounted) {
          AppToast.success(L10n.of(context)!.published);
        }
      }
    }
  }

  static Future<bool> unpublishDeal(
      BuildContext context, {
        required int id,
        required bool fromCreate,
        bool edit = false,
      }) async {
    var res = await Api().get(
      path: '/api/order/toggle-publish/$id',
      queries: {
        'publish': '0',
        'edit': edit ? '1' : '0',
        'country_code': AppLocalization.currentCountryCode,
      },
    );
    if (!(res?.success ?? false)) {
      return false;
    } else {
      if (fromCreate) {
        AppToast.success(res?.message ?? '');
      } else {
        if (context.mounted) {
          AppToast.success(L10n.of(context)!.unpublished);
        }
      }
      return true;
    }
  }

  static Future<void> delete({
    required int id,
  }) async {
    var res = await Api().delete(
      path: '/api/order/delete/$id',
    );
    if (res?.success ?? false) {
      AppToast.success(res?.message ?? '');
    } else {
      AppToast.alert(res?.message ?? '');
    }
  }

  static Future<void> priceUpdate({
    required int id,
    required double price,
  }) async {
    var res = await Api().post(
      path: '/api/order/price-update',
      payload: {
        'id': id,
        'price': price,
      },
    );
    if (res?.success ?? false) {
      AppToast.success(res?.message ?? '');
    } else {
      AppToast.alert(res?.message ?? '');
    }
  }

  static Future<bool> applyDeal({
    required BuildContext context,
    required int id,
    SearchQuery? query,
  }) async {
    await Order.getDealById(
      context: context,
      ids: id,
    ).then((deal) async {
      if (Global.dealUpdateTime != null && (deal.updateTime as DateTime).isAfter(Global.dealUpdateTime!)) {
        genericDialog(
          context: context,
          title: L10n.of(context)!.newVersionDeal,
          msg: L10n.of(context)!.dealerEdited,
          buttonText: L10n.of(context)!.refresh,
          onDismissed: () {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => DealAppLayout(
                  lastIndex: Global.lastIndex,
                  index: 0,
                  sortingOptions: query?.sortingOptions,
                ),
              ),
                  (route) => false,
            );
            if (query != null) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => SearchResultScreen(
                    query: query,
                  ),
                ),
              );
            }
            context.loaderOverlay.show();
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => ViewOrderScreen(
                  order: deal,
                  floatingButtonColor: AppColor.primary,
                  reportable: true,
                  floatingButtonText: Text(
                    L10n.of(context)!.apply,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                  floatingButtonAction: () async {
                    await runGuardedApply(context, () async {
                      applyConfirmationDialog(
                        context: context,
                        order: deal,
                      );
                    });
                  },
                ),
              ),
            );
          },
        );
        return false;
      } else {
        await GetIt.instance.get<User>().touchQualifiedWindowStartIfNeeded();
        var res = await Api().get(
          path: '/api/order/do/apply/$id',
        );
        if (res?.success ?? false) {
          AppToast.success(res?.message ?? '');
          return true;
        } else {
          if (context.mounted) Navigator.of(context).pop();
          if (context.mounted) {
            genericDialog(
              context: context,
              title: L10n.of(context)!.cannotApply,
              msg: L10n.of(context)!.dealInactive,
              buttonText: L10n.of(context)!.back,
              onDismissed: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => const DealAppLayout(index: 0),
                  ),
                      (route) => false,
                );
              },
            );
          }
          return false;
        }
      }
    });
    return true;
  }

  static Future<void> closeDeal({
    required int id,
    required String password,
  }) async {
    var res = await Api().post(
      path: '/api/order/close',
      payload: {
        'id': id,
        'password': password,
      },
    );
    if (res?.success ?? false) {
      AppToast.success(res?.message ?? '');
    } else {
      throw Exception(res?.message);
    }
  }

  static Future<PaginatedData<List<Partner>>?> fetchApplicantsData({
    required int id,
    int page = 1,
  }) async {
    var res = await Api().get(
      path: '/api/order/applicants/$id',
      queries: {
        'page': page.toString(),
        'country_code': AppLocalization.currentCountryCode,
      },
    );
    if (res?.success ?? false) {
      return PaginatedData.fromDealResponse(
        res!.data!,
        [for (var partner in res.data!['data']) Partner.fromJson(partner)],
      );
    } else {
      AppToast.alert(res?.message ?? '');
    }
    return null;
  }

  static Future<bool> acceptDeal({
    required int dealId,
    required int applicantId,
    required int paymentMethod,
  }) async {
    var res = await Api().post(
      path: '/api/order/accept',
      payload: {
        'deal_id': dealId,
        'applicant_id': applicantId,
        'payment_method': paymentMethod,
      },
    );
    if (res?.success ?? false) {
      AppToast.success(res?.message ?? '');
      return true;
    } else {
      AppToast.alert(res?.message ?? '');
      return false;
    }
  }

  static Future<Review?> getReview({
    required int recipientId,
    required int dealId,
    String type = 'deal'
  }) async {
    var res = await Api().get(
        path: '/api/user/reviews/$recipientId/$dealId',
        queries: {'type':type}
    );
    if (res?.success ?? false) {
      Map<String, dynamic>? review = res?.data!['review'];
      if (review == null) {
        return null;
      } else {
        return Review.fromJson(res?.data!['review']);
      }
    } else {
      AppToast.alert(res?.message ?? '');
    }
    return null;
  }

  static Future<Order?> finishDeal({
    required int id,
    required String password,
  }) async {
    var res = await Api().post(path: '/api/order/finish', payload: {
      'id': id,
      'password': password,
    });
    if (res?.success ?? false) {
      AppToast.success(res?.message ?? '');
      return Order.fromJson(res!.data!['deal']);
    } else {
      throw Exception(res?.message ?? '');
    }
  }

  static Future<void> cancelDeal({
    required int id,
    String? comment,
    required String reasonId,
  }) async {
    var res = await Api().post(path: '/api/order/cancel', payload: {
      'id': id,
      'comment': comment,
      'reason': reasonId,
    });
    if (res?.success ?? false) {
      AppToast.success(res?.message ?? '');
    } else {
      AppToast.alert(res?.message ?? '');
    }
  }

  static Future<NotCompleted?> notCompletedDeal({
    required int id,
    String? comment,
    required List<int> reasonIds,
  }) async {
    var res = await Api().post(path: '/api/order/not-completed', payload: {
      'id': id,
      'comment': comment,
      'reason_id': jsonEncode(reasonIds),
    });
    if (res?.success ?? false) {
      AppToast.success(res?.message ?? '');
      return NotCompleted.fromJson(res!.data!);
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }

  static Future<bool> reportDeal({
    required int id,
    int? userId,
    String? comment,
    required List<int> reasons,
    List<String>? images,
  }) async {
    try {
      var res = await Api().post(path: '/api/report/order', payload: {
        'id': id,
        'reporter_id': userId,
        'comment': comment,
        'reasons': reasons,
        'images': images,
      });
      if (res?.success ?? false) {
        AppToast.success(res?.message ?? '');
        return true;
      } else {
        AppToast.alert(res?.message ?? '');
        return false;
      }
    } on TimeoutException catch (_) {
      AppToast.alert('Timeout');
      return false;
    }
  }

  static Future<void> doerFinishDeal({
    required int id,
    String? image,
    String? remarks,
  }) async {
    var res = await Api().post(
      path: '/api/order/doer-finish',
      payload: {
        'id': id,
        'image': image,
        'remarks': remarks,
      },
    );
    if (res?.success ?? false) {
      AppToast.success(res?.message ?? '');
    } else {
      AppToast.alert(res?.message ?? '');
    }
  }

  static Future<void> cancelApplication({
    required int id,
  }) async {
    var res = await Api().get(
      path: '/api/order/do/cancel-application/$id',
    );
    if (res?.success ?? false) {
      AppToast.success(res?.message ?? '');
    }
  }

  static Future<List<dynamic>> getCancellationReason({
    required int id,
  }) async {
    var res = await Api().get(
      path: '/api/reply/reason/cancel/$id',
    );
    if (res?.success ?? false) {
      return res?.data!['reason'];
    } else {
      AppToast.alert(res?.message ?? '');
      return [];
    }
  }
  static Future<List<dynamic>> getMysteryCancellationReason({
    required int id,
  }) async {
    var res = await Api().get(
      path: '/api/reply/reason/cancel/mystery/$id',
    );
    if (res?.success ?? false) {
      return res?.data!['reason'];
    } else {
      AppToast.alert(res?.message ?? '');
      return [];
    }
  }

  static Future<List<dynamic>> getNotCompletedReason() async {
    var res = await Api().get(
      path: '/api/reply/reason/not-completed',
    );
    if (res?.success ?? false) {
      return res?.data!['reason'];
    } else {
      AppToast.alert(res?.message ?? '');
      return [];
    }
  }

  static Future<List<dynamic>> getReportReason() async {
    var res = await Api().get(
      path: '/api/report/reason/order',
    );
    if (res?.success ?? false) {
      return res?.data!['reason'];
    } else {
      AppToast.alert(res?.message ?? '');
      return [];
    }
  }

  static Future<NotCompleted?> fetchNotCompleted({
    required int id,
  }) async {
    var res = await Api().get(
      path: '/api/order/not-completed/$id',
    );
    if (res?.success ?? false) {
      return NotCompleted.fromJson(res!.data!);
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> getDeclinedDetails({
    required int id,
  }) async {
    var res = await Api().get(
      path: '/api/order/declined/$id',
    );
    if (res?.success ?? false) {
      return res?.data!['declined'];
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> replyToCancelled({
    required int id,
    required int agree,
    String? response,
  }) async {
    var res = await Api().post(
      path: '/api/reply',
      payload: {
        'id': id,
        'agree': agree,
        'response': response,
      },
    );
    if (res?.success ?? false) {
      AppToast.success(res?.message ?? '');
    } else {
      AppToast.alert(res?.message ?? '');
    }
    return null;
  }

  static Future<NotCompleted?> replyToNotCompleted({
    required int id,
    required int accept,
    String? response,
    String? password,
    List<String>? responseImagesBase64,
  }) async {
    final payload = <String, dynamic>{
      'id': id.toString(),
      'agree': accept.toString(),
    };
    if (response != null) {
      payload['response'] = response;
    }
    if (password != null) {
      payload['password'] = password;
    }
    if (responseImagesBase64 != null && responseImagesBase64.isNotEmpty) {
      payload['response_images'] = responseImagesBase64;
    }
    var res = await Api().post(
      path: '/api/reply/not-completed',
      payload: payload,
    );
    if (res?.success ?? false) {
      AppToast.success(res?.message ?? '');
      return NotCompleted.fromJson(res!.data!);
    } else {
      throw Exception(res?.message);
    }
  }

  static Future<String> finishDealreminder({
    required int id,
  }) async {
    var res = await Api().get(
      path: '/api/order/do/reminder/$id',
    );
    return res?.message ?? '';
  }

  static Future<bool> reviewed(int dealId, String type) async{
    final res = await  Api().get(path: 'api/review/reviewed/$dealId', queries: {'type': type});
    // getIt.get<Logger>().d(res);
    if(res?.success ?? false){
      return res!.data!['review'];
    }
    return false;
  }

  static Future<Order?> autoCheckFinished(int dealId)async{
    final res = await Api().post(path: 'api/order/check/finished', payload: {'id': dealId});
    if(res?.success ?? false){
      return Order.fromJson(res!.data!['deal']);
    }else{
      getIt.get<Logger>().d(res?.message);
    }
    return null;
  }

  static Future<PaginatedData<List<Order>>?> allPublished(int page) async {
    final queries = {
      'random_seed': Global.globalDealSeed.toString(),
      'page': page.toString(),
      'country_code': AppLocalization.currentCountryCode,
    };
    final start = DateTime.now().millisecondsSinceEpoch;
    var res = await Api().get(
        path: '/api/order/all',
        queries: queries
    );
    GetIt.instance.get<Logger>().d('all published deals took ${DateTime.now().millisecondsSinceEpoch - start} ms');
    if (res == null) return null;
    return PaginatedData.fromDealResponse(
      res.data!['deals'],
      [for (var order in res.data!['deals']['data']) Order.fromJson(order)],
    );
  }
  static Future<Order?> continuePublished(int dealId, bool continuous)async{
    final res = await Api().post(path: 'api/order/continue/published', payload: {'id': dealId, 'continuous': continuous});
    if(res?.success ?? false){
      return Order.fromJson(res!.data!['deal']);
    }else{
      getIt.get<Logger>().d(res?.message);
    }
    return null;
  }

  @override
  String toString() {
    return '$runtimeType (id: $id, title: $title, price: $priceHistory, '
        'thumbUrl: ${thumbUrls.toString()},  imageUrls: ${imageUrls.toString()}, '
        'details: $details, createTime: $createTime';
  }
}
