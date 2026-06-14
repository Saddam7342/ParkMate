import 'package:flutter/material.dart';

import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

/// The history empty state (`.empty`): a floating location glyph with a
/// contextual title and message. Wraps the shared [EmptyStateWidget].
class EmptyHistoryState extends StatelessWidget {
  const EmptyHistoryState({
    super.key,
    required this.title,
    required this.message,
    this.searching = false,
  });

  final String title;
  final String message;

  /// Whether the empty state is the result of a search (changes glyph).
  final bool searching;

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      // A search miss keeps the glyph; a truly empty history shows the
      // resting Beacon mascot — present, just waiting for a first spot.
      icon: searching ? Icons.search_off_rounded : null,
      illustration:
          searching ? null : const Beacon(mood: BeaconMood.resting),
      title: title,
      message: message,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xxl,
        AppSpacing.xxl,
        AppSpacing.xxl,
        AppSpacing.xl,
      ),
    );
  }
}
