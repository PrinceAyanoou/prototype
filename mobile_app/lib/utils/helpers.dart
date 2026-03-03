import 'package:flutter/material.dart';

class AppHelpers {
  // Afficher un SnackBar
  static void showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // Afficher un dialogue de chargement
  static void showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: CircularProgressIndicator(),
          ),
        ),
      ),
    );
  }

  // Fermer le dialogue de chargement
  static void hideLoadingDialog(BuildContext context) {
    try {
      Navigator.of(context).pop();
    } catch (e) {
      // Dialog not found - ignore
    }
  }

  // Afficher un dialogue de confirmation
  static Future<bool> showConfirmDialog(
    BuildContext context,
    String title,
    String message,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  // Formater une date
  static String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  // Formater un montant
  static String formatAmount(double amount) {
    return '${amount.toStringAsFixed(0)} FCFA';
  }

  // Valider un email
  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  // Obtenir la couleur du rôle
  static Color getRoleColor(String role) {
    switch (role) {
      case 'CREATOR':
        return Colors.purple;
      case 'ADMIN':
        return Colors.blue;
      case 'PROFESSOR':
        return Colors.green;
      case 'PARENT':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  // Obtenir l'icône du rôle
  static IconData getRoleIcon(String role) {
    switch (role) {
      case 'CREATOR':
        return Icons.star;
      case 'ADMIN':
        return Icons.admin_panel_settings;
      case 'PROFESSOR':
        return Icons.school;
      case 'PARENT':
        return Icons.family_restroom;
      default:
        return Icons.person;
    }
  }

  // Obtenir le jour de la semaine
  static String getDayOfWeek(int day) {
    const days = [
      'Lundi',
      'Mardi',
      'Mercredi',
      'Jeudi',
      'Vendredi',
      'Samedi',
      'Dimanche',
    ];
    return days[day - 1];
  }
}
