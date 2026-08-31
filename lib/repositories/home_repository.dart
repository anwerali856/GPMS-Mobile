import '../core/network/api_service.dart';
import '../core/constants/api_constants.dart';
import '../models/student.dart';
import '../models/task_milestone.dart';

class HomeRepository {
  final ApiService _apiService;

  HomeRepository(this._apiService);

  Future<Student> getStudentProfile(int studentId) async {
    try {
      final response = await _apiService.get('${ApiConstants.studentsEndpoint}/$studentId');
      return Student.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to load student profile: $e');
    }
  }

  Future<List<TaskMilestone>> getMilestones(int studentId) async {
    try {
      final response = await _apiService.get('${ApiConstants.tasksEndpoint}?studentId=$studentId');
      final List<dynamic> data = response.data;
      return data.map((json) => TaskMilestone.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load milestones: $e');
    }
  }

  Future<TaskMilestone> getMilestone(int id) async {
    try {
      final response = await _apiService.get('${ApiConstants.tasksEndpoint}/$id');
      return TaskMilestone.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to load milestone details: $e');
    }
  }
}
