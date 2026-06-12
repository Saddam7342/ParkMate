import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:parkmate/app/core/animation/animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

/// The saved voice note (`.voice-card`): a play/pause control beside an
/// animated waveform, with the clip duration. When [playing] the bars
/// dance and turn cyan; otherwise they rest in brand blue.
///
/// Playback is mocked — [playing] is UI state owned by the controller.
class VoiceNoteCard extends StatelessWidget {
  const VoiceNoteCard({
    super.key,
    required this.playing,
    required this.duration,
    required this.onToggle,
    this.barCount = 26,
  });

  final bool playing;
  final String duration;
  final VoidCallback onToggle;
  final int barCount;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassCard(
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Voice note'.toUpperCase(), style: AppTextStyles.micro),
          const SizedBox(height: 10),
          Row(
            children: [
              _PlayButton(playing: playing, onTap: onToggle),
              const SizedBox(width: 10),
              Expanded(
                child: _Waveform(playing: playing, barCount: barCount),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            duration,
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.playing, required this.onTap});

  final bool playing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ScaleTapAnimation(
      onTap: onTap,
      pressedScale: 0.85,
      child: Container(
        width: 38,
        height: 38,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppGradients.primaryButton,
          boxShadow: AppShadows.accentGlowSm,
        ),
        child: Icon(
          playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
          size: 18,
          color: AppColors.onAccent,
        ),
      ),
    );
  }
}

class _Waveform extends StatelessWidget {
  const _Waveform({required this.playing, required this.barCount});

  final bool playing;
  final int barCount;

  /// Resting height factor (0–1) for bar [i] — a fixed organic pattern.
  double _base(int i) => 0.22 + (math.sin(i * 0.8).abs()) * 0.65;

  @override
  Widget build(BuildContext context) {
    const height = 30.0;

    Widget bars(double phase) {
      return Row(
        children: [
          for (var i = 0; i < barCount; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1.25),
                child: _bar(i, phase, height),
              ),
            ),
        ],
      );
    }

    if (!playing) {
      return SizedBox(height: height, child: bars(0));
    }
    return SizedBox(
      height: height,
      child: AmbientBuilder(
        duration: const Duration(milliseconds: 1000),
        builder: (_, t, __) => bars(t),
      ),
    );
  }

  Widget _bar(int i, double phase, double maxHeight) {
    var factor = _base(i);
    if (playing) {
      // Animate around the base height while playing.
      factor *= 0.55 + 0.7 * (0.5 + 0.5 * math.sin(phase * math.pi * 2 + i * 0.7));
      factor = factor.clamp(0.12, 1.0);
    }
    return Container(
      height: maxHeight * factor,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
        color: playing
            ? AppColors.cyan
            : AppColors.textLink.withValues(alpha: 0.65),
      ),
    );
  }
}
