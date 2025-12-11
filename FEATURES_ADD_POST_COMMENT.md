# Fitur Tambah Berita & Komentar - Portal Berita

## ✨ Fitur Baru yang Ditambahkan

### 1. Tambah Berita dari Home Page

**Lokasi**: Home Page - Floating Action Button (tombol + merah)

**Cara Menggunakan**:
```
1. Buka Home Page
2. Klik tombol "+" merah di bawah kanan (FloatingActionButton)
3. Dialog "Tambah Berita Baru" muncul dengan form:
   - Judul Berita (wajib)
   - Konten Berita (wajib)
   - URL Gambar (opsional)
4. Isi semua field yang diperlukan
5. Klik "Simpan Berita"
6. Berita akan otomatis ditambahkan ke Firestore
7. List berita refresh otomatis
8. Success notification muncul
```

**Flow Data**:
```
User Input Form
    ↓
Validasi (judul & konten tidak boleh kosong)
    ↓
Get Current User Info
    ↓
Create Post Document:
   - title: input
   - body: input
   - image_url: input
   - author: user.displayName
   - authorId: user.uid
   - createdAt: DateTime.now()
    ↓
Upload ke Firestore → posts collection
    ↓
Reload berita list
    ↓
Show success notification
```

**Code Snippet**:
```dart
floatingActionButton: FloatingActionButton(
  onPressed: _showAddPostDialog,
  backgroundColor: primaryColor,
  child: const Icon(Icons.add, color: Colors.white),
),

void _showAddPostDialog() {
  // Form untuk input berita
  // Validasi input
  // Upload ke Firebase
  // Refresh list
}
```

---

### 2. Tambah Komentar di News Detail Page

**Lokasi**: News Detail Page - Form input di bawah

**Cara Menggunakan**:
```
1. Di Home Page, klik salah satu berita
2. News Detail Page terbuka dengan isi berita lengkap
3. Scroll ke bawah untuk lihat section "Komentar"
4. Input komentar di text field bawah: "Tulis komentar Anda..."
5. Klik tombol "Send" (icon pesawat) atau tekan Enter
6. Komentar akan langsung ditambahkan dan muncul di list
7. Success notification muncul
```

**Flow Data**:
```
User Mengetik Komentar
    ↓
Klik tombol "Send"
    ↓
Validasi (komentar tidak boleh kosong)
    ↓
Check Autentikasi (user harus login)
    ↓
Create Comment Document:
   - body: input
   - userId: user.uid
   - userName: user.displayName
   - userEmail: user.email
   - createdAt: server timestamp
    ↓
Upload ke Firestore → posts/{postId}/comments
    ↓
Reload komentar list
    ↓
Clear input field
    ↓
Show success notification
```

**Form Layout**:
```
┌────────────────────────────────────────┐
│ Komentar (Jumlah: 5)                  │
├────────────────────────────────────────┤
│ Komentar 1                             │
│ Komentar 2                             │
│ Komentar 3                             │
├────────────────────────────────────────┤
│ [Input Field]  [Send Button]          │
│ "Tulis komentar..." →                 │
└────────────────────────────────────────┘
```

---

## 🔄 Feature Integration

### Home Page → News Detail → Comments

```
┌─────────────────────┐
│  Home Page          │
│ [List of Posts]     │
│  + Tambah Berita ✨ │
└──────────┬──────────┘
           │ Click
           ↓
┌─────────────────────┐
│ News Detail Page    │
│ [Post Content]      │
│ [Comments]      ✨ │
│ [Add Comment]   ✨ │
└─────────────────────┘
```

### Profile Page → CRUD Posts

```
Profile Page
├─ User Info
├─ Berita Saya
│  ├─ [Edit] [Hapus]  ← UPDATE & DELETE
│  ├─ [Edit] [Hapus]
│  └─ [Edit] [Hapus]
└─ [Tambah Berita]    ← CREATE
```

---

## 🗄️ Database Structure

### Collections & Subcollections

```
posts/ (Collection)
├─ {postId}/ (Document)
│  ├─ title: String
│  ├─ body: String
│  ├─ image_url: String
│  ├─ author: String
│  ├─ authorId: String (User UID)
│  ├─ createdAt: Timestamp
│  ├─ updatedAt: Timestamp (untuk edit)
│  │
│  └─ comments/ (Subcollection)
│     ├─ {commentId}/ (Document)
│     │  ├─ body: String
│     │  ├─ userId: String (User UID)
│     │  ├─ userName: String
│     │  ├─ userEmail: String
│     │  └─ createdAt: Timestamp
│     │
│     └─ {commentId2}/
│        └─ ...
│
└─ {postId2}/
   └─ ...
```

---

## 🛡️ Security & Validation

### Input Validation

#### Tambah Berita
- ✅ Judul tidak boleh kosong
- ✅ Konten tidak boleh kosong
- ✅ URL gambar opsional (bisa kosong)
- ✅ User harus login (authenticated)

