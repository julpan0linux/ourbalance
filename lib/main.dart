import 'package:material_ui/material_ui.dart';

import 'database_helper.dart';
import 'format.dart';
import 'halaman_anggota.dart';
import 'halaman_detail_transaksi.dart';
import 'halaman_form_pembayaran.dart';
import 'halaman_form_pengeluaran.dart';
import 'halaman_kategori.dart';
import 'halaman_laporan.dart';
import 'halaman_periode.dart';
import 'tema.dart';
import 'transaksi.dart';
import 'halaman_cadangan.dart';

void main() {
  runApp(const KasKontrakanApp());
}

class KasKontrakanApp extends StatelessWidget {
  const KasKontrakanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OurBalance',
      theme: buatTema(),
      themeMode: ThemeMode.light,
      home: const HalamanBeranda(),
    );
  }
}

class HalamanBeranda extends StatefulWidget {
  const HalamanBeranda({super.key});

  @override
  State<HalamanBeranda> createState() => _HalamanBerandaState();
}

class _HalamanBerandaState extends State<HalamanBeranda> {
  int _saldo = 0;
  List<Transaksi> _transaksi = [];

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final db = DatabaseHelper.instance;
    final saldo = await db.saldo();
    final transaksi = await db.semuaTransaksi();
    if (!mounted) return;
    setState(() {
      _saldo = saldo;
      _transaksi = transaksi;
    });
  }

  Future<void> _bukaMenu(String pilihan) async {
    final Widget halaman = switch (pilihan) {
      'periode' => const HalamanPeriode(),
      'anggota' => const HalamanAnggota(),
      'kategori' => const HalamanKategori(),
      'cadangan' => const HalamanCadangan(),
      _ => const HalamanLaporan(),
    };
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => halaman),
    );
    await _muat();
  }

  Future<void> _pilihCatat() async {
    final pilihan = await showModalBottomSheet<String>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.arrow_downward),
                title: const Text('Catat pembayaran (masuk)'),
                onTap: () => Navigator.pop(context, 'masuk'),
              ),
              ListTile(
                leading: const Icon(Icons.arrow_upward),
                title: const Text('Catat pengeluaran (keluar)'),
                onTap: () => Navigator.pop(context, 'keluar'),
              ),
            ],
          ),
        );
      },
    );
    if (pilihan == null || !mounted) return;

    final Widget halaman = pilihan == 'masuk'
        ? const HalamanFormPembayaran()
        : const HalamanFormPengeluaran();
    final disimpan = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => halaman),
    );
    if (disimpan == true) {
      await _muat();
    }
  }

  Future<void> _bukaDetail(Transaksi t) async {
    final berubah = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => HalamanDetailTransaksi(transaksi: t),
      ),
    );
    if (berubah == true) {
      await _muat();
    }
  }

  String _labelTanggal(String iso) {
    final sekarang = DateTime.now();
    if (iso == tanggalIso(sekarang)) return 'Hari ini';
    final kemarin = sekarang.subtract(const Duration(days: 1));
    if (iso == tanggalIso(kemarin)) return 'Kemarin';
    return tanggalIndo(iso);
  }

  List<Object> _susunDaftar() {
    final hasil = <Object>[];
    String? tanggalTerakhir;
    for (final t in _transaksi) {
      if (t.tanggal != tanggalTerakhir) {
        hasil.add(t.tanggal);
        tanggalTerakhir = t.tanggal;
      }
      hasil.add(t);
    }
    return hasil;
  }

  Widget _kartuSaldo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: hitamPekat,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Saldo kas', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Text(
            rupiah(_saldo),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _judulTanggal(String iso) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 4),
      child: Text(
        _labelTanggal(iso),
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _baris(Transaksi t) {
    final masuk = t.jenis == 'masuk';
    final batal = t.dibatalkan;
    final redup = Theme.of(context).disabledColor;
    final judul = t.anggotaNama == null
        ? (t.kategoriNama ?? '')
        : '${t.kategoriNama} • ${t.anggotaNama}';
    final bagian = <String>[];
    if (t.periodeNama != null) bagian.add(t.periodeNama!);
    if (t.keterangan != null) bagian.add(t.keterangan!);
    if (batal) bagian.add('Dibatalkan');

    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: () => _bukaDetail(t),
      leading: CircleAvatar(
        backgroundColor: batal ? abuGaris : (masuk ? latarMasuk : latarKeluar),
        foregroundColor: batal ? redup : (masuk ? warnaMasuk : warnaKeluar),
        child: Icon(
          masuk ? Icons.arrow_downward : Icons.arrow_upward,
          size: 20,
        ),
      ),
      title: Text(
        judul,
        style: batal
            ? TextStyle(decoration: TextDecoration.lineThrough, color: redup)
            : null,
      ),
      subtitle: bagian.isEmpty ? null : Text(bagian.join(' • ')),
      trailing: Text(
        '${masuk ? '+' : '-'}${rupiah(t.jumlah)}',
        style: TextStyle(
          fontWeight: FontWeight.w600,
          decoration: batal ? TextDecoration.lineThrough : null,
          color: batal ? redup : (masuk ? warnaMasuk : warnaKeluar),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daftar = _susunDaftar();
    final kosong = _transaksi.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('OurBalance'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Menu',
            onSelected: _bukaMenu,
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'periode',
                child: Row(
                  children: [
                    Icon(Icons.event),
                    SizedBox(width: 12),
                    Text('Periode'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'anggota',
                child: Row(
                  children: [
                    Icon(Icons.group),
                    SizedBox(width: 12),
                    Text('Anggota'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'kategori',
                child: Row(
                  children: [
                    Icon(Icons.category),
                    SizedBox(width: 12),
                    Text('Kategori'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'laporan',
                child: Row(
                  children: [
                    Icon(Icons.description),
                    SizedBox(width: 12),
                    Text('Laporan'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'cadangan',
                child: Row(
                  children: [
                    Icon(Icons.backup),
                    SizedBox(width: 12),
                    Text('Cadangan'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        itemCount: kosong ? 2 : daftar.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) return _kartuSaldo();
          if (kosong) {
            return const Padding(
              padding: EdgeInsets.only(top: 48),
              child: Center(child: Text('Belum ada transaksi')),
            );
          }
          final item = daftar[index - 1];
          if (item is String) return _judulTanggal(item);
          return _baris(item as Transaksi);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _pilihCatat,
        tooltip: 'Catat',
        child: const Icon(Icons.add),
      ),
    );
  }
}
