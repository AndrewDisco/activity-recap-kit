import '../lib/model.dart';

/// Measure 50 slides with 12 monthly buckets. Excludes drawing and PNG encoding.
void main() {
  final metrics = List.generate(
      50,
      (i) => RecapMetric('Metric $i', i * 10,
          previous: i, history: List.generate(12, (month) => month + i)));
  int run() => buildRecap(period: '2026', metrics: metrics).length;
  measure(run);
}

// Median of nine batches, including snapshot construction.
/// Run a warm-up and report the median time per operation.
void measure(int Function() run) {
  int count = 0;
  for (int i = 0; i < 50; i++) {
    count += run();
  }
  final samples = <double>[];
  for (int b = 0; b < 9; b++) {
    final watch = Stopwatch()..start();
    for (int i = 0; i < 250; i++) {
      count += run();
    }
    watch.stop();
    samples.add(watch.elapsedMicroseconds / 250);
  }
  samples.sort();
  // ignore: avoid_print
  print('Median ${samples[4].toStringAsFixed(2)} us/op, checksum $count');
}
