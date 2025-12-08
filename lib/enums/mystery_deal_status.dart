enum MysteryDealStatus{

  pending(1, 'Pending'), // 待上线(草稿)
  post(2, 'Post'), // 已上线
  closed(3, 'Closed'); // 已下架
  final int id;
  final String label;
  const MysteryDealStatus(this.id, this.label);

  static  MysteryDealStatus fromId(int id) {
    return MysteryDealStatus.values.firstWhere(
          (status) => status.id == id,
      orElse: () => MysteryDealStatus.pending,
    );
  }

}