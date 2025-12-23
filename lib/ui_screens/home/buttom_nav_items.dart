import 'package:flutter/material.dart';

class BottomNavItem extends BottomNavigationBarItem{
  BottomNavItem(String title,String imagePath):super(
      icon: ImageIcon(AssetImage(imagePath)),
      label: title,
  backgroundColor: Colors.white
  );

  BottomNavItem.icon(String title, IconData iconData)
      : super(
          icon: Icon(iconData),
          label: title,
          backgroundColor: Colors.white,
        );
}