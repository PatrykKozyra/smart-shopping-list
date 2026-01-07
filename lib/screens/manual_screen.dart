import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

class ManualScreen extends StatelessWidget {
  const ManualScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.manual),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome section
            _SectionCard(
              icon: Icons.info_outline,
              title: l10n.manualWelcome,
              children: [
                Text(
                  l10n.manualWelcomeDescription,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Getting Started
            _SectionCard(
              icon: Icons.play_circle_outline,
              title: l10n.manualGettingStarted,
              children: [
                _FeatureItem(
                  icon: Icons.add_circle_outline,
                  title: l10n.manualCreateList,
                  description: l10n.manualCreateListDescription,
                ),
                const SizedBox(height: 12),
                _FeatureItem(
                  icon: Icons.shopping_bag_outlined,
                  title: l10n.manualAddItems,
                  description: l10n.manualAddItemsDescription,
                ),
                const SizedBox(height: 12),
                _FeatureItem(
                  icon: Icons.check_circle_outline,
                  title: l10n.manualCheckItems,
                  description: l10n.manualCheckItemsDescription,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Categories
            _SectionCard(
              icon: Icons.category_outlined,
              title: l10n.manualCategories,
              children: [
                _FeatureItem(
                  icon: Icons.label_outline,
                  title: l10n.manualCategorySelection,
                  description: l10n.manualCategorySelectionDescription,
                ),
                const SizedBox(height: 12),
                _FeatureItem(
                  icon: Icons.settings_outlined,
                  title: l10n.manualManageCategories,
                  description: l10n.manualManageCategoriesDescription,
                ),
                const SizedBox(height: 12),
                _FeatureItem(
                  icon: Icons.drag_handle,
                  title: l10n.manualReorderCategories,
                  description: l10n.manualReorderCategoriesDescription,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Advanced Features
            _SectionCard(
              icon: Icons.star_outline,
              title: l10n.manualAdvancedFeatures,
              children: [
                _FeatureItem(
                  icon: Icons.drag_indicator,
                  title: l10n.manualReorderItems,
                  description: l10n.manualReorderItemsDescription,
                ),
                const SizedBox(height: 12),
                _FeatureItem(
                  icon: Icons.favorite_border,
                  title: l10n.manualFavorites,
                  description: l10n.manualFavoritesDescription,
                ),
                const SizedBox(height: 12),
                _FeatureItem(
                  icon: Icons.mic_outlined,
                  title: l10n.manualVoiceInput,
                  description: l10n.manualVoiceInputDescription,
                ),
                const SizedBox(height: 12),
                _FeatureItem(
                  icon: Icons.schedule_outlined,
                  title: l10n.manualScheduledLists,
                  description: l10n.manualScheduledListsDescription,
                ),
                const SizedBox(height: 12),
                _FeatureItem(
                  icon: Icons.analytics_outlined,
                  title: l10n.manualStatistics,
                  description: l10n.manualStatisticsDescription,
                ),
                const SizedBox(height: 12),
                _FeatureItem(
                  icon: Icons.copy_outlined,
                  title: l10n.manualDuplicateList,
                  description: l10n.manualDuplicateListDescription,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Settings & Customization
            _SectionCard(
              icon: Icons.settings_outlined,
              title: l10n.manualSettings,
              children: [
                _FeatureItem(
                  icon: Icons.dark_mode_outlined,
                  title: l10n.manualDarkMode,
                  description: l10n.manualDarkModeDescription,
                ),
                const SizedBox(height: 12),
                _FeatureItem(
                  icon: Icons.language_outlined,
                  title: l10n.manualLanguage,
                  description: l10n.manualLanguageDescription,
                ),
                const SizedBox(height: 12),
                _FeatureItem(
                  icon: Icons.swap_vert_outlined,
                  title: l10n.manualAutoMove,
                  description: l10n.manualAutoMoveDescription,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Tips & Tricks
            _SectionCard(
              icon: Icons.lightbulb_outline,
              title: l10n.manualTips,
              children: [
                _TipItem(text: l10n.manualTip1),
                _TipItem(text: l10n.manualTip2),
                _TipItem(text: l10n.manualTip3),
                _TipItem(text: l10n.manualTip4),
                _TipItem(text: l10n.manualTip5),
              ],
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<Widget> children;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer.withOpacity(0.3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 20,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TipItem extends StatelessWidget {
  final String text;

  const _TipItem({required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 18,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
