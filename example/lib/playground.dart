// Keep compatibility with Flutter 3.24.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:activity_recap_kit/activity_recap_kit.dart';

void main() {
  final slides =
      buildRecap(period: "My learning year  /  2026", metrics: const [
    RecapMetric("Lessons", 180,
        unit: "lessons",
        previous: 120,
        history: [10, 14, 15, 18, 17, 12, 15, 15, 18, 16, 14, 16],
        caption: "Small steps, every week."),
    RecapMetric("Practice time", 96,
        unit: "hours",
        previous: 80,
        history: [5, 8, 6, 9, 8, 7, 9, 8, 11, 8, 9, 8],
        caption: "Curiosity made a habit."),
    RecapMetric("Projects", 8,
        unit: "projects",
        previous: 4,
        history: [0, 0, 1, 1, 0, 1, 1, 0, 1, 1, 1, 1],
        caption: "Ideas turned into experiments."),
    RecapMetric.highlight("Top subject", "Design",
        caption: "A favorite worth revisiting."),
  ]);
  runApp(MaterialApp(
      home: Builder(
          builder: (context) => Scaffold(
                body: SafeArea(
                    child: RecapStories(
                  slides: slides,
                  autoplay: false,
                  template: RecapTemplate.japanese,
                  transition: RecapTransition.slide,
                  exportSize: const Size(1080, 1920),
                  onExport: (slide, png) async {
                    await showDialog<void>(
                        context: context,
                        builder: (_) => Dialog(child: Image.memory(png)));
                  },
                )),
              ))));
}
