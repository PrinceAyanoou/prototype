class ApiConstants {
  // Base URL configurable via --dart-define=API_BASE_URL=...
  // Pour réseau local (hotspot): http://172.23.27.216:3000/api
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://172.23.27.216:3000/api',
  );

  // Auth endpoints
  static const String registerSchool = '/auth/register-school';
  static const String completeRegistration = '/auth/complete-registration';
  static const String loginAcademy = '/auth/login/academy';
  static const String loginParent = '/auth/login/parent';
  static const String verifySchool = '/auth/verify-school';

  // School endpoints
  static const String schoolInfo = '/school/info';
  static const String schoolStats = '/school/statistics';

  // User endpoints
  static const String createAdmin = '/users/admin';
  static const String createProfessor = '/users/professor';
  static const String professors = '/users/professors';
  static const String admins = '/users/admins';
  static const String profile = '/users/profile';

  // Class endpoints
  static const String classes = '/classes';

  // Classroom endpoints
  static const String classrooms = '/classrooms';
  static const String myClassrooms = '/classrooms/my-classrooms';

  // Student endpoints
  static const String enrollStudent = '/students/enroll';
  static const String searchStudent = '/students/search';
  static const String myChildren = '/students/my-children';

  // Grade endpoints
  static const String grades = '/grades';

  // Absence endpoints
  static const String absences = '/absences';

  // Announcement endpoints
  static const String announcements = '/announcements';

  // Payment endpoints
  static const String payments = '/payments';
  static const String unpaidStudents = '/payments/unpaid';

  // Schedule endpoints
  static const String schedules = '/schedules';
  static const String mySchedule = '/schedules/my-schedule';

  // Statistics endpoints
  static const String dashboardStats = '/statistics/dashboard';
}
