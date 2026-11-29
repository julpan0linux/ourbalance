import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kas_kontrakan/cadangan.dart';

Map<String, List<Map<String, Object?>>> contohTabel() => {
      'kategori': [
        {'id': 1, 'nama': 'Sewa', 'jenis': 'masuk', 'aktif': 1},
      ],
      'anggota': [
        {'id': 1, 'nama': 'Andi', 'aktif': 1},
      ],
      'periode': [],
      'transaksi': [
        {
          'id': 1,
          'tanggal': '2026-12-01',
          'jenis': 'masuk',
          'kategori_id': 1,
          'jumlah': 200000,
          'anggota_id': 1,
          'periode_id': null,
          'keterangan': 'Sewa Desember',
          'dibatalkan': 0,
          'alasan_batal': null,
        },
      ],
    };

/// Membuat teks cadangan dari kerangka yang valid, lalu diubah seperlunya.
String buatTeks(void Function(Map<String, Object?> data) ubah) {
  final data = <String, Object?>{
    'aplikasi': namaAplikasi,
    'versi_skema': versiSkema,
    'dibuat': '2026-11-29T12:00:00.000',
    ...contohTabel(),
  };
  ubah(data);
  return jsonEncode(data);
}

Matcher galatDenganPesan(String potongan) => throwsA(
      isA<FormatException>().having(
        (e) => e.message,
        'message',
        contains(potongan),
      ),
    );

void main() {
  group('susunCadangan lalu bacaCadangan', () {
    test('data kembali persis sama setelah bolak-balik', () {
      final teks = susunCadangan(
        contohTabel(),
        waktu: DateTime(2026, 11, 29, 12),
      );
      final hasil = bacaCadangan(teks);

      expect(hasil.versi, versiSkema);
      expect(hasil.dibuat, '2026-11-29T12:00:00.000');
      expect(hasil.jumlahAnggota, 1);
      expect(hasil.jumlahTransaksi, 1);
      expect(hasil.tabel, equals(contohTabel()));
    });

    test('teks cadangan memuat penanda aplikasi dan versi skema', () {
      final teks = susunCadangan(contohTabel());
      final peta = jsonDecode(teks) as Map<String, dynamic>;

      expect(peta['aplikasi'], namaAplikasi);
      expect(peta['versi_skema'], versiSkema);
    });
  });

  group('bacaCadangan menolak berkas yang salah', () {
    test('bukan JSON', () {
      expect(
        () => bacaCadangan('halo, ini bukan json'),
        galatDenganPesan('bukan format JSON'),
      );
    });

    test('JSON valid tetapi bukan objek', () {
      expect(() => bacaCadangan('[1, 2, 3]'), galatDenganPesan('tidak dikenali'));
    });

    test('cadangan dari aplikasi lain', () {
      final teks = buatTeks((d) => d['aplikasi'] = 'aplikasi_lain');
      expect(() => bacaCadangan(teks), galatDenganPesan('bukan cadangan OurBalance'));
    });

    test('nomor versi 0 atau bukan angka bulat', () {
      expect(
        () => bacaCadangan(buatTeks((d) => d['versi_skema'] = 0)),
        galatDenganPesan('Nomor versi'),
      );
      expect(
        () => bacaCadangan(buatTeks((d) => d['versi_skema'] = '2')),
        galatDenganPesan('Nomor versi'),
      );
    });

    test('versi lebih baru dari yang dikenal aplikasi', () {
      final teks = buatTeks((d) => d['versi_skema'] = versiSkema + 1);
      expect(() => bacaCadangan(teks), galatDenganPesan('lebih baru'));
    });

    test('salah satu tabel hilang', () {
      final teks = buatTeks((d) => d.remove('transaksi'));
      expect(() => bacaCadangan(teks), galatDenganPesan('"transaksi"'));
    });

    test('isi tabel bukan daftar objek', () {
      final teks = buatTeks((d) => d['transaksi'] = [1]);
      expect(() => bacaCadangan(teks), galatDenganPesan('rusak'));
    });
  });

  group('bacaCadangan menangani data lama dan data asing', () {
    test('cadangan lama tanpa kolom pembatalan tetap terbaca', () {
      final teks = buatTeks((d) {
        d['versi_skema'] = 1;
        d['transaksi'] = [
          {
            'id': 1,
            'tanggal': '2026-11-01',
            'jenis': 'keluar',
            'kategori_id': 1,
            'jumlah': 50000,
          },
        ];
      });
      final hasil = bacaCadangan(teks);
      final baris = hasil.tabel['transaksi']!.single;

      expect(hasil.versi, 1);
      expect(baris['jumlah'], 50000);
      expect(baris.containsKey('dibatalkan'), isFalse);
      expect(baris.containsKey('alasan_batal'), isFalse);
    });

    test('kolom yang tidak dikenal dibuang', () {
      final teks = buatTeks((d) {
        d['anggota'] = [
          {'id': 1, 'nama': 'Andi', 'aktif': 1, 'kolom_aneh': 'x'},
        ];
      });
      final baris = bacaCadangan(teks).tabel['anggota']!.single;

      expect(baris.containsKey('kolom_aneh'), isFalse);
      expect(baris['nama'], 'Andi');
    });
  });

  test('namaAplikasi tidak boleh diubah agar cadangan lama tetap bisa dipulihkan', () {
    expect(namaAplikasi, 'kas_kontrakan');
  });
}
