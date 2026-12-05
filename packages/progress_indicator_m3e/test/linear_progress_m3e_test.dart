import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:progress_indicator_m3e/progress_indicator_m3e.dart';

void main() {
  for (final shape in ProgressM3EShape.values) {
    for (final size in LinearProgressM3ESize.values) {
      testWidgets('end dot sits on the track end ($shape, $size)',
          (tester) async {
        await tester.pumpWidget(MaterialApp(
          home: Center(
            child: SizedBox(
              width: 200,
              child: LinearProgressIndicatorM3E(
                value: 0.5,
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
        final Size canvasSize = tester.getSize(paint.first);
        final recorder = _RecordingCanvas();
        customPaint.painter!.paint(recorder, canvasSize);

        expect(recorder.lineEnds, isNotEmpty);
        expect(recorder.circleCenters, hasLength(1));
        expect(recorder.circleCenters.single, recorder.lineEnds.first,
            reason: 'the track must not extend past the end dot');
      });
    }
  }
}

class _RecordingCanvas implements Canvas {
  final List<Offset> lineEnds = [];
  final List<Offset> circleCenters = [];

  @override
  void drawLine(Offset p1, Offset p2, Paint paint) => lineEnds.add(p2);

  @override
  void drawCircle(Offset c, double radius, Paint paint) =>
      circleCenters.add(c);

  @override
  dynamic noSuchMethod(Invocation invocation) {}
}
