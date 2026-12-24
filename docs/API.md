# Choose a look or bring your own

[Open the playground](https://takumi-dev.github.io/activity-recap-kit/), customize the story, and use **Copy code**. Paste the generated Flutter app into `lib/main.dart`. [Runnable example](../example/lib/playground.dart).

| Colorful | Minimal | Elegant |
| --- | --- | --- |
| ![Rings](style-colorful.png) | ![Plain paper](style-minimal.png) | ![Gold frame](style-elegant.png) |
| Neon | Corporate | Japanese |
| ![Bright slashes](style-neon.png) | ![Blue header](style-corporate.png) | ![Red sun](style-japanese.png) |

These are actual Flutter exports. The browser uses Canvas and previews the same content and style choices. Typography and spacing can differ.

```dart
RecapStories(
  slides: slides,
  template: RecapTemplate.japanese,
  transition: RecapTransition.zoom,
  exportSize: const Size(1080, 1920),
  duration: const Duration(seconds: 7),
  onPageChanged: (index) => debugPrint('Page $index'),
)
```

### Replace the entire card

```dart
RecapStories(
  slides: slides,
  cardBuilder: (context, slide, index) => ColoredBox(
    color: Theme.of(context).colorScheme.surface,
    child: Center(child: Text('${slide.label} · ${slide.text ?? slide.value}')),
  ),
  onExport: (slide, bytes) async {
    await showDialog<void>(
      context: context, builder: (_) => Dialog(child: Image.memory(bytes)),
    );
  },
)
```

The builder gets a bounded canvas. Navigation, playback, gestures and capture remain in the player. A custom card controls its own decoration and accessibility.

| What to change | Public API |
| --- | --- |
| Content | `buildRecap` returns an ordered list of `RecapSlide` objects from counts and `RecapMetric.highlight`. |
| Single card | `RecapCard` accepts a slide, palette index, template, color scheme, font family and numeric formatter. |
| Appearance | `template`, `colorScheme`, `fontFamily` and `formatValue`. Declare custom fonts in your app. |
| Motion | `RecapTransition.slide`, `fade`, `zoom` or `none`. Reduced motion wins. |
| Layout and PNG | `exportSize` sets the preview ratio and output pixel dimensions. The default is 1080 × 1440. Use reasonable whole-pixel sizes for device memory. |
| State | `autoplay`, `duration`, `empty`, `onPageChanged` and `RecapLabels`. The page callback uses a zero-based index. |
| Delivery | `onExport` receives the slide and PNG bytes. The app chooses how to save or share them. |

Supply enough space for the controls and a card. Preview any nonstandard aspect ratio. A custom builder works well for wide layouts.

## Reproduce the microbenchmark

Run `dart tool/benchmark.dart` from the repository root. One local Apple Silicon Dart 3.14 run measured **57.13 µs per operation** for 50 slides × 12 buckets, data preparation only. This is the median of nine warm batches. It excludes browser decoding, Flutter rendering, file I/O and network time. Results vary with hardware, runtime and data.

## Compatibility

Keep the default options for existing integrations. New controls are opt-in. Check [the changelog](../CHANGELOG.md) before updating. Pin the Git tag in production. While the package is below 1.0, incompatible API changes will be called out in the next minor release. Patch releases are for compatible fixes.
