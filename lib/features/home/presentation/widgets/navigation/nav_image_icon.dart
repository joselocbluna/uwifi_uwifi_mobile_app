import 'package:flutter/material.dart';

class NavImageIcon extends StatelessWidget {
  final String imagePath;
  final double size;

  const NavImageIcon({required this.imagePath, this.size = 24.0, super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      imagePath,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
