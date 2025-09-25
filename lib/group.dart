import 'package:chatapp/bottom.dart';
import 'package:flutter/material.dart';

class Group extends StatefulWidget {
  const Group({super.key});

  @override
  State<Group> createState() => _GroupState();
}

class _GroupState extends State<Group> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(55),
        child: ClipRRect(
          // borderRadius:  BorderRadius.vertical(
          //   bottom: Radius.circular(30),
          // ),
          child: AppBar(
            leading: IconButton(onPressed: (){
              Navigator.pushAndRemoveUntil(context,
                  MaterialPageRoute(builder: (builder)=>bottomNav()),
                  (route)=> false);

            }, icon: Icon(Icons.arrow_back_ios_new)),

            title: Text("Group"),
            flexibleSpace: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF136a8a), Color(0xFF267871)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          
        ],
      ),
    );
  }
}
