import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hl_image_picker/hl_image_picker.dart';

import '../../../../utils/fileio.dart';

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
    this.onLoaded,
  });

  final double? boxWidth;
  final double? boxHeight;
  final Map<String, dynamic>? initialValues;
  final void Function(List<File> images)? onChanged;
  final int capacity;
  final String? Function(List<File>? images)? validator;
  final void Function(List<File>? images)? onSaved;
  final void Function(bool isLoading)? onLoaded;

  @override
  State<PhotoFormField> createState() => _PhotoFormFieldState();
}

class _PhotoFormFieldState extends State<PhotoFormField> {
  final _picker = HLImagePicker();
  final List<File> _selectedImages = [];
  bool isLoading = true;

  void _openPicker(FormFieldState<List<File>> state) async {
    final images = await _picker.openPicker(
      pickerOptions: HLPickerOptions(
        maxSelectedAssets: widget.capacity - _selectedImages.length,
        mediaType: MediaType.image,
        enablePreview: true,
      ),
      localized: LocalizedImagePicker(
        doneText: '完成',
        maxSelectedAssetsErrorText: '最多只能選擇3張照片',
        okText: '確定',
        defaultAlbumName: '最近',
        tapHereToChangeText: '更改相簿',
        cancelText: '取消',
      ),
    );

    setState(() {
      for (var img in images) {
        _selectedImages.add(File(img.path));
      }
      widget.onChanged?.call(_selectedImages);
      state.didChange(_selectedImages);
    });
  }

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
                          onRemoved: (image) => setState(() {
                            _selectedImages.remove(image);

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
                              _openPicker(state);
                            },
                          ),
                        ),
                      )
                  ],
                )
              : const Center(
                  child: CircularProgressIndicator.adaptive(),
                ),
        );
      },
    );
  }
}
