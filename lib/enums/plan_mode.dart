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