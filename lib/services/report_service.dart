import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReportService {
  static final CollectionReference<Map<String, dynamic>> reports =
      FirebaseFirestore.instance.collection('reports');

  // Validasi akun terdaftar (kontribusi Hasna).
  static User requireRegisteredUser() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null || user.isAnonymous) {
      throw StateError(
        'Silakan login menggunakan akun terdaftar '
        'untuk melanjutkan.',
      );
    }

    return user;
  }

  // Membaca seluruh laporan dari Firestore.
  static Stream<QuerySnapshot<Map<String, dynamic>>> watchAll() {
    return reports.snapshots();
  }

  // Membaca laporan milik pengguna.
  static Stream<QuerySnapshot<Map<String, dynamic>>> watchMine() {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      throw StateError('Pengguna belum login.');
    }

    return reports.where('userId', isEqualTo: uid).snapshots();
  }

  // Validasi konsistensi data laporan (kontribusi Adel).
  static void validateReportData({
    required String reportType,
    required String itemName,
    required String category,
    required String location,
    required String eventTime,
    required String description,
    required String contact,
  }) {
    const validTypes = ['hilang', 'ditemukan'];

    const validCategories = [
      'Elektronik',
      'Dokumen',
      'Aksesoris',
      'Perlengkapan',
      'Lainnya',
    ];

    if (!validTypes.contains(reportType)) {
      throw ArgumentError('Jenis laporan tidak valid.');
    }

    if (!validCategories.contains(category)) {
      throw ArgumentError('Kategori barang tidak valid.');
    }

    if (itemName.trim().isEmpty ||
        location.trim().isEmpty ||
        description.trim().isEmpty ||
        contact.trim().isEmpty) {
      throw ArgumentError('Data wajib belum lengkap.');
    }

    if (eventTime.trim().isNotEmpty &&
        !RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(eventTime.trim())) {
      throw ArgumentError('Gunakan format waktu HH:mm.');
    }
  }

  // Menambahkan laporan baru.
  static Future<void> create({
    required String reportType,
    required String itemName,
    required String category,
    required String location,
    required DateTime eventDate,
    required String eventTime,
    required String description,
    required String contact,
    required String imageUrl,
  }) async {
    final user = requireRegisteredUser();

    // Pemeriksaan data sebelum penyimpanan (kontribusi Adel).
    validateReportData(
      reportType: reportType,
      itemName: itemName,
      category: category,
      location: location,
      eventTime: eventTime,
      description: description,
      contact: contact,
    );

    await reports.add({
      'reportType': reportType,
      'itemName': itemName.trim(),
      'category': category,
      'location': location.trim(),
      'eventDate': Timestamp.fromDate(eventDate),
      'eventTime': eventTime.trim(),
      'description': description.trim(),
      'contact': contact.trim(),
      'imageUrl': imageUrl.trim(),
      'status': 'aktif',
      'userId': user.uid,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Mengedit laporan milik akun aktif.
  static Future<void> update({
    required String documentId,
    required String reportType,
    required String itemName,
    required String category,
    required String location,
    required DateTime eventDate,
    required String eventTime,
    required String description,
    required String contact,
  }) async {
    final user = requireRegisteredUser();

    // Pemeriksaan data sebelum pembaruan (kontribusi Adel).
    validateReportData(
      reportType: reportType,
      itemName: itemName,
      category: category,
      location: location,
      eventTime: eventTime,
      description: description,
      contact: contact,
    );

    final ref = reports.doc(documentId);

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);

      if (!snapshot.exists) {
        throw StateError('Laporan tidak ditemukan.');
      }

      final data = snapshot.data()!;

      if (data['userId'] != user.uid) {
        throw StateError('Kamu tidak memiliki izin mengedit laporan ini.');
      }

      if (data['status'] != 'aktif') {
        throw StateError('Hanya laporan aktif yang dapat diedit.');
      }

      transaction.update(ref, {
        'reportType': reportType,
        'itemName': itemName.trim(),
        'category': category,
        'location': location.trim(),
        'eventDate': Timestamp.fromDate(eventDate),
        'eventTime': eventTime.trim(),
        'description': description.trim(),
        'contact': contact.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // Mengubah status laporan milik pengguna menjadi selesai.
  static Future<void> finish(String documentId) async {
    final user = requireRegisteredUser();
    final ref = reports.doc(documentId);

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);

      if (!snapshot.exists) {
        throw StateError('Laporan tidak ditemukan.');
      }

      final data = snapshot.data()!;

      if (data['userId'] != user.uid) {
        throw StateError('Kamu tidak memiliki izin mengubah laporan ini.');
      }

      if (data['status'] != 'aktif') {
        throw StateError('Laporan sudah selesai.');
      }

      transaction.update(ref, {
        'status': 'selesai',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}

// Mengambil teks dari data Firestore.
String reportText(
  Map<String, dynamic> data,
  String key, [
  String fallback = '-',
]) {
  final value = data[key]?.toString().trim() ?? '';
  return value.isEmpty ? fallback : value;
}

// Mengubah timestamp menjadi tanggal.
String reportDate(dynamic value) {
  if (value is! Timestamp) {
    return '-';
  }

  final date = value.toDate();

  return '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year}';
}
