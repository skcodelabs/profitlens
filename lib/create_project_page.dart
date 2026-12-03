import 'package:flutter/material.dart';

import 'project.dart';

class CreateProjectPage extends StatefulWidget {
  const CreateProjectPage({super.key});

  @override
  State<CreateProjectPage> createState() => _CreateProjectPageState();
}

class _CreateProjectPageState extends State<CreateProjectPage> {
  DateTime? _deadline;
  String _projectName = '';
  String _clientName = '';
  String _description = '';
  double? _quotedPrice;
  double? _estimatedHours;
  double? _estimatedExpenses;
  double? _targetHourlyRate;

  double? _parseAmount(String input) {
    final amount = double.tryParse(input.trim());

    if (amount == null || !amount.isFinite || amount < 0) {
      return null;
    }

    return amount;
  }

  double? get _minimumAcceptablePrice {
    final hours = _estimatedHours;
    final expenses = _estimatedExpenses;
    final rate = _targetHourlyRate;

    if (hours == null ||
        hours <= 0 ||
        expenses == null ||
        rate == null ||
        rate <= 0) {
      return null;
    }

    final price = hours * rate + expenses;
    return price.isFinite ? price : null;
  }

  Future<void> _pickDeadline() async {
    final today = DateUtils.dateOnly(DateTime.now());

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _deadline ?? today,
      firstDate: DateTime(today.year - 5),
      lastDate: DateTime(today.year + 10, 12, 31),
    );

    if (!mounted || selectedDate == null) return;

    setState(() {
      _deadline = selectedDate;
    });
  }

  void _saveProject() {
    final quotedPrice = _quotedPrice;
    final estimatedHours = _estimatedHours;
    final estimatedExpenses = _estimatedExpenses;
    final deadline = _deadline;

    if (_projectName.isEmpty ||
        _clientName.isEmpty ||
        quotedPrice == null ||
        estimatedHours == null ||
        estimatedHours <= 0 ||
        estimatedExpenses == null ||
        deadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter the project and client names, quote, hours greater than '
            'zero, expenses, and deadline.',
          ),
        ),
      );
      return;
    }

    final project = Project(
      name: _projectName,
      clientName: _clientName,
      description: _description,
      quotedPrice: quotedPrice,
      estimatedHours: estimatedHours,
      estimatedExpenses: estimatedExpenses,
      deadline: deadline,
      targetHourlyRate: _targetHourlyRate,
    );

    Navigator.of(context).pop(project);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final minimumPrice = _minimumAcceptablePrice;
    final deadline = _deadline;
    final deadlineLabel = deadline == null
        ? 'Select deadline'
        : 'Deadline: ${MaterialLocalizations.of(context).formatMediumDate(deadline)}';

    return Scaffold(
      appBar: AppBar(title: const Text('Create Project')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('Project Details', style: textTheme.titleLarge),
                const SizedBox(height: 16),
                TextField(
                  onChanged: (value) => _projectName = value.trim(),
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Project name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (value) => _clientName = value.trim(),
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Client name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (value) => _description = value.trim(),
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Description (optional)',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                Text('Quote and Estimates', style: textTheme.titleLarge),
                const SizedBox(height: 16),
                TextField(
                  onChanged: (value) => _quotedPrice = _parseAmount(value),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Quoted price',
                    prefixText: '\$ ',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (value) {
                    setState(() => _estimatedHours = _parseAmount(value));
                  },
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Estimated working hours',
                    suffixText: 'hours',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (value) {
                    setState(() => _estimatedExpenses = _parseAmount(value));
                  },
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Estimated expenses',
                    prefixText: '\$ ',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _pickDeadline,
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(deadlineLabel),
                ),
                const SizedBox(height: 16),
                TextField(
                  onChanged: (value) {
                    setState(() => _targetHourlyRate = _parseAmount(value));
                  },
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Target hourly rate (optional)',
                    prefixText: '\$ ',
                    suffixText: '/ hour',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Minimum Acceptable Price',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        if (minimumPrice == null)
                          Text(
                            'Enter estimated hours, expenses, and a target '
                            'hourly rate to calculate a minimum quote.',
                            style: textTheme.bodyMedium,
                          )
                        else
                          Text(
                            formatMoney(minimumPrice),
                            style: textTheme.headlineSmall,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _saveProject,
                  icon: const Icon(Icons.check),
                  label: const Text('Save Project'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}