# Quick Start Guide - Portal Berita

## 🚀 Cara Menjalankan Aplikasi

### Prerequisites
```bash
- Flutter SDK (>=3.9.2)
- Firebase project (bcs-881fc)
- Browser (Chrome/Edge untuk debug web)
```

### Step 1: Install Dependencies
```bash
cd d:\portal_berita
flutter pub get
```

### Step 2: Configure Firebase
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select project: `bcs-881fc`
3. Enable Authentication (Email/Password)
4. Enable Firestore Database

### Step 3: Create Firestore Collections
Buat struktur data berikut di Firebase Console:

**Collection: users**
```json
{
  "email": "user@example.com",
  "displayName": "John Doe",
  "createdAt": "2025-12-10T10:00:00Z",
  "updatedAt": "2025-12-10T10:00:00Z"
}
```

**Collection: posts**
```json
{
  "title": "Berita Terbaru",
  "body": "Konten berita...",
  "image_url": "https://example.com/image.jpg",
  "author": "John Doe",
  "authorId": "uid_user",
  "createdAt": "2025-12-10T10:00:00Z"
}
```

### Step 4: Update Firestore Rules
Buka Firebase Console → Firestore → Rules, ganti dengan:

```firestore
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read: if request.auth.uid == userId;
      allow create: if request.auth.uid == userId;
      allow update: if request.auth.uid == userId;
    }
    match /posts/{postId} {
      allow read: if true;
      allow create: if request.auth != null;
      allow update: if request.auth.uid == resource.data.authorId;
      allow delete: if request.auth.uid == resource.data.authorId;
      match /comments/{commentId} {
        allow read: if true;
        allow create: if request.auth != null;
        allow delete: if request.auth.uid == resource.data.userId;
      }
    }
  }
}
```

### Step 5: Run the App
```bash
# Untuk web (chrome)
flutter run -d chrome

# Untuk Windows desktop
flutter run -d windows

# Untuk Android
flutter run -d android-device

# Untuk iOS
flutter run -d ios
```

---

## 📱 Demo Credentials

Untuk testing, gunakan akun ini:

```
Email: demo@example.com
Password: Demo123456
```

Atau buat akun baru langsung di app dengan tombol "Daftar".

---

## 🎯 Fitur Utama

### 1. Authentication
```
LOGIN → Input Email & Password → Auto ke Home

REGISTER → Input Data → Auto Login → Home

LOGOUT → Kembali ke Login
```

### 2. Home Page
```
Tampil:
- Greeting "Halo, [Nama User]"
- Daftar semua berita
- Preview berita (title, content, image, date)
- Bisa klik untuk lihat detail
- Refresh button
- Profile button
- Logout button
```

### 3. Profile Page
```
Tampil:
- Avatar user
- Nama lengkap
- Email

Aksi:
- TAMBAH berita baru
- EDIT berita sendiri
- HAPUS berita sendiri
- Lihat berita yang dibuat
```

### 4. News Detail
```
Tampil:
- Judul berita
- Gambar
- Konten lengkap
- Author & tanggal
- Daftar komentar
- Form tambah komentar (hanya untuk login)
```

---

## 🔄 Navigation Map

```
Splash Screen
    ↓
Check Auth
    ├─ Not Logged In → Login Page
    │   ├─ Login Form
    │   └─ Register Link → Register Page
    │       ├─ Register Form
    │       └─ Auto Login
    │
    └─ Logged In → Home Page
        ├─ Berita List
        ├─ Click Berita → Detail Page
        │   └─ Komentar & Comments
        ├─ Profile Button → Profile Page
        │   ├─ User Info
        │   ├─ CREATE Berita
        │   ├─ UPDATE Berita
        │   └─ DELETE Berita
        └─ Logout → Login Page
```

---

## 💾 Data Structure di Firebase

### Users Collection
```
users/
└─ {userId}
   ├─ email: "user@example.com"
   ├─ displayName: "John Doe"
   ├─ createdAt: timestamp
   └─ updatedAt: timestamp
```

### Posts Collection
```
posts/
└─ {postId}
   ├─ title: "Judul Berita"
   ├─ body: "Konten berita..."
   ├─ image_url: "https://..."
   ├─ author: "John Doe"
   ├─ authorId: "uid123"
   ├─ createdAt: timestamp
   ├─ updatedAt: timestamp
   └─ comments/ (subcollection)
      └─ {commentId}
         ├─ body: "Isi komentar"
         ├─ userId: "uid123"
         ├─ userName: "Jane Doe"
         ├─ userEmail: "jane@example.com"
         └─ createdAt: timestamp
```

---

## 🐛 Debug Mode

### View Logs
```bash
# Terminal 1: Run app
flutter run -v

# Terminal 2: View logs
flutter logs
```

### Common Issues

**Error: Firebase not initialized**
- Solution: Pastikan `firebase_options.dart` sudah ada

**Error: Firestore permission denied**
- Solution: Update Firestore rules sesuai di atas

**Error: User not found**
- Solution: Registrasi akun baru atau setup sample user

**Berita tidak tampil**
- Solution: Buat sample data di Firestore collection "posts"

---

## 📊 Project Structure

```
lib/
├── main.dart
├── firebase_options.dart
│
├── screens/
│   ├── splash_screen.dart
│   ├── login_page.dart
│   ├── register_page.dart
│   ├── home_page.dart
│   ├── profile_page.dart
│   └── news_detail_page.dart
│
├── services/
│   ├── firebase_service.dart
│   └── api_service.dart (deprecated)
│
└── README.md

pubspec.yaml          ← Dependency config
analysis_options.yaml ← Lint rules
```

---

## ✅ Implementation Checklist

Ketentuan Teknis Project:

- [x] **Autentikasi**
  - [x] Firebase Authentication
  - [x] Email & Password
  - [x] Register Form
  - [x] Login Form

- [x] **Pengguna**
  - [x] Registrasi akun baru
  - [x] Login dan Logout
  - [x] Proteksi akses (hanya login user)

- [x] **Aplikasi Flutter**
  - [x] Tampilan menarik dan rapi
  - [x] Material Design
  - [x] Responsive layout

- [x] **Halaman Minimal**
  - [x] Login / Register Page
  - [x] Daftar data utama (Home - Berita)
  - [x] Homepage tampil nama user
  - [x] Profile Page dengan CRUD

---

## 🎓 Learning Resources

- [Firebase Docs](https://firebase.google.com/docs)
- [Flutter Docs](https://flutter.dev/docs)
- [Firestore Security](https://firebase.google.com/docs/firestore/security)
- [Firebase Auth](https://firebase.google.com/docs/auth)

---

## 📞 Support

Jika ada masalah:
1. Cek error di console
2. Lihat file `IMPLEMENTATION_GUIDE.md`
3. Cek Firestore rules dan data structure
4. Restart app dan clear cache

---

**Version**: 1.0.0
**Last Updated**: December 10, 2025
**Status**: ✅ Ready to Run
