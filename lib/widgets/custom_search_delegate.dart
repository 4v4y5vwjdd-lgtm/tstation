import 'package:flutter/material.dart';

import '../config/definition.dart';
import '../enums/supported_locale.dart';
import '../models/address.dart';
import '../styles/color.dart';
import '../styles/scroll_behavior.dart';
import '../utils/misc.dart';

class CustomSearchDelegate extends SearchDelegate<String> {
  final Function(PresetAddress addr)? onPressed;
  final String hintText;
  static List<PresetAddress> searchList = [];

  CustomSearchDelegate({
    this.onPressed,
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
    final List<PresetAddress> searchResults = searchList
        .where((e) =>
            e.name.get(SupportedLocale.en).toLowerCase().contains(query.toLowerCase()) ||
            e.name.get(SupportedLocale.zhCn).contains(query) ||
            e.name.get(SupportedLocale.zhHk).contains(query))
        .toList();
    return ListView.builder(
      itemCount: searchResults.length,
      itemBuilder: (context, index) {
        return ListTile(
          title: Text(searchResults[index].name.get(AppLocalization.currentLocale!)),
          onTap: () {
            close(context, searchResults[index].name.get(AppLocalization.currentLocale!));
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final List<PresetAddress> suggestionList = query.isEmpty
        ? searchList
        : searchList
            .where((e) =>
                e.name.get(SupportedLocale.en).toLowerCase().contains(query.toLowerCase()) ||
                e.name.get(SupportedLocale.zhCn).contains(query) ||
                e.name.get(SupportedLocale.zhHk).contains(query))
            .toList();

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
  }
}
