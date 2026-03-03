import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/api_service.dart';

class CreateClassroomScreen extends StatefulWidget {
  const CreateClassroomScreen({super.key});

  @override
  State<CreateClassroomScreen> createState() => _CreateClassroomScreenState();
}

class _CreateClassroomScreenState extends State<CreateClassroomScreen> {
  final _formKey = GlobalKey<FormState>();
  final _optionController = TextEditingController();
  final _academicYearController = TextEditingController(text: '2025-2026');
  final _maxStudentsController = TextEditingController();

  bool _isLoading = false;
  String? _selectedClassId;
  String? _selectedMainTeacherId;
  List<dynamic> _classes = [];
  List<dynamic> _professors = [];
  List<dynamic> _subjects = [];
  final List<Map<String, dynamic>> _classroomSubjects = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _optionController.dispose();
    _academicYearController.dispose();
    _maxStudentsController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final classesResponse = await ApiService.get('/classes');
      final professorsResponse = await ApiService.get('/users/professors');
      final subjectsResponse = await ApiService.get('/subjects');

      final classesData = classesResponse['data'];
      final professorsData = professorsResponse['data'];
      final subjectsData = subjectsResponse['data'];

      setState(() {
        _classes = classesData is List ? classesData : [];
        _professors = professorsData is List ? professorsData : [];
        _subjects = subjectsData is List ? subjectsData : [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Erreur de chargement: $e'),
              backgroundColor: Colors.red),
        );
      }
    }
  }

  void _addSubject() {
    showDialog(
      context: context,
      builder: (context) {
        String? selectedSubjectId;
        String? selectedTeacherId;
        final coefficientController = TextEditingController(text: '1');

        return AlertDialog(
          title: const Text('Ajouter une matière'),
          content: StatefulBuilder(
            builder: (context, setDialogState) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: selectedSubjectId,
                      decoration: const InputDecoration(
                        labelText: 'Matière',
                        border: OutlineInputBorder(),
                      ),
                      items: _subjects.map<DropdownMenuItem<String>>((subject) {
                        return DropdownMenuItem<String>(
                          value: subject['id'] as String,
                          child: Text(subject['name'] as String),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() => selectedSubjectId = value);
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: selectedTeacherId,
                      decoration: const InputDecoration(
                        labelText: 'Professeur',
                        border: OutlineInputBorder(),
                      ),
                      items: _professors.map<DropdownMenuItem<String>>((prof) {
                        return DropdownMenuItem<String>(
                          value: prof['id'] as String,
                          child:
                              Text('${prof['firstName']} ${prof['lastName']}'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() => selectedTeacherId = value);
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: coefficientController,
                      decoration: const InputDecoration(
                        labelText: 'Coefficient',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ],
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                if (selectedSubjectId != null && selectedTeacherId != null) {
                  final coefficient = int.tryParse(coefficientController.text);
                  if (coefficient == null || coefficient <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Le coefficient doit être un entier > 0'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                    return;
                  }

                  final alreadyExists = _classroomSubjects.any(
                    (item) => item['subjectId'] == selectedSubjectId,
                  );
                  if (alreadyExists) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Cette matière est déjà ajoutée à la salle'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                    return;
                  }

                  final subject =
                      _subjects.firstWhere((s) => s['id'] == selectedSubjectId);
                  final teacher = _professors
                      .firstWhere((p) => p['id'] == selectedTeacherId);

                  setState(() {
                    _classroomSubjects.add({
                      'subjectId': selectedSubjectId,
                      'teacherId': selectedTeacherId,
                      'coefficient': coefficient,
                      'subjectName': subject['name'],
                      'teacherName':
                          '${teacher['firstName']} ${teacher['lastName']}',
                    });
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Ajouter'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _createClassroom() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedClassId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner une classe')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final data = {
        'classId': _selectedClassId,
        'option': _optionController.text,
        'academicYear': _academicYearController.text,
        'maxStudents': _maxStudentsController.text.isNotEmpty
            ? int.parse(_maxStudentsController.text)
            : null,
        'mainTeacherId': _selectedMainTeacherId,
        'subjects': _classroomSubjects
            .map((s) => {
                  'subjectId': s['subjectId'],
                  'teacherId': s['teacherId'],
                  'coefficient': s['coefficient'],
                })
            .toList(),
      };

      await ApiService.post('/classrooms', data);

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Salle créée avec succès'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Créer une salle'),
        elevation: 0,
      ),
      body: _isLoading && _classes.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _selectedClassId,
                      decoration: const InputDecoration(
                        labelText: 'Classe *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.class_),
                      ),
                      items:
                          _classes.map<DropdownMenuItem<String>>((classItem) {
                        return DropdownMenuItem<String>(
                          value: classItem['id'] as String,
                          child: Text(classItem['name'] as String),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => _selectedClassId = value);
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Veuillez sélectionner une classe';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _optionController,
                      decoration: const InputDecoration(
                        labelText: 'Option / Variante *',
                        hintText: 'Ex: A1, B2, Scientifique...',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.label),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer une option';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _academicYearController,
                      decoration: const InputDecoration(
                        labelText: 'Année académique *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer l\'année académique';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _maxStudentsController,
                      decoration: const InputDecoration(
                        labelText: 'Effectif maximum (optionnel)',
                        hintText: 'Ex: 40',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.people),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedMainTeacherId,
                      decoration: const InputDecoration(
                        labelText: 'Professeur principal (optionnel)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      items: _professors.map<DropdownMenuItem<String>>((prof) {
                        return DropdownMenuItem<String>(
                          value: prof['id'] as String,
                          child:
                              Text('${prof['firstName']} ${prof['lastName']}'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => _selectedMainTeacherId = value);
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Matières et professeurs',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        IconButton(
                          onPressed: _addSubject,
                          icon: const Icon(Icons.add_circle),
                          color: Colors.blue,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_classroomSubjects.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('Aucune matière ajoutée'),
                        ),
                      )
                    else
                      ..._classroomSubjects.map((subject) {
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.book),
                            title: Text(subject['subjectName']),
                            subtitle: Text(
                              'Prof: ${subject['teacherName']} • Coef: ${subject['coefficient']}',
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                setState(() {
                                  _classroomSubjects.remove(subject);
                                });
                              },
                            ),
                          ),
                        );
                      }),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _createClassroom,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white),
                                ),
                              )
                            : const Text('Créer la salle'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
