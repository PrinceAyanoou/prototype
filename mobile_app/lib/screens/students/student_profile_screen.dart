import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class StudentProfileScreen extends StatefulWidget {
  final String studentId;

  const StudentProfileScreen({
    super.key,
    required this.studentId,
  });

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  late Future<Map<String, dynamic>> _studentFuture;

  @override
  void initState() {
    super.initState();
    _loadStudent();
  }

  void _loadStudent() {
    _studentFuture = ApiService.get('/students/${widget.studentId}');
  }

  void _refresh() {
    setState(_loadStudent);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil de l\'élève'),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Rafraîchir',
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _studentFuture,
        builder: (context, snapshot) {
          final stateKey = ValueKey('${snapshot.connectionState}-${snapshot.hasError}-${snapshot.data == null ? 0 : 1}');
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Builder(
              key: stateKey,
              builder: (context) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Erreur: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refresh,
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          final student = snapshot.data;
          if (student == null) {
            return const Center(child: Text('Aucune donnée'));
          }

          final classroom = student['classroom'] ?? {};
          final classInfo = classroom['class'] ?? {};
          final parent = student['parent'] ?? {};

          return SingleChildScrollView(
            child: Column(
              children: [
                // Header with student info
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade600, Colors.blue.shade400],
                    ),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.white.withValues(alpha: 0.3),
                        child: Text(
                          '${student['firstName']?[0] ?? ''}${student['lastName']?[0] ?? ''}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${student['firstName']} ${student['lastName']}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (student['npi'] != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'NPI: ${student['npi']}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Student information
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSection(
                        'Informations personnelles',
                        [
                          _buildInfoTile(
                            Icons.person,
                            'Genre',
                            student['gender'] == 'MALE' ? 'Masculin' : 'Féminin',
                          ),
                          if (student['dateOfBirth'] != null)
                            _buildInfoTile(
                              Icons.cake,
                              'Date de naissance',
                              _formatDate(student['dateOfBirth']),
                            ),
                          if (student['placeOfBirth'] != null)
                            _buildInfoTile(
                              Icons.location_on,
                              'Lieu de naissance',
                              student['placeOfBirth'],
                            ),
                          if (student['residence'] != null)
                            _buildInfoTile(
                              Icons.home,
                              'Résidence',
                              student['residence'],
                            ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _buildSection(
                        'Scolarité',
                        [
                          _buildInfoTile(
                            Icons.class_,
                            'Classe',
                            classInfo['name'] ?? 'N/A',
                          ),
                          _buildInfoTile(
                            Icons.meeting_room,
                            'Salle',
                            '${classroom['option'] ?? classroom['variante'] ?? 'N/A'}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _buildSection(
                        'Parent/Tuteur',
                        [
                          _buildInfoTile(
                            Icons.person,
                            'Nom',
                            '${parent['firstName'] ?? ''} ${parent['lastName'] ?? ''}'.trim(),
                          ),
                          if (parent['email'] != null)
                            _buildInfoTile(
                              Icons.email,
                              'Email',
                              parent['email'],
                            ),
                          if (parent['phone'] != null)
                            _buildInfoTile(
                              Icons.phone,
                              'Téléphone',
                              parent['phone'],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(children: children),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(
        label,
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 16,
          color: Colors.black87,
        ),
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }
}
