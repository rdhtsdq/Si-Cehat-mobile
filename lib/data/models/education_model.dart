import '../../core/utils/video_source_resolver.dart';

class EducationModel {
  final String id;
  final String title;
  final String type; // video, podcast, quiz, artikel, makanan
  final String duration;
  final String summary;
  final String contentBody;
  final String speakerOrSource;
  final String? videoUrl;
  final String? audioUrl;
  final String? mediaType;
  final String? imageUrl;
  final String? externalUrl;

  static const Set<String> _videoMediaTypes = {
    'video',
    'youtube',
    'vimeo',
    'mp4',
    'webm',
    'video_file',
    'direct',
    'direct_video',
    'file',
    'upload',
    'hls',
    'gdrive',
    'google_drive',
    'dailymotion',
    'loom',
    'external_video',
  };

  EducationModel({
    required this.id,
    required this.title,
    required this.type,
    required this.duration,
    required this.summary,
    required this.contentBody,
    this.speakerOrSource = 'Tim Edukasi Si Cehat',
    this.videoUrl,
    this.audioUrl,
    this.mediaType,
    this.imageUrl,
    this.externalUrl,
  });

  factory EducationModel.fromJson(Map<String, dynamic> json) {
    String type =
        (json['category'] ?? json['type'] ?? 'artikel').toString().toLowerCase();
    final vidUrl = (json['videoUrl'] ?? json['video_url'])?.toString().trim();
    final audUrl = (json['audioUrl'] ?? json['audio_url'])?.toString().trim();
    final rawMediaType =
        (json['mediaType'] ?? json['media_type'])?.toString().trim();
    final normalizedMediaType = rawMediaType?.toLowerCase();
    final rawImageUrl =
        (json['imageUrl'] ?? json['image_url'])?.toString().trim();
    final rawExternalUrl =
        (json['externalUrl'] ?? json['external_url'])?.toString().trim();

    if (type == 'podcast' ||
        normalizedMediaType == 'audio' ||
        normalizedMediaType == 'podcast' ||
        normalizedMediaType == 'spotify' ||
        (audUrl != null && audUrl.isNotEmpty)) {
      type = 'podcast';
    } else if (type == 'video' ||
        (normalizedMediaType != null &&
            _videoMediaTypes.contains(normalizedMediaType)) ||
        (vidUrl != null && vidUrl.isNotEmpty)) {
      type = 'video';
    }

    final readTime = json['readTimeMinutes'];
    final dur =
        readTime != null ? '$readTime Menit' : (json['duration'] ?? '3 Menit');

    return EducationModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? 'Materi Edukasi',
      type: type,
      duration: dur,
      summary: json['summary'] ?? '',
      contentBody: json['content'] ?? json['contentBody'] ?? '',
      speakerOrSource: json['speakerOrSource'] ?? 'Kemenkes RI & IDAI',
      videoUrl: (vidUrl != null && vidUrl.isNotEmpty) ? vidUrl : null,
      audioUrl: (audUrl != null && audUrl.isNotEmpty) ? audUrl : null,
      mediaType:
          (rawMediaType != null && rawMediaType.isNotEmpty) ? rawMediaType : null,
      imageUrl:
          (rawImageUrl != null && rawImageUrl.isNotEmpty) ? rawImageUrl : null,
      externalUrl: (rawExternalUrl != null && rawExternalUrl.isNotEmpty)
          ? rawExternalUrl
          : null,
    );
  }

  static String? extractYouTubeId(String? url) =>
      VideoSourceResolver.extractYouTubeId(url);

  String? get resolvedVideoUrl => VideoSourceResolver.resolveMediaUrl(videoUrl);

  String? get resolvedImageUrl => VideoSourceResolver.resolveMediaUrl(imageUrl);

  bool get hasExternalUrl =>
      externalUrl != null && externalUrl!.trim().isNotEmpty;

  ResolvedVideoSource get resolvedVideoSource => VideoSourceResolver.resolve(
        videoUrl: videoUrl,
        mediaType: mediaType,
        fallbackThumbnail: imageUrl,
      );

  String? get youtubeId => extractYouTubeId(videoUrl);

  String? get thumbnailUrl {
    final yId = youtubeId;
    if (yId != null) {
      return 'https://img.youtube.com/vi/$yId/hqdefault.jpg';
    }
    return resolvedImageUrl;
  }

  String? get youtubeThumbnailUrl => thumbnailUrl;

  String? get youtubeMaxResThumbnailUrl {
    final yId = youtubeId;
    if (yId != null) {
      return 'https://img.youtube.com/vi/$yId/maxresdefault.jpg';
    }
    return resolvedImageUrl;
  }

  bool get isYoutube => type == 'video' && youtubeId != null;
}

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    List<String> opts = [];
    if (json['options'] is List) {
      opts = (json['options'] as List).map((e) => e.toString()).toList();
    }

    int correct = 0;
    if (json['answer'] != null && opts.isNotEmpty) {
      final ans = json['answer'].toString();
      final idx = opts.indexOf(ans);
      if (idx != -1) correct = idx;
    } else if (json['correctIndex'] is int) {
      correct = json['correctIndex'];
    }

    return QuizQuestion(
      question: json['question'] ?? 'Pertanyaan Kuis',
      options: opts.isNotEmpty ? opts : ['Benar', 'Salah'],
      correctIndex: correct,
      explanation: json['explanation'] ??
          'Pilihan sehat menjaga kadar gula darah tetap stabil.',
    );
  }
}
