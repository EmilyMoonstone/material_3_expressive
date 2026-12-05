import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:progress_indicator_m3e/progress_indicator_m3e.dart';

void main() {
  Future<_RecordingCanvas> paintAt(
    WidgetTester tester, {
    required double value,
    required ProgressM3EShape shape,
    required LinearProgressM3ESize size,
  }) async {
    await tester.pumpWidget(MaterialApp(
      home: Center(
        child: SizedBox(
          width: 200,
          child: LinearProgressIndicatorM3E(
            value: value,
            shape: shape,
            size: size,
          ),
        ),
      ),
    ));
    final paint = find.descendant(
      of: find.byType(LinearProgressIndicatorM3E),
      matching: find.byType(CustomPaint),
    );
    final CustomPaint customPaint = tester.widget(paint.first);
    final recorder = _RecordingCanvas();
    customPaint.painter!.paint(recorder, tester.getSize(paint.first));
    return recorder;
  }

  for (final shape in ProgressM3EShape.values) {
    for (final size in LinearProgressM3ESize.values) {
      testWidgets('end dot sits on the track end ($shape, $size)',
          (tester) async {
        final canvas =
            await paintAt(tester, value: 0.5, shape: shape, size: size);
        expect(canvas.circleCenters, hasLength(1));
        expect(canvas.circleCenters.single, canvas.lines.first.end,
            reason: 'the track must not extend past the end dot');
      });

      testWidgets('rounded ends touch both edges ($shape, $size)',
          (tester) async {
        final canvas =
            await paintAt(tester, value: 0, shape: shape, size: size);
        final track = canvas.lines.single;
        expect(track.start.dx - track.width / 2, 0);
        expect(track.end.dx + track.width / 2, 200);
      });

      testWidgets('no active stroke at 0% ($shape, $size)', (tester) async {
        final canvas =
            await paintAt(tester, value: 0, shape: shape, size: size);
        expect(canvas.lines, hasLength(1), reason: 'only the track');
        expect(canvas.paths, isEmpty);
      });

      testWidgets('no track once the gap reaches the end ($shape, $size)',
          (tester) async {
        final canvas =
            await paintAt(tester, value: 0.97, shape: shape, size: size);
        expect(canvas.lines.length + canvas.paths.length, 1,
            reason: 'only the active stroke');
      });
    }
  }

  for (final size in LinearProgressM3ESize.values) {
    for (final value in [0.05, 0.97]) {
      testWidgets('wave is flat at $value ($size)', (tester) async {
        final wavy = await paintAt(tester,
            value: 0.5, shape: ProgressM3EShape.wavy, size: size);
        expect(wavy.paths.single.height, greaterThan(5));
        await paintAt(tester,
            value: value, shape: ProgressM3EShape.wavy, size: size);
        await tester.pumpAndSettle();
        final flat = await paintAt(tester,
            value: value, shape: ProgressM3EShape.wavy, size: size);
        expect(flat.paths.single.height, 0,
            reason: 'the stroke ends on the centerline');
      });
    }

    for (final value in [0.01, 0.5]) {
      testWidgets('gap is measured between the rounded ends at $value ($size)',
          (tester) async {
        final canvas = await paintAt(tester,
            value: value, shape: ProgressM3EShape.flat, size: size);
        final track = canvas.lines[0];
        final active = canvas.lines[1];
        final double visibleGap = (track.start.dx - track.width / 2) -
            (active.end.dx + active.width / 2);
        // The gap grows in with the active stroke, up to the full gap.
        final double activeLength = active.end.dx - active.start.dx;
        expect(visibleGap, closeTo(math.min(activeLength, 4), 1e-9));
      });
    }

    for (final value in [0.9, 0.95, 0.97, 0.99, 1.0]) {
      testWidgets('end dot keeps the gap to the active end at $value ($size)',
          (tester) async {
        final canvas = await paintAt(tester,
            value: value, shape: ProgressM3EShape.flat, size: size);
        final active = canvas.lines.last;
        final activeRight = active.end.dx + active.width / 2;
        for (final dot in canvas.circles) {
          expect(dot.center.dx - dot.radius - activeRight,
              greaterThanOrEqualTo(4 - 1e-9));
        }
      });
    }
  }
}

class _Line {
  _Line(this.start, this.end, this.width);
  final Offset start;
  final Offset end;
  final double width;
}

class _RecordingCanvas implements Canvas {
  final List<_Line> lines = [];
  final List<({Offset center, double radius})> circles = [];

  List<Offset> get circleCenters => [for (final c in circles) c.center];
  final List<Rect> paths = [];

  @override
  void drawLine(Offset p1, Offset p2, Paint paint) =>
      lines.add(_Line(p1, p2, paint.strokeWidth));

  @override
  void drawPath(Path path, Paint paint) => paths.add(path.getBounds());

  @override
  void drawCircle(Offset c, double radius, Paint paint) =>
      circles.add((center: c, radius: radius));

  @override
  dynamic noSuchMethod(Invocation invocation) {}
}
