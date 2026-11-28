import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'database_helper.dart';
import 'format.dart';
import 'laporan.dart';
import 'periode.dart';

class HalamanLaporan extends StatelessWidget {
  const HalamanLaporan({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Laporan'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Per periode'),
              Tab(text: 'Ringkasan kas'),
            ],
          ),
        ),
        body: const TabBarView(children: [_TabPeriode(), _TabRingkasan()]),
      ),
    );
  }
}

class _PratinjauTeks extends StatelessWidget {
  final String teks;

  const _PratinjauTeks({required this.teks});

  Future<void> _salin(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: teks));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Laporan disalin. Tempel di WhatsApp.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SelectableText(teks),
          ),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: () => _salin(context),
          icon: const Icon(Icons.copy),
          label: const Text('Salin teks'),
        ),
      ],
    );
  }
}

class _TabPeriode extends StatefulWidget {
  const _TabPeriode();

  @override
  State<_TabPeriode> createState() => _TabPeriodeState();
}

class _TabPeriodeState extends State<_TabPeriode> {
  List<Periode> _periode = [];
  Periode? _dipilih;
  String? _teks;
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final hasil = await DatabaseHelper.instance.semuaPeriode();
    if (!mounted) return;
    setState(() {
      _periode = hasil;
      _memuat = false;
    });
  }

  Future<void> _pilih(Periode p) async {
    final status = await DatabaseHelper.instance.statusBayar(p.id!);
    if (!mounted) return;
    setState(() {
      _dipilih = p;
      _teks = laporanPeriode(p, status);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_memuat) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_periode.isEmpty) {
      return const Center(child: Text('Belum ada periode'));
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Pilih periode'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final p in _periode)
              ChoiceChip(
                label: Text(p.nama),
                selected: _dipilih?.id == p.id,
                onSelected: (_) => _pilih(p),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (_teks != null) _PratinjauTeks(teks: _teks!),
      ],
    );
  }
}

class _TabRingkasan extends StatefulWidget {
  const _TabRingkasan();

  @override
  State<_TabRingkasan> createState() => _TabRingkasanState();
}

class _TabRingkasanState extends State<_TabRingkasan> {
  DateTime? _dari;
  DateTime? _sampai;
  String? _teks;
  String? _pesanError;

  Future<void> _pilihTanggal({required bool dari}) async {
    final awal = (dari ? _dari : _sampai) ?? DateTime.now();
    final hasil = await showDatePicker(
      context: context,
      initialDate: awal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (hasil == null || !mounted) return;
    setState(() {
      if (dari) {
        _dari = hasil;
      } else {
        _sampai = hasil;
      }
      _teks = null;
      _pesanError = null;
    });
  }

  void _semuaWaktu() {
    setState(() {
      _dari = null;
      _sampai = null;
      _teks = null;
      _pesanError = null;
    });
  }

  Future<void> _buat() async {
    if (_dari != null && _sampai != null && _sampai!.isBefore(_dari!)) {
      setState(() {
        _pesanError = 'Tanggal sampai tidak boleh sebelum tanggal dari';
      });
      return;
    }
    final dari = _dari == null ? null : tanggalIso(_dari!);
    final sampai = _sampai == null ? null : tanggalIso(_sampai!);

    final db = DatabaseHelper.instance;
    final saldo = await db.saldo();
    final perKategori = await db.ringkasanKategori(dari: dari, sampai: sampai);
    final pengeluaran = await db.pengeluaranDalam(dari: dari, sampai: sampai);
    if (!mounted) return;
    setState(() {
      _pesanError = null;
      _teks = laporanRingkasan(
        dari: dari,
        sampai: sampai,
        saldoSaatIni: saldo,
        perKategori: perKategori,
        pengeluaran: pengeluaran,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Dari tanggal'),
          subtitle: Text(_dari == null ? 'Semua' : tanggalIso(_dari!)),
          trailing: const Icon(Icons.calendar_today),
          onTap: () => _pilihTanggal(dari: true),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Sampai tanggal'),
          subtitle: Text(_sampai == null ? 'Semua' : tanggalIso(_sampai!)),
          trailing: const Icon(Icons.calendar_today),
          onTap: () => _pilihTanggal(dari: false),
        ),
        Row(
          children: [
            FilledButton(onPressed: _buat, child: const Text('Buat laporan')),
            const SizedBox(width: 8),
            TextButton(
              onPressed: _semuaWaktu,
              child: const Text('Semua waktu'),
            ),
          ],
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
        if (_teks != null) _PratinjauTeks(teks: _teks!),
      ],
    );
  }
}
