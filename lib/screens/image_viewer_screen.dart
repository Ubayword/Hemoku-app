// lib/screens/image_viewer_screen.dart
import 'package:flutter/material.dart';

class ImageViewerScreen extends StatelessWidget {
  final String imageUrl;
  final String title;

  const ImageViewerScreen({
    super.key,
    required this.imageUrl,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      // Gunakan background hitam untuk kontras yang lebih baik
      backgroundColor: Colors.black,
      body: Center(
        // InteractiveViewer adalah widget bawaan Flutter untuk zoom dan pan
        child: InteractiveViewer(
          panEnabled: true, // Izinkan geser
          minScale: 0.5,
          maxScale: 4.0,
          child: Image.network(
            imageUrl,
            // Tampilkan loading spinner saat gambar dimuat
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return const Center(child: CircularProgressIndicator());
            },
            // Tampilkan error jika gambar gagal dimuat
            errorBuilder: (context, error, stackTrace) {
              return const Center(child: Icon(Icons.error, color: Colors.red));
            },
          ),
        ),
      ),
    );
  }
}