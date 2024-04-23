import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../config/definition.dart';
import '../../enums/preset_address_type.dart';
import '../../l10n/l10n.dart';
import '../../models/address.dart';
import '../../services/local_storage.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/location.dart';
import '../../utils/misc.dart';
import '../../widgets/navigation.dart';
import 'widget/location_option_button.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  List<PresetAddress> _provinceList = [];
  PresetAddress? _selectedOption;
  LocalStorage lstorage = GetIt.instance.get<LocalStorage>();
  final TextEditingController _controller = TextEditingController();

  final bodyKey = GlobalKey();
  final floatingButtonKey = GlobalKey();
  bool covered = false;

  void _onPressed(PresetAddress value) {
    setState(() {
      if (!(_selectedOption == value)) {
        _selectedOption = value;
      } else {
        _selectedOption = null;
      }
    });
  }

  @override
  void initState() {
    context.loaderOverlay.show();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _provinceList = await fetchLocationPreset(
            PresetAddressType.province,
          ) ??
          [];
      if (AppLocalization.locationCode != null) {
        _selectedOption =
            _provinceList.where((e) => e.provinceCode.toString() == AppLocalization.locationCode).firstOrNull;
      }
      Future.delayed(Duration.zero, () {
        covered = checkWidgetOverlap(bodyKey, floatingButtonKey);
        setState(() {});
      });
      if (mounted) context.loaderOverlay.hide();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          L10n.of(context)!.selectLocation,
          style: const TextStyle(
            fontSize: 18.0,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            child: ScrollConfiguration(
              behavior: DisableScrollGlow(),
              child: SingleChildScrollView(
                child: Padding(
                  key: bodyKey,
                  padding: EdgeInsets.fromLTRB(12, 12, 12, covered ? 90 : 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SearchAnchor(
                        isFullScreen: true,
                        builder: (context, controller) => TextFormField(
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          controller: _controller,
                          onTap: () => controller.openView(),
                          autofocus: false,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            contentPadding: const EdgeInsets.only(
                              left: 12,
                            ),
                            hintText: L10n.of(context)!.searchLocation,
                            hintStyle: TextStyle(
                              color: AppColor.paragraph,
                            ),
                          ),
                          style: const TextStyle(fontSize: 15.0),
                        ),
                        viewBuilder: (suggestions) => ScrollConfiguration(
                          behavior: DisableScrollGlow(),
                          child: Padding(
                            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
                            child: ListView.builder(
                              padding: EdgeInsets.zero,
                              itemCount: suggestions.length,
                              itemBuilder: (context, index) => suggestions.toList()[index],
                            ),
                          ),
                        ),
                        suggestionsBuilder: (context, controller) async {
                          final List<String> provinces = _provinceList.map((e) => e.name).toList();
                          var options = List<ListTile>.generate(provinces.length, (int index) {
                            final String name = provinces[index];
                            return ListTile(
                              title: Text(name),
                              onTap: () {
                                setState(() {
                                  _selectedOption = _provinceList[index];
                                });
                                controller.closeView(null);
                                Future.delayed(Duration.zero, () {
                                  closeKeyboard();
                                });
                              },
                            );
                          });
                          return options;
                        },
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5.0),
                        child: Text(
                          L10n.of(context)!.area,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColor.title,
                          ),
                        ),
                      ),
                      Wrap(
                        children: [
                          for (var province in _provinceList)
                            Container(
                              margin: const EdgeInsets.only(right: 5),
                              height: 35.0,
                              child: LocationOptionButton(
                                option: province,
                                onPressed: _onPressed,
                                selected: _selectedOption == province,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            key: floatingButtonKey,
            bottom: 20,
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              child: FloatingActionButton.extended(
                // Disable scaling animation
                heroTag: null,
                elevation: 0,
                highlightElevation: 0,
                backgroundColor: AppColor.primary.withOpacity(0.7),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                label: Text(
                  L10n.of(context)!.confirm,
                  style: const TextStyle(color: Colors.white),
                ),
                onPressed: () async {
                  if (_selectedOption != null) {
                    lstorage.write(key: 'location_code', value: _selectedOption!.provinceCode.toString());
                    lstorage.write(key: 'country', value: _selectedOption!.countryCode.toString());
                    AppLocalization.locationCode = _selectedOption!.provinceCode.toString();
                    AppLocalization.currentCountryCode = _selectedOption!.countryCode.toString();
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => const DealAppLayout(index: 0),
                      ),
                      (route) => false,
                    );
                  } else {
                    if (await lstorage.read(key: 'location_code') != null) {
                      lstorage.delete(key: 'location_code');
                      AppLocalization.locationCode = null;
                    }
                    if (!context.mounted) return;
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => const DealAppLayout(index: 0),
                      ),
                      (route) => false,
                    );
                  }
                },
              ),
            ),
          )
        ],
      ),
    );
  }
}
