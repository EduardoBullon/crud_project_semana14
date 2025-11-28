/// Vista principal - Lista de libros
import 'package:flutter/material.dart';
import 'package:crud_project_semana14/models/book.dart';
import 'package:crud_project_semana14/database/book_database.dart';
import 'package:crud_project_semana14/views/book_details_view.dart';

class BooksView extends StatefulWidget {
  const BooksView({super.key});

  @override
  State<BooksView> createState() => _BooksViewState();
}

class _BooksViewState extends State<BooksView> {
  BookDatabase bookDatabase = BookDatabase.instance;
  List<BookModel> books = [];
  bool isLoading = true;
  bool showOnlyFavorites = false;
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    refreshBooks();
  }

  @override
  void dispose() {
    bookDatabase.close();
    searchController.dispose();
    super.dispose();
  }

  // Carga los libros desde la BD
  Future<void> refreshBooks() async {
    setState(() => isLoading = true);

    List<BookModel> result;
    if (showOnlyFavorites) {
      result = await bookDatabase.readFavorites();
    } else {
      result = await bookDatabase.readAll();
    }

    setState(() {
      books = result;
      isLoading = false;
    });
  }

  // Busca libros por título o autor
  Future<void> searchBooks(String query) async {
    setState(() => isLoading = true);

    List<BookModel> result;
    if (query.isEmpty) {
      result = showOnlyFavorites
          ? await bookDatabase.readFavorites()
          : await bookDatabase.readAll();
    } else {
      result = await bookDatabase.search(query);
    }

    setState(() {
      books = result;
      isLoading = false;
    });
  }

  // Navega a la vista de detalles
  Future<void> goToBookDetailsView({int? id}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => BookDetailsView(bookId: id)),
    );
    searchController.clear();
    refreshBooks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '📚 La Biblioteca de Eduardo',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            Text(
              'Mi biblioteca personal',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.normal,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF16213E),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Botón para filtrar favoritos
          IconButton(
            onPressed: () {
              setState(() => showOnlyFavorites = !showOnlyFavorites);
              refreshBooks();
            },
            icon: Icon(
              showOnlyFavorites ? Icons.favorite : Icons.favorite_border,
              color: showOnlyFavorites ? Colors.red : Colors.white,
            ),
            tooltip: showOnlyFavorites ? 'Mostrar todos' : 'Solo favoritos',
          ),
        ],
      ),
      body: Column(
        children: [
          // Campo de búsqueda
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Buscar por título o autor...',
                hintStyle: TextStyle(color: Colors.grey[400]),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white70),
                        onPressed: () {
                          searchController.clear();
                          searchBooks('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: const Color(0xFF16213E),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: searchBooks,
            ),
          ),

          // Lista de libros
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                : books.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          showOnlyFavorites
                              ? Icons.favorite_border
                              : Icons.menu_book_outlined,
                          size: 80,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          showOnlyFavorites
                              ? 'No tienes libros favoritos'
                              : 'No hay libros aún',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          showOnlyFavorites
                              ? 'Marca algunos libros como favoritos'
                              : 'Presiona + para agregar uno',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: books.length,
                    itemBuilder: (context, index) {
                      final book = books[index];
                      return _buildBookCard(book);
                    },
                  ),
          ),
        ],
      ),
      // Botón flotante para agregar libro
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => goToBookDetailsView(),
        backgroundColor: const Color(0xFFE94560),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo libro'),
        tooltip: 'Agregar nuevo libro',
      ),
    );
  }

  // Construye la tarjeta de cada libro
  Widget _buildBookCard(BookModel book) {
    return GestureDetector(
      onTap: () => goToBookDetailsView(id: book.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF16213E), Color(0xFF1A1A2E)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icono del libro
              Container(
                width: 60,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFFE94560),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.menu_book,
                  color: Colors.white,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              // Información del libro
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.author,
                      style: TextStyle(color: Colors.grey[400], fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (book.year != null) ...[
                          Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: Colors.grey[500],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${book.year}',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 16),
                        ],
                        if (book.pages != null) ...[
                          Icon(
                            Icons.auto_stories,
                            size: 14,
                            color: Colors.grey[500],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${book.pages} págs.',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              // Indicador de favorito
              if (book.isFavorite)
                const Icon(Icons.favorite, color: Colors.red, size: 24),
            ],
          ),
        ),
      ),
    );
  }
}
