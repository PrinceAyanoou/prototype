import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/api_service.dart';

class GradeEntryScreen extends StatefulWidget {
  const GradeEntryScreen({super.key});

  @override
  State<GradeEntryScreen> createState() => _GradeEntryScreenState();
}

class _GradeEntryScreenState extends State<GradeEntryScreen> {
  // Step 1: Select classroom
  List<dynamic> _classrooms = [];
  String? _selectedClassroomId;
  bool _isLoadingClassrooms = true;

  // Step 2: Classroom details
  Map<String, dynamic>? _classroomDetails;
  bool _isLoadingDetails = false;

  // Step 3: Select subject and evaluation method
  String? _selectedSubjectId;
  String? _selectedEvaluationId;

  // Step 4: Grade entry
  final Map<String, TextEditingController> _gradeControllers = {};
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadMyClassrooms();
  }

  @override
  void dispose() {
    for (var controller in _gradeControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadMyClassrooms() async {
    setState(() => _isLoadingClassrooms = true);

    try {
      final response = await ApiService.get('/classrooms/my-classrooms');
      final rawItems = (response['data'] ?? response) as List<dynamic>;
      final Map<String, dynamic> uniqueClassrooms = {};
      for (final item in rawItems) {
        if (item is Map<String, dynamic> && item['id'] != null && item['class'] != null) {
          uniqueClassrooms[item['id'] as String] = item;
          continue;
        }

        final classroom = item['classroom'];
        if (classroom is Map<String, dynamic> && classroom['id'] != null) {
          uniqueClassrooms[classroom['id'] as String] = classroom;
        }
      }

      setState(() {
        _classrooms = uniqueClassrooms.values.toList();
        _isLoadingClassrooms = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingClassrooms = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadClassroomDetails(String classroomId) async {
    setState(() {
      _isLoadingDetails = true;
      _classroomDetails = null;
      _selectedSubjectId = null;
      _selectedEvaluationId = null;
      _gradeControllers.clear();
    });

    try {
      final response = await ApiService.get('/classrooms/$classroomId');
      setState(() {
        _classroomDetails = response;
        _isLoadingDetails = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingDetails = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _submitGrades() async {
    if (_selectedSubjectId == null || _selectedEvaluationId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Veuillez sélectionner une matière et une méthode d\'évaluation'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final students = (_classroomDetails?['students'] as List<dynamic>?) ?? [];
    final grades = <Map<String, dynamic>>[];

    for (var student in students) {
      final studentId = student['id'];
      final controller = _gradeControllers[studentId];
      if (controller != null && controller.text.isNotEmpty) {
        final score = double.tryParse(controller.text);
        if (score != null && score >= 0 && score <= 100) {
          grades.add({
            'studentId': studentId,
            'score': score,
          });
        }
      }
    }

    if (grades.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez saisir au moins une note valide (0-100)'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await ApiService.post('/grades', {
        'evaluationId': _selectedEvaluationId,
        'subjectId': _selectedSubjectId,
        'grades': grades,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('${grades.length} note(s) enregistrée(s) avec succès'),
            backgroundColor: Colors.green,
          ),
        );

        // Clear controllers
        for (var controller in _gradeControllers.values) {
          controller.clear();
        }

        setState(() => _isSubmitting = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saisir des notes'),
        elevation: 0,
      ),
      body: _isLoadingClassrooms
          ? const Center(child: CircularProgressIndicator())
          : _classrooms.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.school_outlined,
                          size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'Aucune salle assignée',
                        style: TextStyle(color: Colors.grey[600], fontSize: 16),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Step 1: Select classroom
                      _buildSectionTitle('1. Sélectionner une salle'),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedClassroomId,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.meeting_room),
                          hintText: 'Choisir une salle',
                        ),
                        items: _classrooms
                            .map<DropdownMenuItem<String>>((classroom) {
                          final classInfo = classroom['class'] ?? {};
                          return DropdownMenuItem<String>(
                            value: classroom['id'] as String,
                            child: Text(
                              '${classInfo['name'] ?? 'Classe'} - ${classroom['option'] ?? classroom['variante'] ?? ''}',
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedClassroomId = value);
                            _loadClassroomDetails(value);
                          }
                        },
                      ),

                      if (_isLoadingDetails) ...[
                        const SizedBox(height: 24),
                        const Center(child: CircularProgressIndicator()),
                      ],

                      if (_classroomDetails != null) ...[
                        const SizedBox(height: 32),

                        // Step 2: Select subject
                        _buildSectionTitle('2. Sélectionner une matière'),
                        const SizedBox(height: 12),
                        _buildSubjectSelector(),

                        const SizedBox(height: 32),

                        // Step 3: Select evaluation method
                        _buildSectionTitle(
                            '3. Sélectionner une méthode d\'évaluation'),
                        const SizedBox(height: 12),
                        _buildEvaluationMethodSelector(),

                        if (_selectedSubjectId != null &&
                            _selectedEvaluationId != null) ...[
                          const SizedBox(height: 32),

                          // Step 4: Grade entry
                          _buildSectionTitle('4. Saisir les notes'),
                          const SizedBox(height: 12),
                          _buildStudentGradeList(),

                          const SizedBox(height: 24),

                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: _isSubmitting ? null : _submitGrades,
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.all(16),
                              ),
                              child: _isSubmitting
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      'Enregistrer les notes',
                                      style: TextStyle(fontSize: 16),
                                    ),
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildSubjectSelector() {
    final classroomSubjects =
        (_classroomDetails?['classroomSubjects'] as List<dynamic>?) ?? [];

    if (classroomSubjects.isEmpty) {
      return const Text('Aucune matière disponible');
    }

    return DropdownButtonFormField<String>(
      initialValue: _selectedSubjectId,
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.book),
        hintText: 'Choisir une matière',
      ),
      items: classroomSubjects.map<DropdownMenuItem<String>>((cs) {
        final subject = cs['subject'] ?? {};
        return DropdownMenuItem<String>(
          value: subject['id'] as String,
          child: Text(subject['name'] ?? 'Sans nom'),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedSubjectId = value;
          _gradeControllers.clear();
        });
      },
    );
  }

  Widget _buildEvaluationMethodSelector() {
    final evaluationMethods = ((_classroomDetails?['class']
                as Map<String, dynamic>?)?['evaluationMethods']
            as List<dynamic>?) ??
        [];

    if (evaluationMethods.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.warning_amber, color: Colors.orange[700]),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Aucune méthode d\'évaluation. Créez-en depuis les détails de la classe.',
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return DropdownButtonFormField<String>(
      initialValue: _selectedEvaluationId,
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.assessment),
        hintText: 'Choisir une méthode',
      ),
      items: evaluationMethods.map<DropdownMenuItem<String>>((method) {
        return DropdownMenuItem<String>(
          value: method['id'] as String,
          child: Text(method['name'] ?? 'Sans nom'),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedEvaluationId = value;
          _gradeControllers.clear();
        });
      },
    );
  }

  Widget _buildStudentGradeList() {
    final students = (_classroomDetails?['students'] as List<dynamic>?) ?? [];

    if (students.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('Aucun élève inscrit dans cette salle'),
        ),
      );
    }

    return Column(
      children: students.map<Widget>((student) {
        final studentId = student['id'];
        if (!_gradeControllers.containsKey(studentId)) {
          _gradeControllers[studentId] = TextEditingController();
        }

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.blue.withValues(alpha: 0.2),
                  child: Text(
                    '${student['firstName']?[0] ?? ''}${student['lastName']?[0] ?? ''}',
                    style: const TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${student['firstName']} ${student['lastName']}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      if (student['npi'] != null)
                        Text(
                          'NPI: ${student['npi']}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: TextFormField(
                    controller: _gradeControllers[studentId],
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Note',
                      suffixText: '/100',
                      isDense: true,
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d{0,2}')),
                    ],
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
