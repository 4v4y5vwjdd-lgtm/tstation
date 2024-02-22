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
  });

  final double? boxWidth;
  final double? boxHeight;
  final void Function(List<Tag> categories)? onChanged;
  final void Function(Tag category)? onDeleted;
  final List<Tag>? initialValues;
  final int capacity;

  @override
  State<TagFormField> createState() => _TagFormFieldState();
}

class _TagFormFieldState extends State<TagFormField> {
  late final Map<String, dynamic> tags;
  List<TagSelectionDisplay> _tagBoxes = [];

  void _onSelectTag(FormFieldState<List<Tag>> state) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (BuildContext context) => TagSelectionScreen(
        max: widget.capacity,
        initialOptions: _tagBoxes.map((e) => e.tag).toList(),
        onSubmitted: (selectedOptions) {
          setState(() {
            _tagBoxes = selectedOptions
                .map(
                  (e) => TagSelectionDisplay(
                    width: widget.boxWidth,
                    height: widget.boxHeight,
                    tag: e,
                    onDeleted: (box) {
                      setState(() {
                        _tagBoxes.remove(box);
                        state.didChange(_getTags());
                        widget.onChanged?.call(_getTags());
                        widget.onDeleted?.call(box.tag);
                      });
                    },
                  ),
                )
                .toList();

            state.didChange(_getTags());
            widget.onChanged?.call(_getTags());
          });
        },
      ),
    ));
  }

  List<Tag> _getTags() {
    return _tagBoxes.map((e) => e.tag).toList();
  }

  @override
  void initState() {
    if (widget.initialValues != null) {
      for (var tag in widget.initialValues!) {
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
            tag: tag,
          ),
        );
      }
      widget.onChanged?.call(_getTags());
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FormField(
      builder: (FormFieldState<List<Tag>> state) {
        return Column(
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width,
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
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
