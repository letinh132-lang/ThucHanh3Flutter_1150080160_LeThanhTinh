import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:provider/provider.dart';
import '../models/book.dart';
import '../providers/reader_settings_provider.dart';
import '../widgets/reader_controls.dart';
import 'bookmarks_screen.dart';

class ReaderScreen extends StatefulWidget {
  final Book book;
  const ReaderScreen({super.key, required this.book});

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  List<String> pages = [];
  int index = 0;
  bool controls = true;
  final controller = PageController();

  @override
  void initState() {
    super.initState();
    init();
  }

  Future<void> init() async {
    final s = Provider.of<ReaderSettingsProvider>(context, listen: false);
    await s.loadSettingsForBook(widget.book.id);
    final raw = await rootBundle.loadString(widget.book.assetPath);

    // Split into paragraphs, then pack paragraphs into pages so we don't cut words
    final paragraphs = raw.split(RegExp(r'\n\s*\n'));
    const int pageCharLimit = 1600;
    final List<String> p = [];
    final buffer = StringBuffer();

    for (final para in paragraphs) {
      final text = para.trim();
      if (text.isEmpty) continue;
      if (buffer.length + text.length + 2 <= pageCharLimit) {
        if (buffer.isNotEmpty) buffer.write('\n\n');
        buffer.write(text);
      } else {
        if (buffer.isNotEmpty) {
          p.add(buffer.toString());
          buffer.clear();
        }
        if (text.length > pageCharLimit) {
          for (int i = 0; i < text.length; i += pageCharLimit) {
            p.add(text.substring(i, (i + pageCharLimit).clamp(0, text.length)));
          }
        } else {
          buffer.write(text);
        }
      }
    }
    if (buffer.isNotEmpty) p.add(buffer.toString());

    setState(() {
      pages = p;
      index = (s.lastPage[widget.book.id] ?? 0)
          .clamp(0, p.isEmpty ? 0 : p.length - 1);
    });

    if (pages.isNotEmpty) controller.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ReaderSettingsProvider>();
    return Scaffold(
      body: Stack(children: [
        // Background
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: s.isDarkModeFor(widget.book.id)
                  ? [const Color(0xFF071126), const Color(0xFF061022)]
                  : [const Color(0xFFFFFBF0), const Color(0xFFF7F7FB)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        GestureDetector(
          onTap: () => setState(() => controls = !controls),
          child: SafeArea(
            child: AnimatedBuilder(
              animation: controller,
              builder: (context, _) {
                return PageView.builder(
                  controller: controller,
                  itemCount: pages.length,
                  onPageChanged: (i) {
                    setState(() => index = i);
                    s.updateLastPage(widget.book.id, i);
                  },
                  itemBuilder: (_, i) {
                    double delta = 0.0;
                    if (controller.hasClients) {
                      final current =
                          (controller.page ?? controller.initialPage.toDouble())
                              .toDouble();
                      delta = current - i.toDouble();
                    } else {
                      delta = controller.initialPage.toDouble() - i.toDouble();
                    }
                    delta = delta.clamp(-1.0, 1.0);
                    final angle = delta * 0.6; // radians
                    final transform = Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateY(angle);

                    final isDark = s.isDarkModeFor(widget.book.id);
                    final pageBg = isDark ? Colors.grey.shade900 : Colors.white;
                    final textColor = isDark ? Colors.white70 : Colors.black87;

                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 20),
                      child: Transform(
                        transform: transform,
                        alignment: delta < 0
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 720),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 24, vertical: 28),
                                decoration: BoxDecoration(
                                  color: pageBg,
                                  boxShadow: [
                                    BoxShadow(
                                        color: Colors.black
                                            .withOpacity(isDark ? 0.2 : 0.06),
                                        blurRadius: 12,
                                        offset: const Offset(0, 6))
                                  ],
                                ),
                                child: SingleChildScrollView(
                                  physics: const NeverScrollableScrollPhysics(),
                                  child: Text(
                                    pages[i],
                                    textAlign: TextAlign.justify,
                                    style: TextStyle(
                                      fontSize: s.fontSizeFor(widget.book.id),
                                      height: 1.65,
                                      color: textColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
        // Top controls/AppBar appear when controls=true
        Positioned(
          top: controls ? 0 : -80,
          left: 0,
          right: 0,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: Colors.transparent,
            child: SafeArea(
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back,
                        color: Theme.of(context).iconTheme.color),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                      child: Text(widget.book.title,
                          style: Theme.of(context).textTheme.titleLarge)),
                  IconButton(
                      onPressed: () => context
                          .read<ReaderSettingsProvider>()
                          .toggleBookmark(widget.book.id, index),
                      icon: Icon(s.isBookmarked(widget.book.id, index)
                          ? Icons.bookmark
                          : Icons.bookmark_border)),
                  IconButton(
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  BookmarksScreen(book: widget.book))),
                      icon: const Icon(Icons.bookmarks)),
                ],
              ),
            ),
          ),
        ),
        // Page indicator
        if (pages.isNotEmpty)
          Positioned(
            top: 24,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primaryContainer
                    .withOpacity(.85),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('${index + 1} / ${pages.length}'),
            ),
          ),
        AnimatedPositioned(
          duration: const Duration(milliseconds: 250),
          bottom: controls ? 0 : -120,
          left: 0,
          right: 0,
          child: ReaderControls(
            onPrev: () => controller.previousPage(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut),
            onNext: () => controller.nextPage(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut),
            onFontIncrease: () => s.updateFont(widget.book.id,
                (s.fontSizeFor(widget.book.id) + 1).clamp(12, 30)),
            onFontDecrease: () => s.updateFont(widget.book.id,
                (s.fontSizeFor(widget.book.id) - 1).clamp(12, 30)),
            onToggleTheme: () => s.toggleTheme(widget.book.id),
            onBookmarkToggle: () => s.toggleBookmark(widget.book.id, index),
            onHighlightPage: () {
              s.addHighlight(
                  widget.book.id, index, pages.isNotEmpty ? pages[index] : '');
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã highlight trang này')));
            },
            isBookmarked: s.isBookmarked(widget.book.id, index),
          ),
        ),
      ]),
    );
  }
}
