import 'dart:io';

class EditableProductImage  {
  final String? url;   // 旧图
  final File? file;    // 新图
  final String? path;
  final String? thumbUrl;
  final String? thumbPath;
  int sort;
  bool deleted;

  EditableProductImage ({
    this.sort = 0,
    this.url,
    this.path,
    this.file,
    this.deleted = false,
    this.thumbUrl,
    this.thumbPath,
  });

  bool get isNetwork => file == null;
}