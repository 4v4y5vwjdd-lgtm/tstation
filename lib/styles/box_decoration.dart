import 'package:flutter/material.dart';

BoxDecoration roundedBoxWithShadow = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(5),
  boxShadow: [
    BoxShadow(
      color: Colors.grey.withOpacity(0.18),
      spreadRadius: 1,
      blurRadius: 2,
      offset: const Offset(0, 0),
    ),
  ],
);
