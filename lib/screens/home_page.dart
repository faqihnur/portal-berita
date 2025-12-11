import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import 'news_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FirebaseService firebaseService = FirebaseService();
  List<Map<String, dynamic>> posts = [];
  bool isLoading = true;
  String? errorLoadingMessage;
  String userDisplayName = "";

  // Warna utama yang digunakan
  final Color primaryColor = const Color(0xFFD32F2F);

  @override
  void initState() {
    super.initState();
    _getUserInfo();
    _loadPosts();
  }

  void _getUserInfo() {
    final user = firebaseService.getCurrentUser();
    if (user != null) {
      setState(() {
        userDisplayName = user.displayName ?? user.email ?? "Pengguna";
      });
    }
  }

  Future<void> _loadPosts() async {
    try {
      final data = await firebaseService.getPosts();
      setState(() {
        posts = data;
        isLoading = false;
        errorLoadingMessage = null;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        errorLoadingMessage = e.toString().contains(':') 
          ? e.toString().split(':').last.trim()
          : "Gagal memuat berita. Periksa koneksi internet.";
      });
      if (mounted && errorLoadingMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorLoadingMessage!)),
        );
      }
    }
  }

  String _formatDate(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) return "Tanggal tidak tersedia";
    try {
      return rawDate.substring(0, 10);
    } catch (e) {
      return "Format tanggal salah";
    }
  }

  void _showAddPostDialog() {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();
    final imageUrlController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Tambah Berita Baru"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul Berita',
                  hintText: 'Masukkan judul berita',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: bodyController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Konten Berita',
                  hintText: 'Masukkan konten berita',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: imageUrlController,
                decoration: const InputDecoration(
                  labelText: 'URL Gambar',
                  hintText: 'Masukkan URL gambar berita',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.isEmpty || bodyController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Judul dan konten wajib diisi!")),
                );
                return;
              }

              try {
                final user = firebaseService.getCurrentUser();
                if (user == null) {
                  throw Exception("User tidak terautentikasi");
                }

                final newPost = {
                  'title': titleController.text,
                  'body': bodyController.text,
                  'image_url': imageUrlController.text,
                  'author': userDisplayName,
                  'authorId': user.uid,
                  'createdAt': DateTime.now(),
                };

                await firebaseService.addPost(newPost);

                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Berita berhasil ditambahkan!"),
                      backgroundColor: Colors.green,
                    ),
                  );
                  _loadPosts();
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Error: $e")),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
            ),
            child: const Text(
              "Simpan Berita",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff6f7fb),
      appBar: AppBar(
        elevation: 1, 
        backgroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: primaryColor, width: 3)),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Portal Berita",
              style: TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.w900,
                fontSize: 24,
              ),
            ),
            Text(
              "Halo, $userDisplayName",
              style: TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: primaryColor),
            onPressed: _loadPosts,
            tooltip: 'Refresh Berita',
          ),
          IconButton(
            icon: Icon(Icons.person, color: primaryColor),
            onPressed: () {
              Navigator.pushNamed(context, '/profile');
            },
            tooltip: 'Profil',
          ),
          IconButton(
            icon: Icon(Icons.exit_to_app, color: Colors.blueGrey),
            onPressed: () async {
              await firebaseService.logout();
              if (mounted) {
                Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
              }
            },
            tooltip: 'Logout',
          ),
        ],
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFD32F2F)))
          : errorLoadingMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.cloud_off, size: 50, color: primaryColor),
                        const SizedBox(height: 10),
                        Text(
                          errorLoadingMessage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, color: primaryColor),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _loadPosts, 
                          style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
                          child: const Text("Coba Lagi", style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                )
              : posts.isEmpty
                ? const Center(
                      child: Text(
                        "Belum ada berita yang tersedia saat ini.",
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemCount: posts.length,
                    itemBuilder: (context, index) {
                      final post = posts[index];

                      final String title = post['title'] ?? "Tanpa Judul";
                      final String body = post['body'] ?? "Konten tidak tersedia."; 
                      final String imageUrl = post['image_url'] ?? ""; 
                      final String date = _formatDate(post['created_at']);
                      final String author = post['author'] ?? "Anonim";

                      return NewsCard(
                        title: title,
                        body: body, 
                        imageUrl: imageUrl,
                        date: date,
                        author: author,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => NewsDetailPage(post: post),
                            ),
                          );
                        },
                      );
                    },
                  ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddPostDialog,
        backgroundColor: primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

// Widget terpisah untuk tampilan setiap item berita (NewsCard)
class NewsCard extends StatelessWidget {
  final String title;
  final String body;
  final String imageUrl;
  final String date;
  final String author;
  final VoidCallback onTap;

  const NewsCard({
    super.key,
    required this.title,
    required this.body,
    required this.imageUrl,
    required this.date,
    required this.author,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8), // Sedikit lebih kotak
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2), // Bayangan lebih halus
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // **GAMBAR (KIRI)**
            SizedBox(
              width: 100,
              height: 80,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => 
                            Container(
                              color: Colors.grey.shade300,
                              child: Center(
                                child: Icon(Icons.photo_camera, size: 30, color: Colors.grey.shade600),
                              ),
                            ),
                      )
                    : Container(
                        color: Colors.grey.shade200,
                        child: Center(
                          child: Icon(Icons.article, size: 30, color: Colors.grey.shade500),
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 12),

            // **TEKS (KANAN)**
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800, // Lebih tebal
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    body,
                    maxLines: 2, 
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  // Metadata Penulis dan Tanggal (Gaya Media)
                  Row(
                    children: [
                      Icon(Icons.person, size: 12, color: Colors.blue.shade700),
                      const SizedBox(width: 4),
                      Text(
                        author,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.blue.shade700, // Penulis warna Biru
                        ),
                      ),
                      const SizedBox(width: 10),
                      Icon(Icons.calendar_today, size: 10, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text(
                        date,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}