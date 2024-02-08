import 'package:flutter/material.dart';

import '../styles/color.dart';

class SmallIconTextButton extends StatelessWidget {
  final Function()? onTap;
  final String text;
  final Widget child;
  const SmallIconTextButton({
    super.key,
    this.onTap,
    required this.text,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    // Required for the share_plus package to get the context and calculate the renderbox
    return Builder(
      builder: (context) {
        return GestureDetector(
          onTap: onTap,
          child: Container(
            color: Colors.transparent,
            child: Column(
              children: [
                Container(
                  height: 25,
                  width: 25,
                  alignment: Alignment.center,
                  child: child,
                ),
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColor.paragraph,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
