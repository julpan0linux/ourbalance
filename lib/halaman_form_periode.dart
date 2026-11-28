import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'database_helper.dart';
import 'format.dart';
import 'kategori.dart';
import 'periode.dart';

class HalamanFormPeriode extends StatefulWidget {
  final Periode? periode;

  const HalamanFormPeriode({super.key, this.periode});

  @override
  State<HalamanFormPeriode> createState() => _HalamanFormPeriodeState();
}

class _HalamanFormPeriodeState extends State<HalamanFormPeriode> {
  late final TextEditingController _namaController;
  late final TextEditingController _nominalController;

  List<Kategori> _kategori = [];
  Kategori? _dipilih;
  DateTime? _mulai;
  DateTime? _selesai;
  String? _pesanError;

  bool get _modeUbah => widget.periode != null;

  @override
  void initState() {
    super.initState();
    final p = widget.periode;
    _namaController = TextEditingController(text: p?.nama ?? '');
    _nominalController = TextEditingController(
      text: p == null ? '' : p.nominalPerAnggota.toString(),
    );
    if (p != null) {
      _mulai = DateTime.parse(p.tanggalMulai);
      _selesai = DateTime.parse(p.tanggalSelesai);
    } else {
      _muatKategori();
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nominalController.dispose();
    super.dispose();
  }

  Future<void> _muatKategori() async {
    final hasil = await DatabaseHelper.instance.kategoriAktif('masuk');
    if (!mounted) return;
    setState(() {
      _kategori = hasil;
    });
  }

  Future<void> _pilihTanggal({required bool mulai}) async {
    final awal = (mulai ? _mulai : _selesai) ?? DateTime.now();
    final hasil = await showDatePicker(
      context: context,
      initialDate: awal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (hasil == null || !mounted) return;
    setState(() {
      if (mulai) {
        _mulai = hasil;
      } else {
        _selesai = hasil;
      }
    });
  }

  Future<void> _simpan() async {
    final nama = _namaController.text.trim();
    final nominal = int.tryParse(_nominalController.text);

    String? pesan;
    if (!_modeUbah && _dipilih == null) {
      pesan = 'Pilih kategori dulu';
    } else if (nama.isEmpty) {
      pesan = 'Nama periode wajib diisi';
    } else if (nominal == null || nominal <= 0) {
      pesan = 'Nominal harus lebih dari 0';
    } else if (_mulai == null || _selesai == null) {
      pesan = 'Tanggal mulai dan selesai wajib dipilih';
    } else if (_selesai!.isBefore(_mulai!)) {
      pesan = 'Tanggal selesai tidak boleh sebelum tanggal mulai';
    }

    if (pesan == null && _modeUbah) {
      final tertinggi = await DatabaseHelper.instance.dibayarTertinggi(
        widget.periode!.id!,
      );
      if (!mounted) return;
      if (nominal! < tertinggi) {
        pesan =
            'Nominal tidak boleh lebih kecil dari jumlah yang sudah '
            'dibayar seorang anggota (${rupiah(tertinggi)})';
      }
    }

    if (pesan != null) {
      setState(() {
        _pesanError = pesan;
      });
      return;
    }

    final db = DatabaseHelper.instance;
    if (_modeUbah) {
      await db.ubahPeriode(
        widget.periode!.id!,
        nama: nama,
        nominalPerAnggota: nominal!,
        tanggalMulai: tanggalIso(_mulai!),
        tanggalSelesai: tanggalIso(_selesai!),
      );
    } else {
      await db.tambahPeriode(
        Periode(
          nama: nama,
          kategoriId: _dipilih!.id,
          nominalPerAnggota: nominal!,
          tanggalMulai: tanggalIso(_mulai!),
          tanggalSelesai: tanggalIso(_selesai!),
        ),
      );
    }
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_modeUbah ? 'Ubah periode' : 'Periode baru')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_modeUbah) ...[
            Text(
              'Kategori: ${widget.periode!.kategoriNama}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            const Text('Kategori tidak bisa diubah setelah periode dibuat.'),
          ] else ...[
            const Text('Kategori'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final k in _kategori)
                  ChoiceChip(
                    label: Text(k.nama),
                    selected: _dipilih?.id == k.id,
                    onSelected: (_) {
                      setState(() {
                        _dipilih = k;
                      });
                    },
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _namaController,
            decoration: const InputDecoration(labelText: 'Nama periode'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nominalController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Nominal per anggota (Rp)',
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Tanggal mulai'),
            subtitle: Text(
              _mulai == null ? 'Belum dipilih' : tanggalIso(_mulai!),
            ),
            trailing: const Icon(Icons.calendar_today),
            onTap: () => _pilihTanggal(mulai: true),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Tanggal selesai'),
            subtitle: Text(
              _selesai == null ? 'Belum dipilih' : tanggalIso(_selesai!),
            ),
            trailing: const Icon(Icons.calendar_today),
            onTap: () => _pilihTanggal(mulai: false),
          ),
          if (_pesanError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _pesanError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _simpan, child: const Text('Simpan')),
        ],
      ),
    );
  }
}
