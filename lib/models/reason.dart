import 'translation.dart';

class Reason{
  final int id;
  final Translation text;
  
  const Reason({required this.id, required this.text});
  
  factory Reason.fromJson(Map<String, dynamic> json){
    return Reason(
      id: json['id'],
      text: Translation.fromFieldName('name', json)
    );
  }
}