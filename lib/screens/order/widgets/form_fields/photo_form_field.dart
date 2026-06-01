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
  final List<File> _selectedImages = [];
  bool isLoading = true;

  void _openPicker(FormFieldState<List<File>> state) async {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                  _pickFromCamera(state);
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child:  Text(
                    L10n.of(context)!.camera,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
              const Divider(height: 1),
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                  _pickFromGallery(state);
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child:  Text(
                    L10n.of(context)!.gallery,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
              Container(height: 8, color: Colors.white),

              InkWell(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child:  Text(
                    L10n.of(context)!.cancel,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: AppColor.primary),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickFromGallery(FormFieldState<List<File>> state) async{
    final int remaining = widget.capacity - _selectedImages.length;
    if (remaining <= 0) return;
    List<XFile> filesToProcess = [];
    if (remaining == 1) {
      // 单选模式
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (file != null) filesToProcess.add(file);
    } else {
      // 多选模式
      final List<XFile> pickedFiles = await _picker.pickMultiImage(
        limit: remaining,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (pickedFiles.length > remaining) {
        filesToProcess = pickedFiles.sublist(0, remaining);
        // 可选：提示用户
        // AppToast.alert(/*L10n.of(context)!.photoLimitTip(widget.capacity)*/);
      } else {
        filesToProcess = pickedFiles;
      }
    }
    for (var file in filesToProcess) {
      await _handleImage(file, state);

    }
  }

  /// 拍照选择
  Future<void> _pickFromCamera(FormFieldState<List<File>> state) async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );
    if (photo != null) {
      await _handleImage(photo, state);
    }
  }
  /// 统一处理图片：大小检查、保存到临时目录
  Future<void> _handleImage(XFile pickedFile, FormFieldState<List<File>> state) async {
    try {
      // 1. 检查大小 (5MB)
      final int fileSize = await pickedFile.length();
      const int maxSizeBytes = 5 * 1024 * 1024;

      if (fileSize > maxSizeBytes) {
        if (mounted) {
          AppToast.alert(L10n.of(context)!.fileTooLarge(5));
        }
        return;
      }

      // 3. 处理旋转
      File image = await FlutterExifRotation.rotateAndSaveImage(path: pickedFile.path);
      Directory tempDir = await getTemporaryDirectory();
      String filename = '${DateTime.now().millisecondsSinceEpoch}_${path.basename(pickedFile.path)}';
      final outputPath = '${tempDir.path}/$filename';
      final finalImg = File(outputPath);
      await finalImg.writeAsBytes(await image.readAsBytes());

      await image.delete();
      setState(() {
        _selectedImages.add(finalImg);
        state.didChange(_selectedImages);
        widget.onChanged?.call(_selectedImages);
      });
    } catch (e) {
      GetIt.instance.get<Logger>().e('图片处理失败: $e');
    }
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
      initialValue: _selectedImages,
      autovalidateMode: widget.autoValidateMode,
      validator: widget.validator,
      onSaved: widget.onSaved,
      builder: (FormFieldState<List<File>> state) {
        return InputDecorator(
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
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
          child:  SizedBox(
            height: widget.boxHeight,
            child: !isLoading
                ? ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (var image in _selectedImages)
                  Padding(
                    padding: const EdgeInsets.all(2.0),
                    child: _SelectablePhotoWrapper(child: PhotoSelectionDisplay(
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
                      deletable: false,
                    ), onRemoved:() => setState(() {
                      int index = _selectedImages.indexOf(image);
                      _selectedImages.remove(image);
                      if (thumbnails?.isNotEmpty ?? false) {
                        thumbnails?.removeAt(index);
                      }

                      widget.onChanged?.call(_selectedImages);
                      state.didChange(_selectedImages);
                    }), )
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
                  ),
              ],
            )
                : const Center(
              child: CircularProgressIndicator(),
            ),
          ),
        );
      },
    );
  }
}


class _SelectablePhotoWrapper extends StatefulWidget {
  final Widget child;
  final VoidCallback onRemoved;

  const _SelectablePhotoWrapper({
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
        // 点击图片，切换删除按钮的显示/隐藏状态
        setState(() {
          _showDeleteButton = !_showDeleteButton;
        });
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 原本的图片显示组件
          widget.child,

          // 当被点击时，在正中央浮现带圆形红色底色的 X 按钮
          if (_showDeleteButton) ...[

            // 2. 圆形 X 删除按钮：放在 Stack 的正中央
            GestureDetector(
              onTap: () {
                // 点击 X 按钮，触发删除回调
                widget.onRemoved();
              },
              child: Container(
                // 通过 padding 控制红色背景比图标大一圈的范围
                padding: const EdgeInsets.all(4.0),
                decoration:  BoxDecoration(
                  color: AppColor.secondary.withValues(alpha: 0.35), // 红色背景
                  shape: BoxShape.circle, // 圆形
                ),
                child: const Icon(
                  Icons.close, // 你的自定义图标
                  color: Colors.white, // 图标颜色为白色
                  size: 36, // 图标大小
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
