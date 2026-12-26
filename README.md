# Activity Recap Kit

Turn monthly or annual totals into Flutter cards, compare periods and export individual cards as PNGs.

[Try the demo](https://takumi-dev.github.io/activity-recap-kit/) · [Copy the example](example/) · [日本語](README.ja.md) · [MIT](LICENSE)

## Example · Compare this year’s reading with last year’s

Compare 42 books this year with 30 last year to see a 40% increase.

<img src="docs/widget.png" width="320" alt="A Flutter recap showing 42 books, 40 percent growth and a monthly bar chart">

Switch from Reading to Running, edit the distance and save a PNG. Clear a field to skip that card. **Copy code** produces a Flutter `main.dart` with your data and settings. Review the included values before sharing the code.

Download [the standalone demo](docs/index.html) and open it locally in a modern browser. The demo uses the Dart slide builder and draws with Canvas. No sign-in, build or server is needed.

[Custom design](#custom-design) · [12 card designs](#12-card-designs) · [Customization examples](#customization-examples) · [API and benchmark](docs/API.md) · [Generated example](example/lib/playground.dart)

## Custom design

In the [demo](https://takumi-dev.github.io/activity-recap-kit/?lang=en), select **Custom design** under **Card style**. Set the club name and choose the paper, frame and accent colors. Both PNGs below were saved from the demo.

| Reading club report | Running club post |
| --- | --- |
| <img src="docs/custom-books-en.png" width="290" alt="PAGE CLUB with 42 books and a monthly line chart"> | <img src="docs/custom-run-en.png" width="290" alt="RUN LAB with 840 km and monthly bars"> |
| Reading · PAGE CLUB · Line · 3:4 | Running · RUN LAB · Bars · 1:1 |
| Paper `#FFF6DF`, frame and text `#123951`, accent `#B34224` | Paper `#102D2F`, frame and text `#ADF7CE`, accent `#F9CB73` |

**Copy code** includes the `ClubCard` widget that draws the header and page number. To use your own logo, replace the three book spines in the [runnable example](example/lib/custom.dart) with an `Image.asset` widget. To change the entire layout, return your own widget from `cardBuilder`. `RecapStories` still handles gestures, playback and PNG export.

From the `example` directory, run `flutter pub get` and then `flutter run -d chrome -t lib/custom.dart` to try the reading club example.

## 12 card designs

These PNGs come from Flutter. Each shows the same reading data. Minimal uses a square and Japanese uses a tall portrait so you can compare shapes. Every design works with all three demo sizes. Browser fonts and spacing may differ.

Pass the value under a preview to `template` on either `RecapStories` or `RecapCard`. For example, to show monthly changes as a line, use the following widget with the `slides` from the app below.

```dart
RecapStories(slides: slides, template: RecapTemplate.ocean)
```

| Colorful | Minimal | Elegant |
| --- | --- | --- |
| ![Colorful](docs/style-colorful.png) | ![Minimal](docs/style-minimal.png) | ![Elegant](docs/style-elegant.png) |
| `RecapTemplate.colorful` | `RecapTemplate.minimal` | `RecapTemplate.elegant` |
| Rings and three rotating palettes for a series. | Plain paper puts a single total first. | A gold frame for awards and milestones. |

| Neon | Corporate | Japanese |
| --- | --- | --- |
| ![Neon](docs/style-neon.png) | ![Corporate](docs/style-corporate.png) | ![Japanese](docs/style-japanese.png) |
| `RecapTemplate.neon` | `RecapTemplate.corporate` | `RecapTemplate.japanese` |
| Lime slashes for a new personal best. | A blue header rule for team reports. | A red sun on cream for seasonal greetings. |

| Sunset | Ocean | Ticket |
| --- | --- | --- |
| ![Sunset](docs/style-sunset.png) | ![Ocean](docs/style-ocean.png) | ![Ticket](docs/style-ticket.png) |
| `RecapTemplate.sunset` | `RecapTemplate.ocean` | `RecapTemplate.ticket` |
| A striped sun and layered hills for a year in review. | Mint waves and a line chart for weekly distances. | Perforations and a decorative barcode for a visit count. |

| Midnight | Botanical | Retro |
| --- | --- | --- |
| ![Midnight](docs/style-midnight.png) | ![Botanical](docs/style-botanical.png) | ![Retro](docs/style-retro.png) |
| `RecapTemplate.midnight` | `RecapTemplate.botanical` | `RecapTemplate.retro` |
| Centered type and a star-like line chart for nightly reading. | A leafy sprig and soft greens for a growing habit. | Checkerboard edges frame a centered score. |

Ocean and Midnight default to lines and the other designs use bars. Set `chart` on `RecapCard` or `RecapStories` to `RecapChart.bars`, `RecapChart.line` or `RecapChart.none` with any design. Lines connect `history` values in input order, with one dot for a single observation. Each chart scales to its own maximum. Empty histories never draw a chart.

## Use it in an app

Requires Flutter 3.24 or later and Dart 3.5 or later. To try all twelve templates from this checkout, place it next to your app. Add the following to the app’s `pubspec.yaml` and run `flutter pub get`.

```yaml
dependencies:
  activity_recap_kit:
    path: ../activity-recap-kit
```

For Git installs, replace `path` with a `git` entry as shown below. For the custom design example and `RecapChart`, use the local checkout above or set `ref` to a commit or tag containing those additions.

```yaml
dependencies:
  activity_recap_kit:
    git:
      url: https://github.com/takumi-dev/activity-recap-kit.git
      ref: v0.1.0
```

Build an annual reading summary from monthly totals and compare it with last year. Save this as `lib/main.dart` in a sample app and run `flutter run`.

```dart
// Keep this import for compatibility with Flutter 3.24.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:activity_recap_kit/activity_recap_kit.dart';

void main() {
  const monthly = [2, 1, 4, 3, 5, 3, 2, 1, 4, 5, 6, 6];
  final slides = buildRecap(
    period: 'Reading / 2026',
    metrics: [
      RecapMetric('Books finished', monthly.reduce((a, b) => a + b),
          previous: 30, unit: 'books', history: monthly,
          caption: 'A new world every nine days.'),
      const RecapMetric('Reading time', 126, previous: 105, unit: 'hours'),
      const RecapMetric.highlight('Favorite genre', 'SF'),
    ],
  );
  runApp(MaterialApp(
    home: Scaffold(body: SafeArea(child: RecapStories(
      slides: slides,
      autoplay: false,
      labels: const RecapLabels(previous: 'Previous', next: 'Next',
          pause: 'Pause', play: 'Play', export: 'Save PNG'),
    ))),
  ));
}
```

## Customization examples

Use these widgets in place of `RecapStories` in the app above. Keep the player in an area with a bounded width and height. To show just one card in a dashboard, use `RecapCard` without playback controls.

### Embed a single card

`colorful` cycles through purple, mint and orange. The player passes the current page index automatically. For a static card, choose the palette yourself with `index` (starting at 0). The other designs have fixed palettes.

```dart
Center(
  child: SizedBox(
    width: 280,
    child: RecapCard(
      slide: slides.first,
      template: RecapTemplate.colorful,
      index: 1,
    ),
  ),
)
```

To compare all twelve designs in your app, render the first slide once per template.

```dart
ListView(
  children: [
    for (final style in RecapTemplate.values)
      Column(children: [
        Text(style.name),
        SizedBox(
          width: 240,
          child: RecapCard(slide: slides.first, template: style),
        ),
        const SizedBox(height: 24),
      ]),
  ],
)
```

### Set brand colors, type and number formatting

`primary` fills the card, `onPrimary` colors the main text and `secondaryContainer` colors the art, unit, percentage and chart. Check both text colors against the background. An explicit scheme replaces the rotating palettes too.

Replace `BrandSans` with a font family declared in your app or omit `fontFamily`. Here 42 displays as 42.0. The formatter leaves highlights, chart data and the rounded percentage alone.

```dart
RecapStories(
  slides: slides,
  template: RecapTemplate.botanical,
  colorScheme: const ColorScheme.light(
    primary: Color(0xff12372a),
    onPrimary: Color(0xffffffff),
    secondaryContainer: Color(0xffbef264),
  ),
  fontFamily: 'BrandSans',
  formatValue: (value) => value.toStringAsFixed(1),
)
```

### Choose motion and playback

| Setting | Effect |
| --- | --- |
| `transition: RecapTransition.slide` | Move up slightly (default). |
| `transition: RecapTransition.fade` | Fade in. |
| `transition: RecapTransition.zoom` | Grow from 92% to full size. |
| `transition: RecapTransition.none` | Show the next card immediately. |

Swipe, press the arrow keys or use the buttons to navigate. Space toggles playback. The player pauses in the background. Reduced motion disables entry effects and automatic start. Users can still press play.

```dart
RecapStories(
  slides: slides,
  template: RecapTemplate.midnight,
  transition: RecapTransition.fade,
  autoplay: true,
  duration: const Duration(seconds: 7),
  onPageChanged: (index) => debugPrint('Page ${index + 1}'),
  empty: const Center(child: Text('No observations yet')),
)
```

The default is five seconds. Use a positive `duration` and set `autoplay: false` to start paused. The callback receives a zero-based index after navigation. `empty` replaces the player if all entries were skipped. The `RecapLabels` in the app above set button tooltips independently of the card text.

### Mix designs or supply your own card

This example switches from Ticket to Sunset, then uses a custom layout for the text highlight. The player keeps its gestures, controls and export boundary. Inside `cardBuilder`, pass colors, fonts and formatting to the card yourself. For a fully custom widget, handle text fitting and accessibility there too.

```dart
RecapStories(
  slides: slides,
  cardBuilder: (context, slide, index) {
    if (slide.text != null) {
      return ColoredBox(
        color: const Color(0xffffe3b0),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('${slide.label} · ${slide.text}',
                  style: const TextStyle(fontSize: 36, color: Colors.black)),
            ),
          ),
        ),
      );
    }
    return RecapCard(
      slide: slide,
      index: index,
      template: index == 0 ? RecapTemplate.ticket : RecapTemplate.sunset,
    );
  },
)
```

### Set the preview ratio and export a PNG

| Example | Shape | Use |
| --- | --- | --- |
| `exportSize: const Size(1080, 1440)` | 3:4 (default) | [Report card](docs/style-colorful.png) |
| `exportSize: const Size(1080, 1920)` | 9:16 | [Full-screen story](docs/style-japanese.png) |
| `exportSize: const Size(1080, 1080)` | 1:1 | [Square post](docs/style-minimal.png) |

The preview follows the ratio, and the PNG uses the exact dimensions in pixels. Supply positive whole numbers. Larger images need more memory. The `Builder` below gives the dialog a context inside `MaterialApp`.

```dart
Builder(
  builder: (context) => RecapStories(
    slides: slides,
    template: RecapTemplate.japanese,
    exportSize: const Size(1080, 1920),
    autoplay: false,
    onExport: (slide, png) async {
      await showDialog<void>(
        context: context,
        builder: (_) => Dialog(child: Image.memory(png)),
      );
    },
  ),
)
```

In a Material screen the callback can preview the image as above, save it, or pass it to a platform sharing plugin. Without a callback the export control is hidden. Only the card is captured. The host controls consent, storage and delivery. PNG capture needs a Flutter renderer that supports `RenderRepaintBoundary.toImage`. Verify support on your target device.

## Data rules

- Supply one value per metric plus optional ordered chart buckets. Create periods and aggregate raw events in your application.
- A missing numeric observation skips a slide. Text highlights use their own value. Zero is retained. Negative or non-finite values are rejected.
- A missing or zero previous value omits the change. Growth is rounded to a whole percent.
- Data and input order are preserved. Pass `RecapLabels` and `formatValue` for localization. Supply your own localized period, label, unit and caption.

The player uses original card artwork. No external account, music, analytics, asset download or backend is required.

## Combine a change percentage and a text highlight

Going from 30 to 42 books gives a `growthPercent` of 40. Use `RecapMetric.highlight` to display text. Blank highlights are skipped. Supply an optional `caption` for context.

To try the calculation alone, save this as `example.dart` in the app and run `dart run example.dart`.

```dart
import 'package:activity_recap_kit/model.dart';

void main() {
  final slides = buildRecap(period: '2026', metrics: const [
    RecapMetric('Books', 42, previous: 30),
    RecapMetric.highlight('Genre', 'SF'),
  ]);
  // ignore: avoid_print
  print([slides.first.growthPercent, slides.last.text].join(' ')); // => 40 SF
}
```

## Run the example

```sh
git clone https://github.com/takumi-dev/activity-recap-kit.git
cd activity-recap-kit/example
flutter pub get
flutter run -d chrome
```

## Develop

From the repository root, run the following checks.

```sh
flutter pub get
dart analyze --fatal-infos
flutter test
dart tool/build_demo.dart
```

Edit `tool/demo.html` or `tool/playground.dart` to change the web demo. The generated page lives in `docs/index.html`.

[Contribution guide](CONTRIBUTING.md) · [Starter issues](https://github.com/takumi-dev/activity-recap-kit/issues?q=is%3Aopen+label%3A%22good+first+issue%22) · [License](LICENSE)
