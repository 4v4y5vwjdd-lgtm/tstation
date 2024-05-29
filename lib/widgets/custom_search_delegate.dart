import 'package:flutter/material.dart';

import '../config/definition.dart';
import '../enums/preset_address_type.dart';
import '../models/address.dart';
import '../styles/color.dart';
import '../styles/scroll_behavior.dart';
import '../utils/location.dart';
import '../utils/misc.dart';

/// Search screen that popped up when tap on a widget
/// Used in location search text field in the address selecting screens
class CustomSearchDelegate extends SearchDelegate<String> {
  final Function(PresetAddress addr)? onPressed;
  final String hintText;
  final PresetAddressType? type;

  CustomSearchDelegate({
    this.onPressed,
    this.type,
    required this.hintText,
  });

  @override
  String get searchFieldLabel => hintText;

  @override
  ThemeData appBarTheme(BuildContext context) {
    return ThemeData(
      useMaterial3: false,
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontSize: 16),
      ),
      appBarTheme: const AppBarTheme(
        elevation: 1,
        backgroundColor: Colors.white,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        hintStyle: TextStyle(
          fontSize: 16,
        ),
        border: InputBorder.none,
      ),
    );
  }

  @override
  List<Widget> buildActions(BuildContext context) {
    return [];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Icon(
        Icons.arrow_back_ios,
        color: AppColor.primary,
        size: 20,
      ),
      onPressed: () {
        closeKeyboard();
        Navigator.of(context).pop();
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return FutureBuilder<Iterable<PresetAddress>>(
      future: locationSearchAutoComplete(
        context,
        query,
        type ?? PresetAddressType.street,
      ),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          final suggestionList = snapshot.data?.toList() ?? [];
          return ScrollConfiguration(
            behavior: DisableScrollGlow(),
            child: ListView.separated(
              itemCount: suggestionList.length,
              itemBuilder: (context, index) {
                return ListTile(
                  dense: true,
                  title: Text(
                    suggestionList[index].name.get(AppLocalization.currentLocale!),
                    style: const TextStyle(
                      fontSize: 15,
                    ),
                  ),
                  onTap: () {
                    onPressed?.call(suggestionList[index]);
                  },
                );
              },
              separatorBuilder: (context, index) => Divider(
                color: AppColor.paragraph.withOpacity(0.5),
                height: 0,
              ),
            ),
          );
        } else if (snapshot.hasError) {
          return Text('Error: ${snapshot.stackTrace}');
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return FutureBuilder<Iterable<PresetAddress>>(
      future: locationSearchAutoComplete(
        context,
        query,
        type ?? PresetAddressType.street,
      ),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          final suggestionList = snapshot.data?.toList() ?? [];
          return ScrollConfiguration(
            behavior: DisableScrollGlow(),
            child: ListView.separated(
              itemCount: suggestionList.length,
              itemBuilder: (context, index) {
                return ListTile(
                  dense: true,
                  title: Text(
                    suggestionList[index].name.get(AppLocalization.currentLocale!),
                    style: const TextStyle(
                      fontSize: 15,
                    ),
                  ),
                  onTap: () {
                    onPressed?.call(suggestionList[index]);
                  },
                );
              },
              separatorBuilder: (context, index) => Divider(
                color: AppColor.paragraph.withOpacity(0.5),
                height: 0,
              ),
            ),
          );
        } else if (snapshot.hasError) {
          return Text('Error: ${snapshot.stackTrace}');
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}
