import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/classroom_provider.dart';
import '../../providers/school_provider.dart';
import '../absences/absences_list_screen.dart';
import '../announcements/announcements_screen.dart';
import '../grades/grade_entry_screen.dart';
import '../profile/profile_screen.dart';
import '../students/students_list_screen.dart';
import '../welcome_screen.dart';
import 'widgets/role_dashboard_scaffold.dart';
import 'widgets/school_stats_center_view.dart';

class ProfessorDashboard extends StatefulWidget {
  const ProfessorDashboard({super.key});

  @override
  State<ProfessorDashboard> createState() => _ProfessorDashboardState();
}

class _ProfessorDashboardState extends State<ProfessorDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClassroomProvider>().loadMyClassrooms();
      context.read<SchoolProvider>().loadSchoolStatistics();
    });
  }

  Future<void> _refreshData() async {
    final classroomProvider = context.read<ClassroomProvider>();
    final schoolProvider = context.read<SchoolProvider>();
    await classroomProvider.loadMyClassrooms();
    await schoolProvider.loadSchoolStatistics();
  }

  Future<void> _logout() async {
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return RoleDashboardScaffold(
      title: 'Professeur',
      subtitle: auth.user?.fullName ?? '',
      color: Colors.green,
      onRefresh: _refreshData,
      tabs: [
        DashboardTabItem(
          label: 'Accueil',
          icon: Icons.home_rounded,
          child: _buildHomeTab(),
        ),
        const DashboardTabItem(
          label: 'Stats école',
          icon: Icons.bar_chart_rounded,
          child: SchoolStatsCenterView(),
        ),
        DashboardTabItem(
          label: 'Mes salles',
          icon: Icons.class_rounded,
          child: _buildClassroomsTab(),
        ),
      ],
      drawerActions: [
        DashboardDrawerAction(
          label: 'Mon profil',
          icon: Icons.person,
          onTap: () => _open(const ProfileScreen()),
        ),
        DashboardDrawerAction(
          label: 'Saisir des notes',
          icon: Icons.grade,
          onTap: () => _open(const GradeEntryScreen()),
        ),
        DashboardDrawerAction(
          label: 'Signaler une absence',
          icon: Icons.event_busy,
          onTap: () => _open(const AbsencesListScreen()),
        ),
        DashboardDrawerAction(
          label: 'Communiqués',
          icon: Icons.campaign,
          onTap: () => _open(const AnnouncementsScreen()),
        ),
        DashboardDrawerAction(
          label: 'Déconnexion',
          icon: Icons.logout,
          onTap: _logout,
        ),
      ],
    );
  }

  Widget _buildHomeTab() {
    final classroomProvider = context.watch<ClassroomProvider>();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Actions pédagogiques',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        _actionCard(
          icon: Icons.grade,
          color: Colors.orange,
          title: 'Saisir les notes',
          subtitle: 'Entrer les évaluations par salle',
          onTap: () => _open(const GradeEntryScreen()),
        ),
        _actionCard(
          icon: Icons.event_busy,
          color: Colors.red,
          title: 'Absences',
          subtitle: 'Signaler les absences',
          onTap: () => _open(const AbsencesListScreen()),
        ),
        _actionCard(
          icon: Icons.campaign,
          color: Colors.teal,
          title: 'Communiqués',
          subtitle: 'Lire les messages officiels',
          onTap: () => _open(const AnnouncementsScreen()),
        ),
        const SizedBox(height: 8),
        Text(
          '${classroomProvider.myClassrooms.length} salle(s) assignée(s)',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildClassroomsTab() {
    final classroomProvider = context.watch<ClassroomProvider>();

    if (classroomProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (classroomProvider.myClassrooms.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: const [
          SizedBox(height: 80),
          Icon(Icons.info_outline, size: 56, color: Colors.grey),
          SizedBox(height: 12),
          Text('Aucune salle assignée', textAlign: TextAlign.center),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: classroomProvider.myClassrooms.length,
      itemBuilder: (context, index) {
        final item = classroomProvider.myClassrooms[index];
        final classroom = item['classroom'];
        final subject = item['subject'];

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.green.withValues(alpha: 0.12),
              child: const Icon(Icons.class_, color: Colors.green),
            ),
            title: Text(classroom['name'] ?? 'Salle'),
            subtitle: Text(subject['name'] ?? 'Matière'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      StudentsListScreen(classroomId: classroom['id']),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _actionCard({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(icon, color: color),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  void _open(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
}
