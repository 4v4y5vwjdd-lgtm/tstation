import 'package:flutter/material.dart';

class StatusFilterButton extends StatelessWidget {
  final VoidCallback onPress;
  final IconData? icondata;
  final ImageProvider? image;
  final String text;

  /// [image] has higher presidency than [icondata], if both [image] and [icondata]
  /// is supplied, [image] will be displayed.
  ///
  /// If both [image] and [icondata] is null, only [text] will be displayed.
  const StatusFilterButton({
    super.key,
    required this.onPress,
    this.icondata,
    this.image,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPress,
      child: Column(
        children: [
          image != null
              ? Image(
                  image: image!,
                  width: 50,
                  height: 50,
                )
              : Icon(
                  icondata,
                  size: 48,
                ),
          Text(
            text,
            style: const TextStyle(color: Colors.black54),
          )
        ],
      ),
    );
  }
}
