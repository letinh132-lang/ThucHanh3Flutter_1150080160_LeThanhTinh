import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../models/transaction.dart';

class ExpensePieChart extends StatelessWidget {
  final List<ExpenseTransaction> transactions;

  const ExpensePieChart({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return const Center(child: Text('Chưa có dữ liệu để vẽ biểu đồ'));
    }

    final Map<String, double> byCategory = {};
    for (final tx in transactions) {
      byCategory[tx.category] = (byCategory[tx.category] ?? 0) + tx.amount;
    }
    final total = byCategory.values.fold<double>(0, (a, b) => a + b);
    final entries = byCategory.entries.toList();

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: CustomPaint(
            painter: _PiePainter(entries: entries, total: total),
            child: const Center(),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            for (int i = 0; i < entries.length; i++)
              _LegendItem(
                color: _PiePainter.sliceColors[i % _PiePainter.sliceColors.length],
                label: entries[i].key,
                percent: entries[i].value / total * 100,
              ),
          ],
        ),
      ],
    );
  }
}

class _PiePainter extends CustomPainter {
  final List<MapEntry<String, double>> entries;
  final double total;

  _PiePainter({required this.entries, required this.total});

  static const sliceColors = [
    Color(0xFF4F46E5),
    Color(0xFF22C55E),
    Color(0xFFF97316),
    Color(0xFFEC4899),
    Color(0xFF0EA5E9),
    Color(0xFF6366F1),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: size.shortestSide * 0.8,
      height: size.shortestSide * 0.8,
    );
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 32;
    double startAngle = -math.pi / 2;

    for (int i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final sweep = (entry.value / total) * 2 * math.pi;
      paint.color = sliceColors[i % sliceColors.length];
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _PiePainter oldDelegate) {
    return oldDelegate.entries != entries || oldDelegate.total != total;
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final double percent;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.percent,
  });

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: CircleAvatar(backgroundColor: color),
      label: Text(
        '$label • ${percent.toStringAsFixed(1)}%',
        style: const TextStyle(fontSize: 12),
      ),
    );
  }
}
