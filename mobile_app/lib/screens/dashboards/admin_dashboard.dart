import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/school_provider.dart';
import '../absences/absences_list_screen.dart';
import '../announcements/announcements_screen.dart';
import '../classes/classes_list_screen.dart';
import '../classrooms/classrooms_list_screen.dart';
import '../payments/payments_screen.dart';
import '../profile/profile_screen.dart';
import '../professors/professors_list_screen.dart';
import '../students/all_students_screen.dart';
import '../students/enroll_student_screen.dart';
import '../welcome_screen.dart';
import 'widgets/role_dashboard_scaffold.dart';
import 'widgets/school_stats_center_view.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SchoolProvider>().loadSchoolStatistics();
    });
  }

  Future<void> _refreshStats() {
    return context.read<SchoolProvider>().loadSchoolStatistics();
  }

  Future<void> _logout() async {
    await context.read<AuthProvider>().logout();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return RoleDashboardScaffold(
      title: 'Administrateur',
      subtitle: auth.user?.fullName ?? '',
      color: Colors.blue,
      onRefresh: _refreshStats,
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
          label: 'Communiqués',
          icon: Icons.campaign_rounded,
          child: _buildAnnouncementTab(),
        ),
      ],
      drawerActions: [
        DashboardDrawerAction(
          label: 'Mon profil',
          icon: Icons.person,
          onTap: () => _open(const ProfileScreen()),
        ),
        DashboardDrawerAction(
          label: 'Mes classes',
          icon: Icons.class_,
          onTap: () => _open(const ClassesListScreen()),
        ),
        DashboardDrawerAction(
          label: 'Mes salles',
          icon: Icons.meeting_room,
          onTap: () => _open(const ClassroomsListScreen()),
        ),
        DashboardDrawerAction(
          label: 'Professeurs',
          icon: Icons.school,
          onTap: () => _open(const ProfessorsListScreen()),
        ),
        DashboardDrawerAction(
          label: 'Inscrire un élève',
          icon: Icons.person_add,
          onTap: () => _open(const EnrollStudentScreen()),
        ),
        DashboardDrawerAction(
          label: 'Tous les élèves',
          icon: Icons.people,
          onTap: () => _open(const AllStudentsScreen()),
        ),
        DashboardDrawerAction(
          label: 'Absences',
          icon: Icons.event_busy,
          onTap: () => _open(const AbsencesListScreen()),
        ),
        DashboardDrawerAction(
          label: 'Scolarité',
          icon: Icons.payment,
          onTap: () => _open(const PaymentsScreen()),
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
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Gestion quotidienne',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        _actionCard(
          icon: Icons.class_,
          color: Colors.green,
          title: 'Classes et salles',
          subtitle: 'Gérer les classes et leurs salles',
          onTap: () => _open(const ClassesListScreen()),
        ),
        _actionCard(
          icon: Icons.school,
          color: Colors.deepPurple,
          title: 'Professeurs',
          subtitle: 'Affectations et matières',
          onTap: () => _open(const ProfessorsListScreen()),
        ),
        _actionCard(
          icon: Icons.people_alt,
          color: Colors.indigo,
          title: 'Élèves',
          subtitle: 'Inscription et suivi global',
          onTap: () => _open(const AllStudentsScreen()),
        ),
      ],
    );
  }

  Widget _buildAnnouncementTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Centre des communiqués',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                const Text(
                    'Créer et consulter tous les communiqués de l’école.'),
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
