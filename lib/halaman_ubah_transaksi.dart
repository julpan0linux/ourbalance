import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'database_helper.dart';
import 'format.dart';
import 'transaksi.dart';

class HalamanUbahTransaksi extends StatefulWidget {
  final Transaksi transaksi;

  const HalamanUbahTransaksi({super.key, required this.transaksi});

  @override
  State<HalamanUbahTransaksi> createState() => _HalamanUbahTransaksiState();
}

class _HalamanUbahTransaksiState extends State<HalamanUbahTransaksi> {
  late final TextEditingController _jumlahController;
  late final TextEditingController _keteranganController;
  late DateTime _tanggal;
  int? _batas;
  String? _pesanError;

  @override
  void initState() {
    super.initState();
    final t = widget.transaksi;
    _jumlahController = TextEditingController(text: t.jumlah.toString());
    _keteranganController = TextEditingController(text: t.keterangan ?? '');
    _tanggal = DateTime.parse(t.tanggal);
    _muatBatas();
  }

  @override
  void dispose() {
    _jumlahController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  Future<void> _muatBatas() async {
    final t = widget.transaksi;
    if (t.jenis != 'masuk' || t.periodeId == null || t.anggotaId == null) {
      return;
    }
    final db = DatabaseHelper.instance;
    final periode = await db.periodeById(t.periodeId!);
    final status = await db.statusBayar(t.periodeId!);
    if (!mounted || periode == null) return;
    final dibayar = status
        .where((s) => s.anggotaId == t.anggotaId)
        .fold<int>(0, (jumlah, s) => jumlah + s.dibayar);
    setState(() {
      _batas = periode.nominalPerAnggota - (dibayar - t.jumlah);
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
    if (jumlah == null || jumlah <= 0) {
      pesan = 'Jumlah harus lebih dari 0';
    } else if (_batas != null && jumlah > _batas!) {
      pesan = 'Jumlah melebihi batas untuk periode ini (${rupiah(_batas!)})';
    }

    if (pesan != null) {
      setState(() {
        _pesanError = pesan;
      });
      return;
    }

    final keterangan = _keteranganController.text.trim();
    await DatabaseHelper.instance.ubahTransaksi(
      widget.transaksi.id!,
      tanggal: tanggalIso(_tanggal),
      jumlah: jumlah!,
      keterangan: keterangan.isEmpty ? null : keterangan,
    );
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.transaksi;
    final masuk = t.jenis == 'masuk';
    final siap = !masuk || _batas != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Ubah transaksi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${t.kategoriNama}'
            '${t.anggotaNama == null ? '' : ' • ${t.anggotaNama}'}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (t.periodeNama != null) Text(t.periodeNama!),
          const SizedBox(height: 8),
          const Text(
            'Untuk mengganti kategori, anggota, atau periode: batalkan '
            'transaksi ini, lalu catat yang baru.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _jumlahController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(labelText: 'Jumlah (Rp)'),
          ),
          if (_batas != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Jumlah maksimal untuk periode ini: ${rupiah(_batas!)}',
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
          FilledButton(
            onPressed: siap ? _simpan : null,
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}