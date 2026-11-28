import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'database_helper.dart';
import 'format.dart';
import 'kategori.dart';
import 'transaksi.dart';
import 'tema.dart';

class HalamanFormPengeluaran extends StatefulWidget {
  const HalamanFormPengeluaran({super.key});

  @override
  State<HalamanFormPengeluaran> createState() => _HalamanFormPengeluaranState();
}

class _HalamanFormPengeluaranState extends State<HalamanFormPengeluaran> {
  final _jumlahController = TextEditingController();
  final _keteranganController = TextEditingController();

  List<Kategori> _kategori = [];
  Kategori? _dipilih;
  DateTime _tanggal = DateTime.now();
  int _saldo = 0;
  String? _pesanError;

  @override
  void initState() {
    super.initState();
    _muatAwal();
  }

  @override
  void dispose() {
    _jumlahController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  Future<void> _muatAwal() async {
    final db = DatabaseHelper.instance;
    final kategori = await db.kategoriAktif('keluar');
    final saldo = await db.saldo();
    if (!mounted) return;
    setState(() {
      _kategori = kategori;
      _saldo = saldo;
    });
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (hasil == null || !mounted) return;
    setState(() {
      _tanggal = hasil;
    });
  }

  Future<void> _simpan() async {
    final jumlah = int.tryParse(_jumlahController.text);

    String? pesan;
    if (_dipilih == null) {
      pesan = 'Pilih kategori dulu';
    } else if (jumlah == null || jumlah <= 0) {
      pesan = 'Jumlah harus lebih dari 0';
    }

    if (pesan != null) {
      setState(() {
        _pesanError = pesan;
      });
      return;
    }

    final keterangan = _keteranganController.text.trim();
    await DatabaseHelper.instance.tambahTransaksi(
      Transaksi(
        tanggal: tanggalIso(_tanggal),
        jenis: 'keluar',
        kategoriId: _dipilih!.id,
        jumlah: jumlah!,
        keterangan: keterangan.isEmpty ? null : keterangan,
      ),
    );
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final jumlah = int.tryParse(_jumlahController.text) ?? 0;
    final melebihiSaldo = jumlah > _saldo;

    return Scaffold(
      appBar: AppBar(title: const Text('Catat pengeluaran')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Saldo kas saat ini: ${rupiah(_saldo)}'),
          const SizedBox(height: 16),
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
                      _pesanError = null;
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _jumlahController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(labelText: 'Jumlah (Rp)'),
            onChanged: (_) {
              setState(() {
                _pesanError = null;
              });
            },
          ),
          if (melebihiSaldo)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Perhatian: pengeluaran ini melebihi saldo kas, '
                'jadi saldo akan menjadi negatif.',
                style: TextStyle(color: warnaPeringatan(context)),
              ),
            ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Tanggal'),
            subtitle: Text(tanggalIso(_tanggal)),
            trailing: const Icon(Icons.calendar_today),
            onTap: _pilihTanggal,
          ),
          TextField(
            controller: _keteranganController,
            decoration: const InputDecoration(
              labelText: 'Keterangan (opsional)',
            ),
          ),
          if (_pesanError != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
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