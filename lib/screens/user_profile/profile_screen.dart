import 'package:deal/screens/info_edit.dart';
import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';

import '../../config/definition.dart';
import '../../widgets/icon_text_button.dart';
import '../order/create_order_screen.dart';

GetIt getIt = GetIt.instance;

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: const EdgeInsets.all(8.0),
      child: SingleChildScrollView(
        child: Column(
          children: [
            const Row(
              children: [
                Expanded(
                  flex: 2,
                  child: CircleAvatar(
                    radius: 50.0,
                    backgroundImage:
                        AssetImage('assets/images/default_avatar.png'),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Balloon',
                        style: TextStyle(
                          color: AppColor.primary,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColor.secondary,
                        ),
                      ),
                      Text('21-25歲  小姐'),
                      Text('2018-11-21'),
                      Text('我就係😎🎈'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => const CreateOrderScreen()));
                    },
                    icon: const Icon(Icons.abc, color: Colors.white),
                    label: const Text(
                      'Create',
                      style: TextStyle(color: Colors.white),
                    )),
                ElevatedButton.icon(
                    onPressed: () => '',
                    icon: const Icon(Icons.attach_money, color: Colors.white),
                    label: const Text(
                      '款項',
                      style: TextStyle(color: Colors.white),
                    )),
                ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const InfoEdit(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.settings, color: Colors.white),
                    label: const Text(
                      '設定',
                      style: TextStyle(color: Colors.white),
                    )),
              ],
            ),
            const SizedBox(height: 8.0),
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Create'),
                    TextButton(onPressed: () {}, child: const Text('全部記錄'))
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconTextButton(
                      onPress: () => '',
                      image: Image.asset('assets/images/btn/applying.png'),
                      text: const Text(
                        '待刊登',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                    IconTextButton(
                      onPress: () => '',
                      image: Image.asset('assets/images/btn/apply.png'),
                      text: const Text(
                        '待申請',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                    IconTextButton(
                      onPress: () => '',
                      image: Image.asset('assets/images/btn/complete.png'),
                      text: const Text(
                        '待完成',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                    IconTextButton(
                      onPress: () => '',
                      image: Image.asset('assets/images/btn/comment.png'),
                      text: const Text(
                        '待評價',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                    IconTextButton(
                      onPress: () => '',
                      image: Image.asset('assets/images/btn/reply.png'),
                      text: const Text(
                        '待回應',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Accept'),
                    TextButton(onPressed: () {}, child: const Text('全部記錄'))
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconTextButton(
                      onPress: () => '',
                      image: Image.asset('assets/images/btn/applying.png'),
                      text: const Text(
                        '待刊登',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                    IconTextButton(
                      onPress: () => '',
                      image: Image.asset('assets/images/btn/doing.png'),
                      text: const Text(
                        '待申請',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                    IconTextButton(
                      onPress: () => '',
                      image: Image.asset('assets/images/btn/pay.png'),
                      text: const Text(
                        '待完成',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                    IconTextButton(
                      onPress: () => '',
                      image: Image.asset('assets/images/btn/comment.png'),
                      text: const Text(
                        '待評價',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                    IconTextButton(
                      onPress: () => '',
                      image: Image.asset('assets/images/btn/reply.png'),
                      text: const Text(
                        '待回應',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
