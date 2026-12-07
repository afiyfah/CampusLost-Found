import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../services/cloudinary_service.dart';
import '../services/report_service.dart';
import '../utils/report_validators.dart';
import '../widgets/report_card.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final formKey = GlobalKey<FormState>();

  final name = TextEditingController();
  final location = TextEditingController();
  final description = TextEditingController();
  final contact = TextEditingController();
  final time = TextEditingController();

  final ImagePicker picker = ImagePicker();

  Uint8List? selectedImageBytes;
  String? selectedImageName;

  String type = 'hilang';
  String category = 'Perlengkapan';

  DateTime date = DateTime.now();
  bool saving = false;
  bool uploadingPhoto = false;
  bool pickingImage = false;

  // Pesan error baru dimunculkan setelah pengguna pertama kali menekan
  // tombol kirim, lalu diperbarui otomatis saat pengguna mengetik.
  bool showValidation = false;

  static const categories = reportCategories;

  @override
  void dispose() {
    name.dispose();
    location.dispose();
    description.dispose();
    contact.dispose();
    time.dispose();
    super.dispose();
  }

  void _showMessage(String message, {Color? color, int seconds = 4}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: Duration(seconds: seconds),
      ),
    );
  }

  // Memilih foto dari galeri
  Future<void> pickImage() async {
    if (pickingImage) return;

    setState(() {
      pickingImage = true;
    });

    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (image == null) return;

      final Uint8List bytes = await image.readAsBytes();

      // Format dan ukuran dicek saat memilih, bukan baru saat mengirim.
      final photoError = validatePhoto(
        fileName: image.name,
        sizeInBytes: bytes.length,
      );
      if (photoError != null) {
        _showMessage(photoError);
        return;
      }

      if (!mounted) return;

      setState(() {
        selectedImageBytes = bytes;
        selectedImageName = image.name;
      });
    } catch (e) {
      debugPrint('Gagal memilih foto: $e');
      _showMessage('Foto tidak dapat dipilih. Silakan coba lagi.');
    } finally {
      if (mounted) {
        setState(() {
          pickingImage = false;
        });
      }
    }
  }

  // Menghapus foto yang dipilih (sebelum laporan dikirim)
  void removeImage() {
    setState(() {
      selectedImageBytes = null;
      selectedImageName = null;
    });
    _showMessage('Foto dihapus dari laporan.', seconds: 2);
  }

  // Memilih tanggal kejadian
  Future<void> selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (selected != null) {
      setState(() {
        date = selected;
      });
    }
  }

  // Memilih waktu kejadian dengan jam 24 jam (hasil: HH:mm)
  Future<void> selectTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            alwaysUse24HourFormat: true,
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (selected != null) {
      setState(() {
        time.text =
            '${twoDigits(selected.hour)}:${twoDigits(selected.minute)}';
      });
    }
  }

  // Menyimpan laporan ke Firestore
  Future<void> saveReport() async {
    if (!(formKey.currentState?.validate() ?? false)) {
      setState(() {
        showValidation = true;
      });
      _showMessage('Periksa kembali kolom yang bertanda merah.');
      return;
    }

    final dateError = validateEventDate(date);
    if (dateError != null) {
      _showMessage(dateError);
      return;
    }

    setState(() {
      saving = true;
    });

    try {
      String imageUrl = '';
      final imageBytes = selectedImageBytes;
      final imageName = selectedImageName;

      if (imageBytes != null) {
        if (imageName == null || imageName.isEmpty) {
          throw const PhotoUploadException(
            'Nama file foto tidak tersedia. Pilih ulang foto.',
          );
        }

        setState(() {
          uploadingPhoto = true;
        });

        imageUrl = await CloudinaryService.uploadImage(
          imageBytes: imageBytes,
          fileName: imageName,
        );
      }

      await ReportService.create(
        reportType: type,
        itemName: name.text.trim(),
        category: category,
        location: location.text.trim(),
        eventDate: date,
        eventTime: time.text.trim(),
        description: description.text.trim(),
        contact: contact.text.trim(),
        imageUrl: imageUrl,
      );

      if (!mounted) return;

      _showMessage(
        'Laporan berhasil disimpan.',
        color: Colors.green,
      );

      // Mengosongkan formulir setelah berhasil
      name.clear();
      location.clear();
      description.clear();
      time.clear();
      contact.clear();
      formKey.currentState?.reset();

      setState(() {
        date = DateTime.now();
        selectedImageBytes = null;
        selectedImageName = null;
        showValidation = false;
      });
    } on PhotoUploadException catch (e) {
      _showMessage('${e.message} Laporan belum dikirim.', seconds: 5);
    } on FirebaseException catch (e) {
      final message = e.code == 'permission-denied'
          ? 'Kamu belum punya izin untuk menyimpan laporan. '
              'Silakan masuk dengan akun terlebih dahulu.'
          : 'Gagal menyimpan laporan: '
              '${e.message ?? e.code}';

      _showMessage(message, seconds: 5);
    } catch (e) {
      debugPrint('Gagal menyimpan laporan: $e');
      _showMessage(
        'Gagal menyimpan laporan. '
        'Periksa koneksi internet lalu coba lagi.',
        seconds: 5,
      );
    } finally {
      if (mounted) {
        setState(() {
          saving = false;
          uploadingPhoto = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lost = type == 'hilang';

    return Scaffold(
      backgroundColor: campusBackground,
      appBar: AppBar(
        title: Text(
          lost
              ? 'Lapor Barang Hilang'
              : 'Lapor Barang Ditemukan',
        ),
      ),
      body: Form(
        key: formKey,
        autovalidateMode: showValidation
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // HEADER FORMULIR
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CAMPUS LOST & FOUND',
                        style: TextStyle(
                          color: campusPurple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        lost
                            ? 'Lapor Barang Hilang'
                            : 'Lapor Barang Ditemukan',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: campusInk,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Isi data dengan jelas dan benar. '
                        'Kolom bertanda * wajib diisi.',
                        style: TextStyle(
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  lost
                      ? Icons.find_in_page_outlined
                      : Icons.inventory_2_outlined,
                  color: campusPurple,
                  size: 44,
                ),
              ],
            ),

            const Divider(height: 30),

            // JENIS LAPORAN
            const _FieldLabel('Jenis Laporan'),

            DropdownButtonFormField<String>(
              initialValue: type,
              isExpanded: true,
              decoration: const InputDecoration(
                prefixIcon:
                    Icon(Icons.assignment_outlined),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'hilang',
                  child: Text('Hilang'),
                ),
                DropdownMenuItem(
                  value: 'ditemukan',
                  child: Text('Ditemukan'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  type = value ?? 'hilang';
                });
              },
            ),

            const SizedBox(height: 16),

            // NAMA BARANG
            const _FieldLabel('Nama Barang', isRequired: true),

            TextFormField(
              controller: name,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              inputFormatters: [
                LengthLimitingTextInputFormatter(80),
              ],
              decoration: const InputDecoration(
                hintText: 'Contoh: Tumbler hitam',
                prefixIcon:
                    Icon(Icons.inventory_2_outlined),
              ),
              validator: validateItemName,
            ),

            const SizedBox(height: 16),

            // KATEGORI
            const _FieldLabel('Kategori', isRequired: true),

            DropdownButtonFormField<String>(
              initialValue: category,
              isExpanded: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: categories.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              validator: validateCategory,
              onChanged: (value) {
                setState(() {
                  category = value ?? 'Perlengkapan';
                });
              },
            ),

            const SizedBox(height: 16),

            // LOKASI
            _FieldLabel(
              lost
                  ? 'Lokasi Kehilangan'
                  : 'Lokasi Penemuan',
              isRequired: true,
            ),

            TextFormField(
              controller: location,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              inputFormatters: [
                LengthLimitingTextInputFormatter(80),
              ],
              decoration: const InputDecoration(
                hintText: 'Contoh: Perpustakaan JPTK',
                prefixIcon:
                    Icon(Icons.location_on_outlined),
              ),
              validator: validateLocation,
            ),

            const SizedBox(height: 16),

            // TANGGAL KEJADIAN
            _FieldLabel(
              lost
                  ? 'Tanggal Kehilangan'
                  : 'Tanggal Penemuan',
              isRequired: true,
            ),

            OutlinedButton.icon(
              onPressed: selectDate,
              icon: const Icon(
                Icons.calendar_month_outlined,
                color: campusPurple,
              ),
              label: Text(
                formatDateDisplay(date),
                style: const TextStyle(
                  color: campusInk,
                ),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 17,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // WAKTU KEJADIAN
            const _FieldLabel(
              'Waktu Kejadian (opsional)',
            ),

            TextFormField(
              controller: time,
              keyboardType: TextInputType.datetime,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                  RegExp(r'[0-9:]'),
                ),
                LengthLimitingTextInputFormatter(5),
              ],
              decoration: InputDecoration(
                hintText: 'HH:mm, contoh 09:30',
                prefixIcon: const Icon(
                  Icons.access_time_outlined,
                ),
                suffixIcon: IconButton(
                  tooltip: 'Pilih jam',
                  icon: const Icon(
                    Icons.schedule,
                    color: campusPurple,
                  ),
                  onPressed: selectTime,
                ),
              ),
              validator: (value) {
                return validateTime(value) ??
                    validateNotInFuture(
                      date: date,
                      time: value ?? '',
                    );
              },
            ),

            const SizedBox(height: 16),

            // DESKRIPSI BARANG
            _FieldLabel(
              lost
                  ? 'Ciri-ciri Barang'
                  : 'Deskripsi Barang',
              isRequired: true,
            ),

            TextFormField(
              controller: description,
              maxLines: 3,
              maxLength: 500,
              textCapitalization:
                  TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Tuliskan ciri-ciri barang',
                alignLabelWithHint: true,
              ),
              validator: validateDescription,
            ),

            const SizedBox(height: 16),

            // KONTAK PELAPOR
            const _FieldLabel(
              'Nomor WhatsApp Pelapor',
              isRequired: true,
            ),

            TextFormField(
              controller: contact,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                  RegExp(r'[0-9+\-\s]'),
                ),
                LengthLimitingTextInputFormatter(20),
              ],
              decoration: const InputDecoration(
                hintText: 'Contoh: 081234567890 atau +6281234567890',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: validateWhatsApp,
            ),

            const SizedBox(height: 6),

            const Text(
              'Gunakan informasi kontak yang aman. '
              'Jangan masukkan nomor pribadi sungguhan '
              'selama masih menggunakan data percobaan.',
              style: TextStyle(
                fontSize: 11,
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 20),

            // FITUR PILIH FOTO
            const _FieldLabel(
              'Foto Barang (opsional)',
            ),

            const SizedBox(height: 8),

            InkWell(
              onTap: pickingImage || saving ? null : pickImage,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFBBADE8),
                    width: 1.5,
                  ),
                ),
                child: pickingImage
                    ? const Column(
                        children: [
                          CircularProgressIndicator(
                            color: campusPurple,
                          ),
                          SizedBox(height: 12),
                          Text('Memilih foto...'),
                        ],
                      )
                    : selectedImageBytes == null
                        ? const Column(
                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                color: campusPurple,
                                size: 48,
                              ),
                              SizedBox(height: 10),
                              Text(
                                'Unggah Foto Barang',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: campusInk,
                                  fontSize: 16,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Ketuk untuk memilih foto dari perangkat',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 12,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'JPG, PNG, atau WEBP · Maksimal 5 MB',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          )
                        : Column(
                            children: [
                              ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(12),
                                child: Image.memory(
                                  selectedImageBytes!,
                                  height: 190,
                                  width: double.infinity,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                selectedImageName ??
                                    'Foto dipilih',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: campusInk,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Ketuk untuk mengganti foto',
                                style: TextStyle(
                                  color: campusPurple,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
              ),
            ),

            if (selectedImageBytes != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: saving ? null : removeImage,
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                  label: const Text(
                    'Hapus Foto',
                    style: TextStyle(
                      color: Colors.redAccent,
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 8),

            const Text(
              'Foto akan diunggah saat laporan dikirim. '
              'Gunakan foto barang tanpa informasi pribadi.',
              style: TextStyle(
                fontSize: 11,
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 24),

            // TOMBOL KIRIM LAPORAN
            FilledButton.icon(
              onPressed: saving ? null : saveReport,
              icon: saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(
                      Icons.send_outlined,
                    ),
              label: Text(
                uploadingPhoto
                    ? 'Mengunggah foto...'
                    : saving
                        ? 'Menyimpan...'
                        : lost
                            ? 'Kirim Laporan Hilang'
                            : 'Kirim Laporan Ditemukan',
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  final bool isRequired;

  const _FieldLabel(this.label, {this.isRequired = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 6,
      ),
      child: Text.rich(
        TextSpan(
          text: label,
          style: const TextStyle(
            color: campusInk,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
          children: [
            if (isRequired)
              const TextSpan(
                text: ' *',
                style: TextStyle(color: Colors.redAccent),
              ),
          ],
        ),
      ),
    );
  }
}
