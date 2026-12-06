# Pengujian Aplikasi — Campus Lost & Found

**Minggu ke-4 · Difa · 6 Desember 2026**

Pengujian dilakukan pada versi `42da2b1` melalui Chrome dan terminal VS Code. Bukti gambar terutama mencakup pencarian dan filter.

## A. Tujuan dan cara menjalankan

Memeriksa pencarian nama/lokasi, filter kategori/jenis/status, detail hasil pencarian, regression testing, serta dokumentasi bug. Gunakan akun terdaftar dan data percobaan untuk operasi tulis. Tamu hanya mengakses Beranda, Pencarian, dan Profil. Jangan mengubah laporan pengguna lain untuk pengujian.

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

## B. Pengujian pencarian dan filter

`lib/pages/search_page.dart` baris 46 menormalkan kata kunci dengan `toLowerCase().trim()`. Baris 183–207 menyaring nama/lokasi dan tiga filter secara bersamaan; baris 216–231 menampilkan jumlah, pesan kosong dan `ReportCard`.

| ID | Skenario | Hasil aktual / pemeriksaan | Status / bukti |
| --- | --- | --- | --- |
| PC-01 | Nama sebagian: powe | Powerbank tampil (1 hasil). | Berhasil; Gambar 2 |
| PC-02 | Nama lengkap / huruf kapital | powerbank dan POWERBANK: masing-masing 1 hasil. | Berhasil; Gambar 8–9 |
| PC-03 | Kata kunci tanpa kecocokan | xyz123: 0 hasil; pesan tidak ada barang yang sesuai. | Berhasil; Gambar 10 |
| PC-04 | Kategori Elektronik | 6 hasil kategori Elektronik. | Berhasil; Gambar 11 |
| PC-05 | Jenis Hilang / Ditemukan | Elektronik: 4 Hilang dan 2 Ditemukan. | Berhasil; Gambar 12–13 |
| PC-06 | Status Aktif / Selesai | Filter Aktif dan Selesai berfungsi. Status terlihat pada kartu. | Berhasil; Gambar 11–13 (tampilan status) |
| PC-07 | Kombinasi kategori dan jenis | Elektronik–Hilang: 4; Elektronik–Ditemukan: 2. | Berhasil; Gambar 12–13 |
| PC-08 | Klik hasil pencarian umum | Detail Charger Laptop sesuai kartu. | Berhasil; Gambar 13–14 |

Bukti pencarian: Gambar 2 dan 7–14. Gambar 11–13 menunjukkan tampilan status pada kartu; hasil pengujian dropdown dicatat dari pengujian manual Difa.

## C. Skenario tambahan (telaah statis)

Selain PC-13 yang didukung screenshot, skenario di bawah merupakan telaah statis atau uji lanjutan, bukan hasil pengujian UI baru.

| ID | Skenario | Perilaku / hasil diharapkan | Status |
| --- | --- | --- | --- |
| PC-09 | Spasi awal/akhir | trim() menghapus spasi luar. | Pemeriksaan kode |
| PC-10 | Karakter khusus @#$ | contains() membandingkan teks literal, bukan regex. | Pemeriksaan kode |
| PC-11 | Powerbank + kategori Dokumen | Kondisi AND mengeluarkan laporan yang tidak cocok. | Pemeriksaan kode |
| PC-12 | Hapus kata kunci | contains('') cocok; filter lain tetap berlaku. | Pemeriksaan kode |
| PC-13 | Semua filter + kata kunci kosong | 19 laporan tampil tanpa kata kunci/filter. | Berhasil; Gambar 7 |
| PC-14 | Pencarian sebagai tamu | Menu Pencarian tersedia bagi tamu; akses baca untuk pengguna login. | Pemeriksaan kode |
| PC-15 | Kembali dari Detail Barang | Navigator.push membuka rute di atas Pencarian; keadaan diharapkan bertahan. | Belum diuji khusus |
| PC-16 | Ukuran layar HP | Kontrol dan kartu tetap dapat digunakan. | Belum diuji khusus |

## D. Regression testing

Pengujian ulang dilakukan untuk memastikan fitur aplikasi tetap berjalan setelah pembaruan kode. Berikut hasil pengujian manual yang dilaporkan Difa.

