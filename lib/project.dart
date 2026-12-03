class Project {
  Project({
    required this.name,
    required this.clientName,
    required this.description,
    required this.quotedPrice,
    required this.estimatedHours,
    required this.estimatedExpenses,
    required this.deadline,
    this.targetHourlyRate,
  });

  final String name;
  final String clientName;
  final String description;
  final double quotedPrice;
  final double estimatedHours;
  final double estimatedExpenses;
  final DateTime deadline;
  final double? targetHourlyRate;

  double actualHours = 0;
  final List<ProjectExpense> expenses = [];

  double get actualExpenses {
    return expenses.fold<double>(
      0,
      (total, expense) => total + expense.amount,
    );
  }
}

class ProjectExpense {
  const ProjectExpense({
    required this.description,
    required this.amount,
  });

  final String description;
  final double amount;
}

String formatMoney(double amount) {
  final sign = amount < 0 ? '-' : '';
  return '$sign\$${amount.abs().toStringAsFixed(2)}';
}