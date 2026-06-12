import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

import '../controllers/history_controller.dart';
import '../widgets/widgets.dart';

/// Parking History screen — a searchable, filterable timeline of past
/// parking sessions grouped by date.
class HistoryView extends GetView<HistoryController> {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenH,
                  AppSpacing.xs,
                  AppSpacing.screenH,
                  AppSpacing.screenBottom,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    SectionHeader(
                      title: controller.title,
                      subtitle: controller.summary,
                      trailing: FloatingGlassButton.icon(
                        onTap: controller.onSort,
                        child: const Icon(Icons.sort_rounded,
                            size: 18, color: AppColors.textSecondary),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    HistorySearchBar(onChanged: controller.setQuery),
                    const SizedBox(height: AppSpacing.gridGap),
                    Obx(
                      () => FilterChips(
                        filters: HistoryController.filters,
                        selectedKey: controller.activeFilter.value,
                        onSelected: controller.setFilter,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gridGap),
                    Obx(() => _list()),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _list() {
    if (controller.isEmpty) {
      return EmptyHistoryState(
        title: controller.emptyTitle,
        message: controller.emptyMessage,
        searching: controller.query.value.trim().isNotEmpty,
      );
    }
    return HistoryTimeline(
      groups: controller.groups,
      onSessionTap: controller.onSessionTap,
    );
  }
}
