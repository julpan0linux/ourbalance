class Anggota {
  final int? id;
  final String nama;
  final bool aktif;

  const Anggota({this.id, required this.nama, this.aktif = true});

  factory Anggota.fromMap(Map<String, Object?> map) {
    return Anggota(
      id: map['id'] as int,
      nama: map['nama'] as String,
      aktif: (map['aktif'] as int) == 1,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'nama': nama,
      'aktif': aktif ? 1 : 0,
    };
  }
}