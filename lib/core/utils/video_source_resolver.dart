import '../api/api_constants.dart';

enum VideoSourceKind {
  youtube,
  directVideo,
  vimeo,
  googleDrive,
  dailymotion,
  loom,
  webEmbed,
  invalid,
}

class ResolvedVideoSource {
  final VideoSourceKind kind;
  final String originalUrl;
  final String playbackUrl;
  final String externalUrl;
  final String? youtubeId;
  final String? thumbnailUrl;

  const ResolvedVideoSource({
    required this.kind,
    required this.originalUrl,
    required this.playbackUrl,
    required this.externalUrl,
    this.youtubeId,
    this.thumbnailUrl,
  });

  bool get isValid => kind != VideoSourceKind.invalid && playbackUrl.isNotEmpty;
  bool get isYouTube => kind == VideoSourceKind.youtube;
  bool get isDirectVideo => kind == VideoSourceKind.directVideo;
  bool get supportsSeek =>
      isDirectVideo || isYouTube || kind == VideoSourceKind.vimeo;

  String get badgeLabel {
    switch (kind) {
      case VideoSourceKind.youtube:
        return 'YouTube Video';
      case VideoSourceKind.vimeo:
        return 'Vimeo Video';
      case VideoSourceKind.googleDrive:
        return 'Google Drive';
      case VideoSourceKind.dailymotion:
        return 'Dailymotion';
      case VideoSourceKind.loom:
        return 'Loom Video';
      case VideoSourceKind.directVideo:
      case VideoSourceKind.webEmbed:
      case VideoSourceKind.invalid:
        return 'Video Edukasi';
    }
  }

  String get loadingLabel {
    switch (kind) {
      case VideoSourceKind.youtube:
        return 'Menghubungkan ke YouTube...';
      case VideoSourceKind.vimeo:
        return 'Menghubungkan ke Vimeo...';
      case VideoSourceKind.googleDrive:
        return 'Memuat video Google Drive...';
      case VideoSourceKind.dailymotion:
        return 'Menghubungkan ke Dailymotion...';
      case VideoSourceKind.loom:
        return 'Menghubungkan ke Loom...';
      case VideoSourceKind.directVideo:
      case VideoSourceKind.webEmbed:
      case VideoSourceKind.invalid:
        return 'Memuat video...';
    }
  }

  String get externalActionLabel {
    switch (kind) {
      case VideoSourceKind.youtube:
        return 'Buka YouTube';
      case VideoSourceKind.vimeo:
        return 'Buka Vimeo';
      case VideoSourceKind.googleDrive:
        return 'Buka Drive';
      case VideoSourceKind.dailymotion:
      case VideoSourceKind.loom:
      case VideoSourceKind.directVideo:
      case VideoSourceKind.webEmbed:
      case VideoSourceKind.invalid:
        return 'Buka Video';
    }
  }

  String get externalErrorActionLabel =>
      isYouTube ? 'Buka di YouTube' : 'Buka di Browser';
}

class VideoSourceResolver {
  static const List<String> _directVideoExtensions = [
    '.mp4',
    '.webm',
    '.ogg',
    '.ogv',
    '.mov',
    '.m4v',
    '.m3u8',
    '.mpd',
  ];

  static const Set<String> _directMediaTypes = {
    'mp4',
    'webm',
    'video_file',
    'direct',
    'direct_video',
    'file',
    'upload',
    'hls',
  };

  static String? resolveMediaUrl(String? rawUrl) {
    if (rawUrl == null) return null;
    final clean = rawUrl.trim();
    if (clean.isEmpty) return null;
    if (clean.startsWith('http://') ||
        clean.startsWith('https://') ||
        clean.startsWith('data:') ||
        clean.startsWith('blob:')) {
      return clean;
    }
    if (clean.startsWith('//')) {
      return 'https:$clean';
    }
    if (clean.startsWith('/')) {
      return '${ApiConstants.baseUrl}$clean';
    }
    return clean;
  }

  static String? extractYouTubeId(String? url) {
    if (url == null || url.trim().isEmpty) return null;
    final clean = url.trim();

    if (RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(clean)) {
      return clean;
    }

    final regExp = RegExp(
      r'(?:https?:\/\/)?(?:www\.|m\.)?(?:youtube(?:-nocookie)?\.com\/(?:watch\?(?:.*&)?v=|embed\/|v\/|shorts\/|live\/)|youtu\.be\/)([a-zA-Z0-9_-]{11})',
      caseSensitive: false,
    );
    final match = regExp.firstMatch(clean);
    if (match != null && match.groupCount >= 1) {
      return match.group(1);
    }

    try {
      final uri = Uri.tryParse(clean);
      if (uri != null &&
          (uri.host.toLowerCase().contains('youtube.com') ||
              uri.host.toLowerCase().contains('youtu.be')) &&
          uri.queryParameters.containsKey('v')) {
        final v = uri.queryParameters['v'];
        if (v != null && RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(v)) {
          return v;
        }
      }
    } catch (_) {}

    return null;
  }

  static String? extractVimeoId(String url) {
    final match = RegExp(
      r'(?:https?:\/\/)?(?:www\.|player\.)?vimeo\.com\/(?:video\/|channels\/[^\/]+\/|groups\/[^\/]+\/videos\/|album\/\d+\/video\/)?(\d+)',
      caseSensitive: false,
    ).firstMatch(url);
    return match?.group(1);
  }

