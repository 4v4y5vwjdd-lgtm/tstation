import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_exif_rotation/flutter_exif_rotation.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:keyboard_detection/keyboard_detection.dart';
import 'package:logger/logger.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../l10n/l10n.dart';
import '../../../../styles/color.dart';
import '../../../../utils/fileio.dart';

import '../../../../utils/misc.dart';
import '../../../../utils/toast.dart';
import 'photo_selection_display.dart';
import 'package:path/path.dart' as path;
class PhotoItem {
  final File image;       // 本地临时文件
  final Uri? thumbnail;   // 网络缩略图 URL（新上传的图为 null）

  PhotoItem({
    required this.image,
    this.thumbnail,
  });
}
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
    this.autoValidateMode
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
  final AutovalidateMode? autoValidateMode;

  @override
  State<PhotoFormField> createState() => _PhotoFormFieldState();
}

class _PhotoFormFieldState extends State<PhotoFormField> {
  final _picker = ImagePicker();


  final List<PhotoItem> _photoItems = [];
  bool isLoading = true;


  final GlobalKey<FormFieldState<List<File>>> _formFieldKey = GlobalKey<FormFieldState<List<File>>>();
  void _syncToFormField() {
    final files = _photoItems.map((item) => item.image).toList();
    _formFieldKey.currentState?.didChange(files);
    widget.onChanged?.call(files);
  }

  @override
  void initState() {
    thumbnails = widget.thumbnails ?? [];
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        if (widget.initialValues != null) {
          final List<PhotoItem> tempDownloaded = [];
          final imageUrls = widget.initialValues!['imageUrls'] ?? [];
          final imageNames = widget.initialValues!['imageNames'] ?? [];
          final widgetThumbs = widget.thumbnails ?? [];

          for (int i = 0; i < imageUrls.length; i++) {
            final file = await networkImageToTempFile(
              imageUrls[i].toString(),
              imageNames[i],
            );

            Uri? thumbUri = i < widgetThumbs.length ? widgetThumbs[i] : null;
            tempDownloaded.add(PhotoItem(image: file, thumbnail: thumbUri));
          }

          if (mounted) {
            setState(() {
              _photoItems.addAll(tempDownloaded);
            });
            _syncToFormField();
          }
        }
      } on SocketException catch (_) {
        if (mounted) {
          AppToast.alert(L10n.of(context)!.noConnection);
        }
      }

