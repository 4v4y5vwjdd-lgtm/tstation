import 'package:flutter/material.dart';

import '../../models/order.dart';

class SearchResultScreen extends StatelessWidget {
  const SearchResultScreen({super.key, required this.orders});

  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_outlined, color: Colors.white),
          onPressed: Navigator.of(context).pop,
        ),
        title: const Text(
          '任務搜尋結果',
          style: TextStyle(fontSize: 18.0, color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ListView.builder(
          itemCount: orders.length,
          itemBuilder: (context, index) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(orders[index].title),
                Text(orders[index].price.toString()),
                Text(orders[index].details.toString()),
                Divider(),
              ],
            );
          },
        ),
      ),
    );
  }
}
