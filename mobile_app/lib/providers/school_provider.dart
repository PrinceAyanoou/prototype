import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

class SchoolProvider with ChangeNotifier {
  Map<String, dynamic>? _schoolStats;
  bool _isLoading = false;
  String? _error;

  Map<String, dynamic>? get schoolStats => _schoolStats;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Charger les statistiques de l'école
  Future<void> loadSchoolStatistics() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _schoolStats = await ApiService.get(ApiConstants.schoolStats);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }
}
