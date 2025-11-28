/// Modelo de datos para libros - Define la estructura de la tabla y el objeto Book

// Clase con los nombres de las columnas de la tabla SQLite
class BookFields {
  static const List<String> values = [
    id,
    title,
    author,
    description,
    year,
    pages,
    isFavorite,
    createdTime,
  ];

  static const String tableName = 'books';
  static const String idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
  static const String textType = 'TEXT NOT NULL';
  static const String textTypeNullable = 'TEXT';
  static const String intType = 'INTEGER NOT NULL';

  static const String id = '_id';
  static const String title = 'title';
  static const String author = 'author';
  static const String description = 'description';
  static const String year = 'year';
  static const String pages = 'pages';
  static const String isFavorite = 'is_favorite';
  static const String createdTime = 'created_time';
}

// Clase que representa un libro
class BookModel {
  int? id;
  final String title;
  final String author;
  final String description;
  final int? year;
  final int? pages;
  final bool isFavorite;
  final DateTime? createdTime;

  BookModel({
    this.id,
    required this.title,
    required this.author,
    required this.description,
    this.year,
    this.pages,
    this.isFavorite = false,
    this.createdTime,
  });

  // Convierte el objeto a Map para guardar en SQLite
  Map<String, Object?> toJson() => {
    BookFields.id: id,
    BookFields.title: title,
    BookFields.author: author,
    BookFields.description: description,
    BookFields.year: year,
    BookFields.pages: pages,
    BookFields.isFavorite: isFavorite ? 1 : 0,
    BookFields.createdTime: createdTime?.toIso8601String(),
  };

  // Crea un objeto desde un Map de SQLite
  factory BookModel.fromJson(Map<String, Object?> json) => BookModel(
    id: json[BookFields.id] as int?,
    title: json[BookFields.title] as String,
    author: json[BookFields.author] as String,
    description: json[BookFields.description] as String,
    year: json[BookFields.year] as int?,
    pages: json[BookFields.pages] as int?,
    isFavorite: json[BookFields.isFavorite] == 1,
    createdTime: DateTime.tryParse(
      json[BookFields.createdTime] as String? ?? '',
    ),
  );

  // Crea una copia del objeto con campos modificados
  BookModel copy({
    int? id,
    String? title,
    String? author,
    String? description,
    int? year,
    int? pages,
    bool? isFavorite,
    DateTime? createdTime,
  }) => BookModel(
    id: id ?? this.id,
    title: title ?? this.title,
    author: author ?? this.author,
    description: description ?? this.description,
    year: year ?? this.year,
    pages: pages ?? this.pages,
    isFavorite: isFavorite ?? this.isFavorite,
    createdTime: createdTime ?? this.createdTime,
  );

  @override
  String toString() => 'BookModel(id: $id, title: $title, author: $author)';
}
