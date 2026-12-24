# Activity Recap Kit

Turn reading logs, training totals or study stats into an animated Flutter recap. Capture any card as a PNG without adding an analytics or sharing SDK.

[Try the demo](https://takumi-dev.github.io/activity-recap-kit/) · [Copy the example](example/) · [日本語](README.ja.md) · [MIT](LICENSE)

読書・運動・学習などの集計値から、月間・年間の振り返りを作るFlutterライブラリです。好きなカードをPNGとして取り出せます。

<img src="docs/widget.png" width="320" alt="A Flutter recap showing 42 books, 40 percent growth and a monthly bar chart">

[See all six templates](docs/API.md) · [Portrait PNG](docs/style-japanese.png) · [Square PNG](docs/style-minimal.png)

## Try it in a minute

Choose one of six templates or supply your own card while keeping playback and export. Click **Copy code** in the demo to generate a runnable Flutter app from your current settings.

[Customization & API](docs/API.md) · [Generated example](example/lib/playground.dart) · [Benchmark](docs/API.md#reproduce-the-microbenchmark)

Switch from Reading to Running. Edit the distance, clear a field to omit a card, then save a PNG. The offline demo uses the same Dart slide builder and a Canvas renderer.

Open [the single HTML file](docs/index.html) locally in a modern browser after downloading it. No sign-in, build or server is needed for the demo.

## Use it in an app

Requires Flutter 3.24 or later and Dart 3.5 or later. Add the Git dependency to your pubspec and run `flutter pub get`.

```yaml
dependencies:
  activity_recap_kit:
    git:
      url: https://github.com/takumi-dev/activity-recap-kit.git
      ref: v0.1.0
```

```dart
import 'package:activity_recap_kit/activity_recap_kit.dart';

final slides = buildRecap(
  period: 'Reading / 2026',
  metrics: const [
    RecapMetric('Books finished', 42, previous: 30, unit: 'books',
        history: [2, 1, 4, 3, 5, 3, 2, 1, 4, 5, 6, 6]),
    RecapMetric('Hours', 126, previous: 105, unit: 'hours'),
    RecapMetric('Trips', null),
  ],
);

final player = RecapStories(slides: slides, autoplay: false);
```

## Control playback and export

Place `RecapStories` inside a bounded area such as a Scaffold body. Use a single `RecapCard` for a static embed. The player supports swipes, arrow keys, play, pause and replay. It pauses in the background and suppresses automatic playback when the system requests reduced motion.

```dart
RecapStories(
  slides: slides,
  empty: const Text('No observations yet'),
  onExport: (slide, png) async {
    await showDialog<void>(
      context: context,
      builder: (_) => Dialog(child: Image.memory(png)),
    );
  },
)
```

In a Material screen the callback can preview the image as above, save it, or pass it to a platform sharing plugin. Without a callback the export control is hidden. Only the card is captured. The host controls consent, storage and delivery. PNG capture needs a Flutter renderer that supports `RenderRepaintBoundary.toImage`. Verify support on your target device.

## Data rules

- Supply one value per metric plus optional ordered chart buckets. Create periods and aggregate raw events in your application.
- A missing numeric observation skips a slide. Text highlights use their own value. Zero is retained. Negative or non-finite values are rejected.
- A missing or zero previous value omits the change. Growth is rounded to a whole percent.
- Data and input order are preserved. Pass `RecapLabels` and `formatValue` for localization. Supply your own localized period, label, unit and caption.

The player uses original card artwork. No external account, music, analytics, asset download or backend is required.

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
