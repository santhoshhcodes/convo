// import 'package:flutter/material.dart';
//
// class Post extends StatefulWidget {
//   const Post({super.key});
//
//   @override
//   State<Post> createState() => _PostState();
// }
//
// class _PostState extends State<Post> {
//   @override
//   Widget build(BuildContext context) {
//     final width = MediaQuery.of(context).size.width;
//
//     return Scaffold(
//       appBar: PreferredSize(
//         preferredSize:  Size.fromHeight(55),
//         child: ClipRRect(
//           // borderRadius:  BorderRadius.vertical(
//           //   bottom: Radius.circular(30),
//           // ),
//           child: AppBar(
//             elevation: 0,
//             backgroundColor: Colors.transparent,
//             flexibleSpace: Container(
//               decoration:  BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [Color(0xFF136a8a), Color(0xFF267871)],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//               ),
//             ),
//             title:  Text(
//               "New Post",
//               style: TextStyle(
//                 color: Colors.white,
//
//
//               ),
//             ),
//
//           ),
//         ),
//       ),
//
//
//       body: Padding(
//         padding: EdgeInsets.all(width * 0.05),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Card(
//               elevation: 5,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(15),
//               ),
//               child: TextField(
//                 maxLines: 5,
//                 decoration: InputDecoration(
//                   hintText: "What's on your mind?",
//                   hintStyle: TextStyle(color: Colors.grey.shade600),
//                   border: InputBorder.none,
//                   contentPadding:  EdgeInsets.all(15),
//                 ),
//               ),
//             ),
//              SizedBox(height: 20),
//
//             OutlinedButton.icon(
//               style: OutlinedButton.styleFrom(
//                 side:  BorderSide(color: Color(0xFF136a8a)),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//               onPressed: () {},
//               icon:  Icon(Icons.image, color: Color(0xFF136a8a)),
//               label:  Text(
//                 "Add Image",
//                 style: TextStyle(color: Color(0xFF136a8a)),
//               ),
//             ),
//           ],
//         ),
//       ),
//
//       // Floating Post Button
//       floatingActionButton: FloatingActionButton.extended(
//         backgroundColor: const Color(0xFF136a8a),
//         icon: const Icon(Icons.send, color: Colors.white),
//         label: const Text(
//           "Post",
//           style: TextStyle(color: Colors.white),
//         ),
//         onPressed: () {
//
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text("Post submitted")),
//           );
//         },
//       ),
//     );
//   }
// }
