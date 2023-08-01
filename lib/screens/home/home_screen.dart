import 'package:flutter/material.dart';

import '../../config/definition.dart';
import '../../widgets/icon_text_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              IntrinsicHeight(
                // VerticalDivider needs a IntrinsicHeight to properly display the divider bar
                // see: https://stackoverflow.com/a/49388387
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconTextButton(
                        onPress: () => '',
                        image: Image.asset(
                          'assets/images/btn/nearinfo.png',
                        ),
                        text: Text('地圖顯示')),
                    const VerticalDivider(
                      thickness: 1.5,
                      color: AppColor.secondary,
                    ),
                    IconTextButton(
                        onPress: () => '',
                        image: Image.asset(
                          'assets/images/btn/nearmap.png',
                        ),
                        text: Text('資料顯示'))
                  ],
                ),
              ),
              Container(
                color: AppColor.primary,
                child: Row(
                  children: [],
                ),
              ),
            ],
          ),
        ));
  }
}
