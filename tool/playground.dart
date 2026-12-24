import 'dart:convert';
import 'dart:js_interop';
import '../lib/model.dart';

@JS('registerDemo')
external void registerDemo(JSFunction callback);

void main() {
  registerDemo(((JSString json) {
    final data = jsonDecode(json.toDart) as Map<String, dynamic>;
    final metrics =
        (data['metrics'] as List<dynamic>).cast<Map<String, dynamic>>();
    final slides = buildRecap(period: data['period'] as String, metrics: [
      for (final m in metrics)
        if (m['value'] is String)
          RecapMetric.highlight(m['label'] as String, m['value'] as String,
              caption: m['caption'] as String)
        else
          RecapMetric(m['label'] as String, m['value'] as num?,
              unit: m['unit'] as String,
              previous: m['previous'] as num?,
              history: (m['history'] as List<dynamic>).cast<num>(),
              caption: m['caption'] as String)
    ]);
    return jsonEncode([
      for (final s in slides)
        {
          'period': s.period,
          'label': s.label,
          'value': s.text ?? s.value,
          'unit': s.unit,
          'change': s.growthPercent,
          'history': s.history,
          'caption': s.caption
        }
    ]).toJS;
  }).toJS);
}