#### Tambah Komentar
- ✅ Komentar tidak boleh kosong
- ✅ User harus login
- ✅ Max length checking (opsional)
- ✅ XSS prevention (Flutter auto-escape)

### Authorization Checks

#### Create Post
```dart
// Only authenticated users can create posts
allow create: if request.auth != null && 
                 request.resource.data.authorId == request.auth.uid;
```

#### Update/Delete Post
```dart
// Only author can update/delete their post
allow update: if request.auth.uid == resource.data.authorId;
allow delete: if request.auth.uid == resource.data.authorId;
```

#### Create Comment
```dart
// Only authenticated users can comment
allow create: if request.auth != null && 
                 request.resource.data.userId == request.auth.uid;
```

---

## 🎨 UI Components

### Tambah Berita Dialog

```dart
showDialog(
  builder: (context) => AlertDialog(
    title: Text("Tambah Berita Baru"),
    content: Column(
      children: [
        TextField(
          controller: titleController,
          decoration: InputDecoration(
            labelText: 'Judul Berita',
            hintText: 'Masukkan judul berita',
            border: OutlineInputBorder(),
          ),
        ),
        TextField(
          controller: bodyController,
          maxLines: 4,
          decoration: InputDecoration(
            labelText: 'Konten Berita',
            hintText: 'Masukkan konten berita',
            border: OutlineInputBorder(),
          ),
        ),
        TextField(
          controller: imageUrlController,
          decoration: InputDecoration(
            labelText: 'URL Gambar',
            border: OutlineInputBorder(),
          ),
        ),
      ],
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: Text("Batal")),
      ElevatedButton(onPressed: _savePost, child: Text("Simpan Berita")),
    ],
  ),
)
```

### Komentar List Item

```dart
CommentTile(
  name: commenterName,
  body: commentBody,
  date: commentDate,
)

// Widget struktur:
// ┌─ [Avatar] Name          Date ─┐
// │            Comment body        │
// └────────────────────────────────┘
```

---

## 📊 Error Handling

### Tambah Berita Errors

| Error | Pesan | Handling |
|-------|-------|----------|
| Empty title | "Judul wajib diisi!" | Show snackbar |
| Empty body | "Konten wajib diisi!" | Show snackbar |
| Network error | "Error: ..." | Show snackbar |
| Auth error | "User tidak terautentikasi" | Redirect to login |

### Tambah Komentar Errors

| Error | Pesan | Handling |
|-------|-------|----------|
| Empty comment | "Komentar tidak boleh kosong" | Show snackbar |
| Not authenticated | "Anda perlu login" | Show snackbar |
| Network error | "Gagal menambahkan komentar" | Show snackbar |
| Firestore error | Show error message | Show snackbar |

---

## 🚀 Deployment Checklist

Sebelum production:

- [ ] Test tambah berita dengan berbagai input
- [ ] Test tambah komentar di berbagai post
- [ ] Validasi error handling semua case
- [ ] Test image loading dari URL
- [ ] Test date formatting (Firestore timestamp)
- [ ] Test dengan slow network (simulate)
- [ ] Test dengan multiple users
- [ ] Firestore rules sudah correct
- [ ] Optimize Firestore indexes jika perlu

---

## 📚 Related Code Files

| File | Fungsi |
|------|--------|
| `lib/screens/home_page.dart` | Tambah berita + list berita |
| `lib/screens/news_detail_page.dart` | Tampil detail + tambah komentar |
| `lib/screens/profile_page.dart` | Edit/Hapus berita user |
| `lib/services/firebase_service.dart` | Firebase operations |

---

## 💡 Tips & Tricks

### Untuk Development/Testing

1. **Test Data**: Gunakan sample data di `SAMPLE_DATA_SETUP.md`
2. **Debug**: Check Firebase logs di Firebase Console
3. **Emulator**: Gunakan Firestore Emulator untuk offline testing
4. **Monitoring**: Monitor Firestore usage di Console

### Untuk Production

1. **Security Rules**: Jangan relax rules, selalu strict
2. **Indexes**: Setup indexes untuk complex queries
3. **Backup**: Enable automatic backups di Firestore
4. **Monitoring**: Setup alerts untuk anomalies
5. **Cost Control**: Monitor read/write operations

---

## 🎯 Next Steps (Future Enhancement)

- [ ] Add image upload (Firebase Storage)
- [ ] Add like/unlike posts
- [ ] Add edit comment feature
- [ ] Add delete comment feature
- [ ] Add search posts
- [ ] Add filter by date/author
- [ ] Add real-time updates (streams)
- [ ] Add notifications
- [ ] Add share post feature
- [ ] Add pagination (for performance)

---

**Version**: 1.0.0  
**Last Updated**: December 10, 2025  
**Status**: ✅ Fully Implemented & Ready
