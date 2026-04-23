import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/farmer.dart';

class LocalDb {
  static Database? _db;

  static Future<Database> get db async {
    _db ??= await _init();
    return _db!;
  }

  static Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'farmtrack.db');
    return openDatabase(path, version: 1, onCreate: (db, _) async {
      await db.execute('''
        CREATE TABLE farmer (
          id TEXT PRIMARY KEY, name TEXT, district TEXT,
          village TEXT, phone TEXT, status TEXT,
          farmSizeHa REAL, season TEXT
        )
      ''');
      await db.execute('''
        CREATE TABLE coupon (
          code TEXT PRIMARY KEY, inputType TEXT, quantity TEXT,
          dealer TEXT, dealerLocation TEXT, redeemed INTEGER,
          redeemedDate TEXT
        )
      ''');
      await db.execute('''
        CREATE TABLE dealer (
          name TEXT PRIMARY KEY, location TEXT, district TEXT,
          phone TEXT, distanceKm REAL
        )
      ''');
    });
  }

  // ── Farmer ──────────────────────────────────────────────
  static Future<void> saveFarmer(Farmer f) async {
    final d = await db;
    await d.insert('farmer', {
      'id': f.id, 'name': f.name, 'district': f.district,
      'village': f.village, 'phone': f.phone, 'status': f.status,
      'farmSizeHa': f.farmSizeHa, 'season': f.season,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<Farmer?> getFarmer(String id) async {
    final d = await db;
    final rows = await d.query('farmer', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    final r = rows.first;
    return Farmer(
      id: r['id'] as String, name: r['name'] as String,
      district: r['district'] as String, village: r['village'] as String,
      phone: r['phone'] as String, status: r['status'] as String,
      farmSizeHa: r['farmSizeHa'] as double, season: r['season'] as String,
    );
  }

  // ── Coupons ─────────────────────────────────────────────
  static Future<void> saveCoupons(List<Coupon> coupons) async {
    final d = await db;
    final batch = d.batch();
    for (final c in coupons) {
      batch.insert('coupon', {
        'code': c.code, 'inputType': c.inputType, 'quantity': c.quantity,
        'dealer': c.dealer, 'dealerLocation': c.dealerLocation,
        'redeemed': c.redeemed ? 1 : 0, 'redeemedDate': c.redeemedDate,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  static Future<List<Coupon>> getCoupons() async {
    final d = await db;
    final rows = await d.query('coupon');
    return rows.map((r) => Coupon(
      code: r['code'] as String, inputType: r['inputType'] as String,
      quantity: r['quantity'] as String, dealer: r['dealer'] as String,
      dealerLocation: r['dealerLocation'] as String,
      redeemed: (r['redeemed'] as int) == 1,
      redeemedDate: r['redeemedDate'] as String?,
    )).toList();
  }

  // ── Dealers ─────────────────────────────────────────────
  static Future<void> saveDealers(List<Dealer> dealers) async {
    final d = await db;
    final batch = d.batch();
    for (final dl in dealers) {
      batch.insert('dealer', {
        'name': dl.name, 'location': dl.location, 'district': dl.district,
        'phone': dl.phone, 'distanceKm': dl.distanceKm,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  static Future<List<Dealer>> getDealers() async {
    final d = await db;
    final rows = await d.query('dealer');
    return rows.map((r) => Dealer(
      name: r['name'] as String, location: r['location'] as String,
      district: r['district'] as String, phone: r['phone'] as String,
      distanceKm: r['distanceKm'] as double,
    )).toList();
  }
}
