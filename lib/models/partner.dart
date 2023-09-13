import 'user_title.dart';

class Partner {
  final int id;
  final String username;
  final String avatar;
  final String phone;
  final UserTitle title;
  final String lastname;
  final int? applyTimestamp;
  final String dob;
  final String? email;
  final String? description;

  Partner({
    required this.id,
    required this.username,
    required this.lastname,
    required this.title,
    required this.dob,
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
      lastname: userData['lastname'],
      title: UserTitle.fromJson(userData['title']),
      dob: userData['dob'],
      email: userData['email'],
      phone: userData['phone']['number'],
      description: userData['des'],
      avatar: userData['photo_url'],
      applyTimestamp: json['timestamp'],
    );
  }
}
