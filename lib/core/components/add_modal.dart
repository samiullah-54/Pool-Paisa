import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/treasury_provider.dart';

class AddTransactionModal extends ConsumerStatefulWidget {
  const AddTransactionModal({super.key});

  @override
  ConsumerState<AddTransactionModal> createState() => _AddTransactionModalState();

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const AddTransactionModal(),
    );
  }
}

class _AddTransactionModalState extends ConsumerState<AddTransactionModal> {
  String _activeTab = 'Expense';
  final _amountController = TextEditingController();
  final _titleController = TextEditingController();
  String _wallet = 'Digital';
  String _category = '';
  final _categoryController = TextEditingController();
  final _dueDateController = TextEditingController();

  final List<String> _predefinedCategories = [
    'Petrol',
    'Groceries',
    'Utilities',
    'Education',
    'Dining'
  ];

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _categoryController.dispose();
    _dueDateController.dispose();
    super.dispose();
  }

  void _handleSave() async {
    if (_amountController.text.isEmpty || _titleController.text.isEmpty) return;
    
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) return;

    final treasury = ref.read(treasuryProvider);
    final notifier = ref.read(treasuryProvider.notifier);

    if (_activeTab == 'Income') {
      await notifier.addIncome(_titleController.text, amount, _wallet);
    } else if (_activeTab == 'Expense') {
      final currentBalance = _wallet == 'Digital' ? treasury.digitalBalance : treasury.cashBalance;
      if (amount > currentBalance) {
        final proceed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Negative Balance Warning'),
            content: Text('This expense exceeds your current $_wallet balance. Do you want to proceed?'),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
              FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Proceed')),
            ],
          ),
        );
        if (proceed != true) return;
      }
      await notifier.addExpense(_titleController.text, amount, _wallet, _category.isEmpty ? 'General' : _category);
    } else if (_activeTab == 'Bill') {
      final dueDate = _dueDateController.text.isEmpty ? DateTime.now().toIso8601String() : _dueDateController.text;
      await notifier.addBill(_titleController.text, amount, dueDate);
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: bottomPadding + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'New Transaction',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: ['Expense', 'Income', 'Bill'].map((tab) {
                  final isActive = _activeTab == tab;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _activeTab = tab),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: isActive ? colorScheme.surface : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: isActive
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  )
                                ]
                              : [],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          tab,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isActive
                                ? colorScheme.primary
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),
            _buildInputField('Amount (PKR)', _amountController,
                keyboardType: TextInputType.number, hint: '0.00'),
            const SizedBox(height: 16),
            _buildInputField(
              'Title / Description',
              _titleController,
              hint: _activeTab == 'Bill' ? 'e.g. K-Electric' : 'e.g. September Salary',
            ),
            const SizedBox(height: 16),
            if (_activeTab != 'Bill') ...[
              Text(
                'Wallet',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: ['Digital', 'Cash'].map((w) {
                  final isActive = _wallet == w;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: w == 'Digital' ? 12 : 0),
                      child: ChoiceChip(
                        label: Center(child: Text(w)),
                        selected: isActive,
                        onSelected: (val) {
                          if (val) setState(() => _wallet = w);
                        },
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],
            if (_activeTab == 'Expense') ...[
              _buildInputField('Category', _categoryController, hint: 'Custom Category', onChanged: (val) {
                setState(() => _category = val);
              }),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _predefinedCategories.map((cat) {
                  final isActive = _category == cat;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: isActive,
                    onSelected: (val) {
                      if (val) {
                        setState(() {
                          _category = cat;
                          _categoryController.text = cat;
                        });
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],
            if (_activeTab == 'Bill') ...[
              _buildInputField('Due Date', _dueDateController, hint: 'YYYY-MM-DD'),
              const SizedBox(height: 16),
            ],
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _handleSave,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Save $_activeTab',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller,
      {TextInputType? keyboardType, String? hint, ValueChanged<String>? onChanged}) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: theme.colorScheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }
}
