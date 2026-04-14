import 'package:flutter/material.dart';


class GameInfo {
  late final String title;
  late final String description;
  late final IconData icon;
  late final Color color;
  late final Widget page;


  GameInfo({required this.title, required this.description,  required this.icon, required this.color, required this.page});
}