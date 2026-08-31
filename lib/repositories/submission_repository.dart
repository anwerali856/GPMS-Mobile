import 'package:flutter/foundation.dart'; // for debugPrint, kIsWeb
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import '../core/network/api_service.dart';
import '../core/constants/api_constants.dart';
import '../models/task_submission.dart';

class SubmissionRepository {
  final ApiService _apiService;

  SubmissionRepository(this._apiService);

  Future<List<TaskSubmission>> getSubmissions(int studentId) async {
    try {
      final response = await _apiService.get('${ApiConstants.submissionsEndpoint}?studentId=$studentId');
      final List<dynamic> data = response.data;
      return data.map((json) => TaskSubmission.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load submissions: $e');
    }
  }

  Future<String> submitTask(TaskSubmission submission) async {
    try {
      final response = await _apiService.post(
        ApiConstants.submissionsEndpoint,
        data: submission.toJson(),
      );
      return response.data.toString();
    } catch (e) {
      throw Exception('Failed to submit task: $e');
    }
  }

  /// Uploads a file to the submissions endpoint.
  /// On Web: uses bytes from [fileBytes] parameter (since path access is not available).
  /// On Mobile/Desktop: uses [filePath] with either Dio or http.
  Future<void> submitFile({
    required int studentId,
    required int milestoneId,
    required String fileName,
    String? filePath,
    List<int>? fileBytes,
  }) async {
    try {
      FormData formData;

      if (kIsWeb) {
        // Web: use bytes
        if (fileBytes == null) {
          throw Exception('File bytes required on Web platform');
        }
        formData = FormData.fromMap({
          'StudentId': studentId.toString(),
          'TaskMilestoneId': milestoneId.toString(),
          'MilestoneId': milestoneId.toString(),
          'Title': fileName,
          'SubmissionDate': DateTime.now().toUtc().toIso8601String(),
          'File': MultipartFile.fromBytes(
            fileBytes,
            filename: fileName,
          ),
        });
      } else {
        // Mobile / Desktop: use file path
        if (filePath == null) {
          throw Exception('File path required on non-Web platforms');
        }
        formData = FormData.fromMap({
          'StudentId': studentId.toString(),
          'TaskMilestoneId': milestoneId.toString(),
          'MilestoneId': milestoneId.toString(),
          'Title': fileName,
          'SubmissionDate': DateTime.now().toUtc().toIso8601String(),
          'File': await MultipartFile.fromFile(filePath, filename: fileName),
        });
      }

      final response = await _apiService.postFormData(
        ApiConstants.submissionsEndpoint,
        data: formData,
      );

      debugPrint('======== UPLOAD RESPONSE ========');
      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Data: ${response.data}');
      debugPrint('=================================');

    } catch (e) {
      debugPrint('Upload Exception: $e');
      throw Exception('Failed to upload file: $e');
    }
  }

  /// Legacy method using http package (kept for backward compat on mobile only)
  Future<void> submitFileHttp({
    required int studentId,
    required int milestoneId,
    required String filePath,
    required String fileName,
  }) async {
    try {
      final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.submissionsEndpoint}');
      final request = http.MultipartRequest('POST', uri);

      request.fields['StudentId'] = studentId.toString();
      request.fields['TaskMilestoneId'] = milestoneId.toString();
      request.fields['MilestoneId'] = milestoneId.toString();
      request.fields['Title'] = fileName;
      request.fields['SubmissionDate'] = DateTime.now().toUtc().toIso8601String();

      request.files.add(
        await http.MultipartFile.fromPath('File', filePath, filename: fileName),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('Server error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('Upload Exception: $e');
      throw Exception('Failed to upload file: $e');
    }
  }
}
