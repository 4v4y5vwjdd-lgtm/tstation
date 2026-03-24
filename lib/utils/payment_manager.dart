import 'dart:async';

class PaymentManager{
  PaymentManager._();
  static final PaymentManager instance = PaymentManager._();

  final StreamController<Map<String, dynamic>> _controller =
  StreamController.broadcast();

  Stream<Map<String, dynamic>> get stream => _controller.stream;

  void notify(Map<String, dynamic> data) {
    _controller.add(data);
  }
}