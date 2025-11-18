import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/book.dart';
import 'book_detail_screen.dart';
import 'all_bookmarks_screen.dart';

class BookListScreen extends StatefulWidget {
  const BookListScreen({super.key});
  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen> {
  late Future<List<Book>> future;

  @override
  void initState() {
    super.initState();
    future = ApiService.instance.fetchBooks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Thư viện Sách VIP"), actions: [
        IconButton(
          tooltip: 'Tất cả bookmarks',
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const AllBookmarksScreen())),
          icon: const Icon(Icons.bookmarks),
        )
      ]),
      body: FutureBuilder<List<Book>>(
        future: future,
        builder: (c, s) {
          if (!s.hasData)
            return const Center(child: CircularProgressIndicator());
          final books = s.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: books.length,
            itemBuilder: (_, i) {
              final b = books[i];
              return Hero(
                tag: "book-${b.id}",
                child: GestureDetector(
                  onTap: () => Navigator.push(
                      context,
                      PageRouteBuilder(
                        transitionDuration: const Duration(milliseconds: 450),
                        pageBuilder: (_, a, __) => FadeTransition(
                            opacity: a, child: BookDetailScreen(book: b)),
                      )),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 4))
                      ],
                    ),
                    child: Row(children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12),
                            bottomLeft: Radius.circular(12)),
                        child: Container(
                          width: 88,
                          height: 130,
                          color: Colors.grey.shade200,
                          child: b.coverUrl.isNotEmpty
                              ? Image.network(b.coverUrl, fit: BoxFit.cover)
                              : Center(
                                  child: Text(
                                      b.title.isNotEmpty ? b.title[0] : '?',
                                      style: const TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold)),
                                ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(b.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      Theme.of(context).textTheme.titleLarge),
                              const SizedBox(height: 6),
                              Text(b.author,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(color: Colors.grey.shade600)),
                              const SizedBox(height: 8),
                              Text(b.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      Theme.of(context).textTheme.bodyMedium),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Icon(Icons.chevron_right,
                            color: Colors.grey.shade500),
                      )
                    ]),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
