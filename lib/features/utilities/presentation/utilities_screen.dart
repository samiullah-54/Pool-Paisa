import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/treasury_provider.dart';

class UtilitiesScreen extends ConsumerStatefulWidget {
  const UtilitiesScreen({super.key});

  @override
  ConsumerState<UtilitiesScreen> createState() => _UtilitiesScreenState();
}

class _UtilitiesScreenState extends ConsumerState<UtilitiesScreen> {
  final _vehicleAvgController = TextEditingController();
  final _priceController = TextEditingController();
  final _monthlyKmController = TextEditingController();
  double _calculatedCost = 0;

  void _calculatePetrol() {
    final avg = double.tryParse(_vehicleAvgController.text) ?? 1;
    final price = double.tryParse(_priceController.text) ?? 0;
    final km = double.tryParse(_monthlyKmController.text) ?? 0;

    setState(() {
      if (avg > 0 && km >= 0 && price >= 0) {
        _calculatedCost = (km / avg) * price;
      } else {
        _calculatedCost = 0;
      }
    });
  }

  @override
  void dispose() {
    _vehicleAvgController.dispose();
    _priceController.dispose();
    _monthlyKmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final treasury = ref.watch(treasuryProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Group Kameties
    final Map<String, List<dynamic>> groupedKameties = {};
    for (var k in treasury.kameti) {
      if (groupedKameties.containsKey(k.kametiName)) {
        groupedKameties[k.kametiName]!.add(k);
      } else {
        groupedKameties[k.kametiName] = [k];
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: colorScheme.primaryContainer,
              child: const SizedBox(),
            ),
            const SizedBox(width: 12),
            const Text('Utility Tools', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        children: [
          // Total Monthly Outflow
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLowest,
              border: Border(left: BorderSide(color: colorScheme.primaryContainer, width: 4)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total Monthly Utility Outflow', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  'PKR ${treasury.totalExpense.toStringAsFixed(0)}',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: colorScheme.primary),
                ),
                Text('Based on all logged expenses this month', style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Kameti Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Kameti Ledgers', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('Manage multiple kameti pools', style: TextStyle(color: colorScheme.onSurfaceVariant)),
                ],
              ),
              ElevatedButton(
                onPressed: () => _showAddKametiModal(context, ref),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primaryContainer,
                  foregroundColor: colorScheme.onPrimaryContainer,
                ),
                child: const Text('+ Add'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Empty Kameti State
          if (groupedKameties.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: const Text('No Kameti tracking found.'),
            ),

          // Render Kameties
          for (var entry in groupedKameties.entries)
            Container(
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    color: colorScheme.primary,
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            entry.key,
                            style: TextStyle(color: colorScheme.onPrimary, fontSize: 18, fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFd0e1fb),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text('Active', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF54647a))),
                            ),
                            const SizedBox(width: 12),
                            const Text('🗑️', style: TextStyle(fontSize: 20)),
                          ],
                        )
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: colorScheme.surfaceContainerHighest.withOpacity(0.5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Monthly Installment', style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant)),
                        Row(
                          children: [
                            Text(
                              'PKR ${entry.value.first.amount.toStringAsFixed(0)}',
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 8),
                            const Text('✏️', style: TextStyle(fontSize: 18)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        Expanded(child: Text('Month', style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurfaceVariant))),
                        Expanded(child: Text('Amount', style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurfaceVariant))),
                        Expanded(child: Text('Status', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurfaceVariant))),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  for (var k in entry.value)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      color: k.status == 'Pending' ? colorScheme.surfaceContainerHighest.withOpacity(0.3) : null,
                      child: Row(
                        children: [
                          Expanded(child: Text(k.monthYear, style: TextStyle(fontWeight: k.status == 'Pending' ? FontWeight.bold : FontWeight.normal))),
                          Expanded(child: Text('PKR ${k.amount.toStringAsFixed(0)}', style: TextStyle(fontWeight: k.status == 'Pending' ? FontWeight.bold : FontWeight.normal))),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: GestureDetector(
                                onTap: () {
                                  if (k.status == 'Pending') {
                                    ref.read(treasuryProvider.notifier).markKametiPaid(k.id!, k.kametiName, k.amount, 'Digital');
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: k.status == 'Paid' ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                                    border: Border.all(color: k.status == 'Paid' ? Colors.green.withOpacity(0.3) : Colors.orange.withOpacity(0.3)),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    k.status == 'Paid' ? 'Paid' : 'Mark Paid',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: k.status == 'Paid' ? Colors.green[800] : Colors.orange[800],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

          // Petrol Calculator
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('⛽ Petrol Budgeter', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: colorScheme.surfaceContainerHighest.withOpacity(0.5), borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Estimated Cost:'),
                      Text(
                        'PKR ${_calculatedCost.round().toString()}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _buildInputField('Vehicle Average (Km/L)', _vehicleAvgController, 'Km/L', false),
                const SizedBox(height: 16),
                _buildInputField('Price per Liter', _priceController, 'PKR', true),
                const SizedBox(height: 16),
                _buildInputField('Monthly Kilometers', _monthlyKmController, 'Km', false),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _calculatePetrol,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Calculate Budget', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller, String affix, bool isPrefix) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              if (isPrefix) Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(affix)),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                ),
              ),
              if (!isPrefix) Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(affix)),
            ],
          ),
        ),
      ],
    );
  }

  void _showAddKametiModal(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    final durationController = TextEditingController(text: '10');
    final startMonthController = TextEditingController();
    
    // Default to current month, e.g. "Jun 2026"
    final now = DateTime.now();
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    startMonthController.text = '${months[now.month - 1]} ${now.year}';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

        return Padding(
          padding: EdgeInsets.only(left: 24, right: 24, top: 24, bottom: bottomPadding + 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('New Kameti Ledger', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                  ],
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Kameti Name',
                    hintText: 'e.g. Office Pool',
                    filled: true,
                    fillColor: colorScheme.surfaceContainerHighest.withOpacity(0.3),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Monthly Installment (PKR)',
                    hintText: 'e.g. 5000',
                    filled: true,
                    fillColor: colorScheme.surfaceContainerHighest.withOpacity(0.3),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: durationController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Duration (Months)',
                          filled: true,
                          fillColor: colorScheme.surfaceContainerHighest.withOpacity(0.3),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: startMonthController,
                        decoration: InputDecoration(
                          labelText: 'Start Month',
                          hintText: 'e.g. Jun 2026',
                          filled: true,
                          fillColor: colorScheme.surfaceContainerHighest.withOpacity(0.3),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () async {
                    if (nameController.text.isEmpty || amountController.text.isEmpty) return;
                    
                    final amount = double.tryParse(amountController.text);
                    if (amount == null || amount <= 0) return;
                    
                    final duration = int.tryParse(durationController.text) ?? 1;
                    
                    await ref.read(treasuryProvider.notifier).addKametiMonth(
                      nameController.text, 
                      startMonthController.text, 
                      amount, 
                      duration
                    );
                    
                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Create Ledger', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
