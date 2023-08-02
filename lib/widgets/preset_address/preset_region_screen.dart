import 'package:flutter/material.dart';

import '../../screens/order/models/preset_address_option.dart';

class PresetRegionScreen extends StatefulWidget {
  const PresetRegionScreen({super.key, required this.provinceId});

  final int provinceId;

  @override
  State<PresetRegionScreen> createState() => _PresetRegionScreenState();
}

class _PresetRegionScreenState extends State<PresetRegionScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_outlined, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          '選擇任務地區或搜尋地點',
          style: TextStyle(fontSize: 18.0, color: Colors.white),
        ),
      ),
      body: Placeholder(),
    );
  }
}
