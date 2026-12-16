import 'package:flutter/material.dart';

import 'screens/classify_screen.dart';

void main() => runApp(const FlowerCameraApp());

class FlowerCameraApp extends StatelessWidget {
  const FlowerCameraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flower Camera',
      theme: ThemeData(colorSchemeSeed: Colors.pink),
      home: const ClassifyScreen(),
    );
  }
}
