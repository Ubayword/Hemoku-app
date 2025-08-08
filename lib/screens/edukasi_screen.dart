// lib/screens/edukasi_screen.dart
import 'package:flutter/material.dart';
import 'package:hemoku/models/educational_content_model.dart';
import 'package:hemoku/screens/pdf_viewer_screen.dart';
import 'package:hemoku/screens/video_player_screen.dart';
import 'package:hemoku/services/api_service.dart';
import 'package:hemoku/utils/app_colors.dart';
import 'package:hemoku/utils/global_keys.dart';
import 'package:hemoku/widgets/custom_header.dart';
import 'package:hemoku/services/auth_service.dart';
import 'package:hemoku/screens/image_viewer_screen.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class EdukasiScreen extends StatefulWidget {
  const EdukasiScreen({super.key});

  @override
  State<EdukasiScreen> createState() => _EdukasiScreenState();
}

class _EdukasiScreenState extends State<EdukasiScreen> {
  int _selectedTabIndex = 0;
  late Future<List<EducationalContent>> _contentFuture;
  List<EducationalContent> _allContents = [];

  @override
  void initState() {
    super.initState();
    _contentFuture = ApiService().getEducationalContents();
  }

  void _navigateToHome() {
    mainPageKey.currentState?.changeTab(0);
  }
  
  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop) return;
        _navigateToHome();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              CustomHeader(user: user),
              const SizedBox(height: 20),
              _buildTabBar(),
              const SizedBox(height: 20),
              Expanded(
                child: FutureBuilder<List<EducationalContent>>(
                  future: _contentFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    }
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text('Konten belum tersedia.'));
                    }
                    _allContents = snapshot.data!;
                    return SingleChildScrollView(
                      child: _buildFilteredContent(),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  // --- WIDGET-WIDGET PEMBANTU YANG SEBELUMNYA HILANG ---
  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.primaryRed,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          Expanded(child: _buildTabItem(icon: Icons.article, text: 'Artikel', index: 0)),
          Expanded(child: _buildTabItem(icon: Icons.play_circle_fill, text: 'Video', index: 1)),
          Expanded(child: _buildTabItem(icon: Icons.photo_library, text: 'Poster', index: 2)),
        ],
      ),
    );
  }

  Widget _buildTabItem({required IconData icon, required String text, required int index}) {
    final bool isSelected = _selectedTabIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTabIndex = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? AppColors.primaryRed : Colors.white),
            const SizedBox(width: 8),
            Text(text, style: TextStyle(color: isSelected ? AppColors.primaryRed : Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildFilteredContent() {
    ContentType selectedType;
    switch (_selectedTabIndex) {
      case 0: selectedType = ContentType.artikel; break;
      case 1: selectedType = ContentType.video; break;
      case 2: selectedType = ContentType.poster; break;
      default: return const SizedBox.shrink();
    }

    final filteredList = _allContents.where((content) => content.type == selectedType).toList();

    if (filteredList.isEmpty) {
      return Center(child: Padding(
        padding: const EdgeInsets.only(top: 50.0),
        child: Text('Konten ${selectedType.name} belum tersedia.'),
      ));
    }

    return Column(
      children: filteredList.map((content) {
         return _ContentCard(
          imageUrl: content.imageUrl,
          title: content.title,
          description: content.description,
          buttonText: content.type == ContentType.video ? 'Tonton' : 'Lihat',
          onTap: () {
            // --- PERBAIKAN DI SINI ---
            if (content.type == ContentType.video) {
              final videoId = YoutubePlayer.convertUrlToId(content.url ?? '');
              if (videoId != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => VideoPlayerScreen(
                      videoId: videoId, // Kirim videoId
                      title: content.title,
                    ),
                  ),
                );
              }
            } else if (content.type == ContentType.artikel) {
              // --- KEMBALIKAN LOGIKA KE PDFVIEWER ---
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PdfViewerScreen(
                    pdfUrl: content.fullUrl,
                    title: content.title,
                  ),
                ),
              );
            } else { // Untuk Poster
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ImageViewerScreen(
                    imageUrl: content.imageUrl!,
                    title: content.title,
                  ),
                ),
              );
            }
          },
        );
      }).toList(),
    );
  }
}

// Widget kustom untuk kartu konten
class _ContentCard extends StatelessWidget {
  final String? imageUrl; // Pastikan ini opsional
  final String title;
  final String description;
  final String buttonText;
  final VoidCallback onTap;

  const _ContentCard({
    this.imageUrl,
    required this.title,
    required this.description,
    required this.buttonText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Cek apakah ada gambar atau tidak
    final bool hasImage = imageUrl != null && imageUrl!.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 4,
        shadowColor: Colors.grey.withValues(alpha: 51),
        // Jika tidak ada gambar, gunakan widget ListTile yang lebih ringkas
        child: hasImage
            ? _buildCardWithImage(context) // Tampilan dengan gambar (untuk Video & Poster)
            : _buildCardWithoutImage(context), // Tampilan tanpa gambar (untuk Artikel)
      ),
    );
  }

  // Tampilan untuk konten DENGAN gambar
  Widget _buildCardWithImage(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.network(
          imageUrl!,
          fit: BoxFit.cover,
          height: 150,
          width: double.infinity,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const SizedBox(height: 150, child: Center(child: CircularProgressIndicator()));
          },
          errorBuilder: (context, error, stackTrace) {
            return const SizedBox(height: 150, child: Center(child: Icon(Icons.error_outline, color: Colors.red)));
          },
        ),
        _buildCardTextContent(context),
      ],
    );
  }

  // Tampilan untuk konten TANPA gambar
  Widget _buildCardWithoutImage(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0), // Beri sedikit padding atas
      child: ListTile(
        leading: const Icon(Icons.article_outlined, size: 40, color: AppColors.primaryRed),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
  
  // Konten teks yang dipakai bersama
  Widget _buildCardTextContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(description, style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 15),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryRed,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(buttonText, style: const TextStyle(color: Colors.white)),
                  const SizedBox(width: 5),
                  const Icon(Icons.arrow_forward, color: Colors.white, size: 16),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}