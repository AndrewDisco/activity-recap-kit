import 'dart:typed_data' as typed;
import 'dart:math' as math;
import 'dart:ui' as ui;
// Keep compatibility with Flutter 3.24, before material_ui was split out.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import '../model.dart';

/// Preset artwork. Pass a ColorScheme for brand colors.
enum RecapTemplate {
  /// Rotating palettes and concentric rings.
  colorful,

  /// Paper and ink, without decorative lines.
  minimal,

  /// Warm accents and a fine inset frame.
  elegant,

  /// Dark background and bright diagonal lines.
  neon,

  /// Blue with a solid header rule.
  corporate,

  /// Red sun on washi-inspired cream.
  japanese,
}

/// How the next slide enters, unless the system requests reduced motion.
enum RecapTransition {
  /// Move upward.
  slide,

  /// Cross from transparent to opaque.
  fade,

  /// Scale up from 92 percent.
  zoom,

  /// Change instantly.
  none,
}

/// Replace the artwork while retaining navigation and export.
typedef RecapCardBuilder = Widget Function(
    BuildContext context, RecapSlide slide, int index);

/// The card alone, suitable for embedding or exporting without player controls.
class RecapCard extends StatelessWidget {
  /// Provide a slide, palette index and optional locale-specific number formatter.
  const RecapCard(
      {super.key,
      required this.slide,
      this.index = 0,
      this.template = RecapTemplate.colorful,
      this.fontFamily,
      this.colorScheme,
      this.formatValue});

  /// Data to display.
  final RecapSlide slide;

  /// Rotates between three color schemes.
  final int index;

  /// Customize number presentation, for example thousands separators.
  final String Function(num)? formatValue;

  /// Preset decoration and palette.
  final RecapTemplate template;

  /// Optional font family declared by the host app.
  final String? fontFamily;

  /// Override the default card colors using primary, onPrimary and secondaryContainer.
  final ColorScheme? colorScheme;

  @override
  Widget build(BuildContext context) {
    final scheme = colorScheme;
    final colors = scheme == null
        ? switch (template) {
            RecapTemplate.colorful => const [
                [Color(0xff402483), Color(0xffffdc90), Color(0xfff7edff)],
                [Color(0xffb6f3d3), Color(0xff006552), Color(0xff052e32)],
                [Color(0xffff784c), Color(0xff712440), Color(0xff2d1228)]
              ][index % 3],
            RecapTemplate.minimal => const [
                Color(0xfff6f5ef),
                Color(0xff365746),
                Color(0xff182824)
              ],
            RecapTemplate.elegant => const [
                Color(0xff292031),
                Color(0xffefcf95),
                Color(0xfffff4da)
              ],
            RecapTemplate.neon => const [
                Color(0xff10112a),
                Color(0xffabff45),
                Color(0xfff7f5ff)
              ],
            RecapTemplate.corporate => const [
                Color(0xff112e59),
                Color(0xff89d4ff),
                Color(0xfff2f7ff)
              ],
            RecapTemplate.japanese => const [
                Color(0xfffff7e6),
                Color(0xffae332c),
                Color(0xff292423)
              ],
          }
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
                            fontFamily: fontFamily,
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
                      painter: _Art(slide.history, colors[1], template),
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
  _Art(this.buckets, this.ink, this.template);
  final RecapTemplate template;
  final List<num> buckets;
  final Color ink;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .019;
    switch (template) {
      case RecapTemplate.minimal:
        break;
      case RecapTemplate.elegant:
        canvas.drawRect(Rect.fromLTWH(w * .035, w * .035, w * .93, h - w * .07),
            stroke..strokeWidth = w * .003);
      case RecapTemplate.neon:
        for (int j = 0; j < 4; j++) {
          canvas.drawLine(Offset(w * (.68 + j * .076), h * .18),
              Offset(w * (.83 + j * .076), 0), stroke);
        }
      case RecapTemplate.corporate:
        canvas.drawRect(Rect.fromLTWH(0, 0, w, h * .025), Paint()..color = ink);
      case RecapTemplate.japanese:
        canvas.drawCircle(
            Offset(w * .844, h * .105), w * .082, Paint()..color = ink);
      case RecapTemplate.colorful:
        for (int i = 0; i < 6; i++) {
          canvas.drawCircle(
              Offset(w * .98, h * .02), w * (.08 + .045 * i), stroke);
        }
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
      oldDelegate.buckets != buckets ||
      oldDelegate.ink != ink ||
      oldDelegate.template != template;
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
      this.template = RecapTemplate.colorful,
      this.fontFamily,
      this.cardBuilder,
      this.transition = RecapTransition.slide,
      this.exportSize = const Size(1080, 1440),
      this.onPageChanged,
      this.autoplay = true,
      this.duration = const Duration(seconds: 5),
      this.onExport,
      this.empty = const SizedBox.shrink(),
      this.labels = const RecapLabels(),
      this.colorScheme,
      this.formatValue});

