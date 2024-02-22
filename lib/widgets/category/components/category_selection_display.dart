import 'package:flutter/material.dart';

import '../../../styles/color.dart';

import 'category_option.dart';

class CategorySelectionDisplay extends StatelessWidget {
  const CategorySelectionDisplay({
    super.key,
    this.width,
    this.height,
    this.deletable = true,
    this.onDeleted,
    required this.option,
    required this.child,
  });

  final double? width;
  final double? height;
  final bool deletable;
  final void Function(CategorySelectionDisplay box)? onDeleted;
  final CategoryOption option;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        TextButton(
          onPressed: () {
            if (deletable) {
              onDeleted?.call(this);
            }
          },
          style: TextButton.styleFrom(
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: EdgeInsets.zero,
            minimumSize: const Size(0, 0),
          ),
          child: Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              shape: BoxShape.rectangle,
              border: Border.all(
                color: AppColor.primary,
                width: 1.0,
              ),
              borderRadius: const BorderRadius.all(Radius.circular(5.0)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                child,
                Icon(
                  Icons.close,
                  color: AppColor.primary,
                  size: 14.0,
                ),
                const SizedBox(
                  width: 5,
                ),
              ],
            ),
          ),
        ),
        // if (deletable)
        //   Positioned(
        //     top: -5.0,
        //     right: -22.0,
        //     child: ElevatedButton(
        //       onPressed: () => onDeleted?.call(this),
        //       style: ElevatedButton.styleFrom(
        //         elevation: 5,
        //         backgroundColor: Colors.transparent,
        //         shadowColor: Colors.transparent.withOpacity(0.1),
        //         shape: const CircleBorder(),
        //         splashFactory: NoSplash.splashFactory,
        //       ),
        //       child: Icon(
        //         Icons.close,
        //         color: AppColor.primary,
        //         size: 14.0,
        //       ),
        //     ),
        //   ),
      ],
    );
  }
}
