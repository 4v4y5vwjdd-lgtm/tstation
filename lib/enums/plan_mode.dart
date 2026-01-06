import 'dart:math';

import 'package:flutter/cupertino.dart';

import '../l10n/l10n.dart';

enum PlanMode{
  Normal(0, '普通计划'),
  Vip(1, '尊享计划');
  final int id;
  final String label;
  const PlanMode(this.id, this.label);
  static PlanMode fromId(int id){
    for (final type in PlanMode.values) {
      if (type.id == id) return type;
    }
    throw Exception('Not This ID');
  }

  static String getPrice(PlanMode mode){
    switch(mode){
      case PlanMode.Normal:
        return '10';
      case PlanMode.Vip:
        return '100';
    }
  }
}
extension PlanModeLocalized on PlanMode {
  String getLocalizedLabel(BuildContext context) {
    switch (this) {
      case PlanMode.Normal:
        return L10n.of(context)!.normalPlan;
      case PlanMode.Vip:
        return L10n.of(context)!.vipPlan;
    }
  }
}

