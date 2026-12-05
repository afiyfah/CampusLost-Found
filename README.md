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
- Flutter
- Dart
- Firebase Cloud Firestore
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

Aturan keamanan memastikan bahwa setiap pengguna
hanya dapat mengelola laporan sesuai hak aksesnya.

## Cara Menjalankan
1. Clone repository.
2. Buka folder project.
3. Jalankan flutter pub get.
4. Jalankan flutter run.

## Collaborators
<img width="1901" height="916" alt="image" src="https://github.com/user-attachments/assets/22e4fa77-6040-49d3-9fb7-3fb814721ddb" />
1. @Adeliarosa04 Adeliarosa04
2. @dfazhra dfazhra
3. @Hasnafata Hasnafata
4. @afifahsarifudin09 afiyfah 
5. @nabilaeuonia nabilaeuonia
