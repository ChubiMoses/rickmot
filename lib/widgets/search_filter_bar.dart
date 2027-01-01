import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';

class SearchFilterBar extends StatelessWidget {
  const SearchFilterBar({
    super.key,
    required this.controller,
    required this.statuses,
    required this.selectedStatus,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onStatusSelected,
  });

  final TextEditingController controller;
  final List<String> statuses;
  final String selectedStatus;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<String> onStatusSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasQuery = controller.text.isNotEmpty;

    return Column(
      crossAxisAlignment: .start,
      children: [
        TextField(
          controller: controller,
          onChanged: onSearchChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: AppConstants.searchHint,
            prefixIcon: Icon(
              Icons.search_rounded,
              color: colorScheme.onSurfaceVariant,
            ),
            suffixIcon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: hasQuery
                  ? IconButton(
                      key: const ValueKey('clear-button'),
                      tooltip: AppConstants.clearSearchTooltip,
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: onClearSearch,
                    )
                  : const SizedBox.shrink(key: ValueKey('no-clear-button')),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 46,
          child: ListView.separated(
            clipBehavior: Clip.none,
            scrollDirection: Axis.horizontal,
            itemCount: statuses.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final status = statuses[index];
              final isSelected = status == selectedStatus;
              return ChoiceChip(
                label: Text(status),
                selected: isSelected,
                onSelected: (_) => onStatusSelected(status),
              );
            },
          ),
        ),
      ],
    );
  }
}
