import 'package:flutter_test/flutter_test.dart';

// ignore: avoid_relative_lib_imports
import '../lib/utils/report_validators.dart';

void main() {
  group('Nama barang, lokasi, deskripsi (wajib diisi)', () {
    test('kosong, null, atau hanya spasi ditolak', () {
      expect(validateItemName(null), isNotNull);
      expect(validateItemName(''), isNotNull);
      expect(validateItemName('   '), isNotNull);
      expect(validateLocation(''), isNotNull);
      expect(validateDescription('  '), isNotNull);
    });

    test('terisi diterima', () {
      expect(validateItemName('Tumbler Hitam'), isNull);
      expect(validateLocation('Perpustakaan JPTK'), isNull);
      expect(validateDescription('Tumbler hitam ukuran 500 ml'), isNull);
    });
  });

  group('Kategori', () {
    test('lima kategori resmi diterima', () {
      for (final c in reportCategories) {
        expect(validateCategory(c), isNull);
      }
    });

    test('kategori di luar daftar atau kosong ditolak', () {
      expect(validateCategory('Makanan'), isNotNull);
      expect(validateCategory('elektronik'), isNotNull);
      expect(validateCategory(null), isNotNull);
    });
  });

  group('Waktu kejadian (HH:mm, opsional)', () {
    test('kosong diterima karena opsional', () {
      expect(validateTime(null), isNull);
      expect(validateTime(''), isNull);
      expect(validateTime('   '), isNull);
    });

    test('format benar diterima', () {
      expect(validateTime('09:30'), isNull);
      expect(validateTime('00:00'), isNull);
      expect(validateTime('23:59'), isNull);
      expect(validateTime(' 09:30 '), isNull);
    });

    test('format salah ditolak', () {
      expect(validateTime('24:00'), isNotNull);
      expect(validateTime('09:60'), isNotNull);
      expect(validateTime('9:30'), isNotNull);
      expect(validateTime('0930'), isNotNull);
      expect(validateTime('abc'), isNotNull);
    });
  });

  group('Tanggal kejadian', () {
    final now = DateTime(2026, 12, 4, 10, 0);

    test('hari ini dan hari lalu diterima', () {
      expect(validateEventDate(DateTime(2026, 12, 4), now: now), isNull);
      expect(validateEventDate(DateTime(2026, 11, 1), now: now), isNull);
    });

    test('tanggal masa depan ditolak', () {
      expect(validateEventDate(DateTime(2026, 12, 5), now: now), isNotNull);
    });

    test('tanggal sebelum 2020 ditolak', () {
      expect(validateEventDate(DateTime(2019, 12, 31), now: now), isNotNull);
    });

    test('format tampilan memakai dua digit', () {
      expect(formatDateDisplay(DateTime(2026, 12, 4)), equals('04/12/2026'));
      expect(formatDateDisplay(DateTime(2026, 1, 9)), equals('09/01/2026'));
    });
  });

  group('Waktu tidak boleh di masa depan', () {
    final now = DateTime(2026, 12, 4, 10, 0);
    final today = DateTime(2026, 12, 4);

    test('hari ini: waktu lebih awal atau sama dengan sekarang diterima', () {
      expect(validateNotInFuture(date: today, time: '09:30', now: now), isNull);
      expect(validateNotInFuture(date: today, time: '10:00', now: now), isNull);
    });

    test('hari ini: waktu setelah sekarang ditolak', () {
      expect(
        validateNotInFuture(date: today, time: '10:30', now: now),
        isNotNull,
      );
    });

    test('kemarin: jam berapa pun diterima', () {
      expect(
        validateNotInFuture(date: DateTime(2026, 12, 3), time: '23:59', now: now),
        isNull,
      );
    });

    test('waktu kosong atau salah format diabaikan', () {
      expect(validateNotInFuture(date: today, time: '', now: now), isNull);
      expect(validateNotInFuture(date: today, time: 'abc', now: now), isNull);
    });
  });

  group('Nomor WhatsApp', () {
    test('normalisasi ke format 62', () {
      expect(normalizeWhatsAppNumber('081234567890'), equals('6281234567890'));
      expect(normalizeWhatsAppNumber('+6281234567890'), equals('6281234567890'));
      expect(normalizeWhatsAppNumber('81234567890'), equals('6281234567890'));
      expect(normalizeWhatsAppNumber('0812-3456-7890'), equals('6281234567890'));
      expect(normalizeWhatsAppNumber('0812 3456 7890'), equals('6281234567890'));
    });

    test('nomor valid diterima', () {
      expect(validateWhatsApp('081234567890'), isNull);
      expect(validateWhatsApp('+6281234567890'), isNull);
      expect(validateWhatsApp('6281234567890'), isNull);
      expect(validateWhatsApp('81234567890'), isNull);
      expect(validateWhatsApp('0812-3456-7890'), isNull);
    });

    test('kosong ditolak dengan pesan wajib diisi', () {
      expect(validateWhatsApp(null), equals('Nomor WhatsApp wajib diisi'));
      expect(validateWhatsApp(''), equals('Nomor WhatsApp wajib diisi'));
      expect(validateWhatsApp('   '), equals('Nomor WhatsApp wajib diisi'));
    });

    test('nomor tidak valid ditolak', () {
      expect(validateWhatsApp('abc'), isNotNull);
      expect(validateWhatsApp('08123'), isNotNull);
      expect(validateWhatsApp('0712345678901'), isNotNull);
      expect(validateWhatsApp('08123456789012345'), isNotNull);
    });
  });

  group('Foto barang', () {
    const oneMb = 1024 * 1024;

    test('JPG, JPEG, PNG, WEBP diterima (huruf besar juga)', () {
      expect(validatePhoto(fileName: 'foto.jpg', sizeInBytes: oneMb), isNull);
      expect(validatePhoto(fileName: 'foto.jpeg', sizeInBytes: oneMb), isNull);
      expect(validatePhoto(fileName: 'foto.png', sizeInBytes: oneMb), isNull);
      expect(validatePhoto(fileName: 'foto.webp', sizeInBytes: oneMb), isNull);
      expect(validatePhoto(fileName: 'FOTO.JPG', sizeInBytes: oneMb), isNull);
    });

    test('tepat 5 MB diterima, lebih dari 5 MB ditolak', () {
      expect(validatePhoto(fileName: 'a.jpg', sizeInBytes: 5 * oneMb), isNull);
      expect(
        validatePhoto(fileName: 'a.jpg', sizeInBytes: 5 * oneMb + 1),
        equals('Ukuran foto maksimal 5 MB.'),
      );
    });

    test('file kosong ditolak', () {
      expect(validatePhoto(fileName: 'a.jpg', sizeInBytes: 0), isNotNull);
    });

    test('format lain atau tanpa ekstensi ditolak', () {
      expect(validatePhoto(fileName: 'a.gif', sizeInBytes: oneMb), isNotNull);
      expect(validatePhoto(fileName: 'a.heic', sizeInBytes: oneMb), isNotNull);
      expect(validatePhoto(fileName: 'a.pdf', sizeInBytes: oneMb), isNotNull);
      expect(validatePhoto(fileName: 'foto', sizeInBytes: oneMb), isNotNull);
    });
  });
}
