/// Aturan validasi formulir laporan (Lapor Barang Hilang / Ditemukan).
///
/// Semua fungsi di sini murni Dart (tanpa Flutter) supaya mudah diuji
/// lewat test/report_validation_test.dart. Fungsi validasi mengembalikan
/// pesan error (String) jika tidak valid, atau null jika valid.

const List<String> reportCategories = [
  'Elektronik',
  'Dokumen',
  'Aksesoris',
  'Perlengkapan',
  'Lainnya',
];

const int maxPhotoBytes = 5 * 1024 * 1024; // 5 MB
const List<String> allowedPhotoExtensions = ['jpg', 'jpeg', 'png', 'webp'];

String twoDigits(int n) => n.toString().padLeft(2, '0');

/// 04/12/2026
String formatDateDisplay(DateTime d) =>
    '${twoDigits(d.day)}/${twoDigits(d.month)}/${d.year}';

String? validateItemName(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Nama barang wajib diisi';
  }
  return null;
}

String? validateCategory(String? value) {
  if (value == null || !reportCategories.contains(value)) {
    return 'Pilih salah satu kategori';
  }
  return null;
}

String? validateLocation(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Lokasi wajib diisi';
  }
  return null;
}

String? validateDescription(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Deskripsi wajib diisi';
  }
  return null;
}

/// Waktu bersifat opsional. Jika diisi, formatnya harus HH:mm (24 jam).
String? validateTime(String? value) {
  if (value == null || value.trim().isEmpty) return null;

  final valid = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(value.trim());
  return valid ? null : 'Gunakan format HH:mm, contoh 09:30';
}

/// Tanggal kejadian tidak boleh setelah hari ini dan tidak sebelum 2020.
String? validateEventDate(DateTime date, {DateTime? now}) {
  final current = now ?? DateTime.now();
  final d = DateTime(date.year, date.month, date.day);
  final today = DateTime(current.year, current.month, current.day);

  if (d.isAfter(today)) return 'Tanggal tidak boleh lebih dari hari ini';
  if (d.year < 2020) return 'Tanggal tidak valid';
  return null;
}

/// Jika tanggal = hari ini, waktu kejadian tidak boleh lebih dari jam sekarang.
/// Format waktu yang salah diabaikan di sini (sudah dicek validateTime).
String? validateNotInFuture({
  required DateTime date,
  required String time,
  DateTime? now,
}) {
  final t = time.trim();
  if (t.isEmpty || validateTime(t) != null) return null;

  final parts = t.split(':');
  final event = DateTime(
    date.year,
    date.month,
    date.day,
    int.parse(parts[0]),
    int.parse(parts[1]),
  );

  return event.isAfter(now ?? DateTime.now())
      ? 'Waktu tidak boleh lebih dari waktu sekarang'
      : null;
}

/// Mengubah nomor ke format 62xxxxxxxxxx.
/// Harus tetap sama dengan normalisasi di ReportContact (halaman detail).
String normalizeWhatsAppNumber(String phone) {
  String number = phone.replaceAll(RegExp(r'[^0-9]'), '');

  if (number.startsWith('0')) {
    number = '62${number.substring(1)}';
  } else if (number.startsWith('8')) {
    number = '62$number';
  }

  return number;
}

/// Nomor WhatsApp Indonesia: 08xx..., 8xx..., 628xx..., atau +628xx...
String? validateWhatsApp(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Nomor WhatsApp wajib diisi';
  }

  final normalized = normalizeWhatsAppNumber(value);
  final isValid = RegExp(r'^628[0-9]{7,11}$').hasMatch(normalized);

  return isValid ? null : 'Masukkan nomor WhatsApp Indonesia yang valid';
}

/// Foto: JPG/JPEG/PNG/WEBP, tidak kosong, maksimal 5 MB.
String? validatePhoto({required String fileName, required int sizeInBytes}) {
  if (sizeInBytes <= 0) return 'File foto kosong.';
  if (sizeInBytes > maxPhotoBytes) return 'Ukuran foto maksimal 5 MB.';

  final dot = fileName.lastIndexOf('.');
  final extension = dot == -1 ? '' : fileName.substring(dot + 1).toLowerCase();

  if (!allowedPhotoExtensions.contains(extension)) {
    return 'Format foto harus JPG, PNG, atau WEBP.';
  }
  return null;
}
