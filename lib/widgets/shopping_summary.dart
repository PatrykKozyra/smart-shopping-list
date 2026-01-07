import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/shopping_provider.dart';
import '../l10n/app_localizations.dart';

class ShoppingSummary extends StatelessWidget {
  const ShoppingSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ShoppingProvider>(
      builder: (context, shoppingProvider, child) {
        final totalItems = shoppingProvider.items.length;
        final checkedItems = shoppingProvider.completedItems.length;
        final uncheckedItems = shoppingProvider.activeItems.length;

        final theme = Theme.of(context);
        
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              bottom: BorderSide(
                color: theme.colorScheme.outline.withOpacity(0.1),
                width: 1,
              ),
            ),
          ),
          child: Row(
            children: [
              // Total items
              Expanded(
                child: _SummaryCard(
                  label: AppLocalizations.of(context)!.totalProducts,
                  value: totalItems.toString(),
                  icon: Icons.shopping_bag_outlined,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              
              // Checked items (in cart)
              Expanded(
                child: _SummaryCard(
                  label: AppLocalizations.of(context)!.productsInCart,
                  value: checkedItems.toString(),
                  icon: Icons.check_circle_outline,
                  color: const Color(0xFF4CAF50),
                ),
              ),
              const SizedBox(width: 12),
              
              // Unchecked items (remaining)
              Expanded(
                child: _SummaryCard(
                  label: AppLocalizations.of(context)!.remainingToBuy,
                  value: uncheckedItems.toString(),
                  icon: Icons.shopping_cart_outlined,
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.15),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 4),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface.withOpacity(0.65),
                height: 1.2,
                letterSpacing: 0.1,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
