# Setup Sample Data untuk Portal Berita

## 📋 Langkah-langkah Setup Data di Firebase

### 1. Buat User Test di Firebase Authentication

**Path**: Firebase Console → Authentication → Users

Klik "Add User":
```
Email: test@example.com
Password: Test123456
```

Atau klik "Enable Email/Password" dulu jika belum:
```
Firebase Console → Authentication → Sign-in method → Email/Password → Enable
```

### 2. Buat Firestore Collections & Documents

**Path**: Firebase Console → Firestore Database

#### A. Buat Collection "users"

```
Collection ID: users
Document ID: (biarkan auto-generate, akan menjadi UID dari user)

Tapi untuk test, bisa manual dengan UID dari Firebase Auth:
```

Setelah user dibuat, copy UID user tersebut, lalu buat document dengan ID = UID:

**Collection: users**
```
Document ID: (UID dari test@example.com, misalnya: "abc123xyz...")

Data:
{
  "displayName": "Test User",
  "email": "test@example.com",
  "createdAt": December 10, 2025 at 10:00:00 AM UTC,
  "updatedAt": December 10, 2025 at 10:00:00 AM UTC
}
```

#### B. Buat Collection "posts"

**Path**: Create collection "posts"

**Document 1:**
```
Collection: posts
Document ID: (auto-generate atau manual: "post_001")

Data:
{
  "title": "Flutter Development Guide",
  "body": "Flutter adalah framework untuk membuat aplikasi mobile yang cross-platform. Dengan Flutter, Anda bisa membuat aplikasi untuk iOS, Android, Web, dan Desktop dengan satu codebase.",
  "image_url": "https://flutter.dev/assets/images/homepage-hero-image.png",
  "author": "Test User",
  "authorId": "(UID dari test user)",
  "createdAt": December 10, 2025 at 10:00:00 AM UTC
}
```

**Document 2:**
```
Collection: posts
Document ID: (auto-generate atau manual: "post_002")

Data:
{
  "title": "Firebase Best Practices",
  "body": "Firebase menyediakan backend yang scalable untuk aplikasi mobile dan web. Beberapa best practices dalam menggunakan Firebase adalah: 1) Gunakan Firestore untuk data real-time, 2) Atur security rules dengan baik, 3) Gunakan indexes untuk query yang kompleks.",
  "image_url": "https://firebase.google.com/_static/images/firebase/touchicon-180.png",
  "author": "Test User",
  "authorId": "(UID dari test user)",
  "createdAt": December 10, 2025 at 9:00:00 AM UTC
}
```

**Document 3:**
```
Collection: posts
Document ID: (auto-generate atau manual: "post_003")

Data:
{
  "title": "Web Development Trends 2025",
  "body": "Tren web development tahun 2025 fokus pada AI integration, real-time collaboration, dan performance optimization. Teknologi seperti Rust, WebAssembly, dan Edge Computing semakin populer untuk membangun aplikasi yang cepat dan aman.",
  "image_url": "https://via.placeholder.com/500x300?text=Web+Development",
  "author": "Test User",
  "authorId": "(UID dari test user)",
  "createdAt": December 10, 2025 at 8:00:00 AM UTC
}
```

#### C. Buat Subcollection "comments" untuk Setiap Post

Untuk **post_001**, buat subcollection "comments":

**Comment 1 di post_001:**
```
Collection: posts/post_001/comments
Document ID: (auto-generate atau manual: "comment_001")

Data:
{
  "body": "Bagus sekali tutorialnya, sangat membantu untuk pemula!",
  "userId": "(UID dari test user)",
  "userName": "Test User",
  "userEmail": "test@example.com",
  "createdAt": December 10, 2025 at 10:30:00 AM UTC
}
```

**Comment 2 di post_001:**
```
Collection: posts/post_001/comments
Document ID: (auto-generate atau manual: "comment_002")

Data:
{
  "body": "Ada contoh project yang bisa dipelajari?",
  "userId": "(UID dari test user)",
  "userName": "Test User",
  "userEmail": "test@example.com",
  "createdAt": December 10, 2025 at 10:45:00 AM UTC
}
```

---

## 🚀 Cara Menambah Data Melalui UI Aplikasi

### 1. Tambah Berita (dari Home Page)

```
1. Klik tombol FloatingActionButton (+ icon) di Home Page
2. Dialog "Tambah Berita Baru" muncul
3. Isi form:
   - Judul Berita: "Judul Berita Saya"
   - Konten Berita: "Konten berita saya..."
   - URL Gambar: "https://..."
4. Klik "Simpan Berita"
5. Berita akan muncul di Home Page
```

### 2. Tambah Komentar (dari News Detail Page)

```
1. Klik salah satu berita di Home Page
2. Berita Detail Page terbuka
3. Scroll ke bawah ke section "Komentar"
4. Input teks komentar di form bawah
5. Klik tombol "Send" (icon pesawat)
6. Komentar akan muncul di list komentar
```