| ID | Fitur | Hasil yang diharapkan | Status / bukti |
| --- | --- | --- | --- |
| RT-01 | Login, registrasi | Autentikasi berhasil. | Berhasil |
| RT-02 | Mode tamu, logout | Hak akses sesuai; keluar ke halaman Masuk. | Berhasil |
| RT-03 | Beranda | Daftar barang hilang dan ditemukan tampil. | Berhasil; Gambar 1 |
| RT-04 | Detail dari Beranda | Detail kartu yang dipilih terbuka. | Berhasil pada versi awal |
| RT-05 | Pencarian dan filter | Hasil sesuai kata kunci dan filter. | Berhasil; Gambar 7–13 |
| RT-06 | Detail dari Pencarian | Dokumen yang dipilih diteruskan ke detail. | Berhasil; Gambar 13–14 |
| RT-07 | Lapor hilang / ditemukan | Laporan baru tersimpan. | Berhasil |
| RT-08 | Unggah foto | Foto laporan tampil. | Berhasil |
| RT-09 | Laporan Saya dan edit | Laporan sendiri tampil; edit tersimpan. | Berhasil |
| RT-10 | Selesaikan laporan | Status berubah menjadi selesai. | Berhasil |
| RT-11 | Kontak WhatsApp | Tautan terbuka untuk nomor valid. | Berhasil |
| RT-12 | Profil | Informasi akun dan ringkasan tampil. | Berhasil |

Untuk uji negatif lanjutan: form autentikasi kosong, email salah, sandi salah, email terdaftar, laporan tanpa nama/kontak/deskripsi, waktu tidak valid, edit laporan selesai atau milik orang lain, dan nomor WhatsApp tidak valid. Catat keluaran aktual sebelum memberi status lulus. Akun tamu tidak boleh membuat laporan; jangan menguji dengan mengubah data produksi secara langsung.

## E. Automated testing dan static analysis


| File | Jumlah tes | Cakupan |
| --- | --- | --- |
| auth_helpers_test.dart | 16 | Validasi nama, email, kata sandi, konfirmasi, pesan error. |
| report_helpers_test.dart | 10 | Teks, tanggal dd/MM/yyyy, statistik profil. |
| report_validation_test.dart | 9 | Validasi data laporan, kategori, jenis, isian wajib, waktu. |
| widget_test.dart | 3 | Pembacaan nama dan fallback field/tanggal; berupa unit test. |
| Total | 38 | Seluruh tes lulus menurut terminal Difa. |


| Perintah | Keluaran Difa |
| --- | --- |
| flutter pub get | Got dependencies! (5 package mempunyai versi baru di luar constraint) |
| flutter analyze | No issues found! (ran in 14.5s) |
| flutter test | 00:13 +38: All tests passed! |

Bukti: [kutipan keluaran terminal](bukti-minggu4/07-terminal.txt). Jumlah tes juga cocok dengan deklarasi tes dalam empat file arsip terbaru. Tidak ada tes otomatis khusus UI pencarian pada arsip tersebut. 

## F. Temuan dan daftar bug

| ID | Temuan | Tindakan | Status |
| --- | --- | --- | --- |
| T-01 | Navigasi Beranda versi awal gagal. | Perbaikan lokal; main memakai ReportCard. | Diperbaiki |
| T-02 | Pencarian kata kunci berfungsi. | Uji sebagian, lengkap, kapital dan tanpa hasil. | Berhasil; Gambar 2, 8–10 |
| T-03 | Filter kategori/jenis dan detail pencarian berjalan. | Uji filter dan buka Charger Laptop. | Berhasil; Gambar 11–14 |
| T-04 | PENGUJIAN.md masih mencatat dua file tes dan tanggal tanpa nol. | Perbarui empat file tes, 38 tes, format dd/MM/yyyy. | Diperbarui dalam paket |
| T-05 | Petunjuk manual lama kurang menegaskan batasan tamu. | Pisahkan pengujian akun terdaftar dan tamu. | Diperbarui dalam paket |
| T-06 | Belum ada automated test khusus SearchPage. | Catat cakupan dan skenario lanjutan; tanpa mengubah kode yang stabil. | Keterbatasan pengujian |
| T-07 | Merge conflict pada home_page.dart. | Pertahankan main; merge commit 42da2b1. | Diselesaikan |


