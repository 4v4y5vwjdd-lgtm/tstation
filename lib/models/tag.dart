import '../services/api.dart';

class Tag {
  final String text;

  Tag({required this.text});
  static Tag fromJson(Map<String, dynamic> json) {
    return Tag(text: json['tag']);
  }

  static Future<List<Tag>> fetchDefault() async {
    var res = await Api().get(path: '/api/tag');
    return (res?.data!['tags'] as List).map((e) => Tag.fromJson(e)).toList();
  }

  static Future<List<Tag>> search(String tag) async {
    var res = await Api().get(
      path: '/api/tag/search',
      queries: {
        'tag': tag,
      },
    );
    return (res?.data!['tags'] as List).map((e) => Tag.fromJson(e)).toList();
  }
}
