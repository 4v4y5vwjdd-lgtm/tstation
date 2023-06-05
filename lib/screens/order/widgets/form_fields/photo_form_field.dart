import 'package:flutter/material.dart';

import '../../../../widgets/image_source_dialog.dart';
import 'photo_selection_display.dart';

class PhotoFormField extends StatefulWidget {
  const PhotoFormField({
    super.key,
    this.boxWidth,
    this.boxHeight,
    this.onChanged,
    this.capacity = 3,
    this.validator,
    this.onSaved,
  });

  final double? boxWidth;
  final double? boxHeight;
  final void Function(List<Image> images)? onChanged;
  final int capacity;
  final String? Function(List<Image>? images)? validator;
  final void Function(List<Image>? images)? onSaved;

  @override
  State<PhotoFormField> createState() => _PhotoFormFieldState();
}

class _PhotoFormFieldState extends State<PhotoFormField> {
  final List<PhotoSelectionDisplay> _photoBoxes = [];
  final List<Image> _selectedImages = [];

  void _selectPhoto(FormFieldState<List<Image>> state) {
    showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return ImageSourceDialog(
          onSelected: (images) {
            if (context.mounted) {
              Navigator.of(context, rootNavigator: true).pop();
            }

            images.then((imageFiles) {
              setState(() {
                _selectedImages
                    .addAll((imageFiles ?? []).map((e) => Image.file(e)));
                widget.onChanged?.call(_selectedImages);
                state.didChange(_selectedImages);
              });
            });
          },
          count: widget.capacity - _photoBoxes.length,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FormField(
      validator: widget.validator,
      onSaved: widget.onSaved,
      builder: (FormFieldState<List<Image>> state) {
        return SizedBox(
          height: widget.boxHeight,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (var image in _selectedImages)
                PhotoSelectionDisplay(
                  width: widget.boxWidth,
                  height: widget.boxHeight,
                  image: image,
                  onDeleted: (image) => setState(() {
                    _selectedImages.remove(image);

                    widget.onChanged?.call(_selectedImages);
                    state.didChange(_selectedImages);
                  }),
                ),
              if (_photoBoxes.length < widget.capacity)
                Container(
                  width: widget.boxWidth,
                  height: widget.boxHeight,
                  decoration: BoxDecoration(
                    shape: BoxShape.rectangle,
                    border: Border.all(
                      color: Colors.grey,
                      width: 2.0,
                    ),
                    borderRadius: const BorderRadius.all(Radius.circular(8.0)),
                  ),
                  child: IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () => _selectPhoto(state)),
                )
            ],
          ),
        );
      },
    );
  }
}
