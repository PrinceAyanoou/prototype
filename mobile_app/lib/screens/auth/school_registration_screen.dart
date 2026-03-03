import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/gradient_button.dart';
import 'access_academy_screen.dart';

class SchoolRegistrationScreen extends StatefulWidget {
  const SchoolRegistrationScreen({super.key});

  @override
  State<SchoolRegistrationScreen> createState() =>
      _SchoolRegistrationScreenState();
}

class _SchoolRegistrationScreenState extends State<SchoolRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _poBoxController = TextEditingController();
  final _cityController = TextEditingController();
  final _founderNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _descriptionController = TextEditingController();

  int _currentStep = 0;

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

  void _nextStep() {
    if (_formKey.currentState!.validate()) {
      if (_currentStep < 1) {
        setState(() => _currentStep++);
      } else {
        _submitRegistration();
      }
    }
  }

  Future<void> _submitRegistration() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    AppHelpers.showLoadingDialog(context);

    final result = await authProvider.registerSchool({
      'name': _nameController.text,
      'poBox': _poBoxController.text,
      'city': _cityController.text,
      'founderName': _founderNameController.text,
      'email': _emailController.text,
      'phone': _phoneController.text,
      'description': _descriptionController.text,
    });

    if (mounted) {
      AppHelpers.hideLoadingDialog(context);

      if (result != null) {
        // Afficher le code et rediriger
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('Inscription réussie !'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Votre code d\'identification unique :'),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    result['schoolCode'],
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Notez bien ce code, il vous sera demandé pour vous connecter.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AccessAcademyScreen(
                        schoolId: result['school']['id'],
                        isFirstTime: true,
                      ),
                    ),
                  );
                },
                child: const Text('Continuer'),
              ),
            ],
          ),
        );
      } else {
        AppHelpers.showSnackBar(
          context,
          authProvider.error ?? 'Une erreur est survenue',
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inscrire mon école'), elevation: 0),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Progress indicator
            LinearProgressIndicator(
              value: (_currentStep + 1) / 2,
              backgroundColor: Colors.grey[200],
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppTheme.primaryColor,
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: _currentStep == 0 ? _buildStep1() : _buildStep2(),
              ),
            ),

            // Navigation buttons
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  if (_currentStep > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => _currentStep--),
                        child: const Text('Précédent'),
                      ),
                    ),
                  if (_currentStep > 0) const SizedBox(width: 16),
                  Expanded(
                    child: GradientButton(
                      onPressed: _nextStep,
                      child: Text(_currentStep == 1 ? 'Terminer' : 'Suivant'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Informations de l\'école',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 24),

        CustomTextField(
          controller: _nameController,
          label: 'Nom de l\'école',
          icon: Icons.school,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Veuillez entrer le nom de l\'école';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        CustomTextField(
          controller: _cityController,
          label: 'Ville',
          icon: Icons.location_city,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Veuillez entrer la ville';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        CustomTextField(
          controller: _poBoxController,
          label: 'Boîte postale',
          icon: Icons.mail_outline,
        ),

        const SizedBox(height: 16),

        CustomTextField(
          controller: _founderNameController,
          label: 'Nom du fondateur',
          icon: Icons.person,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Veuillez entrer le nom du fondateur';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Informations de contact',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 24),

        CustomTextField(
          controller: _emailController,
          label: 'Email de l\'école',
          icon: Icons.email,
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Veuillez entrer l\'email';
            }
            if (!AppHelpers.isValidEmail(value)) {
              return 'Email invalide';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        CustomTextField(
          controller: _phoneController,
          label: 'Numéro de téléphone',
          icon: Icons.phone,
          keyboardType: TextInputType.phone,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Veuillez entrer le numéro';
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        CustomTextField(
          controller: _descriptionController,
          label: 'Description de l\'école (optionnel)',
          icon: Icons.description,
          maxLines: 4,
        ),
      ],
    );
  }
}
