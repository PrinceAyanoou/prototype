import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class StudentGradesScreen extends StatefulWidget {
  final String studentId;
  final String studentName;

  const StudentGradesScreen({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  @override
  State<StudentGradesScreen> createState() => _StudentGradesScreenState();
}

class _StudentGradesScreenState extends State<StudentGradesScreen> {
  late Future<List<dynamic>> _gradesFuture;
  String? _selectedSubject;

  @override
  void initState() {
    super.initState();
    _loadGrades();
  }

  void _loadGrades() {
    _gradesFuture = ApiService.get('/grades/student/${widget.studentId}')
        .then((response) => response['data'] ?? response);
  }

  void _refresh() {
    setState(_loadGrades);
  }

  Map<String, List<dynamic>> _groupGradesBySubject(List<dynamic> grades) {
    final Map<String, List<dynamic>> grouped = {};
    for (var grade in grades) {
      final subjectName = grade['subject']?['name'] ?? 'Autre';
      if (!grouped.containsKey(subjectName)) {
        grouped[subjectName] = [];
      }
      grouped[subjectName]!.add(grade);
    }
    return grouped;
  }

  double _calculateAverage(List<dynamic> grades) {
    if (grades.isEmpty) return 0.0;
    final sum = grades.fold<double>(
      0.0,
      (sum, grade) => sum + (grade['score'] ?? 0.0),
    );
    return sum / grades.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Notes de ${widget.studentName}'),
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
        future: _gradesFuture,
        builder: (context, snapshot) {
          final stateKey = ValueKey('${snapshot.connectionState}-${snapshot.hasError}-${snapshot.data?.length ?? 0}');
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

          final grades = snapshot.data ?? [];

          if (grades.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.grade_outlined, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Aucune note disponible',
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                  ),
                ],
              ),
            );
          }

          final groupedGrades = _groupGradesBySubject(grades);
          final subjects = groupedGrades.keys.toList()..sort();

          return Column(
            children: [
              // Subject filter
              if (subjects.length > 1)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.05),
                    border: Border(
                      bottom: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Text(
                        'Matière: ',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              FilterChip(
                                label: const Text('Toutes'),
                                selected: _selectedSubject == null,
                                onSelected: (selected) {
                                  if (selected) {
                                    setState(() => _selectedSubject = null);
                                  }
                                },
                              ),
                              const SizedBox(width: 8),
                              ...subjects.map((subject) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: FilterChip(
                                    label: Text(subject),
                                    selected: _selectedSubject == subject,
                                    onSelected: (selected) {
                                      setState(() {
                                        _selectedSubject =
                                            selected ? subject : null;
                                      });
                                    },
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Grades list
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _selectedSubject == null
                      ? subjects.length
                      : 1,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final subject = _selectedSubject ?? subjects[index];
                    final subjectGrades = groupedGrades[subject] ?? [];
                    final average = _calculateAverage(subjectGrades);

                    return TweenAnimationBuilder<double>(
                      duration: Duration(milliseconds: 220 + (index * 40).clamp(0, 220)),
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
                        child: ExpansionTile(
                          title: Text(
                            subject,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${subjectGrades.length} note${subjectGrades.length > 1 ? 's' : ''} • Moyenne: ${average.toStringAsFixed(2)}/100',
                          ),
                          leading: CircleAvatar(
                            backgroundColor: _getColorForAverage(average),
                            child: Text(
                              average.toStringAsFixed(0),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          children: [
                            const Divider(height: 1),
                            ...subjectGrades.map((grade) {
                              final score = grade['score'] ?? 0.0;
                              final evalMethod = grade['evaluationMethod'];
                              final date = DateTime.tryParse(
                                      grade['createdAt'] ?? '')
                                  ?.toLocal();

                              return ListTile(
                                dense: true,
                                title: Text(evalMethod?['name'] ?? 'Évaluation'),
                                subtitle: date != null
                                    ? Text(
                                        '${date.day}/${date.month}/${date.year}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      )
                                    : null,
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getColorForScore(score)
                                        .withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${score.toStringAsFixed(1)}/100',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: _getColorForScore(score),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
              },
            ),
          );
        },
      ),
    );
  }

  Color _getColorForAverage(double average) {
    if (average >= 75) return Colors.green;
    if (average >= 50) return Colors.orange;
    return Colors.red;
  }

  Color _getColorForScore(double score) {
    if (score >= 75) return Colors.green;
    if (score >= 50) return Colors.orange;
    return Colors.red;
  }
}
