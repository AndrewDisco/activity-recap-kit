import 'dart:typed_data' as typed;
import 'dart:math' as math;
import 'dart:ui' as ui;
// Keep compatibility with Flutter 3.24, before material_ui was split out.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import '../model.dart';

/// The card alone, suitable for embedding or exporting without player controls.
class RecapCard extends StatelessWidget {
  /// Provide a slide, palette index and optional locale-specific number formatter.
  const RecapCard(
      {super.key,
      required this.slide,
      this.index = 0,
      this.colorScheme,
      this.formatValue});

  /// Data to display.
  final RecapSlide slide;

  /// Rotates between three color schemes.
  final int index;

  /// Customize number presentation, for example thousands separators.
  final String Function(num)? formatValue;

  /// Override the default card colors using primary, onPrimary and secondaryContainer.
  final ColorScheme? colorScheme;

  @override
  Widget build(BuildContext context) {
    final scheme = colorScheme;
    final colors = scheme == null
        ? const [
            [Color(0xff402483), Color(0xffffdc90), Color(0xfff7edff)],
            [Color(0xffb6f3d3), Color(0xff006552), Color(0xff052e32)],
            [Color(0xffff784c), Color(0xff712440), Color(0xff2d1228)]
          ][index % 3]
        : [scheme.primary, scheme.secondaryContainer, scheme.onPrimary];
    final growth = slide.growthPercent;
    final value =
        slide.text ?? formatValue?.call(slide.value!) ?? slide.value.toString();
    final delta = growth == null ? '' : '${growth > 0 ? '+' : ''}$growth%';
    Widget line(String text, double size,
            {Color? color, FontWeight weight = FontWeight.w700}) =>
        text.trim().isEmpty
            ? const SizedBox.shrink()
            : Align(
                alignment: AlignmentDirectional.centerStart,
                child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(text,
                        maxLines: 1,
                        style: TextStyle(
                            color: color ?? colors[2],
                            fontSize: size,
                            fontWeight: weight,
                            height: 1.08))));
    return AspectRatio(
        aspectRatio: .75,
        child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: ColoredBox(
                color: colors[0],
                child: LayoutBuilder(builder: (context, box) {
                  final w = math.min(box.maxWidth, box.maxHeight * .75);
                  return CustomPaint(
                      painter: _Art(slide.history, colors[1]),
                      child: Padding(
                          padding: EdgeInsets.all(w * .073),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                    flex: 4,
                                    child: FractionallySizedBox(
                                        widthFactor: .67,
                                        alignment: Alignment.centerLeft,
                                        child: line(slide.period, w * .05))),
                                const Spacer(flex: 3),
                                Expanded(
                                    flex: 4,
                                    child: line(slide.label, w * .084)),
                                Expanded(
                                    flex: 9,
                                    child: line(value, w * .28,
                                        weight: FontWeight.w900)),
                                Expanded(
                                    flex: 3,
                                    child: line(
                                        [slide.unit, delta]
                                            .where((s) => s.isNotEmpty)
                                            .join('   ·   '),
                                        w * .066,
                                        color: colors[1])),
                                const Spacer(flex: 10),
                                Expanded(
                                    flex: 3,
                                    child: line(slide.caption, w * .047)),
                              ])));
                }))));
  }
}

class _Art extends CustomPainter {
  _Art(this.buckets, this.ink);
  final List<num> buckets;
  final Color ink;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .019;
    for (int i = 0; i < 6; i++) {
      canvas.drawCircle(Offset(w * .98, h * .02), w * (.08 + .045 * i), stroke);
    }
    if (buckets.isEmpty) return;
    final peak = buckets.fold<num>(0, math.max);
    final step = w * .854 / buckets.length;
    final fill = Paint()..color = ink;
    for (int i = 0; i < buckets.length; i++) {
      final height = peak == 0 ? 0.0 : h * .176 * (buckets[i] / peak);
      final rect = Rect.fromLTWH(w * .073 + i * step, h * .824 - height,
          step * .74, math.max(height, w * .007));
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(step * .2)), fill);
    }
  }

  @override
  bool shouldRepaint(_Art oldDelegate) =>
      oldDelegate.buckets != buckets || oldDelegate.ink != ink;
}

/// Localize the controls independently from your metric labels.
class RecapLabels {
  /// English defaults.
  const RecapLabels(
      {this.previous = 'Previous',
      this.next = 'Next',
      this.pause = 'Pause',
      this.play = 'Play',
      this.export = 'Export PNG'});

  /// Previous slide tooltip.
  final String previous;

  /// Next slide tooltip.
  final String next;

  /// Pause tooltip.
  final String pause;

  /// Play tooltip.
  final String play;

  /// Export tooltip.
  final String export;
}

/// A story player for a bounded area. Supply [onExport] to enable PNG capture.
class RecapStories extends StatefulWidget {
  /// Missing slides show [empty]. Autoplay respects reduced motion.
  const RecapStories(
      {super.key,
      required this.slides,
      this.autoplay = true,
      this.duration = const Duration(seconds: 5),
      this.onExport,
      this.empty = const SizedBox.shrink(),
      this.labels = const RecapLabels(),
      this.colorScheme,
      this.formatValue});

  /// Ordered story cards, normally from [buildRecap].
  final List<RecapSlide> slides;

  /// Whether to start playing on entry.
  final bool autoplay;

  /// How long each card stays on screen.
  final Duration duration;

  /// Called with the current slide and PNG bytes. The host chooses where to send them.
  final Future<void> Function(RecapSlide slide, typed.Uint8List png)? onExport;

