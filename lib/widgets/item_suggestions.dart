import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ItemSuggestions extends StatelessWidget {
  final List<String> suggestions;
  final Function(String) onSuggestionTap;
  final String? query;

  const ItemSuggestions({
    super.key,
    required this.suggestions,
    required this.onSuggestionTap,
    this.query,
  });

  @override
  Widget build(BuildContext context) {
    if (suggestions.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);

    return Container(
      constraints: const BoxConstraints(maxHeight: 200),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 4),
        itemCount: suggestions.length,
        separatorBuilder: (context, index) => Divider(
          height: 1,
          thickness: 1,
          color: theme.colorScheme.outline.withOpacity(0.1),
        ),
        itemBuilder: (context, index) {
          final suggestion = suggestions[index];
          final isHighlighted = query != null && 
              suggestion.toLowerCase().startsWith(query!.toLowerCase());

          return ListTile(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            leading: Icon(
              Icons.history,
              size: 20,
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
            title: Text(
              suggestion,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: isHighlighted ? FontWeight.w600 : FontWeight.normal,
                color: isHighlighted
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface,
              ),
            ),
            onTap: () {
              HapticFeedback.selectionClick();
              onSuggestionTap(suggestion);
            },
          );
        },
      ),
    );
  }
}
