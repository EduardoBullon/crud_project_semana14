/// Base de datos SQLite - Maneja operaciones CRUD para libros
import 'package:crud_project_semana14/models/book.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// Clase Singleton para acceso a la base de datos
class BookDatabase {
  static final BookDatabase instance = BookDatabase._internal();
  static Database? _database;

  BookDatabase._internal();

  // Obtiene la conexión a la BD (la crea si no existe)
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Inicializa la base de datos
  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'books.db');

    return await openDatabase(path, version: 1, onCreate: _createDatabase);
  }

  // Crea la tabla cuando la BD se crea por primera vez
  Future<void> _createDatabase(Database db, _) async {
    return await db.execute('''
        CREATE TABLE ${BookFields.tableName} (
          ${BookFields.id} ${BookFields.idType},
          ${BookFields.title} ${BookFields.textType},
          ${BookFields.author} ${BookFields.textType},
          ${BookFields.description} ${BookFields.textType},
          ${BookFields.year} ${BookFields.intType},
          ${BookFields.pages} ${BookFields.intType},
          ${BookFields.isFavorite} ${BookFields.intType},
          ${BookFields.createdTime} ${BookFields.textType}
        )
      ''');
  }

  // CREATE - Insertar nuevo libro
  Future<BookModel> create(BookModel book) async {
    final db = await instance.database;
    final id = await db.insert(BookFields.tableName, book.toJson());
    return book.copy(id: id);
  }

  // READ - Obtener un libro por ID
  Future<BookModel> read(int id) async {
    final db = await instance.database;

    final maps = await db.query(
      BookFields.tableName,
      columns: BookFields.values,
      where: '${BookFields.id} = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return BookModel.fromJson(maps.first);
    } else {
      throw Exception('ID $id no encontrado');
    }
  }

  // READ ALL - Obtener todos los libros
  Future<List<BookModel>> readAll() async {
    final db = await instance.database;
    const orderBy = '${BookFields.createdTime} DESC';
    final result = await db.query(BookFields.tableName, orderBy: orderBy);
    return result.map((json) => BookModel.fromJson(json)).toList();
  }

  // Obtener solo libros favoritos
  Future<List<BookModel>> readFavorites() async {
    final db = await instance.database;

    final result = await db.query(
      BookFields.tableName,
      where: '${BookFields.isFavorite} = ?',
      whereArgs: [1],
      orderBy: '${BookFields.createdTime} DESC',
    );

    return result.map((json) => BookModel.fromJson(json)).toList();
  }

  // Buscar libros por título o autor
  Future<List<BookModel>> search(String query) async {
    final db = await instance.database;

    final result = await db.query(
      BookFields.tableName,
      where: '${BookFields.title} LIKE ? OR ${BookFields.author} LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: '${BookFields.createdTime} DESC',
    );

    return result.map((json) => BookModel.fromJson(json)).toList();
  }

  // UPDATE - Actualizar libro existente
  Future<int> update(BookModel book) async {
    final db = await instance.database;

    return db.update(
      BookFields.tableName,
      book.toJson(),
      where: '${BookFields.id} = ?',
      whereArgs: [book.id],
    );
  }

  // DELETE - Eliminar libro
  Future<int> delete(int id) async {
    final db = await instance.database;

    return await db.delete(
      BookFields.tableName,
      where: '${BookFields.id} = ?',
      whereArgs: [id],
    );
  }

  // Eliminar todos los libros
  Future<int> deleteAll() async {
    final db = await instance.database;
    return await db.delete(BookFields.tableName);
  }

  // Contar total de libros
  Future<int> getCount() async {
    final db = await instance.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM ${BookFields.tableName}',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // Cerrar conexión
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
