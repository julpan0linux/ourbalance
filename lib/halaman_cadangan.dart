import 'dart:convert';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'cadangan.dart';
import 'database_helper.dart';
import 'format.dart';

class HalamanCadangan extends StatefulWidget {
  const HalamanCadangan({super.key});

  @override
  State<HalamanCadangan> createState() => _HalamanCadanganState();
}

class _HalamanCadanganState extends State<HalamanCadangan> {
  bool _sibuk = false;

  void _pesan(String teks) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<(Uint8List, String)> _siapkan() async {
    final tabel = await DatabaseHelper.instance.ambilSemuaTabel();
    final teks = susunCadangan(tabel);
    final nama = 'ourbalance-${tanggalIso(DateTime.now())}.json';
    return (Uint8List.fromList(utf8.encode(teks)), nama);
  }

  Future<void> _bagikan() async {
    setState(() {
      _sibuk = true;
    });
    try {
      final (bytes, nama) = await _siapkan();
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'application/json')],
          fileNameOverrides: [nama],
          title: 'Cadangan OurBalance',
        ),
      );
    } catch (e) {
      _pesan('Gagal membagikan cadangan: $e');
    } finally {
      if (mounted) {
        setState(() {
          _sibuk = false;
        });
      }
    }
  }

  Future<void> _simpan() async {
    setState(() {
      _sibuk = true;
    });
    try {
      final (bytes, nama) = await _siapkan();
      final lokasi = await FilePicker.saveFile(
        dialogTitle: 'Simpan cadangan',
        fileName: nama,
        bytes: bytes,
      );
      _pesan(lokasi == null ? 'Penyimpanan dibatalkan.' : 'Cadangan disimpan.');
    } catch (e) {
      _pesan('Gagal menyimpan cadangan: $e');
    } finally {
      if (mounted) {
        setState(() {
          _sibuk = false;
        });
      }
    }
  }

  Future<bool> _konfirmasiPulihkan(Cadangan c) async {
    final dibuat = c.dibuat;
    final tanggal = (dibuat != null && dibuat.length >= 10)
        ? tanggalIndo(dibuat.substring(0, 10))
        : 'tidak diketahui';
    final setuju = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Pulihkan data?'),
          content: Text(
            'Seluruh data saat ini (anggota, kategori, periode, dan '
            'transaksi) akan DIGANTI dengan isi cadangan ini.\n\n'
            'Dibuat: $tanggal\n'
            'Anggota: ${c.jumlahAnggota}\n'
            'Transaksi: ${c.jumlahTransaksi}\n\n'
            'Tindakan ini tidak bisa dibatalkan. Buat cadangan data saat ini '
            'lebih dulu kalau masih diperlukan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Pulihkan'),
            ),
          ],
        );
      },
    );
    return setuju == true;
  }

  Future<void> _pulihkan() async {
    setState(() {
      _sibuk = true;
    });
    try {
      final berkas = await FilePicker.pickFile();
      if (berkas == null) return;
      final bytes = await berkas.readAsBytes();
      final cadangan = bacaCadangan(utf8.decode(bytes, allowMalformed: true));
      if (!mounted) return;
      if (!await _konfirmasiPulihkan(cadangan)) return;
      await DatabaseHelper.instance.gantiSemuaData(cadangan);
      _pesan('Data berhasil dipulihkan.');
    } on FormatException catch (e) {
      _pesan(e.message);
    } catch (e) {
      _pesan('Pemulihan gagal, data lama tidak berubah: $e');
    } finally {
      if (mounted) {
        setState(() {
          _sibuk = false;
        });
      }
    }
  }

    Widget _aksi({
    required IconData ikon,
    required String judul,
    required String keterangan,
    required VoidCallback onTap,
  }) {
    return Padding(
      key: ValueKey(judul),
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Icon(ikon),
          title: Text(judul),
          subtitle: Text(keterangan),
          enabled: !_sibuk,
          onTap: onTap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cadangan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 4,
            child: _sibuk ? const LinearProgressIndicator() : null,
          ),
          const SizedBox(height: 8),
          const Text(
            'Cadangan berisi semua data: anggota, kategori, periode, dan '
            'transaksi (termasuk yang dibatalkan). Simpan berkasnya di tempat '
            'lain selain HP ini, misalnya Google Drive.',
          ),
          const SizedBox(height: 16),
          _aksi(
            ikon: Icons.share,
            judul: 'Bagikan cadangan',
            keterangan: 'Kirim berkas ke WhatsApp, Google Drive, atau email.',
            onTap: _bagikan,
          ),
          _aksi(
            ikon: Icons.save_alt,
            judul: 'Simpan ke HP',
            keterangan: 'Simpan berkas ke folder pilihanmu, misalnya Download.',
            onTap: _simpan,
          ),
          _aksi(
            ikon: Icons.restore,
            judul: 'Pulihkan dari berkas',
            keterangan: 'Ganti seluruh data saat ini dengan isi berkas.',
            onTap: _pulihkan,
          ),
        ],
      ),
    );
  }
}
