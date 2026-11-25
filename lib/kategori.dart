class Kategori {
  final int id;
  final String nama;
  final String jenis;
  final bool aktif;

  const Kategori({
    required this.id,
    required this.nama,
    required this.jenis,
    required this.aktif,
  });

  factory Kategori.fromMap(Map<String, Object?> map) {
    return Kategori(
      id: map['id'] as int,
      nama: map['nama'] as String,
      jenis: map['jenis'] as String,
      aktif: (map['aktif'] as int) == 1,
    );
  }
}