### 3. Edit/Hapus Berita (dari Profile Page)

```
1. Klik icon "Profil" di Home Page
2. Profile Page terbuka
3. Lihat "Berita Saya"
4. Pilih berita:
   - Klik "Edit" untuk mengubah
   - Klik "Hapus" untuk menghapus
5. Edit: Update data dan klik "Update"
6. Hapus: Klik "Hapus" dan konfirmasi
```

---

## 📊 Structure Tree Lengkap di Firestore

```
Firestore Database (bcs-881fc)
│
├─ users/ (Collection)
│  └─ {uid}/  (Document - ID = UID dari Firebase Auth)
│     ├─ displayName: "Test User"
│     ├─ email: "test@example.com"
│     ├─ createdAt: Timestamp
│     └─ updatedAt: Timestamp
│
└─ posts/ (Collection)
   ├─ post_001/ (Document)
   │  ├─ title: "Flutter Development Guide"
   │  ├─ body: "Flutter adalah..."
   │  ├─ image_url: "https://..."
   │  ├─ author: "Test User"
   │  ├─ authorId: "{uid}"
   │  ├─ createdAt: Timestamp
   │  └─ comments/ (Subcollection)
   │     ├─ comment_001/
   │     │  ├─ body: "Bagus sekali..."
   │     │  ├─ userId: "{uid}"
   │     │  ├─ userName: "Test User"
   │     │  ├─ userEmail: "test@example.com"
   │     │  └─ createdAt: Timestamp
   │     └─ comment_002/
   │        └─ ...
   │
   ├─ post_002/ (Document)
   │  ├─ title: "Firebase Best Practices"
   │  ├─ ...
   │  └─ comments/ (Subcollection - kosong atau dengan comments)
   │
   └─ post_003/ (Document)
      └─ ...
```

---

## ⚙️ Firestore Security Rules

Update rules di Firestore → Rules:

```firestore
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Users collection - hanya user sendiri bisa read
    match /users/{userId} {
      allow read: if request.auth.uid == userId;
      allow create: if request.auth.uid == userId;
      allow update: if request.auth.uid == userId;
      allow delete: if false;
    }

    // Posts collection - semua bisa read, hanya auth user bisa create
    match /posts/{postId} {
      allow read: if true;
      allow create: if request.auth != null && 
                       request.resource.data.authorId == request.auth.uid;
      allow update: if request.auth.uid == resource.data.authorId;
      allow delete: if request.auth.uid == resource.data.authorId;

      // Comments subcollection
      match /comments/{commentId} {
        allow read: if true;
        allow create: if request.auth != null && 
                         request.resource.data.userId == request.auth.uid;
        allow update: if request.auth.uid == resource.data.userId;
        allow delete: if request.auth.uid == resource.data.userId;
      }
    }
  }
}
```

Publish rules!

---

## 🧪 Testing Checklist

Setelah setup data, test fitur berikut:

### Authentication
- [ ] Registrasi akun baru
- [ ] Login dengan akun yang sudah ada
- [ ] Logout

### Home Page
- [ ] Berita dari Firestore tampil
- [ ] Refresh button berfungsi
- [ ] Nama user tampil di greeting

### Tambah Berita
- [ ] Klik tombol + di Home Page
- [ ] Form dialog muncul
- [ ] Isi form dan simpan
- [ ] Berita baru muncul di list

### News Detail
- [ ] Klik berita untuk buka detail
- [ ] Detail page menampilkan semua info berita
- [ ] Komentar existing tampil
- [ ] Bisa tambah komentar baru
- [ ] Komentar baru muncul di list

### Profile Page
- [ ] User info tampil dengan benar
- [ ] Berita user tampil
- [ ] Edit berita berfungsi
- [ ] Hapus berita dengan konfirmasi
- [ ] Tambah berita dari profile

---

## 📝 Catatan Penting

1. **UID User**: Setiap user yang di-create di Firebase Auth akan mendapat UID unik. Copy UID ini untuk digunakan di Firestore documents.

2. **Timestamp**: Firebase Firestore menggunakan Timestamp objects. Saat membuat document melalui UI Firebase Console, pilih "Server Timestamp" atau biarkan field kosong untuk auto-generate.

3. **Security**: Jangan expose API keys di GitHub. Firebase rules sudah cukup untuk security production.

4. **Testing**: Untuk development, gunakan Firestore Emulator untuk testing offline.

---

## 🔗 Referensi

- [Firebase Console](https://console.firebase.google.com/)
- [Firestore Documentation](https://firebase.google.com/docs/firestore)
- [Firebase Auth](https://firebase.google.com/docs/auth)
- [Firestore Security Rules](https://firebase.google.com/docs/firestore/security)

---

**Version**: 1.0.0  
**Last Updated**: December 10, 2025  
**Status**: Ready for Testing