  static String? extractGoogleDriveId(String url) {
    final fileMatch = RegExp(
      r'drive\.google\.com\/file\/d\/([a-zA-Z0-9_-]+)',
      caseSensitive: false,
    ).firstMatch(url);
    if (fileMatch != null) return fileMatch.group(1);

    final uri = Uri.tryParse(url);
    if (uri != null && uri.host.toLowerCase().contains('drive.google.com')) {
      final id = uri.queryParameters['id'];
      if (id != null && id.isNotEmpty) return id;
    }
    return null;
  }

  static String? extractDailymotionId(String url) {
    final match = RegExp(
      r'(?:dailymotion\.com\/(?:embed\/)?video\/|dai\.ly\/)([a-zA-Z0-9]+)',
      caseSensitive: false,
    ).firstMatch(url);
    return match?.group(1);
  }

  static String? extractLoomId(String url) {
    final match = RegExp(
      r'loom\.com\/(?:share|embed)\/([a-zA-Z0-9]+)',
      caseSensitive: false,
    ).firstMatch(url);
    return match?.group(1);
  }

  static bool isDirectVideoUrl(String url, {String? mediaType}) {
    final normalizedType = mediaType?.trim().toLowerCase();
    if (normalizedType != null && _directMediaTypes.contains(normalizedType)) {
      return true;
    }
    final uri = Uri.tryParse(url);
    final pathLower = (uri?.path ?? url).toLowerCase();
    return _directVideoExtensions.any(pathLower.endsWith);
  }

  static ResolvedVideoSource resolve({
    required String? videoUrl,
    String? explicitYouTubeId,
    String? mediaType,
    String? fallbackThumbnail,
  }) {
    final resolvedFallbackThumb = resolveMediaUrl(fallbackThumbnail);
    final raw = videoUrl?.trim() ?? '';

    final ytId = (explicitYouTubeId != null && explicitYouTubeId.trim().isNotEmpty)
        ? explicitYouTubeId.trim()
        : extractYouTubeId(raw);
    if (ytId != null) {
      return ResolvedVideoSource(
        kind: VideoSourceKind.youtube,
        originalUrl: raw,
        playbackUrl:
            'https://www.youtube-nocookie.com/embed/$ytId?autoplay=1&playsinline=1&rel=0&modestbranding=1&enablejsapi=1',
        externalUrl: 'https://www.youtube.com/watch?v=$ytId',
        youtubeId: ytId,
        thumbnailUrl: 'https://img.youtube.com/vi/$ytId/hqdefault.jpg',
      );
    }

    final resolvedUrl = resolveMediaUrl(raw);
    if (resolvedUrl == null || resolvedUrl.isEmpty) {
      return ResolvedVideoSource(
        kind: VideoSourceKind.invalid,
        originalUrl: raw,
        playbackUrl: '',
        externalUrl: '',
        thumbnailUrl: resolvedFallbackThumb,
      );
    }

    final uri = Uri.tryParse(resolvedUrl);
    final isHttpLike = uri != null &&
        (uri.scheme == 'http' ||
            uri.scheme == 'https' ||
            uri.scheme == 'blob' ||
            uri.scheme == 'data');
    if (!isHttpLike) {
      return ResolvedVideoSource(
        kind: VideoSourceKind.invalid,
        originalUrl: raw,
        playbackUrl: '',
        externalUrl: '',
        thumbnailUrl: resolvedFallbackThumb,
      );
    }

    if (isDirectVideoUrl(resolvedUrl, mediaType: mediaType)) {
      return ResolvedVideoSource(
        kind: VideoSourceKind.directVideo,
        originalUrl: raw,
        playbackUrl: resolvedUrl,
        externalUrl: resolvedUrl,
        thumbnailUrl: resolvedFallbackThumb,
      );
    }

    final vimeoId = extractVimeoId(resolvedUrl);
    if (vimeoId != null) {
      return ResolvedVideoSource(
        kind: VideoSourceKind.vimeo,
        originalUrl: raw,
        playbackUrl: 'https://player.vimeo.com/video/$vimeoId?autoplay=1',
        externalUrl: resolvedUrl,
        thumbnailUrl: resolvedFallbackThumb,
      );
    }

    final driveId = extractGoogleDriveId(resolvedUrl);
    if (driveId != null) {
      return ResolvedVideoSource(
        kind: VideoSourceKind.googleDrive,
        originalUrl: raw,
        playbackUrl: 'https://drive.google.com/file/d/$driveId/preview',
        externalUrl: resolvedUrl,
        thumbnailUrl: resolvedFallbackThumb,
      );
    }

    final dmId = extractDailymotionId(resolvedUrl);
    if (dmId != null) {
      return ResolvedVideoSource(
        kind: VideoSourceKind.dailymotion,
        originalUrl: raw,
        playbackUrl: 'https://www.dailymotion.com/embed/video/$dmId?autoplay=1',
        externalUrl: resolvedUrl,
        thumbnailUrl: resolvedFallbackThumb,
      );
    }

    final loomId = extractLoomId(resolvedUrl);
    if (loomId != null) {
      return ResolvedVideoSource(
        kind: VideoSourceKind.loom,
        originalUrl: raw,
        playbackUrl: 'https://www.loom.com/embed/$loomId?autoplay=1',
        externalUrl: resolvedUrl,
        thumbnailUrl: resolvedFallbackThumb,
      );
    }

    return ResolvedVideoSource(
      kind: VideoSourceKind.webEmbed,
      originalUrl: raw,
      playbackUrl: resolvedUrl,
      externalUrl: resolvedUrl,
      thumbnailUrl: resolvedFallbackThumb,
    );
  }
}
