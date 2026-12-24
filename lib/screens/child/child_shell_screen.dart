import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/child_theme.dart';

class ChildShellScreen extends ConsumerWidget {
  final int initialIndex;

  const ChildShellScreen({super.key, this.initialIndex = 0});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Theme(
      data: ChildTheme.themeData,
      child: const Scaffold(
        body: Center(
          child: Text('Mode Anak'),
        ),
      ),
    );
  }
}
