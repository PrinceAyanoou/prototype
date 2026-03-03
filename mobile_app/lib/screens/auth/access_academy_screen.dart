import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/gradient_button.dart';
import '../dashboards/creator_dashboard.dart';
import '../dashboards/admin_dashboard.dart';
import '../dashboards/professor_dashboard.dart';

class AccessAcademyScreen extends StatefulWidget {
  final String? schoolId;
  final bool isFirstTime;

  const AccessAcademyScreen({
    super.key,
    this.schoolId,
    this.isFirstTime = false,
  });

  @override
  State<AccessAcademyScreen> createState() => _AccessAcademyScreenState();
}

class _AccessAcademyScreenState extends State<AccessAcademyScreen> {
  final _schoolCodeController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();

  String? _selectedRole;
  String? _selectedGender;
  bool _schoolVerified = false;

  @override
  void dispose() {
    _schoolCodeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _passwordConfirmController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  Future<void> _verifySchoolCode() async {
    if (_schoolCodeController.text.isEmpty) {
      AppHelpers.showSnackBar(
        context,
        'Veuillez entrer le code de l\'école',
        isError: true,
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    AppHelpers.showLoadingDialog(context);

    final school = await authProvider.verifySchoolCode(
      _schoolCodeController.text,
    );

    if (mounted) {
      AppHelpers.hideLoadingDialog(context);

      if (school != null) {
        setState(() => _schoolVerified = true);
        AppHelpers.showSnackBar(context, 'École trouvée: ${school.name}');
      } else {
        AppHelpers.showSnackBar(
          context,
          authProvider.error ?? 'Cette école n\'existe pas',
          isError: true,
        );
      }
    }
  }

  Future<void> _login() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      AppHelpers.showSnackBar(
        context,
        'Veuillez remplir tous les champs',
        isError: true,
      );
      return;
    }

    if (!widget.isFirstTime && _selectedRole == null) {
      AppHelpers.showSnackBar(
        context,
        'Veuillez sélectionner votre rôle',
        isError: true,
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    AppHelpers.showLoadingDialog(context);

    bool success = false;

    if (widget.isFirstTime) {
      // Compléter l'inscription du créateur
      if (_passwordController.text != _passwordConfirmController.text) {
        AppHelpers.hideLoadingDialog(context);
        AppHelpers.showSnackBar(
          context,
          'Les mots de passe ne correspondent pas',
          isError: true,
        );
        return;
      }

      success = await authProvider.completeRegistration(widget.schoolId!, {
        'email': _emailController.text,
        'password': _passwordController.text,
        'firstName': _firstNameController.text,
        'lastName': _lastNameController.text,
        'gender': _selectedGender,
      });
    } else {
      // Connexion normale
      success = await authProvider.loginAcademy({
        'schoolCode': _schoolCodeController.text,
        'role': _selectedRole,
        'email': _emailController.text,
        'password': _passwordController.text,
      });
    }

    if (mounted) {
      AppHelpers.hideLoadingDialog(context);

      if (success) {
        // Rediriger vers le dashboard approprié
        final role = authProvider.user!.role;
        Widget dashboard;

        switch (role) {
          case 'CREATOR':
            dashboard = const CreatorDashboard();
            break;
          case 'ADMIN':
            dashboard = const AdminDashboard();
            break;
          case 'PROFESSOR':
            dashboard = const ProfessorDashboard();
            break;
          default:
            return;
        }

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => dashboard),
          (route) => false,
        );
      } else {
        AppHelpers.showSnackBar(
          context,
          authProvider.error ?? 'Erreur de connexion',
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isFirstTime) {
      return _buildFirstTimeSetup();
    }

    if (!_schoolVerified) {
      return _buildSchoolCodeEntry();
    }

    return _buildLoginForm();
  }

  Widget _buildSchoolCodeEntry() {
    return Scaffold(
      appBar: AppBar(title: const Text('Code école')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.qr_code, size: 80, color: AppTheme.primaryColor),
              const SizedBox(height: 32),
              Text(
                'Entrez votre code école',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 32),
              CustomTextField(
                controller: _schoolCodeController,
                label: 'Code d\'identification',
                icon: Icons.key,
                textCapitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: 24),
              GradientButton(
                onPressed: _verifySchoolCode,
                child: const Text('Vérifier'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Scaffold(
      appBar: AppBar(title: const Text('Connexion')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 24),

            Text(
              'Connectez-vous en tant que',
              style: Theme.of(context).textTheme.titleLarge,
            ),

            const SizedBox(height: 24),

            // Sélection du rôle
            ...['CREATOR', 'ADMIN', 'PROFESSOR'].map((role) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () => setState(() => _selectedRole = role),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _selectedRole == role
                            ? AppTheme.primaryColor
                            : Colors.grey[300]!,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      color: _selectedRole == role
                          ? AppTheme.primaryColor.withValues(alpha: 0.1)
                          : null,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          AppHelpers.getRoleIcon(role),
                          color: AppHelpers.getRoleColor(role),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          role == 'CREATOR'
                              ? 'Créateur'
                              : role == 'ADMIN'
                                  ? 'Administrateur'
                                  : 'Professeur',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: 32),

            CustomTextField(
              controller: _emailController,
              label: 'Email',
              icon: Icons.email,
              keyboardType: TextInputType.emailAddress,
            ),

            const SizedBox(height: 16),

            CustomTextField(
              controller: _passwordController,
              label: 'Mot de passe',
              icon: Icons.lock,
              obscureText: true,
            ),

            const SizedBox(height: 24),

            GradientButton(
              onPressed: _login,
              child: const Text('Se connecter'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFirstTimeSetup() {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuration initiale')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Créez votre compte créateur',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            CustomTextField(
              controller: _firstNameController,
              label: 'Prénom',
              icon: Icons.person,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _lastNameController,
              label: 'Nom',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedGender,
              decoration: const InputDecoration(
                labelText: 'Sexe',
                prefixIcon: Icon(Icons.wc),
              ),
              items: const [
                DropdownMenuItem(value: 'MALE', child: Text('Masculin')),
                DropdownMenuItem(value: 'FEMALE', child: Text('Féminin')),
              ],
              onChanged: (value) => setState(() => _selectedGender = value),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _emailController,
              label: 'Email',
              icon: Icons.email,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _passwordController,
              label: 'Mot de passe',
              icon: Icons.lock,
              obscureText: true,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _passwordConfirmController,
              label: 'Confirmer le mot de passe',
              icon: Icons.lock_outline,
              obscureText: true,
            ),
            const SizedBox(height: 24),
            GradientButton(
              onPressed: _login,
              child: const Text('Créer mon compte'),
            ),
          ],
        ),
      ),
    );
  }
}
