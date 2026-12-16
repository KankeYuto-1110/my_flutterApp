import 'package:flutter/material.dart';
import '../data/sample_assignments.dart';
import 'dart:async';
import '../models/assignment.dart';
import 'assignment_detail_screen.dart';

enum AssignmentFilter {
  all('すべて'),
  incomplete('未完了'),
  completed('完了');

  const AssignmentFilter(this.label);
  final String label;
}

class AssignmentListScreen extends StatefulWidget {
  const AssignmentListScreen({super.key});
  @override
  State<AssignmentListScreen> createState() => _AssignmentListScreenState();
}

class _AssignmentListScreenState extends State<AssignmentListScreen>
    with WidgetsBindingObserver {
  late final List<Assignment> _assignments = sampleAssignments(DateTime.now());
  AssignmentFilter _filter = AssignmentFilter.all;
  Timer? _deadlineTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _deadlineTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) setState(() {});
  }

  @override
  void dispose() {
    _deadlineTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _openAssignment(Assignment item) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AssignmentDetailScreen(
          assignment: item,
          onCompletedChanged: (value) =>
              setState(() => item.isCompleted = value),
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final visible = _assignments
        .where(
          (item) => switch (_filter) {
            AssignmentFilter.all => true,
            AssignmentFilter.incomplete => !item.isCompleted,
            AssignmentFilter.completed => item.isCompleted,
          },
        )
        .toList();
    final completed = _assignments.where((item) => item.isCompleted).length;
    return Scaffold(
      appBar: AppBar(title: const Text('課題一覧')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'ひとつずつ、着実に。',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text('提出期限と進み具合を確認しましょう。'),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3EFE8),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'あと ${_assignments.length - completed} 件',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text('全 ${_assignments.length} 件のうち $completed 件完了'),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: _assignments.isEmpty
                            ? 0
                            : completed / _assignments.length,
                        borderRadius: BorderRadius.circular(8),
                        minHeight: 6,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final filter in AssignmentFilter.values)
                      ChoiceChip(
                        label: Text(filter.label),
                        selected: _filter == filter,
                        onSelected: (_) => setState(() => _filter = filter),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  '課題 ${visible.length} 件',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                if (visible.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Text('該当する課題はありません', textAlign: TextAlign.center),
                  ),
                for (final item in visible)
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Color(0xFFE0E6E2)),
                    ),
                    child: InkWell(
                      onTap: () => _openAssignment(item),
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.subject,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const Icon(Icons.chevron_right, size: 20),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text('提出期限：${item.formattedDeadline}'),
                            const SizedBox(height: 8),
                            _StatusBadge(status: item.statusAt(DateTime.now())),
                          ],
                        ),
                      ),
                    ),
                  ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'サンプルデータ · 再読み込みで初期状態に戻ります',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Color(0xFF59665E)),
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

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final AssignmentStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, icon, foreground, background) = switch (status) {
      AssignmentStatus.overdue => (
        '期限切れ',
        Icons.error_outline,
        const Color(0xFFAC302A),
        const Color(0xFFFCEBE9),
      ),
      AssignmentStatus.dueSoon => (
        '期限間近',
        Icons.schedule,
        const Color(0xFF825300),
        const Color(0xFFFFF1CE),
      ),
      AssignmentStatus.completed => (
        '完了',
        Icons.check_circle_outline,
        const Color(0xFF27624C),
        const Color(0xFFE3EFE8),
      ),
      AssignmentStatus.incomplete => (
        '未完了',
        Icons.radio_button_unchecked,
        const Color(0xFF53635C),
        const Color(0xFFEDF1EE),
      ),
    };
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: foreground),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: foreground,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (status == AssignmentStatus.overdue ||
            status == AssignmentStatus.dueSoon)
          const Text(
            '未完了',
            style: TextStyle(fontSize: 12, color: Color(0xFF59665E)),
          ),
      ],
    );
  }
}
