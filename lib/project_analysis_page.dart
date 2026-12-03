import 'package:flutter/material.dart';

import 'project.dart';

class ProjectAnalysisPage extends StatefulWidget {
  const ProjectAnalysisPage({
    super.key,
    required this.project,
  });

  final Project project;

  @override
  State<ProjectAnalysisPage> createState() => _ProjectAnalysisPageState();
}

class _ProjectAnalysisPageState extends State<ProjectAnalysisPage> {
  Project get project => widget.project;

  Future<void> _addEntry({required bool isExpense}) async {
    final formKey = GlobalKey<FormState>();
    var description = '';
    var amountText = '';

    final amount = await showDialog<double>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(isExpense ? 'Add Expense' : 'Log Hours'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isExpense) ...[
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Expense description',
                        hintText: 'e.g. Hosting',
                      ),
                      onChanged: (value) => description = value.trim(),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter a description.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: isExpense ? 'Amount (\$)' : 'Hours worked',
                    ),
                    onChanged: (value) => amountText = value.trim(),
                    validator: (value) {
                      final amount = double.tryParse(value?.trim() ?? '');
                      if (amount == null || !amount.isFinite || amount <= 0) {
                        return 'Enter a number greater than zero.';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.of(dialogContext).pop(double.parse(amountText));
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (!mounted || amount == null) return;

    setState(() {
      if (isExpense) {
        project.expenses.add(
          ProjectExpense(description: description, amount: amount),
        );
      } else {
        project.actualHours += amount;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final estimatedProfit = project.quotedPrice - project.estimatedExpenses;
    final estimatedHourlyEarnings = estimatedProfit / project.estimatedHours;
    final actualExpenses = project.actualExpenses;
    final profitAtQuote = project.quotedPrice - actualExpenses;
    final profitMargin = project.quotedPrice > 0
        ? profitAtQuote / project.quotedPrice * 100
        : null;
    final hourlyEarnings = project.actualHours > 0
        ? profitAtQuote / project.actualHours
        : null;
    final deadline = MaterialLocalizations.of(context).formatMediumDate(
      project.deadline,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Project Analysis')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(project.name, style: textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(project.clientName, style: textTheme.titleMedium),
                const SizedBox(height: 8),
                Text('Deadline: $deadline'),
                if (project.description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(project.description),
                ],
                const SizedBox(height: 24),
                Text('Estimated Performance', style: textTheme.titleLarge),
                const SizedBox(height: 8),
                Card(
                  margin: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        title: const Text('Quoted price'),
                        trailing: Text(formatMoney(project.quotedPrice)),
                      ),
                      ListTile(
                        title: const Text('Estimated expenses'),
                        trailing: Text(formatMoney(project.estimatedExpenses)),
                      ),
                      ListTile(
                        title: const Text('Estimated hours'),
                        trailing: Text('${project.estimatedHours} h'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        title: const Text('Estimated net profit'),
                        trailing: Text(formatMoney(estimatedProfit)),
                      ),
                      ListTile(
                        title: const Text('Estimated hourly earnings'),
                        trailing: Text(
                          '${formatMoney(estimatedHourlyEarnings)}/h',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text('Profitability', style: textTheme.titleLarge),
                const SizedBox(height: 8),
                Card(
                  margin: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        title: const Text('Net profit at quoted price'),
                        subtitle: Text(
                          'Estimated: ${formatMoney(estimatedProfit)}',
                        ),
                        trailing: Text(formatMoney(profitAtQuote)),
                      ),
                      ListTile(
                        title: const Text('Profit margin'),
                        trailing: Text(
                          profitMargin == null
                              ? '—'
                              : '${profitMargin.toStringAsFixed(1)}%',
                        ),
                      ),
                      ListTile(
                        title: const Text('Hourly earnings'),
                        subtitle: Text(
                          'Estimated: ${formatMoney(estimatedHourlyEarnings)}/h',
                        ),
                        trailing: Text(
                          hourlyEarnings == null
                              ? 'Log hours'
                              : '${formatMoney(hourlyEarnings)}/h',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text('Actual Time and Expenses', style: textTheme.titleLarge),
                const SizedBox(height: 8),
                Card(
                  margin: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        title: const Text('Hours worked'),
                        trailing: Text(
                          '${project.actualHours.toStringAsFixed(2)} h',
                        ),
                      ),
                      ListTile(
                        title: const Text('Total expenses'),
                        trailing: Text(formatMoney(actualExpenses)),
                      ),
                      if (project.expenses.isNotEmpty)
                        const Divider(height: 1),
                      for (final expense in project.expenses)
                        ListTile(
                          title: Text(expense.description),
                          trailing: Text(formatMoney(expense.amount)),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _addEntry(isExpense: false),
                      icon: const Icon(Icons.schedule),
                      label: const Text('Log Hours'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _addEntry(isExpense: true),
                      icon: const Icon(Icons.receipt_long),
                      label: const Text('Add Expense'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}