import 'package:flutter/cupertino.dart';

abstract class DeepLinkHandler {
  bool canHandle(Uri uri);
  Future<void> handle(String path);
}