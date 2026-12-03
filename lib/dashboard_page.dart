import 'package:flutter/material.dart';

import 'create_project_page.dart';
import 'project.dart';
import 'project_analysis_page.dart';
import 'widgets/summary_card.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final List<Project> _projects = [];

  Future<void> _addProject() async {
    final project = await Navigator.of(context).push<Project>(
      MaterialPageRoute<Project>(
        builder: (_) => const CreateProjectPage(),
      ),
    );

    if (!mounted || project == null) return;

    setState(() {
      _projects.insert(0, project);
    });
  }

  Future<void> _openProject(Project project) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ProjectAnalysisPage(project: project),
      ),
    );

    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final totalQuoted = _projects.fold<double>(
      0,
      (total, project) => total + project.quotedPrice,
    );
    final totalExpenses = _projects.fold<double>(
      0,
      (total, project) => total + project.actualExpenses,
    );
    final netAtQuote = totalQuoted - totalExpenses;

    return Scaffold(
      appBar: AppBar(title: const Text('ProfitLens')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addProject,
        icon: const Icon(Icons.add),
        label: const Text('Add Project'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
              children: [
                Text('Overview', style: textTheme.headlineSmall),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SummaryCard(
                        label: 'Total Quoted',
                        value: formatMoney(totalQuoted),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SummaryCard(
                        label: 'Logged Expenses',
                        value: formatMoney(totalExpenses),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SummaryCard(
                        label: 'Net at Quote',
                        value: formatMoney(netAtQuote),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SummaryCard(
                        label: 'Projects',
                        value: '${_projects.length}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text('Recent Projects', style: textTheme.titleLarge),
                const SizedBox(height: 12),
                if (_projects.isEmpty)
                  const Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: Text('No projects yet')),
                    ),
                  ),
                for (final project in _projects)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      onTap: () => _openProject(project),
                      title: Text(project.name),
                      subtitle: Text(project.clientName),
                      trailing: Text(formatMoney(project.quotedPrice)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}