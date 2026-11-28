import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'anggota.dart';
import 'database_helper.dart';
import 'format.dart';
import 'kategori.dart';
import 'periode.dart';
import 'transaksi.dart';
import 'tema.dart';

class HalamanFormPembayaran extends StatefulWidget {
  const HalamanFormPembayaran({super.key});

  @override
  State<HalamanFormPembayaran> createState() => _HalamanFormPembayaranState();
}

class _HalamanFormPembayaranState extends State<HalamanFormPembayaran> {
  final _jumlahController = TextEditingController();
  final _keteranganController = TextEditingController();

  List<Kategori> _kategori = [];
  List<Periode> _periode = [];
  List<Anggota> _anggota = [];
  Map<int, int> _dibayar = {};

  Kategori? _kategoriDipilih;
  Periode? _periodeDipilih;
  Anggota? _anggotaDipilih;
  DateTime _tanggal = DateTime.now();
  String? _pesanError;

  Widget _chipAnggota(Anggota a) {
    final lunas = _sisa(a) <= 0;
    return ChoiceChip(
      label: Text(
        lunas ? '${a.nama} (lunas)' : a.nama,
        style: TextStyle(
          color: lunas ? abuIsian : hitamPekat,
          fontWeight: lunas ? FontWeight.w400 : FontWeight.w600,
        ),
      ),
      selected: _anggotaDipilih?.id == a.id,
      onSelected: lunas ? null : (_) => _pilihAnggota(a),
    );
  }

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
    final kategori = await db.kategoriAktif('masuk');
    final anggota = await db.anggotaAktif();
    if (!mounted) return;
    setState(() {
      _kategori = kategori;
      _anggota = anggota;
    });
  }

  Future<void> _pilihKategori(Kategori k) async {
    final periode = await DatabaseHelper.instance.periodeByKategori(k.id);
    if (!mounted) return;
    setState(() {
      _kategoriDipilih = k;
      _periode = periode;
      _periodeDipilih = null;
      _anggotaDipilih = null;
      _dibayar = {};
      _jumlahController.clear();
      _pesanError = null;
    });
  }

  Future<void> _pilihPeriode(Periode p) async {
    final status = await DatabaseHelper.instance.statusBayar(p.id!);
    if (!mounted) return;
    setState(() {
      _periodeDipilih = p;
      _anggotaDipilih = null;
      _dibayar = {for (final s in status) s.anggotaId: s.dibayar};
      _jumlahController.clear();
      _pesanError = null;
    });
  }

  int _sisa(Anggota a) {
    final nominal = _periodeDipilih!.nominalPerAnggota;
    return nominal - (_dibayar[a.id!] ?? 0);
  }

  void _pilihAnggota(Anggota a) {
    setState(() {
      _anggotaDipilih = a;
      _jumlahController.text = _sisa(a).toString();
      _pesanError = null;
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
    if (_kategoriDipilih == null) {
      pesan = 'Pilih kategori dulu';
    } else if (_periodeDipilih == null) {
      pesan = 'Pilih periode dulu';
    } else if (_anggotaDipilih == null) {
      pesan = 'Pilih anggota dulu';
    } else if (jumlah == null || jumlah <= 0) {
      pesan = 'Jumlah harus lebih dari 0';
    } else {
      final sisa = _sisa(_anggotaDipilih!);
      if (sisa <= 0) {
        pesan = '${_anggotaDipilih!.nama} sudah lunas di periode ini';
      } else if (jumlah > sisa) {
        pesan = 'Jumlah melebihi sisa yang harus dibayar (${rupiah(sisa)})';
      }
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
        jenis: 'masuk',
        kategoriId: _kategoriDipilih!.id,
        jumlah: jumlah!,
        anggotaId: _anggotaDipilih!.id,
        periodeId: _periodeDipilih!.id,
        keterangan: keterangan.isEmpty ? null : keterangan,
      ),
    );
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catat pembayaran')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Kategori'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final k in _kategori)
                ChoiceChip(
                  label: Text(k.nama),
                  selected: _kategoriDipilih?.id == k.id,
                  onSelected: (_) => _pilihKategori(k),
                ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Periode'),
          const SizedBox(height: 8),
          if (_kategoriDipilih == null)
            const Text('Pilih kategori dulu')
          else if (_periode.isEmpty)
            const Text(
              'Belum ada periode untuk kategori ini. '
              'Buat dulu lewat menu Periode.',
            )
          else
            Wrap(
              spacing: 8,
              children: [
                for (final p in _periode)
                  ChoiceChip(
                    label: Text(p.nama),
                    selected: _periodeDipilih?.id == p.id,
                    onSelected: (_) => _pilihPeriode(p),
                  ),
              ],
            ),
          const SizedBox(height: 16),
          const Text('Anggota'),
          const SizedBox(height: 8),
          if (_periodeDipilih == null)
            const Text('Pilih periode dulu')
          else if (_anggota.isEmpty)
            const Text('Belum ada anggota aktif')
          else
            Wrap(
              spacing: 8,
              children: [for (final a in _anggota) _chipAnggota(a)],
            ),
          if (_anggotaDipilih != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Sisa yang harus dibayar: ${rupiah(_sisa(_anggotaDipilih!))}',
              ),
            ),
          const SizedBox(height: 16),
          TextField(
            controller: _jumlahController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(labelText: 'Jumlah (Rp)'),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Tanggal bayar'),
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