| ID bug | Deskripsi | Prioritas | Status |
| --- | --- | --- | --- |
| BUG-001 | Kartu Beranda tidak membuka halaman Detail Barang pada versi awal. | Tinggi | Diperbaiki; versi terbaru menggunakan ReportCard. |

Merge conflict dan kekurangan dokumentasi bukan bug fungsional aplikasi.

## G. Riwayat GitHub

Repository: https://github.com/afiyfah/CampusLost-Found

- `9322ad6`: fix(home): mengaktifkan navigasi detail barang dari beranda
- `42da2b1`: merge: sinkronisasi main dan penyelesaian konflik navigasi beranda
- PR #1: https://github.com/afiyfah/CampusLost-Found/pull/1 — dibuat dan branch telah dipush; status akhir belum diverifikasi.

## H. Checklist SPADA

| No. | Kelengkapan | Status |
| --- | --- | --- |
| 1 | Kode terbaru di ZIP | Tersedia; HEAD 42da2b1 |
| 2 | Laporan progres Difa | Selesai disusun |
| 3 | Tabel hasil pengujian dan bug | Selesai disusun |
| 4 | Bukti screenshot asli dan terminal | 14 screenshot asli dan kutipan terminal tersedia |
| 5 | docs/PENGUJIAN.md versi revisi | Selesai disusun; perlu salin ke repository |
| 6 | Commit/push perbaikan kode | Berhasil, 9322ad6 dan 42da2b1 |
| 7 | Commit/push dokumentasi | Belum dijalankan pada repository |
| 8 | Status akhir PR #1 | Belum diverifikasi setelah push terakhir |
| 9 | Ketentuan nama, format, dan unggahan SPADA | Cek instruksi dosen; belum diunggah |

## I. Bukti dokumentasi

1. [Beranda versi awal; daftar laporan umum.](bukti-minggu4/01-beranda-awal.png)
2. [Pencarian “powe” menghasilkan satu Powerbank.](bukti-minggu4/02-pencarian-powe.png)
3. [Detail Pulpen Ungu dari Laporan Saya; bukan bukti alur pencarian.](bukti-minggu4/03-detail-laporan-saya.png)
4. [Pull Request #1 sebelum penyelesaian konflik.](bukti-minggu4/04-pull-request.png)
5. [Merge conflict pada GitHub sebelum penyelesaian.](bukti-minggu4/05-konflik-github.png)
6. [Merge conflict pada VS Code sebelum penyelesaian.](bukti-minggu4/06-konflik-vscode.png)
Bukti T1. [Kutipan keluaran terminal](bukti-minggu4/07-terminal.txt) (teks, bukan screenshot).

- Gambar 7: [Halaman Pencarian & Filter tanpa kata kunci; 19 laporan tampil.](bukti-minggu4/08-pencarian-awal.png)
- Gambar 8: [Kata kunci “powerbank” menghasilkan satu laporan Powerbank.](bukti-minggu4/09-pencarian-nama.png)
- Gambar 9: [Kata kunci “POWERBANK” menghasilkan satu laporan yang sama.](bukti-minggu4/10-pencarian-kapital.png)
- Gambar 10: [Kata kunci “xyz123” menghasilkan 0 laporan dan pesan “Tidak ada barang yang sesuai.”](bukti-minggu4/11-pencarian-kosong.png)
- Gambar 11: [Filter Elektronik menampilkan 6 laporan; badge aktif dan selesai terlihat.](bukti-minggu4/12-filter-elektronik.png)
- Gambar 12: [Kombinasi Elektronik dan Hilang menghasilkan 4 laporan.](bukti-minggu4/13-filter-hilang.png)
- Gambar 13: [Kombinasi Elektronik dan Ditemukan menghasilkan 2 laporan.](bukti-minggu4/14-filter-ditemukan.png)
- Gambar 14: [Detail Charger Laptop dari hasil pencarian: Elektronik, Ditemukan, Aktif, Perpustakaan JPTK, 22/11/2026.](bukti-minggu4/15-detail-pencarian.png)

Gambar 7–14 berasal dari pengujian terbaru. Screenshot filter status menampilkan keterangan status pada kartu; hasil dropdown berdasarkan pengujian manual. Status akhir PR masih perlu diperiksa.
