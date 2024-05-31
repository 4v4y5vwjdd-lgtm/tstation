import 'package:flutter/material.dart';

import '../../../models/tag.dart';
import '../tag_selection_screen.dart';
import 'tag_selection_display.dart';

class TagFormField extends StatefulWidget {
  const TagFormField({
    super.key,
    required this.capacity,
    this.boxWidth,
    this.boxHeight,
    this.onChanged,
    this.initialValues,
    this.onDeleted,
    this.canCreate = true,
  });

  final double? boxWidth;
  final double? boxHeight;
  final void Function(List<Tag> tags)? onChanged;
  final void Function(Tag tag)? onDeleted;
  final List<Tag>? initialValues;
  final int capacity;
  final bool canCreate;

  @override
  State<TagFormField> createState() => _TagFormFieldState();
}

class _TagFormFieldState extends State<TagFormField> {
  List<TagSelectionDisplay> _tagBoxes = [];

  void _onSelectTag(FormFieldState<List<Object>> state) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (BuildContext context) => TagSelectionScreen(
        canCreate: widget.canCreate,
        capacity: widget.capacity,
        initialOptions: _getSelected(),
        onSubmitted: (selectedOptions) async {
          setState(() {
            _tagBoxes = selectedOptions
                .whereType<Tag>()
                .map(
                  (e) => TagSelectionDisplay(
                    width: widget.boxWidth,
                    height: widget.boxHeight,
                    tag: e,
                    onDeleted: (box) {
                      setState(() {
                        _tagBoxes.remove(box);
                        widget.onChanged?.call(_getSelected());
                        widget.onDeleted?.call(box.tag);
                      });
                    },
                  ),
                )
                .toList();
          });

          /// Schedule a callback that will be executed after the current frame is painted
          /// Ensures that the UI has been updated with the new state changes
          WidgetsBinding.instance.addPostFrameCallback((_) {
            state.didChange(_getSelected());
            widget.onChanged?.call(_getSelected());
            Navigator.of(context).pop();
          });
        },
      ),
    ));
  }

  List<Tag> _getSelected() {
    return _tagBoxes.map((e) => e.tag).toList();
  }

  @override
  void initState() {
    if (widget.initialValues?.isNotEmpty ?? false) {
      for (var value in widget.initialValues!) {
        _tagBoxes.add(
          TagSelectionDisplay(
            width: widget.boxWidth,
            height: widget.boxHeight,
            onDeleted: (box) {
              setState(() {
                _tagBoxes.remove(box);
                widget.onDeleted?.call(box.tag);
              });
            },
            tag: value,
          ),
        );
      }
      widget.onChanged?.call(_getSelected());
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FormField(
      builder: (FormFieldState<List<Object>> state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width,
              child: Wrap(
                runSpacing: 5,
                children: [
                  ..._tagBoxes.map((box) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [box],
                    );
                  }),
                  if (_tagBoxes.length < widget.capacity)
                    Container(
                      width: widget.boxWidth,
                      height: widget.boxHeight,
                      decoration: BoxDecoration(
                        shape: BoxShape.rectangle,
                        border: Border.all(
                          color: Colors.grey,
                          width: 1.0,
                        ),
                        borderRadius: const BorderRadius.all(Radius.circular(5.0)),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.add, size: 14.0),
                        onPressed: () => _onSelectTag(state),
                      ),
                    ),
                ],
              ),
            ),
            if (state.hasError)
              Text(
                state.errorText!,
                style: TextStyle(color: Colors.redAccent.shade700, fontSize: 13),
              )
          ],
        );
      },
    );
  }
}
