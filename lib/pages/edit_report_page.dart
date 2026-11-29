
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/report_service.dart';

class EditReportPage extends StatefulWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> document;

  const EditReportPage({
    super.key,
    required this.document,
  });

  @override
  State<EditReportPage> createState() =>
      _EditReportPageState();
}

class _EditReportPageState extends State<EditReportPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _location;
  late final TextEditingController _time;
  late final TextEditingController _description;
  late final TextEditingController _contact;

  late String _type;
  late String _category;
  late DateTime _date;

  bool _saving = false;

  static const Color purple = Color(0xFF5946B2);
  static const Color ink = Color(0xFF20304D);
  static const Color background = Color(0xFFF8F7FD);

  static const List<String> categories = [
    'Elektronik',
    'Dokumen',
    'Aksesoris',
    'Perlengkapan',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();

    final data = widget.document.data();

    _name = TextEditingController(
      text: reportText(data, 'itemName', ''),
    );

    _location = TextEditingController(
      text: reportText(data, 'location', ''),
    );

    _time = TextEditingController(
      text: reportText(data, 'eventTime', ''),
    );

    _description = TextEditingController(
      text: reportText(data, 'description', ''),
    );

    _contact = TextEditingController(
      text: reportText(data, 'contact', ''),
    );

    final oldType = data['reportType'];
    _type = oldType == 'ditemukan'
        ? 'ditemukan'
        : 'hilang';

    final oldCategory = data['category']?.toString();
    _category = categories.contains(oldCategory)
        ? oldCategory!
        : 'Lainnya';

    final oldDate = data['eventDate'];
    _date = oldDate is Timestamp
        ? oldDate.toDate()
        : DateTime.now();
  }

  @override
  void dispose() {
    _name.dispose();
    _location.dispose();
    _time.dispose();
    _description.dispose();
    _contact.dispose();
    super.dispose();
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Kolom ini wajib diisi.';
    }
    return null;
  }

  String? _validateTime(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    if (!RegExp(
      r'^([01]\d|2[0-3]):[0-5]\d$',
    ).hasMatch(value.trim())) {
      return 'Gunakan format HH:mm, contoh 09:30.';
    }

    return null;
  }

  String? _validateContact(String? value) {
    final raw = value?.trim() ?? '';

    if (raw.isEmpty) {
      return 'Nomor WhatsApp wajib diisi.';
    }

    final number = raw.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );

    String normalized = number;

    if (number.startsWith('0')) {
      normalized = '62${number.substring(1)}';
    } else if (number.startsWith('8')) {
      normalized = '62$number';
    }

    if (!RegExp(
      r'^628[0-9]{7,11}$',
    ).hasMatch(normalized)) {
      return 'Masukkan nomor WhatsApp Indonesia yang valid.';
    }

    return null;
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();

    final initialDate = _date.isAfter(now)
        ? now
        : _date.isBefore(DateTime(2020))
            ? DateTime(2020)
            : _date;

    final selected = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: now,
    );

    if (selected != null && mounted) {
      setState(() {
        _date = selected;
      });
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      await ReportService.update(
        documentId: widget.document.id,
        reportType: _type,
        itemName: _name.text,
        category: _category,
        location: _location.text,
        eventDate: _date,
        eventTime: _time.text,
        description: _description.text,
        contact: _contact.text,
      );

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menyimpan perubahan: $error',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 8,
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
      ),
    );
  }

  Widget _space() {
    return const SizedBox(height: 18);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('Edit Laporan'),
        backgroundColor: Colors.white,
        foregroundColor: ink,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 680,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Perbarui Informasi Barang',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: ink,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'Periksa kembali informasi laporan '
                    'sebelum menyimpan perubahan.',
                    style: TextStyle(
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFE9E3FA),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.stretch,
                      children: [
                        _label('Jenis Laporan'),

                        DropdownButtonFormField<String>(
                          initialValue: _type,
                          isExpanded: true,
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
                          onChanged: _saving
                              ? null
                              : (value) {
                                  setState(() {
                                    _type = value ?? 'hilang';
                                  });
                                },
                        ),

                        _space(),
                        _label('Nama Barang'),

                        TextFormField(
                          controller: _name,
                          enabled: !_saving,
                          decoration: const InputDecoration(
                            hintText: 'Nama barang',
                            prefixIcon: Icon(
                              Icons.inventory_2_outlined,
                            ),
                          ),
                          validator: _required,
                        ),

                        _space(),
                        _label('Kategori'),

                        DropdownButtonFormField<String>(
                          initialValue: _category,
                          isExpanded: true,
                          items: categories.map((category) {
                            return DropdownMenuItem(
                              value: category,
                              child: Text(category),
                            );
                          }).toList(),
                          onChanged: _saving
                              ? null
                              : (value) {
                                  setState(() {
                                    _category =
                                        value ?? 'Lainnya';
                                  });
                                },
                        ),

                        _space(),
                        _label('Lokasi'),

                        TextFormField(
                          controller: _location,
                          enabled: !_saving,
                          decoration: const InputDecoration(
                            hintText: 'Lokasi kejadian',
                            prefixIcon: Icon(
                              Icons.location_on_outlined,
                            ),
                          ),
                          validator: _required,
                        ),

                        _space(),
                        _label('Tanggal Kejadian'),

                        OutlinedButton.icon(
                          onPressed:
                              _saving ? null : _selectDate,
                          icon: const Icon(
                            Icons.calendar_month_outlined,
                            color: purple,
                          ),
                          label: Text(
                            '${_date.day}/${_date.month}/${_date.year}',
                            style: const TextStyle(
                              color: ink,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.all(16),
                          ),
                        ),

                        _space(),
                        _label('Waktu (Opsional)'),

                        TextFormField(
                          controller: _time,
                          enabled: !_saving,
                          keyboardType:
                              TextInputType.datetime,
                          decoration: const InputDecoration(
                            hintText: 'HH:mm',
                            prefixIcon: Icon(
                              Icons.access_time_outlined,
                            ),
                          ),
                          validator: _validateTime,
                        ),

                        _space(),
                        _label('Deskripsi / Ciri-ciri'),

                        TextFormField(
                          controller: _description,
                          enabled: !_saving,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            hintText: 'Deskripsi barang',
                          ),
                          validator: _required,
                        ),

                        _space(),
                        _label('Nomor WhatsApp Pelapor'),

                        TextFormField(
                          controller: _contact,
                          enabled: !_saving,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            hintText: 'Contoh: 081234567890',
                            prefixIcon: Icon(
                              Icons.phone_outlined,
                            ),
                          ),
                          validator: _validateContact,
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Gunakan nomor yang memang boleh '
                          'dihubungi oleh pengguna aplikasi.',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.black54,
                          ),
                        ),

                        const SizedBox(height: 22),

                        Container(
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0ECFA),
                            borderRadius:
                                BorderRadius.circular(12),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.image_outlined,
                                color: purple,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Foto lama tetap dipertahankan. '
                                  'Penggantian foto belum tersedia '
                                  'pada fitur edit ini.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        FilledButton.icon(
                          onPressed: _saving ? null : _save,
                          icon: _saving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child:
                                      CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.save_outlined,
                                ),
                          label: Text(
                            _saving
                                ? 'Menyimpan...'
                                : 'Simpan Perubahan',
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: purple,
                            padding: const EdgeInsets.symmetric(
                              vertical: 17,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
