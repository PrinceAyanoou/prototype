import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class GradeProvider with ChangeNotifier {
  List<dynamic> _grades = [];
  bool _isLoading = false;
  String? _error;

  List<dynamic> get grades => _grades;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Charger les notes d'un étudiant
  Future<void> loadStudentGrades(String studentId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.get(
        '${ApiConstants.grades}/student/$studentId',
      );
      _grades = response as List<dynamic>;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Charger les notes d'une salle
  Future<void> loadClassroomGrades(
    String classroomId, {
    String? subjectId,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      String url = '${ApiConstants.grades}/classroom/$classroomId';
      if (subjectId != null) {
        url += '?subjectId=$subjectId';
      }
      final response = await ApiService.get(url);
      _grades = response as List<dynamic>;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }
}
