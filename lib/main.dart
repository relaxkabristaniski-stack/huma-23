import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:auto_route/auto_route.dart';
import 'package:image_picker/image_picker.dart';

part 'main.gr.dart';

void main() {
  runApp(MyApp());
}

// ================= APP =================

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final AppRouter appRouter = AppRouter();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter.config(),
    );
  }
}

// ================= ROUTER =================

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: MainRoute.page, initial: true),
    AutoRoute(page: DetailRoute.page),
  ];
}

// ================= NOTE MODEL =================

class Note {
  final String title;
  final String description;
  final Uint8List? image;

  Note({required this.title, required this.description, this.image});
}

// ================= MAIN PAGE =================

@RoutePage()
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  List<Note> notes = [];

  // Добавление и редактирование заметки
  Future<void> openDetailPage({int? index}) async {
    final result = await context.router.push<Note>(
      DetailRoute(note: index == null ? null : notes[index]),
    );

    if (result != null) {
      setState(() {
        if (index == null) {
          notes.add(result);
        } else {
          notes[index] = result;
        }
      });
    }
  }

  // Удаление заметки
  void deleteNote(int index) {
    setState(() {
      notes.removeAt(index);
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Заметка удалена')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),

      body: notes.isEmpty
          ? const Center(
              child: Text('Заметок пока нет', style: TextStyle(fontSize: 18)),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    // Картинка слева от названия
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 60,
                        height: 60,
                        color: Colors.deepPurple.shade50,
                        child: note.image != null
                            ? Image.memory(note.image!, fit: BoxFit.cover)
                            : const Icon(Icons.image, color: Colors.deepPurple),
                      ),
                    ),

                    title: Text(
                      note.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),

                    subtitle: Text(
                      note.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // Нажатие открывает редактирование
                    onTap: () {
                      openDetailPage(index: index);
                    },

                    // Кнопка удаления
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        deleteNote(index);
                      },
                    ),
                  ),
                );
              },
            ),

      // Кнопка добавления заметки
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        onPressed: () {
          openDetailPage();
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

// ================= DETAIL PAGE =================

@RoutePage()
class DetailPage extends StatefulWidget {
  final Note? note;

  const DetailPage({super.key, this.note});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  final ImagePicker picker = ImagePicker();

  Uint8List? selectedImage;

  bool isButtonEnabled = false;

  @override
  void initState() {
    super.initState();

    // Если открыли существующую заметку,
    // заполняем поля её данными
    if (widget.note != null) {
      titleController.text = widget.note!.title;
      descriptionController.text = widget.note!.description;
      selectedImage = widget.note!.image;
    }

    checkFields();
  }

  // Проверка заполнения полей
  void checkFields() {
    final enabled =
        titleController.text.trim().isNotEmpty &&
        descriptionController.text.trim().isNotEmpty;

    if (isButtonEnabled != enabled) {
      setState(() {
        isButtonEnabled = enabled;
      });
    }
  }

  // Выбор картинки из галереи
  Future<void> pickImage() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final bytes = await image.readAsBytes();

      setState(() {
        selectedImage = bytes;
      });
    }
  }

  // Сохранение заметки
  void saveNote() {
    final note = Note(
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
      image: selectedImage,
    );

    context.router.pop<Note>(note);
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.note != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Note' : 'Add Note'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Контейнер для фотографии
            GestureDetector(
              onTap: pickImage,
              child: Container(
                height: 190,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.deepPurple.shade50,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.deepPurple, width: 1.5),
                ),

                child: selectedImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: Image.memory(
                          selectedImage!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_photo_alternate,
                            size: 55,
                            color: Colors.deepPurple,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Нажмите, чтобы добавить картинку',
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.deepPurple,
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 25),

            // Первое поле
            TextField(
              controller: titleController,
              onChanged: (value) => checkFields(),
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'Название заметки',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            // Второе поле
            TextField(
              controller: descriptionController,
              onChanged: (value) => checkFields(),
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Описание заметки',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            // Кнопка сохранения
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: isButtonEnabled ? saveNote : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  isEditing ? 'Save Changes' : 'Add Note',
                  style: const TextStyle(fontSize: 17),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
