import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:progress_indicator_m3e/progress_indicator_m3e.dart';

void main() {
  Future<void> pumpAt(
    WidgetTester tester, {
    required double? value,
    required ProgressM3EShape shape,
    required CircularProgressM3ESize size,
  }) =>
      tester.pumpWidget(MaterialApp(
        home: Center(
          child: CircularProgressIndicatorM3E(
            value: value,
            shape: shape,
            size: size,
          ),
        ),
      ));

  _RecordingCanvas record(WidgetTester tester) {
    final paint = find.descendant(
      of: find.byType(CircularProgressIndicatorM3E),
      matching: find.byType(CustomPaint),
    );
    final CustomPaint customPaint = tester.widget(paint.first);
    final recorder = _RecordingCanvas(tester.getSize(paint.first));
    customPaint.painter!.paint(recorder, recorder.size);
    return recorder;
  }

  for (final shape in ProgressM3EShape.values) {
    for (final size in CircularProgressM3ESize.values) {
      testWidgets('0% is a full track ring ($shape, $size)', (tester) async {
        await pumpAt(tester, value: 0, shape: shape, size: size);
        final canvas = record(tester);
        expect(canvas.arcs, hasLength(1), reason: 'only the track');
        expect(canvas.arcs.single.sweep, closeTo(2 * math.pi, 1e-9));
        expect(canvas.paths, isEmpty);
      });

      testWidgets('no track once the gap closes the ring ($shape, $size)',
          (tester) async {
        await pumpAt(tester, value: 0.99, shape: shape, size: size);
        final canvas = record(tester);
        expect(canvas.arcs.length + canvas.paths.length, 1,
            reason: 'only the active stroke');
      });

      testWidgets('gap is measured between the rounded ends ($shape, $size)',
          (tester) async {
        await pumpAt(tester, value: 0.5, shape: shape, size: size);
        final canvas = record(tester);
        final track = canvas.arcs.first;
        final radius = track.rect.width / 2;
        const stroke = 4.0;
        // The active stroke starts at 12 o'clock and sweeps half the ring.
        final activeEnd = -math.pi / 2 + math.pi;
        final gapBetweenCaps = (track.start - activeEnd) * radius - stroke;
        expect(gapBetweenCaps, closeTo(4, 1e-9));
      });
    }

    testWidgets('indeterminate spins ($shape)', (tester) async {
      await pumpAt(tester,
          value: null, shape: shape, size: CircularProgressM3ESize.m);
      final first = record(tester);
      await tester.pump(const Duration(milliseconds: 300));
      final second = record(tester);
      expect(second.signature, isNot(first.signature));
    });
  }

  for (final size in CircularProgressM3ESize.values) {
    testWidgets('wave stays inside the widget ($size)', (tester) async {
      await pumpAt(tester,
          value: 0.5, shape: ProgressM3EShape.wavy, size: size);
      final canvas = record(tester);
      final bounds = canvas.paths.single.getBounds().inflate(2);
      expect(Offset.zero & canvas.size, _contains(bounds));
    });

    testWidgets('wave flattens near the end ($size)', (tester) async {
      await pumpAt(tester,
          value: 0.5, shape: ProgressM3EShape.wavy, size: size);
      final wavy = record(tester).radialSpread.single;
      await pumpAt(tester,
          value: 0.97, shape: ProgressM3EShape.wavy, size: size);
      await tester.pumpAndSettle();
      final flat = record(tester).radialSpread.single;
      expect(wavy, greaterThan(3));
      // The path is a polyline, so its chords sag slightly inside the arc.
      expect(flat, lessThan(0.1));
    });
  }
}

Matcher _contains(Rect inner) => predicate<Rect>(
    (outer) =>
        outer.left <= inner.left + 1e-9 &&
        outer.top <= inner.top + 1e-9 &&
        outer.right >= inner.right - 1e-9 &&
        outer.bottom >= inner.bottom - 1e-9,
    'contains $inner');

class _Arc {
  _Arc(this.rect, this.start, this.sweep);
  final Rect rect;
  final double start;
  final double sweep;
}

class _RecordingCanvas implements Canvas {
  _RecordingCanvas(this.size);

  final Size size;
  final List<_Arc> arcs = [];
  final List<Path> paths = [];

  String get signature => [
        for (final a in arcs) '${a.start}:${a.sweep}',
        for (final p in paths) '${p.getBounds()}',
      ].join(',');

  /// Difference between the farthest and nearest point of each path from the
  /// centre: zero for a plain arc, twice the amplitude for a full wave.
  List<double> get radialSpread => [
        for (final path in paths)
          () {
            final center = size.center(Offset.zero);
            var near = double.infinity, far = 0.0;
            for (final metric in path.computeMetrics()) {
              for (var d = 0.0; d <= metric.length; d += 0.5) {
                final r =
                    (metric.getTangentForOffset(d)!.position - center).distance;
                near = math.min(near, r);
                far = math.max(far, r);
              }
            }
            return far - near;
          }(),
      ];

  @override
  void drawArc(Rect rect, double startAngle, double sweepAngle, bool useCenter,
          Paint paint) =>
      arcs.add(_Arc(rect, startAngle, sweepAngle));

  @override
  void drawPath(Path path, Paint paint) => paths.add(path);

  @override
  dynamic noSuchMethod(Invocation invocation) {}
}
