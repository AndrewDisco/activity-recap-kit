# Activity Recap Kit 日本語ガイド

[English](README.md) ・ [デモを試す](https://takumi-dev.github.io/activity-recap-kit/) ・ [サンプル](example/) ・ [MITライセンス](LICENSE)

読書・運動・学習などの集計値から、月間・年間の振り返りを作るFlutterライブラリです。好きなカードをPNGとして取り出せます。

Reading を Running に変更し、距離を編集してください。値を消すとそのカードを省略し、0を入れると0として表示します。「Save PNG」で保存できます。デモはDartの集計部分とCanvasを使用します。 [デモのHTMLファイル](docs/index.html)をダウンロードしてブラウザで開くと、オフラインでも試せます。

<img src="docs/widget.png" width="320" alt="A Flutter recap showing 42 books, 40 percent growth and a monthly bar chart">

## カスタマイズ

「Card style」「PNG size」「Transition」の設定と入力した値を「Copy code」でFlutterの main.dart にできます。カードの文字列も含むので、共有前に内容をご確認ください。

- `RecapTemplate` で Colorful、Minimal、Elegant、Neon、Corporate、Japanese を選べます。`colorScheme` と `fontFamily` でアプリの色とフォントを反映します。
- `cardBuilder` はカードの中身を丸ごと差し替えます。再生制御と書き出しは共通で使えます。
- `RecapTransition` はスライド、フェード、ズーム、なしに対応します。`onPageChanged` で表示位置を受け取れます。
- `exportSize: const Size(1080, 1920)` を指定するとプレビューとPNGの比率が縦長になります。標準は1080×1440です。

[APIと実測値](docs/API.md) ・ [生成コードの例](example/lib/playground.dart)

## 導入

Flutter 3.24以上、Dart 3.5以上を使います。`pubspec.yaml` に追加して `flutter pub get` を実行します。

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

## 画面への配置

`Scaffold` の本文など、高さと幅が決まる場所に `RecapStories` を置きます。1枚だけなら `RecapCard` が使えます。スワイプ、矢印キー、一時停止、再生に対応します。アプリがバックグラウンドになると停止し、端末側で動きを減らす設定がある場合は自動再生を控えます。

```dart
RecapStories(
  slides: slides,
  empty: const Text('記録がありません'),
  onExport: (slide, png) async {
    await showDialog<void>(
      context: context,
      builder: (_) => Dialog(child: Image.memory(png)),
    );
  },
)
```

書き出し対象はカード部分だけです。`onExport` を省くと保存ボタンを隠します。実機で `RenderRepaintBoundary.toImage` の対応を確認してください。共有や端末への保存はアプリで選べます。

集計期間の決定や生データの集計は呼び出し側で行います。値や履歴に負数・非有限の数は使えません。前期が未記録または0の場合、増減率は表示しません。操作文言は `RecapLabels`、数値の書式は `formatValue` で変更できます。

## サンプルの実行

```sh
git clone https://github.com/takumi-dev/activity-recap-kit.git
cd activity-recap-kit/example
flutter pub get
flutter run -d chrome
```

## テストとデモの再生成

リポジトリのルートで実行します。

```sh
flutter pub get
dart analyze --fatal-infos
flutter test
dart tool/build_demo.dart
```

[貢献ガイド](CONTRIBUTING.md) ・ [課題一覧](https://github.com/takumi-dev/activity-recap-kit/issues)