  /// Optional artwork builder inside the capture boundary.
  final RecapCardBuilder? cardBuilder;

  /// Entry effect. Reduced motion always wins.
  final RecapTransition transition;

  /// Positive whole-pixel dimensions used both for preview ratio and PNG output.
  final Size exportSize;

  /// Called after manual or automatic navigation.
  final ValueChanged<int>? onPageChanged;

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

  /// Preset decoration and palette.
  final RecapTemplate template;

  /// Optional font family declared by the host app.
  final String? fontFamily;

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
    widget.onPageChanged?.call(to);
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
      final size = widget.exportSize;
      final image =
          await target.toImage(pixelRatio: size.width / target.size.width);
      ui.Image? exact;

      late final typed.ByteData? data;
      try {
        if (image.width != size.width || image.height != size.height) {
          final recorder = ui.PictureRecorder();
          Canvas(recorder).drawImageRect(
              image,
              Rect.fromLTWH(
                  0, 0, image.width.toDouble(), image.height.toDouble()),
              Offset.zero & size,
              Paint());
          final picture = recorder.endRecording();
          try {
            exact =
                await picture.toImage(size.width.toInt(), size.height.toInt());
          } finally {
            picture.dispose();
          }
        }
        data =
            await (exact ?? image).toByteData(format: ui.ImageByteFormat.png);
      } finally {
        exact?.dispose();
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
    final size = widget.exportSize;
    if (!size.isFinite ||
        size.isEmpty ||
        size.width % 1 != 0 ||
        size.height % 1 != 0)
      throw ArgumentError('Use positive integer export dimensions');
    final motion = _reduced ? RecapTransition.none : widget.transition;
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
                              tween: Tween(
                                  begin: motion == RecapTransition.none
                                      ? 1.0
                                      : 0.0,
                                  end: 1.0),
                              duration: Duration(
                                  milliseconds:
                                      motion == RecapTransition.none ? 0 : 220),
                              builder: (context, value, child) =>
                                  switch (motion) {
                                    RecapTransition.slide =>
                                      Transform.translate(
                                          offset: Offset(0, 12 * (1 - value)),
                                          child: child),
                                    RecapTransition.fade =>
                                      Opacity(opacity: value, child: child),
                                    RecapTransition.zoom => Transform.scale(
                                        scale: .92 + .08 * value, child: child),
                                    RecapTransition.none => child!,
                                  },
                              child: AspectRatio(
                                  aspectRatio: size.aspectRatio,
                                  child: RepaintBoundary(
                                      key: _boundary,
                                      child: widget.cardBuilder
                                              ?.call(context, slide, _page) ??
                                          RecapCard(
                                              slide: slide,
                                              index: _page,
                                              colorScheme: widget.colorScheme,
                                              fontFamily: widget.fontFamily,
                                              template: widget.template,
                                              formatValue:
                                                  widget.formatValue))))))),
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
