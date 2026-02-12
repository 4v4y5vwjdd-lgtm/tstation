class WalletInfo{
  final double balance;
  final double withdrawFee;
  final String bankName;
  final String bankTail;

  const WalletInfo({
    required this.balance,
    required this.bankName,
    required this.bankTail,
    required this.withdrawFee
  });

  static WalletInfo formJson(Map<String, dynamic> json){
    return WalletInfo(
        balance: double.parse(json['balance'].toString()),
        bankName: json['bank_name'],
        bankTail: json['bank_tail'],
        withdrawFee: double.parse(json['withdraw_fee']));
  }
}