class StatusBayar {
  final int anggotaId;
  final String nama;
  final int dibayar;

  const StatusBayar({
    required this.anggotaId,
    required this.nama,
    required this.dibayar,
  });

  factory StatusBayar.fromMap(Map<String, Object?> map) {
    return StatusBayar(
      anggotaId: map['id'] as int,
      nama: map['nama'] as String,
      dibayar: map['dibayar'] as int,
    );
  }
}