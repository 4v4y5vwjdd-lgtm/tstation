import 'user_title.dart';

class Applicant {
  final int id;
  final String username;
  final String avatar;
  final String phone;
  final UserTitle title;
  final String lastname;
  final int? applyTimestamp;

  Applicant({
    required this.id,
    required this.username,
    required this.avatar,
    required this.phone,
    required this.title,
    required this.lastname,
    required this.applyTimestamp,
  });

  static Applicant fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> userData = json['user'];
    return Applicant(
      id: userData['id'],
      username: userData['username'],
      avatar: userData['photo_url'],
      phone: userData['phone']['number'],
      title: UserTitle.fromJson(userData['title']),
      lastname: userData['lastname'],
      applyTimestamp: json['timestamp'],
    );
  }
}
