import 'package:flutter/material.dart';

// Модель одной заметки: текст, уникальный ключ и отметка важности.
class Note {
  Note({required this.id, required this.text, this.isImportant = false});

  final int id;
  String text;
  bool isImportant;
}

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Note> _notes = [];
  int _nextId = 0;

  // Добавляет новую заметку в список.
  void _saveNote() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _notes.add(Note(id: _nextId++, text: text));
      _controller.clear();
    });
  }

  // Открывает полный текст заметки по обычному нажатию.
  void _openNote(Note note) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(note.isImportant ? 'Важная заметка ⭐' : 'Заметка'),
        content: SingleChildScrollView(child: Text(note.text)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  // Двойное нажатие отмечает заметку как важную.
  void _markImportant(Note note) {
    if (note.isImportant) return;
    setState(() => note.isImportant = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Заметка отмечена как важная')),
    );
  }

  // Долгое нажатие открывает диалог редактирования заметки.
  Future<void> _editNote(Note note) async {
    final editController = TextEditingController(text: note.text);
    final updatedText = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Редактирование заметки'),
        content: TextField(
          controller: editController,
          autofocus: true,
          minLines: 2,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: 'Текст заметки',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, editController.text.trim()),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
    editController.dispose();

    if (updatedText != null && updatedText.isNotEmpty && mounted) {
      setState(() => note.text = updatedText);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Изменения сохранены')),
      );
    }
  }

  // Свайп вправо снимает важный статус, свайп влево разрешает удаление.
  Future<bool> _confirmSwipe(Note note, DismissDirection direction) async {
    if (direction == DismissDirection.startToEnd) {
      setState(() => note.isImportant = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Обычный статус заметки восстановлен')),
      );
      return false;
    }
    return true;
  }

  // Удаляет заметку после свайпа влево.
  void _deleteNote(Note note) {
    setState(() => _notes.removeWhere((item) => item.id == note.id));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Заметка удалена')),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Заметки'),
        centerTitle: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              minLines: 2,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Введите текст заметки',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saveNote,
                child: const Text('Сохранить'),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFE8F8),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Нажатие — просмотр  •  Двойное — важно\n'
                'Удерживание — редактирование  •  Свайп влево — удалить\n'
                'Свайп вправо — снять отметку важности',
                style: TextStyle(fontSize: 12, height: 1.5),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _notes.isEmpty
                  ? const Center(child: Text('Заметок пока нет'))
                  : ListView.builder(
                      itemCount: _notes.length,
                      itemBuilder: (context, index) {
                        final note = _notes[index];
                        return Dismissible(
                          key: ValueKey(note.id),
                          direction: note.isImportant
                              ? DismissDirection.horizontal
                              : DismissDirection.endToStart,
                          confirmDismiss: (direction) =>
                              _confirmSwipe(note, direction),
                          onDismissed: (_) => _deleteNote(note),
                          background: Container(
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE7F2E8),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.check_circle, color: Colors.green),
                          ),
                          secondaryBackground: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8E5E5),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.delete, color: Colors.red),
                          ),
                          child: GestureDetector(
                            onTap: () => _openNote(note),
                            onDoubleTap: () => _markImportant(note),
                            onLongPress: () => _editNote(note),
                            child: Card(
                              color: note.isImportant
                                  ? const Color(0xFFFFF4D6)
                                  : Colors.white,
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: Icon(
                                  note.isImportant
                                      ? Icons.star
                                      : Icons.notes,
                                  color: note.isImportant
                                      ? const Color(0xFFE5A000)
                                      : const Color(0xFF8065B5),
                                ),
                                title: Text(
                                  note.text,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(
                                  note.isImportant
                                      ? 'Важная заметка'
                                      : 'Нажмите, чтобы открыть',
                                ),
                                trailing: note.isImportant
                                    ? const Icon(Icons.star, color: Color(0xFFE5A000))
                                    : const Icon(Icons.more_horiz),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
