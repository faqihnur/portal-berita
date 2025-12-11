import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import 'dart:async';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final FirebaseService firebaseService = FirebaseService();

  String message = "";
  bool isLoading = false;
  bool obscurePassword = true;

  Future<void> handleLogin() async {
    // 1. Validasi Input
    if (emailController.text.trim().isEmpty || passwordController.text.trim().isEmpty) {
      setState(() {
        message = "Email dan password wajib diisi!";
      });
      return;
    }
    
    // 2. Mulai Loading State
    setState(() {
      isLoading = true;
      message = "Mencoba menghubungkan ke Firebase...";
    });

    try {
      final email = emailController.text.trim();
      final password = passwordController.text.trim();

      // Login dengan Firebase
      await firebaseService.login(email, password).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException("Koneksi timeout. Firebase tidak merespons.");
        },
      );

      // Login Berhasil
      setState(() {
        message = "Login berhasil! ✔️";
      });

      if (!mounted) return;

      // Navigasi ke HomePage
      Navigator.pushReplacementNamed(context, '/home');

    } catch (e) {
      print("Login Error: $e");
      
      String displayMessage;
      if (e is TimeoutException) {
        displayMessage = "Gagal login ❌: Timeout koneksi. Periksa koneksi internet.";
      } else {
        displayMessage = e.toString().contains(':') 
            ? "Gagal login ❌: ${e.toString().split(':').last.trim()}"
            : "Gagal login ❌: Terjadi kesalahan tidak terduga.";
      }

      setState(() {
        message = displayMessage;
      });
    } finally {
      // 3. Hentikan Loading State
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView( // Tambahkan SingleChildScrollView agar keyboard tidak error
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch, // Agar elemen meregang penuh
            children: [
              // Judul Utama
              const Text(
                "Selamat Datang",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                "Silakan login untuk mengakses berita terbaru",
                style: TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // Input Email
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email',
                  hintText: 'Masukkan alamat email Anda',
                  prefixIcon: const Icon(Icons.email),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 15),

              // Input Password
              TextField(
                controller: passwordController,
                obscureText: obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  hintText: 'Masukkan password Anda',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscurePassword ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        obscurePassword = !obscurePassword;
                      });
                    },
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 30),

              // Tombol Login
              ElevatedButton(
                onPressed: isLoading ? null : handleLogin,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                      )
                    : const Text(
                        "Login",
                        style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
              ),

              const SizedBox(height: 20),

              // Pesan Status (Error/Sukses)
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: message.contains('berhasil') ? Colors.green : Colors.red,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 30),

              // Link ke Registrasi
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Belum punya akun? "),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, '/register');
                    },
                    child: const Text(
                      "Daftar di sini",
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}