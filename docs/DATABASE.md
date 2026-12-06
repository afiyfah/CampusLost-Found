# Dokumentasi Database — Campus Lost & Found

Database: **Cloud Firestore** (NoSQL, berbasis dokumen, lokasi `asia-southeast2`).
Autentikasi: **Firebase Authentication** (email/kata sandi dan mode tamu/anonim).
Penyimpanan foto: **Cloudinary** (URL foto disimpan di Firestore).

## 1. Struktur Koleksi

```
Firestore
└── reports (collection)
    └── {documentId}  ← ID otomatis dari Firestore (add())
```

Hanya ada satu koleksi: **`reports`**. Laporan barang hilang dan barang ditemukan disimpan di koleksi yang sama, dibedakan oleh field `reportType`.

## 2. Skema Dokumen `reports`

| Field | Tipe | Wajib | Nilai / Keterangan |
|---|---|---|---|
| `reportType` | string | Ya | `hilang` atau `ditemukan` |
| `itemName` | string | Ya | Nama barang (sudah di-`trim`) |
| `category` | string | Ya | `Elektronik`, `Dokumen`, `Aksesoris`, `Perlengkapan`, `Lainnya` |
| `location` | string | Ya | Lokasi kejadian |
| `eventDate` | timestamp | Ya | Tanggal barang hilang / ditemukan |
| `eventTime` | string | Ya | Jam kejadian format `HH:mm`, atau `""` jika tidak diisi |
| `description` | string | Ya | Ciri-ciri / keterangan barang |
| `contact` | string | Ya | Kontak pelapor (nomor WhatsApp) |
| `imageUrl` | string | Ya | URL foto dari Cloudinary, atau `""` jika tanpa foto |
| `status` | string | Ya | `aktif` (default saat dibuat) atau `selesai` |
| `userId` | string | Ya | UID Firebase Auth pembuat laporan |
| `createdAt` | timestamp | Ya | `FieldValue.serverTimestamp()` saat dibuat, tidak pernah berubah |
| `updatedAt` | timestamp | Ya | Waktu server saat dibuat, diedit, dan saat status berubah |

### Contoh dokumen

```json
{
  "reportType": "hilang",
  "itemName": "Powerbank",
  "category": "Elektronik",
  "location": "Lab gedung b",
  "eventDate": "<timestamp 5 Desember 2026>",
  "eventTime": "11:00",
  "description": "berwarna ungu, merk vivan",
  "contact": "08xxxxxxxxxx",
  "imageUrl": "https://res.cloudinary.com/<cloud>/image/upload/...",
  "status": "aktif",
  "userId": "<UID akun terdaftar>",
  "createdAt": "<serverTimestamp>",
  "updatedAt": "<serverTimestamp>"
}
```

## 3. Operasi Data (`ReportService`)

| Method | Operasi Firestore | Syarat | Dipakai oleh |
|---|---|---|---|
| `watchAll()` | `reports.snapshots()` | Sudah login (akun atau tamu) | Beranda, Pencarian |
| `watchMine()` | `reports.where('userId', isEqualTo: uid).snapshots()` | Sudah login | Laporan Saya, Profil |
| `create(...)` | `reports.add({...})` dengan `status: 'aktif'` | Akun terdaftar | Form Lapor |
| `update(...)` | Transaksi: baca dokumen → cek pemilik dan status `aktif` → `update` field laporan + `updatedAt` | Akun terdaftar, pemilik, status aktif | Edit Laporan |
| `finish(id)` | Transaksi: cek pemilik dan status `aktif` → `update({status: 'selesai', updatedAt})` | Akun terdaftar, pemilik | Laporan Saya |

Fungsi pendukung:

| Fungsi | Kegunaan |
|---|---|
| `requireRegisteredUser()` | Menolak pengguna yang belum login atau masuk sebagai tamu sebelum `create`, `update`, dan `finish` |
| `validateReportData(...)` | Memeriksa jenis laporan, kategori, field wajib tidak kosong, dan format `eventTime` `HH:mm` sebelum data dikirim |
| `reportText(data, key, fallback)` | Mengambil teks field; mengembalikan `-` jika kosong/tidak ada |
| `reportDate(value)` | Mengubah `Timestamp` menjadi teks `dd/MM/yyyy` (mis. `05/03/2026`); `-` jika bukan Timestamp |

Filter jenis, status, dan kata kunci pada halaman Pencarian dilakukan **di sisi aplikasi** (client-side) dari hasil `watchAll()`.

## 4. Alur Status Laporan

