import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../enums/network_status.dart';
import '../../utils/network.dart';
import '../../widgets/navigation.dart';
import '../../widgets/network_aware.dart';
import '../search/enums/sorting_option.dart';
import 'widgets/deal_grid_view.dart';

class NearbyScreen extends StatefulWidget {
  const NearbyScreen({super.key});

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  @override
  Widget build(BuildContext context) {
    return StreamProvider<NetworkStatus>(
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
        onlineChild: const DealGridView(
          option: SortingOption.distance,
        ),
        offlineChild: Container(),
      ),
    );
  }
}
