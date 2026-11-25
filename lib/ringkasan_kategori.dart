class RingkasanKategori {
  final String nama;
  final String jenis;
  final int total;

  const RingkasanKategori({
    required this.nama,
    required this.jenis,
    required this.total,
  });

  factory RingkasanKategori.fromMap(Map<String, Object?> map) {
    return RingkasanKategori(
      nama: map['nama'] as String,
      jenis: map['jenis'] as String,
      total: map['total'] as int,
    );
  }
}