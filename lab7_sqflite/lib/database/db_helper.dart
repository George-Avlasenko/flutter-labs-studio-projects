import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/pizza_entity.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  Future<Database> initDB() async {
    final path = join(await getDatabasesPath(), 'pizza.db');
    return await openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE pizzas(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          flavor TEXT,
          price REAL,
          restaurant TEXT
        )
      ''');
    });
  }

  Future<int> insertPizza(PizzaEntity p) async {
    final db = await database;
    return await db.insert('pizzas', p.toMap());
  }

  Future<int> updatePizza(PizzaEntity p) async {
    final db = await database;
    return await db.update('pizzas', p.toMap(), where: 'id=?', whereArgs: [p.id]);
  }

  Future<int> deletePizza(int id) async {
    final db = await database;
    return await db.delete('pizzas', where: 'id=?', whereArgs: [id]);
  }

  Future<List<PizzaEntity>> getAll({
    String query = '',
    String sortBy = 'id',
    bool asc = true,
  }) async {
    final db = await database;
    String where = '';
    List<String> whereArgs = [];
    if (query.isNotEmpty) {
      where = 'WHERE name LIKE ? OR flavor LIKE ? OR restaurant LIKE ?';
      whereArgs = ['%$query%', '%$query%', '%$query%'];
    }
    final res = await db.rawQuery(
        'SELECT * FROM pizzas $where ORDER BY $sortBy ${asc ? 'ASC' : 'DESC'}',
        whereArgs);
    return res.map((m) => PizzaEntity.fromMap(m)).toList();
  }
}
