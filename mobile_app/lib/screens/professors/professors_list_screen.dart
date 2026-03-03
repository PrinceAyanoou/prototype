import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'create_professor_screen.dart';

class ProfessorsListScreen extends StatefulWidget {
  const ProfessorsListScreen({super.key});

  @override
  State<ProfessorsListScreen> createState() => _ProfessorsListScreenState();
}

class _ProfessorsListScreenState extends State<ProfessorsListScreen> {
  late Future<List<dynamic>> _professorsFuture;

  @override
  void initState() {
    super.initState();
    _loadProfessors();
  }

  void _loadProfessors() {
    _professorsFuture = ApiService.get('/users/professors')
        .then((response) => response['data'] ?? []);
  }

  void _refresh() {
    setState(_loadProfessors);
  }

  Future<void> _navigateToCreate() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const CreateProfessorScreen(),
      ),
    );

    if (result == true) {
      setState(() {
        _loadProfessors();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Professeurs'),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Rafraîchir',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToCreate,
        backgroundColor: Colors.purple,
        icon: const Icon(Icons.add),
        label: const Text('Nouveau professeur'),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _professorsFuture,
        builder: (context, snapshot) {
          final stateKey = ValueKey(
              '${snapshot.connectionState}-${snapshot.hasError}-${snapshot.data?.length ?? 0}');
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
                        const Icon(Icons.error_outline,
                            size: 48, color: Colors.red),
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

                final professors = snapshot.data ?? [];

                if (professors.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.school, size: 64, color: Colors.orange[300]),
                        const SizedBox(height: 16),
                        Text(
                          'Aucun professeur',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: professors.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final professor = professors[index];

                    return TweenAnimationBuilder<double>(
                      duration: Duration(
                          milliseconds: 220 + (index * 40).clamp(0, 240)),
                      tween: Tween(begin: 0, end: 1),
                      curve: Curves.easeOut,
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, (1 - value) * 10),
                            child: child,
                          ),
                        );
                      },
                      child: Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          leading: CircleAvatar(
                            backgroundColor:
                                Colors.orange.withValues(alpha: 0.2),
                            child: Text(
                              '${professor['firstName']?[0] ?? ''}${professor['lastName']?[0] ?? ''}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                          ),
                          title: Text(
                            '${professor['firstName']} ${professor['lastName']}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(professor['email'] ?? 'N/A'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {},
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
