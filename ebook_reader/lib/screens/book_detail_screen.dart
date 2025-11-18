import 'package:flutter/material.dart';
import '../models/book.dart';
import '../screens/reader_screen.dart';
import 'bookmarks_screen.dart';

class BookDetailScreen extends StatelessWidget {
  final Book book;
  const BookDetailScreen({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(book.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Hero(
            tag: "book-${book.id}",
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Container(
                height: 300,
                decoration: BoxDecoration(
                  image: book.coverUrl.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(book.coverUrl), fit: BoxFit.cover)
                      : null,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF22C55E), Color(0xFF6366F1)],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(book.title,
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(book.author,
              style: TextStyle(
                  color: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.color
                      ?.withOpacity(.7))),
          const SizedBox(height: 20),
          Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child:
                  Text(book.description, style: const TextStyle(height: 1.4)),
            ),
          ),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ReaderScreen(book: book)),
                ),
                icon: const Icon(Icons.menu_book_rounded),
                label: const Text("Bắt đầu đọc"),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => BookmarksScreen(book: book)),
              ),
              icon: const Icon(Icons.bookmarks),
              label: const Text('Bookmarks'),
            )
          ])
        ]),
      ),
    );
  }
}
