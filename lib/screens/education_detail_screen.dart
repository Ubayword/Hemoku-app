// lib/screens/education_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:hemoku/models/educational_content_model.dart';

class EducationDetailScreen extends StatelessWidget {
  final EducationalContent content;

  const EducationDetailScreen({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(content.section ?? 'Edukasi'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Judul Utama
            Text(
              content.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            // Gambar Thumbnail
            if (content.imageUrl != null && content.imageUrl!.isNotEmpty) // Tampilkan gambar jika URL ada
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  content.imageUrl!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: 200,
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox(
                      height: 200,
                      child: Center(child: Icon(Icons.image_not_supported)),
                    );
                  },
                ),
              ),
            const SizedBox(height: 20),
            // Isi Konten
            Text(
              // Tampilkan konten, atau deskripsi jika konten utama null
              content.content ?? content.description,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}