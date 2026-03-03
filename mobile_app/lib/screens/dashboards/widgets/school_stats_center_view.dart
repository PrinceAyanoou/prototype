import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/school_provider.dart';
import '../../../widgets/stat_card.dart';

class SchoolStatsCenterView extends StatelessWidget {
  const SchoolStatsCenterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SchoolProvider>(
      builder: (context, schoolProvider, _) {
        if (schoolProvider.isLoading && schoolProvider.schoolStats == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (schoolProvider.error != null &&
            schoolProvider.schoolStats == null) {
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 80),
              Icon(Icons.cloud_off, size: 56, color: Colors.grey.shade400),
              const SizedBox(height: 12),
              Text(
                'Impossible de charger les statistiques',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                schoolProvider.error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          );
        }

        final stats = schoolProvider.schoolStats ?? <String, dynamic>{};

        final classCount = stats['classCount'] ?? 0;
        final studentCount = stats['studentCount'] ?? 0;
        final professorCount = stats['professorCount'] ?? 0;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  colors: [
                    Colors.indigo,
                    Colors.indigo.withValues(alpha: 0.75),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.indigo.withValues(alpha: 0.25),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.insights, color: Colors.white, size: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Vue globale école',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$classCount classes • $professorCount professeurs • $studentCount élèves',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.12,
              children: [
                StatCard(
                  title: 'Classes',
                  value: '$classCount',
                  icon: Icons.class_,
                  color: Colors.blue,
                ),
                StatCard(
                  title: 'Salles',
                  value: '${stats['classroomCount'] ?? 0}',
                  icon: Icons.meeting_room,
                  color: Colors.green,
                ),
                StatCard(
                  title: 'Professeurs',
                  value: '$professorCount',
                  icon: Icons.school,
                  color: Colors.deepOrange,
                ),
                StatCard(
                  title: 'Élèves',
                  value: '$studentCount',
                  icon: Icons.people,
                  color: Colors.purple,
                ),
                StatCard(
                  title: 'Parents',
                  value: '${stats['parentCount'] ?? 0}',
                  icon: Icons.family_restroom,
                  color: Colors.teal,
                ),
                StatCard(
                  title: 'Admins',
                  value: '${stats['adminCount'] ?? 0}',
                  icon: Icons.admin_panel_settings,
                  color: Colors.indigo,
                ),
              ].asMap().entries.map((entry) {
                final index = entry.key;
                final card = entry.value;
                return TweenAnimationBuilder<double>(
                  duration: Duration(milliseconds: 210 + (index * 35)),
                  curve: Curves.easeOut,
                  tween: Tween(begin: 0, end: 1),
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, 16 * (1 - value)),
                        child: child,
                      ),
                    );
                  },
                  child: card,
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }
}