      if (mounted) {
        setState(() {
          isLoading = false;
          widget.onLoaded?.call(false);
        });
      }
    });
    super.initState();
  }

  /// 统一处理图片：大小检查、保存到临时目录
  Future<void> _handleImage(XFile pickedFile) async {
    try {
      final int fileSize = await pickedFile.length();
      const int maxSizeBytes = 5 * 1024 * 1024;

      if (fileSize > maxSizeBytes) {
        if (mounted) {
          AppToast.alert(L10n.of(context)!.fileTooLarge(5));
        }
        return;
      }

      File image = await FlutterExifRotation.rotateAndSaveImage(path: pickedFile.path);
      Directory tempDir = await getTemporaryDirectory();
      String filename = '${DateTime.now().millisecondsSinceEpoch}_${path.basename(pickedFile.path)}';
      final outputPath = '${tempDir.path}/$filename';
      final finalImg = File(outputPath);
      await finalImg.writeAsBytes(await image.readAsBytes());

      await image.delete();

      if (mounted) {
        setState(() {
          _photoItems.add(PhotoItem(image: finalImg, thumbnail: null));
          _syncToFormField();
        });
      }
    } catch (e) {
      GetIt.instance.get<Logger>().e('图片处理失败: $e');
    }
  }

  List<Uri?>? thumbnails;

  @override
  Widget build(BuildContext context) {
    return FormField<List<File>>(
      key: _formFieldKey,
      initialValue: const [],
      autovalidateMode: widget.autoValidateMode,
      validator: widget.validator,
      onSaved: widget.onSaved,
      builder: (FormFieldState<List<File>> state) {
        return InputDecorator(
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.transparent),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: AppColor.secondary),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.red),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.red),
            ),
            errorText: state.errorText,
            contentPadding: const EdgeInsets.only(top: 8),
          ),

          child: SizedBox(
            height: widget.boxHeight,
            child: !isLoading
                ? ReorderableListView.builder(
              scrollDirection: Axis.horizontal,
              shrinkWrap: false,
              itemCount: _photoItems.length,
              itemBuilder: (context, index) {
                final item = _photoItems[index];
                final itemKey = ValueKey('reorder_${item.image.path}_$index');

                return Padding(
                  key: itemKey,
                  padding: const EdgeInsets.all(2.0),
                  child: _SelectablePhotoWrapper(
                    key: ValueKey('wrapper_${item.image.path}_$index'),
                    onRemoved: () => setState(() {
                      _photoItems.removeAt(index);
                      _syncToFormField();
                    }),
                    child: PhotoSelectionDisplay(
                      key: ValueKey('display_${item.image.path}_$index'),
                      width: widget.boxWidth,
                      height: widget.boxHeight,
                      image: item.image,
                      thumbnail: item.thumbnail,
                      onRemoved: (_) {},
                      deletable: false,
                    ),
                  ),
                );
              },
              onReorder: (int oldIndex, int newIndex) {
                setState(() {
                  if (newIndex > oldIndex) {
                    newIndex -= 1;
                  }
                  final PhotoItem movedItem = _photoItems.removeAt(oldIndex);
                  _photoItems.insert(newIndex, movedItem);

                  _syncToFormField();
                });
              },
              footer: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_photoItems.length < widget.capacity)
                    Padding(
                      key: const ValueKey('add_button_key'),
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
                            if (widget.keyboardController?.state != KeyboardState.hidden) {
                              closeKeyboard();
                              await Future.delayed(const Duration(milliseconds: 200), () {
                                _openPicker();
                              });
                            } else {
                              _openPicker();
                            }
                          },
                        ),
                      ),
                    ),
                ],
              ),
            )
                : const Center(
              child: CircularProgressIndicator(),
            ),
          ),
        );
      },
    );
  }

  void _openPicker() async {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                  _pickFromCamera();
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Text(L10n.of(context)!.camera, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
                ),
              ),
              const Divider(height: 1),
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                  _pickFromGallery();
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Text(L10n.of(context)!.gallery, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
                ),
              ),
              Container(height: 8, color: Colors.white),
              InkWell(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Text(L10n.of(context)!.cancel, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: AppColor.primary)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickFromGallery() async {
    final int remaining = widget.capacity - _photoItems.length;
    if (remaining <= 0) return;
    List<XFile> filesToProcess = [];
    if (remaining == 1) {
      final XFile? file = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1920, maxHeight: 1920, imageQuality: 85);
      if (file != null) filesToProcess.add(file);
    } else {
      final List<XFile> pickedFiles = await _picker.pickMultiImage(limit: remaining, maxWidth: 1920, maxHeight: 1920, imageQuality: 85);
      filesToProcess = pickedFiles.length > remaining ? pickedFiles.sublist(0, remaining) : pickedFiles;
    }
    for (var file in filesToProcess) {
      await _handleImage(file);
    }
  }

  Future<void> _pickFromCamera() async {
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera, maxWidth: 1920, maxHeight: 1920, imageQuality: 85);
    if (photo != null) {
      await _handleImage(photo);
    }
  }
}

// _SelectablePhotoWrapper 保持不变...
class _SelectablePhotoWrapper extends StatefulWidget {
  final Widget child;
  final VoidCallback onRemoved;

  const _SelectablePhotoWrapper({
    super.key,
    required this.child,
    required this.onRemoved,
  });

  @override
  State<_SelectablePhotoWrapper> createState() => _SelectablePhotoWrapperState();
}

class _SelectablePhotoWrapperState extends State<_SelectablePhotoWrapper> {
  bool _showDeleteButton = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _showDeleteButton = !_showDeleteButton;
        });
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 1. 原本的图片显示组件
          widget.child,
          if (_showDeleteButton) ...[
            GestureDetector(
              onTap: widget.onRemoved,
              child: Container(
                padding: const EdgeInsets.all(4.0),
                decoration: BoxDecoration(
                  color: AppColor.secondary.withValues(alpha: 0.35),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 36,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}