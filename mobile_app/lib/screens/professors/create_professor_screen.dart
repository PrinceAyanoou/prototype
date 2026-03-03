import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class CreateProfessorScreen extends StatefulWidget {
  const CreateProfessorScreen({super.key});

  @override
  State<CreateProfessorScreen> createState() => _CreateProfessorScreenState();
}

class _CreateProfessorScreenState extends State<CreateProfessorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _npiController = TextEditingController();
  final _phoneController = TextEditingController();
  final _placeOfBirthController = TextEditingController();
  final _residenceController = TextEditingController();
  final _diplomaController = TextEditingController();

  DateTime? _selectedDate;
  String? _selectedGender;
  final List<String> _selectedSubjectIds = [];
  List<dynamic> _subjects = [];
  final _scheduleController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _npiController.dispose();
    _phoneController.dispose();
    _placeOfBirthController.dispose();
    _residenceController.dispose();
    _diplomaController.dispose();
    _scheduleController.dispose();
    super.dispose();
  }

  Future<void> _loadSubjects() async {
    try {
      final response = await ApiService.get('/subjects');
      final data = response['data'];
      setState(() {
        _subjects = data is List ? data : [];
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
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _createProfessor() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedGender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner le sexe')),
      );
      return;
    }

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Veuillez sélectionner la date de naissance')),
      );
      return;
    }

    if (_selectedSubjectIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner au moins une matière'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final data = {
        'firstName': _firstNameController.text,
        'lastName': _lastNameController.text,
        'email': _emailController.text,
        'gender': _selectedGender,
        'npi': _npiController.text,
        'dateOfBirth': _selectedDate!.toIso8601String(),
        'placeOfBirth': _placeOfBirthController.text,
        'phone': _phoneController.text,
        'residence': _residenceController.text,
        'diploma': _diplomaController.text,
        'schedule': _scheduleController.text,
        'subjectIds': _selectedSubjectIds,
      };

      await ApiService.post('/users/professor', data);

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Professeur inscrit avec succès. Mot de passe par défaut: 0000'),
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
        title: const Text('Inscrire un professeur'),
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
                'Informations personnelles',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _firstNameController,
                decoration: const InputDecoration(
                  labelText: 'Prénom *',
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
                controller: _lastNameController,
                decoration: const InputDecoration(
                  labelText: 'Nom *',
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
                initialValue: _selectedGender,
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
                  setState(() => _selectedGender = value);
                },
                validator: (value) {
                  if (value == null) return 'Champ requis';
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
                    _selectedDate == null
                        ? 'Sélectionner une date'
                        : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _placeOfBirthController,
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
                controller: _npiController,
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
              const SizedBox(height: 24),
              Text(
                'Contact',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email *',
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
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Téléphone *',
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
                controller: _residenceController,
                decoration: const InputDecoration(
                  labelText: 'Lieu de résidence *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.home),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Champ requis';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Informations professionnelles',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _diplomaController,
                decoration: const InputDecoration(
                  labelText: 'Diplôme *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.school),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Champ requis';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _scheduleController,
                decoration: const InputDecoration(
                  labelText: 'Emploi du temps (ex: Lun-Mer 8h-12h, Jeu-Ven 14h-17h)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.schedule),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              Text(
                'Matières enseignées *',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              if (_subjects.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  alignment: Alignment.center,
                  child: const CircularProgressIndicator(),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _subjects.map((subject) {
                      final isSelected =
                          _selectedSubjectIds.contains(subject['id']);
                      return FilterChip(
                        label: Text(subject['name'] ?? 'Sans nom'),
                        selected: isSelected,
                        backgroundColor: Colors.grey.shade100,
                        selectedColor: Colors.purple.shade100,
                        side: isSelected
                            ? BorderSide(
                                color: Colors.purple.shade400,
                                width: 2,
                              )
                            : BorderSide(color: Colors.grey.shade300),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedSubjectIds.add(subject['id']);
                            } else {
                              _selectedSubjectIds.remove(subject['id']);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
              if (_selectedSubjectIds.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Veuillez sélectionner au moins une matière',
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _createProfessor,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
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
                      : const Text('Inscrire le professeur'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
