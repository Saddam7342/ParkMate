import 'package:flutter/material.dart';

import 'package:parkmate/app/core/theme/app_theme.dart';
import 'package:parkmate/app/widgets/widgets.dart';

/// The history search field (`.search`): a glass capsule with a search
/// glyph and a borderless input. Owns its own [TextEditingController]
/// and reports changes via [onChanged] (one-way into the controller).
class HistorySearchBar extends StatefulWidget {
  const HistorySearchBar({
    super.key,
    required this.onChanged,
    this.hint = 'Search places, slots, notes…',
  });

  final ValueChanged<String> onChanged;
  final String hint;

  @override
  State<HistorySearchBar> createState() => _HistorySearchBarState();
}

class _HistorySearchBarState extends State<HistorySearchBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focus.hasFocus;
    return GlassContainer(
      blur: AppGlass.blurLight,
      borderRadius: BorderRadius.circular(22),
      strokeColor: focused ? AppColors.accentStroke : AppColors.stroke,
      shadows: const [],
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 14),
      child: Row(
        children: [
          const Icon(Icons.search, size: 18, color: AppColors.textTertiary),
          const SizedBox(width: 11),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              onChanged: widget.onChanged,
              cursorColor: AppColors.accent,
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w500),
              // The glass capsule is the field's frame. Override the
              // global InputDecorationTheme's filled/outline borders
              // (which `collapsed` leaves intact) so no inner box shows.
              decoration: InputDecoration(
                isCollapsed: true,
                filled: false,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: widget.hint,
                hintStyle: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.textTertiary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
