import '../services/api.dart';
import 'user_title.dart';
import '../../../utils/toast.dart';

class Partner {
  final int id;
  final String username;
  final String avatar;
  final String? phone;
  final UserTitle title;
  final String lastname;
  final int? applyTimestamp;
  final String dob;
  final String registerDate;
  final String? email;
  final String? description;

  Partner({
    required this.id,
    required this.username,
    required this.lastname,
    required this.title,
    required this.dob,
    required this.registerDate,
    required this.email,
    required this.phone,
    required this.description,
    required this.avatar,
    required this.applyTimestamp,
  });

  static Partner fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> userData = json['user'];
    return Partner(
      id: userData['id'],
      username: userData['username'],
      lastname: userData['lastname'] ?? userData['username'],
      title: UserTitle.fromJson(userData['title']),
      dob: userData['dob'],
      registerDate: userData['created_at'],
      email: userData['email'],
      phone: userData['phone']['number'],
      description: userData['des'],
      avatar: userData['photo_url'],
      applyTimestamp: json['timestamp'],
    );
  }

  static Future<Map<String, dynamic>> fetchPartnerScores({
    required int id,
  }) async {
    var res = await Api().get(
      path: '/api/review/score/$id',
    );
    if (res?.success ?? false) {
      return res!.data!;
    } else {
      AppToast.alert('無法取得記錄');
      return {};
    }
  }
}
