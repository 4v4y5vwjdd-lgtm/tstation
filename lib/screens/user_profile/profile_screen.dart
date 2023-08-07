import 'package:deal/models/user.dart';
import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:info_popup/info_popup.dart';

import '../../config/definition.dart';
import '../../widgets/icon_text_button.dart';
import '../order/create_order_screen.dart';
import 'info_edit/info_edit_screen.dart';

GetIt getIt = GetIt.instance;

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await User.fetchUserData();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: const EdgeInsets.all(12.0),
      child: SingleChildScrollView(
        child: Column(
          children: [
            Row(
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.28,
                  child: const CircleAvatar(
                    radius: 50.0,
                    backgroundImage: AssetImage(
                      'assets/images/default_avatar.png',
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.only(left: 20),
                  width: MediaQuery.of(context).size.width * 0.64,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        User.username,
                        style: const TextStyle(
                          fontSize: 18,
                          color: AppColor.primary,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColor.secondary,
                        ),
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Row(
                        children: [
                          Text(
                            '${DateTime.now().year - int.parse(User.dob.substring(0, User.dob.indexOf("-")))} 歲',
                          ),
                          Text(User.title ? '  先生' : '  小姐'),
                        ],
                      ),
                      const SizedBox(
                        height: 4,
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_month,
                            color: AppColor.theme,
                            size: 18,
                          ),
                          const SizedBox(
                            width: 3,
                          ),
                          Column(
                            children: [
                              // For adjusting text position
                              const SizedBox(
                                height: 1,
                              ),
                              Text(User.dob),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 3,
                      ),
                      User.description == null
                          ? Container()
                          : InfoPopupWidget(
                              contentOffset: Offset(
                                -MediaQuery.of(context).size.width * 0.1,
                                3,
                              ),
                              indicatorOffset: Offset(
                                -MediaQuery.of(context).size.width * 0.165,
                                3,
                              ),
                              customContent: Container(
                                width: MediaQuery.of(context).size.width * 0.9,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.black,
                                  ),
                                ),
                                padding: const EdgeInsets.all(8),
                                child: Text(User.description!),
                              ),
                              arrowTheme: InfoPopupArrowTheme(
                                color: AppColor.theme,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: Text(
                                      User.description!,
                                      maxLines: 1,
                                      overflow: TextOverflow.fade,
                                      softWrap: false,
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_drop_down,
                                    color: AppColor.theme,
                                  ),
                                ],
                              ),
                            ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.28,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const CreateOrderScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.abc, color: Colors.white),
                    label: const Text(
                      'Create',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.28,
                  child: ElevatedButton.icon(
                    onPressed: () => '',
                    icon: const Icon(Icons.attach_money, color: Colors.white),
                    label: const Text(
                      '款項',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.28,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      // Fetch data for initial values
                      await User.fetchUserData();
                      if (context.mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const InfoEdit(),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.settings, color: Colors.white),
                    label: const Text(
                      '設定',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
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
