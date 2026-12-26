import 'dart:convert';
import 'dart:io';

/// Run from the package root with the Dart SDK bundled with Flutter.
Future<void> main() async {
  final dart = Platform.resolvedExecutable;
  final dir = await Directory.systemTemp.createTemp('demo_');
  try {
    final code = File('${dir.path}/solver.js');
    final build = await Process.run(dart, [
      'compile',
      'js',
      '-O2',
      '--no-source-maps',
      'tool/playground.dart',
      '-o',
      code.path
    ]);
    if (build.exitCode != 0)
      throw StateError('${build.stdout}\n${build.stderr}');
    final license =
        File.fromUri(File(dart).parent.parent.uri.resolve('LICENSE'));
    // コピー用のウィジェットは実行可能なサンプルと同じソースを使う。
    final custom = await File('example/lib/custom.dart').readAsString();
    final card = custom.substring(custom.indexOf('// カスタムカード'));
    final html = (await File('tool/demo.html').readAsString())
        .replaceFirst('/* CLUB_CARD */', jsonEncode(card))
        .replaceFirst('<!-- SDK-LICENSE -->',
            '<!--\n${await license.readAsString()}\n-->')
        .replaceFirst('/* DART-SOLVER */', await code.readAsString());
    await Directory('docs').create(recursive: true);
    await File('docs/index.html').writeAsString(html);
  } finally {
    await dir.delete(recursive: true);
  }
}
