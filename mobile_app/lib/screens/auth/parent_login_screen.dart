import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/gradient_button.dart';
import '../dashboards/parent_dashboard.dart';

class ParentLoginScreen extends StatefulWidget {
  const ParentLoginScreen({super.key});

  @override
  State<ParentLoginScreen> createState() => _ParentLoginScreenState();
}

class _ParentLoginScreenState extends State<ParentLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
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

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    AppHelpers.showLoadingDialog(context);

    final success = await authProvider.loginParent({
      'email': _emailController.text,
      'password': _passwordController.text,
    });

    if (mounted) {
      AppHelpers.hideLoadingDialog(context);

      if (success) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const ParentDashboard()),
          (route) => false,
        );
      } else {
        AppHelpers.showSnackBar(
          context,
          authProvider.error ?? 'Identifiants incorrects',
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Espace Parent')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.secondaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.family_restroom,
                  size: 64,
                  color: AppTheme.secondaryColor,
                ),
              ),

              const SizedBox(height: 32),

              Text(
                'Bienvenue',
                style: Theme.of(context).textTheme.displaySmall,
              ),

              const SizedBox(height: 8),

              Text(
                'Connectez-vous pour suivre la scolarité de vos enfants',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppTheme.textSecondaryColor,
                ),
              ),

              const SizedBox(height: 48),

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
                gradient: AppTheme.secondaryGradient,
                child: const Text('Se connecter'),
              ),

              const SizedBox(height: 16),

              Text(
                'Mot de passe par défaut: 0000',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
