import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _mostBoughtItems = [];
  double _averageListSize = 0.0;
  int _totalLists = 0;
  int _totalItems = 0;
  List<Map<String, dynamic>> _shoppingFrequency = [];

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    setState(() => _isLoading = true);
    
    try {
      final mostBought = await DatabaseService.instance.getMostBoughtItems(limit: 10);
      final avgSize = await DatabaseService.instance.getAverageListSize();
      final totalLists = await DatabaseService.instance.getTotalListsCount();
      final totalItems = await DatabaseService.instance.getTotalItemsCount();
      final frequency = await DatabaseService.instance.getShoppingFrequency();

      setState(() {
        _mostBoughtItems = mostBought;
        _averageListSize = avgSize;
        _totalLists = totalLists;
        _totalItems = totalItems;
        _shoppingFrequency = frequency;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading statistics: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.statisticsInsights),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadStatistics,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Overview Cards
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            title: AppLocalizations.of(context)!.totalLists,
                            value: '$_totalLists',
                            icon: Icons.list_alt,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            title: AppLocalizations.of(context)!.totalItems,
                            value: '$_totalItems',
                            icon: Icons.shopping_cart,
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _StatCard(
                      title: AppLocalizations.of(context)!.averageListSize,
                      value: _averageListSize.toStringAsFixed(1),
                      icon: Icons.analytics,
                      color: theme.colorScheme.tertiary,
                      fullWidth: true,
                    ),
                    const SizedBox(height: 32),

                    // Most Bought Items
                    Text(
                      AppLocalizations.of(context)!.mostBoughtItems,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_mostBoughtItems.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Center(
                          child: Text(
                            AppLocalizations.of(context)!.noItemsYet,
                            style: TextStyle(
                              color: theme.colorScheme.onSurface.withOpacity(0.5),
                            ),
                          ),
                        ),
                      )
                    else
                      ..._mostBoughtItems.asMap().entries.map((entry) {
                        final index = entry.key;
                        final item = entry.value;
                        return _MostBoughtItemCard(
                          rank: index + 1,
                          name: item['name'] as String,
                          count: item['count'] as int,
                          totalQuantity: item['totalQuantity'] as int,
                        );
                      }),
                    const SizedBox(height: 32),

                    // Shopping Frequency
                    Text(
                      '${AppLocalizations.of(context)!.shoppingFrequency} (${AppLocalizations.of(context)!.last30Days})',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_shoppingFrequency.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Center(
                          child: Text(
                            AppLocalizations.of(context)!.noDataYet,
                            style: TextStyle(
                              color: theme.colorScheme.onSurface.withOpacity(0.5),
                            ),
                          ),
                        ),
                      )
                    else
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: _shoppingFrequency.map((data) {
                              final dateStr = data['date'] as String? ?? '';
                              final count = data['count'] as int;
                              DateTime? date;
                              try {
                                // SQLite DATE() returns YYYY-MM-DD format
                                if (dateStr.isNotEmpty) {
                                  date = DateTime.parse(dateStr);
                                }
                              } catch (e) {
                                debugPrint('Error parsing date: $dateStr - $e');
                              }
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      date != null
                                          ? DateFormat('MMM dd, yyyy').format(date)
                                          : dateStr,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primaryContainer,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '$count list${count > 1 ? 's' : ''}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: theme.colorScheme.onPrimaryContainer,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final bool fullWidth;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      child: Container(
        width: fullWidth ? double.infinity : null,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MostBoughtItemCard extends StatelessWidget {
  final int rank;
  final String name;
  final int count;
  final int totalQuantity;

  const _MostBoughtItemCard({
    required this.rank,
    required this.name,
    required this.count,
    required this.totalQuantity,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Text(
              '#$rank',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        ),
        title: Text(
          name,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          '${AppLocalizations.of(context)!.addedTimes} $count ${AppLocalizations.of(context)!.totalQuantity}: $totalQuantity',
          style: theme.textTheme.bodySmall,
        ),
        trailing: Icon(
          Icons.trending_up,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}
