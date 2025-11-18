import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../providers/reader_settings_provider.dart';
import 'reader_screen.dart';

class BookmarksScreen extends StatefulWidget {
  final Book book;
  const BookmarksScreen({super.key, required this.book});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  @override
  void initState() {
    super.initState();
    // ensure provider loaded
    Future.microtask(() => context
        .read<ReaderSettingsProvider>()
        .loadSettingsForBook(widget.book.id));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ReaderSettingsProvider>();
    final b = s.bookmarks[widget.book.id]?.toList() ?? [];
    b.sort();
    final hmap = s.highlights[widget.book.id] ?? {};

    return Scaffold(
      appBar: AppBar(title: const Text('Bookmarks & Highlights')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Bookmarks',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (b.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Chưa có bookmark nào.'),
            )
          else
            Card(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: b.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final page = b[i];
                  return ListTile(
                    leading: const Icon(Icons.bookmark),
                    title: Text('Trang ${page + 1}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.open_in_new),
                      onPressed: () {
                        s.updateLastPage(widget.book.id, page);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => ReaderScreen(book: widget.book)),
                        );
                      },
                    ),
                    onLongPress: () => s.toggleBookmark(widget.book.id, page),
                  );
                },
              ),
            ),
          const SizedBox(height: 20),
          const Text('Highlights',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (hmap.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Chưa có highlight nào.'),
            )
          else
            Card(
              child: Column(
                children: hmap.entries.map((e) {
                  final page = e.key;
                  final list = e.value;
                  return ExpansionTile(
                    title:
                        Text('Trang ${page + 1} — ${list.length} highlight(s)'),
                    children: list.map((text) {
                      return ListTile(
                        title: Text(text,
                            maxLines: 3, overflow: TextOverflow.ellipsis),
                        leading: const Icon(Icons.highlight),
                        trailing:
                            Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(
                            icon: const Icon(Icons.open_in_new),
                            onPressed: () {
                              s.updateLastPage(widget.book.id, page);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        ReaderScreen(book: widget.book)),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete,
                                color: Colors.redAccent),
                            onPressed: () async {
                              await s.removeHighlight(
                                  widget.book.id, page, text);
                              ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('Đã xóa highlight')));
                            },
                          ),
                        ]),
                      );
                    }).toList(),
                  );
                }).toList(),
              ),
            ),
        ]),
      ),
    );
  }
}
