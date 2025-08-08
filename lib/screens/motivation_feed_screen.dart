// lib/screens/motivation_feed_screen.dart
import 'package:flutter/material.dart';
import 'package:hemoku/models/post_model.dart';
import 'package:hemoku/screens/comment_screen.dart';
import 'package:hemoku/services/api_service.dart';
import 'package:hemoku/utils/app_colors.dart';
import 'package:hemoku/services/auth_service.dart';
import 'package:hemoku/utils/global_keys.dart';

class MotivationFeedScreen extends StatefulWidget {
  const MotivationFeedScreen({super.key});

  @override
  State<MotivationFeedScreen> createState() => _MotivationFeedScreenState();
}

class _MotivationFeedScreenState extends State<MotivationFeedScreen> {
  final ApiService _apiService = ApiService();
  final _postController = TextEditingController();
  
  bool _isPosting = false;
  List<Post> _posts = [];
  bool _isLoadingFeed = true;

  void _navigateToHome() {
    mainPageKey.currentState?.changeTab(0);
  }

  @override
  void initState() {
    super.initState();
    _refreshFeed();
  }

  // Fungsi untuk memuat ulang feed dari API
  Future<void> _refreshFeed() async {
    if (!_isLoadingFeed) {
      setState(() { _isLoadingFeed = true; });
    }
    try {
      final fetchedPosts = await _apiService.getFeedPosts();
      if (mounted) {
        setState(() {
          _posts = fetchedPosts;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) {
        setState(() { _isLoadingFeed = false; });
      }
    }
  }

  // Fungsi untuk mengirim postingan baru
  void _submitPost() async {
    if (_postController.text.trim().isEmpty) {
      return;
    }

    setState(() { _isPosting = true; });

    try {
      await _apiService.createPost(content: _postController.text);
      _postController.clear();
      _refreshFeed(); // Muat ulang feed untuk menampilkan postingan baru
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) {
        setState(() { _isPosting = false; });
      }
    }
  }

  // Fungsi untuk memberi atau membatalkan suka
  void _toggleLike(Post post) async {
    final postIndex = _posts.indexWhere((p) => p.id == post.id);
    if (postIndex == -1) return;

    final bool isCurrentlyLiked = post.isLiked;

    // Update UI langsung untuk respons cepat
    setState(() {
      _posts[postIndex].isLiked = !isCurrentlyLiked;
      if (_posts[postIndex].isLiked) {
        _posts[postIndex].likesCount++;
      } else {
        _posts[postIndex].likesCount--;
      }
    });

    // Kirim request ke API di latar belakang
    try {
      if (_posts[postIndex].isLiked) {
        await _apiService.likePost(post.id);
      } else {
        await _apiService.unlikePost(post.id);
      }
    } catch (e) {
      // Jika API gagal, kembalikan state UI ke semula
      setState(() {
        _posts[postIndex].isLiked = isCurrentlyLiked;
        if (isCurrentlyLiked) {
          _posts[postIndex].likesCount++;
        } else {
          _posts[postIndex].likesCount--;
        }
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  void _handleDeletePost(int postId) async {
    // Tampilkan dialog konfirmasi terlebih dahulu
    final bool? confirmDelete = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Postingan'),
        content: const Text('Apakah Anda yakin ingin menghapus postingan ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    // Jika pengguna menekan "Hapus"
    if (confirmDelete == true) {
      try {
        await _apiService.deletePost(postId);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Postingan berhasil dihapus.')));
        _refreshFeed(); // Muat ulang feed untuk menghilangkan postingan yang dihapus
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
        }
      }
    }
  }

  // --- FUNGSI BARU UNTUK MENAMPILKAN OPSI ---
  void _showPostOptions(BuildContext context, Post post) {
  showModalBottomSheet(
    context: context,
    builder: (context) {
      // --- TAMBAHKAN WIDGET INI ---
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewPadding.bottom,
        ),
        // -------------------------
        child: Wrap(
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Hapus Postingan', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.of(context).pop();
                _handleDeletePost(post.id);
              },
            ),
          ],
        ),
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
  return PopScope(
    canPop: false,
    onPopInvokedWithResult: (bool didPop, dynamic result) {
      if (didPop) return;
      _navigateToHome();
    },
    child: Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text('Feed Motivasi', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const Text('Tempat untuk semangat dan dukungan.\nKamu pasti bisa!', style: TextStyle(color: Colors.grey, fontSize: 16)),
              const SizedBox(height: 20),
              _buildCreatePostCard(),
              const SizedBox(height: 10),
              Expanded(
                child: _isLoadingFeed
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: _refreshFeed,
                        child: _posts.isEmpty
                            ? const Center(child: Text('Jadilah yang pertama untuk posting!'))
                            : ListView.builder(
                                physics: const AlwaysScrollableScrollPhysics(),
                                itemCount: _posts.length,
                                itemBuilder: (context, index) {
                                  return _postCard(post: _posts[index]);
                                },
                              ),
                      ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

  Widget _buildCreatePostCard() {
    final currentUser = AuthService.instance.currentUser;
    return Card(
      color: Colors.grey.shade100,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          children: [
            Row(
              children: [
                const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.person, color: AppColors.primaryRed)),
                const SizedBox(width: 12),
                Text(currentUser?.fullname ?? 'Pengguna', style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _postController,
              decoration: const InputDecoration.collapsed(
                hintText: 'Tulis ceritamu hari ini....',
              ),
              maxLines: 2,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                onPressed: _isPosting ? null : _submitPost,
                icon: _isPosting
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.send, color: AppColors.primaryRed),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET POST CARD YANG DIRAPIKAN ---
  Widget _postCard({required Post post}) {
    final bool isMyPost = post.author.id == AuthService.instance.currentUser?.id;

    return Card(
      color: Colors.grey.shade100,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(15, 5, 15, 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.sentiment_very_satisfied, color: Colors.orange)),
                const SizedBox(width: 12),
                Text(post.author.fullname, style: const TextStyle(fontWeight: FontWeight.bold)),
                const Spacer(),
                if (isMyPost)
                  IconButton(
                    icon: const Icon(Icons.more_horiz, color: Colors.grey),
                    onPressed: () => _showPostOptions(context, post),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 52.0, bottom: 10.0), // Padding agar lurus dengan nama
              child: Text(post.content),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 40.0), // Padding untuk baris aksi
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(
                      post.isLiked ? Icons.favorite : Icons.favorite_border,
                      color: AppColors.primaryRed,
                      size: 22,
                    ),
                    onPressed: () => _toggleLike(post),
                  ),
                  Text('${post.likesCount}'),
                  const SizedBox(width: 20),
                  InkWell(
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => CommentScreen(postId: post.id)))
                          .then((_) => _refreshFeed());
                    },
                    child: Row(
                      children: [
                        const Icon(Icons.chat_bubble_outline, color: AppColors.primaryRed, size: 22),
                        const SizedBox(width: 4),
                        Text('${post.commentsCount}'),
                      ],
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}