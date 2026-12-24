import 'package:flutter/material.dart';

class StoryLibraryScreen extends StatelessWidget {
  const StoryLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buku Cerita')),
      body: const Center(child: Text('Buku Cerita')),
    );
  }
}
