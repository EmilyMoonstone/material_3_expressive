import 'package:flutter/material.dart';

import 'enums.dart';

@immutable
class Palette {
  const Palette(this.cs);
  final ColorScheme cs;

  // Use theme roles; callers can override colors if needed.
  Color get active => cs.primary;
  Color get track => cs.onSurfaceVariant.withValues(alpha: 0.24);
  Color get bg => cs.surface;
}

@immutable
class LinearSpec {
  const LinearSpec({
    required this.trackHeight,
    required this.gap,
    required this.dotDiameter,
    required this.trailingMargin,
    required this.isWavy,
    this.waveAmplitude = 0,
    this.wavePeriod = 40,
  });

  final double trackHeight;
  final double gap; // vertical space between active lane and track lane
  final double dotDiameter;
  final double trailingMargin; // empty space at the far right
  final bool isWavy;
  final double waveAmplitude;
  final double wavePeriod;
}

LinearSpec specForLinear({
  required LinearProgressM3ESize size,
  required ProgressM3EShape shape,
}) =>
    switch ((shape, size)) {
      (ProgressM3EShape.flat, LinearProgressM3ESize.s) => const LinearSpec(
          trackHeight: 4,
          gap: 4,
          dotDiameter: 4,
          trailingMargin: 4,
          isWavy: false,
        ),
      (ProgressM3EShape.flat, LinearProgressM3ESize.m) => const LinearSpec(
          trackHeight: 8,
          gap: 4,
          dotDiameter: 4,
          trailingMargin: 8,
          isWavy: false,
        ),
      (ProgressM3EShape.wavy, LinearProgressM3ESize.s) => const LinearSpec(
          trackHeight: 4,
          gap: 4,
          dotDiameter: 4,
          trailingMargin: 10,
          isWavy: true,
          waveAmplitude: 3,
          wavePeriod: 40,
        ),
      (ProgressM3EShape.wavy, LinearProgressM3ESize.m) => const LinearSpec(
          trackHeight: 8,
          gap: 4,
          dotDiameter: 4,
          trailingMargin: 14,
          isWavy: true,
          waveAmplitude: 3,
          wavePeriod: 40,
        ),
    };

/// Gap between the rounded ends of the active stroke and the track.
const double progressTrackGap = 4;

/// Duration of the wave amplitude change (Compose MotionTokens.DurationLong2).
const Duration waveAmplitudeDuration = Duration(milliseconds: 500);

/// Wave amplitude fraction for a progress value, after Compose's
/// `WavyProgressIndicatorDefaults.indicatorAmplitude`: flat up to 10% and from
/// 95%, so the stroke ends on the centerline near the start and the end dot.
/// Indeterminate and complete keep the full wave.
double waveAmplitudeFraction(double? value) {
  if (value == null || value >= 1) return 1;
  return value <= 0.1 || value >= 0.95 ? 0 : 1;
}

/// Animates the wave amplitude fraction towards [target] with Compose's curves.
class WaveAmplitude extends StatelessWidget {
  const WaveAmplitude({super.key, required this.target, required this.builder});

  final double target;
  final Widget Function(BuildContext context, double amplitude) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(end: target),
        duration: waveAmplitudeDuration,
        curve: target > 0 ? Easing.standard : Easing.emphasizedAccelerate,
        builder: (context, amplitude, _) => builder(context, amplitude),
      );
}
