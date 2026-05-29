abstract class BizTypeID {
  static const int transDeal = 9;
  static const int transWithdraw = 11;
  static const int transService = 10;
  static const int transMystery = 12;
  static const int transJieB = 13;
  static const int transRefund = 14;
  static const int transServiceRefund = 15;
  static const int transMysteryRefund = 16;
  static const int transReturn = 25; // 提现被拒绝，退回金额


  static bool isMysteryTrans(int id){
    return id == 10 || id == 12 ||  id == 15 || id == 16;
  }
}