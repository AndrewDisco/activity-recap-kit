/// A local statistic for a period. Set [value] to null for missing data.
final class RecapMetric {
  /// Use non-negative counts or measurements and comparable historical buckets.
  const RecapMetric(this.label, this.value,
      {this.unit = '',
      this.previous,
      this.history = const [],
      this.caption = ''})
      : text = null;

  /// A text-only highlight such as a favorite genre. Blank highlights are skipped.
  const RecapMetric.highlight(this.label, String highlight,
      {this.caption = '', this.unit = ''})
      : text = highlight,
        value = null,
        previous = null,
        history = const [];

  /// Text for a categorical observation.
  final String? text;

  /// Short, localized title.
  final String label;

  /// Zero is meaningful. Missing metrics are left out of the story.
  final num? value;

  /// Unit placed below the value.
  final String unit;

  /// Previous period total, if known.
  final num? previous;

  /// Ordered bucket values. Empty data omits the chart.
  final List<num> history;

  /// Optional, localized personal observation.
  final String caption;
}

/// A validated, immutable slide. Assemble slides with [buildRecap].
final class RecapSlide {
  RecapSlide._(this.period, this.label, this.value, this.text, this.unit,
      this.growthPercent, this.history, this.caption);

  /// The time interval to display.
  final String period;

  /// The metric title.
  final String label;

  /// Actual observation, including zero.
  final num? value;

  /// The non-numeric highlight when the card has no count.
  final String? text;

  /// Unit of measurement.
  final String unit;

  /// Rounded percent change, omitted for missing and zero baselines.
  final int? growthPercent;

  /// An immutable copy of the buckets.
  final List<num> history;

  /// An optional explanation or highlight.
  final String caption;
}

/// Assemble a story in input order. Missing observations are skipped.
List<RecapSlide> buildRecap(
    {required String period, required Iterable<RecapMetric> metrics}) {
  if (period.trim().isEmpty) throw ArgumentError('Provide a period');
  final slides = <RecapSlide>[];
  for (final metric in metrics) {
    final text = metric.text;
    if (text != null) {
      if (text.trim().isEmpty) continue;
      if (metric.label.trim().isEmpty)
        throw ArgumentError('Provide a highlight label');
      slides.add(RecapSlide._(period, metric.label, null, text, metric.unit,
          null, const [], metric.caption));
      continue;
    }
    final value = metric.value;
    if (value == null) continue;
    final previous = metric.previous;
    if (metric.label.trim().isEmpty ||
        [value, if (previous != null) previous, ...metric.history]
            .any((n) => !n.isFinite || n < 0)) {
      throw ArgumentError(
          'Each slide needs a label and finite non-negative data');
    }
    final delta =
        previous == null || previous == 0 ? null : (value / previous - 1) * 100;
    slides.add(RecapSlide._(
        period,
        metric.label,
        value,
        null,
        metric.unit,
        delta != null && delta.isFinite && delta.abs() <= 9007199254740991
            ? delta.round()
            : null,
        List<num>.unmodifiable(metric.history),
        metric.caption));
  }
  return List<RecapSlide>.unmodifiable(slides);
}
