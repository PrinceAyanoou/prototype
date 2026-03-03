import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class ClassroomProvider with ChangeNotifier {
  List<dynamic> _classrooms = [];
  List<dynamic> _myClassrooms = [];
  bool _isLoading = false;
  String? _error;

  List<dynamic> get classrooms => _classrooms;
  List<dynamic> get myClassrooms => _myClassrooms;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Charger toutes les salles
  Future<void> loadClassrooms() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.get(ApiConstants.classrooms);
      _classrooms = response as List<dynamic>;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger mes salles (pour professeurs)
  Future<void> loadMyClassrooms() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.get(ApiConstants.myClassrooms);
      _myClassrooms = response as List<dynamic>;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }
}
