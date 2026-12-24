import 'dart:io';
import 'package:flutter/material.dart';

/// IO implementation: loads an existing local file path into [Image.file].
Widget? buildLocalFileAvatarImage({
  required String path,
  required double size,
  required IconData fallbackIcon,
}) {
  try {
    final file = File(path);
    if (file.existsSync()) {
      return Image.file(
        file,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (ctx, err, stack) => Icon(
          fallbackIcon,
          size: size * 0.58,
          color: const Color(0xFF424242),
        ),
      );
    }
  } catch (_) {}
  return null;
}
