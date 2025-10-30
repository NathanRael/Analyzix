import 'package:flutter/cupertino.dart';
import 'package:hire_iq/models/analysis_report.dart';
import 'package:hire_iq/services/api_client.dart';
import 'package:hire_iq/utils/toast.dart';

class AiHttpService {
  final dio = ApiClient().dio;

  Future<String> ask(String message) async {
    try {
      final response = await dio.get('/ai/ask/$message');
      final decodedData = response.data;
      final data = decodedData['data'];
      return data;
    } catch (e) {
      rethrow;
    }
  }

  Future<AnalysisReport?> provideResumeAnalysisReport({
    required String resumeText,
    required String jobTitle,
    required String jobDescription,
    String? lang = 'english',
  }) async {
    try {
      final response = await dio.post(
        '/ai/analyze-resume',
        data: {
          'resume_text': resumeText,
          'job_title': jobTitle,
          'job_description': jobDescription,
          'lang': lang,
        },
      );
      final decodedData = response.data;
      final data = decodedData['data'];
      return AnalysisReport.fromMap(data);
    } catch (e) {
      debugPrint("Error while analyzing resume : $e");
      showToastError("Error while analyzing, retrying ...");
      return null;
    }
  }
}
