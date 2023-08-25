import 'package:flutter/material.dart';

import 'package:deal/config/definition.dart';

class CustomMarkerWidget extends StatelessWidget {
  final double price;

  const CustomMarkerWidget({
    super.key,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 75,
      width: 75,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(top: 0, child: Image.asset('assets/images/dealicon.png')),
          Positioned(
            top: 40,
            child: Container(
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: AppColor.primary)),
              margin: const EdgeInsets.only(bottom: 15),
              padding: const EdgeInsets.all(5),
              child: Text('\$$price',
                  style:
                      const TextStyle(color: AppColor.primary, fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }
}
