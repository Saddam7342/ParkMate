import 'package:flutter/material.dart';

import 'package:parkmate/app/core/animation/animations.dart';
import 'package:parkmate/app/core/theme/app_theme.dart';

import '../controllers/history_controller.dart';
import 'date_header.dart';
import 'history_card.dart';

/// The grouped session list (`#histList`): date headers interleaved
/// with [HistoryCard]s, each card staggered in for a premium reveal.
class HistoryTimeline extends StatelessWidget {
  const HistoryTimeline({
    super.key,
    required this.groups,
    this.onSessionTap,
  });

  final List<HistoryGroup> groups;
  final void Function(HistorySession session)? onSessionTap;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    var index = 0;
    for (final group in groups) {
      children.add(DateHeader(group.title));
      for (final session in group.sessions) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm - 1),
            child: SlideUpAnimation(
              delay: Duration(milliseconds: 40 * index),
              offset: 14,
              child: HistoryCard(
                session: session,
                onTap: onSessionTap == null ? null : () => onSessionTap!(session),
              ),
            ),
          ),
        );
        index++;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }
}
