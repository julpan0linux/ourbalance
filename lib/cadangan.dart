import 'dart:convert';

const versiSkema = 2;
const namaAplikasi = 'kas_kontrakan';

const kolomTabel = <String, List<String>>{
  'kategori': ['id', 'nama', 'jenis', 'aktif'],
  'anggota': ['id', 'nama', 'aktif'],
  'periode': [
    'id',
    'nama',
    'kategori_id',
    'nominal_per_anggota',
    'tanggal_mulai',
    'tanggal_selesai',
  ],
  'transaksi': [
    'id',
    'tanggal',
    'jenis',
    'kategori_id',
    'jumlah',
    'anggota_id',
    'periode_id',
    'keterangan',
    'dibatalkan',
    'alasan_batal',
  ],
};

class Cadangan {
  final int versi;
  final String? dibuat;
  final Map<String, List<Map<String, Object?>>> tabel;

  const Cadangan({
    required this.versi,
    required this.dibuat,
    required this.tabel,
  });

  int get jumlahAnggota => tabel['anggota']!.length;
  int get jumlahTransaksi => tabel['transaksi']!.length;
}

String susunCadangan(
  Map<String, List<Map<String, Object?>>> tabel, {
  DateTime? waktu,
}) {
  final data = <String, Object?>{
    'aplikasi': namaAplikasi,
    'versi_skema': versiSkema,
    'dibuat': (waktu ?? DateTime.now()).toIso8601String(),
    ...tabel,
  };
  return const JsonEncoder.withIndent('  ').convert(data);
}

Object? _urai(String teks) {
  try {
    return jsonDecode(teks);
  } on FormatException {
    throw const FormatException(
      'Berkas ini bukan cadangan yang valid (bukan format JSON).',
    );
  }
}

Cadangan bacaCadangan(String teks) {
  final mentah = _urai(teks);
  if (mentah is! Map) {
    throw const FormatException('Isi berkas tidak dikenali sebagai cadangan.');
  }
  if (mentah['aplikasi'] != namaAplikasi) {
    throw const FormatException('Berkas ini bukan cadangan Kas Kontrakan.');
  }
  final versi = mentah['versi_skema'];
  if (versi is! int || versi < 1) {
    throw const FormatException('Nomor versi cadangan tidak valid.');
  }
  if (versi > versiSkema) {
    throw const FormatException(
      'Cadangan ini dibuat oleh versi aplikasi yang lebih baru.',
    );
  }

  final tabel = <String, List<Map<String, Object?>>>{};
  for (final nama in kolomTabel.keys) {
    final isi = mentah[nama];
    if (isi is! List) {
      throw FormatException('Bagian "$nama" tidak ditemukan di cadangan.');
    }
    final baris = <Map<String, Object?>>[];
    for (final b in isi) {
      if (b is! Map) {
        throw FormatException('Bagian "$nama" berisi data yang rusak.');
      }
      baris.add({
        for (final kolom in kolomTabel[nama]!)
          if (b.containsKey(kolom)) kolom: b[kolom],
      });
    }
    tabel[nama] = baris;
  }

  final dibuat = mentah['dibuat'];
  return Cadangan(
    versi: versi,
    dibuat: dibuat is String ? dibuat : null,
    tabel: tabel,
  );
}