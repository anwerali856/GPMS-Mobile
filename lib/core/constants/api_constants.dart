class ApiConstants {
  // Use 127.0.0.1 for physical device testing via adb reverse
  // Use 10.0.2.2 for Android Emulator
  static const String baseUrl = 'http://127.0.0.1:5188/api';
  
  // Endpoints
  static const String studentsEndpoint = '/Students';
  static const String tasksEndpoint = '/Tasks';
  static const String submissionsEndpoint = '/TaskSubmissions';
  static const String supervisorsEndpoint = '/Supervisors';
}
