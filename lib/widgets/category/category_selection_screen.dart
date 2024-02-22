import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../l10n/l10n.dart';
import '../../models/category.dart';

import '../../models/user.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../navigation.dart';
import 'components/category_option.dart';
import 'components/category_option_button.dart';

class CategorySelectionScreen extends StatefulWidget {
  const CategorySelectionScreen({
    super.key,
    required this.max,
    this.initialOptions,
    this.onChanged,
    this.onClosed,
    this.onSubmitted,
    this.canSkip = false,
    this.title,
    this.description,
  });

  /// Maximum amount of selection
  final int max;
  final List<CategoryOption>? initialOptions;
  final void Function(List<CategoryOption> selectedOptions)? onChanged;
  final void Function(List<CategoryOption> selectedOptions)? onClosed;
  final void Function(List<CategoryOption> selectedOptions)? onSubmitted;
  final bool canSkip;
  final String? title;
  final String? description;

  @override
  State<CategorySelectionScreen> createState() => _CategorySelectionScreenState();
}

class _CategorySelectionScreenState extends State<CategorySelectionScreen> {
  late final List<CategoryOption> _selectedOptions;

  bool _isOptionSelectable(CategoryOption selected, Type type) =>
      _selectedOptions.length < widget.max && !_selectedOptions.contains(selected);

  void _optionOnPressed(CategoryOption option) {
    if (_selectedOptions.contains(option)) {
      _selectedOptions.add(option);
    } else {
      _selectedOptions.remove(option);
    }

    widget.onChanged?.call(_selectedOptions);
  }

  @override
  void initState() {
    if (widget.initialOptions != null) {
      _selectedOptions = widget.initialOptions!;
    } else {
      _selectedOptions = [];
    }
    super.initState();
  }

  @override
  void dispose() {
    widget.onClosed?.call(_selectedOptions);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: widget.canSkip ? Colors.transparent : Colors.white),
          onPressed: () => widget.canSkip ? null : Navigator.of(context).pop(),
        ),
        title: Text(
          widget.title ?? L10n.of(context)!.selectCategory,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          if (widget.canSkip)
            TextButton(
              onPressed: () async {
                await GetIt.instance.get<User>().fetchUserData(context).then((_) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) {
                        return DealAppLayout(index: 4);
                      },
                    ),
                    (route) => false,
                  );
                });
              },
              child: Text(
                L10n.of(context)!.skip,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
        child: FutureBuilder(
          future: MainCategory.fetch(context),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              if (snapshot.hasError) {
                return Text('Error: ${snapshot.error}');
              }
              return Stack(
                children: [
                  ScrollConfiguration(
                    behavior: DisableScrollGlow(),
                    child: ListView(
                      padding: const EdgeInsets.only(
                        bottom: 55.0,
                      ), // spacing for the floating button
                      children: [
                        Text(
                          widget.description ?? L10n.of(context)!.maxCategory(widget.max),
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 13,
                          ),
                        ),
                        for (MainCategory category in snapshot.data ?? [])
                          Wrap(
                            children: [
                              SizedBox(
                                height: 35.0,
                                child: CategoryOptionButton(
                                  option: CategoryOption.fromCategory(category),
                                  canSelect: _isOptionSelectable,
                                  onPressed: _optionOnPressed,
                                  isSelected: _selectedOptions
                                      .where((e) => e.type == category.type)
                                      .where((e) => e.id == category.id)
                                      .isNotEmpty,
                                ),
                              ),
                              for (SubCategory subcategory in category.subcategories ?? [])
                                SizedBox(
                                  height: 35.0,
                                  child: CategoryOptionButton(
                                    option: CategoryOption.fromSubcategory(subcategory),
                                    canSelect: _isOptionSelectable,
                                    onPressed: _optionOnPressed,
                                    isSelected: _selectedOptions
                                        .where((e) => e.type == subcategory.type)
                                        .where((e) => e.id == subcategory.id)
                                        .isNotEmpty,
                                  ),
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.8,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: FloatingActionButton.extended(
                        heroTag: null,
                        elevation: 0,
                        highlightElevation: 0,
                        backgroundColor: AppColor.primary.withOpacity(0.7),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                        onPressed: () {
                          if (widget.onSubmitted != null) {
                            widget.onSubmitted?.call(_selectedOptions);
                          } else {
                            Navigator.of(context).pop();
                          }
                        },
                        label: Text(
                          L10n.of(context)!.proceed,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  )
                ],
              );
            } else {
              return Container(
                height: MediaQuery.sizeOf(context).height,
                alignment: Alignment.center,
                child: const CircularProgressIndicator(),
              );
            }
          },
        ),
      ),
    );
  }
}
