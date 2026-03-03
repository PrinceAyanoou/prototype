import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';
import '../models/user_model.dart';
import '../models/school_model.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  School? _school;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  School? get school => _school;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  // Inscription d'une école
  Future<Map<String, dynamic>?> registerSchool(
    Map<String, dynamic> data,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.post(ApiConstants.registerSchool, data);
      _isLoading = false;
      notifyListeners();
      return response;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Compléter l'inscription
  Future<bool> completeRegistration(
    String schoolId,
    Map<String, dynamic> data,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.post(
        '${ApiConstants.completeRegistration}/$schoolId',
        data,
      );

      _user = User.fromJson(response['user']);
      _school = School.fromJson(response['school']);
      await ApiService.saveToken(response['token']);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Vérifier le code école
  Future<School?> verifySchoolCode(String schoolCode) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.get(
        '${ApiConstants.verifySchool}/$schoolCode',
      );
      _isLoading = false;
      notifyListeners();
      return School.fromJson(response['school']);
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Connexion académie
  Future<bool> loginAcademy(Map<String, dynamic> credentials) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.post(
        ApiConstants.loginAcademy,
        credentials,
      );

      _user = User.fromJson(response['user']);
      _school = School.fromJson(response['school']);
      await ApiService.saveToken(response['token']);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Connexion parent
  Future<bool> loginParent(Map<String, dynamic> credentials) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.post(
        ApiConstants.loginParent,
        credentials,
      );

      _user = User.fromJson(response['parent']);
      _school = School.fromJson(response['school']);
      await ApiService.saveToken(response['token']);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Déconnexion
  Future<void> logout() async {
    _user = null;
    _school = null;
    await ApiService.deleteToken();
    notifyListeners();
  }

  // Charger le profil
  Future<void> loadProfile() async {
    try {
      await ApiService.initToken();
      final response = await ApiService.get(ApiConstants.profile);
      _user = User.fromJson(response);
      _school = School.fromJson(response['school']);
      notifyListeners();
    } catch (e) {
      // Token invalide ou expiré
      await logout();
    }
  }
}
