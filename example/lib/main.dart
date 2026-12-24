import 'package:activity_recap_kit/activity_recap_kit.dart';
// Keep compatibility with Flutter 3.24, before material_ui was split out.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

void main() => runApp(
    const MaterialApp(debugShowCheckedModeBanner: false, home: _ReadingYear()));

class _ReadingYear extends StatelessWidget {
  const _ReadingYear();
  static final _slides =
      buildRecap(period: 'MY READING YEAR   /   2026', metrics: const [
    RecapMetric('Books finished', 42,
        unit: 'books',
        previous: 30,
        history: [2, 1, 4, 3, 5, 3, 2, 1, 4, 5, 6, 6],
        caption: 'A new world every nine days.'),
    RecapMetric('Time reading', 126,
        unit: 'hours',
        previous: 105,
        history: [6, 4, 10, 8, 15, 9, 8, 4, 11, 14, 16, 21],
        caption: 'Little moments add up.'),
    RecapMetric('Longest streak', 18,
        unit: 'days',
        history: [3, 5, 7, 8, 5, 12, 6, 8, 7, 13, 14, 18],
        caption: 'One page at a time.'),
    RecapMetric.highlight('Favorite genre', 'Mystery',
        caption: 'A favorite worth revisiting.'),
  ]);
  @override
  Widget build(BuildContext context) => Scaffold(
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: RecapStories(
                          slides: _slides,
                          onExport: (slide, png) async {
                            if (!context.mounted) return;
                            await showDialog<void>(
                                context: context,
                                builder: (context) => AlertDialog(
                                        title: Text(slide.label),
                                        content: Image.memory(png,
                                            fit: BoxFit.contain),
                                        actions: [
                                          TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context),
                                              child: const Text('Close'))
                                        ]));
                          }))))));
}
