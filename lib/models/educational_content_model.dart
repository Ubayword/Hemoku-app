// lib/models/educational_content_model.dart

import 'package:youtube_player_flutter/youtube_player_flutter.dart';

// Enum tidak berubah
enum ContentType { artikel, video, poster, unknown }

class EducationalContent {
  final int id;
  final String title;
  final String? content;
  final String? section;
  final String description;
  final ContentType type;
  final String? url;
  final String? imageUrl;
  final String fullUrl;

  EducationalContent({
    required this.id,
    required this.title,
    this.content,
    this.section,
    required this.description,
    required this.type,
    this.url,
    this.imageUrl,
    required this.fullUrl,
  });

  factory EducationalContent.fromJson(Map<String, dynamic> json) {
    ContentType type;
    String? imageUrl = json['image_url'];
    String fullUrl = json['url'] ?? '';
    const String baseStorageUrl = 'http://148.230.97.120/hemoku';

    switch (json['type']?.toLowerCase()) {
      case 'artikel':
        type = ContentType.artikel;
        // Buat URL lengkap untuk PDF
        String pdfUrl = json['url'];
          // Ambil nama file dari URL PDF, misal: "Pencegahan-Anemia.pdf"
          String pdfFileName = pdfUrl.split('/').last;
          // Hapus ekstensi .pdf
          String baseName = pdfFileName.replaceAll('.pdf', '');
          // Buat nama file thumbnail, misal: "kenali-anemia.png"
          String thumbnailFileName = '${baseName.toLowerCase()}.png';
          
          // --- PERBAIKAN DI SINI ---
          // Gabungkan menjadi URL thumbnail yang benar
          imageUrl = '$baseStorageUrl/storage/images/thumbnail-$thumbnailFileName';
          
          // Buat juga URL lengkap untuk membuka PDF
          fullUrl = baseStorageUrl + pdfUrl;
        break;
      case 'video':
         type = ContentType.video;
        // --- KEMBALIKAN LOGIKA THUMBNAIL YOUTUBE ---
        final videoId = YoutubePlayer.convertUrlToId(json['url'] ?? '');
        if (videoId != null && videoId.isNotEmpty) {
          imageUrl = 'https://i3.ytimg.com/vi/$videoId/hqdefault.jpg';
        }
        fullUrl = json['url'] ?? '';
        break;
      case 'poster':
        type = ContentType.poster;
        if (json['url'] != null) {
          imageUrl = baseStorageUrl + json['url'];
          fullUrl = imageUrl;
        }
        break;
      default:
        type = ContentType.unknown;
    }

    return EducationalContent(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      section: json['section'],
      description: json['description'] ?? '',
      type: type,
      url: json['url'],
      imageUrl: imageUrl,
      fullUrl: fullUrl,
    );
  }
}