import 'package:material_ui/material_ui.dart';

import 'database_helper.dart';
import 'format.dart';
import 'periode.dart';
import 'status_bayar.dart';
import 'tema.dart';

class HalamanStatusPeriode extends StatefulWidget {
  final Periode periode;

  const HalamanStatusPeriode({super.key, required this.periode});

  @override
  State<HalamanStatusPeriode> createState() => _HalamanStatusPeriodeState();
}

class _HalamanStatusPeriodeState extends State<HalamanStatusPeriode> {
  List<StatusBayar> _daftar = [];
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final hasil = await DatabaseHelper.instance.statusBayar(widget.periode.id!);
    if (!mounted) return;
    setState(() {
      _daftar = hasil;
      _memuat = false;
    });
  }

  String _label(int dibayar, int nominal) {
    if (dibayar == 0) return 'Belum bayar';
    if (dibayar < nominal) return 'Kurang ${rupiah(nominal - dibayar)}';
    if (dibayar == nominal) return 'Lunas';
    return 'Lebih ${rupiah(dibayar - nominal)}';
  }

      Color _warna(BuildContext context, int dibayar, int nominal) {
    if (dibayar == 0) return warnaBelum(context);
    if (dibayar < nominal) return warnaKurang(context);
    if (dibayar == nominal) return warnaLunas(context);
    return warnaLebih(context);
  }

  @override
  Widget build(BuildContext context) {
    final nominal = widget.periode.nominalPerAnggota;
    final terkumpul = _daftar.fold<int>(0, (jumlah, s) => jumlah + s.dibayar);
    final target = nominal * _daftar.length;
    final lunas = _daftar.where((s) => s.dibayar >= nominal).length;

    return Scaffold(
      appBar: AppBar(title: Text(widget.periode.nama)),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${widget.periode.kategoriNama} • '
                              '${rupiah(nominal)} per anggota',
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${rupiah(terkumpul)} dari ${rupiah(target)}',
                              style:
                                  Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 4),
                            Text('$lunas dari ${_daftar.length} anggota lunas'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _daftar.isEmpty
                      ? const Center(child: Text('Belum ada anggota'))
                      : ListView.builder(
                          itemCount: _daftar.length,
                          itemBuilder: (context, index) {
                            final s = _daftar[index];
                            return ListTile(
                              title: Text(s.nama),
                              subtitle: Text('Dibayar ${rupiah(s.dibayar)}'),
                              trailing: Text(
                                _label(s.dibayar, nominal),
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: _warna(context, s.dibayar, nominal),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}