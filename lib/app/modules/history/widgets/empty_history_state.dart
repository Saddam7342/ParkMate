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
      icon: searching ? Icons.search_off_rounded : Icons.wrong_location_outlined,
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
