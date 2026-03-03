import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/school_provider.dart';
import '../absences/absences_list_screen.dart';
import '../admins/create_admin_screen.dart';
import '../announcements/announcements_screen.dart';
import '../classes/classes_list_screen.dart';
import '../classrooms/classrooms_list_screen.dart';
import '../payments/payments_screen.dart';
import '../professors/professors_list_screen.dart';
import '../school/my_school_screen.dart';
import '../students/all_students_screen.dart';
import '../students/enroll_student_screen.dart';
import '../welcome_screen.dart';
import 'widgets/role_dashboard_scaffold.dart';
import 'widgets/school_stats_center_view.dart';

class CreatorDashboard extends StatefulWidget {
  const CreatorDashboard({super.key});

  @override
  State<CreatorDashboard> createState() => _CreatorDashboardState();
}

class _CreatorDashboardState extends State<CreatorDashboard> {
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
      title: 'Créateur',
      subtitle: '${auth.user?.fullName ?? ''} • ${auth.school?.name ?? ''}',
      color: Colors.deepPurple,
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
          label: 'Gestion',
          icon: Icons.dashboard_customize_rounded,
          child: _buildManageTab(),
        ),
      ],
      drawerActions: [
        DashboardDrawerAction(
          label: 'Mon école',
          icon: Icons.business,
          onTap: () => _open(const MySchoolScreen()),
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
          label: 'Ajouter un admin',
          icon: Icons.admin_panel_settings,
          onTap: () => _open(const CreateAdminScreen()),
        ),
        DashboardDrawerAction(
          label: 'Élèves',
          icon: Icons.people,
          onTap: () => _open(const AllStudentsScreen()),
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
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Pilotage global', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        _actionCard(
          icon: Icons.business,
          color: Colors.blue,
          title: 'Mon école',
          subtitle: 'Informations administratives et identité',
          onTap: () => _open(const MySchoolScreen()),
        ),
        _actionCard(
          icon: Icons.admin_panel_settings,
          color: Colors.indigo,
          title: 'Administration',
          subtitle: 'Créer des comptes admins et organiser les accès',
          onTap: () => _open(const CreateAdminScreen()),
        ),
        _actionCard(
          icon: Icons.campaign,
          color: Colors.teal,
          title: 'Communiqués',
          subtitle: 'Messages officiels pour tous les rôles',
          onTap: () => _open(const AnnouncementsScreen()),
        ),
      ],
    );
  }

  Widget _buildManageTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _actionCard(
          icon: Icons.class_,
          color: Colors.green,
          title: 'Classes',
          subtitle: 'Niveaux et tranches de scolarité',
          onTap: () => _open(const ClassesListScreen()),
        ),
        _actionCard(
          icon: Icons.meeting_room,
          color: Colors.orange,
          title: 'Salles',
          subtitle: 'Affectations matières / professeurs',
          onTap: () => _open(const ClassroomsListScreen()),
        ),
        _actionCard(
          icon: Icons.school,
          color: Colors.deepPurple,
          title: 'Professeurs',
          subtitle: 'Inscription et matières',
          onTap: () => _open(const ProfessorsListScreen()),
        ),
        _actionCard(
          icon: Icons.person_add,
          color: Colors.pink,
          title: 'Inscrire un élève',
          subtitle: 'Nouveau dossier élève',
          onTap: () => _open(const EnrollStudentScreen()),
        ),
        _actionCard(
          icon: Icons.people,
          color: Colors.cyan,
          title: 'Tous les élèves',
          subtitle: 'Recherche et suivi',
          onTap: () => _open(const AllStudentsScreen()),
        ),
        _actionCard(
          icon: Icons.event_busy,
          color: Colors.red,
          title: 'Absences',
          subtitle: 'Suivi global',
          onTap: () => _open(const AbsencesListScreen()),
        ),
        _actionCard(
          icon: Icons.payment,
          color: Colors.brown,
          title: 'Scolarité',
          subtitle: 'Paiements et impayés',
          onTap: () => _open(const PaymentsScreen()),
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
