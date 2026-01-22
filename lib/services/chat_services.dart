/*
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
class ChatServices {
  final _firestore = FirebaseFirestore.instance;
  Stream<List<types.Message>> getMessages() => _firestore
      .collection('messages')
      .orderBy('timestamp', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((d) => ).toList());
  Future<void> sendMessage(String text, String senderId) async {
    await _firestore.collection('messages').add({
      'message': text,
      'senderId': senderId,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}*/
