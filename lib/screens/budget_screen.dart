import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/common_widgets.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _ctrls;

  static const _fields = <_Field>[
    _Field('transport', 'Transport', Icons.directions_bus, AppColors.ocean),
    _Field('stay', 'Stay', Icons.hotel, AppColors.purple),
    _Field('food', 'Food', Icons.restaurant, AppColors.orange),
    _Field('other', 'Other', Icons.shopping_bag, AppColors.green),
  ];

  @override
  void initState() {
    super.initState();
    final saved = appState.budget;
    _ctrls = {
      for (final f in _fields)
        f.key: TextEditingController(text: (saved[f.key] ?? 0).toString()),
    };
  }

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  int _value(String key) => int.tryParse(_ctrls[key]!.text.trim()) ?? 0;

  int get _total => _fields.fold<int>(0, (sum, f) => sum + _value(f.key));

  Map<String, int> get _values => {for (final f in _fields) f.key: _value(f.key)};

  void _calculate() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    appState.saveBudget(_values);
    setState(() {});
    showSnack(context, 'Budget saved. Total: ${formatRupees(_total)}');
  }

  void _reset() {
    setState(() {
      for (final c in _ctrls.values) {
        c.text = '0';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = _total;
    return Scaffold(
      appBar: AppBar(title: const Text('Travel Budget')),
      body: ResponsiveBody(
        maxWidth: 600,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final f in _fields)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller: _ctrls[f.key],
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(8),
                    ],
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: f.label,
                      prefixIcon: Icon(f.icon, color: f.color),
                      prefixText: '₹ ',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Enter an amount (0 if none)';
                      }
                      if (int.tryParse(v.trim()) == null) {
                        return 'Numbers only';
                      }
                      return null;
                    },
                  ),
                ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.oceanGradient,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text('Total Estimate',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                    ),
                    Text(formatRupees(total),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (total > 0)
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Where your money goes',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 10),
                        for (final f in _fields)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    '${f.label}  •  ${(_value(f.key) * 100 / total).round()}%',
                                    style: const TextStyle(fontSize: 12)),
                                const SizedBox(height: 4),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: _value(f.key) / total,
                                    minHeight: 8,
                                    color: f.color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                    backgroundColor: AppColors.purple,
                    minimumSize: const Size.fromHeight(52)),
                onPressed: _calculate,
                icon: const Icon(Icons.calculate),
                label: const Text('Calculate & Save'),
              ),
              const SizedBox(height: 8),
              TextButton(onPressed: _reset, child: const Text('Reset all to 0')),
            ],
          ),
        ),
      ),
    );
  }
}

class _Field {
  final String key;
  final String label;
  final IconData icon;
  final Color color;
  const _Field(this.key, this.label, this.icon, this.color);
}
