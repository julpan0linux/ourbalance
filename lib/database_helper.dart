import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'anggota.dart';
import 'kategori.dart';
import 'periode.dart';
import 'status_bayar.dart';
import 'transaksi.dart';
import 'ringkasan_kategori.dart';
import 'cadangan.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _buka();
    return _db!;
  }

  Future<Database> _buka() async {
    final folder = await getDatabasesPath();
    final lokasi = join(folder, 'kas_kontrakan.db');
    return openDatabase(
      lokasi,
      version: versiSkema,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _buatTabel,
      onUpgrade: _naikVersi,
    );
  }

  Future<void> _naikVersi(Database db, int versiLama, int versiBaru) async {
    if (versiLama < 2) {
      await db.execute(
        'ALTER TABLE transaksi '
        'ADD COLUMN dibatalkan INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute('ALTER TABLE transaksi ADD COLUMN alasan_batal TEXT');
    }
  }

  Future<void> _buatTabel(Database db, int version) async {
    await db.execute('''
      CREATE TABLE anggota (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        aktif INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE kategori (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        jenis TEXT NOT NULL CHECK (jenis IN ('masuk', 'keluar')),
        aktif INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE periode (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        kategori_id INTEGER NOT NULL,
        nominal_per_anggota INTEGER NOT NULL,
        tanggal_mulai TEXT NOT NULL,
        tanggal_selesai TEXT NOT NULL,
        FOREIGN KEY (kategori_id) REFERENCES kategori (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tanggal TEXT NOT NULL,
        jenis TEXT NOT NULL CHECK (jenis IN ('masuk', 'keluar')),
        kategori_id INTEGER NOT NULL,
        jumlah INTEGER NOT NULL,
        anggota_id INTEGER,
        periode_id INTEGER,
        keterangan TEXT,
        dibatalkan INTEGER NOT NULL DEFAULT 0,
        alasan_batal TEXT,
        FOREIGN KEY (kategori_id) REFERENCES kategori (id),
        FOREIGN KEY (anggota_id) REFERENCES anggota (id),
        FOREIGN KEY (periode_id) REFERENCES periode (id)
      )
    ''');

    final kategoriAwal = [
      {'nama': 'Sewa', 'jenis': 'masuk'},
      {'nama': 'Iuran', 'jenis': 'masuk'},
      {'nama': 'Setoran sewa', 'jenis': 'keluar'},
      {'nama': 'Belanja', 'jenis': 'keluar'},
      {'nama': 'Wifi', 'jenis': 'keluar'},
      {'nama': 'Listrik', 'jenis': 'keluar'},
      {'nama': 'Lain-lain', 'jenis': 'keluar'},
    ];
    for (final k in kategoriAwal) {
      await db.insert('kategori', k);
    }
  }

  Future<int> tambahAnggota(Anggota anggota) async {
    final db = await database;
    return db.insert('anggota', anggota.toMap());
  }

  Future<List<Anggota>> semuaAnggota() async {
    final db = await database;
    final hasil = await db.query('anggota', orderBy: 'nama COLLATE NOCASE');
    return hasil.map(Anggota.fromMap).toList();
  }

  Future<void> ubahStatusAnggota(int id, bool aktif) async {
    final db = await database;
    await db.update(
      'anggota',
      {'aktif': aktif ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Kategori>> kategoriAktif(String jenis) async {
    final db = await database;
    final hasil = await db.query(
      'kategori',
      where: 'jenis = ? AND aktif = 1',
      whereArgs: [jenis],
      orderBy: 'id',
    );
    return hasil.map(Kategori.fromMap).toList();
  }

  Future<int> tambahPeriode(Periode periode) async {
    final db = await database;
    return db.insert('periode', periode.toMap());
  }

  Future<List<Periode>> semuaPeriode() async {
    final db = await database;
    final hasil = await db.rawQuery('''
      SELECT p.*, k.nama AS kategori_nama
      FROM periode p
      JOIN kategori k ON k.id = p.kategori_id
      ORDER BY p.tanggal_mulai DESC, p.id DESC
    ''');
    return hasil.map(Periode.fromMap).toList();
  }

  Future<List<Anggota>> anggotaAktif() async {
    final db = await database;
    final hasil = await db.query(
      'anggota',
      where: 'aktif = 1',
      orderBy: 'nama COLLATE NOCASE',
    );
    return hasil.map(Anggota.fromMap).toList();
  }

  Future<List<Periode>> periodeByKategori(int kategoriId) async {
    final db = await database;
    final hasil = await db.rawQuery(
      '''
      SELECT p.*, k.nama AS kategori_nama
      FROM periode p
      JOIN kategori k ON k.id = p.kategori_id
      WHERE p.kategori_id = ?
      ORDER BY p.tanggal_mulai DESC, p.id DESC
    ''',
      [kategoriId],
    );
    return hasil.map(Periode.fromMap).toList();
  }

  Future<int> tambahTransaksi(Transaksi transaksi) async {
    final db = await database;
    return db.insert('transaksi', transaksi.toMap());
  }

  Future<List<Transaksi>> semuaTransaksi() async {
    final db = await database;
    final hasil = await db.rawQuery('''
      SELECT t.*,
             k.nama AS kategori_nama,
             a.nama AS anggota_nama,
             p.nama AS periode_nama
      FROM transaksi t
      JOIN kategori k ON k.id = t.kategori_id
      LEFT JOIN anggota a ON a.id = t.anggota_id
      LEFT JOIN periode p ON p.id = t.periode_id
      ORDER BY t.tanggal DESC, t.id DESC
    ''');
    return hasil.map(Transaksi.fromMap).toList();
  }

  Future<int> saldo() async {
    final db = await database;
    final hasil = await db.rawQuery('''
      SELECT COALESCE(
        SUM(CASE WHEN jenis = 'masuk' THEN jumlah ELSE -jumlah END), 0
      ) AS saldo
      FROM transaksi
      WHERE dibatalkan = 0
    ''');
    return hasil.first['saldo'] as int;
  }

  Future<List<StatusBayar>> statusBayar(int periodeId) async {
    final db = await database;
    final hasil = await db.rawQuery(
      '''
      SELECT a.id, a.nama, COALESCE(SUM(t.jumlah), 0) AS dibayar
      FROM anggota a
      LEFT JOIN transaksi t
        ON t.anggota_id = a.id
       AND t.periode_id = ?
       AND t.jenis = 'masuk'
       AND t.dibatalkan = 0
      WHERE a.aktif = 1 OR t.id IS NOT NULL
      GROUP BY a.id, a.nama
      ORDER BY a.nama COLLATE NOCASE
    ''',
      [periodeId],
    );
    return hasil.map(StatusBayar.fromMap).toList();
  }

  Future<List<Kategori>> semuaKategori() async {
    final db = await database;
    final hasil = await db.query(
      'kategori',
      orderBy: "CASE jenis WHEN 'masuk' THEN 0 ELSE 1 END, id",
    );
    return hasil.map(Kategori.fromMap).toList();
  }

  Future<bool> kategoriSudahAda(
    String nama,
    String jenis, {
    int? kecualiId,
  }) async {
    final db = await database;
    final hasil = await db.query(
      'kategori',
      where: 'LOWER(nama) = LOWER(?) AND jenis = ? AND id != ?',
      whereArgs: [nama, jenis, kecualiId ?? -1],
    );
    return hasil.isNotEmpty;
  }

  Future<int> tambahKategori(String nama, String jenis) async {
    final db = await database;
    return db.insert('kategori', {'nama': nama, 'jenis': jenis});
  }

  Future<void> ubahNamaKategori(int id, String nama) async {
    final db = await database;
    await db.update(
      'kategori',
      {'nama': nama},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> ubahStatusKategori(int id, bool aktif) async {
    final db = await database;
    await db.update(
      'kategori',
      {'aktif': aktif ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Periode?> periodeById(int id) async {
    final db = await database;
    final hasil = await db.rawQuery(
      '''
      SELECT p.*, k.nama AS kategori_nama
      FROM periode p
      JOIN kategori k ON k.id = p.kategori_id
      WHERE p.id = ?
    ''',
      [id],
    );
    if (hasil.isEmpty) return null;
    return Periode.fromMap(hasil.first);
  }

  Future<void> ubahTransaksi(
    int id, {
    required String tanggal,
    required int jumlah,
    String? keterangan,
  }) async {
    final db = await database;
    await db.update(
      'transaksi',
      {'tanggal': tanggal, 'jumlah': jumlah, 'keterangan': keterangan},
      where: 'id = ? AND dibatalkan = 0',
      whereArgs: [id],
    );
  }

  Future<void> batalkanTransaksi(int id, String alasan) async {
    final db = await database;
    await db.update(
      'transaksi',
      {'dibatalkan': 1, 'alasan_batal': alasan},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<bool> anggotaSudahAda(String nama, {int? kecualiId}) async {
    final db = await database;
    final hasil = await db.query(
      'anggota',
      where: 'LOWER(nama) = LOWER(?) AND id != ?',
      whereArgs: [nama, kecualiId ?? -1],
    );
    return hasil.isNotEmpty;
  }

  Future<void> ubahNamaAnggota(int id, String nama) async {
    final db = await database;
    await db.update(
      'anggota',
      {'nama': nama},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> dibayarTertinggi(int periodeId) async {
    final db = await database;
    final hasil = await db.rawQuery(
      '''
      SELECT COALESCE(MAX(total), 0) AS tertinggi
      FROM (
        SELECT SUM(jumlah) AS total
        FROM transaksi
        WHERE periode_id = ? AND jenis = 'masuk' AND dibatalkan = 0
        GROUP BY anggota_id
      )
    ''',
      [periodeId],
    );
    return hasil.first['tertinggi'] as int;
  }

  Future<void> ubahPeriode(
    int id, {
    required String nama,
    required int nominalPerAnggota,
    required String tanggalMulai,
    required String tanggalSelesai,
  }) async {
    final db = await database;
    await db.update(
      'periode',
      {
        'nama': nama,
        'nominal_per_anggota': nominalPerAnggota,
        'tanggal_mulai': tanggalMulai,
        'tanggal_selesai': tanggalSelesai,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<RingkasanKategori>> ringkasanKategori({
    String? dari,
    String? sampai,
  }) async {
    final db = await database;
    final syarat = <String>['t.dibatalkan = 0'];
    final args = <Object?>[];
    if (dari != null) {
      syarat.add('t.tanggal >= ?');
      args.add(dari);
    }
    if (sampai != null) {
      syarat.add('t.tanggal <= ?');
      args.add(sampai);
    }
    final hasil = await db.rawQuery('''
      SELECT k.nama, t.jenis, SUM(t.jumlah) AS total
      FROM transaksi t
      JOIN kategori k ON k.id = t.kategori_id
      WHERE ${syarat.join(' AND ')}
      GROUP BY k.id, k.nama, t.jenis
      ORDER BY total DESC
    ''', args);
    return hasil.map(RingkasanKategori.fromMap).toList();
  }

  Future<List<Transaksi>> pengeluaranDalam({
    String? dari,
    String? sampai,
  }) async {
    final db = await database;
    final syarat = <String>["t.jenis = 'keluar'", 't.dibatalkan = 0'];
    final args = <Object?>[];
    if (dari != null) {
      syarat.add('t.tanggal >= ?');
      args.add(dari);
    }
    if (sampai != null) {
      syarat.add('t.tanggal <= ?');
      args.add(sampai);
    }
    final hasil = await db.rawQuery('''
      SELECT t.*, k.nama AS kategori_nama
      FROM transaksi t
      JOIN kategori k ON k.id = t.kategori_id
      WHERE ${syarat.join(' AND ')}
      ORDER BY t.tanggal ASC, t.id ASC
    ''', args);
    return hasil.map(Transaksi.fromMap).toList();
  }

  Future<Map<String, List<Map<String, Object?>>>> ambilSemuaTabel() async {
    final db = await database;
    final hasil = <String, List<Map<String, Object?>>>{};
    for (final nama in kolomTabel.keys) {
      hasil[nama] = await db.query(nama, orderBy: 'id');
    }
    return hasil;
  }

  Future<void> gantiSemuaData(Cadangan cadangan) async {
    final db = await database;
    await db.transaction((txn) async {
      for (final nama in ['transaksi', 'periode', 'anggota', 'kategori']) {
        await txn.delete(nama);
      }
      for (final nama in ['kategori', 'anggota', 'periode', 'transaksi']) {
        for (final baris in cadangan.tabel[nama]!) {
          await txn.insert(nama, baris);
        }
      }
    });
  }
}
