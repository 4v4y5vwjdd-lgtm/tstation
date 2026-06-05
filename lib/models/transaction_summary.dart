class TransactionSummary {
  final double balance;
  final double totalEarned;

  TransactionSummary({
    required this.balance,
    required this.totalEarned,
  });

  factory TransactionSummary.fromJson(
      Map<String, dynamic> json,
      ) {
    return TransactionSummary(
      balance: (json['balance'] ?? 0).toDouble(),
      totalEarned: (json['total_earned'] ?? 0).toDouble(),
    );
  }
}