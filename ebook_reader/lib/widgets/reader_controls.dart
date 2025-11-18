import 'dart:ui';
import 'package:flutter/material.dart';

class ReaderControls extends StatelessWidget {
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onFontIncrease;
  final VoidCallback onFontDecrease;
  final VoidCallback onToggleTheme;
  final VoidCallback onBookmarkToggle;
  final VoidCallback onHighlightPage;
  final bool isBookmarked;

  const ReaderControls({
    super.key,
    required this.onPrev,
    required this.onNext,
    required this.onFontIncrease,
    required this.onFontDecrease,
    required this.onToggleTheme,
    required this.onBookmarkToggle,
    required this.onHighlightPage,
    this.isBookmarked = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface.withOpacity(.85),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _icon(Icons.chevron_left, onPrev),
                Row(children: [
                  _icon(Icons.remove, onFontDecrease),
                  const SizedBox(width: 6),
                  const Text("Aa",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(width: 6),
                  _icon(Icons.add, onFontIncrease),
                ]),
                _icon(Icons.brightness_6, onToggleTheme),
                _icon(isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    onBookmarkToggle),
                _icon(Icons.highlight, onHighlightPage),
                _icon(Icons.chevron_right, onNext),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _icon(IconData i, VoidCallback onTap) => InkWell(
        borderRadius: BorderRadius.circular(50),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(i, size: 26),
        ),
      );
}
