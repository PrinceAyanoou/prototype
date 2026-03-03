import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class AbsencesListScreen extends StatefulWidget {
  const AbsencesListScreen({super.key});

  @override
  State<AbsencesListScreen> createState() => _AbsencesListScreenState();
}

class _AbsencesListScreenState extends State<AbsencesListScreen> {
  late Future<List<dynamic>> _absencesFuture;

  @override
  void initState() {
    super.initState();
    _absencesFuture =
        ApiService.get('/absences').then((response) => response['data'] ?? []);
  }

  void _refresh() {
    setState(() {
      _absencesFuture = ApiService.get('/absences')
          .then((response) => response['data'] ?? []);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Absences'),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Rafraîchir',
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _absencesFuture,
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

                final absences = snapshot.data ?? [];

                if (absences.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle,
                            size: 64, color: Colors.green[300]),
                        const SizedBox(height: 16),
                        Text(
                          'Aucune absence',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: absences.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final absence = absences[index];
                    final date = DateTime.tryParse(absence['date'] ?? '')
                            ?.toLocal()
                            .toString()
                            .split(' ')[0] ??
                        'N/A';

                    return TweenAnimationBuilder<double>(
                      duration: Duration(
                          milliseconds: 220 + (index * 30).clamp(0, 220)),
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
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor:
                                        Colors.blue.withValues(alpha: 0.12),
                                    child: const Icon(Icons.person,
                                        color: Colors.blue),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${absence['student']?['firstName']} ${absence['student']?['lastName']}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          absence['classroom']?['name'] ?? '',
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Icon(Icons.calendar_today,
                                      size: 16, color: Colors.grey[600]),
                                  const SizedBox(width: 8),
                                  Text(date),
                                ],
                              ),
                              if (absence['reason'] != null &&
                                  absence['reason'].isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(Icons.note,
                                        size: 16, color: Colors.grey[600]),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(absence['reason'])),
                                  ],
                                ),
                              ],
                            ],
                          ),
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
