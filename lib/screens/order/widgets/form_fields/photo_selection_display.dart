import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../styles/color.dart';

class PhotoSelectionDisplay extends StatelessWidget {
  const PhotoSelectionDisplay({
    super.key,
    this.width = 100,
    this.height = 100,
    this.deletable = true,
    this.onRemoved,
    required this.image,
    this.thumbnail,
  });

  final double? width;
  final double? height;
  final File image;
  final Uri? thumbnail;
  final bool deletable;
  final void Function(File image)? onRemoved;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            shape: BoxShape.rectangle,
            border: Border.all(
              color: Colors.grey,
              width: 1.0,
            ),
            borderRadius: const BorderRadius.all(Radius.circular(8.0)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: thumbnail != null
                ? Image.network(thumbnail.toString(), fit: BoxFit.cover)
                : Image.file(image, fit: BoxFit.cover),
          ),
        ),
        if (deletable)
          Positioned(
            top: -10.0,
            right: -18.0,
            child: ElevatedButton(
              onPressed: () => onRemoved?.call(image),
              style: ElevatedButton.styleFrom(
                elevation: 5,
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent.withOpacity(0.1),
                shape: const CircleBorder(),
              ),
              child: ColorFiltered(
                colorFilter: const ColorFilter.mode(
                  AppColor.primary,
                  BlendMode.srcIn,
                ),
                child: Image.asset(
                  'assets/images/btn/cancel-outlined-2.png',
                  height: 20,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
