import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get_it/get_it.dart';

import 'widgets/avatar_clipper.dart';
import 'widgets/sataus_button.dart';
import '../../models/user.dart';

GetIt getIt = GetIt.instance;

class UserProfile extends StatelessWidget {
  const UserProfile({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: const EdgeInsets.all(8.0),
      child: SingleChildScrollView(
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: CircleAvatar(
                    radius: 50.0,
                    backgroundImage:
                        AssetImage("assets/images/default_avatar.png"),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Balloon"),
                      Text("21-25歲  小姐"),
                      Text("2018-11-21"),
                      Text("我就係😎🎈"),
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
                    onPressed: () => '',
                    icon: const Icon(Icons.abc),
                    label: Text("Create")),
                ElevatedButton.icon(
                    onPressed: () => '',
                    icon: const Icon(Icons.attach_money),
                    label: Text("款項")),
                ElevatedButton.icon(
                    onPressed: () => '',
                    icon: const Icon(Icons.settings),
                    label: Text("設定")),
              ],
            ),
            const SizedBox(height: 8.0),
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Create'),
                    TextButton(onPressed: () => '', child: Text('全部記錄'))
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    StatusFilterButton(
                      onPress: () => '',
                      image: AssetImage("assets/images/btn/applying.png"),
                      text: '待刊登',
                    ),
                    StatusFilterButton(
                      onPress: () => '',
                      image: AssetImage("assets/images/btn/apply.png"),
                      text: '待申請',
                    ),
                    StatusFilterButton(
                      onPress: () => '',
                      image: AssetImage("assets/images/btn/complete.png"),
                      text: '待完成',
                    ),
                    StatusFilterButton(
                      onPress: () => '',
                      image: AssetImage("assets/images/btn/comment.png"),
                      text: '待評價',
                    ),
                    StatusFilterButton(
                      onPress: () => '',
                      // image: AssetImage("assets/images/btn/reply.png"),
                      text: '待回應',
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
