import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:developer';

class FirebaseService {
  // Firebase instances
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Firebase Config (dari user request)
  static const String apiKey = "AIzaSyB92sh-4MriIQwPm718iDNL2bqv3iqe1Ak";
  static const String authDomain = "bcs-881fc.firebaseapp.com";
  static const String projectId = "bcs-881fc";
  static const String storageBucket = "bcs-881fc.firebasestorage.app";
  static const String messagingSenderId = "42451007858";
  static const String appId = "1:42451007858:web:ba706d8aeeee723bd105eb";
  static const String measurementId = "G-EYE537S6SF";

  /// ---------------------------
  /// Save User Info Locally
  /// ---------------------------
  Future<void> _saveUserInfo(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_id', user.uid);
    await prefs.setString('user_email', user.email ?? '');
    log("User info saved locally.");
  }

  /// ---------------------------
  /// Get Saved User ID
  /// ---------------------------
  Future<String?> _getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_id');
  }

  /// ---------------------------
  /// LOGIN WITH EMAIL & PASSWORD
  /// ---------------------------
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      log('Attempting login with email: $email');

      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user != null) {
        await _saveUserInfo(user);
        log('Login successful. User: ${user.email}');
        return {
          'success': true,
          'user': user,
          'uid': user.uid,
          'email': user.email,
        };
      } else {
        throw Exception("Login gagal: User tidak ditemukan.");
      }
    } on FirebaseAuthException catch (e) {
      log('Firebase Auth Error: ${e.code} - ${e.message}');
      String errorMessage = _getAuthErrorMessage(e.code);
      throw Exception(errorMessage);
    } catch (e) {
      log('Login Error: $e');
      throw Exception("Login gagal: ${e.toString()}");
    }
  }

  /// ---------------------------
  /// REGISTER NEW USER
  /// ---------------------------
  Future<Map<String, dynamic>> register(
    String email,
    String password,
    String displayName,
  ) async {
    try {
      log('Attempting to register new user: $email');

      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user != null) {
        // Update display name
        await user.updateDisplayName(displayName);

        // Save user info locally
        await _saveUserInfo(user);

        // Save user data to Firestore
        await _firestore.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'email': email,
          'displayName': displayName,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });

        log('Registration successful. User: ${user.email}');
        return {
          'success': true,
          'user': user,
          'uid': user.uid,
          'email': user.email,
        };
      } else {
        throw Exception("Registrasi gagal: User tidak ditemukan.");
      }
    } on FirebaseAuthException catch (e) {
      log('Firebase Auth Error: ${e.code} - ${e.message}');
      String errorMessage = _getAuthErrorMessage(e.code);
      throw Exception(errorMessage);
    } catch (e) {
      log('Register Error: $e');
      throw Exception("Registrasi gagal: ${e.toString()}");
    }
  }

  /// ---------------------------
  /// GET CURRENT USER
  /// ---------------------------
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  /// ---------------------------
  /// GET POSTS FROM FIRESTORE (PUBLIC)
  /// ---------------------------
  Future<List<Map<String, dynamic>>> getPosts() async {
    try {
      log('Fetching posts from Firestore...');

      final QuerySnapshot snapshot = await _firestore
          .collection('posts')
          .orderBy('createdAt', descending: true)
          .get();

      final List<Map<String, dynamic>> posts = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          ...data,
          'id': doc.id, // Include document ID
        };
      }).toList();

      log('Successfully fetched ${posts.length} posts');
      return posts;
    } catch (e) {
      log('Error fetching posts: $e');
      throw Exception("Gagal memuat berita: ${e.toString()}");
    }
  }

  /// ---------------------------
  /// GET POST BY ID
  /// ---------------------------
  Future<Map<String, dynamic>> getPostById(String postId) async {
    try {
      log('Fetching post with ID: $postId');

      final DocumentSnapshot doc =
          await _firestore.collection('posts').doc(postId).get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          ...data,
          'id': doc.id,
        };
      } else {
        throw Exception("Post tidak ditemukan.");
      }
    } catch (e) {
      log('Error fetching post: $e');
      throw Exception("Gagal memuat detail berita: ${e.toString()}");
    }
  }

  /// ---------------------------
  /// GET COMMENTS FOR A POST
  /// ---------------------------
  Future<List<Map<String, dynamic>>> getComments(String postId) async {
    try {
      log('Fetching comments for post: $postId');

      final QuerySnapshot snapshot = await _firestore
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .orderBy('createdAt', descending: false)
          .get();

      final List<Map<String, dynamic>> comments =
          snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          ...data,
          'id': doc.id,
        };
      }).toList();

      log('Successfully fetched ${comments.length} comments');
      return comments;
    } catch (e) {
      log('Error fetching comments: $e');
      throw Exception("Gagal memuat komentar: ${e.toString()}");
    }
  }

  /// ---------------------------
  /// ADD COMMENT TO POST (Authorized)
  /// ---------------------------
  Future<Map<String, dynamic>> addComment(
    String postId,
    String commentBody,
  ) async {
    try {
      final userId = await _getUserId();
      if (userId == null) {
        throw Exception("Anda harus login untuk menambahkan komentar.");
      }

      log('Adding comment to post: $postId');

      final user = _auth.currentUser;
      if (user == null) {
        throw Exception("User tidak ditemukan. Silakan login kembali.");
      }

      // Get user info from Firestore for display name
      final userDoc =
          await _firestore.collection('users').doc(userId).get();
      final userName =
          user.displayName ?? userDoc['displayName'] ?? user.email ?? 'Anonim';

      // Add comment to Firestore
      final docRef = await _firestore
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .add({
        'body': commentBody,
        'userId': userId,
        'userName': userName,
        'userEmail': user.email,
        'createdAt': FieldValue.serverTimestamp(),
      });

      log('Comment added successfully');
      return {
        'success': true,
        'commentId': docRef.id,
        'message': 'Komentar berhasil ditambahkan.',
      };
    } catch (e) {
      log('Error adding comment: $e');
      throw Exception("Gagal menambahkan komentar: ${e.toString()}");
    }
  }

  /// ---------------------------
  /// DELETE COMMENT (Only by author)
  /// ---------------------------
  Future<void> deleteComment(String postId, String commentId) async {
    try {
      final userId = await _getUserId();
      if (userId == null) {
        throw Exception("Anda harus login untuk menghapus komentar.");
      }

      log('Deleting comment: $commentId from post: $postId');

      // Get comment to check ownership
      final commentDoc = await _firestore
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .doc(commentId)
          .get();

      if (!commentDoc.exists) {
        throw Exception("Komentar tidak ditemukan.");
      }

      final data = commentDoc.data() as Map<String, dynamic>;
      if (data['userId'] != userId) {
        throw Exception("Anda hanya bisa menghapus komentar Anda sendiri.");
      }

      // Delete comment
      await _firestore
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .doc(commentId)
          .delete();

      log('Comment deleted successfully');
    } catch (e) {
      log('Error deleting comment: $e');
      throw Exception("Gagal menghapus komentar: ${e.toString()}");
    }
  }

  /// ---------------------------
  /// ADD NEW POST (Create)
  /// ---------------------------
  Future<String> addPost(Map<String, dynamic> postData) async {
    try {
      final userId = await _getUserId();
      if (userId == null) {
        throw Exception("Anda harus login untuk membuat berita.");
      }

      log('Adding new post...');

      final docRef = await _firestore.collection('posts').add({
        ...postData,
        'authorId': userId,
        'createdAt': FieldValue.serverTimestamp(),
      });

      log('Post added successfully with ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      log('Error adding post: $e');
      throw Exception("Gagal menambahkan berita: ${e.toString()}");
    }
  }

  /// ---------------------------
  /// UPDATE POST (Update)
  /// ---------------------------
  Future<void> updatePost(String postId, Map<String, dynamic> postData) async {
    try {
      final userId = await _getUserId();
      if (userId == null) {
        throw Exception("Anda harus login untuk mengupdate berita.");
      }

      log('Updating post: $postId');

      // Check ownership
      final postDoc =
          await _firestore.collection('posts').doc(postId).get();

      if (!postDoc.exists) {
        throw Exception("Berita tidak ditemukan.");
      }

      final data = postDoc.data() as Map<String, dynamic>;
      if (data['authorId'] != userId) {
        throw Exception("Anda hanya bisa mengupdate berita Anda sendiri.");
      }

      // Update post
      await _firestore.collection('posts').doc(postId).update({
        ...postData,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      log('Post updated successfully');
    } catch (e) {
      log('Error updating post: $e');
      throw Exception("Gagal memperbarui berita: ${e.toString()}");
    }
  }

  /// ---------------------------
  /// DELETE POST (Delete)
  /// ---------------------------
  Future<void> deletePost(String postId) async {
    try {
      final userId = await _getUserId();
      if (userId == null) {
        throw Exception("Anda harus login untuk menghapus berita.");
      }

      log('Deleting post: $postId');

      // Check ownership
      final postDoc =
          await _firestore.collection('posts').doc(postId).get();

      if (!postDoc.exists) {
        throw Exception("Berita tidak ditemukan.");
      }

      final data = postDoc.data() as Map<String, dynamic>;
      if (data['authorId'] != userId) {
        throw Exception("Anda hanya bisa menghapus berita Anda sendiri.");
      }

      // Delete all comments first
      final commentsSnapshot = await _firestore
          .collection('posts')
          .doc(postId)
          .collection('comments')
          .get();

      for (var comment in commentsSnapshot.docs) {
        await comment.reference.delete();
      }

      // Delete post
      await _firestore.collection('posts').doc(postId).delete();

      log('Post deleted successfully');
    } catch (e) {
      log('Error deleting post: $e');
      throw Exception("Gagal menghapus berita: ${e.toString()}");
    }
  }

  /// ---------------------------
  /// LOGOUT
  /// ---------------------------
  Future<void> logout() async {
    try {
      await _auth.signOut();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_id');
      await prefs.remove('user_email');
      log('Logout successful.');
    } catch (e) {
      log('Logout Error: $e');
      throw Exception("Logout gagal: ${e.toString()}");
    }
  }

  /// ---------------------------
  /// Helper: Auth Error Messages
  /// ---------------------------
  String _getAuthErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'user-not-found':
        return 'Email tidak terdaftar.';
      case 'wrong-password':
        return 'Password salah.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak upaya login. Coba lagi nanti.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar.';
      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter).';
      default:
        return 'Error: $errorCode';
    }
  }

  /// ---------------------------
  /// Check Auth State
  /// ---------------------------
  Stream<User?> authStateChanges() {
    return _auth.authStateChanges();
  }

  /// ---------------------------
  /// Is User Logged In
  /// ---------------------------
  bool isLoggedIn() {
    return _auth.currentUser != null;
  }
}
