import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../enums/network_status.dart';
import '../../styles/color.dart';
import '../../utils/network.dart';
import '../../widgets/navigation.dart';
import '../../widgets/network_aware.dart';
import '../search/enums/sorting_option.dart';
import 'widgets/deal_grid_view.dart';
import 'widgets/deal_list_view.dart';

class NearbyScreen extends StatefulWidget {
  const NearbyScreen({super.key});

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  bool listView = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: Colors.grey.shade100,
          height: 35,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 4, 12, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      listView = !listView;
                    });
                  },
                  style: TextButton.styleFrom(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    minimumSize: const Size(0, 0),
                    padding: EdgeInsets.zero,
                    splashFactory: NoSplash.splashFactory,
                  ),
                  child: Icon(
                    listView ? Icons.grid_view_outlined : Icons.format_list_bulleted,
                    color: AppColor.paragraph.withOpacity(0.8),
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: StreamProvider<NetworkStatus>(
            create: (context) => NetworkStatusService.instance.networkStream,
            initialData: NetworkStatus.online,
            child: NetworkAware(
              action: () {
                // Call initState again -> refresh the page to fetch the data again when connected
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => DealAppLayout(index: 3),
                  ),
                  (route) => false,
                );
              },
              onlineChild: listView
                  ? const DealListView(
                      option: SortingOption.distance,
                    )
                  : const DealGridView(
                      option: SortingOption.distance,
                    ),
              offlineChild: Container(),
            ),
          ),
        ),
      ],
    );
  }
}
