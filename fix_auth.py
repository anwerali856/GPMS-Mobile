import codecs

code = '''import '../core/storage/secure_storage_service.dart';
import '../core/network/api_service.dart';
import '../core/constants/api_constants.dart';

class AuthRepository {
  final SecureStorageService _storageService;
  final ApiService _apiService;

  AuthRepository(this._storageService, this._apiService);

  Future<void> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      throw Exception('\\u0627\\u0644\\u0631\\u062c\\u0627\\u0621 \\u0625\\u062f\\u062e\\u0627\\u0644 \\u0627\\u0644\\u0628\\u0631\\u064a\\u062f \\u0627\\u0644\\u0625\\u0644\\u0643\\u062a\\u0631\\u0648\\u0646\\u064a \\u0648\\u0643\\u0644\\u0645\\u0629 \\u0627\\u0644\\u0645\\u0631\\u0648\\u0631');
    }

    if (password.length < 6) {
      throw Exception('\\u0643\\u0644\\u0645\\u0629 \\u0627\\u0644\\u0645\\u0631\\u0648\\u0631 \\u064a\\u062c\\u0628 \\u0623\\u0646 \\u062a\\u0643\\u0648\\u0646 6 \\u0623\\u062d\\u0631\\u0641 \\u0639\\u0644\\u0649 \\u0627\\u0644\\u0623\\u0642\\u0644');
    }

    try {
      final response = await _apiService.get(
        "\\/by-email?email=\\"
      );
      
      final studentData = response.data;
      final int studentId = studentData['id'];

      await _storageService.saveToken('dummy_jwt_token_for_student_\\');
      await _storageService.saveUserId(studentId);

    } catch (e) {
      throw Exception('\\u0628\\u064a\\u0627\\u0646\\u0627\\u062a \\u0627\\u0644\\u062f\\u062e\\u0648\\u0644 \\u063a\\u064a\\u0631 \\u0635\\u062d\\u064a\\u062d\\u0629 \\u0623\\u0648 \\u0627\\u0644\\u062d\\u0633\\u0627\\u0628 \\u063a\\u064a\\u0631 \\u0645\\u0648\\u062c\\u0648\\u062f');
    }
  }

  Future<bool> checkAuthStatus() async {
    final token = await _storageService.getToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> logout() async {
    await _storageService.clearAll();
  }
}
'''
with codecs.open('lib/repositories/auth_repository.dart', 'w', 'utf-8') as f:
    # Decode string escapes to actual characters
    f.write(code.encode('utf-8').decode('unicode_escape'))
