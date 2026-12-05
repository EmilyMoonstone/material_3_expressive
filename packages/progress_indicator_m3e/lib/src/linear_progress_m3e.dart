import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:m3e_design/m3e_design.dart';

import '_tokens.dart';
import 'enums.dart';

/// Linear indicator that renders two **separate lanes** (active above, track below)
/// with a fixed vertical gap. Lanes never overlap.
class LinearProgressIndicatorM3E extends StatefulWidget {
  const LinearProgressIndicatorM3E({
    super.key,
    this.value, // null => indeterminate
    this.size = LinearProgressM3ESize.m,
    this.shape = ProgressM3EShape.wavy,
    this.activeColor,
    this.trackColor,
    this.phase = 0.0, // radians for wavy animation (external override)
    this.inset = 0.0, // horizontal inset on both sides, outside the rounded ends
  });

  final double? value;
  final LinearProgressM3ESize size;
  final ProgressM3EShape shape;
  final Color? activeColor;
  final Color? trackColor;
  final double phase;
  final double inset;

  @override
  State<LinearProgressIndicatorM3E> createState() =>
      _LinearProgressIndicatorM3EState();
}

class _LinearProgressIndicatorM3EState extends State<LinearProgressIndicatorM3E>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  bool get _shouldAnimate {
    final v = widget.value;
    return widget.shape == ProgressM3EShape.wavy &&
        (v == null || (v >= 1.0)) &&
        widget.phase == 0.0;
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..addListener(() {
        if (mounted && _shouldAnimate) setState(() {});
      });
    if (_shouldAnimate) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant LinearProgressIndicatorM3E oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_shouldAnimate) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      if (_controller.isAnimating) _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final m3e =
        theme.extension<M3ETheme>() ?? M3ETheme.defaults(theme.colorScheme);

    // Farben aus m3e_design beziehen (überschreibbar per Props)
    final active = widget.activeColor ?? m3e.colors.primary;
    final track = widget.trackColor ?? m3e.colors.surfaceContainerHighest;

    final spec = specForLinear(size: widget.size, shape: widget.shape);

    // Total height equals the taller of the two strokes sharing the same baseline.
    // For wavy, add vertical amplitude; for flat, it's just the trackHeight.
    final activeHeight = spec.isWavy
        ? (spec.trackHeight + 2 * spec.waveAmplitude)
        : spec.trackHeight;
    final totalHeight = activeHeight;

    final double phaseValue = widget.phase != 0.0
        ? widget.phase
        : (_shouldAnimate ? _controller.value * 2 * math.pi : 0.0);

    return RepaintBoundary(
      child: SizedBox(
        height: totalHeight,
        width: double.infinity,
        child: WaveAmplitude(
          target: waveAmplitudeFraction(widget.value),
          builder: (context, amplitude) => CustomPaint(
            painter: _LinearPainter(
              value: widget.value,
              spec: spec,
              active: widget.activeColor ?? active,
              track: widget.trackColor ?? track,
              phase: phaseValue,
              inset: widget.inset,
              amplitude: amplitude,
            ),
          ),
        ),
      ),
    );
  }
}

class _LinearPainter extends CustomPainter {
  _LinearPainter({
    required this.value,
    required this.spec,
    required this.active,
    required this.track,
    required this.phase,
    required this.inset,
    required this.amplitude,
  });

  final double? value;
  final LinearSpec spec;
  final Color active;
  final Color track;
  final double phase;
  final double inset;
  final double amplitude; // fraction of spec.waveAmplitude

  @override
  void paint(Canvas canvas, Size size) {
    // As in Compose, the rounded ends sit inside the bounds on both sides.
    final left = inset + spec.trackHeight / 2;
    final right = size.width - inset - spec.trackHeight / 2;
    final width = math.max(0.0, right - left);

    // both strokes share the same baseline (centerline)
    final cy = size.height / 2;
    final trackCy = cy;
    final activeCy = cy;

    // --- Draw track lane (flat pill) ---
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = spec.trackHeight
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    // compute progress fraction early for both lanes
    final double p = (value ?? 0).clamp(0.0, 1.0);

    // Wave-only mode: in wavy shape, when indeterminate or full (100%),
    // hide the track and end-dot; show only the wave which is animated via phase.
    final bool waveOnly = spec.isWavy && (value == null || p >= 1.0);

    // Track occupies the remaining segment to the right of the active,
    // leaving a fixed inter-stroke gap. For indeterminate, fill full width.
    // As in Compose's LinearWavyProgressIndicator, the gap is measured between
    // the rounded ends and grows in from zero, and the track is dropped once
    // there is no room left for it.
    final double capWidth = spec.trackHeight / 2;
    final double activeEndX = value == null ? right : (left + width * p);
    final bool hasActive = value == null || p > 0;
    final double trackStartX = value == null || !hasActive
        ? left
        : activeEndX +
            2 * capWidth +
            math.min(activeEndX - left, spec.gap);

    if (!waveOnly && trackStartX < right) {
      canvas.drawLine(Offset(trackStartX, trackCy), Offset(right, trackCy),
          base..color = track);
    }

    // --- Active lane ---
    if (spec.isWavy) {
      // wavy centerline
      final start = left;
      final end = value == null ? right : (left + width * p);
      final path = Path();
      const step = 1.5;
      final k = 2 * math.pi / spec.wavePeriod;
      final amp = spec.waveAmplitude * amplitude;

      double x = start;
      double y = activeCy + amp * math.sin(phase + (x - start) * k);
      path.moveTo(x, y);
      for (x = start + step; x <= end; x += step) {
        y = activeCy + amp * math.sin(phase + (x - start) * k);
        path.lineTo(x, y);
      }
      // precise end point
      y = activeCy + amp * math.sin(phase + (end - start) * k);
      path.lineTo(end, y);

      if (hasActive) {
        canvas.drawPath(
            path,
            base
              ..color = active
              ..strokeWidth = spec.trackHeight);
      }

      if (!waveOnly) _paintStopDot(canvas, right, activeEndX + capWidth, cy);
    } else {
      // flat active pill + end dot
      final start = left;
      final end = value == null ? right : (left + width * p);
      if (hasActive) {
        canvas.drawLine(
            Offset(start, activeCy),
            Offset(end, activeCy),
            base
              ..color = active
              ..strokeWidth = spec.trackHeight);
      }
      _paintStopDot(canvas, right, activeEndX + capWidth, cy);
    }
  }

  /// Draws the end dot concentric with the track's rounded end at [trackEndX].
  /// Once the active stroke's rounded end ([activeRightX]) comes within the gap
  /// of it, the dot shrinks in place so the gap between them is kept, and it
  /// disappears before they touch.
  void _paintStopDot(
      Canvas canvas, double trackEndX, double activeRightX, double cy) {
    final radius = math.min(
        spec.dotDiameter / 2, trackEndX - activeRightX - spec.gap);
    if (radius <= 0) return;
    canvas.drawCircle(Offset(trackEndX, cy), radius, Paint()..color = active);
  }

  @override
  bool shouldRepaint(covariant _LinearPainter old) =>
      value != old.value ||
      spec != old.spec ||
      active != old.active ||
      track != old.track ||
      phase != old.phase ||
      inset != old.inset ||
      amplitude != old.amplitude;
}
