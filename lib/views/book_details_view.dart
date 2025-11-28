/// Vista de detalles - Crear/Editar libro
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:crud_project_semana14/models/book.dart';
import 'package:crud_project_semana14/database/book_database.dart';

class BookDetailsView extends StatefulWidget {
  final int? bookId; // null = crear nuevo, valor = editar existente

  const BookDetailsView({super.key, this.bookId});

  @override
  State<BookDetailsView> createState() => _BookDetailsViewState();
}

class _BookDetailsViewState extends State<BookDetailsView> {
  final BookDatabase bookDatabase = BookDatabase.instance;

  // Controladores para los campos del formulario
  final TextEditingController titleController = TextEditingController();
  final TextEditingController authorController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController yearController = TextEditingController();
  final TextEditingController pagesController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  late BookModel book;
  bool isLoading = false;
  bool isNewBook = false;
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    loadBook();
  }

  @override
  void dispose() {
    titleController.dispose();
    authorController.dispose();
    descriptionController.dispose();
    yearController.dispose();
    pagesController.dispose();
    super.dispose();
  }

  // Carga el libro si estamos editando
  Future<void> loadBook() async {
    if (widget.bookId == null) {
      setState(() => isNewBook = true);
      return;
    }

    setState(() => isLoading = true);

    try {
      final loadedBook = await bookDatabase.read(widget.bookId!);

      setState(() {
        book = loadedBook;
        titleController.text = book.title;
        authorController.text = book.author;
        descriptionController.text = book.description;
        yearController.text = book.year?.toString() ?? '';
        pagesController.text = book.pages?.toString() ?? '';
        isFavorite = book.isFavorite;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al cargar libro: $e')));
        Navigator.pop(context);
      }
    }
  }

  // Guarda el libro (crear o actualizar)
  Future<void> saveBook() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    final bookModel = BookModel(
      id: isNewBook ? null : book.id,
      title: titleController.text.trim(),
      author: authorController.text.trim(),
      description: descriptionController.text.trim(),
      year: int.tryParse(yearController.text),
      pages: int.tryParse(pagesController.text),
      isFavorite: isFavorite,
      createdTime: isNewBook ? DateTime.now() : book.createdTime,
    );

    try {
      if (isNewBook) {
        await bookDatabase.create(bookModel);
      } else {
        await bookDatabase.update(bookModel);
      }

      setState(() => isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isNewBook
                  ? '📚 Libro agregado exitosamente'
                  : '✏️ Libro actualizado exitosamente',
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Elimina el libro con confirmación
  Future<void> deleteBook() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title: const Text(
          '¿Eliminar libro?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          '¿Estás seguro de que quieres eliminar "${titleController.text}"?\n\nEsta acción no se puede deshacer.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await bookDatabase.delete(book.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🗑️ Libro eliminado'),
            backgroundColor: Colors.orange,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        title: Text(
          isNewBook ? '📖 Nuevo Libro' : '✏️ Editar Libro',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF16213E),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Botón favorito
          IconButton(
            onPressed: () => setState(() => isFavorite = !isFavorite),
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : Colors.white,
            ),
            tooltip: isFavorite ? 'Quitar de favoritos' : 'Agregar a favoritos',
          ),
          // Botón eliminar (solo en edición)
          Visibility(
            visible: !isNewBook,
            child: IconButton(
              onPressed: deleteBook,
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Eliminar libro',
            ),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Icono decorativo
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE94560),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.menu_book,
                          color: Colors.white,
                          size: 64,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Campo: Título
                      _buildTextField(
                        controller: titleController,
                        label: 'Título del libro',
                        hint: 'Ej: El Principito',
                        icon: Icons.title,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty)
                            return 'El título es obligatorio';
                          if (value.trim().length < 2)
                            return 'El título debe tener al menos 2 caracteres';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Campo: Autor
                      _buildTextField(
                        controller: authorController,
                        label: 'Autor',
                        hint: 'Ej: Antoine de Saint-Exupéry',
                        icon: Icons.person,
                        validator: (value) =>
                            (value == null || value.trim().isEmpty)
                            ? 'El autor es obligatorio'
                            : null,
                      ),
                      const SizedBox(height: 16),

                      // Campo: Descripción
                      _buildTextField(
                        controller: descriptionController,
                        label: 'Descripción / Sinopsis',
                        hint: 'Describe de qué trata el libro...',
                        icon: Icons.description,
                        maxLines: 4,
                        validator: (value) =>
                            (value == null || value.trim().isEmpty)
                            ? 'La descripción es obligatoria'
                            : null,
                      ),
                      const SizedBox(height: 16),

                      // Campos: Año y Páginas
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: yearController,
                              label: 'Año',
                              hint: 'Ej: 1943',
                              icon: Icons.calendar_today,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(4),
                              ],
                              validator: (value) {
                                if (value != null && value.isNotEmpty) {
                                  final year = int.tryParse(value);
                                  if (year == null ||
                                      year < 1000 ||
                                      year > DateTime.now().year)
                                    return 'Año inválido';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildTextField(
                              controller: pagesController,
                              label: 'Páginas',
                              hint: 'Ej: 96',
                              icon: Icons.auto_stories,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(5),
                              ],
                              validator: (value) {
                                if (value != null && value.isNotEmpty) {
                                  final pages = int.tryParse(value);
                                  if (pages == null || pages < 1)
                                    return 'Páginas inválidas';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Checkbox favorito
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF16213E),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: CheckboxListTile(
                          title: const Text(
                            'Marcar como favorito',
                            style: TextStyle(color: Colors.white),
                          ),
                          subtitle: Text(
                            'Los favoritos aparecen destacados',
                            style: TextStyle(color: Colors.grey[400]),
                          ),
                          value: isFavorite,
                          onChanged: (value) =>
                              setState(() => isFavorite = value ?? false),
                          activeColor: Colors.red,
                          checkColor: Colors.white,
                          secondary: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? Colors.red : Colors.grey,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Botón guardar
                      ElevatedButton.icon(
                        onPressed: saveBook,
                        icon: const Icon(Icons.save),
                        label: Text(
                          isNewBook ? 'Guardar libro' : 'Actualizar libro',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE94560),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Botón cancelar
                      OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: const BorderSide(color: Colors.white38),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Cancelar',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  // Widget reutilizable para campos de texto
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    int maxLines = 1,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: Colors.white70),
        hintStyle: TextStyle(color: Colors.grey[600]),
        prefixIcon: Icon(icon, color: Colors.white70),
        filled: true,
        fillColor: const Color(0xFF16213E),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE94560), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
      ),
      validator: validator,
    );
  }
}
