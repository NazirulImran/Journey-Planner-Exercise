import 'package:flutter/material.dart';

Color colorFromHex(String? hexColor) {
  if (hexColor == null || hexColor.isEmpty){
    return Colors.grey;
  }

  hexColor = hexColor.replaceAll('#', '');

  if (hexColor.length == 6) {
    hexColor = 'FF$hexColor';
  }

  return Color(int.parse(hexColor, radix: 16));
}

Color getWalkingColor() {
  return Colors.grey;
}