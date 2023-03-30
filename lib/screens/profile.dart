import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../models/user.dart';

GetIt getIt = GetIt.instance;

class UserProfile extends StatelessWidget {
  const UserProfile({super.key});

  @override
  Widget build(BuildContext context) {
    if (getIt.get<User>().isLoggedIn) {
      return const Placeholder();
    }
    return Container();
  }
}
