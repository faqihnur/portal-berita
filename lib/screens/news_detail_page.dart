import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import 'dart:async';

class NewsDetailPage extends StatefulWidget {
  final Map<String, dynamic> post;

  const NewsDetailPage({super.key, required this.post});

  @override
  State<NewsDetailPage> createState() => _NewsDetailPageState();
}

class _NewsDetailPageState extends State<NewsDetailPage> {
  final FirebaseService firebaseService = FirebaseService();
  final TextEditingController commentController = TextEditingController();
  List<Map<String, dynamic>> comments = [];
  bool isLoadingComments = true;
  bool isPostingComment = false;
  final Color accentColor = const Color(0xFFD32F2F);

  @override
  void initState() {
    super.initState();
    _loadComments();
  }
  
  Future<void> _loadComments() async {
    print("--- 1. MULAI LOAD COMMENTS ---");
    
    setState(() => isLoadingComments = true); 

    try {
      final postId = widget.post['id'] as String;
      print("--- 2. ID POSTINGAN: $postId ---");

      final data = await firebaseService.getComments(postId);
      
      print("--- 3. DATA DITERIMA DARI FIRESTORE ---");
      print("Jumlah Data: ${data.length}");
      if (data.isNotEmpty) {
        print("Contoh Data Pertama: ${data[0]}");
      } else {
        print("Data Kosong []");
      }

      if (mounted) {
        setState(() {
          comments = data;
          isLoadingComments = false;
        });
        print("--- 4. STATE BERHASIL DIUPDATE ---");
      }
    } catch (e) {
      print("--- ERROR SAAT LOAD COMMENTS: $e ---");
      
      if (mounted) {
        _showSnackBar("Gagal memuat komentar: $e");
        setState(() => isLoadingComments = false);
      }
    }
  }

  Future<void> _addComment() async {
    final body = commentController.text.trim();
    if (body.isEmpty) {
      _showSnackBar("Komentar tidak boleh kosong.");
      return;
    }
    
    setState(() => isPostingComment = true);
    final postId = widget.post['id'] as String;

    try {
      await firebaseService.addComment(postId, body).timeout(
        const Duration(seconds: 15),
      );

      commentController.clear();
      _showSnackBar("Komentar berhasil ditambahkan!");
      await _loadComments();

    } catch (e) {
      print("Error posting comment: $e");
      String errorMessage = e.toString().contains('login')
          ? "Gagal: Anda perlu login ulang."
          : "Gagal menambahkan komentar. Periksa koneksi internet.";
      _showSnackBar(errorMessage);
    } finally {
      setState(() => isPostingComment = false);
    }
  }

  String _formatDate(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) return "Tanggal tidak tersedia";
    try {
      // Handle Firestore Timestamp object
      if (rawDate.contains('Timestamp')) {
        return rawDate.split('(')[1].split(',')[0];
      }
      return rawDate.substring(0, 10);
    } catch (e) {
      return "Format tanggal salah";
    }
  }
  
  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
  // ----------------------------------------
  // END LOGIKA DATA KOMENTAR
  // ----------------------------------------


  @override
  Widget build(BuildContext context) {
    final String title = widget.post['title'] ?? "Detail Berita";
    final String body = widget.post['body'] ?? "Konten berita tidak dapat dimuat.";
    final String imageUrl = widget.post['image_url'] ?? "";
    final String date = _formatDate(widget.post['created_at']);
    final String author = widget.post['author'] ?? "Anonim";

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text("Detail Berita", style: TextStyle(color: accentColor, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (imageUrl.isNotEmpty) _buildHeaderImage(imageUrl),
                  const SizedBox(height: 15),
                  
                  _buildTitleAndMetadata(title, author, date),
                  
                  Divider(color: accentColor, thickness: 2, height: 30), 
                  
                  _buildBodyContent(body),
                  const SizedBox(height: 30),

                  _buildCommentSection(),
                ],
              ),
            ),
          ),

          // Footer: Form Tambah Komentar
          _buildCommentForm(),
        ],
      ),
    );
  }

  // --- WIDGET BUILDER UNTUK DETAIL (TIDAK BERUBAH) ---
  
  Widget _buildHeaderImage(String imageUrl) {
    // ... (widget buildHeaderImage)
    return Container(
      width: double.infinity,
      height: 220,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
      ),
      child: Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => 
            Container(
              color: Colors.grey.shade200,
              child: Center(child: Icon(Icons.image_not_supported, size: 60, color: Colors.grey.shade500)),
            ),
      ),
    );
  }

  Widget _buildTitleAndMetadata(String title, String author, String date) {
    // ... (widget buildTitleAndMetadata)
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 28, 
            fontWeight: FontWeight.w900,
            color: Colors.black,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Icon(Icons.person, size: 16, color: Colors.blue.shade700),
            const SizedBox(width: 5),
            Text(author, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.blue.shade700)), 
            const SizedBox(width: 15),
            const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
            const SizedBox(width: 5),
            Text(date, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
          ],
        ),
      ],
    );
  }
  
  Widget _buildBodyContent(String body) {
    // ... (widget buildBodyContent)
    return Text(
      body,
      textAlign: TextAlign.justify,
      style: TextStyle(
        fontSize: 17, 
        height: 1.8,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildCommentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Komentar",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: accentColor), 
        ),
        const SizedBox(height: 15),
        
        isLoadingComments
            ? Center(child: CircularProgressIndicator(color: accentColor))
            : comments.isEmpty
                ? const Text("Belum ada komentar.")
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: comments.length,
                    itemBuilder: (context, index) {
                      final comment = comments[index];
                      final String commenterName = comment['userName'] ?? "Pengguna";
                      final String commentBody = comment['body'] ?? "Isi Komentar Hilang";
                      final String commentDate = _formatDate(
                        comment['createdAt']?.toDate().toString(),
                      );
                      
                      return CommentTile(
                        name: commenterName,
                        body: commentBody,
                        date: commentDate,
                      );
                    },
                  ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildCommentForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: commentController,
              decoration: InputDecoration(
                hintText: "Tulis komentar Anda...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 10),
          isPostingComment
              ? CircularProgressIndicator(color: accentColor)
              : IconButton(
                  icon: Icon(Icons.send, color: accentColor),
                  // Panggil _addComment saat tombol diklik
                  onPressed: isPostingComment ? null : _addComment, 
                  tooltip: 'Kirim Komentar',
                ),
        ],
      ),
    );
  }
}

// Widget untuk menampilkan satu item komentar (CommentTile)
class CommentTile extends StatelessWidget {
  final String name;
  final String body;
  final String date;

  const CommentTile({
    super.key,
    required this.name,
    required this.body,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: Colors.blue.shade700,
            child: const Icon(Icons.person, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    Text(
                      date,
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(fontSize: 15, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}