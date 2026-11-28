import 'package:material_ui/material_ui.dart';

import 'anggota.dart';
import 'database_helper.dart';

class HalamanAnggota extends StatefulWidget {
  const HalamanAnggota({super.key});

  @override
  State<HalamanAnggota> createState() => _HalamanAnggotaState();
}

class _HalamanAnggotaState extends State<HalamanAnggota> {
  List<Anggota> _daftar = [];

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final hasil = await DatabaseHelper.instance.semuaAnggota();
    if (!mounted) return;
    setState(() {
      _daftar = hasil;
    });
  }

  Future<void> _dialogNama({Anggota? anggota}) async {
    String nama = anggota?.nama ?? '';
    String? pesan;

    final hasil = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialog) {
            return AlertDialog(
              title: Text(
                anggota == null ? 'Tambah anggota' : 'Ubah nama anggota',
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    initialValue: nama,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Nama'),
                    onChanged: (nilai) {
                      nama = nilai;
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
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () async {
                    final bersih = nama.trim();
                    if (bersih.isEmpty) {
                      setDialog(() {
                        pesan = 'Nama wajib diisi';
                      });
                      return;
                    }
                    final db = DatabaseHelper.instance;
                    if (await db.anggotaSudahAda(
                      bersih,
                      kecualiId: anggota?.id,
                    )) {
                      setDialog(() {
                        pesan = 'Nama itu sudah dipakai anggota lain';
                      });
                      return;
                    }
                    if (anggota == null) {
                      await db.tambahAnggota(Anggota(nama: bersih));
                    } else {
                      await db.ubahNamaAnggota(anggota.id!, bersih);
                    }
                    if (!context.mounted) return;
                    Navigator.pop(context, true);
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (hasil == true) {
      await _muat();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Anggota')),
      body: _daftar.isEmpty
          ? const Center(child: Text('Belum ada anggota'))
          : Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text('Ketuk nama untuk mengubahnya.'),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: _daftar.length,
                    itemBuilder: (context, index) {
                      final a = _daftar[index];
                      return ListTile(
                        title: Text(
                          a.nama,
                          style: a.aktif
                              ? null
                              : TextStyle(
                                  color: Theme.of(context).disabledColor,
                                ),
                        ),
                        subtitle: Text(a.aktif ? 'Aktif' : 'Tidak aktif'),
                        onTap: () => _dialogNama(anggota: a),
                        trailing: Switch(
                          value: a.aktif,
                          onChanged: (nilai) async {
                            await DatabaseHelper.instance.ubahStatusAnggota(
                              a.id!,
                              nilai,
                            );
                            await _muat();
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _dialogNama(),
        child: const Icon(Icons.person_add),
      ),
    );
  }
}
