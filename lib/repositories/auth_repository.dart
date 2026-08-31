import '../core/storage/secure_storage_service.dart';
import '../core/network/api_service.dart';
import '../core/constants/api_constants.dart';

class AuthRepository {
  final SecureStorageService _storageService;
  final ApiService _apiService;

  AuthRepository(this._storageService, this._apiService);

  Future<void> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      throw Exception('الرجاء إدخال البريد الإلكتروني وكلمة المرور');
    }

    if (password.length < 6) {
      throw Exception('كلمة المرور يجب أن تكون 6 أحرف على الأقل');
    }

    try {
      final response = await _apiService.get(
        "${ApiConstants.studentsEndpoint}/by-email?email=$email"
      );
      
      final studentData = response.data;
      final int studentId = studentData['id'];

      await _storageService.saveToken('dummy_jwt_token_for_student_$studentId');
      await _storageService.saveUserId(studentId);

    } catch (e) {
      throw Exception('بيانات الدخول غير صحيحة أو الحساب غير موجود');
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
