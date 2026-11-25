class Transaksi {
  final int? id;
  final String tanggal;
  final String jenis;
  final int kategoriId;
  final int jumlah;
  final int? anggotaId;
  final int? periodeId;
  final String? keterangan;
  final bool dibatalkan;
  final String? alasanBatal;
  final String? kategoriNama;
  final String? anggotaNama;
  final String? periodeNama;

  const Transaksi({
    this.id,
    required this.tanggal,
    required this.jenis,
    required this.kategoriId,
    required this.jumlah,
    this.anggotaId,
    this.periodeId,
    this.keterangan,
    this.dibatalkan = false,
    this.alasanBatal,
    this.kategoriNama,
    this.anggotaNama,
    this.periodeNama,
  });

  factory Transaksi.fromMap(Map<String, Object?> map) {
    return Transaksi(
      id: map['id'] as int,
      tanggal: map['tanggal'] as String,
      jenis: map['jenis'] as String,
      kategoriId: map['kategori_id'] as int,
      jumlah: map['jumlah'] as int,
      anggotaId: map['anggota_id'] as int?,
      periodeId: map['periode_id'] as int?,
      keterangan: map['keterangan'] as String?,
      dibatalkan: (map['dibatalkan'] as int) == 1,
      alasanBatal: map['alasan_batal'] as String?,
      kategoriNama: map['kategori_nama'] as String?,
      anggotaNama: map['anggota_nama'] as String?,
      periodeNama: map['periode_nama'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'tanggal': tanggal,
      'jenis': jenis,
      'kategori_id': kategoriId,
      'jumlah': jumlah,
      'anggota_id': anggotaId,
      'periode_id': periodeId,
      'keterangan': keterangan,
    };
  }
}