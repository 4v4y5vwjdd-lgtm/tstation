// import 'dart:io';

// import 'package:flutter/material.dart';

// import '../utils/fileio.dart';

// class ImageSourceDialog extends StatelessWidget {
//   const ImageSourceDialog(
//       {super.key, required this.onSelected, this.count = 1});

//   final Function(Future<List<File>?> imageFiles) onSelected;

//   /// Maximum number of images to select
//   final int count;

//   @override
//   Widget build(BuildContext context) {
//     return AlertDialog(
//       contentPadding: const EdgeInsets.fromLTRB(24, 25, 25, 8),
//       title: const Text('選擇圖片'),
//       content: SingleChildScrollView(
//         child: ListBody(
//           children: [
//             GestureDetector(
//               child: const Text(
//                 '從圖庫中選擇圖片',
//                 style: TextStyle(
//                   decoration: TextDecoration.underline,
//                 ),
//               ),
//               onTap: () {
//                 onSelected(getImageGallery(count: count));
//               },
//             ),
//             const SizedBox(
//               height: 8,
//             ),
//             GestureDetector(
//               child: const Text(
//                 '拍攝相片',
//                 style: TextStyle(
//                   decoration: TextDecoration.underline,
//                 ),
//               ),
//               onTap: () {
//                 onSelected(getImageCamera());
//               },
//             )
//           ],
//         ),
//       ),
//       actions: [
//         TextButton(
//           onPressed: () {
//             Navigator.of(context).pop();
//           },
//           child: const Text('取消'),
//         ),
//       ],
//     );
//   }
// }
