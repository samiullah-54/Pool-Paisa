import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/treasury_provider.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final treasury = ref.watch(treasuryProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final totalSpent = treasury.totalExpense;
    final survivalSpent = treasury.survivalExpenses;
    final flexibleSpent = treasury.flexibleExpenses;

    final survivalPercent = totalSpent > 0 ? (survivalSpent / totalSpent * 100).round() : 0;
    final flexiblePercent = totalSpent > 0 ? (flexibleSpent / totalSpent * 100).round() : 0;

    final dayOfMonth = DateTime.now().day;
    final estimatedDaily = totalSpent / dayOfMonth;
    final isSpendingFast = estimatedDaily > 2500;

    final alertBg = isSpendingFast ? colorScheme.errorContainer : const Color(0xFFd0e1fb); // secondaryContainer fallback
    final alertFg = isSpendingFast ? colorScheme.onErrorContainer : const Color(0xFF54647a);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: colorScheme.surfaceContainerHighest,
              child: Text('P', style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 12),
            Text(treasury.homeName, style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        children: [
          Text(
            'Financial Health',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Month-end summary for ${_getMonthName(DateTime.now().month)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.secondary,
            ),
          ),
          const SizedBox(height: 24),

          // Alert Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: alertBg,
              borderRadius: BorderRadius.circular(12),
              border: isSpendingFast ? Border.all(color: colorScheme.error) : null,
            ),
            child: Row(
              children: [
                Text(isSpendingFast ? '⚠️' : '✅', style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Spending Alert',
                        style: TextStyle(fontWeight: FontWeight.bold, color: alertFg),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isSpendingFast
                            ? 'You are spending faster than usual. Recommended daily limit: PKR 2,500.'
                            : 'Your spending is on track for this month. Good job!',
                        style: TextStyle(color: alertFg),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Remaining Balance Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'REMAINING BALANCE',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.secondary,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      'PKR ',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: colorScheme.primary.withOpacity(0.7)),
                    ),
                    Text(
                      treasury.totalBalance.toStringAsFixed(0),
                      style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: colorScheme.primary, letterSpacing: -0.8),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total Outflow', style: TextStyle(color: colorScheme.secondary)),
                    Text('PKR ${treasury.totalExpense.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Bills Paid', style: TextStyle(color: colorScheme.secondary)),
                    Text(
                      'PKR ${treasury.bills.where((b) => b.isPaid).fold(0.0, (sum, b) => sum + b.amount).toStringAsFixed(0)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Survival vs Flexible
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SURVIVAL VS. FLEXIBLE',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.secondary,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  height: 32,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: colorScheme.surfaceContainerHighest,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Row(
                    children: [
                      if (survivalPercent > 0)
                        Expanded(flex: survivalPercent, child: Container(color: colorScheme.primaryContainer)),
                      if (flexiblePercent > 0)
                        Expanded(flex: flexiblePercent, child: Container(color: const Color(0xFF005e56))),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(radius: 6, backgroundColor: colorScheme.primaryContainer),
                        const SizedBox(width: 8),
                        Text('$survivalPercent% Survival', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Row(
                      children: [
                        const CircleAvatar(radius: 6, backgroundColor: Color(0xFF005e56)),
                        const SizedBox(width: 8),
                        Text('$flexiblePercent% Flexible', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Survival includes fixed bills & groceries. Flexible includes entertainment & dining.',
                  style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: colorScheme.secondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          
          ElevatedButton(
            onPressed: () async {
              final proceed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Confirm Rollover'),
                  content: const Text('Are you sure you want to rollover? This will clear all transactions from the current month and carry forward your remaining balances as starting income for the new month.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
                    FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Rollover')),
                  ],
                ),
              );
              if (proceed == true) {
                await ref.read(treasuryProvider.notifier).rolloverToNextMonth();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Rolled over to new month successfully!')));
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Rollover to Next Month →', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          const SizedBox(height: 8),
          Text(
            'Save remaining cash to next month\'s budget',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: colorScheme.secondary),
          ),
        ],
      ),
    );
  }

  String _getMonthName(int month) {
    const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    return months[month - 1];
  }
}
