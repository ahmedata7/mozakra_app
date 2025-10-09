import 'package:flutter/material.dart';
import 'package:mozakra_app/ui_screens/home/home_screen.dart';

class LoginScreen extends StatelessWidget {
 static const String routeName = "login-screen";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        titleSpacing:1,
        title:Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(onPressed: (){

            }, icon: Icon(Icons.notifications),
            ),
            IconButton(onPressed: (){

            }, icon: Icon(Icons.account_circle_rounded),
            ),
          ],
        ) ,
      ),
      body:Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 70.0,bottom: 30),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset("assets/images/Frame 2.png"),
              ],
            ),
          ),
          Column(
            children: [
          Padding(
            padding: const EdgeInsets.only(top: 8.0,left: 8.0,bottom: 2.0,right: 8.0),
            child: Container(
              color: Color(0xFF81D4FA),
              child: TextField(
              decoration: InputDecoration(
              enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.black54, width: 2.0),
              ),
              hintText: 'Email',
              hintStyle: TextStyle(
                color: Colors.black45
              ),
              prefixIcon: Icon(Icons.mail_outline),
              ),
              ),
            ),
          ),
              Padding(
                padding: const EdgeInsets.only(top: 8.0,left: 8.0,bottom: 2.0,right: 8.0),
                child: Container(
                  color: Color(0xFF81D4FA),
                  child: TextField(
                    decoration:
                    InputDecoration(
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.black54, width: 2.0),
                      ),
                      hintText: 'Password',
                      prefixIcon: Icon(Icons.password_outlined),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20,), 
              ElevatedButton(onPressed: (){
                Navigator.pushReplacementNamed(context, HomeScreen.routeName);
              }, child: Text("login",
                style: TextStyle(fontSize: 25,
                    fontWeight: FontWeight.w700,
                    color: Colors.black
                ),),
                style:
               ElevatedButton.styleFrom(
                 backgroundColor: Color(0xFF0288D1),
                 padding: EdgeInsetsGeometry.symmetric(vertical: 10,horizontal: 60),
                 shape: RoundedRectangleBorder(borderRadius: BorderRadiusGeometry.circular(15))
               ),
              )
            ],
          ),
        ],
      ),
    );

  }
}
