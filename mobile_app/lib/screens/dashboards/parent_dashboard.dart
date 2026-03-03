import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/school_provider.dart';
import '../../providers/student_provider.dart';
import '../announcements/announcements_screen.dart';
import '../students/student_absences_screen.dart';
import '../students/student_grades_screen.dart';
import '../students/student_payments_screen.dart';
import '../students/student_profile_screen.dart';
import '../welcome_screen.dart';
import 'widgets/role_dashboard_scaffold.dart';
import 'widgets/school_stats_center_view.dart';

class ParentDashboard extends StatefulWidget {
  const ParentDashboard({super.key});

  @override
  State<ParentDashboard> createState() => _ParentDashboardState();
}

class _ParentDashboardState extends State<ParentDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentProvider>().loadMyChildren();
      context.read<SchoolProvider>().loadSchoolStatistics();
    });
  }

  Future<void> _refreshData() async {
    final studentProvider = context.read<StudentProvider>();
    final schoolProvider = context.read<SchoolProvider>();
    await studentProvider.loadMyChildren();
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
      title: 'Parent',
      subtitle: auth.user?.fullName ?? '',
      color: Colors.deepOrange,
      onRefresh: _refreshData,
      tabs: [
        DashboardTabItem(
          label: 'Mes enfants',
          icon: Icons.family_restroom,
          child: _buildChildrenTab(),
        ),
        const DashboardTabItem(
          label: 'Stats école',
          icon: Icons.bar_chart_rounded,
          child: SchoolStatsCenterView(),
        ),
        DashboardTabItem(
          label: 'Communiqués',
          icon: Icons.campaign,
          child: _buildAnnouncementsTab(),
        ),
      ],
      drawerActions: [
        DashboardDrawerAction(
          label: 'Voir les communiqués',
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

  Widget _buildChildrenTab() {
    final studentProvider = context.watch<StudentProvider>();

    if (studentProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (studentProvider.myChildren.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: const [
          SizedBox(height: 80),
          Icon(Icons.person_off, size: 56, color: Colors.grey),
          SizedBox(height: 12),
          Text('Aucun enfant inscrit', textAlign: TextAlign.center),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          studentProvider.myChildren.length > 1 ? 'Mes enfants' : 'Mon enfant',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        ...studentProvider.myChildren.map(_studentCard),
      ],
    );
  }

  Widget _buildAnnouncementsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Messages de l’école',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                const Text(
                    'Consulter les communiqués et informations officielles.'),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => _open(const AnnouncementsScreen()),
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Ouvrir les communiqués'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _studentCard(dynamic student) {
    final fullName = '${student['firstName']} ${student['lastName']}';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: Colors.deepOrange.withValues(alpha: 0.1),
                child: Text(
                  '${student['firstName'][0]}${student['lastName'][0]}',
                  style: const TextStyle(color: Colors.deepOrange),
                ),
              ),
              title: Text(fullName),
              subtitle:
                  Text(student['classroom']?['name'] ?? 'Classe non définie'),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _childAction(
                  icon: Icons.person,
                  label: 'Profil',
                  onTap: () =>
                      _open(StudentProfileScreen(studentId: student['id'])),
                ),
                _childAction(
                  icon: Icons.grade,
                  label: 'Notes',
                  onTap: () => _open(
                    StudentGradesScreen(
                        studentId: student['id'], studentName: fullName),
                  ),
                ),
                _childAction(
                  icon: Icons.event_busy,
                  label: 'Absences',
                  onTap: () => _open(
                    StudentAbsencesScreen(
                        studentId: student['id'], studentName: fullName),
                  ),
                ),
                _childAction(
                  icon: Icons.payment,
                  label: 'Scolarité',
                  onTap: () => _open(
                    StudentPaymentsScreen(
                        studentId: student['id'], studentName: fullName),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _childAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label),
    );
  }

  void _open(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
}
