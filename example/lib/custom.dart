// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:activity_recap_kit/activity_recap_kit.dart';

void main() {
  final slides = buildRecap(period: 'READING   /   2026', metrics: const [
    RecapMetric('Books finished', 42,
        previous: 30,
        unit: 'books',
        history: [2, 1, 4, 3, 5, 3, 2, 1, 4, 5, 6, 6],
        caption: 'A new world every nine days.'),
    RecapMetric.highlight('Favorite genre', 'Mystery'),
  ]);
  runApp(MaterialApp(
      home: Builder(
          builder: (context) => Scaffold(
                body: SafeArea(
                    child: RecapStories(
                  slides: slides,
                  autoplay: false,
                  cardBuilder: (_, slide, index) => ClubCard(
                    slide: slide,
                    index: index,
                    brand: 'PAGE CLUB',
                    chart: RecapChart.line,
                    colors: const ColorScheme.light(
                      primary: Color(0xfffff6df),
                      onPrimary: Color(0xff123951),
                      secondaryContainer: Color(0xffb34224),
                    ),
                  ),
                  onExport: (_, bytes) async {
                    await showDialog<void>(
                        context: context,
                        builder: (_) => Dialog(child: Image.memory(bytes)));
                  },
                )),
              ))));
}

// カスタムカード
/// A branded frame around a standard recap. Replace the mark with your logo.
class ClubCard extends StatelessWidget {
  /// The header shares the card colors and follows the current page.
  const ClubCard(
      {super.key,
      required this.slide,
      required this.index,
      required this.brand,
      required this.colors,
      this.chart});

  /// The current metric or highlight.
  final RecapSlide slide;

  /// Zero-based page number.
  final int index;

  /// Name shown beside the mark.
  final String brand;

  /// Paper, frame and chart colors.
  final ColorScheme colors;

  /// Optional history style.
  final RecapChart? chart;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (_, box) {
        final w = box.maxWidth;
        final title = TextStyle(
            color: colors.primary,
            fontWeight: FontWeight.w800,
            fontSize: w * .052,
            letterSpacing: w * .003);
        return ColoredBox(
          color: colors.onPrimary,
          child: Padding(
            padding: EdgeInsets.fromLTRB(w * .04, 0, w * .04, w * .04),
            child: Column(children: [
              SizedBox(
                  height: w * .16,
                  child: Row(children: [
                    // 3本の背表紙と会員証のような通し番号をカードの内側に描く。
                    for (final height in [.055, .075, .045])
                      Container(
                          width: w * .018,
                          height: w * height,
                          color: colors.primary,
                          margin: EdgeInsets.only(right: w * .009)),
                    SizedBox(width: w * .022),
                    Expanded(
                        child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(brand, style: title, maxLines: 1))),
                    SizedBox(width: w * .035),
                    FittedBox(
                        child: Text(
                            '#${(index + 1).toString().padLeft(2, '0')}',
                            style: title,
                            textScaler: TextScaler.noScaling)),
                  ])),
              Expanded(
                  child: SizedBox.expand(
                      child: RecapCard(
                slide: slide,
                template: RecapTemplate.minimal,
                colorScheme: colors,
                chart: chart,
              ))),
            ]),
          ),
        );
      });
}
