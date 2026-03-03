import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class EnrollStudentScreen extends StatefulWidget {
  const EnrollStudentScreen({super.key});

  @override
  State<EnrollStudentScreen> createState() => _EnrollStudentScreenState();
}

class _EnrollStudentScreenState extends State<EnrollStudentScreen> {
  final _formKey = GlobalKey<FormState>();

  // Student info
  final _studentFirstNameController = TextEditingController();
  final _studentLastNameController = TextEditingController();
  final _studentNpiController = TextEditingController();
  final _studentPlaceOfBirthController = TextEditingController();
  final _studentResidenceController = TextEditingController();

  // Parent info
  final _parentFirstNameController = TextEditingController();
  final _parentLastNameController = TextEditingController();
  final _parentEmailController = TextEditingController();
  final _parentPhoneController = TextEditingController();
  final _parentProfessionController = TextEditingController();

  DateTime? _studentDateOfBirth;
  String? _studentGender;
  String? _selectedClassroomId;
  List<dynamic> _classrooms = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadClassrooms();
  }

  @override
  void dispose() {
    _studentFirstNameController.dispose();
    _studentLastNameController.dispose();
    _studentNpiController.dispose();
    _studentPlaceOfBirthController.dispose();
    _studentResidenceController.dispose();
    _parentFirstNameController.dispose();
    _parentLastNameController.dispose();
    _parentEmailController.dispose();
    _parentPhoneController.dispose();
    _parentProfessionController.dispose();
    super.dispose();
  }

  Future<void> _loadClassrooms() async {
    try {
      final response = await ApiService.get('/classrooms');
      setState(() {
        _classrooms = response['data'] ?? [];
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur de chargement: $e')),
        );
      }
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2010),
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _studentDateOfBirth = picked);
    }
  }

  Future<void> _enrollStudent() async {
    if (!_formKey.currentState!.validate()) return;

    if (_studentGender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Veuillez sélectionner le sexe de l\'élève')),
      );
      return;
    }

    if (_studentDateOfBirth == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Veuillez sélectionner la date de naissance')),
      );
      return;
    }

    if (_selectedClassroomId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner une classe')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final data = {
        'firstName': _studentFirstNameController.text,
        'lastName': _studentLastNameController.text,
        'gender': _studentGender,
        'npi': _studentNpiController.text,
        'dateOfBirth': _studentDateOfBirth!.toIso8601String(),
        'placeOfBirth': _studentPlaceOfBirthController.text,
        'residence': _studentResidenceController.text,
        'classroomId': _selectedClassroomId,
        'parentFirstName': _parentFirstNameController.text,
        'parentLastName': _parentLastNameController.text,
        'parentEmail': _parentEmailController.text,
        'parentPhone': _parentPhoneController.text,
        'parentProfession': _parentProfessionController.text,
      };

      await ApiService.post('/students/enroll', data);

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Élève inscrit avec succès. Mot de passe parent par défaut: 0000'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 4),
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
        title: const Text('Inscrire un élève'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Informations de l\'élève',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _studentFirstNameController,
                decoration: const InputDecoration(
                  labelText: 'Prénom de l\'élève *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Champ requis';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _studentLastNameController,
                decoration: const InputDecoration(
                  labelText: 'Nom de l\'élève *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Champ requis';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _studentGender,
                decoration: const InputDecoration(
                  labelText: 'Sexe *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.wc),
                ),
                items: const [
                  DropdownMenuItem(value: 'MALE', child: Text('Masculin')),
                  DropdownMenuItem(value: 'FEMALE', child: Text('Féminin')),
                ],
                onChanged: (value) {
                  setState(() => _studentGender = value);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _studentNpiController,
                decoration: const InputDecoration(
                  labelText: 'NPI *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.badge),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Champ requis';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date de naissance *',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _studentDateOfBirth == null
                        ? 'Sélectionner une date'
                        : '${_studentDateOfBirth!.day}/${_studentDateOfBirth!.month}/${_studentDateOfBirth!.year}',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _studentPlaceOfBirthController,
                decoration: const InputDecoration(
                  labelText: 'Lieu de naissance *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_city),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Champ requis';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _studentResidenceController,
                decoration: const InputDecoration(
                  labelText: 'Quartier de résidence *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.home),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Champ requis';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedClassroomId,
                decoration: const InputDecoration(
                  labelText: 'Classe *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.class_),
                ),
                items: _classrooms.map<DropdownMenuItem<String>>((classroom) {
                  return DropdownMenuItem<String>(
                    value: classroom['id'] as String,
                    child: Text(classroom['name'] as String),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedClassroomId = value);
                },
              ),
              const SizedBox(height: 32),
              Text(
                'Informations du parent/tuteur',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _parentFirstNameController,
                decoration: const InputDecoration(
                  labelText: 'Prénom du parent *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Champ requis';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _parentLastNameController,
                decoration: const InputDecoration(
                  labelText: 'Nom du parent *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Champ requis';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _parentEmailController,
                decoration: const InputDecoration(
                  labelText: 'Email du parent *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Champ requis';
                  if (!value.contains('@')) return 'Email invalide';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _parentPhoneController,
                decoration: const InputDecoration(
                  labelText: 'Téléphone du parent *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Champ requis';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _parentProfessionController,
                decoration: const InputDecoration(
                  labelText: 'Profession du parent *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.work),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Champ requis';
                  return null;
                },
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _enrollStudent,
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
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text('Inscrire l\'élève'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
