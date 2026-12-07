# Pengujian Formulir Laporan (Lapor Barang Hilang / Ditemukan)

Penguji: Nabila · Minggu 4 · File yang diuji: `lib/pages/report_page.dart`,
`lib/services/cloudinary_service.dart`, `lib/utils/report_validators.dart`

## A. Pengujian otomatis (unit test)

Perintah: `flutter test test/report_validation_test.dart`

| No | Yang diuji | Contoh data | Hasil diharapkan |
|---|---|---|---|
| U1 | Nama barang, lokasi, deskripsi wajib diisi | kosong / spasi | Ditolak dengan pesan "... wajib diisi" |
| U2 | Kategori | Elektronik, Dokumen, Aksesoris, Perlengkapan, Lainnya | Hanya 5 kategori ini yang diterima |
| U3 | Waktu HH:mm (opsional) | 09:30 / 24:00 / 9:30 / abc | Kosong dan 09:30 diterima; lainnya ditolak |
| U4 | Tanggal | hari ini / besok / tahun 2019 | Besok dan tahun 2019 ditolak |
| U5 | Waktu tidak di masa depan | hari ini 10:30 saat sekarang 10:00 | Ditolak |
| U6 | Nomor WhatsApp | 081234567890, +6281234567890, 08123, abc | Dua pertama diterima; dua terakhir ditolak |
| U7 | Foto | .jpg 1 MB, .gif, 5 MB + 1 byte, kosong | JPG/PNG/WEBP maks. 5 MB diterima; lainnya ditolak |

Hasil: ........ tes lulus, ........ gagal. (screenshot: `formulir/00-flutter-test.png`)

## B. Pengujian manual di aplikasi

| No | Skenario | Langkah | Hasil diharapkan | Hasil aktual | Status | Bukti |
|---|---|---|---|---|---|---|
| F01 | Tampilan formulir hilang | Buka tab Lapor, jenis "Hilang" | Judul "Lapor Barang Hilang", label "Lokasi Kehilangan", "Ciri-ciri Barang", kolom wajib bertanda * | Sesuai | Lulus | 01 |
| F02 | Ganti ke ditemukan | Ubah Jenis Laporan ke "Ditemukan" | Judul dan label berubah ("Lokasi Penemuan", "Deskripsi Barang") | Sesuai | Lulus | 02 |
| F03 | Kirim kosong | Tekan "Kirim" tanpa mengisi | Kolom wajib bertanda merah + pesan "Periksa kembali kolom yang bertanda merah." | Sesuai | Lulus | 03 |
| F04 | Pesan error hilang saat diperbaiki | Setelah F03, isi Nama Barang | Pesan error Nama Barang hilang | Sesuai | Lulus | 04 |
| F05 | WhatsApp tidak bisa huruf | Ketik "abc" di kolom WhatsApp | Huruf tidak muncul | Sesuai | Lulus | - |
| F06 | WhatsApp terlalu pendek | Isi 08123 lalu kirim | "Masukkan nomor WhatsApp Indonesia yang valid" | Sesuai | Lulus | 05 |
| F07 | WhatsApp benar | Isi 081234567890 | Tidak ada error | Sesuai | Lulus | - |
| F08 | Waktu salah format | Isi 25:00 | "Gunakan format HH:mm, contoh 09:30" | Sesuai | Lulus | 06 |
| F09 | Pilih jam | Ketuk ikon jam | Pemilih jam 24 jam, hasil terisi HH:mm | Sesuai| Lulus | 07 |
| F10 | Waktu di masa depan | Tanggal hari ini, waktu lebih lambat dari sekarang | "Waktu tidak boleh lebih dari waktu sekarang" | Sesuai | Lulus | - |
| F11 | Tanggal masa depan | Buka pemilih tanggal | Tanggal setelah hari ini tidak dapat dipilih | Sesuai | Lulus | - |
| F12 | Kirim tanpa foto | Isi semua kolom wajib, kirim | Notifikasi hijau "Laporan berhasil disimpan.", formulir kosong, data muncul di Firestore (`imageUrl` kosong) | Sesuai | Lulus | 08, 09 |
| F13 | Pilih foto valid | Pilih JPG/PNG < 5 MB | Pratinjau foto + nama file tampil | Sesuai | Lulus | 10 |
| F14 | Foto > 5 MB | Pilih foto lebih dari 5 MB | "Ukuran foto maksimal 5 MB." | Sesuai | Lulus | 11 |
| F15 | Foto format tidak didukung | Pilih GIF/HEIC | "Format foto harus JPG, PNG, atau WEBP." | | | - |
| F16 | Hapus foto | Ketuk "Hapus Foto" | Pratinjau hilang, muncul "Foto dihapus dari laporan." | Sesuai | Lulus | 12 |
| F17 | Kirim dengan foto | Pilih foto, isi form, kirim | Tombol "Mengunggah foto...", lalu berhasil; `imageUrl` berisi alamat https Cloudinary; foto tampil di Detail Barang | Sesuai | Lulus | 13, 14 |
| F18 | Gagal tanpa internet | Matikan internet, kirim tanpa foto | Pesan gagal ramah; formulir TIDAK dikosongkan; tidak ada data baru di Firestore | Sesuai | Lulus | 15 |
| F19 | Gagal unggah foto | Matikan internet, kirim dengan foto | "Tidak dapat terhubung ke server foto ... Laporan belum dikirim." | Sesuai | Lulus | - |
| F20 | Laporan ditemukan | Jenis "Ditemukan", isi lengkap, kirim | Berhasil; `reportType` = ditemukan di Firestore | Sesuai | Lulus | 16 |

Nomor di kolom Bukti = nama file `docs/bukti-minggu4/formulir/NN-*.png`.

## C. Batasan yang diketahui

1. Foto yang sudah terunggah ke Cloudinary tidak dihapus dari aplikasi (penghapusan butuh API Secret dan sebaiknya
   dilakukan di server). "Hapus Foto" hanya membatalkan foto sebelum laporan dikirim.
2. Jika foto berhasil diunggah tetapi penyimpanan ke Firestore gagal, foto tertinggal di Cloudinary.
3. Nomor WhatsApp diubah ke format 62... oleh `normalizeWhatsAppNumber`; aturannya harus sama dengan `ReportContact`.
4. Format "+62 0812..." (ada angka 0 setelah 62) belum didukung.
5. Foto bersifat opsional untuk laporan hilang maupun ditemukan.
