class Periode {
  final int? id;
  final String nama;
  final int kategoriId;
  final int nominalPerAnggota;
  final String tanggalMulai;
  final String tanggalSelesai;
  final String? kategoriNama;

  const Periode({
    this.id,
    required this.nama,
    required this.kategoriId,
    required this.nominalPerAnggota,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    this.kategoriNama,
  });

  factory Periode.fromMap(Map<String, Object?> map) {
    return Periode(
      id: map['id'] as int,
      nama: map['nama'] as String,
      kategoriId: map['kategori_id'] as int,
      nominalPerAnggota: map['nominal_per_anggota'] as int,
      tanggalMulai: map['tanggal_mulai'] as String,
      tanggalSelesai: map['tanggal_selesai'] as String,
      kategoriNama: map['kategori_nama'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'nama': nama,
      'kategori_id': kategoriId,
      'nominal_per_anggota': nominalPerAnggota,
      'tanggal_mulai': tanggalMulai,
      'tanggal_selesai': tanggalSelesai,
    };
  }
}