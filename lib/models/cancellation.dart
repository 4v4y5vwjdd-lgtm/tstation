import 'order.dart';
import 'partner.dart';

class Cancellation {
  final int id;
  final Partner cancelUser;
  final Partner opposingUser;

  Cancellation({
    required this.id,
    required this.cancelUser,
    required this.opposingUser,
  });
}
