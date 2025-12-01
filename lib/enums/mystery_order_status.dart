enum MysteryOrderStatus{
  applying(1, 'Applying'), // 申请中
  pending(2, 'Pending'), // 待执行
  executing(3, 'Executing'), // 执行中
  settlement(4, 'Settlement'), // 待结算
  completed(5, 'Completed'), // 已完成
  debatable(6, 'Debatable'), // 有争议
  draft(7, 'Draft'); // 草稿
  final int id;
  final String label;
  const MysteryOrderStatus(this.id, this.label);

  static List<MysteryOrderStatus> postStatuses = [
    MysteryOrderStatus.draft,
    MysteryOrderStatus.applying,
    MysteryOrderStatus.pending,
    MysteryOrderStatus.completed,
    MysteryOrderStatus.debatable
  ];
  static MysteryOrderStatus fromId(int id){
    for (final type in MysteryOrderStatus.values) {
      if (type.id == id) return type;
    }
    // 默认状态
    return MysteryOrderStatus.applying;
  }
}