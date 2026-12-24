import 'package:flutter/material.dart';

class NutritionGardenScreen extends StatelessWidget {
  final int initialTab;
  const NutritionGardenScreen({super.key, this.initialTab = 0});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kebun Gizi')),
      body: const Center(child: Text('Kebun Gizi')),
    );
  }
}
