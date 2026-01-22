enum OrderType{
  mystery,
  deal;
  static OrderType fromString(String value){
    return OrderType.values.firstWhere(
        (e)=>e.name == value.toLowerCase(),
      orElse: ()=> OrderType.deal
    );
  }
}