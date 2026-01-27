import 'package:flutter/material.dart';

import '../../enums/order_status.dart';
import '../../enums/sorting_order.dart';
import '../../l10n/l10n.dart';
import '../../models/address.dart';
import '../../models/optional.dart';
import '../../models/search_query.dart';
import '../../styles/color.dart';
import '../../widgets/navigation.dart';
import '../../widgets/place_search_box.dart';
import '../../widgets/toggle_formfield.dart';
import '../order/widgets/titled_form_field.dart';
import '../search/enums/sorting_option.dart';
import '../search/search_result_screen.dart';

/// Search page for area from home page
class SearchAreaScreen extends StatefulWidget {
  const SearchAreaScreen({super.key});

  @override
  State<SearchAreaScreen> createState() => _SearchAreaScreenState();
}

class _SearchAreaScreenState extends State<SearchAreaScreen> {
  late SearchQuery _query;
  Address? initialValue;
  double? initialRadius;

  @override
  void initState() {
    _query = SearchQuery(
      radius: 0,
      sortingOptions: Map.fromIterable(SortingOption.values, value: (e) => SortingOrder.none),
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        titleSpacing: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          L10n.of(context)!.searchLocation,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        elevation: 2,
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(15, 15, 15, 20),
        child: SafeArea(child: Stack(
          children: [
            Column(
              children: [
                Text(L10n.of(context)!.searchDealTip),
                TitledTextFormField.nopad(
                  title: Text(
                    L10n.of(context)!.area,
                  ),
                  field: SizedBox(
                    height: 40.0,
                    width: MediaQuery.of(context).size.width,
                    child: PlaceSearchBox(
                      minListHeight: 40.0,
                      maxListHeight: 275,
                      type: PresetAddress,
                      autoFocus: true,
                      onSelected: (address) {
                        setState(() {
                          initialValue = address;
                          _query = _query.copyWith(
                            address: Optional(
                              (address as PresetAddress).toJson()..removeWhere((k, v) => v == null),
                            ),
                          );
                        });
                      },
                      onCleared: () {
                        _query = _query.copyWith(address: Optional(null));
                      },
                    ),
                  ),
                ),
                const Divider(
                  thickness: 1.1,
                  height: 28,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ToggleFormField(
                      title: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: L10n.of(context)!.specifyRange,
                              style: const TextStyle(
                                fontSize: 15,
                              ),
                            ),
                            TextSpan(
                              text: '\n${L10n.of(context)!.mapRangeSearch}',
                              style: TextStyle(
                                color: AppColor.paragraph,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      initialValue: _query.radius! > 0,
                      onChanged: (value) {
                        setState(() {
                          initialRadius = value! ? 800.0 : 0.0;
                          _query = _query.copyWith(radius: Optional(value ? 800.0 : 0.0));
                        });
                      },
                    ),

                  ],
                ),
              ],
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: MediaQuery.of(context).size.width,
                child: FloatingActionButton.extended(
                  heroTag: null,
                  elevation: 0,
                  highlightElevation: 0,
                  backgroundColor: AppColor.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                  onPressed: () async {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) {
                          _query = _query.copyWith(
                            status: Optional(OrderStatus.dealerApply),
                          );

                          return SearchResultScreen(
                            query: _query,
                            onFilter: (type) {
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (context) => DealAppLayout(
                                    index: 1,
                                    lastIndex: 0,
                                    address: initialValue,
                                    radius: initialRadius,
                                    type: type,
                                  ),
                                ),
                                    (route) => false,
                              );
                            },
                          );
                        },
                      ),
                    );
                  },
                  label: Text(
                    L10n.of(context)!.search,
                    style: const TextStyle(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        )),
      ),
    );
  }
}
