# Campus Lost & Found

## Anggota Kelompok
1. Adelia Rosa Permata
2. Difa Az-Zahra Hakim
3. Hasna Fata Hamidah
4. Afifah Zahrotul Khoir Sarifudin
5. Nabila Shafa Salsabila Nurhardriani

## Deskripsi
Campus Lost & Found merupakan aplikasi mobile berbasis Flutter
yang membantu mahasiswa melaporkan barang hilang maupun barang
ditemukan di lingkungan kampus serta mencari informasi terkait
barang tersebut.

## Tujuan
- Memudahkan pelaporan barang hilang.
- Memudahkan pelaporan barang ditemukan.
- Membantu pencarian informasi barang.
- Mempermudah komunikasi dengan pelapor.

## Fitur Utama
1. Lapor Barang Hilang
2. Lapor Barang Ditemukan
3. Daftar dan Pencarian Barang
4. Detail dan Kontak Pelapor
5. Pembaruan Status Laporan

## Teknologi
- Flutter dan Dart
- Firebase Authentication (email/kata sandi dan mode tamu)
- Firebase Cloud Firestore
- Cloudinary (penyimpanan foto barang)
- GitHub

## Arsitektur dan Integrasi Firebase

Aplikasi Campus Lost & Found menggunakan Firebase sebagai
layanan backend untuk mendukung autentikasi pengguna dan
pengelolaan data laporan barang.

### 1. Firebase Authentication
Digunakan untuk mengelola autentikasi pengguna. Pengguna
harus login menggunakan akun terdaftar sebelum dapat
membuat laporan barang.

### 2. Cloud Firestore
Digunakan sebagai database untuk menyimpan dan mengelola
data laporan barang. Data disimpan dalam collection
`reports` dengan informasi berupa:

- Nama barang
- Jenis laporan (hilang atau ditemukan)
- Kategori barang
- Lokasi kejadian
- Tanggal dan waktu kejadian
- Deskripsi barang
- Kontak pelapor
- URL gambar barang
- Status laporan
- Identitas pengguna
- Waktu pembuatan dan pembaruan data

### 3. Cloudinary
Digunakan untuk menyimpan gambar barang yang diunggah
oleh pengguna. URL gambar kemudian disimpan pada
Cloud Firestore melalui field `imageUrl`.

### 4. Integrasi Aplikasi
Integrasi Firebase pada aplikasi dikelola melalui
beberapa file, yaitu:

- `auth_service.dart`
- `auth_gate.dart`
- `auth_page.dart`
- `report_service.dart`
- `firebase_options.dart`

## Struktur Database Firestore

Aplikasi menggunakan Cloud Firestore dengan collection
`reports` untuk menyimpan seluruh laporan barang hilang
dan barang ditemukan.

Setiap dokumen memiliki ID unik yang dibuat oleh Firestore.

### Struktur Collection `reports`

| Field | Tipe Data | Keterangan |
|---|---|---|
| itemName | String | Nama barang |
| reportType | String | Jenis laporan |
| category | String | Kategori barang |
| location | String | Lokasi kejadian |
| eventDate | Timestamp | Tanggal kejadian |
| eventTime | String | Waktu kejadian |
| description | String | Deskripsi barang |
| contact | String | Kontak pelapor |
| imageUrl | String | URL gambar barang |
| status | String | Status laporan |
| userId | String | ID pemilik laporan |
| createdAt | Timestamp | Waktu pembuatan |
| updatedAt | Timestamp | Waktu pembaruan |

### Ketentuan Data

- `reportType` memiliki nilai `hilang` atau `ditemukan`.
- `status` memiliki nilai `aktif` atau `selesai`.
- `imageUrl` menyimpan alamat gambar dari Cloudinary.
- `userId` menghubungkan laporan dengan akun pengguna.

### Pengelolaan Data dan Keamanan

Pengelolaan data laporan diatur menggunakan
Firebase Security Rules dengan ketentuan:

- Read: Semua pengguna terautentikasi, termasuk
  pengguna tamu, dapat membaca laporan.
- Create: Hanya pengguna dengan akun terdaftar
  yang dapat membuat laporan.
- Update: Pemilik laporan dapat mengedit informasi
  laporan selama status masih aktif.
- Status: Pemilik laporan dapat mengubah status
  laporan dari aktif menjadi selesai.
- Delete: Penghapusan laporan tidak diizinkan.

Aturan keamanan memastikan bahwa setiap pengguna
hanya dapat mengelola laporan sesuai hak aksesnya.

## Cara Menjalankan

### Prasyarat
- Flutter SDK (Dart 3.13 atau lebih baru)
- Google Chrome atau emulator/perangkat Android
- Akses ke project Firebase `campus-lost-found`

### Langkah menjalankan
1. Clone repository:
   ```
   git clone https://github.com/afiyfah/CampusLost-Found.git
   cd CampusLost-Found
   ```
2. Unduh dependensi:
   ```
   flutter pub get
   ```
3. Jalankan aplikasi:
   ```
   flutter run -d chrome
   ```
   atau `flutter run` untuk perangkat Android.

## Konfigurasi Firebase

Konfigurasi Firebase sudah tersedia di repository melalui
`lib/firebase_options.dart` (Web dan Android) dan
`android/app/google-services.json`. Platform iOS, macOS,
Windows, dan Linux belum dikonfigurasi.

Pastikan pengaturan berikut aktif di Firebase Console:
1. **Authentication → Sign-in method:** Email/Password dan
   Anonymous berstatus *Enabled*.
2. **Firestore Database:** database `(default)` sudah dibuat
   dan memiliki collection `reports`.
3. **Firestore → Rules:** Security Rules yang dipublikasikan
   sesuai ketentuan pada bagian *Pengelolaan Data dan Keamanan*.

### Memakai project Firebase sendiri (opsional)
1. Buat project baru di Firebase Console.
2. Jalankan:
   ```
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Perintah ini membuat ulang `firebase_options.dart` dan
   `google-services.json`.
3. Aktifkan Email/Password dan Anonymous, buat Firestore,
   lalu salin Security Rules.
4. Ganti `cloudName` dan `uploadPreset` di
   `lib/services/cloudinary_service.dart` dengan akun
   Cloudinary sendiri (upload preset bertipe *unsigned*).

### Catatan keamanan
- Nilai di `firebase_options.dart` dan `google-services.json`
  adalah identitas project, bukan kata sandi. Perlindungan data
  dilakukan oleh Security Rules.
- File rahasia seperti *service account key* (`.json` dari
  Project Settings → Service accounts) atau `.env` tidak boleh
  di-commit ke repository.

## Collaborators
<img width="1901" height="916" alt="image" src="https://github.com/user-attachments/assets/22e4fa77-6040-49d3-9fb7-3fb814721ddb" />
1. @Adeliarosa04 Adeliarosa04
2. @dfazhra dfazhra
3. @Hasnafata Hasnafata
4. @afifahsarifudin09 afiyfah 
5. @nabilaeuonia nabilaeuonia
