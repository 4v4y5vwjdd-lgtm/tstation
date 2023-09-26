import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hl_image_picker/hl_image_picker.dart';

import 'package:permission_handler/permission_handler.dart';

import '../../../../utils/fileio.dart';
import '../../../../utils/permission.dart';
import '../../../../utils/toast.dart' as toast;
import '../../../../widgets/image_source_dialog.dart';

import 'photo_selection_display.dart';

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
  });

  final double? boxWidth;
  final double? boxHeight;
  final Map<String, dynamic>? initialValues;
  final void Function(List<File> images)? onChanged;
  final int capacity;
  final String? Function(List<File>? images)? validator;
  final void Function(List<File>? images)? onSaved;

  @override
  State<PhotoFormField> createState() => _PhotoFormFieldState();
}

class _PhotoFormFieldState extends State<PhotoFormField> {
  final List<File> _selectedImages = [];

  final _picker = HLImagePicker();
  final List<File> _selectedImagesHL = [];

  void _openPicker(FormFieldState<List<File>> state) async {
    final images = await _picker.openPicker(
      pickerOptions: HLPickerOptions(
        maxSelectedAssets: widget.capacity - _selectedImagesHL.length,
        mediaType: MediaType.image,
      ),
      localized: LocalizedImagePicker(
        doneText: '完成',
        maxSelectedAssetsErrorText: '最多只能選擇3張照片',
        okText: '確定',
        defaultAlbumName: '最近',
      ),
    );

    setState(() {
      for (var img in images) {
        _selectedImagesHL.add(File(img.path));
      }
      widget.onChanged?.call(_selectedImages);
      state.didChange(_selectedImages);
    });
  }

  // void _selectPhoto(FormFieldState<List<File>> state) {
  //   showDialog<String>(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return ImageSourceDialog(
  //         onSelected: (images) {
  //           if (context.mounted) {
  //             Navigator.of(context).pop();
  //           }

  //           images.then((imageFiles) {
  //             setState(() {
  //               _selectedImages.addAll(imageFiles ?? []);
  //               widget.onChanged?.call(_selectedImages);
  //               state.didChange(_selectedImages);
  //             });
  //           });
  //         },
  //         count: widget.capacity - _selectedImages.length,
  //       );
  //     },
  //   );
  // }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (widget.initialValues != null) {
        for (int i = 0; i < widget.initialValues!['imageUrls'].length; i++) {
          _selectedImages.add(
            await networkImageToTempFile(
              widget.initialValues!['imageUrls'][i].toString(),
              widget.initialValues!['imageNames'][i],
            ),
          );
        }
        widget.onChanged?.call(_selectedImages);
      }
      setState(() {});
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
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (var image in _selectedImagesHL)
                Padding(
                  padding: const EdgeInsets.all(2.0),
                  child: PhotoSelectionDisplay(
                    width: widget.boxWidth,
                    height: widget.boxHeight,
                    image: image,
                    onRemoved: (image) => setState(() {
                      _selectedImagesHL.remove(image);

                      widget.onChanged?.call(_selectedImagesHL);
                      state.didChange(_selectedImagesHL);
                    }),
                  ),
                ),
              if (_selectedImagesHL.length < widget.capacity)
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
                        // final perms = {
                        //   'storage': await requestStoragePerm(openSetting: false),
                        //   'camera': await requestCameraPerm(openSetting: false)
                        // };
                        // const denieds = [
                        //   PermissionStatus.denied,
                        //   PermissionStatus.permanentlyDenied,
                        // ];

                        // for (var permission in perms.keys) {
                        //   if (denieds.contains(perms[permission])) {
                        //     toast.warn('未能取得 $permission 權限');
                        //     return;
                        //   }
                        // }
                        // _selectPhoto(state);
                        _openPicker(state);
                      },
                    ),
                  ),
                )
            ],
          ),
        );
      },
    );
  }
}
