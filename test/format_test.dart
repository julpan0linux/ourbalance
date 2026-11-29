import 'package:flutter_test/flutter_test.dart';
import 'package:kas_kontrakan/format.dart';

void main() {
  group('rupiah', () {
    test('angka kecil tanpa pemisah ribuan', () {
      expect(rupiah(0), 'Rp 0');
      expect(rupiah(999), 'Rp 999');
    });

    test('memberi titik tiap tiga digit', () {
      expect(rupiah(1000), 'Rp 1.000');
      expect(rupiah(200000), 'Rp 200.000');
      expect(rupiah(1234567), 'Rp 1.234.567');
    });

    test('angka negatif: tanda minus di depan Rp', () {
      expect(rupiah(-50000), '-Rp 50.000');
    });
  });

  group('tanggalIso', () {
    test('menambah nol di depan bulan dan hari satu digit', () {
      expect(tanggalIso(DateTime(2026, 12, 1)), '2026-12-01');
      expect(tanggalIso(DateTime(2026, 5, 9)), '2026-05-09');
    });

    test('bulan dan hari dua digit tidak berubah', () {
      expect(tanggalIso(DateTime(2026, 11, 28)), '2026-11-28');
    });
  });

  group('tanggalIndo', () {
    test('mengubah format ISO ke tampilan Indonesia', () {
      expect(tanggalIndo('2026-12-01'), '1 Des 2026');
      expect(tanggalIndo('2026-05-09'), '9 Mei 2026');
    });

    test('masukan yang tidak valid dikembalikan apa adanya', () {
      expect(tanggalIndo('bukan-tanggal'), 'bukan-tanggal');
      expect(tanggalIndo('2026-12'), '2026-12');
      expect(tanggalIndo('2026-13-01'), '2026-13-01');
      expect(tanggalIndo('2026-xx-01'), '2026-xx-01');
    });
  });
}
