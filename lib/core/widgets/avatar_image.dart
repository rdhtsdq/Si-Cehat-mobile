import 'dart:convert';
import 'package:flutter/material.dart';
import '../api/api_constants.dart';
import 'avatar_file_image_stub.dart'
    if (dart.library.io) 'avatar_file_image_io.dart';

class AvatarImage extends StatelessWidget {
  final String? avatarUrl;
  final double size;
  final IconData fallbackIcon;
  final Color backgroundColor;

  const AvatarImage({
    super.key,
    required this.avatarUrl,
    this.size = 96,
    this.fallbackIcon = Icons.person,
    this.backgroundColor = const Color(0xFFD6D6D6),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    final url = avatarUrl?.trim();
    if (url == null || url.isEmpty) {
      return Icon(fallbackIcon, size: size * 0.58, color: const Color(0xFF424242));
    }

    // 1. Asset Image
    if (url.startsWith('assets/')) {
      return Image.asset(url, width: size, height: size, fit: BoxFit.cover);
    }

    // 2. Base64 Data URL or string
    if (url.startsWith('data:image')) {
      try {
        final commaIdx = url.indexOf(',');
        final base64Str = commaIdx != -1 ? url.substring(commaIdx + 1) : url;
        return Image.memory(
          base64Decode(base64Str),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (ctx, err, stack) => Icon(
            fallbackIcon,
            size: size * 0.58,
            color: const Color(0xFF424242),
          ),
        );
      } catch (_) {}
    }

    // 3. Local file path (IO platforms only; skipped cleanly on Web)
    if (!url.startsWith('http') && !url.startsWith('blob:')) {
      final localFileWidget = buildLocalFileAvatarImage(
        path: url,
        size: size,
        fallbackIcon: fallbackIcon,
      );
      if (localFileWidget != null) {
        return localFileWidget;
      }
    }

    // 4. Remote HTTP URL or browser blob: URL
    final fullUrl = (url.startsWith('http') || url.startsWith('blob:'))
        ? url
        : '${ApiConstants.baseUrl}$url';
    return Image.network(
      fullUrl,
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
}
