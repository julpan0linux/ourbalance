import 'package:material_ui/material_ui.dart';

import 'database_helper.dart';
import 'format.dart';
import 'halaman_form_periode.dart';
import 'halaman_status_periode.dart';
import 'periode.dart';

class HalamanPeriode extends StatefulWidget {
  const HalamanPeriode({super.key});

  @override
  State<HalamanPeriode> createState() => _HalamanPeriodeState();
}

class _HalamanPeriodeState extends State<HalamanPeriode> {
  List<Periode> _daftar = [];

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final hasil = await DatabaseHelper.instance.semuaPeriode();
    if (!mounted) return;
    setState(() {
      _daftar = hasil;
    });
  }

  Future<void> _bukaForm({Periode? periode}) async {
    final disimpan = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => HalamanFormPeriode(periode: periode),
      ),
    );
    if (disimpan == true) {
      await _muat();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Periode')),
      body: _daftar.isEmpty
          ? const Center(child: Text('Belum ada periode'))
          : ListView.builder(
              itemCount: _daftar.length,
              itemBuilder: (context, index) {
                final p = _daftar[index];
                return ListTile(
                  isThreeLine: true,
                  title: Text(p.nama),
                  subtitle: Text(
                    '${p.kategoriNama} • ${rupiah(p.nominalPerAnggota)} per anggota\n'
                    '${p.tanggalMulai} s/d ${p.tanggalSelesai}',
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => HalamanStatusPeriode(periode: p),
                      ),
                    );
                  },
                  trailing: IconButton(
                    icon: const Icon(Icons.edit),
                    tooltip: 'Ubah periode',
                    onPressed: () => _bukaForm(periode: p),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _bukaForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}