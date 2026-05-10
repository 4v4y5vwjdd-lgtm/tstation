class WalletInfo{
  final double balance;
  final double withdrawFee;


  const WalletInfo({
    required this.balance,
    required this.withdrawFee,

  });

  static WalletInfo formJson(Map<String, dynamic> json){
    return WalletInfo(
        balance: double.parse(json['balance'].toString()),
        withdrawFee: double.parse(json['withdraw_fee']));
  }
}