import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_exif_rotation/flutter_exif_rotation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:keyboard_detection/keyboard_detection.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../l10n/l10n.dart';
import '../../../../utils/fileio.dart';

import '../../../../utils/misc.dart';
import '../../../../utils/toast.dart';
import 'photo_selection_display.dart';
import 'package:path/path.dart' as path;

class PhotoFormField extends StatefulWidget {
  const PhotoFormField({
    super.key,
    this.boxWidth,
    this.boxHeight,
    this.initialValues,
    this.onChanged,
    this.capacity = 3,
    this.validator,
    this.onSaved,
    this.onLoaded,
    this.thumbnails,
    this.keyboardController,
  });

  final double? boxWidth;
  final double? boxHeight;
  final Map<String, dynamic>? initialValues;
  final List<Uri?>? thumbnails;
  final void Function(List<File>? images)? onChanged;
  final int capacity;
  final String? Function(List<File>? images)? validator;
  final void Function(List<File>? images)? onSaved;
  final void Function(bool isLoading)? onLoaded;
  final KeyboardDetectionController? keyboardController;

  @override
  State<PhotoFormField> createState() => _PhotoFormFieldState();
}

class _PhotoFormFieldState extends State<PhotoFormField> {
  final _picker = ImagePicker();
  final List<File> _selectedImages = [];
  bool isLoading = true;

  void _openPicker(FormFieldState<List<File>> state) async {
    final List<XFile>? pickedFiles;
    if(widget.capacity - _selectedImages.length == 1){
      final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
      pickedFiles = file != null ? [file] : null;
    }else{
      pickedFiles = await _picker.pickMultiImage(
        limit: widget.capacity - _selectedImages.length,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 90,
      );
    }

    if (pickedFiles == null || pickedFiles.isEmpty) {
      // 用户取消了选择
      return;
    }
    if (_selectedImages.length + pickedFiles.length > widget.capacity) {
      // 处理超过最大容量的情况
      // 可以选择提示用户或只添加允许数量的图片
      int remainingCapacity = widget.capacity - _selectedImages.length;
      pickedFiles.take(remainingCapacity).forEach((pickedFile) async {
        await _processAndAddImage(pickedFile);
      });
    } else {
      for (final XFile pickedFile in pickedFiles) {
        await _processAndAddImage(pickedFile);
      }
    }
    setState(() {
      widget.onChanged?.call(_selectedImages);
      state.didChange(_selectedImages);
    });
  }

  Future<void> _processAndAddImage(XFile pickedFile) async {
    Directory tempDir = await getTemporaryDirectory();
    String filename = DateTime.timestamp().toString();
    String extension = path.extension(pickedFile.path).substring(1);
    File imageCopied = File('${tempDir.absolute.path}/$filename.$extension');
    imageCopied.writeAsBytesSync(File(pickedFile.path).readAsBytesSync());
    File finalImg =
        await FlutterExifRotation.rotateAndSaveImage(path: imageCopied.path);
    _selectedImages.add(finalImg);
  }

  List<Uri?>? thumbnails;

  @override
  void initState() {
    thumbnails = widget.thumbnails ?? [];
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        if (widget.initialValues != null) {
          for (int i = 0; i < widget.initialValues!['imageUrls'].length; i++) {
            _selectedImages.add(
              await networkImageToTempFile(
                widget.initialValues!['imageUrls'][i].toString(),
                widget.initialValues!['imageNames'][i],
              ),
            );
          }
          widget.onChanged?.call(null);
        }
      } on SocketException catch (_) {
        if (mounted) {
          AppToast.alert(L10n.of(context)!.noConnection);
        }
      }
      setState(() {
        isLoading = false;
        widget.onLoaded?.call(false);
      });
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FormField(
      validator: widget.validator,
      onSaved: widget.onSaved,
      builder: (FormFieldState<List<File>> state) {
        return SizedBox(
          height: widget.boxHeight,
          child: !isLoading
              ? ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (var image in _selectedImages)
                      Padding(
                        padding: const EdgeInsets.all(2.0),
                        child: PhotoSelectionDisplay(
                          width: widget.boxWidth,
                          height: widget.boxHeight,
                          image: image,
                          thumbnail: _selectedImages.indexOf(image) >= thumbnails!.length
                              ? null
                              : thumbnails?[_selectedImages.indexOf(image)],
                          onRemoved: (image) => setState(() {
                            int index = _selectedImages.indexOf(image);
                            _selectedImages.remove(image);
                            if (thumbnails?.isNotEmpty ?? false) {
                              thumbnails?.removeAt(index);
                            }

                            widget.onChanged?.call(_selectedImages);
                            state.didChange(_selectedImages);
                          }),
                        ),
                      ),
                    if (_selectedImages.length < widget.capacity)
                      Padding(
                        padding: const EdgeInsets.all(2.0),
                        child: Container(
                          width: widget.boxWidth,
                          height: widget.boxHeight,
                          decoration: BoxDecoration(
                            shape: BoxShape.rectangle,
                            border: Border.all(
                              color: Colors.grey,
                              width: 1.0,
                            ),
                            borderRadius: const BorderRadius.all(Radius.circular(8.0)),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () async {
                              // Fix IOS keyboard not closed when opened picker
                              if (widget.keyboardController?.state != KeyboardState.hidden) {
                                closeKeyboard();
                                await Future.delayed(const Duration(milliseconds: 200), () {
                                  _openPicker(state);
                                });
                              } else {
                                _openPicker(state);
                              }
                            },
                          ),
                        ),
                      )
                  ],
                )
              : const Center(
                  child: CircularProgressIndicator(),
                ),
        );
      },
    );
  }
}
