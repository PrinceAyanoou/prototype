import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class StudentProvider with ChangeNotifier {
  List<dynamic> _students = [];
  List<dynamic> _myChildren = [];
  bool _isLoading = false;
  String? _error;

  List<dynamic> get students => _students;
  List<dynamic> get myChildren => _myChildren;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Charger mes enfants (pour parents)
  Future<void> loadMyChildren() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.get(ApiConstants.myChildren);
      _myChildren = response as List<dynamic>;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Rechercher un étudiant
  Future<void> searchStudent(String query) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.get(
        '${ApiConstants.searchStudent}?q=$query',
      );
      _students = response as List<dynamic>;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }
}
