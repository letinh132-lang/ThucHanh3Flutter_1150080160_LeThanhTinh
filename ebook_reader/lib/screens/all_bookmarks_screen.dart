import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../services/api_service.dart';
import '../models/book.dart';
import 'reader_screen.dart';

class AllBookmarksScreen extends StatefulWidget {
  const AllBookmarksScreen({super.key});

  @override
  State<AllBookmarksScreen> createState() => _AllBookmarksScreenState();
}

class _AllBookmarksScreenState extends State<AllBookmarksScreen> {
  late Future<List<Map<String, dynamic>>> future;
  late Future<List<Book>> booksFuture;

  @override
  void initState() {
    super.initState();
    future = DbService.instance.getAllBookmarks();
    booksFuture = ApiService.instance.fetchBooks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tất cả Bookmark')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: future,
        builder: (c, s) {
          if (!s.hasData)
            return const Center(child: CircularProgressIndicator());
          final items = s.data!;
          if (items.isEmpty)
            return const Center(child: Text('Chưa có bookmark nào.'));

          return FutureBuilder<List<Book>>(
            future: booksFuture,
            builder: (c2, bSnap) {
              final books = bSnap.data ?? [];
              return ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: items.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final row = items[i];
                  final bookId = row['book_id'] as String? ?? '';
                  final page = (row['page'] as int?) ?? 0;
                  final book = books.firstWhere((x) => x.id == bookId,
                      orElse: () => Book(
                          id: bookId,
                          title: 'Unknown',
                          author: '',
                          description: '',
                          coverUrl: '',
                          assetPath: ''));
                  return ListTile(
                    leading: const Icon(Icons.bookmark),
                    title: Text(book.title),
                    subtitle: Text('Trang ${page + 1} — ${book.author}'),
                    onTap: () {
                      // open reader at that page
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => ReaderScreen(book: book)),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
