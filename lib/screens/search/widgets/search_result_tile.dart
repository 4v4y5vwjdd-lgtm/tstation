import 'package:flutter/material.dart';

import 'package:intl/intl.dart';

import '../../../models/order.dart';

class SearchResultTile extends StatelessWidget {
  const SearchResultTile({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    print(order);
    return Container(
      padding: const EdgeInsets.all(8.0),
      child: Column(children: [
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            DateFormat('yyyy-MM-dd').format(order.createTime),
            style: const TextStyle(fontSize: 11.0),
          ),
        ),
        Row(
          children: [
            SizedBox(
              width: 80,
              height: 80,
              child: order.thumbUrl == null
                  ? Placeholder()
                  : Image.network(
                      order.thumbUrl.toString(),
                      fit: BoxFit.cover,
                    ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.title,
                    style: const TextStyle(
                        fontSize: 16.0, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    order.title,
                    style: const TextStyle(
                        fontSize: 16.0, fontWeight: FontWeight.w600),
                  )
                ],
              ),
            )
          ],
        )
      ]),
    );
  }
}