  /// What to show when no metrics are available.
  final Widget empty;

  /// Custom button text.
  final RecapLabels labels;

  /// Override numeric display.
  final String Function(num)? formatValue;

  /// Override the default card colors using primary, onPrimary and secondaryContainer.
  final ColorScheme? colorScheme;

  @override
  State<RecapStories> createState() => _RecapStoriesState();
}

class _RecapStoriesState extends State<RecapStories>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final _boundary = GlobalKey();
  late final AnimationController _clock;
  int _page = 0;
  bool _playing = false, _active = true, _reduced = false, _saving = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _active = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    _playing = widget.autoplay;
    _clock = AnimationController(
        vsync: this,
        duration: widget.duration,
        animationBehavior: AnimationBehavior.preserve)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          if (_page + 1 < widget.slides.length) {
            _move(_page + 1);
          } else {
            setState(() => _playing = false);
          }
        }
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = MediaQuery.disableAnimationsOf(context);
    if (_reduced) _playing = false;
    _sync();
  }

  @override
  void didUpdateWidget(RecapStories oldWidget) {
    super.didUpdateWidget(oldWidget);
    _clock.duration = widget.duration;
    if (oldWidget.autoplay != widget.autoplay)
      _playing = widget.autoplay && !_reduced;
    if (widget.slides.isEmpty ||
        _page >= widget.slides.length ||
        oldWidget.slides.isEmpty) {
      _page = 0;
      _clock.reset();
      _playing = widget.autoplay && !_reduced;
    }
    _sync();
  }

  void _sync() {
    if (widget.duration <= Duration.zero)
      throw ArgumentError('Use a positive duration');
    if (_active && _playing && !_saving && widget.slides.isNotEmpty) {
      if (!_clock.isAnimating) _clock.forward();
    } else {
      _clock.stop();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _active = state == AppLifecycleState.resumed;
    _sync();
  }

  void _move(int to) {
    if (_saving || to < 0 || to >= widget.slides.length) return;
    setState(() => _page = to);
    _clock.reset();
    _sync();
  }

  void _toggle() {
    if (_saving) return;
    if (_clock.isCompleted) _move(0);
    setState(() => _playing = !_playing);
    _sync();
  }

  Future<void> _export() async {
    final callback = widget.onExport;
    if (_saving || callback == null) return;
    final slide = widget.slides[_page];
    setState(() => _saving = true);
    _sync();
    try {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted ||
          widget.slides.isEmpty ||
          !identical(slide, widget.slides[_page])) return;
      final target = _boundary.currentContext!.findRenderObject()!
          as RenderRepaintBoundary;
      final image = await target.toImage(pixelRatio: 1080 / target.size.width);
      late final typed.ByteData? data;
      try {
        data = await image.toByteData(format: ui.ImageByteFormat.png);
      } finally {
        image.dispose();
      }
      if (data == null) throw StateError('PNG encoding failed');
      if (mounted)
        await callback(slide,
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
        _sync();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.slides.isEmpty) return widget.empty;
    final labels = widget.labels;
    final slide = widget.slides[_page];
    return CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
              _move(_page - 1),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
              _move(_page + 1),
          const SingleActivator(LogicalKeyboardKey.space): _toggle,
        },
        child: Focus(
            autofocus: true,
            child: Column(children: [
              AnimatedBuilder(
                  animation: _clock,
                  builder: (context, child) => Row(children: [
                        for (int i = 0; i < widget.slides.length; i++)
                          Expanded(
                              child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 2),
                                  child: LinearProgressIndicator(
                                      value: i < _page
                                          ? 1
                                          : i == _page
                                              ? _clock.value
                                              : 0)))
                      ])),
              const SizedBox(height: 12),
              Expanded(
                  child: Center(
                      child: GestureDetector(
                          onHorizontalDragEnd: (details) {
                            final speed = details.primaryVelocity ?? 0;
                            if (speed.abs() > 120)
                              _move(_page + (speed < 0 ? 1 : -1));
                          },
                          child: TweenAnimationBuilder<double>(
                              key: ValueKey(_page),
                              tween:
                                  Tween(begin: _reduced ? 1.0 : 0.0, end: 1.0),
                              duration:
                                  Duration(milliseconds: _reduced ? 0 : 220),
                              builder: (context, value, child) =>
                                  Transform.translate(
                                      offset: Offset(0, 12 * (1 - value)),
                                      child: child),
                              child: RepaintBoundary(
                                  key: _boundary,
                                  child: RecapCard(
                                      slide: slide,
                                      index: _page,
                                      colorScheme: widget.colorScheme,
                                      formatValue: widget.formatValue)))))),
              const SizedBox(height: 8),
              Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    IconButton(
                        tooltip: labels.previous,
                        onPressed: _saving || _page == 0
                            ? null
                            : () => _move(_page - 1),
                        icon: const Icon(Icons.chevron_left)),
                    IconButton(
                        tooltip: _playing ? labels.pause : labels.play,
                        onPressed: _saving ? null : _toggle,
                        icon: Icon(_playing ? Icons.pause : Icons.play_arrow)),
                    Text('${_page + 1} / ${widget.slides.length}'),
                    IconButton(
                        tooltip: labels.next,
                        onPressed: _saving || _page == widget.slides.length - 1
                            ? null
                            : () => _move(_page + 1),
                        icon: const Icon(Icons.chevron_right)),
                    if (widget.onExport != null)
                      IconButton(
                          tooltip: labels.export,
                          onPressed: _saving ? null : _export,
                          icon: const Icon(Icons.file_download_outlined))
                  ])
            ])));
  }
}
