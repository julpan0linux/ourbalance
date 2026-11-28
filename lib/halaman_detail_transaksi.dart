import 'package:material_ui/material_ui.dart';

import 'database_helper.dart';
import 'format.dart';
import 'halaman_ubah_transaksi.dart';
import 'transaksi.dart';

class HalamanDetailTransaksi extends StatefulWidget {
  final Transaksi transaksi;

  const HalamanDetailTransaksi({super.key, required this.transaksi});

  @override
  State<HalamanDetailTransaksi> createState() => _HalamanDetailTransaksiState();
}

class _HalamanDetailTransaksiState extends State<HalamanDetailTransaksi> {
  Future<void> _ubah() async {
    final berubah = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => HalamanUbahTransaksi(transaksi: widget.transaksi),
      ),
    );
    if (berubah == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _batalkan() async {
    String alasan = '';
    String? pesan;

    final hasil = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialog) {
            return AlertDialog(
              title: const Text('Batalkan transaksi?'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Transaksi ini tidak akan dihitung ke saldo dan status '
                    'bayar. Riwayatnya tetap tampil dengan alasan pembatalan, '
                    'dan tidak bisa dipulihkan.',
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Alasan pembatalan',
                    ),
                    onChanged: (nilai) {
                      alasan = nilai;
                    },
                  ),
                  if (pesan != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        pesan!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Kembali'),
                ),
                FilledButton(
                  onPressed: () async {
                    final bersih = alasan.trim();
                    if (bersih.isEmpty) {
                      setDialog(() {
                        pesan = 'Alasan wajib diisi';
                      });
                      return;
                    }
                    await DatabaseHelper.instance.batalkanTransaksi(
                      widget.transaksi.id!,
                      bersih,
                    );
                    if (!context.mounted) return;
                    Navigator.pop(context, true);
                  },
                  child: const Text('Batalkan transaksi'),
                ),
              ],
            );
          },
        );
      },
    );

    if (hasil == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  Widget _baris(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110, child: Text(label)),
          Expanded(child: Text(nilai)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.transaksi;
    final masuk = t.jenis == 'masuk';

    return Scaffold(
      appBar: AppBar(title: const Text('Detail transaksi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${masuk ? '+' : '-'}${rupiah(t.jumlah)}',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          _baris('Jenis', masuk ? 'Pemasukan' : 'Pengeluaran'),
          _baris('Kategori', t.kategoriNama ?? '-'),
          if (t.anggotaNama != null) _baris('Anggota', t.anggotaNama!),
          if (t.periodeNama != null) _baris('Periode', t.periodeNama!),
          _baris('Tanggal', t.tanggal),
          if (t.keterangan != null) _baris('Keterangan', t.keterangan!),
          if (t.dibatalkan) ...[
            const SizedBox(height: 8),
            _baris('Status', 'Dibatalkan'),
            _baris('Alasan', t.alasanBatal ?? '-'),
          ],
          const SizedBox(height: 24),
          if (!t.dibatalkan) ...[
            FilledButton(onPressed: _ubah, child: const Text('Ubah')),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _batalkan,
              child: const Text('Batalkan transaksi'),
            ),
          ],
        ],
      ),
    );
  }
}