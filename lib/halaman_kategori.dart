import 'package:material_ui/material_ui.dart';

import 'database_helper.dart';
import 'kategori.dart';

class HalamanKategori extends StatefulWidget {
  const HalamanKategori({super.key});

  @override
  State<HalamanKategori> createState() => _HalamanKategoriState();
}

class _HalamanKategoriState extends State<HalamanKategori> {
  List<Kategori> _daftar = [];

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final hasil = await DatabaseHelper.instance.semuaKategori();
    if (!mounted) return;
    setState(() {
      _daftar = hasil;
    });
  }

  Future<void> _dialogTambah() async {
    String nama = '';
    String jenis = 'masuk';
    String? pesan;

    final hasil = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialog) {
            return AlertDialog(
              title: const Text('Kategori baru'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(   
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Nama'),
                    onChanged: (nilai) {
                      nama = nilai;
                    },
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Masuk'),
                        selected: jenis == 'masuk',
                        onSelected: (_) {
                          setDialog(() {
                            jenis = 'masuk';
                          });
                        },
                      ),
                      ChoiceChip(
                        label: const Text('Keluar'),
                        selected: jenis == 'keluar',
                        onSelected: (_) {
                          setDialog(() {
                            jenis = 'keluar';
                          });
                        },
                      ),
                    ],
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
                    if (await db.kategoriSudahAda(bersih, jenis)) {
                      setDialog(() {
                        pesan = 'Kategori itu sudah ada';
                      });
                      return;
                    }
                    await db.tambahKategori(bersih, jenis);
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

  Future<void> _dialogUbahNama(Kategori k) async {
    String nama = k.nama;
    String? pesan;

    final hasil = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialog) {
            return AlertDialog(
              title: const Text('Ubah nama kategori'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    initialValue: k.nama,
                    autofocus: true,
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
                    if (await db.kategoriSudahAda(
                      bersih,
                      k.jenis,
                      kecualiId: k.id,
                    )) {
                      setDialog(() {
                        pesan = 'Kategori itu sudah ada';
                      });
                      return;
                    }
                    await db.ubahNamaKategori(k.id, bersih);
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
      appBar: AppBar(title: const Text('Kategori')),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              'Ketuk nama untuk mengubahnya. Kategori nonaktif tidak muncul '
              'di form, tetapi riwayatnya tetap ada.',
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _daftar.length,
              itemBuilder: (context, index) {
                final k = _daftar[index];
                final jenis = k.jenis == 'masuk' ? 'Masuk' : 'Keluar';
                return ListTile(
                  title: Text(
                    k.nama,
                    style: k.aktif
                        ? null
                        : TextStyle(color: Theme.of(context).disabledColor),
                  ),
                  subtitle: Text(k.aktif ? jenis : '$jenis • Nonaktif'),
                  onTap: () => _dialogUbahNama(k),
                  trailing: Switch(
                    value: k.aktif,
                    onChanged: (nilai) async {
                      await DatabaseHelper.instance
                          .ubahStatusKategori(k.id, nilai);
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
        onPressed: _dialogTambah,
        child: const Icon(Icons.add),
      ),
    );
  }
}