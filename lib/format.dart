String rupiah(int nilai) {
  final teks = nilai.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < teks.length; i++) {
    if (i > 0 && (teks.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(teks[i]);
  }
  return '${nilai < 0 ? '-' : ''}Rp $buffer';
}

String tanggalIso(DateTime d) {
  final bulan = d.month.toString().padLeft(2, '0');
  final hari = d.day.toString().padLeft(2, '0');
  return '${d.year}-$bulan-$hari';
}

const _namaBulan = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String tanggalIndo(String iso) {
  final bagian = iso.split('-');
  if (bagian.length != 3) return iso;
  final bulan = int.tryParse(bagian[1]);
  final hari = int.tryParse(bagian[2]);
  if (bulan == null || hari == null || bulan < 1 || bulan > 12) return iso;
  return '$hari ${_namaBulan[bulan - 1]} ${bagian[0]}';
}