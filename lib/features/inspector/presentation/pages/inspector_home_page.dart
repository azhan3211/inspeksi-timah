import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/app_dependencies.dart';
import '../../application/inspector_task.dart';
import '../widgets/task_card.dart';
import 'inspector_profile_page.dart';
import 'inspector_report_history_page.dart';

class InspectorHomePage extends StatefulWidget {
  const InspectorHomePage({super.key});

  @override
  State<InspectorHomePage> createState() => _InspectorHomePageState();
}

class _InspectorHomePageState extends State<InspectorHomePage> {
  int _currentIndex = 0;
  late Future<List<InspectorTask>> _tasksFuture;

  @override
  void initState() {
    super.initState();
    _tasksFuture = _fetchTasks();
  }

  Future<List<InspectorTask>> _fetchTasks() async {
    final response = await AppDependencies.api.listInspectorAssignments(
      filters: {'per_page': 50, 'active': true},
    );
    if (response.data.isEmpty) return const [];
    return response.data.map(InspectorTask.fromAssignment).toList();
  }

  Future<void> _refreshTasks() async {
    setState(() {
      _tasksFuture = _fetchTasks();
    });
    await _tasksFuture;
  }

  Widget _buildHomeContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: FutureBuilder<List<InspectorTask>>(
        future: _tasksFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, color: Colors.redAccent),
                  const SizedBox(height: 12),
                  Text(
                    'Gagal memuat tugas inspeksi',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _refreshTasks,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            );
          }

          final tasks = snapshot.data ?? const [];

          if (tasks.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refreshTasks,
              child: ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(child: Text('Belum ada penugasan aktif.')),
                ],
              ),
            );
          }

          final inspectedCount = tasks.where((task) => task.isInspected).length;

          return RefreshIndicator(
            onRefresh: _refreshTasks,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child:
                              const Icon(Icons.assignment_turned_in, color: AppColors.primaryBlue),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$inspectedCount dari ${tasks.length} ${AppStrings.inspectorTaskProgress}',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                AppStrings.inspectorTaskReminder,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: AppColors.slate),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
                SliverToBoxAdapter(
                  child: Text(
                    AppStrings.inspectorTaskListTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
                SliverList.separated(
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return InspectorTaskCard(
                      task: task,
                      onReportSubmitted: _refreshTasks,
                    );
                  },
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemCount: tasks.length,
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 20)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    switch (_currentIndex) {
      case 2:
        return const InspectorReportHistoryPage();
      case 3:
        return const InspectorProfilePage();
      default:
        return _buildHomeContent(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.inspectorGreeting,
              style: TextStyle(
                color: AppColors.slate,
                fontSize: 14,
              ),
            ),
            Text(
              AppStrings.inspectorRoleTitle,
              style: TextStyle(
                color: AppColors.midnightBlue,
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded),
            color: AppColors.midnightBlue,
          ),
        ],
      ),
      body: _buildBody(context),
      bottomNavigationBar: NavigationBar(
        elevation: 0,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.primaryBlue.withOpacity(0.12),
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map_rounded),
            label: 'Point',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment_rounded),
            label: 'Report',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
