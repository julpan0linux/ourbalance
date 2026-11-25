import 'format.dart';
import 'periode.dart';
import 'ringkasan_kategori.dart';
import 'status_bayar.dart';
import 'transaksi.dart';

void _kelompok(
  StringBuffer b,
  String judul,
  List<StatusBayar> daftar,
  String Function(StatusBayar) baris,
) {
  if (daftar.isEmpty) return;
  b.writeln('*$judul (${daftar.length})*');
  for (final s in daftar) {
    b.writeln('- ${baris(s)}');
  }
  b.writeln();
}

String laporanPeriode(Periode p, List<StatusBayar> status) {
  final nominal = p.nominalPerAnggota;
  final lunas = status.where((s) => s.dibayar == nominal).toList();
  final lebih = status.where((s) => s.dibayar > nominal).toList();
  final kurang = status
      .where((s) => s.dibayar > 0 && s.dibayar < nominal)
      .toList();
  final belum = status.where((s) => s.dibayar == 0).toList();
  final terkumpul = status.fold<int>(0, (jumlah, s) => jumlah + s.dibayar);
  final target = nominal * status.length;

  final b = StringBuffer();
  b.writeln('*${p.nama}*');
  b.writeln('${p.kategoriNama} • ${rupiah(nominal)} per anggota');
  b.writeln(
    '${tanggalIndo(p.tanggalMulai)} - ${tanggalIndo(p.tanggalSelesai)}',
  );
  b.writeln('Per ${tanggalIndo(tanggalIso(DateTime.now()))}');
  b.writeln();

  if (status.isEmpty) {
    b.write('Belum ada anggota.');
    return b.toString();
  }

  _kelompok(b, 'Lunas', lunas, (s) => s.nama);
  _kelompok(
    b,
    'Lebih bayar',
    lebih,
    (s) => '${s.nama}: lebih ${rupiah(s.dibayar - nominal)}',
  );
  _kelompok(
    b,
    'Kurang',
    kurang,
    (s) => '${s.nama}: kurang ${rupiah(nominal - s.dibayar)}',
  );
  _kelompok(b, 'Belum bayar', belum, (s) => s.nama);
  b.write('Terkumpul: ${rupiah(terkumpul)} dari ${rupiah(target)}');
  return b.toString();
}

String laporanRingkasan({
  required String? dari,
  required String? sampai,
  required int saldoSaatIni,
  required List<RingkasanKategori> perKategori,
  required List<Transaksi> pengeluaran,
}) {
  final masuk = perKategori.where((r) => r.jenis == 'masuk').toList();
  final keluar = perKategori.where((r) => r.jenis == 'keluar').toList();
  final totalMasuk = masuk.fold<int>(0, (jumlah, r) => jumlah + r.total);
  final totalKeluar = keluar.fold<int>(0, (jumlah, r) => jumlah + r.total);

  final String rentang;
  if (dari == null && sampai == null) {
    rentang = 'Semua transaksi';
  } else if (dari != null && sampai != null) {
    rentang = '${tanggalIndo(dari)} - ${tanggalIndo(sampai)}';
  } else if (dari != null) {
    rentang = 'Mulai ${tanggalIndo(dari)}';
  } else {
    rentang = 'Sampai ${tanggalIndo(sampai!)}';
  }

  final b = StringBuffer();
  b.writeln('*Ringkasan Kas*');
  b.writeln(rentang);
  b.writeln('Per ${tanggalIndo(tanggalIso(DateTime.now()))}');
  b.writeln();
  b.writeln('*Saldo kas saat ini: ${rupiah(saldoSaatIni)}*');
  b.writeln();

  b.writeln('*Pemasukan: ${rupiah(totalMasuk)}*');
  for (final r in masuk) {
    b.writeln('- ${r.nama}: ${rupiah(r.total)}');
  }
  b.writeln();

  b.writeln('*Pengeluaran: ${rupiah(totalKeluar)}*');
  for (final r in keluar) {
    b.writeln('- ${r.nama}: ${rupiah(r.total)}');
  }
  b.writeln();

  b.writeln('Selisih (masuk - keluar): ${rupiah(totalMasuk - totalKeluar)}');

  if (pengeluaran.isNotEmpty) {
    b.writeln();
    b.writeln('*Rincian pengeluaran*');
    for (final t in pengeluaran) {
      final keterangan = t.keterangan == null ? '' : ': ${t.keterangan}';
      b.writeln(
        '- ${tanggalIndo(t.tanggal)} • ${t.kategoriNama}$keterangan '
        '(${rupiah(t.jumlah)})',
      );
    }
  }
  return b.toString().trimRight();
}