```
(dibuat) ──► aktif ──finish()──► selesai
               │
               └─ update() (edit informasi) hanya selama status aktif
```

Tidak ada perpindahan balik dari `selesai` ke `aktif`, dan laporan tidak dapat dihapus dari aplikasi.

## 5. Autentikasi

| Cara masuk | Metode Firebase | Hak akses |
|---|---|---|
| Email dan kata sandi | `signInWithEmailAndPassword` / `createUserWithEmailAndPassword` | Membaca, membuat, mengedit, dan menyelesaikan laporan milik sendiri |
| Lanjutkan sebagai Tamu | `signInAnonymously` | Hanya membaca laporan (menu Lapor dan Laporan Saya disembunyikan) |

**Alur aplikasi:** buka aplikasi → `AuthGate` memantau `authStateChanges()` → belum login: halaman Masuk/Daftar (`AuthPage`); sudah login: dashboard (`MainNavigation`). Sesi diingat Firebase sampai pengguna menekan **Keluar dari Akun** di halaman Profil.

**Data akun** (disimpan Firebase Authentication, bukan Firestore): `uid` (disalin ke field `userId` setiap laporan), `displayName` (nama lengkap saat Daftar), `email`, dan `isAnonymous`.

**Catatan**

- Syarat awal: di Firebase Console → **Authentication → Sign-in method**, metode **Email/Password** dan **Anonymous** harus berstatus *Enabled*.
- Kata sandi minimal 6 karakter (aturan Firebase) dan tidak pernah disimpan di Firestore.
- Pesan error Firebase diterjemahkan ke bahasa Indonesia oleh `authErrorMessage()` di `auth_service.dart`.
- Data contoh (seed) memakai `userId: "user_demo"`, sehingga hanya muncul di Beranda/Pencarian, tidak di Laporan Saya.

## 6. Indeks

Query yang dipakai hanya satu filter kesetaraan (`userId ==`) tanpa `orderBy`, sehingga **tidak memerlukan composite index**. Jika nanti ditambah `orderBy('createdAt')` pada `watchMine()`, Firestore akan meminta composite index (`userId` ASC + `createdAt` DESC).

## 7. Security Rules yang Aktif

Rules aktif dipublikasikan di Firebase Console pada **23 November 2026**. Salinan lengkapnya disimpan di file `firestore.rules` pada root repository.

| Operasi | Siapa yang diizinkan | Pemeriksaan utama |
|---|---|---|
| `read` | Semua pengguna yang login, termasuk tamu | `request.auth != null` |
| `create` | Akun terdaftar (bukan anonim) | Field lengkap dan tidak ada field tambahan; `userId` = UID pengirim; `reportType` dan `category` sesuai pilihan; `status` = `aktif`; tipe data sesuai; `createdAt` dan `updatedAt` = waktu server |
| `update` (edit) | Pemilik laporan berstatus `aktif` | `userId`, `createdAt`, `imageUrl` tidak boleh berubah; hanya field informasi + `updatedAt` yang boleh diubah; isi tetap valid |
| `update` (selesai) | Pemilik laporan berstatus `aktif` | Status menjadi `selesai`; hanya `status` dan `updatedAt` yang berubah |
| `delete` | Tidak ada | `allow delete: if false` |

### Hasil uji Rules Playground (5 Desember 2026)

| Simulasi | Kondisi | Hasil |
|---|---|---|
| `get` | Belum login | Ditolak |
| `create` | Belum login | Ditolak |
| `create` | Tamu (provider `anonymous`) | Ditolak |
| `delete` | Pemilik laporan (provider `password`) | Ditolak |

## 8. Catatan & Keterbatasan

- `contact` (nomor WhatsApp) terbaca oleh semua pengguna yang login, termasuk tamu; ini disengaja agar penemu/pemilik bisa saling menghubungi.
- Format nomor `contact` dan format `eventTime` belum diperiksa oleh Security Rules (hanya tipe `string`). Pada `create`, rules juga belum memeriksa `description` dan `contact` tidak kosong; pemeriksaan tersebut saat ini dilakukan oleh validasi aplikasi.
- Nomor kontak yang tidak valid baru diketahui saat tombol **Hubungi via WhatsApp** ditekan (aplikasi menampilkan pesan "Nomor WhatsApp tidak tersedia atau tidak valid").
- Foto disimpan di Cloudinary, bukan Firebase Storage.
- Pencarian client-side mengunduh semua dokumen `reports`; untuk data besar perlu paginasi atau query terindeks.