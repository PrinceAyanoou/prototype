import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/stat_card.dart';

class MySchoolScreen extends StatefulWidget {
  const MySchoolScreen({super.key});

  @override
  State<MySchoolScreen> createState() => _MySchoolScreenState();
}

class _MySchoolScreenState extends State<MySchoolScreen> {
  Map<String, dynamic>? _schoolInfo;
  Map<String, dynamic>? _statistics;
  bool _isLoading = true;
  bool _isEditing = false;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _poBoxController = TextEditingController();
  final _cityController = TextEditingController();
  final _founderNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _poBoxController.dispose();
    _cityController.dispose();
    _founderNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final infoResponse = await ApiService.get('/school/info');
      final statsResponse = await ApiService.get('/school/statistics');

      setState(() {
        _schoolInfo = infoResponse['data'];
        _statistics = statsResponse;
        
        // Populate controllers
        _nameController.text = _schoolInfo?['name'] ?? '';
        _poBoxController.text = _schoolInfo?['poBox'] ?? '';
        _cityController.text = _schoolInfo?['city'] ?? '';
        _founderNameController.text = _schoolInfo?['founderName'] ?? '';
        _emailController.text = _schoolInfo?['email'] ?? '';
        _phoneController.text = _schoolInfo?['phone'] ?? '';
        _descriptionController.text = _schoolInfo?['description'] ?? '';
        
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final data = {
        'name': _nameController.text,
        'poBox': _poBoxController.text,
        'city': _cityController.text,
        'founderName': _founderNameController.text,
        'email': _emailController.text,
        'phone': _phoneController.text,
        'description': _descriptionController.text,
      };

      await ApiService.put('/school/info', data);

      if (mounted) {
        setState(() {
          _isEditing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Informations mises à jour avec succès'),
            backgroundColor: Colors.green,
          ),
        );
        _loadData();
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
        title: const Text('Mon École'),
        elevation: 0,
        actions: [
          if (!_isEditing && !_isLoading)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => setState(() => _isEditing = true),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Statistics Section
                    Text(
                      'Statistiques de l\'école',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_statistics != null)
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.3,
                        children: [
                          StatCard(
                            title: 'Classes',
                            value: '${_statistics!['classCount'] ?? 0}',
                            icon: Icons.class_,
                            color: Colors.blue,
                          ),
                          StatCard(
                            title: 'Salles',
                            value: '${_statistics!['classroomCount'] ?? 0}',
                            icon: Icons.meeting_room,
                            color: Colors.green,
                          ),
                          StatCard(
                            title: 'Professeurs',
                            value: '${_statistics!['professorCount'] ?? 0}',
                            icon: Icons.school,
                            color: Colors.orange,
                          ),
                          StatCard(
                            title: 'Admins',
                            value: '${_statistics!['adminCount'] ?? 0}',
                            icon: Icons.admin_panel_settings,
                            color: Colors.purple,
                          ),
                          StatCard(
                            title: 'Élèves',
                            value: '${_statistics!['studentCount'] ?? 0}',
                            icon: Icons.people,
                            color: Colors.pink,
                          ),
                          StatCard(
                            title: 'Code École',
                            value: _schoolInfo?['schoolCode'] ?? 'N/A',
                            icon: Icons.qr_code,
                            color: Colors.teal,
                          ),
                        ],
                      ),
                    const SizedBox(height: 32),
                    
                    // School Information Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Informations de l\'école',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (_isEditing)
                          Row(
                            children: [
                              TextButton(
                                onPressed: () {
                                  setState(() => _isEditing = false);
                                  // Reset controllers
                                  _nameController.text = _schoolInfo?['name'] ?? '';
                                  _poBoxController.text = _schoolInfo?['poBox'] ?? '';
                                  _cityController.text = _schoolInfo?['city'] ?? '';
                                  _founderNameController.text = _schoolInfo?['founderName'] ?? '';
                                  _emailController.text = _schoolInfo?['email'] ?? '';
                                  _phoneController.text = _schoolInfo?['phone'] ?? '';
                                  _descriptionController.text = _schoolInfo?['description'] ?? '';
                                },
                                child: const Text('Annuler'),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: _saveChanges,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Enregistrer'),
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // School Info Form
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nom de l\'école',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.school),
                      ),
                      enabled: _isEditing,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Champ requis';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _poBoxController,
                      decoration: const InputDecoration(
                        labelText: 'Boîte postale',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.markunread_mailbox),
                      ),
                      enabled: _isEditing,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _cityController,
                      decoration: const InputDecoration(
                        labelText: 'Ville',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.location_city),
                      ),
                      enabled: _isEditing,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Champ requis';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _founderNameController,
                      decoration: const InputDecoration(
                        labelText: 'Nom du fondateur',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      enabled: _isEditing,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        labelText: 'Email de l\'école',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.email),
                      ),
                      enabled: _isEditing,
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
                        labelText: 'Numéro de téléphone',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.phone),
                      ),
                      enabled: _isEditing,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.description),
                      ),
                      enabled: _isEditing,
                      maxLines: 4,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
