# Activity Recap Kit 日本語ガイド

Flutterアプリで、読書や運動などの記録を月ごと、年ごとに振り返るカードを作れます。前の期間と比べたり、カードをPNGで保存したりできます。

[English](README.md) ・ [デモを試す](https://takumi-dev.github.io/activity-recap-kit/?lang=ja) ・ [サンプル](example/) ・ [MITライセンス](LICENSE)

## 使用例　今年読んだ本の数と昨年比を表示する

最初のカードでは、今年の42冊と昨年の30冊を比較して、40%増と表示します。テーマを「読書」から「ランニング」に変更すると、走行距離や走った回数を入力できます。値を消すとそのカードを省略し、0を入れると0として表示します。「PNGを保存」を押すと、表示中のカードをダウンロードできます。デモはDartの集計部分とCanvasを使用します。[デモのHTMLファイル](docs/index.html)をダウンロードしてブラウザで開くと、オフラインでも試せます。

<img src="docs/widget.png" width="320" alt="読了数42冊、前期比40%増、月別の棒グラフを表示したカード">

デモの「コードをコピー」で、入力内容、デザイン、画像サイズ、切り替え効果を反映した Flutter の `main.dart` を取得できます。記録もコードに含まれるため、共有前に内容をご確認ください。

[独自デザインの作り方](#独自デザインの作り方) ・ [全12種類のデザイン](#全12種類のデザイン) ・ [カスタマイズ例](#カスタマイズ例) ・ [APIと実測値](docs/API.md) ・ [生成コードの例](example/lib/playground.dart)

## 独自デザインの作り方

[デモ](https://takumi-dev.github.io/activity-recap-kit/?lang=ja)で「デザイン」から「独自デザイン」を選び、団体名・紙面・枠と文字・差し色を設定します。次の2枚はデモから保存したPNGです。

| 読書会の年間レポート | ランニングクラブの投稿 |
| --- | --- |
| <img src="docs/custom-books-ja.png" width="290" alt="PAGE CLUBの読了数42冊と月別の折れ線グラフ"> | <img src="docs/custom-run-ja.png" width="290" alt="RUN LABの年間走行距離840kmと月別の棒グラフ"> |
| 読書・PAGE CLUB・折れ線・3:4 | ランニング・RUN LAB・棒グラフ・1:1 |
| 紙面 `#FFF6DF`、枠と文字 `#123951`、差し色 `#B34224` | 紙面 `#102D2F`、枠と文字 `#ADF7CE`、差し色 `#F9CB73` |

「コードをコピー」で、見出しとページ番号を描く `ClubCard` を含む `main.dart` を取得できます。アプリのロゴを使うには、[実行できる読書会の例](example/lib/custom.dart)の背表紙マークを `Image.asset` などに置き換えます。レイアウト全体を変えるときは、`cardBuilder` から自作のウィジェットを返してください。スワイプ・再生・PNG出力は引き続き `RecapStories` が担当します。

手元では `example` ディレクトリで `flutter pub get` を実行し、`flutter run -d chrome -t lib/custom.dart` で読書会の例を起動できます。

## 全12種類のデザイン

同じ読書記録を Flutter から書き出した見本です。比率も比較できるように、シンプルは正方形、和風は縦長にしています。どのデザインでもデモの3サイズを選べます。ブラウザ版ではフォントや余白が多少異なります。

各画像の下の値を `RecapStories` または `RecapCard` の `template` に指定します。例えば月別の推移を折れ線で見せるには、下の導入例で作る `slides` を次のように渡します。

```dart
RecapStories(slides: slides, template: RecapTemplate.ocean)
```

| カラフル | シンプル | エレガント |
| --- | --- | --- |
| ![カラフル](docs/style-colorful.png) | ![シンプル](docs/style-minimal.png) | ![エレガント](docs/style-elegant.png) |
| `RecapTemplate.colorful` | `RecapTemplate.minimal` | `RecapTemplate.elegant` |
| 同心円と3色の背景で、カードをめくるたびに変化をつけます。 | 装飾を省き、読了数などの数字を際立たせます。 | 細い金色の枠で、達成した目標や受賞記録を引き立てます。 |

| ネオン | ビジネス | 和風 |
| --- | --- | --- |
| ![ネオン](docs/style-neon.png) | ![ビジネス](docs/style-corporate.png) | ![和風](docs/style-japanese.png) |
| `RecapTemplate.neon` | `RecapTemplate.corporate` | `RecapTemplate.japanese` |
| ライム色の斜線で、自己ベストを印象的に見せます。 | 青地に見出し線を引いた、チームの月次報告向けのデザインです。 | 生成りの地に朱色の太陽を配し、新年の便りに使えます。 |

| 夕焼け | 海 | チケット |
| --- | --- | --- |
| ![夕焼け](docs/style-sunset.png) | ![海](docs/style-ocean.png) | ![チケット](docs/style-ticket.png) |
| `RecapTemplate.sunset` | `RecapTemplate.ocean` | `RecapTemplate.ticket` |
| 縞模様の夕日と重なる丘で、1年の締めくくりを彩ります。 | 波模様とミント色の折れ線で、週ごとの走行距離を追えます。 | ミシン目と飾りのバーコードで、来場回数を記念チケット風に見せます。 |

| 星空 | ボタニカル | レトロ |
| --- | --- | --- |
| ![星空](docs/style-midnight.png) | ![ボタニカル](docs/style-botanical.png) | ![レトロ](docs/style-retro.png) |
| `RecapTemplate.midnight` | `RecapTemplate.botanical` | `RecapTemplate.retro` |
| 中央に合計を置き、星座のような折れ線で夜の読書時間を示します。 | 淡い緑と若葉を添えて、少しずつ積み重ねた習慣を振り返ります。 | 上下の市松模様で、中央のスコアを引き立てます。 |

既定では「海」と「星空」は折れ線、ほかの10種類は棒グラフです。`RecapCard` と `RecapStories` の `chart` で、どの配色でも `RecapChart.bars`（棒）、`RecapChart.line`（折れ線）、`RecapChart.none`（非表示）を選べます。折れ線は `history` の入力順に結び、1件なら点を一つ描きます。高さの基準はカードごとの最大値です。履歴が空ならグラフは表示しません。

## 導入

Flutter 3.24以上、Dart 3.5以上を使います。新しい6種類を含む手元のコードを試すには、アプリとこのリポジトリを同じフォルダに並べます。アプリの `pubspec.yaml` に次を追加して `flutter pub get` を実行してください。

```yaml
dependencies:
  activity_recap_kit:
    path: ../activity-recap-kit
```

Git から導入する場合は `path` を次の `git` 設定に置き換えます。独自デザインの例や `RecapChart` を試す場合は、上のローカル指定を使うか、機能を含むコミットまたはタグを `ref` に指定します。

```yaml
dependencies:
  activity_recap_kit:
    git:
      url: https://github.com/takumi-dev/activity-recap-kit.git
      ref: v0.1.0
```

読書アプリの月別記録から、年間の読了数と昨年からの増減率を表示します。次のコードをサンプルアプリの `lib/main.dart` に保存し、`flutter run` で起動できます。

```dart
// Flutter 3.24でも動作するように、このインポートを使います。
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:activity_recap_kit/activity_recap_kit.dart';

void main() {
  const monthly = [2, 1, 4, 3, 5, 3, 2, 1, 4, 5, 6, 6];
  final slides = buildRecap(
    period: '読書 / 2026',
    metrics: [
      RecapMetric('読了数', monthly.reduce((a, b) => a + b),
          previous: 30, unit: '冊', history: monthly,
          caption: '約9日に1冊のペースです。'),
      const RecapMetric('読書時間', 126, previous: 105, unit: '時間'),
      const RecapMetric.highlight('よく読んだジャンル', 'SF'),
    ],
  );
  runApp(MaterialApp(
    home: Scaffold(body: SafeArea(child: RecapStories(
      slides: slides,
      autoplay: false,
      labels: const RecapLabels(previous: '前へ', next: '次へ',
          pause: '一時停止', play: '再生', export: 'PNGを保存'),
    ))),
  ));
}
```

## カスタマイズ例

導入例の `RecapStories(...)` を次の各ウィジェットに置き換えて試せます。プレイヤーは `Scaffold` の本文など、幅と高さが決まる場所に置きます。操作ボタンを付けずにダッシュボードに1枚だけ載せる場合は `RecapCard` を使います。

### 1枚だけ表示する

`colorful` は紫、ミント、オレンジの順に配色が変わります。プレイヤーはページ番号を自動で渡します。単体では `index` を0から指定でき、次の例ではミントになります。ほかのデザインはそれぞれ固定の配色です。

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

同じデータで全12種類を見比べるには、次の例で先頭のカードを一覧表示します。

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

### 配色・フォント・数値の書式を変える

`primary` は背景、`onPrimary` は見出しや数値、`secondaryContainer` は装飾・単位・増減率・グラフに使います。背景に対して両方の文字色が読みやすい組み合わせを選びます。`colorScheme` を渡すと `colorful` の循環配色も上書きします。

`BrandSans` はアプリに登録したフォント名に置き換えてください。既定のフォントを使う場合は `fontFamily` の行を省きます。以下の例では42を42.0と表示します。文章、グラフの値、増減率の計算には影響しません。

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

### 切り替え効果と再生を設定する

| 指定 | 動き |
| --- | --- |
| `transition: RecapTransition.slide` | 少し下から上に移動します（既定）。 |
| `transition: RecapTransition.fade` | 透明な状態から徐々に表示します。 |
| `transition: RecapTransition.zoom` | 92%から等倍に拡大します。 |
| `transition: RecapTransition.none` | すぐに次のカードを表示します。 |

スワイプ、左右の矢印キー、ボタンで移動し、スペースキーで再生と一時停止を切り替えます。バックグラウンドでは一時停止します。端末の「動きを減らす」設定が有効なときは切り替え効果と自動再生を抑えます。再生ボタンからは開始できます。

```dart
RecapStories(
  slides: slides,
  template: RecapTemplate.midnight,
  transition: RecapTransition.fade,
  autoplay: true,
  duration: const Duration(seconds: 7),
  onPageChanged: (index) => debugPrint('ページ ${index + 1}'),
  empty: const Center(child: Text('記録がありません')),
)
```

既定の間隔は5秒です。`duration` は正の時間を指定し、停止状態から始めるには `autoplay: false` を使います。`onPageChanged` は移動後の位置を0始まりで返します。全項目を省略したときは `empty` がプレイヤーの代わりに表示されます。導入例の `RecapLabels` で操作ボタンの説明をカード本文とは別に翻訳できます。

### カードごとにデザインを変える・独自のカードを作る

1枚目はチケット、2枚目は夕焼け、最後のジャンルは独自のレイアウトで表示します。スワイプ、再生、PNGの書き出しは共通です。`cardBuilder` を使う場合、色・フォント・数値書式は返すカードに直接指定します。独自のウィジェットでは文字の収まりや読み上げも調整できます。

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

### プレビューの比率を選び、PNGを書き出す

| 指定例 | 比率 | 用途 |
| --- | --- | --- |
| `exportSize: const Size(1080, 1440)` | 3:4（既定） | [レポート](docs/style-colorful.png) |
| `exportSize: const Size(1080, 1920)` | 9:16 | [縦長のストーリー](docs/style-japanese.png) |
| `exportSize: const Size(1080, 1080)` | 1:1 | [正方形の投稿](docs/style-minimal.png) |

プレビューには縦横比が、PNGには指定したピクセル数が反映されます。幅と高さは正の整数で指定します。大きな画像ほどメモリを使います。次の例ではダイアログを開くため、`Builder` で `MaterialApp` の内側の `context` を取得します。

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

この例はPNGをダイアログに表示します。書き出し対象はカード部分だけです。`onExport` を省くと保存ボタンを隠します。実機で `RenderRepaintBoundary.toImage` の対応を確認してください。共有や端末への保存はアプリで選べます。

## 入力データの扱い

集計期間の決定や生データの集計は呼び出し側で行います。値や履歴に負数・非有限の数は使えません。前期が未記録または0の場合、増減率は表示しません。操作文言は `RecapLabels`、数値の書式は `formatValue` で変更できます。

各項目に値と任意のグラフ用データを入力します。入力順は維持されます。数値が未記録ならそのカードを省き、0は表示します。文字列のハイライトには専用の値を使います。増減率は整数のパーセントに丸めます。集計期間、項目名、単位、説明文はアプリ側の言語で指定してください。

外部アカウント、分析用SDK、音楽、追加素材のダウンロード、サーバーは不要です。画像を保存・共有する際の同意や保存先はアプリ側で管理します。

## 増減率と文章のカードを作る

読了数が前期の30冊から42冊になると、`growthPercent` は40になります。数値の代わりに文章を載せるときは `RecapMetric.highlight` を使います。空白だけの文章は省かれます。補足は `caption` に指定できます。

計算だけを試す場合は、次の例をアプリの `example.dart` に保存し、`dart run example.dart` を実行します。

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

## サンプルの実行

```sh
git clone https://github.com/takumi-dev/activity-recap-kit.git
cd activity-recap-kit/example
flutter pub get
flutter run -d chrome
```

## テストとデモの再生成

リポジトリ直下で実行します。デモの変更は `tool/demo.html` または `tool/playground.dart` に加え、下記の手順で `docs/index.html` を再生成します。

```sh
flutter pub get
dart analyze --fatal-infos
flutter test
dart tool/build_demo.dart
```

[貢献ガイド](CONTRIBUTING.md) ・ [課題一覧](https://github.com/takumi-dev/activity-recap-kit/issues)
