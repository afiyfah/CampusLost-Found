import 'package:flutter_test/flutter_test.dart';
import 'package:campuslostandfound/services/report_service.dart';

void main() {
  void validate({
    String reportType = 'ditemukan',
    String itemName = 'Kunci Motor',
    String category = 'Aksesoris',
    String location = 'Ruang 105 Gedung B',
    String eventTime = '13:30',
    String description = 'Kunci motor Honda Scoopy',
    String contact = '081234567890',
  }) {
    ReportService.validateReportData(
      reportType: reportType,
      itemName: itemName,
      category: category,
      location: location,
      eventTime: eventTime,
      description: description,
      contact: contact,
    );
  }

  group('Validasi backend laporan - Adel', () {
    test('Data laporan valid diterima', () {
      expect(() => validate(), returnsNormally);
    });

    test('Jenis laporan tidak valid ditolak', () {
      expect(
        () => validate(reportType: 'salah'),
        throwsArgumentError,
      );
    });

    test('Kategori tidak valid ditolak', () {
      expect(
        () => validate(category: 'Tidak valid'),
        throwsArgumentError,
      );
    });

    test('Nama barang kosong ditolak', () {
      expect(
        () => validate(itemName: ''),
        throwsArgumentError,
      );
    });

    test('Lokasi kosong ditolak', () {
      expect(
        () => validate(location: ''),
        throwsArgumentError,
      );
    });

    test('Deskripsi kosong ditolak', () {
      expect(
        () => validate(description: ''),
        throwsArgumentError,
      );
    });

    test('Kontak kosong ditolak', () {
      expect(
        () => validate(contact: ''),
        throwsArgumentError,
      );
    });

    test('Format waktu tidak valid ditolak', () {
      expect(
        () => validate(eventTime: '25:70'),
        throwsArgumentError,
      );
    });

    test('Waktu kosong diperbolehkan', () {
      expect(
        () => validate(eventTime: ''),
        returnsNormally,
      );
    });
  });
}